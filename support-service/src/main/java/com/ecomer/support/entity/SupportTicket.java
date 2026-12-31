package com.ecomer.support.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "support_tickets")
@SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SupportTicket {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ticket_code", unique = true, nullable = false, length = 32)
    private String ticketCode;

    @Column(name = "user_id")
    private Long userId;

    @Column(nullable = false, length = 100)
    private String username;

    @Column(name = "user_full_name", length = 160)
    private String userFullName;

    @Column(name = "user_email", length = 160)
    private String userEmail;

    @Column(name = "user_phone", length = 32)
    private String userPhone;

    @Column(name = "user_role", length = 32)
    @Builder.Default
    private String userRole = "USER"; // USER | AGENT

    @Column(nullable = false, length = 255)
    private String subject;

    @Column(nullable = false, length = 40)
    @Builder.Default
    private String category = "BOOKING"; // BOOKING | PAYMENT_REFUND | ACCOUNT_VIP | HOST_DISPUTE | TECHNICAL | OTHER

    @Column(nullable = false, length = 20)
    @Builder.Default
    private String priority = "NORMAL"; // URGENT | HIGH | NORMAL | LOW

    @Column(nullable = false, length = 32)
    @Builder.Default
    private String status = "OPEN"; // OPEN | IN_PROGRESS | WAITING_CUSTOMER | RESOLVED | CLOSED

    @Column(name = "booking_ref", length = 64)
    private String bookingRef;

    // ===== STRUCTURED COMPLAINT & ONLINE REFUND WORKFLOW =====
    @Column(name = "ticket_type", length = 24)
    @Builder.Default
    private String ticketType = "GENERAL"; // GENERAL | COMPLAINT | REFUND_CLAIM

    @Column(name = "dispute_reason", length = 64)
    private String disputeReason; // CANCELLED_AFTER_PAYMENT | ROOM_NOT_AS_DESCRIBED | DOUBLE_CHARGED | CHECKIN_DENIED | HOST_MISCONDUCT | SERVICE_QUALITY | OTHER

    @Column(name = "booking_id")
    private Long bookingId;

    @Column(name = "property_name", length = 200)
    private String propertyName;

    @Column(name = "room_info", length = 255)
    private String roomInfo;

    @Column(name = "paid_amount", precision = 15, scale = 2)
    private BigDecimal paidAmount;

    @Column(name = "payment_method", length = 40)
    private String paymentMethod; // VNPAY | MOMO | BANK_TRANSFER | CREDIT_CARD

    @Column(name = "refund_requested")
    @Builder.Default
    private Boolean refundRequested = false;

    @Column(name = "refund_amount_requested", precision = 15, scale = 2)
    private BigDecimal refundAmountRequested;

    @Column(name = "refund_amount_approved", precision = 15, scale = 2)
    private BigDecimal refundAmountApproved;

    @Column(name = "refund_status", length = 32)
    @Builder.Default
    private String refundStatus = "NONE"; // NONE | PENDING_REVIEW | INVESTIGATING | APPROVED | REFUNDED | REJECTED

    @Column(name = "refund_destination", length = 255)
    private String refundDestination;

    @Column(name = "refund_transaction_ref", length = 80)
    private String refundTransactionRef;

    @Column(name = "resolution_summary", columnDefinition = "TEXT")
    private String resolutionSummary;

    @Column(name = "resolved_by_admin", length = 100)
    private String resolvedByAdmin;

    @Column(name = "refund_processed_at")
    private LocalDateTime refundProcessedAt;

    @Column(name = "assigned_admin", length = 100)
    private String assignedAdmin;

    @Column(length = 24)
    @Builder.Default
    private String sentiment = "NEUTRAL"; // POSITIVE | NEUTRAL | FRUSTRATED | URGENT_RISK

    @Column(name = "smart_summary", length = 500)
    private String smartSummary;

    @Column(name = "sla_due_at")
    private LocalDateTime slaDueAt;

    @Column(name = "first_response_at")
    private LocalDateTime firstResponseAt;

    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;

    @Column(name = "csat_rating")
    private Integer csatRating; // 1..5

    @Column(name = "csat_comment", length = 600)
    private String csatComment;

    @Column(name = "unread_by_admin")
    @Builder.Default
    private Integer unreadByAdmin = 1;

    @Column(name = "unread_by_user")
    @Builder.Default
    private Integer unreadByUser = 0;

    @Column(name = "last_message_preview", length = 300)
    private String lastMessagePreview;

    @Column(name = "last_message_at")
    private LocalDateTime lastMessageAt;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED

    @PrePersist
    protected void onCreate() {
        LocalDateTime now = LocalDateTime.now();
        if (this.createdAt == null) this.createdAt = now;
        if (this.updatedAt == null) this.updatedAt = now;
        if (this.lastMessageAt == null) this.lastMessageAt = now;
        if (this.validFlag == null) this.validFlag = 1;
        if (this.unreadByAdmin == null) this.unreadByAdmin = 1;
        if (this.unreadByUser == null) this.unreadByUser = 0;
        if (this.ticketType == null || this.ticketType.isBlank()) this.ticketType = "GENERAL";
        if (this.refundRequested == null) this.refundRequested = false;
        if (this.refundStatus == null || this.refundStatus.isBlank()) {
            this.refundStatus = Boolean.TRUE.equals(this.refundRequested) ? "PENDING_REVIEW" : "NONE";
        }
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
