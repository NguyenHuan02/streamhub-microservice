package com.ecomer.jobservice.service;

import com.ecomer.jobservice.dto.FleetResourceOverviewDTO;
import com.ecomer.jobservice.dto.JobResourceConfigRequest;
import com.ecomer.jobservice.dto.ServiceResourcePolicyRequest;
import com.ecomer.jobservice.entity.ServiceResourcePolicy;
import com.ecomer.jobservice.repository.ServiceResourcePolicyRepository;
import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryUsage;
import java.lang.management.OperatingSystemMXBean;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Hardware-Aware Resource & Min/Max RAM Policy Manager across ALL microservices.
 * - Detects real host physical RAM & CPU cores.
 * - Persists Min (-Xms), Max (-Xmx), Metaspace, Thread & DB Pool policies per service.
 * - Collects live RAM/CPU/Threads telemetry from each service's Actuator metrics in parallel.
 * - Auto-tunes RAM allocations for ECO / BALANCED / HIGH hardware profiles.
 * - Optionally syncs VM options directly into Maven pom.xml and IntelliJ .idea/workspace.xml.
 */
@Slf4j
@Service
public class FleetResourceManagerService {

    private static final long BYTES_PER_MB = 1024L * 1024L;
    private static final long FLEET_CACHE_TTL_MS = 3000L;

    private final ServiceResourcePolicyRepository policyRepo;
    private final JobResourceGovernorService jobGovernor;
    private final RestTemplate probeRestTemplate;
    private final ExecutorService probeExecutor;

    private volatile FleetResourceOverviewDTO cachedFleetOverview;
    private volatile long cachedFleetAtMs = 0L;

    @Value("${app.workspace-root:/Users/huannguyen/Documents/stay-manager-microservice}")
    private String workspaceRoot;

    public FleetResourceManagerService(
            ServiceResourcePolicyRepository policyRepo,
            JobResourceGovernorService jobGovernor) {
        this.policyRepo = policyRepo;
        this.jobGovernor = jobGovernor;

        SimpleClientHttpRequestFactory rf = new SimpleClientHttpRequestFactory();
        rf.setConnectTimeout(300);
        rf.setReadTimeout(450);
        this.probeRestTemplate = new RestTemplate(rf);
        this.probeExecutor = Executors.newFixedThreadPool(10, r -> {
            Thread t = new Thread(r, "FleetProbe-");
            t.setDaemon(true);
            return t;
        });
    }

    @PostConstruct
    public void init() {
        seedDefaultFleetPolicies();
    }

    @PreDestroy
    public void shutdown() {
        probeExecutor.shutdownNow();
    }

    private void seedDefaultFleetPolicies() {
        long hostRamMb = getTotalPhysicalRamMb();
        // Scale factor relative to 16 GB baseline (clamped 0.65x..2.0x)
        double hwScale = clamp(hostRamMb / 16384.0, 0.65, 2.0);

        ensurePolicy("api-gateway", "API Gateway (Router + RBAC)", 8080, "", "ApiGatewayApplication",
                "GATEWAY", 1, 11, 160, round16(64 * hwScale), round16(256 * hwScale), 112, 300, 0);
        ensurePolicy("user-management-service", "User & RBAC Service", 8081, "/api/v1", "UserManagementServiceApplication",
                "CORE", 2, 14, 192, round16(96 * hwScale), round16(320 * hwScale), 128, 40, 6);
        ensurePolicy("product-management-service", "Product & Stay Core Service", 8082, "/api/v1", "ProductManagementServiceApplication",
                "CORE", 3, 24, 256, round16(128 * hwScale), round16(512 * hwScale), 160, 60, 10);
        ensurePolicy("notification-service", "Notification & SSE Service", 8083, "/api/v1", "NotificationApplication",
                "SUPPORT", 4, 10, 144, round16(64 * hwScale), round16(224 * hwScale), 112, 32, 5);
        ensurePolicy("payment-service", "Payment & Finance Service", 8084, "", "PaymentServiceApplication",
                "FINANCE", 5, 14, 192, round16(96 * hwScale), round16(320 * hwScale), 128, 32, 10);
        ensurePolicy("job-service", "Job & Automation Engine", 8085, "/api/v1", "JobServiceApplication",
                "BATCH", 6, 12, 160, round16(64 * hwScale), round16(256 * hwScale), 128, 24, 5);
        ensurePolicy("finder-service", "Finder & Log Service", 8086, "/api/v1", "FinderServiceApplication",
                "SUPPORT", 7, 7, 128, round16(48 * hwScale), round16(160 * hwScale), 96, 20, 0);
        ensurePolicy("location-service", "Location & Postal Service", 8087, "/api/v1", "LocationServiceApplication",
                "SUPPORT", 8, 8, 128, round16(64 * hwScale), round16(192 * hwScale), 112, 24, 4);
        ensurePolicy("ai-service", "AI Concierge & LLM Service", 8088, "/api/v1", "AiServiceApplication",
                "AI", 9, 8, 128, round16(48 * hwScale), round16(192 * hwScale), 112, 32, 4);
    }

