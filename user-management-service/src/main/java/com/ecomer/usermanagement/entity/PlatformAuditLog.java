package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "platform_audit_logs", indexes = {
    @Index(name = "idx_plat_audit_created", columnList = "created_at"),
    @Index(name = "idx_plat_audit_actor", columnList = "actor_username"),
    @Index(name = "idx_plat_audit_severity", columnList = "severity")
})
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PlatformAuditLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "actor_username", nullable = false, length = 100)
    private String actorUsername;

    @Column(name = "actor_role", nullable = false, length = 64)
    private String actorRole;

    /** LOGIN, REGISTER, PASSWORD_RESET, ROLE_CHANGE, ACCOUNT_LOCK, RBAC_UPDATE, SECURITY_ALERT */
    @Column(name = "action_type", nullable = false, length = 64)
    private String actionType;

    @Column(name = "target_resource", nullable = false, length = 200)
    private String targetResource;

    /** INFO, WARNING, CRITICAL */
    @Builder.Default
    @Column(name = "severity", nullable = false, length = 20)
    private String severity = "INFO";

    @Column(name = "ip_address", length = 64)
    private String ipAddress;

    @Column(name = "details", columnDefinition = "TEXT", nullable = false)
    private String details;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    public void onCreate() {
        if (createdAt == null) createdAt = LocalDateTime.now();
        if (severity == null || severity.isBlank()) severity = "INFO";
    }
}
