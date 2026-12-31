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
@Table("host_account_balances")
public class HostAccountBalance {
    @Id
    private Long id;
    private String hostId;
    private String hostName;
    private String walletCode;
    private BigDecimal openingBalance;
    private BigDecimal totalGmv;
    private BigDecimal commissionDue;
    private BigDecimal taxDue;
    private BigDecimal paymentReceived;
    private BigDecimal refundAdjustment;
    private BigDecimal netBalance;
    private BigDecimal availablePayoutBalance;
    private String bankName;
    private String bankAccount;
    private String bankOwner;
    private LocalDateTime debtWarningSentAt;
    private LocalDateTime debtLockDeadline;
    private String debtLockStatus; // CLEAR, WARNING_2D, LOCKED
    private String currency;
    private LocalDateTime updatedAt;
}
