package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "bookings")
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Booking {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "room_id", nullable = false)
    private Long roomId;

    @Column(name = "room_number")
    private String roomNumber;

    @Column(name = "customer_id", nullable = false)
    private Long customerId;

    @Column(name = "customer_name")
    private String customerName;

    @Column(name = "customer_phone")
    private String customerPhone;

    @Column(name = "customer_email")
    private String customerEmail;

    @Column(name = "customer_identity")
    private String customerIdentity;

    @Column(name = "booking_source", length = 40)
    private String bookingSource; // ONLINE_MARKETPLACE, DIRECT_FRONT_DESK

    @Column(name = "booking_type", nullable = false)
    private String bookingType; // DAILY, MONTHLY

    @Column(name = "check_in_date", nullable = false)
    private LocalDate checkInDate;

    @Column(name = "check_out_date")
    private LocalDate checkOutDate;

    @Column(name = "check_in_time", length = 10)
    private String checkInTime; // HH:mm e.g. "14:00"

    @Column(name = "check_out_time", length = 10)
    private String checkOutTime; // HH:mm e.g. "12:00"

    @Column(name = "expected_check_in_at")
    private LocalDateTime expectedCheckInAt;

    @Column(name = "expected_check_out_at")
    private LocalDateTime expectedCheckOutAt;

    @Builder.Default
    @Column(name = "auto_processed_by_job")
    private Boolean autoProcessedByJob = false;

    @Column(name = "cancellation_reason", columnDefinition = "TEXT")
    private String cancellationReason;

    @Column(name = "nights_count")
    private Integer nightsCount;

    @Column(name = "base_price")
    private BigDecimal basePrice;

    @Column(name = "original_stay_amount")
    private BigDecimal originalStayAmount;

    @Column(name = "voucher_code")
    private String voucherCode;

    @Column(name = "vip_discount_amount")
    private BigDecimal vipDiscountAmount;

    @Column(name = "discount_amount")
    private BigDecimal discountAmount;

    @Column(name = "pricing_breakdown", columnDefinition = "TEXT")
    private String pricingBreakdown;

    @Column(name = "total_amount", nullable = false)
    private BigDecimal totalAmount;

    private BigDecimal deposit;

    @Column(name = "deposit_paid")
    private BigDecimal depositPaid;

    @Column(nullable = false)
    private String status; // PENDING, CONFIRMED, CHECKED_IN, CHECKED_OUT, CANCELLED

    private String notes;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "created_by_user")
    private String createdByUser;

    @Column(name = "updated_by_user")
    private String updatedByUser;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Transient
    private String previousRoomTargetStatus; // MAINTENANCE, CLEANING, AVAILABLE

    @Transient
    private String transferReason;

    @Transient
    private Boolean createMaintenanceTicket;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    public void prePersist() {
        if (this.validFlag == null) { this.validFlag = 1; }
        if (this.bookingType == null || this.bookingType.isBlank()) {
            this.bookingType = "DAILY";
        }
        if (this.status == null || this.status.isBlank()) {
            this.status = "CONFIRMED";
        }
        if (this.bookingSource == null || this.bookingSource.isBlank()) {
            this.bookingSource = "DIRECT_FRONT_DESK";
        }
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