    private void ensurePolicy(String key, String name, int port, String contextPath, String runConfigName,
                              String tier, int order, int weight, int minViableMax,
                              int minRam, int maxRam, int metaspace, int maxThreads, int maxDbPool) {
        if (policyRepo.existsById(key)) return;
        int safeMax = Math.max(minViableMax, maxRam);
        int safeMin = Math.min(safeMax, Math.max(48, minRam));
        policyRepo.save(ServiceResourcePolicy.builder()
                .serviceKey(key)
                .displayName(name)
                .port(port)
                .contextPath(contextPath)
                .runConfigName(runConfigName)
                .tier(tier)
                .sortOrder(order)
                .weight(weight)
                .minViableMaxRamMb(minViableMax)
                .minRamMb(safeMin)
                .maxRamMb(safeMax)
                .maxMetaspaceMb(metaspace)
                .maxThreads(maxThreads)
                .maxDbPool(maxDbPool)
                .updatedBy("hardware-auto-init")
                .build());
    }

    public FleetResourceOverviewDTO getFleetOverview() {
        return getFleetOverview(false);
    }

    public FleetResourceOverviewDTO getFleetOverview(boolean forceRefresh) {
        long now = System.currentTimeMillis();
        FleetResourceOverviewDTO cached = this.cachedFleetOverview;
        if (!forceRefresh && cached != null && (now - this.cachedFleetAtMs) < FLEET_CACHE_TTL_MS) {
            return cached;
        }

        List<ServiceResourcePolicy> policies = policyRepo.findAllByOrderBySortOrderAsc();
        List<CompletableFuture<FleetResourceOverviewDTO.ServiceLiveResourceDTO>> futures = policies.stream()
                .map(policy -> CompletableFuture.supplyAsync(() -> probeService(policy), probeExecutor))
                .toList();

        List<FleetResourceOverviewDTO.ServiceLiveResourceDTO> liveServices = futures.stream()
                .map(CompletableFuture::join)
                .toList();

        long totalPhysicalRam = getTotalPhysicalRamMb();
        long freePhysicalRam = getFreePhysicalRamMb();
        int cpuCores = Runtime.getRuntime().availableProcessors();
        long safeHeapBudget = computeSafeTotalHeapBudgetMb(totalPhysicalRam);

        long totalMin = liveServices.stream().mapToLong(FleetResourceOverviewDTO.ServiceLiveResourceDTO::getMinRamMb).sum();
        long totalMax = liveServices.stream().mapToLong(FleetResourceOverviewDTO.ServiceLiveResourceDTO::getMaxRamMb).sum();
        long totalMeta = liveServices.stream().mapToLong(FleetResourceOverviewDTO.ServiceLiveResourceDTO::getMaxMetaspaceMb).sum();
        long totalLiveUsed = liveServices.stream().filter(FleetResourceOverviewDTO.ServiceLiveResourceDTO::isOnline)
                .mapToLong(FleetResourceOverviewDTO.ServiceLiveResourceDTO::getUsedHeapMb).sum();
        int onlineCount = (int) liveServices.stream().filter(FleetResourceOverviewDTO.ServiceLiveResourceDTO::isOnline).count();

        double budgetPct = safeHeapBudget > 0 ? Math.round((totalMax * 1000.0) / safeHeapBudget) / 10.0 : 0.0;
        boolean exceeds = totalMax > safeHeapBudget;

        String recommendation;
        if (exceeds) {
            recommendation = String.format(
                    "Tổng Max RAM cấu hình (%d MB) vượt ngân sách an toàn (%d MB cho máy %d GB RAM). Nên bấm 'Tự chia RAM Cân Bằng' hoặc 'Tiết Kiệm' để tránh máy nóng / swap.",
                    totalMax, safeHeapBudget, Math.round(totalPhysicalRam / 1024.0));
        } else {
            recommendation = String.format(
                    "Phân bổ hợp lý cho phần cứng %d GB RAM / %d nhân CPU (tổng Max Heap %d MB / trần an toàn %d MB, chừa đủ RAM cho OS, IDE, Docker & Browser).",
                    Math.round(totalPhysicalRam / 1024.0), cpuCores, totalMax, safeHeapBudget);
        }

        FleetResourceOverviewDTO.HardwareInfoDTO hw = FleetResourceOverviewDTO.HardwareInfoDTO.builder()
                .totalPhysicalRamMb(totalPhysicalRam)
                .freePhysicalRamMb(freePhysicalRam)
                .cpuCores(cpuCores)
                .osName(System.getProperty("os.name", "Unknown OS"))
                .osArch(System.getProperty("os.arch", ""))
                .safeTotalHeapBudgetMb(safeHeapBudget)
                .configuredTotalMinRamMb(totalMin)
                .configuredTotalMaxRamMb(totalMax)
                .configuredTotalMetaspaceMb(totalMeta)
                .liveTotalUsedHeapMb(totalLiveUsed)
                .onlineServiceCount(onlineCount)
                .totalServiceCount(liveServices.size())
                .budgetUsagePercent(budgetPct)
                .exceedsSafeHardwareBudget(exceeds)
                .hardwareRecommendation(recommendation)
                .build();

        FleetResourceOverviewDTO result = FleetResourceOverviewDTO.builder()
                .hardware(hw)
                .services(liveServices)
                .build();
        this.cachedFleetOverview = result;
        this.cachedFleetAtMs = System.currentTimeMillis();
        return result;
    }

