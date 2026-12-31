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
@Table("financial_ledger")
public class FinancialLedger {
    @Id
    private Long id;
    private String transactionId;
    private String bookingId;
    private String hostId;
    private String userId;
    private String transactionType;
    private String direction;
    private String currency;
    private BigDecimal amount;
    private BigDecimal taxAmount;
    private BigDecimal netAmount;
    private String status;
    private String referenceType;
    private String referenceId;
    private String description;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
