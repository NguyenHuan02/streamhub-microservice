package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "properties")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Property {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    @Column(name = "property_type", nullable = false)
    private String propertyType; // HOTEL, RESTAURANT, HOMESTAY, RENTAL_HOUSE

    @Column(columnDefinition = "TEXT")
    private String description;


    @Column(name = "agent_id")
    private Long agentId;

    @Column(nullable = false)
    private String address;

    @Column(nullable = false)
    private String city;

    private String phone;

    @Column(name = "total_rooms")
    private Integer totalRooms;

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
