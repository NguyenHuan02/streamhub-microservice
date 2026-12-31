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
@Table("tax_rules")
public class TaxRule {
    @Id
    private Long id;
    private String taxType; // VAT, SCT, WITHHOLDING
    private BigDecimal ratePercent;
    private Boolean isInclusive;
    private String applicableService; // PLATFORM_COMMISSION, ROOM_SERVICE, SUBSCRIPTION, ALL
    private String entityType; // ALL, COMPANY, HOUSEHOLD, INDIVIDUAL
    private Boolean withholdingRequired;
    private String country;
    private String status; // ACTIVE, INACTIVE
    private LocalDateTime createdAt;
}