    public synchronized ServiceResourcePolicy updateServicePolicy(String serviceKey, ServiceResourcePolicyRequest req, String actor) {
        ServiceResourcePolicy policy = policyRepo.findById(serviceKey)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy service: " + serviceKey));

        int nextMin = req.getMinRamMb() != null ? req.getMinRamMb() : policy.getMinRamMb();
        int nextMax = req.getMaxRamMb() != null ? req.getMaxRamMb() : policy.getMaxRamMb();
        int nextMeta = req.getMaxMetaspaceMb() != null ? req.getMaxMetaspaceMb() : policy.getMaxMetaspaceMb();
        int nextThreads = req.getMaxThreads() != null ? req.getMaxThreads() : policy.getMaxThreads();
        int nextDbPool = req.getMaxDbPool() != null ? req.getMaxDbPool() : policy.getMaxDbPool();

        validateRange("Min RAM (-Xms)", nextMin, 32, 2048);
        validateRange("Max RAM (-Xmx)", nextMax, 64, 4096);
        if (nextMin > nextMax) {
            throw new IllegalArgumentException("Min RAM (-Xms) không được lớn hơn Max RAM (-Xmx).");
        }
        validateRange("Max Metaspace (MB)", nextMeta, 64, 512);
        validateRange("Max Threads", nextThreads, 4, 500);
        validateRange("Max DB Pool", nextDbPool, 0, 50);

        policy.setMinRamMb(nextMin);
        policy.setMaxRamMb(nextMax);
        policy.setMaxMetaspaceMb(nextMeta);
        policy.setMaxThreads(nextThreads);
        policy.setMaxDbPool(nextDbPool);
        policy.setUpdatedBy(actor != null && !actor.isBlank() ? actor : "SUPER_ADMIN");
        ServiceResourcePolicy saved = policyRepo.save(policy);

        // Keep job-service's live soft RAM guardrail synchronized when job-service policy changes
        if ("job-service".equals(serviceKey)) {
            JobResourceConfigRequest syncReq = new JobResourceConfigRequest();
            syncReq.setMaxRamMb(nextMax);
            jobGovernor.updateConfig(syncReq, actor);
        }

        log.info("[FLEET-RAM] Updated {} by [{}]: min={}MB, max={}MB, metaspace={}MB, threads={}, dbPool={}",
                serviceKey, saved.getUpdatedBy(), nextMin, nextMax, nextMeta, nextThreads, nextDbPool);
        jobGovernor.recordAudit(saved.getUpdatedBy(), "FLEET_POLICY_UPDATE", serviceKey, "INFO",
                String.format("Đặt giới hạn RAM %s: Min=%dMB (-Xms), Max=%dMB (-Xmx), Metaspace=%dMB, Threads=%d, DBPool=%d",
                        serviceKey, nextMin, nextMax, nextMeta, nextThreads, nextDbPool));
        return saved;
    }

