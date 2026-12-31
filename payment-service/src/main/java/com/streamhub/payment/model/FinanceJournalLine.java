package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("finance_journal_lines")
public class FinanceJournalLine {
    @Id
    private Long id;
    private Long journalEntryId;
    private String accountCode;
    private String accountName;
    private String hostId;
    private BigDecimal debit;
    private BigDecimal credit;
    private String currency;
    private String memo;
}
