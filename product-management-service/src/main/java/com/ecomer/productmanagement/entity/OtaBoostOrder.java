package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "ota_boost_orders")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OtaBoostOrder {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_code", unique = true, nullable = false, length = 48)
    private String orderCode;

    @Column(name = "listing_id", nullable = false)
    private Long listingId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_name")
    private String propertyName;

    @Column(name = "room_type_name")
    private String roomTypeName;

    /** COMMISSION_BOOST | PREPAID_PACKAGE */
    @Column(name = "boost_mode", nullable = false, length = 32)
    private String boostMode;

    @Column(name = "package_code", nullable = false, length = 32)
    private String packageCode;

    @Column(name = "package_label", length = 120)
    private String packageLabel;

    @Column(name = "duration_days")
    private Integer durationDays;

    @Column(name = "extra_commission_percent")
    private Integer extraCommissionPercent;

    @Column(name = "amount_paid", precision = 15, scale = 2)
    private BigDecimal amountPaid;

    /** PAY_PER_BOOKING | HOST_WALLET | VIETQR */
    @Column(name = "payment_method", length = 32)
    private String paymentMethod;

    /** ACTIVE | STOPPED | EXPIRED */
    @Column(name = "status", length = 24)
    private String status;

    @Column(name = "started_at")
    private LocalDateTime startedAt;

    @Column(name = "expires_at")
    private LocalDateTime expiresAt;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    public void prePersist() {
        if (createdAt == null) createdAt = LocalDateTime.now();
    }
}