    /**
     * Automatically distributes Min/Max RAM across all 8 services based on REAL host hardware RAM & CPU.
     * Profiles:
     * - ECO      : ~14% of physical RAM (coolest laptop, zero swap)
     * - BALANCED : ~20% of physical RAM (recommended for 16GB local dev)
     * - HIGH     : ~32% of physical RAM (heavy testing / 32GB+ workstation)
     */
    public synchronized FleetResourceOverviewDTO autoTuneForHardware(String profileRaw, String actor) {
        String profile = profileRaw != null ? profileRaw.trim().toUpperCase() : "BALANCED";
        long hostRamMb = getTotalPhysicalRamMb();
        double ratio;
        double minToMaxRatio;
        switch (profile) {
            case "ECO" -> {
                ratio = 0.14;
                minToMaxRatio = 0.25;
            }
            case "HIGH" -> {
                ratio = 0.32;
                minToMaxRatio = 0.35;
            }
            default -> {
                profile = "BALANCED";
                ratio = 0.20;
                minToMaxRatio = 0.28;
            }
        }

        long targetTotalMaxMb = Math.max(1280L, Math.round(hostRamMb * ratio));
        List<ServiceResourcePolicy> policies = policyRepo.findAllByOrderBySortOrderAsc();
        int totalWeight = Math.max(1, policies.stream().mapToInt(ServiceResourcePolicy::getWeight).sum());

        for (ServiceResourcePolicy p : policies) {
            int computedMax = round16((targetTotalMaxMb * (double) p.getWeight()) / totalWeight);
            computedMax = Math.max(p.getMinViableMaxRamMb(), Math.min(2048, computedMax));
            int computedMin = round16(computedMax * minToMaxRatio);
            computedMin = Math.max(48, Math.min(computedMax, computedMin));

            p.setMinRamMb(computedMin);
            p.setMaxRamMb(computedMax);
            p.setUpdatedBy(actor + " (auto-" + profile.toLowerCase() + ")");
            policyRepo.save(p);

            if ("job-service".equals(p.getServiceKey())) {
                JobResourceConfigRequest syncReq = new JobResourceConfigRequest();
                syncReq.setMaxRamMb(computedMax);
                jobGovernor.updateConfig(syncReq, actor);
            }
        }

        log.info("[FLEET-RAM] Auto-tuned all {} services for profile={} on {}MB host RAM (target total={}MB) by [{}]",
                policies.size(), profile, hostRamMb, targetTotalMaxMb, actor);
        jobGovernor.recordAudit(actor, "FLEET_AUTO_TUNE", "all-services", "INFO",
                String.format("Tự động chia RAM toàn bộ %d services theo phần cứng (%d GB RAM) — Chế độ %s (tổng mục tiêu ~%d MB).",
                        policies.size(), Math.round(hostRamMb / 1024.0), profile, targetTotalMaxMb));
        return getFleetOverview(true);
    }

