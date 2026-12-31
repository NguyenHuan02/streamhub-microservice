package com.ecomer.jobservice.service;

import com.ecomer.jobservice.entity.ServiceResourcePolicy;
import com.ecomer.jobservice.repository.ServiceResourcePolicyRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;
import java.util.concurrent.TimeUnit;

/**
 * Super-Admin process lifecycle controller for starting, stopping, and restarting
 * individual microservices with their exact configured Min/Max RAM (-Xms / -Xmx) limits.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ServiceProcessControlService {

    private final ServiceResourcePolicyRepository policyRepo;
    private final JobResourceGovernorService governorService;

    @Value("${app.workspace-root:/Users/huannguyen/Documents/stay-manager-microservice}")
    private String workspaceRoot;

    public synchronized Map<String, Object> executeServiceAction(String serviceKey, String rawAction, String actor) {
        String action = rawAction != null ? rawAction.trim().toUpperCase() : "";
        if (!List.of("START", "STOP", "RESTART").contains(action)) {
            throw new IllegalArgumentException("Hành động không hợp lệ. Chỉ hỗ trợ: START, STOP, RESTART.");
        }

        ServiceResourcePolicy policy = policyRepo.findById(serviceKey)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy microservice: " + serviceKey));

        if ("job-service".equals(serviceKey) && ("STOP".equals(action) || "RESTART".equals(action))) {
            throw new IllegalArgumentException(
                    "Không thể tự tắt tiến trình job-service từ chính nó. Hãy dùng nút 'Tắt Job Service (Stop)' ở đầu trang để dừng toàn bộ tác vụ về 0% CPU mà vẫn giữ bảng điều khiển!");
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("serviceKey", serviceKey);
        result.put("port", policy.getPort());
        result.put("action", action);

        switch (action) {
            case "START" -> {
                String msg = startService(policy);
                governorService.recordAudit(actor, "SERVICE_START", serviceKey, "INFO", msg);
                result.put("message", msg);
            }
            case "STOP" -> {
                String msg = stopService(policy);
                governorService.recordAudit(actor, "SERVICE_STOP", serviceKey, "WARNING", msg);
                result.put("message", msg);
            }
            case "RESTART" -> {
                stopService(policy);
                String startMsg = startService(policy);
                String msg = "Đã khởi động lại " + serviceKey + " với giới hạn RAM mới. " + startMsg;
                governorService.recordAudit(actor, "SERVICE_RESTART", serviceKey, "INFO", msg);
                result.put("message", msg);
            }
        }
        return result;
    }

    private String startService(ServiceResourcePolicy policy) {
        List<String> existingPids = findListeningPids(policy.getPort());
        if (!existingPids.isEmpty()) {
            return String.format("%s (:%d) hiện đã đang chạy (PID %s).",
                    policy.getServiceKey(), policy.getPort(), String.join(",", existingPids));
        }

        Path pomPath = Paths.get(workspaceRoot, policy.getServiceKey(), "pom.xml");
        if (!Files.isRegularFile(pomPath)) {
            throw new IllegalArgumentException("Không tìm thấy file pom.xml cho " + policy.getServiceKey() + " tại " + pomPath);
        }

        try {
            Path logDir = Paths.get(workspaceRoot, "finder", "logs");
            Files.createDirectories(logDir);
            File logFile = logDir.resolve(policy.getServiceKey() + ".log").toFile();

            String vmOptions = policy.buildVmOptions();
            List<String> cmd = List.of(
                    "mvn",
                    "-f", pomPath.toAbsolutePath().toString(),
                    "spring-boot:run",
                    "-Dspring-boot.run.jvmArguments=" + vmOptions
            );

            ProcessBuilder pb = new ProcessBuilder(cmd);
            pb.directory(new File(workspaceRoot));
            pb.redirectErrorStream(true);
            pb.redirectOutput(ProcessBuilder.Redirect.appendTo(logFile));
            Process proc = pb.start();
            long pid = proc.pid();

            log.info("[FLEET-PROC] Started {} (PID {}) with VM options: {}", policy.getServiceKey(), pid, vmOptions);
            return String.format("Đang khởi chạy %s (:%d, PID %d) với RAM %dMB–%dMB. Chờ 5–15 giây để service online.",
                    policy.getServiceKey(), policy.getPort(), pid, policy.getMinRamMb(), policy.getMaxRamMb());
        } catch (Exception e) {
            log.error("[FLEET-PROC] Failed to start {}: {}", policy.getServiceKey(), e.getMessage());
            throw new IllegalStateException("Không thể khởi chạy " + policy.getServiceKey() + ": " + e.getMessage());
        }
    }

    private String stopService(ServiceResourcePolicy policy) {
        List<String> pids = findListeningPids(policy.getPort());
        if (pids.isEmpty()) {
            return String.format("%s (:%d) hiện đang OFFLINE (không có tiến trình lắng nghe).",
                    policy.getServiceKey(), policy.getPort());
        }

        for (String pid : pids) {
            try {
                new ProcessBuilder("kill", "-TERM", pid).start().waitFor(3, TimeUnit.SECONDS);
            } catch (Exception e) {
                log.warn("[FLEET-PROC] Error sending SIGTERM to PID {}: {}", pid, e.getMessage());
            }
        }

        // Wait up to 4 seconds for graceful shutdown
        for (int i = 0; i < 8; i++) {
            try { Thread.sleep(500); } catch (InterruptedException ignored) { Thread.currentThread().interrupt(); break; }
            if (findListeningPids(policy.getPort()).isEmpty()) {
                return String.format("Đã dừng gọn %s (:%d, PID %s).",
                        policy.getServiceKey(), policy.getPort(), String.join(",", pids));
            }
        }

        return String.format("Đã gửi tín hiệu dừng (SIGTERM) tới %s (:%d, PID %s). Tiến trình đang giải phóng tài nguyên.",
                policy.getServiceKey(), policy.getPort(), String.join(",", pids));
    }

    private List<String> findListeningPids(int port) {
        List<String> pids = new ArrayList<>();
        try {
            Process p = new ProcessBuilder("lsof", "-iTCP:" + port, "-sTCP:LISTEN", "-t").start();
            try (BufferedReader br = new BufferedReader(new InputStreamReader(p.getInputStream()))) {
                String line;
                while ((line = br.readLine()) != null) {
                    String clean = line.trim();
                    if (clean.matches("\\d+")) {
                        pids.add(clean);
                    }
                }
            }
            p.waitFor(3, TimeUnit.SECONDS);
        } catch (Exception e) {
            log.debug("[FLEET-PROC] lsof check failed for port {}: {}", port, e.getMessage());
        }
        return pids;
    }
}
