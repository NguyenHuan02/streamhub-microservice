package com.streamhub.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class HostFinanceDashboardDTO {
    private String hostId;
    private String hostName;
    private String walletCode;
    private BigDecimal totalBookingValue;
    private BigDecimal totalCommission;
    private BigDecimal commissionVat;
    private BigDecimal amountDue; // Cash booking commissions owed to platform
    private BigDecimal paidAmount;
    private BigDecimal pendingPayment;
    private BigDecimal refundAmount;
    private BigDecimal netEarnings; // Total GMV - Commission - VAT - Refunds

    // 5 Partner Wallet Balance Categories (Partner Finance Architecture §5)
    private BigDecimal pendingBalance;          // Not yet eligible for payout
    private BigDecimal availablePayoutBalance;  // Eligible to withdraw / settle
    private BigDecimal pendingPayoutAmount;     // Processing in PENDING/PROCESSING payout requests
    private BigDecimal reservedBalance;         // Held for ON_HOLD / disputes / risk reserve
    private BigDecimal totalWithdrawnAmount;    // Paid out historically

    private BigDecimal openingBalance;
    private BigDecimal closingBalance;

    // Bank Account & Verification (§13 masked display + verification status)
    private String bankName;
    private String bankAccount;
    private String maskedBankAccount;
    private String bankOwner;
    private String bankVerificationStatus;
    private java.time.LocalDateTime debtWarningSentAt;
    private java.time.LocalDateTime debtLockDeadline;
    private String debtLockStatus;

    // Partner Tax Profile (§9.1 & §11)
    private Map<String, Object> taxProfile;

    // Partner Subscription & Invoices (§8)
    private Map<String, Object> activeSubscription;
    private List<Map<String, Object>> availablePlans;
    private List<Map<String, Object>> subscriptionInvoices;

    // Double-Entry Partner Sub-Ledger (§6 - read-only lines attributable to this partner)
    private List<Map<String, Object>> partnerJournalLines;

    private List<Map<String, Object>> recentTransactions;

    // Platform Split & Daily Payout Schedule + Unified Wallet Transfer History (In from Platform / Out to Bank / Fee Payments)
    private Map<String, Object> payoutPolicy;
    private List<Map<String, Object>> payoutSchedule;
    private List<Map<String, Object>> walletTransferHistory;
}