    /**
     * Syncs all saved per-service Min/Max RAM VM Options into:
     * 1) Each service's Maven pom.xml (<jvmArguments>)
     * 2) IntelliJ IDEA .idea/workspace.xml (<option name="VM_PARAMETERS" ... />)
     * So restarting services from either IntelliJ or Maven automatically applies the new hard RAM caps.
     */
    public synchronized Map<String, Object> syncConfigsToWorkspace(String actor) {
        List<ServiceResourcePolicy> policies = policyRepo.findAllByOrderBySortOrderAsc();
        Path root = Paths.get(workspaceRoot);
        if (!Files.isDirectory(root)) {
            throw new IllegalArgumentException("Không tìm thấy thư mục mã nguồn dự án tại: " + workspaceRoot);
        }

        List<String> syncedPoms = new ArrayList<>();
        int syncedIdeaCount = 0;

        // 1. Update each service's pom.xml <jvmArguments>
        Pattern jvmArgsPattern = Pattern.compile("(<jvmArguments>\\s*)([^<]*?)(\\s*</jvmArguments>)");
        for (ServiceResourcePolicy p : policies) {
            Path pomPath = root.resolve(p.getServiceKey()).resolve("pom.xml");
            if (Files.isRegularFile(pomPath)) {
                try {
                    String content = Files.readString(pomPath, StandardCharsets.UTF_8);
                    Matcher m = jvmArgsPattern.matcher(content);
                    if (m.find()) {
                        String updated = m.replaceFirst(Matcher.quoteReplacement(m.group(1) + p.buildVmOptions() + m.group(3)));
                        Files.writeString(pomPath, updated, StandardCharsets.UTF_8);
                        syncedPoms.add(p.getServiceKey() + "/pom.xml");
                    }
                } catch (Exception e) {
                    log.warn("[FLEET-SYNC] Could not update {}: {}", pomPath, e.getMessage());
                }
            }
        }

        // 2. Update .idea/workspace.xml Spring Boot Run Configurations
        Path ideaWorkspace = root.resolve(".idea").resolve("workspace.xml");
        if (Files.isRegularFile(ideaWorkspace)) {
            try {
                String xml = Files.readString(ideaWorkspace, StandardCharsets.UTF_8);
                for (ServiceResourcePolicy p : policies) {
                    if (p.getRunConfigName() == null || p.getRunConfigName().isBlank()) continue;
                    Pattern cfgBlockPattern = Pattern.compile(
                            "(<configuration\\s+name=\"" + Pattern.quote(p.getRunConfigName()) + "\"[\\s\\S]*?</configuration>)");
                    Matcher blockMatcher = cfgBlockPattern.matcher(xml);
                    if (blockMatcher.find()) {
                        String block = blockMatcher.group(1);
                        String vmLine = "<option name=\"VM_PARAMETERS\" value=\"" + p.buildVmOptions() + "\" />";
                        String newBlock;
                        if (block.contains("name=\"VM_PARAMETERS\"")) {
                            newBlock = block.replaceFirst("<option name=\"VM_PARAMETERS\" value=\"[^\"]*\"\\s*/>", Matcher.quoteReplacement(vmLine));
                        } else {
                            newBlock = block.replaceFirst(
                                    "(<option name=\"SPRING_BOOT_MAIN_CLASS\"[^>]*/>)",
                                    "$1\n      " + Matcher.quoteReplacement(vmLine));
                        }
                        xml = xml.substring(0, blockMatcher.start()) + newBlock + xml.substring(blockMatcher.end());
                        syncedIdeaCount++;
                    }
                }
                Files.writeString(ideaWorkspace, xml, StandardCharsets.UTF_8);
            } catch (Exception e) {
                log.warn("[FLEET-SYNC] Could not update .idea/workspace.xml: {}", e.getMessage());
            }
        }

        // 3. Sync Docker container mem_limit in docker-compose.yml proportional to host RAM
        boolean syncedDocker = false;
        Path dockerComposePath = root.resolve("docker-compose.yml");
        if (Files.isRegularFile(dockerComposePath)) {
            try {
                long hostRamMb = getTotalPhysicalRamMb();
                int pgMem = hostRamMb <= 8192 ? 192 : (hostRamMb >= 32768 ? 512 : 256);
                int redisMem = hostRamMb <= 8192 ? 96 : (hostRamMb >= 32768 ? 256 : 128);
                int rabbitMem = hostRamMb <= 8192 ? 256 : (hostRamMb >= 32768 ? 512 : 384);

                String dc = Files.readString(dockerComposePath, StandardCharsets.UTF_8);
                dc = updateDockerServiceMem(dc, "stay-postgres", pgMem);
                dc = updateDockerServiceMem(dc, "stay-postgres-products", pgMem);
                dc = updateDockerServiceMem(dc, "stay-postgres-notifications", Math.max(128, pgMem - 64));
                dc = updateDockerServiceMem(dc, "stay-postgres-payments", pgMem);
                dc = updateDockerServiceMem(dc, "stay-redis", redisMem);
                dc = updateDockerServiceMem(dc, "stay-redis-payments", redisMem);
                dc = updateDockerServiceMem(dc, "stay-rabbitmq", rabbitMem);
                dc = updateDockerServiceMem(dc, "stay-rabbitmq-payments", rabbitMem);
                Files.writeString(dockerComposePath, dc, StandardCharsets.UTF_8);
                syncedDocker = true;
            } catch (Exception e) {
                log.warn("[FLEET-SYNC] Could not update docker-compose.yml: {}", e.getMessage());
            }
        }

        String summaryMsg = String.format(
                "Đã đồng bộ giới hạn RAM Min/Max vào %d file pom.xml, %d cấu hình IntelliJ Run%s! Khởi động lại service để áp dụng trần RAM cứng mới.",
                syncedPoms.size(), syncedIdeaCount, syncedDocker ? " và docker-compose.yml" : "");
        jobGovernor.recordAudit(actor, "FLEET_SYNC", "all-services", "INFO", summaryMsg);
        log.info("[FLEET-SYNC] {}", summaryMsg);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("syncedPomsCount", syncedPoms.size());
        result.put("syncedIdeaConfigsCount", syncedIdeaCount);
        result.put("syncedDockerCompose", syncedDocker);
        result.put("syncedFiles", syncedPoms);
        result.put("message", summaryMsg);
        return result;
    }

