package com.ecomer.productmanagement.entity;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "property_reviews", indexes = {
    @Index(name = "idx_review_property", columnList = "property_id"),
    @Index(name = "idx_review_status", columnList = "status"),
    @Index(name = "idx_review_booking", columnList = "booking_id")
})
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PropertyReview {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "hotel_name", nullable = false, length = 200)
    private String hotelName;

    @Column(name = "room_id")
    private Long roomId;

    @Column(name = "listing_id")
    private Long listingId;

    @Column(name = "room_type_id")
    private Long roomTypeId;

    @Column(name = "room_number", length = 50)
    private String roomNumber;

    @Column(name = "room_type_name", length = 180)
    private String roomTypeName;

    @Column(name = "booking_id")
    private Long bookingId;

    @Column(name = "check_in_date", length = 32)
    private String checkInDate;

    @Column(name = "check_out_date", length = 32)
    private String checkOutDate;

    @JsonProperty("username")
    @Column(name = "username", length = 100)
    private String username;

    @JsonProperty("userName")
    @Column(name = "user_name", nullable = false, length = 150)
    private String userName;

    public String getUserName() {
        return this.userName;
    }

    public String getReviewerUsername() {
        return this.username;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    @Column(name = "guest_phone", length = 40)
    private String guestPhone;

    @Column(name = "guest_email", length = 160)
    private String guestEmail;

    @Column(name = "rating", nullable = false)
    private Integer rating; // 1..5

    @Column(name = "comment", columnDefinition = "TEXT", nullable = false)
    private String comment;

    /** PUBLISHED, PENDING, HIDDEN, REPORTED, REMOVED */
    @Builder.Default
    @Column(name = "status", nullable = false, length = 24)
    private String status = "PUBLISHED";

    @Column(name = "host_reply", columnDefinition = "TEXT")
    private String hostReply;

    @Column(name = "replied_by", length = 100)
    private String repliedBy;

    @Column(name = "replied_at")
    private LocalDateTime repliedAt;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    public void onCreate() {
        if (this.validFlag == null) { this.validFlag = 1; }
        LocalDateTime now = LocalDateTime.now();
        if (createdAt == null) createdAt = now;
        updatedAt = now;
        if (status == null || status.isBlank()) status = "PUBLISHED";
    }

    @PreUpdate
    public void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
