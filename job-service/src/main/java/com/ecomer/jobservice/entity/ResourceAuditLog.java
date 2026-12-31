package com.ecomer.jobservice.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Immutable audit log recording every SUPER_ADMIN action & automatic Safe-Mode event
 * on job-service and the microservice fleet.
 */
@Entity
@Table(name = "resource_audit_logs", indexes = {
    @Index(name = "idx_res_audit_created", columnList = "created_at"),
    @Index(name = "idx_res_audit_target", columnList = "target_service")
})
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ResourceAuditLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "actor", nullable = false, length = 100)
    private String actor;

    /** ENGINE_START, ENGINE_STOP, CONFIG_UPDATE, FLEET_POLICY_UPDATE, FLEET_AUTO_TUNE, FLEET_SYNC, SERVICE_START, SERVICE_STOP, SERVICE_RESTART, AUTO_SAFE_MODE, DB_CLEANUP, MEMORY_GC */
    @Column(name = "action", nullable = false, length = 64)
    private String action;

    @Column(name = "target_service", nullable = false, length = 64)
    private String targetService;

    /** INFO, WARNING, CRITICAL */
    @Column(name = "severity", nullable = false, length = 20)
    @Builder.Default
    private String severity = "INFO";

    @Column(name = "summary", columnDefinition = "TEXT", nullable = false)
    private String summary;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    public void onCreate() {
        if (createdAt == null) createdAt = LocalDateTime.now();
        if (severity == null) severity = "INFO";
    }
}