    private String updateDockerServiceMem(String yaml, String containerName, int memMb) {
        Pattern p = Pattern.compile("(container_name:\\s*" + Pattern.quote(containerName) + "\\R\\s*mem_limit:\\s*)(\\d+m)");
        Matcher m = p.matcher(yaml);
        if (m.find()) {
            return m.replaceFirst(Matcher.quoteReplacement(m.group(1) + memMb + "m"));
        }
        return yaml;
    }

    private FleetResourceOverviewDTO.ServiceLiveResourceDTO probeService(ServiceResourcePolicy p) {
        FleetResourceOverviewDTO.ServiceLiveResourceDTO.ServiceLiveResourceDTOBuilder b =
                FleetResourceOverviewDTO.ServiceLiveResourceDTO.builder()
                        .serviceKey(p.getServiceKey())
                        .displayName(p.getDisplayName())
                        .port(p.getPort())
                        .tier(p.getTier())
                        .minRamMb(p.getMinRamMb())
                        .maxRamMb(p.getMaxRamMb())
                        .maxMetaspaceMb(p.getMaxMetaspaceMb())
                        .maxThreads(p.getMaxThreads())
                        .maxDbPool(p.getMaxDbPool())
                        .vmOptions(p.buildVmOptions())
                        .updatedBy(p.getUpdatedBy())
                        .updatedAt(p.getUpdatedAt());

        // Self-probe job-service directly without HTTP roundtrip
        if ("job-service".equals(p.getServiceKey())) {
            MemoryUsage heap = ManagementFactory.getMemoryMXBean().getHeapMemoryUsage();
            long usedMb = Math.max(1L, heap.getUsed() / BYTES_PER_MB);
            long committedMb = Math.max(1L, heap.getCommitted() / BYTES_PER_MB);
            long actualMaxMb = jobGovernor.getJvmMaxHeapMb();
            int threads = ManagementFactory.getThreadMXBean().getThreadCount();
            double cpu = Math.round(jobGovernor.getProcessCpuPercent() * 10.0) / 10.0;
            return b.online(true)
                    .usedHeapMb(usedMb)
                    .committedHeapMb(committedMb)
                    .actualJvmMaxMb(actualMaxMb)
                    .cpuPercent(cpu)
                    .liveThreads(threads)
                    .jvmLimitMismatch(Math.abs(actualMaxMb - p.getMaxRamMb()) > 24)
                    .build();
        }

        String baseUrl = "http://localhost:" + p.getPort() + (p.getContextPath() != null ? p.getContextPath() : "");
        try {
            // Fast fail-fast probe: if TCP connection is refused/timed out, immediately mark offline without a redundant /actuator/health attempt
            Double usedBytes = fetchActuatorMetricFailFast(baseUrl + "/actuator/metrics/jvm.memory.used?tag=area:heap");
            if (usedBytes == null) {
                // Service responded (e.g. 404/no metrics) — verify /actuator/health
                probeRestTemplate.getForObject(baseUrl + "/actuator/health", Map.class);
                return b.online(true).build();
            }
            Double committedBytes = fetchActuatorMetric(baseUrl + "/actuator/metrics/jvm.memory.committed?tag=area:heap");
            Double maxBytes = fetchActuatorMetric(baseUrl + "/actuator/metrics/jvm.memory.max?tag=area:heap");
            Double cpuUsage = fetchActuatorMetric(baseUrl + "/actuator/metrics/process.cpu.usage");
            Double liveThreads = fetchActuatorMetric(baseUrl + "/actuator/metrics/jvm.threads.live");

            long usedMb = Math.max(1L, Math.round(usedBytes / BYTES_PER_MB));
            long committedMb = committedBytes != null ? Math.max(1L, Math.round(committedBytes / BYTES_PER_MB)) : usedMb;
            long actualMaxMb = (maxBytes != null && maxBytes > 0) ? Math.round(maxBytes / BYTES_PER_MB) : 0L;
            double cpuPct = (cpuUsage != null && cpuUsage >= 0) ? Math.round(cpuUsage * 1000.0) / 10.0 : 0.0;
            int threads = liveThreads != null ? liveThreads.intValue() : 0;

            return b.online(true)
                    .usedHeapMb(usedMb)
                    .committedHeapMb(committedMb)
                    .actualJvmMaxMb(actualMaxMb)
                    .cpuPercent(cpuPct)
                    .liveThreads(threads)
                    .jvmLimitMismatch(actualMaxMb > 0 && Math.abs(actualMaxMb - p.getMaxRamMb()) > 24)
                    .build();
        } catch (Exception ex) {
            return b.online(false).build();
        }
    }

