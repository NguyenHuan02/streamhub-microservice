package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "vip_system_configs")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VipSystemConfig {

    @Id
    private Long id; // Singleton row id = 1L

    @Column(name = "global_max_discount_percent", nullable = false)
    @Builder.Default
    private Integer globalMaxDiscountPercent = 30;

    @Column(name = "tiers_json", columnDefinition = "TEXT")
    private String tiersJson;

    @Column(name = "passes_json", columnDefinition = "TEXT")
    private String passesJson;

    @Column(name = "updated_by", length = 64)
    private String updatedBy;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
