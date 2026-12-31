package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "vip_pass_orders")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VipPassOrder {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_code", nullable = false, unique = true, length = 32)
    private String orderCode;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(nullable = false, length = 64)
    private String username;

    @Column(name = "full_name", length = 128)
    private String fullName;

    @Column(name = "pass_code", nullable = false, length = 40)
    private String passCode;

    @Column(name = "pass_name", nullable = false, length = 120)
    private String passName;

    @Column(name = "target_tier", nullable = false, length = 32)
    private String targetTier;

    @Column(name = "duration_months", nullable = false)
    private Integer durationMonths;

    @Column(name = "price_vnd", nullable = false)
    private Long priceVnd;

    @Column(name = "bonus_points", nullable = false)
    private Integer bonusPoints;

    /**
     * PENDING_PAYMENT -> WAITING_APPROVAL -> APPROVED | REJECTED | CANCELLED
     */
    @Column(nullable = false, length = 32)
    @Builder.Default
    private String status = "PENDING_PAYMENT";

    @Column(name = "payment_method", length = 32)
    @Builder.Default
    private String paymentMethod = "VIETQR";

    @Column(name = "transfer_reference", length = 120)
    private String transferReference;

    @Column(name = "admin_note", length = 512)
    private String adminNote;

    @Column(name = "reviewed_by", length = 64)
    private String reviewedBy;

    @Column(name = "reviewed_at")
    private LocalDateTime reviewedAt;

    @Column(name = "created_at", nullable = false)
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "updated_at", nullable = false)
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();
}
