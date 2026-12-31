package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("finance_journal_entries")
public class FinanceJournalEntry {
    @Id
    private Long id;
    private String journalCode;
    private String referenceType;
    private String referenceId;
    private String postingType;
    private String description;
    private String status; // POSTED, REVERSED
    private Long reversedByJournalId;
    private BigDecimal totalDebit;
    private BigDecimal totalCredit;
    private String currency;
    private LocalDate postingDate;
    private String createdBy;
    private LocalDateTime createdAt;
}
