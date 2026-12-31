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
@Table("commission_rules")
public class CommissionRule {
    @Id
    private Long id;
    private String name;
    private String hostId;
    private String commissionType; // PERCENTAGE, FIXED, TIERED
    private BigDecimal ratePercent;
    private BigDecimal fixedFee;
    private String status; // ACTIVE, INACTIVE
    private LocalDateTime createdAt;
}
