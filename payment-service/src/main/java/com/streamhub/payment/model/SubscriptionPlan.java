package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("subscription_plans")
public class SubscriptionPlan {
    @Id
    private Long id;
    private String planCode;
    private String name;
    private BigDecimal monthlyPrice;
    private String currency;
    private Integer maxRooms;
    private Integer maxStaff;
    private String features;
    private String status; // ACTIVE, INACTIVE
    private LocalDateTime createdAt;
}
