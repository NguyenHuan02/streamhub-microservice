package com.streamhub.payment.dto;

import lombok.Data;
import java.math.BigDecimal;

public class FinanceRequests {

    @Data
    public static class CreateSettlementRequest {
        private String hostId;
        private String hostName;
        private String settlementType; // PLATFORM_PAYOUT or HOST_PAYABLE_COMMISSION
        private BigDecimal totalGmv;
        private BigDecimal payoutAmount;
        private BigDecimal amountDue;
        private String paymentMethod; // BANK_TRANSFER, VIETQR, VNPAY
        private String bankName;
        private String bankAccount;
        private String bankOwner;
        private String note;
    }

    @Data
    public static class RejectSettlementRequest {
        private String reason;
    }

    @Data
    public static class UpdateHostBankAccountRequest {
        private String hostName;
        private String bankName;
        private String bankAccount;
        private String bankOwner;
        // Optional Partner Tax Profile fields (Partner Finance Architecture §9.1)
        private String legalName;
        private String entityType; // COMPANY, HOUSEHOLD, INDIVIDUAL
        private String taxCode;
        private String taxAddress;
        private String invoiceEmail;
        // Optional Partner Subscription Plan Change & Auto-Renew Toggle (§8)
        private String subscribePlanCode;
        private Boolean autoRenewSubscription;
    }

    @Data
    public static class ManualLedgerEntryRequest {
        private String hostId;
        private String bookingId;
        private String transactionType; // ADJUSTMENT, REFUND, BOOKING_PAYMENT, HOST_PAYABLE, COMMISSION
        private String direction; // CREDIT or DEBIT
        private BigDecimal amount;
        private BigDecimal taxAmount;
        private String description;
    }

    @Data
    public static class RunReconciliationRequest {
        private String period;
        private String reconciledBy;
        private String notes;
    }

    @Data
    public static class ResolveReconciliationRequest {
        private String resolvedBy;
        private String notes;
    }
}
