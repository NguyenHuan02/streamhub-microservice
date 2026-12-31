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
@Table("reconciliation_records")
public class ReconciliationRecord {
    @Id
    private Long id;
    private String reconciliationCode;
    private String period;
    private BigDecimal expectedAmount;
    private BigDecimal receivedAmount;
    private BigDecimal difference;
    private String status; // MATCHED, MISMATCH, UNDER_REVIEW, RESOLVED
    private Integer matchedCount;
    private Integer mismatchedCount;
    private String reconciledBy;
    private LocalDateTime reconciledAt;
    private String notes;
}
