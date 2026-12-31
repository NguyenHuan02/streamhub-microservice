package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Column;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("finance_fee_tax_configs")
public class FeeTaxConfig {

    @Id
    private Long id;

    @Column("item_code")
    private String itemCode;

    @Column("item_name")
    private String itemName;

    /** REVENUE | COST_FEE */
    @Column("item_group")
    private String itemGroup;

    @Column("account_code")
    private String accountCode;

    /** CUSTOMER | HOST | PLATFORM | SHARED */
    @Column("payer_type")
    private String payerType;

    @Column("commission_enabled")
    private Boolean commissionEnabled;

    @Column("commission_rate_percent")
    private BigDecimal commissionRatePercent;

    @Column("fixed_fee_amount")
    private BigDecimal fixedFeeAmount;

    @Column("tax_enabled")
    private Boolean taxEnabled;

    /** VAT | NONE | CIT | PIT | WHT | CUSTOM */
    @Column("tax_type")
    private String taxType;

    @Column("tax_rate_percent")
    private BigDecimal taxRatePercent;

    @Column("tax_inclusive")
    private Boolean taxInclusive;

    /** ALL | COMPANY | HOUSEHOLD | INDIVIDUAL */
    @Column("entity_type")
    private String entityType;

    @Column("withholding_required")
    private Boolean withholdingRequired;

    @Column("is_system_core")
    private Boolean isSystemCore;

    @Column("status")
    private String status;

    @Column("description")
    private String description;

    @Column("created_at")
    private LocalDateTime createdAt;

    @Column("updated_at")
    private LocalDateTime updatedAt;
}
