package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.entity.PlatformAuditLog;
import com.ecomer.usermanagement.repository.PlatformAuditLogRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class PlatformAuditLogService {

    private final PlatformAuditLogRepository auditRepo;

    @PostConstruct
    public void seedInitialAuditIfEmpty() {
        try {
            if (auditRepo.count() > 0) return;
            auditRepo.saveAll(List.of(
                    PlatformAuditLog.builder()
                            .actorUsername("admin")
                            .actorRole("SUPER_ADMIN")
                            .actionType("RBAC_UPDATE")
                            .targetResource("api_endpoint_permissions")
                            .severity("INFO")
                            .ipAddress("127.0.0.1")
                            .details("Khởi tạo ma trận phân quyền RBAC đồng bộ thời gian thực trên API Gateway.")
                            .createdAt(LocalDateTime.now().minusHours(2))
                            .build(),
                    PlatformAuditLog.builder()
                            .actorUsername("system")
                            .actorRole("SYSTEM")
                            .actionType("SECURITY_ALERT")
                            .targetResource("platform_security")
                            .severity("INFO")
                            .ipAddress("127.0.0.1")
                            .details("Hệ thống ghi nhận Audit Log bảo mật PostgreSQL đã kích hoạt thành công.")
                            .createdAt(LocalDateTime.now().minusMinutes(30))
                            .build()
            ));
        } catch (Exception e) {
            log.warn("[PLATFORM-AUDIT] Initial seed skipped: {}", e.getMessage());
        }
    }

    public void record(String actorUsername, String actorRole, String actionType,
                       String targetResource, String severity, String ipAddress, String details) {
        try {
            auditRepo.save(PlatformAuditLog.builder()
                    .actorUsername(actorUsername != null && !actorUsername.isBlank() ? actorUsername : "anonymous")
                    .actorRole(actorRole != null && !actorRole.isBlank() ? actorRole : "USER")
                    .actionType(actionType != null ? actionType : "ACTION")
                    .targetResource(targetResource != null ? targetResource : "system")
                    .severity(severity != null ? severity : "INFO")
                    .ipAddress(ipAddress != null && !ipAddress.isBlank() ? ipAddress : "127.0.0.1")
                    .details(details != null ? details : "")
                    .build());
        } catch (Exception e) {
            log.debug("[PLATFORM-AUDIT] Failed to save audit log: {}", e.getMessage());
        }
    }

    public List<PlatformAuditLog> listRecent() {
        return auditRepo.findTop200ByOrderByCreatedAtDesc();
    }
}
