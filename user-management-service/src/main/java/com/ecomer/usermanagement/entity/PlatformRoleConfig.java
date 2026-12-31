package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "platform_role_configs")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PlatformRoleConfig {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "role_code", unique = true, nullable = false, length = 64)
    private String roleCode;

    @Column(name = "role_name", nullable = false, length = 128)
    private String roleName;

    @Column(name = "category", length = 32)
    @Builder.Default
    private String category = "PLATFORM"; // PLATFORM | CUSTOMER

    @Column(name = "scope", length = 64)
    @Builder.Default
    private String scope = "ALL";

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(length = 32)
    @Builder.Default
    private String color = "#fbbf24";

    @Column(length = 64)
    @Builder.Default
    private String icon = "fa-crown";

    @Column(columnDefinition = "TEXT", nullable = false)
    private String permissions; // Comma-separated permissions or "*"

    @Column(name = "created_at")
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "updated_at")
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();

    @PreUpdate
    private void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
