package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("finance_accounts")
public class FinanceAccount {
    @Id
    private Long id;
    private String accountCode;
    private String accountName;
    private String accountType; // ASSET, LIABILITY, REVENUE, EXPENSE
    private String normalBalance; // DEBIT, CREDIT
    private String currency;
    private String description;
    private Boolean isActive;
}
