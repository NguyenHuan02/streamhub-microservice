package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "service_items")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ServiceItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String category; // DRINK, FOOD, LAUNDRY, VEHICLE, OTHER

    @Column(nullable = false)
    private BigDecimal price;

    @Column(nullable = false)
    private String unit; // lon, chai, ly, kg, ngay, phan

    @Column(nullable = false)
    private String icon; // fa-beer, fa-utensils, fa-tshirt, fa-motorcycle, etc.

    @Column(length = 1024)
    private String description;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "property_name")
    private String propertyName;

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
