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
@Table("settlements")
public class Settlement {
    @Id
    private Long id;
    private String settlementCode;
    private String hostId;
    private String hostName;
    private String walletCode;
    private LocalDateTime periodStart;
    private LocalDateTime periodEnd;
    private BigDecimal totalGmv;
    private BigDecimal totalCommission;
    private BigDecimal totalTax;
    private BigDecimal amountDue;
    private BigDecimal payoutAmount;
    private String paymentMethod;
    private String settlementType; // HOST_PAYABLE_COMMISSION, PLATFORM_PAYOUT
    private String status; // PENDING, PROCESSING, SETTLED, OVERDUE, REJECTED
    private LocalDateTime dueDate;
    private LocalDateTime paidAt;
    private String note;
    private String bankName;
    private String bankAccount;
    private String bankOwner;
    private String rejectReason;
    private String holdReason;
    private Boolean requiresSeniorApproval;
    private String submittedBy;
    private LocalDateTime submittedAt;
    private String seniorApprovedBy;
    private LocalDateTime seniorApprovedAt;
    private String approvalNote;
    private LocalDateTime createdAt;
}
