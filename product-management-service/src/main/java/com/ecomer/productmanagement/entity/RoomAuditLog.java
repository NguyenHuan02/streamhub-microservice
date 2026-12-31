package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * IMMUTABLE Append-Only Audit Log for every Room & Booking status change.
 * Records both automated job-service actions (SYSTEM_JOB) and manual staff/host/customer actions.
 * Strictly READ-ONLY on API (NO update, NO delete endpoints).
 */
@Entity
@Table(name = "room_audit_logs", indexes = {
        @Index(name = "idx_room_audit_property", columnList = "property_id"),
        @Index(name = "idx_room_audit_room", columnList = "room_id"),
        @Index(name = "idx_room_audit_created", columnList = "created_at")
})
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RoomAuditLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "property_id", nullable = false)
    private Long propertyId;

    @Column(name = "room_id")
    private Long roomId;

    @Column(name = "room_number", length = 32)
    private String roomNumber;

    @Column(name = "booking_id")
    private Long bookingId;

    @Column(name = "event_type", nullable = false, length = 50)
    private String eventType; // AUTO_CANCEL_NOSHOW, AUTO_CANCEL_UNPAID, AUTO_CHECKOUT, OVERSTAY_WARNING, MANUAL_STATUS_CHANGE, MANUAL_BOOKING_CREATE, MANUAL_CANCEL, MANUAL_CHECKIN, MANUAL_CHECKOUT

    @Column(name = "previous_room_status", length = 32)
    private String previousRoomStatus;

    @Column(name = "new_room_status", length = 32)
    private String newRoomStatus;

    @Column(name = "previous_booking_status", length = 32)
    private String previousBookingStatus;

    @Column(name = "new_booking_status", length = 32)
    private String newBookingStatus;

    @Column(name = "actor_type", nullable = false, length = 24)
    private String actorType; // SYSTEM_JOB | STAFF | CUSTOMER

    @Column(name = "actor_username", nullable = false, length = 100)
    private String actorUsername;

    @Column(name = "actor_role", length = 64)
    private String actorRole;

    @Column(name = "customer_name", length = 150)
    private String customerName;

    @Column(name = "summary", columnDefinition = "TEXT", nullable = false)
    private String summary;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    public void prePersist() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
