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
@Table("subscription_invoices")
public class SubscriptionInvoice {
    @Id
    private Long id;
    private String invoiceCode;
    private Long subscriptionId;
    private String hostId;
    private String hostName;
    private String planCode;
    private BigDecimal amount;
    private BigDecimal taxAmount;
    private BigDecimal totalAmount;
    private String status; // PAID, UNPAID, VOID
    private String billingPeriod;
    private Long journalEntryId;
    private LocalDateTime paidAt;
    private LocalDateTime createdAt;
}
