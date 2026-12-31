package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "dynamic_price_rules")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DynamicPriceRule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "name")
    private String name;

    @Column(name = "room_type", nullable = false)
    private String roomType;

    @Column(name = "weekday_price", nullable = false)
    private BigDecimal weekdayPrice;

    @Column(name = "weekend_price", nullable = false)
    private BigDecimal weekendPrice;

    @Column(name = "holiday_surcharge_percent", nullable = false)
    private Integer holidaySurchargePercent;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "vat_inclusive")
    private Boolean vatInclusive;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void initValidFlag() {
        if (this.validFlag == null) { this.validFlag = 1; }
    }
}
