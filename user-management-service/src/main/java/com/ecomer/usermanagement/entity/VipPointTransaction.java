package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "vip_point_transactions")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VipPointTransaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(nullable = false, length = 64)
    private String username;

    @Column(name = "tx_type", nullable = false, length = 40)
    private String txType; // EARN_BOOKING, REDEEM_VOUCHER, VIP_PASS_UPGRADE, ADMIN_GRANT, TIER_BONUS

    @Column(name = "points_delta", nullable = false)
    private Integer pointsDelta;

    @Column(name = "balance_after", nullable = false)
    private Integer balanceAfter;

    @Column(name = "tier_after", length = 32)
    private String tierAfter;

    @Column(name = "reference_code", length = 80)
    private String referenceCode;

    @Column(length = 512)
    private String description;

    @Column(name = "created_at", nullable = false)
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();
}
