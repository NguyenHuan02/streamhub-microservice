package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "customers")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Customer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "full_name", nullable = false)
    private String fullName;

    @Column(nullable = false)
    private String phone;

    private String email;

    @Column(name = "identity_card")
    private String identityCard;

    private String address;

    @Column(name = "license_plate")
    private String licensePlate;

    private String nationality;

    @Column(name = "stay_date")
    private String stayDate; // YYYY-MM-DD

    @Column(name = "room_number")
    private String roomNumber;

    @Column(name = "total_stays")
    private Integer totalStays;

    @Column(name = "total_spend")
    private BigDecimal totalSpend;

    private String tier; // VIP, REGULAR, BLACKLIST

    @Column(name = "police_reported")
    private Boolean policeReported;

    @Column(length = 1024)
    private String notes;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void initValidFlag() {
        if (this.validFlag == null) { this.validFlag = 1; }
    }
}
