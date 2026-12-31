package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Per-property automation & check-in/check-out time policy configured by each Host.
 * Read by job-service background automation strategies to process No-Show, Expired Checkout, and Unpaid Hold.
 */
@Entity
@Table(name = "property_automation_configs",
        uniqueConstraints = @UniqueConstraint(name = "uq_prop_auto_cfg_property", columnNames = "property_id"))
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PropertyAutomationConfig {

    public static final String ACTION_AUTO_CHECKOUT = "AUTO_CHECKOUT_AND_CLEANING";
    public static final String ACTION_NOTIFY_ONLY = "NOTIFY_OVERSTAY_ONLY";

    public static final String ONLINE_TARGET_BOOKED = "BOOKED_READY_CHECKIN";
    public static final String ONLINE_TARGET_OCCUPIED = "AUTO_CHECKIN_OCCUPIED";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "property_id", nullable = false, unique = true)
    private Long propertyId;

    // Standard Check-in / Check-out clock times (HH:mm)
    @Builder.Default
    @Column(name = "default_check_in_time", nullable = false, length = 10)
    private String defaultCheckInTime = "14:00";

    @Builder.Default
    @Column(name = "default_check_out_time", nullable = false, length = 10)
    private String defaultCheckOutTime = "12:00";

    // 1. Late Check-in (No-Show) Auto-Cancel Policy
    @Builder.Default
    @Column(name = "auto_cancel_noshow_enabled", nullable = false)
    private Boolean autoCancelNoShowEnabled = false;

    @Builder.Default
    @Column(name = "late_checkin_grace_minutes", nullable = false)
    private Integer lateCheckInGraceMinutes = 120; // Default 2 hours after check-in time

    // 2. Expired Check-out Policy
    @Builder.Default
    @Column(name = "auto_checkout_enabled", nullable = false)
    private Boolean autoCheckoutEnabled = false;

    @Builder.Default
    @Column(name = "late_checkout_grace_minutes", nullable = false)
    private Integer lateCheckOutGraceMinutes = 60; // Default 1 hour after check-out time

    @Builder.Default
    @Column(name = "late_checkout_action", nullable = false, length = 40)
    private String lateCheckOutAction = ACTION_AUTO_CHECKOUT;

    // 3. Unpaid Online Booking Hold Timeout Policy
    @Builder.Default
    @Column(name = "auto_cancel_unpaid_enabled", nullable = false)
    private Boolean autoCancelUnpaidEnabled = false;

    @Builder.Default
    @Column(name = "unpaid_hold_minutes", nullable = false)
    private Integer unpaidHoldMinutes = 30;

    // 4. Pre-Check-in Reminder Policy
    @Builder.Default
    @Column(name = "pre_checkin_reminder_enabled", nullable = false)
    private Boolean preCheckInReminderEnabled = true;

    // 5. Auto Online Marketplace Room Allocation & State Transition Policy
    @Builder.Default
    @Column(name = "auto_assign_online_booking_enabled")
    private Boolean autoAssignOnlineBookingEnabled = true;

    @Builder.Default
    @Column(name = "online_booking_target_room_state", length = 40)
    private String onlineBookingTargetRoomState = ONLINE_TARGET_BOOKED;

    @Column(name = "updated_by", length = 100)
    private String updatedBy;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @PrePersist
    public void prePersist() {
        LocalDateTime now = LocalDateTime.now();
        if (createdAt == null) createdAt = now;
        updatedAt = now;
        applyDefaults();
    }

    @PreUpdate
    public void preUpdate() {
        updatedAt = LocalDateTime.now();
        applyDefaults();
    }

    private void applyDefaults() {
        if (defaultCheckInTime == null || defaultCheckInTime.isBlank()) defaultCheckInTime = "14:00";
        if (defaultCheckOutTime == null || defaultCheckOutTime.isBlank()) defaultCheckOutTime = "12:00";
        if (autoCancelNoShowEnabled == null) autoCancelNoShowEnabled = false;
        if (lateCheckInGraceMinutes == null || lateCheckInGraceMinutes < 0) lateCheckInGraceMinutes = 120;
        if (autoCheckoutEnabled == null) autoCheckoutEnabled = false;
        if (lateCheckOutGraceMinutes == null || lateCheckOutGraceMinutes < 0) lateCheckOutGraceMinutes = 60;
        if (lateCheckOutAction == null || lateCheckOutAction.isBlank()) lateCheckOutAction = ACTION_AUTO_CHECKOUT;
        if (autoCancelUnpaidEnabled == null) autoCancelUnpaidEnabled = false;
        if (unpaidHoldMinutes == null || unpaidHoldMinutes < 5) unpaidHoldMinutes = 30;
        if (preCheckInReminderEnabled == null) preCheckInReminderEnabled = true;
        if (autoAssignOnlineBookingEnabled == null) autoAssignOnlineBookingEnabled = true;
        if (onlineBookingTargetRoomState == null || onlineBookingTargetRoomState.isBlank()) {
            onlineBookingTargetRoomState = ONLINE_TARGET_BOOKED;
        }
    }
}
