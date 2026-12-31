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
@Table("finance_refunds")
public class FinanceRefund {
    @Id
    private Long id;
    private String refundCode;
    private Long paymentId;
    private String paymentTransactionId;
    private String bookingId;
    private String hostId;
    private BigDecimal amount;
    private String currency;
    private String refundType; // FULL, PARTIAL
    private String reason;
    private String status; // PENDING, COMPLETED, FAILED
    private String idempotencyKey;
    private Long journalEntryId;
    private String createdBy;
    private LocalDateTime createdAt;
    private LocalDateTime completedAt;
}