    @SuppressWarnings("unchecked")
    private Double fetchActuatorMetricFailFast(String url) {
        try {
            Map<String, Object> resp = probeRestTemplate.getForObject(url, Map.class);
            if (resp == null) return null;
            Object measurementsObj = resp.get("measurements");
            if (measurementsObj instanceof List<?> list && !list.isEmpty()) {
                Object first = list.get(0);
                if (first instanceof Map<?, ?> m && m.get("value") instanceof Number n) {
                    return n.doubleValue();
                }
            }
            return null;
        } catch (org.springframework.web.client.ResourceAccessException connectErr) {
            // Connection refused / timeout -> rethrow immediately so caller skips redundant fallback call
            throw connectErr;
        } catch (Exception ignored) {
            return null;
        }
    }

    @SuppressWarnings("unchecked")
    private Double fetchActuatorMetric(String url) {
        try {
            Map<String, Object> resp = probeRestTemplate.getForObject(url, Map.class);
            if (resp == null) return null;
            Object measurementsObj = resp.get("measurements");
            if (measurementsObj instanceof List<?> list && !list.isEmpty()) {
                Object first = list.get(0);
                if (first instanceof Map<?, ?> m && m.get("value") instanceof Number n) {
                    return n.doubleValue();
                }
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public long getTotalPhysicalRamMb() {
        try {
            OperatingSystemMXBean os = ManagementFactory.getOperatingSystemMXBean();
            if (os instanceof com.sun.management.OperatingSystemMXBean sunOs) {
                long bytes = sunOs.getTotalMemorySize();
                if (bytes > 0) return bytes / BYTES_PER_MB;
            }
        } catch (Throwable ignored) {}
        return 16384L;
    }

    public long getFreePhysicalRamMb() {
        try {
            OperatingSystemMXBean os = ManagementFactory.getOperatingSystemMXBean();
            if (os instanceof com.sun.management.OperatingSystemMXBean sunOs) {
                long bytes = sunOs.getFreeMemorySize();
                if (bytes >= 0) return bytes / BYTES_PER_MB;
            }
        } catch (Throwable ignored) {}
        return 0L;
    }

    private long computeSafeTotalHeapBudgetMb(long totalPhysicalRamMb) {
        // On <= 16GB laptops, keep all 8 JVM heaps within ~25% of physical RAM (leaving room for OS, IDE, Docker, Browser)
        // On 32GB+ machines, allow up to ~35%
        double safeFraction = totalPhysicalRamMb <= 16384L ? 0.25 : 0.35;
        return Math.max(1536L, round16(totalPhysicalRamMb * safeFraction));
    }

    private static int round16(double value) {
        return Math.max(16, (int) (Math.round(value / 16.0) * 16));
    }

    private static double clamp(double v, double min, double max) {
        return Math.max(min, Math.min(max, v));
    }

    private static void validateRange(String label, int value, int min, int max) {
        if (value < min || value > max) {
            throw new IllegalArgumentException(String.format("%s phải nằm trong khoảng %d đến %d.", label, min, max));
        }
    }
}
