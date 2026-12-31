package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "rooms")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Room {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "property_id", nullable = false)
    private Long propertyId;
    
    @Column(name = "room_type_id", nullable = false)
    private Long roomTypeId;

    @Column(name = "room_number", nullable = false)
    private String roomNumber;

    private Integer floor;

    @Column(nullable = false)
    private String status; // AVAILABLE, OCCUPIED, BOOKED, CLEANING, MAINTENANCE

    @Column(name = "room_type")
    private String roomType;

    @Column(name = "base_price")
    private BigDecimal basePrice;

    @Column(name = "electricity_rate")
    private BigDecimal electricityRate;

    @Column(name = "water_rate")
    private BigDecimal waterRate;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    public void prePersist() {
        if (this.validFlag == null) { this.validFlag = 1; }
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
