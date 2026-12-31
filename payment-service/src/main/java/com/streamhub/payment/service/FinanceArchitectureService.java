package com.streamhub.payment.service;

import com.streamhub.payment.model.*;
import com.streamhub.payment.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.r2dbc.core.DatabaseClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * Modular Finance Architecture v1.0 Service:
 * - Double-Entry Accounting Ledger (Immutable Posted Journals, Reversals, Chart of Accounts, Trial Balance, P&L, Balance Sheet)
 * - Subscription Billing & MRR (Plans, Hotel Subscriptions, Invoices)
 * - Customer Payments & Full/Partial Refunds (Cumulative Guard + Idempotency + Balanced Journal)
 * - Daily Settlement Batch Runner & ON_HOLD / Release Controls
 * - Executive Reporting & 10 Architecture KPIs (GMV vs Accounting Revenue separation)
 */
@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class FinanceArchitectureService {

    private final FinanceAccountRepository accountRepository;
    private final FinanceJournalEntryRepository journalEntryRepository;
    private final FinanceJournalLineRepository journalLineRepository;
    private final SubscriptionPlanRepository subscriptionPlanRepository;
    private final HotelSubscriptionRepository hotelSubscriptionRepository;
    private final SubscriptionInvoiceRepository subscriptionInvoiceRepository;
    private final FinanceRefundRepository refundRepository;
    private final PaymentRepository paymentRepository;
    private final SettlementRepository settlementRepository;
    private final HostAccountBalanceRepository balanceRepository;
    private final FinancialLedgerRepository legacyLedgerRepository;
    private final ReconciliationRecordRepository reconciliationRepository;
    private final PlatformSettingsService platformSettingsService;
    private final FeeTaxConfigService feeTaxConfigService;
    private final FinanceNotificationDispatcher notificationDispatcher;
    private final DatabaseClient databaseClient;

    private static BigDecimal nz(BigDecimal v) {
        return v != null ? v : BigDecimal.ZERO;
    }

    // =========================================================================
    // 1. BALANCED DOUBLE-ENTRY JOURNAL POSTING ENGINE (IMMUTABLE)
    // =========================================================================
    public record JournalLineSpec(String accountCode, String accountName, String hostId,
                                  BigDecimal debit, BigDecimal credit, String memo) {}

    @Transactional(rollbackFor = Throwable.class)
    public Mono<FinanceJournalEntry> postBalancedJournal(
            String referenceType,
            String referenceId,
            String postingType,
            String description,
            String createdBy,
            List<JournalLineSpec> lines
    ) {
        if (lines == null || lines.isEmpty()) {
            return Mono.error(new IllegalArgumentException("Bút toán kế toán phải có ít nhất 2 dòng Nợ/Có."));
        }
        BigDecimal totalDebit = lines.stream().map(l -> nz(l.debit())).reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal totalCredit = lines.stream().map(l -> nz(l.credit())).reduce(BigDecimal.ZERO, BigDecimal::add);

        if (totalDebit.compareTo(totalCredit) != 0 || totalDebit.signum() <= 0) {
            return Mono.error(new IllegalStateException(
                    "Bút toán không cân bằng (Debit=" + totalDebit + " != Credit=" + totalCredit + ")"));
        }

        String code = "JE-" + LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE)
                + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();

        FinanceJournalEntry entry = FinanceJournalEntry.builder()
                .journalCode(code)
                .referenceType(referenceType)
                .referenceId(referenceId)
                .postingType(postingType)
                .description(description)
                .status("POSTED")
                .totalDebit(totalDebit)
                .totalCredit(totalCredit)
                .currency("VND")
                .postingDate(LocalDate.now())
                .createdBy(createdBy != null && !createdBy.isBlank() ? createdBy : "SYSTEM")
                .createdAt(LocalDateTime.now())
                .build();

        return journalEntryRepository.save(entry)
                .flatMap(savedEntry -> {
                    List<FinanceJournalLine> dbLines = lines.stream()
                            .map(l -> FinanceJournalLine.builder()
                                    .journalEntryId(savedEntry.getId())
                                    .accountCode(l.accountCode())
                                    .accountName(l.accountName())
                                    .hostId(l.hostId())
                                    .debit(nz(l.debit()))
                                    .credit(nz(l.credit()))
                                    .currency("VND")
                                    .memo(l.memo())
                                    .build())
                            .toList();
                    return journalLineRepository.saveAll(dbLines).then(Mono.just(savedEntry));
                });
    }

    /**
     * Automatically posts balanced double-entry journal when Admin approves a Settlement/Payout.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Mono<FinanceJournalEntry> postSettlementJournal(Settlement s, BigDecimal amount, boolean isPayout) {
        if (amount == null || amount.signum() <= 0) return Mono.empty();
        boolean isWalletCredit = "PLATFORM_WALLET_PAYOUT".equalsIgnoreCase(s.getSettlementType());
        String walletCode = FinanceService.resolveWalletCode(s.getWalletCode(), s.getHostId());
        List<JournalLineSpec> lines;
        String refType;
        String postingType;
        String desc;
        if (isWalletCredit) {
            lines = List.of(
                    new JournalLineSpec("2000", "Hotel Payable", s.getHostId(), amount, BigDecimal.ZERO,
                            "Chuyển công nợ phải trả sang Ví điện tử " + walletCode + " (" + s.getHostName() + ")"),
                    new JournalLineSpec("2040", "Host Electronic Wallet", s.getHostId(), BigDecimal.ZERO, amount,
                            "Ghi có Ví điện tử " + walletCode + " — phiếu " + s.getSettlementCode())
            );
            refType = "HOST_WALLET_CREDIT";
            postingType = "WALLET_CREDITED";
            desc = "Sàn chi trả vào Ví điện tử " + walletCode + " (" + s.getHostName() + ")";
        } else if (isPayout) {
            lines = List.of(
                    new JournalLineSpec("2040", "Host Electronic Wallet", s.getHostId(), amount, BigDecimal.ZERO,
                            "Trừ số dư Ví điện tử " + walletCode + " khi Host rút về ngân hàng"),
                    new JournalLineSpec("1010", "Bank Account", s.getHostId(), BigDecimal.ZERO, amount,
                            "Chuyển khoản rút tiền " + s.getSettlementCode() + " về " + (s.getBankName() != null ? s.getBankName() : "Ngân hàng") + " " + (s.getBankAccount() != null ? s.getBankAccount() : ""))
            );
            refType = "HOTEL_PAYOUT";
            postingType = "PAYOUT_COMPLETED";
            desc = "Giải ngân rút Ví " + walletCode + " → Ngân hàng cho " + s.getHostName();
        } else {
            lines = List.of(
                    new JournalLineSpec("1010", "Bank Account", s.getHostId(), amount, BigDecimal.ZERO,
                            "Nhận tiền hoa hồng từ Host " + s.getHostName()),
                    new JournalLineSpec("1100", "Platform Receivable", s.getHostId(), BigDecimal.ZERO, amount,
                            "Tất toán công nợ phải thu " + s.getSettlementCode())
            );
            refType = "HOST_SETTLEMENT";
            postingType = "RECEIVABLE_COLLECTED";
            desc = "Thu công nợ hoa hồng " + s.getSettlementCode() + " từ " + s.getHostName();
        }
        return postBalancedJournal(refType, s.getSettlementCode(), postingType, desc, "ADMIN", lines);
    }

    /**
     * Immutable Reversal: NEVER deletes/edits posted journals; posts an opposite balanced REVERSAL entry.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> reverseJournal(Long journalId, String reason, String operator) {
        return journalEntryRepository.findById(journalId)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy bút toán #" + journalId)))
                .flatMap(orig -> {
                    if ("REVERSED".equalsIgnoreCase(orig.getStatus())) {
                        return Mono.error(new IllegalStateException("Bút toán " + orig.getJournalCode() + " đã được đảo ngược trước đó."));
                    }
                    return journalLineRepository.findByJournalEntryId(orig.getId()).collectList()
                            .flatMap(origLines -> {
                                List<JournalLineSpec> revLines = origLines.stream()
                                        .map(l -> new JournalLineSpec(
                                                l.getAccountCode(),
                                                l.getAccountName(),
                                                l.getHostId(),
                                                nz(l.getCredit()),
                                                nz(l.getDebit()),
                                                "Đảo bút toán " + orig.getJournalCode() + (reason != null && !reason.isBlank() ? " · " + reason : "")
                                        ))
                                        .toList();
                                String desc = "Bút toán đảo ngược " + orig.getJournalCode()
                                        + (reason != null && !reason.isBlank() ? " — Lý do: " + reason : "");
                                return postBalancedJournal(
                                        orig.getReferenceType(),
                                        orig.getReferenceId(),
                                        "REVERSAL",
                                        desc,
                                        operator != null ? operator : "ADMIN",
                                        revLines
                                ).flatMap(revEntry -> {
                                    orig.setStatus("REVERSED");
                                    orig.setReversedByJournalId(revEntry.getId());
                                    return journalEntryRepository.save(orig)
                                            .map(updatedOrig -> {
                                                Map<String, Object> resp = new LinkedHashMap<>();
                                                resp.put("originalJournal", updatedOrig);
                                                resp.put("reversalJournal", revEntry);
                                                return resp;
                                            });
                                });
                            });
                });
    }

    // =========================================================================
    // 2. CHART OF ACCOUNTS, JOURNALS, TRIAL BALANCE, P&L & BALANCE SHEET
    // =========================================================================
    public Mono<List<Map<String, Object>>> getJournalEntriesWithLines() {
        return getJournalEntriesWithLines(null, null);
    }

    public Mono<List<Map<String, Object>>> getJournalEntriesWithLines(String dateFrom, String dateTo) {
        return Mono.zip(
                journalEntryRepository.findAll().collectList(),
                journalLineRepository.findAll().collectList()
        ).map(tuple -> {
            List<FinanceJournalEntry> entries = tuple.getT1().stream()
                    .filter(e -> FinanceService.matchesDateRange(dateFrom, dateTo, e.getPostingDate(), e.getCreatedAt()))
                    .collect(java.util.stream.Collectors.toList());
            Map<Long, List<FinanceJournalLine>> linesByEntry = new HashMap<>();
            for (FinanceJournalLine l : tuple.getT2()) {
                linesByEntry.computeIfAbsent(l.getJournalEntryId(), k -> new ArrayList<>()).add(l);
            }
            entries.sort(Comparator.comparing(FinanceJournalEntry::getId, Comparator.nullsLast(Comparator.reverseOrder())));
            List<Map<String, Object>> out = new ArrayList<>();
            for (FinanceJournalEntry e : entries) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", e.getId());
                m.put("journalCode", e.getJournalCode());
                m.put("referenceType", e.getReferenceType());
                m.put("referenceId", e.getReferenceId());
                m.put("postingType", e.getPostingType());
                m.put("description", e.getDescription());
                m.put("status", e.getStatus());
                m.put("reversedByJournalId", e.getReversedByJournalId());
                m.put("totalDebit", nz(e.getTotalDebit()));
                m.put("totalCredit", nz(e.getTotalCredit()));
                m.put("balanced", nz(e.getTotalDebit()).compareTo(nz(e.getTotalCredit())) == 0);
                m.put("currency", e.getCurrency());
                m.put("postingDate", e.getPostingDate());
                m.put("createdBy", e.getCreatedBy());
                m.put("createdAt", e.getCreatedAt());
                m.put("lines", linesByEntry.getOrDefault(e.getId(), List.of()));
                out.add(m);
            }
            return out;
        });
    }

    public Mono<Map<String, Object>> getAccountingStatements() {
        return Mono.zip(
                accountRepository.findAll().collectList(),
                journalLineRepository.findAll().collectList(),
                journalEntryRepository.findAll().collectList()
        ).map(tuple -> {
            List<FinanceAccount> accounts = tuple.getT1();
            List<FinanceJournalLine> lines = tuple.getT2();
            List<FinanceJournalEntry> entries = tuple.getT3();

            accounts.sort(Comparator.comparing(FinanceAccount::getAccountCode));

            Map<String, BigDecimal> debitByAcc = new HashMap<>();
            Map<String, BigDecimal> creditByAcc = new HashMap<>();
            for (FinanceJournalLine l : lines) {
                debitByAcc.merge(l.getAccountCode(), nz(l.getDebit()), BigDecimal::add);
                creditByAcc.merge(l.getAccountCode(), nz(l.getCredit()), BigDecimal::add);
            }

            List<Map<String, Object>> trialBalance = new ArrayList<>();
            List<Map<String, Object>> assets = new ArrayList<>();
            List<Map<String, Object>> liabilities = new ArrayList<>();
            List<Map<String, Object>> revenues = new ArrayList<>();
            List<Map<String, Object>> expenses = new ArrayList<>();

            BigDecimal grandDebit = BigDecimal.ZERO;
            BigDecimal grandCredit = BigDecimal.ZERO;
            BigDecimal totalAssets = BigDecimal.ZERO;
            BigDecimal totalLiabilities = BigDecimal.ZERO;
            BigDecimal totalRevenue = BigDecimal.ZERO;
            BigDecimal totalExpense = BigDecimal.ZERO;

            for (FinanceAccount acc : accounts) {
                BigDecimal dr = debitByAcc.getOrDefault(acc.getAccountCode(), BigDecimal.ZERO);
                BigDecimal cr = creditByAcc.getOrDefault(acc.getAccountCode(), BigDecimal.ZERO);
                grandDebit = grandDebit.add(dr);
                grandCredit = grandCredit.add(cr);

                boolean isDebitNormal = "DEBIT".equalsIgnoreCase(acc.getNormalBalance());
                BigDecimal netBalance = isDebitNormal ? dr.subtract(cr) : cr.subtract(dr);

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("accountCode", acc.getAccountCode());
                row.put("accountName", acc.getAccountName());
                row.put("accountType", acc.getAccountType());
                row.put("normalBalance", acc.getNormalBalance());
                row.put("description", acc.getDescription());
                row.put("totalDebit", dr);
                row.put("totalCredit", cr);
                row.put("balance", netBalance);
                trialBalance.add(row);

                switch (acc.getAccountType().toUpperCase()) {
                    case "ASSET" -> {
                        assets.add(row);
                        totalAssets = totalAssets.add(netBalance);
                    }
                    case "LIABILITY" -> {
                        liabilities.add(row);
                        totalLiabilities = totalLiabilities.add(netBalance);
                    }
                    case "REVENUE" -> {
                        revenues.add(row);
                        totalRevenue = totalRevenue.add(netBalance);
                    }
                    case "EXPENSE" -> {
                        expenses.add(row);
                        totalExpense = totalExpense.add(netBalance);
                    }
                }
            }

            BigDecimal netProfit = totalRevenue.subtract(totalExpense);
            boolean isBalanced = grandDebit.compareTo(grandCredit) == 0;

            Map<String, Object> pnl = new LinkedHashMap<>();
            pnl.put("revenues", revenues);
            pnl.put("expenses", expenses);
            pnl.put("totalRevenue", totalRevenue);
            pnl.put("totalExpense", totalExpense);
            pnl.put("netProfit", netProfit);

            Map<String, Object> balanceSheet = new LinkedHashMap<>();
            balanceSheet.put("assets", assets);
            balanceSheet.put("liabilities", liabilities);
            balanceSheet.put("totalAssets", totalAssets);
            balanceSheet.put("totalLiabilities", totalLiabilities);
            balanceSheet.put("retainedEarnings", netProfit);
            balanceSheet.put("liabilitiesPlusEquity", totalLiabilities.add(netProfit));
            balanceSheet.put("equationBalanced", totalAssets.compareTo(totalLiabilities.add(netProfit)) == 0);

            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("trialBalance", trialBalance);
            resp.put("grandDebit", grandDebit);
            resp.put("grandCredit", grandCredit);
            resp.put("isBalanced", isBalanced);
            resp.put("totalJournals", entries.size());
            resp.put("postedJournals", entries.stream().filter(e -> "POSTED".equalsIgnoreCase(e.getStatus())).count());
            resp.put("reversedJournals", entries.stream().filter(e -> "REVERSED".equalsIgnoreCase(e.getStatus())).count());
            resp.put("profitAndLoss", pnl);
            resp.put("balanceSheet", balanceSheet);
            return resp;
        });
    }

    // =========================================================================
    // 3. PAYMENTS & FULL / PARTIAL REFUNDS (CUMULATIVE GUARD + IDEMPOTENCY)
    // =========================================================================
    public Mono<Map<String, Object>> getPaymentsAndRefunds() {
        return getPaymentsAndRefunds(null, null, null, null);
    }

    public Mono<Map<String, Object>> getPaymentsAndRefunds(
            String paymentDateFrom, String paymentDateTo,
            String refundDateFrom, String refundDateTo
    ) {
        return Mono.zip(
                paymentRepository.findAll().collectList(),
                refundRepository.findAll().collectList()
        ).map(tuple -> {
            List<Payment> allPayments = tuple.getT1();
            List<FinanceRefund> allRefunds = tuple.getT2();

            Map<Long, BigDecimal> refundedByPayment = new HashMap<>();
            for (FinanceRefund r : allRefunds) {
                if (!"FAILED".equalsIgnoreCase(r.getStatus())) {
                    refundedByPayment.merge(r.getPaymentId(), nz(r.getAmount()), BigDecimal::add);
                }
            }

            List<Payment> payments = allPayments.stream()
                    .filter(p -> FinanceService.matchesDateRange(paymentDateFrom, paymentDateTo, p.getCreatedAt()))
                    .collect(java.util.stream.Collectors.toList());
            List<FinanceRefund> refunds = allRefunds.stream()
                    .filter(r -> FinanceService.matchesDateRange(refundDateFrom, refundDateTo, r.getCreatedAt()))
                    .collect(java.util.stream.Collectors.toList());

            payments.sort(Comparator.comparing(Payment::getId, Comparator.nullsLast(Comparator.reverseOrder())));
            refunds.sort(Comparator.comparing(FinanceRefund::getId, Comparator.nullsLast(Comparator.reverseOrder())));

            List<Map<String, Object>> paymentRows = new ArrayList<>();
            BigDecimal totalCaptured = BigDecimal.ZERO;
            long successCount = 0;

            for (Payment p : payments) {
                BigDecimal refunded = refundedByPayment.getOrDefault(p.getId(), BigDecimal.ZERO);
                BigDecimal remaining = nz(p.getAmount()).subtract(refunded).max(BigDecimal.ZERO);
                boolean isSuccess = "COMPLETED".equalsIgnoreCase(p.getStatus()) || "CAPTURED".equalsIgnoreCase(p.getStatus()) || "SUCCESS".equalsIgnoreCase(p.getStatus());
                if (isSuccess) {
                    totalCaptured = totalCaptured.add(nz(p.getAmount()));
                    successCount++;
                }

                String gateway = "GATEWAY";
                String ref = (p.getGatewayReference() != null ? p.getGatewayReference() : p.getTransactionId());
                if (ref != null) {
                    String up = ref.toUpperCase();
                    if (up.contains("VNPAY")) gateway = "VNPAY";
                    else if (up.contains("MOMO")) gateway = "MOMO";
                    else if (up.contains("STRIPE") || up.startsWith("CH_")) gateway = "STRIPE";
                    else if (up.contains("QR") || up.contains("VIETQR")) gateway = "VIETQR";
                }

                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", p.getId());
                m.put("transactionId", p.getTransactionId());
                m.put("idempotencyKey", p.getIdempotencyKey());
                m.put("accountId", p.getAccountId());
                m.put("gateway", gateway);
                m.put("gatewayReference", p.getGatewayReference());
                m.put("amount", nz(p.getAmount()));
                m.put("refundedAmount", refunded);
                m.put("refundableRemaining", remaining);
                m.put("currency", p.getCurrency());
                m.put("status", p.getStatus());
                m.put("createdAt", p.getCreatedAt());
                paymentRows.add(m);
            }

            BigDecimal totalRefunded = refunds.stream()
                    .filter(r -> !"FAILED".equalsIgnoreCase(r.getStatus()))
                    .map(r -> nz(r.getAmount()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("payments", paymentRows);
            resp.put("refunds", refunds);
            resp.put("totalCaptured", totalCaptured);
            resp.put("totalRefunded", totalRefunded);
            resp.put("paymentSuccessRate", payments.isEmpty() ? 100.0 : Math.round((successCount * 1000.0) / payments.size()) / 10.0);
            resp.put("refundRate", totalCaptured.signum() > 0
                    ? totalRefunded.multiply(BigDecimal.valueOf(100)).divide(totalCaptured, 2, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO);
            return resp;
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<FinanceRefund> createRefund(Long paymentId, BigDecimal amount, String reason, String idempotencyKey, String operator) {
        if (amount == null || amount.signum() <= 0) {
            return Mono.error(new IllegalArgumentException("Số tiền hoàn phải lớn hơn 0."));
        }
        String idemKey = (idempotencyKey != null && !idempotencyKey.isBlank())
                ? idempotencyKey.trim()
                : "REF-" + paymentId + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

        return refundRepository.findByIdempotencyKey(idemKey)
                .switchIfEmpty(Mono.defer(() ->
                        paymentRepository.findById(paymentId)
                                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy giao dịch thanh toán #" + paymentId)))
                                .flatMap(payment -> refundRepository.findByPaymentId(paymentId).collectList()
                                        .flatMap(existingRefunds -> {
                                            BigDecimal alreadyRefunded = existingRefunds.stream()
                                                    .filter(r -> !"FAILED".equalsIgnoreCase(r.getStatus()))
                                                    .map(r -> nz(r.getAmount()))
                                                    .reduce(BigDecimal.ZERO, BigDecimal::add);
                                            BigDecimal remaining = nz(payment.getAmount()).subtract(alreadyRefunded);
                                            if (amount.compareTo(remaining) > 0) {
                                                return Mono.error(new IllegalStateException(
                                                        "Số tiền hoàn (" + amount + "đ) vượt quá số dư có thể hoàn còn lại (" + remaining + "đ)."));
                                            }
                                            return platformSettingsService.getActiveSettingsEntity().flatMap(settings -> {
                                                BigDecimal commRate = nz(settings.getDefaultCommissionRate());
                                                BigDecimal commReversal = amount.multiply(commRate)
                                                        .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                                                BigDecimal hotelReversal = amount.subtract(commReversal).max(BigDecimal.ZERO);

                                                String refundCode = "RF-" + LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE)
                                                        + "-" + UUID.randomUUID().toString().substring(0, 5).toUpperCase();
                                                String refundType = amount.compareTo(nz(payment.getAmount())) == 0 ? "FULL" : "PARTIAL";

                                                List<JournalLineSpec> lines = new ArrayList<>();
                                                if (hotelReversal.signum() > 0) {
                                                    lines.add(new JournalLineSpec("2000", "Hotel Payable", null, hotelReversal, BigDecimal.ZERO,
                                                            "Hoàn giảm phải trả KS cho " + refundCode));
                                                }
                                                if (commReversal.signum() > 0) {
                                                    lines.add(new JournalLineSpec("4000", "Commission Revenue", null, commReversal, BigDecimal.ZERO,
                                                            "Hoàn giảm doanh thu hoa hồng cho " + refundCode));
                                                }
                                                lines.add(new JournalLineSpec("1010", "Bank Account", null, BigDecimal.ZERO, amount,
                                                        "Hoàn tiền khách hàng (" + refundType + ") qua " + payment.getTransactionId()));

                                                return postBalancedJournal(
                                                        "REFUND",
                                                        refundCode,
                                                        "REFUND_COMPLETED",
                                                        "Hoàn tiền " + refundType + " " + amount + "đ cho GD " + payment.getTransactionId()
                                                                + (reason != null && !reason.isBlank() ? " · " + reason : ""),
                                                        operator != null ? operator : "ADMIN",
                                                        lines
                                                ).flatMap(journal -> {
                                                    LocalDateTime now = LocalDateTime.now();
                                                    FinanceRefund ref = FinanceRefund.builder()
                                                            .refundCode(refundCode)
                                                            .paymentId(payment.getId())
                                                            .paymentTransactionId(payment.getTransactionId())
                                                            .bookingId(payment.getIdempotencyKey())
                                                            .amount(amount)
                                                            .currency(payment.getCurrency() != null ? payment.getCurrency() : "VND")
                                                            .refundType(refundType)
                                                            .reason(reason != null && !reason.isBlank() ? reason : "Hoàn tiền theo chính sách hủy phòng")
                                                            .status("COMPLETED")
                                                            .idempotencyKey(idemKey)
                                                            .journalEntryId(journal.getId())
                                                            .createdBy(operator != null ? operator : "superadmin")
                                                            .createdAt(now)
                                                            .completedAt(now)
                                                            .build();
                                                    return refundRepository.save(ref);
                                                });
                                            });
                                        }))
                ));
    }

    // =========================================================================
    // 4. SUBSCRIPTION BILLING & MRR
    // =========================================================================
    public Mono<Map<String, Object>> getSubscriptionOverview() {
        return getSubscriptionOverview(null, null, null, null);
    }

    public Mono<Map<String, Object>> getSubscriptionOverview(
            String subDateFrom, String subDateTo,
            String invDateFrom, String invDateTo
    ) {
        Mono<Map<String, Integer>> roomCountsMono = databaseClient.sql(
                "SELECT CAST(p.agent_id AS VARCHAR) AS host_id, COUNT(r.id) AS room_count " +
                "FROM properties p LEFT JOIN rooms r ON r.property_id = p.id " +
                "WHERE p.agent_id IS NOT NULL GROUP BY p.agent_id"
        ).map((row, meta) -> Map.entry(
                String.valueOf(row.get("host_id")),
                row.get("room_count") != null ? ((Number) row.get("room_count")).intValue() : 0
        )).all().collectMap(Map.Entry::getKey, Map.Entry::getValue).onErrorReturn(Collections.emptyMap());

        return Mono.zip(
                subscriptionPlanRepository.findAll().collectList(),
                hotelSubscriptionRepository.findAll().collectList(),
                subscriptionInvoiceRepository.findAll().collectList(),
                roomCountsMono
        ).map(tuple -> {
            List<SubscriptionPlan> plans = tuple.getT1();
            List<HotelSubscription> subs = tuple.getT2().stream()
                    .filter(s -> FinanceService.matchesDateRange(subDateFrom, subDateTo, s.getCurrentPeriodStart(), s.getCurrentPeriodEnd(), s.getCreatedAt()))
                    .collect(java.util.stream.Collectors.toList());
            List<SubscriptionInvoice> invoices = tuple.getT3().stream()
                    .filter(inv -> FinanceService.matchesDateRange(invDateFrom, invDateTo, inv.getPaidAt(), inv.getCreatedAt(), inv.getBillingPeriod()))
                    .collect(java.util.stream.Collectors.toList());
            Map<String, Integer> roomCounts = tuple.getT4();

            plans.sort(Comparator.comparing(SubscriptionPlan::getMonthlyPrice));
            subs.sort(Comparator.comparing(HotelSubscription::getMonthlyPrice, Comparator.nullsLast(Comparator.reverseOrder()))
                    .thenComparing(HotelSubscription::getId, Comparator.nullsLast(Comparator.naturalOrder())));
            invoices.sort(Comparator.comparing(SubscriptionInvoice::getId, Comparator.nullsLast(Comparator.reverseOrder())));

            Map<String, SubscriptionPlan> planMap = new HashMap<>();
            for (SubscriptionPlan pl : plans) {
                if (pl.getPlanCode() != null) planMap.put(pl.getPlanCode().toUpperCase(), pl);
            }

            List<Map<String, Object>> enrichedSubs = new ArrayList<>();
            for (HotelSubscription s : subs) {
                SubscriptionPlan pl = s.getPlanCode() != null ? planMap.get(s.getPlanCode().toUpperCase()) : null;
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", s.getId());
                m.put("subscriptionCode", s.getSubscriptionCode());
                m.put("hostId", s.getHostId());
                m.put("hostName", s.getHostName());
                m.put("planCode", s.getPlanCode());
                m.put("planName", pl != null ? pl.getName() : s.getPlanName());
                m.put("monthlyPrice", pl != null ? nz(pl.getMonthlyPrice()) : nz(s.getMonthlyPrice()));
                m.put("maxRooms", pl != null && pl.getMaxRooms() != null ? pl.getMaxRooms() : 20);
                m.put("maxStaff", pl != null && pl.getMaxStaff() != null ? pl.getMaxStaff() : 5);
                m.put("roomsUsed", roomCounts.getOrDefault(s.getHostId(), 0));
                m.put("status", s.getStatus());
                m.put("currentPeriodStart", s.getCurrentPeriodStart());
                m.put("currentPeriodEnd", s.getCurrentPeriodEnd());
                m.put("autoRenew", Boolean.TRUE.equals(s.getAutoRenew()));
                enrichedSubs.add(m);
            }

            BigDecimal mrr = subs.stream()
                    .filter(s -> "ACTIVE".equalsIgnoreCase(s.getStatus()) || "RENEWAL_DUE".equalsIgnoreCase(s.getStatus()))
                    .map(s -> nz(s.getMonthlyPrice()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            long activeCount = subs.stream().filter(s -> "ACTIVE".equalsIgnoreCase(s.getStatus()) && nz(s.getMonthlyPrice()).signum() > 0).count();
            long freeCount = subs.stream().filter(s -> "FREE".equalsIgnoreCase(s.getPlanCode()) || nz(s.getMonthlyPrice()).signum() == 0).count();
            long trialCount = subs.stream().filter(s -> "TRIAL".equalsIgnoreCase(s.getStatus())).count();
            long pastDueCount = subs.stream()
                    .filter(s -> "PAST_DUE".equalsIgnoreCase(s.getStatus()) || "GRACE_PERIOD".equalsIgnoreCase(s.getStatus()))
                    .count();
            long suspendedCount = subs.stream().filter(s -> "SUSPENDED".equalsIgnoreCase(s.getStatus())).count();

            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("plans", plans);
            resp.put("subscriptions", enrichedSubs);
            resp.put("invoices", invoices);
            resp.put("mrr", mrr);
            resp.put("arr", mrr.multiply(BigDecimal.valueOf(12)));
            resp.put("activeCount", activeCount);
            resp.put("freeCount", freeCount);
            resp.put("trialCount", trialCount);
            resp.put("pastDueCount", pastDueCount);
            resp.put("suspendedCount", suspendedCount);
            resp.put("totalHosts", subs.size());
            return resp;
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> syncHostsWithSubscriptions() {
        Mono<List<Map<String, String>>> hostPropsMono = databaseClient.sql(
                "SELECT CAST(agent_id AS VARCHAR) AS host_id, MIN(name) AS prop_name " +
                "FROM properties WHERE agent_id IS NOT NULL GROUP BY agent_id ORDER BY agent_id"
        ).map((row, meta) -> {
            Map<String, String> m = new HashMap<>();
            m.put("hostId", String.valueOf(row.get("host_id")));
            m.put("propName", row.get("prop_name") != null ? String.valueOf(row.get("prop_name")) : ("Host #" + row.get("host_id")));
            return m;
        }).all().collectList();

        return Mono.zip(
                hostPropsMono,
                subscriptionPlanRepository.findAll().collectList(),
                hotelSubscriptionRepository.findAll().collectList(),
                balanceRepository.findAll().collectList()
        ).flatMap(tuple -> {
            List<Map<String, String>> hostProps = tuple.getT1();
            List<SubscriptionPlan> plans = tuple.getT2();
            List<HotelSubscription> existingSubs = tuple.getT3();
            List<HostAccountBalance> existingBalances = tuple.getT4();

            Map<String, SubscriptionPlan> planByCode = new HashMap<>();
            for (SubscriptionPlan p : plans) {
                if (p.getPlanCode() != null) planByCode.put(p.getPlanCode().toUpperCase(), p);
            }
            SubscriptionPlan freePlan = planByCode.getOrDefault("FREE",
                    SubscriptionPlan.builder().planCode("FREE").name("Free").monthlyPrice(BigDecimal.ZERO).maxRooms(20).maxStaff(5).build());

            Set<String> existingSubHosts = new HashSet<>();
            List<HotelSubscription> toUpdateSubs = new ArrayList<>();
            for (HotelSubscription s : existingSubs) {
                existingSubHosts.add(s.getHostId());
                SubscriptionPlan catalog = s.getPlanCode() != null ? planByCode.get(s.getPlanCode().toUpperCase()) : null;
                if (catalog != null && (
                        !Objects.equals(s.getPlanName(), catalog.getName()) ||
                        nz(s.getMonthlyPrice()).compareTo(nz(catalog.getMonthlyPrice())) != 0
                )) {
                    s.setPlanName(catalog.getName());
                    s.setMonthlyPrice(nz(catalog.getMonthlyPrice()));
                    s.setUpdatedAt(LocalDateTime.now());
                    toUpdateSubs.add(s);
                }
            }

            Set<String> existingBalHosts = new HashSet<>();
            for (HostAccountBalance b : existingBalances) {
                existingBalHosts.add(b.getHostId());
            }

            List<HotelSubscription> newSubs = new ArrayList<>();
            List<HostAccountBalance> newBalances = new ArrayList<>();
            LocalDate today = LocalDate.now();
            LocalDateTime now = LocalDateTime.now();

            for (Map<String, String> hp : hostProps) {
                String hid = hp.get("hostId");
                String propName = hp.get("propName");
                if (!existingSubHosts.contains(hid)) {
                    newSubs.add(HotelSubscription.builder()
                            .subscriptionCode("SUB-HTL-" + (hid.length() < 3 ? "0".repeat(3 - hid.length()) + hid : hid))
                            .hostId(hid)
                            .hostName(propName)
                            .planCode(freePlan.getPlanCode())
                            .planName(freePlan.getName())
                            .monthlyPrice(nz(freePlan.getMonthlyPrice()))
                            .currency("VND")
                            .status("ACTIVE")
                            .currentPeriodStart(today)
                            .currentPeriodEnd(today.plusDays(365))
                            .autoRenew(true)
                            .createdAt(now)
                            .updatedAt(now)
                            .build());
                }
                if (!existingBalHosts.contains(hid)) {
                    newBalances.add(HostAccountBalance.builder()
                            .hostId(hid)
                            .hostName(propName)
                            .walletCode(FinanceService.generateWalletCode(hid))
                            .openingBalance(BigDecimal.ZERO)
                            .totalGmv(BigDecimal.ZERO)
                            .commissionDue(BigDecimal.ZERO)
                            .taxDue(BigDecimal.ZERO)
                            .paymentReceived(BigDecimal.ZERO)
                            .refundAdjustment(BigDecimal.ZERO)
                            .netBalance(BigDecimal.ZERO)
                            .availablePayoutBalance(BigDecimal.ZERO)
                            .currency("VND")
                            .updatedAt(now)
                            .build());
                }
            }

            return Flux.fromIterable(toUpdateSubs).flatMap(hotelSubscriptionRepository::save)
                    .thenMany(Flux.fromIterable(newSubs).flatMap(hotelSubscriptionRepository::save))
                    .thenMany(Flux.fromIterable(newBalances).flatMap(balanceRepository::save))
                    .then(Mono.fromSupplier(() -> {
                        Map<String, Object> out = new LinkedHashMap<>();
                        out.put("syncedNewHosts", newSubs.size());
                        out.put("updatedSubscriptions", toUpdateSubs.size());
                        out.put("totalHosts", hostProps.size());
                        return out;
                    }));
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<SubscriptionPlan> saveSubscriptionPlan(SubscriptionPlan plan) {
        if (plan.getPlanCode() == null || plan.getPlanCode().isBlank()) {
            plan.setPlanCode("PLAN_" + UUID.randomUUID().toString().substring(0, 5).toUpperCase());
        } else {
            plan.setPlanCode(plan.getPlanCode().trim().toUpperCase());
        }
        if (plan.getCurrency() == null || plan.getCurrency().isBlank()) plan.setCurrency("VND");
        if (plan.getStatus() == null || plan.getStatus().isBlank()) plan.setStatus("ACTIVE");
        if (plan.getCreatedAt() == null) plan.setCreatedAt(LocalDateTime.now());
        return subscriptionPlanRepository.save(plan);
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<HotelSubscription> createHotelSubscription(String hostId, String hostName, String planCode, String status) {
        return subscriptionPlanRepository.findByPlanCode(planCode.toUpperCase())
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy gói thuê bao: " + planCode)))
                .flatMap(plan -> {
                    String st = (status != null && !status.isBlank()) ? status.toUpperCase() : "ACTIVE";
                    LocalDate today = LocalDate.now();
                    HotelSubscription sub = HotelSubscription.builder()
                            .subscriptionCode("SUB-" + today.format(DateTimeFormatter.BASIC_ISO_DATE) + "-" + UUID.randomUUID().toString().substring(0, 4).toUpperCase())
                            .hostId(hostId)
                            .hostName(hostName != null && !hostName.isBlank() ? hostName : ("Host #" + hostId))
                            .planCode(plan.getPlanCode())
                            .planName(plan.getName())
                            .monthlyPrice(nz(plan.getMonthlyPrice()))
                            .currency("VND")
                            .status(st)
                            .currentPeriodStart(today)
                            .currentPeriodEnd("TRIAL".equals(st) ? today.plusDays(14) : today.plusDays(30))
                            .autoRenew(true)
                            .createdAt(LocalDateTime.now())
                            .updatedAt(LocalDateTime.now())
                            .build();

                    return hotelSubscriptionRepository.save(sub).flatMap(savedSub -> {
                        if ("ACTIVE".equals(st) && nz(savedSub.getMonthlyPrice()).signum() > 0) {
                            return billSubscriptionInvoice(savedSub).thenReturn(savedSub);
                        }
                        return Mono.just(savedSub);
                    });
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<HotelSubscription> updateSubscriptionStatusOrRenew(Long id, String actionOrStatus, String newPlanCode) {
        return updateSubscriptionStatusOrRenew(id, actionOrStatus, newPlanCode, null);
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<HotelSubscription> updateSubscriptionStatusOrRenew(Long id, String actionOrStatus, String newPlanCode, Boolean autoRenewFlag) {
        return hotelSubscriptionRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy gói thuê bao #" + id)))
                .flatMap(sub -> {
                    Mono<HotelSubscription> planChange = Mono.just(sub);
                    if (newPlanCode != null && !newPlanCode.isBlank() && !newPlanCode.equalsIgnoreCase(sub.getPlanCode())) {
                        planChange = subscriptionPlanRepository.findByPlanCode(newPlanCode.toUpperCase())
                                .switchIfEmpty(Mono.error(new IllegalArgumentException("Gói không hợp lệ: " + newPlanCode)))
                                .map(plan -> {
                                    sub.setPlanCode(plan.getPlanCode());
                                    sub.setPlanName(plan.getName());
                                    sub.setMonthlyPrice(nz(plan.getMonthlyPrice()));
                                    return sub;
                                });
                    }
                    return planChange.flatMap(updated -> {
                        String act = actionOrStatus != null ? actionOrStatus.toUpperCase() : "";
                        updated.setUpdatedAt(LocalDateTime.now());
                        if (autoRenewFlag != null) {
                            updated.setAutoRenew(autoRenewFlag);
                        }
                        if ("TOGGLE_AUTO_RENEW".equals(act)) {
                            if (autoRenewFlag == null) {
                                updated.setAutoRenew(!Boolean.TRUE.equals(updated.getAutoRenew()));
                            }
                            return hotelSubscriptionRepository.save(updated);
                        } else if ("RENEW".equals(act)) {
                            updated.setStatus("ACTIVE");
                            LocalDate start = LocalDate.now();
                            updated.setCurrentPeriodStart(start);
                            updated.setCurrentPeriodEnd(start.plusDays(30));
                            return hotelSubscriptionRepository.save(updated)
                                    .flatMap(saved -> nz(saved.getMonthlyPrice()).signum() > 0
                                            ? billSubscriptionInvoice(saved, false).thenReturn(saved)
                                            : Mono.just(saved));
                        } else if (!act.isBlank()) {
                            updated.setStatus(act);
                            return hotelSubscriptionRepository.save(updated);
                        }
                        return hotelSubscriptionRepository.save(updated);
                    });
                });
    }

    /**
     * Background Auto-Job (called by job-service FINANCE_SUBSCRIPTION_AUTO_RENEW):
     * - Scans paid monthly subscriptions whose currentPeriodEnd <= today.
     * - If autoRenew == true: automatically debits (monthlyPrice + VAT) from Host Electronic Wallet if sufficient,
     *   extends 30 days, issues PAID invoice + double-entry journal + ledger entry. If wallet balance is insufficient,
     *   marks PAST_DUE & notifies Host without overdrawing wallet.
     * - If autoRenew == false: does NOT debit wallet; marks RENEWAL_DUE & notifies Host to manually renew.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> runSubscriptionAutoRenewalJob() {
        LocalDate today = LocalDate.now();
        return Mono.zip(
                platformSettingsService.getActiveSettingsEntity()
                        .flatMap(ps -> feeTaxConfigService.getEffectiveTaxRate("SUBSCRIPTION", nz(ps.getVatTaxRate()))),
                hotelSubscriptionRepository.findAll().collectList()
        ).flatMap(tuple -> {
            BigDecimal vatRate = nz(tuple.getT1());
            List<HotelSubscription> duePaidSubs = tuple.getT2().stream()
                    .filter(s -> nz(s.getMonthlyPrice()).signum() > 0)
                    .filter(s -> s.getCurrentPeriodEnd() != null && !s.getCurrentPeriodEnd().isAfter(today))
                    .filter(s -> {
                        String st = s.getStatus() != null ? s.getStatus().toUpperCase() : "";
                        return "ACTIVE".equals(st) || "RENEWAL_DUE".equals(st) || "PAST_DUE".equals(st) || "TRIAL".equals(st);
                    })
                    .toList();

            int scannedCount = duePaidSubs.size();
            int[] autoRenewedCount = {0};
            int[] insufficientWalletCount = {0};
            int[] manualDueCount = {0};
            BigDecimal[] totalCharged = {BigDecimal.ZERO};
            List<Map<String, Object>> details = new ArrayList<>();

            return Flux.fromIterable(duePaidSubs).concatMap(sub -> {
                BigDecimal base = nz(sub.getMonthlyPrice());
                BigDecimal tax = base.multiply(vatRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
                BigDecimal totalCharge = base.add(tax);
                boolean autoOn = Boolean.TRUE.equals(sub.getAutoRenew());

                if (!autoOn) {
                    if (!"RENEWAL_DUE".equalsIgnoreCase(sub.getStatus())) {
                        sub.setStatus("RENEWAL_DUE");
                        sub.setUpdatedAt(LocalDateTime.now());
                        return hotelSubscriptionRepository.save(sub).doOnSuccess(saved -> {
                            manualDueCount[0]++;
                            notificationDispatcher.notifyHostByHostId(
                                    saved.getHostId(),
                                    "SmartStay Billing",
                                    "SUBSCRIPTION_RENEWAL_DUE",
                                    "Gói " + saved.getPlanName() + " đã đến hạn gia hạn",
                                    "Tự động gia hạn đang tắt. Vui lòng vào Tài chính → Gói thuê bao Khách sạn để chủ động gia hạn thêm 30 ngày.",
                                    "/agent"
                            );
                            details.add(Map.of(
                                    "hostId", saved.getHostId(),
                                    "planCode", saved.getPlanCode(),
                                    "result", "MANUAL_RENEWAL_DUE"
                            ));
                        }).then();
                    }
                    manualDueCount[0]++;
                    return Mono.empty();
                }

                // autoRenew == true -> Check Host Electronic Wallet balance
                return balanceRepository.findByHostId(sub.getHostId())
                        .flatMap(bal -> {
                            BigDecimal avail = nz(bal.getAvailablePayoutBalance());
                            String walletCode = (bal.getWalletCode() != null && !bal.getWalletCode().isBlank())
                                    ? bal.getWalletCode()
                                    : ("SSW-H" + sub.getHostId());

                            if (avail.compareTo(totalCharge) < 0) {
                                sub.setStatus("PAST_DUE");
                                sub.setUpdatedAt(LocalDateTime.now());
                                return hotelSubscriptionRepository.save(sub).doOnSuccess(saved -> {
                                    insufficientWalletCount[0]++;
                                    notificationDispatcher.notifyHostByHostId(
                                            saved.getHostId(),
                                            "SmartStay Billing",
                                            "SUBSCRIPTION_LOW_WALLET",
                                            "Ví " + walletCode + " chưa đủ tiền tự động gia hạn gói " + saved.getPlanName(),
                                            String.format("Số dư hiện tại %,dđ chưa đủ thanh toán %,dđ (đã gồm VAT). Vui lòng nạp thêm hoặc tự gia hạn thủ công.",
                                                    avail.longValue(), totalCharge.longValue()),
                                            "/agent"
                                    );
                                    details.add(Map.of(
                                            "hostId", saved.getHostId(),
                                            "planCode", saved.getPlanCode(),
                                            "walletCode", walletCode,
                                            "required", totalCharge,
                                            "available", avail,
                                            "result", "INSUFFICIENT_WALLET"
                                    ));
                                }).then();
                            }

                            // Sufficient balance -> Auto-debit Wallet, extend 30 days, bill invoice + ledger + journal
                            LocalDateTime now = LocalDateTime.now();
                            bal.setAvailablePayoutBalance(avail.subtract(totalCharge).max(BigDecimal.ZERO));
                            bal.setUpdatedAt(now);

                            sub.setStatus("ACTIVE");
                            sub.setCurrentPeriodStart(today);
                            sub.setCurrentPeriodEnd(today.plusDays(30));
                            sub.setUpdatedAt(now);

                            FinancialLedger walletDebit = FinancialLedger.builder()
                                    .transactionId("TX-SUB-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                                    .hostId(sub.getHostId())
                                    .transactionType("SUBSCRIPTION_AUTO_RENEW")
                                    .direction("DEBIT")
                                    .currency("VND")
                                    .amount(totalCharge)
                                    .taxAmount(tax)
                                    .netAmount(base)
                                    .status("SETTLED")
                                    .referenceType("SUBSCRIPTION")
                                    .referenceId(sub.getSubscriptionCode())
                                    .description("Auto-Job tự động trừ Ví " + walletCode + " gia hạn 30 ngày gói " + sub.getPlanName() + " (gồm VAT " + vatRate + "%)")
                                    .createdAt(now)
                                    .updatedAt(now)
                                    .build();

                            return balanceRepository.save(bal)
                                    .then(hotelSubscriptionRepository.save(sub))
                                    .flatMap(savedSub -> billSubscriptionInvoice(savedSub, true)
                                            .then(legacyLedgerRepository.save(walletDebit))
                                            .doOnSuccess(l -> {
                                                autoRenewedCount[0]++;
                                                totalCharged[0] = totalCharged[0].add(totalCharge);
                                                notificationDispatcher.notifyHostByHostId(
                                                        savedSub.getHostId(),
                                                        "SmartStay Billing",
                                                        "SUBSCRIPTION_AUTO_RENEWED",
                                                        "Đã tự động gia hạn gói " + savedSub.getPlanName(),
                                                        String.format("Auto-Job đã trừ %,dđ từ Ví %s để gia hạn gói %s thêm 30 ngày (đến %s).",
                                                                totalCharge.longValue(), walletCode, savedSub.getPlanName(), savedSub.getCurrentPeriodEnd()),
                                                        "/agent"
                                                );
                                                details.add(Map.of(
                                                        "hostId", savedSub.getHostId(),
                                                        "planCode", savedSub.getPlanCode(),
                                                        "walletCode", walletCode,
                                                        "charged", totalCharge,
                                                        "nextPeriodEnd", savedSub.getCurrentPeriodEnd().toString(),
                                                        "result", "AUTO_RENEWED"
                                                ));
                                            }).then());
                        })
                        .switchIfEmpty(Mono.defer(() -> {
                            sub.setStatus("PAST_DUE");
                            sub.setUpdatedAt(LocalDateTime.now());
                            return hotelSubscriptionRepository.save(sub).doOnSuccess(s -> insufficientWalletCount[0]++).then();
                        }));
            }).then(Mono.fromSupplier(() -> {
                int affected = autoRenewedCount[0] + insufficientWalletCount[0] + manualDueCount[0];
                String msg = String.format(
                        "Auto-Job quét %d gói trả phí đến hạn: tự động trừ Ví gia hạn %d KS (tổng %,dđ) · thiếu số dư ví %d KS · tắt auto-renew chờ tự gia hạn %d KS.",
                        scannedCount, autoRenewedCount[0], totalCharged[0].longValue(), insufficientWalletCount[0], manualDueCount[0]
                );
                Map<String, Object> out = new LinkedHashMap<>();
                out.put("scannedCount", scannedCount);
                out.put("affectedCount", affected);
                out.put("autoRenewedCount", autoRenewedCount[0]);
                out.put("insufficientWalletCount", insufficientWalletCount[0]);
                out.put("manualDueCount", manualDueCount[0]);
                out.put("totalCharged", totalCharged[0]);
                out.put("message", msg);
                out.put("details", details);
                return out;
            }));
        });
    }

    private Mono<SubscriptionInvoice> billSubscriptionInvoice(HotelSubscription sub) {
        return billSubscriptionInvoice(sub, false);
    }

    private Mono<SubscriptionInvoice> billSubscriptionInvoice(HotelSubscription sub, boolean debitedFromWallet) {
        return platformSettingsService.getActiveSettingsEntity()
                .flatMap(settings -> feeTaxConfigService.getEffectiveTaxRate("SUBSCRIPTION", nz(settings.getVatTaxRate())))
                .flatMap(vatRate -> {
            BigDecimal base = nz(sub.getMonthlyPrice());
            BigDecimal tax = vatRate.signum() > 0
                    ? base.multiply(vatRate).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO;
            BigDecimal total = base.add(tax);
            String invCode = "SUB-INV-" + LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE)
                    + "-" + UUID.randomUUID().toString().substring(0, 4).toUpperCase();

            List<JournalLineSpec> lines = new ArrayList<>();
            lines.add(new JournalLineSpec(
                    debitedFromWallet ? "2000" : "1010",
                    debitedFromWallet ? "Hotel Payable / Host Wallet" : "Bank Account",
                    sub.getHostId(),
                    total,
                    BigDecimal.ZERO,
                    (debitedFromWallet ? "Auto-Job trừ Ví Host gia hạn gói " : "Thu phí gói thuê bao ") + sub.getPlanName() + " (" + invCode + ")"
            ));
            lines.add(new JournalLineSpec("4010", "Subscription Revenue", sub.getHostId(), BigDecimal.ZERO, base,
                    "Ghi nhận doanh thu gói " + sub.getPlanName()));
            if (tax.signum() > 0) {
                lines.add(new JournalLineSpec("2020", "Tax Payable", sub.getHostId(), BigDecimal.ZERO, tax,
                        "Thuế VAT " + vatRate + "% gói thuê bao"));
            }

            return postBalancedJournal(
                    "SUBSCRIPTION_INVOICE",
                    invCode,
                    "SUBSCRIPTION_REVENUE",
                    (debitedFromWallet ? "Auto-Job gia hạn thuê bao " : "Thu phí thuê bao ") + sub.getPlanName() + " cho " + sub.getHostName(),
                    debitedFromWallet ? "AUTO_JOB" : "ADMIN",
                    lines
            ).flatMap(je -> {
                LocalDateTime now = LocalDateTime.now();
                SubscriptionInvoice inv = SubscriptionInvoice.builder()
                        .invoiceCode(invCode)
                        .subscriptionId(sub.getId())
                        .hostId(sub.getHostId())
                        .hostName(sub.getHostName())
                        .planCode(sub.getPlanCode())
                        .amount(base)
                        .taxAmount(tax)
                        .totalAmount(total)
                        .status("PAID")
                        .billingPeriod(LocalDate.now().format(DateTimeFormatter.ofPattern("MM/yyyy")))
                        .journalEntryId(je.getId())
                        .paidAt(now)
                        .createdAt(now)
                        .build();
                return subscriptionInvoiceRepository.save(inv);
            });
        });
    }

    // =========================================================================
    // 5. DAILY SETTLEMENT BATCH ENGINE & ON_HOLD / RELEASE CONTROLS
    // =========================================================================
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> runDailySettlementBatch() {
        return Mono.zip(
                balanceRepository.findAll().collectList(),
                settlementRepository.findAll().collectList()
        ).flatMap(tuple -> {
            List<HostAccountBalance> balances = tuple.getT1();
            List<Settlement> existing = tuple.getT2();

            // NOTE: Host bank withdrawals (PLATFORM_PAYOUT) are 100% self-service by the Host (instant, no Admin batch/approval).
            // Daily Settlement Batch only summarizes unpaid cash-booking commission receivables (HOST_PAYABLE_COMMISSION) for Hosts with netBalance >= 50,000 VND.
            Set<String> hostsWithOpenReceivable = new HashSet<>();
            for (Settlement s : existing) {
                if ("HOST_PAYABLE_COMMISSION".equalsIgnoreCase(s.getSettlementType())
                        && ("PENDING".equalsIgnoreCase(s.getStatus()) || "OVERDUE".equalsIgnoreCase(s.getStatus()) || "ON_HOLD".equalsIgnoreCase(s.getStatus()))) {
                    hostsWithOpenReceivable.add(s.getHostId());
                }
            }

            List<Settlement> toCreate = new ArrayList<>();
            LocalDateTime now = LocalDateTime.now();
            String dateTag = LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE);

            for (HostAccountBalance b : balances) {
                BigDecimal debtDue = nz(b.getNetBalance());
                if (debtDue.compareTo(BigDecimal.valueOf(50000)) >= 0 && !hostsWithOpenReceivable.contains(b.getHostId())) {
                    Settlement s = Settlement.builder()
                            .settlementCode("ST-FEE-" + dateTag + "-H" + b.getHostId())
                            .hostId(b.getHostId())
                            .hostName(b.getHostName() != null ? b.getHostName() : ("Host #" + b.getHostId()))
                            .walletCode(b.getWalletCode())
                            .periodStart(now.minusDays(1))
                            .periodEnd(now)
                            .totalGmv(nz(b.getTotalGmv()))
                            .totalCommission(nz(b.getCommissionDue()))
                            .totalTax(nz(b.getTaxDue()))
                            .amountDue(debtDue)
                            .payoutAmount(BigDecimal.ZERO)
                            .paymentMethod("VIETQR")
                            .settlementType("HOST_PAYABLE_COMMISSION")
                            .status("PENDING")
                            .dueDate(now.plusDays(3))
                            .bankName(b.getBankName())
                            .bankAccount(b.getBankAccount())
                            .bankOwner(b.getBankOwner() != null ? b.getBankOwner() : b.getHostName())
                            .note("Phiếu tổng hợp công nợ phí sàn tự động (" + LocalDate.now() + ") · Rút Ví → Ngân hàng do Host chủ động thực hiện")
                            .createdAt(now)
                            .build();
                    toCreate.add(s);
                }
            }

            if (toCreate.isEmpty()) {
                Map<String, Object> resp = new LinkedHashMap<>();
                resp.put("createdCount", 0);
                resp.put("skippedOpenHosts", hostsWithOpenReceivable.size());
                resp.put("message", "Không có khoản công nợ phí sàn mới cần lập phiếu (tiền rút Ví → Ngân hàng do Host tự thực hiện tức thì).");
                resp.put("settlements", List.of());
                return Mono.just(resp);
            }

            return settlementRepository.saveAll(toCreate).collectList().map(saved -> {
                Map<String, Object> resp = new LinkedHashMap<>();
                resp.put("createdCount", saved.size());
                resp.put("skippedOpenHosts", hostsWithOpenReceivable.size());
                resp.put("message", "Đã lập " + saved.size() + " phiếu tổng hợp công nợ phí sàn thành công.");
                resp.put("settlements", saved);
                return resp;
            });
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> holdSettlement(Long id, String reason) {
        return settlementRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy phiếu quyết toán #" + id)))
                .flatMap(s -> {
                    if ("SETTLED".equalsIgnoreCase(s.getStatus())) {
                        return Mono.error(new IllegalStateException("Không thể tạm giữ phiếu đã tất toán."));
                    }
                    s.setStatus("ON_HOLD");
                    s.setHoldReason(reason != null && !reason.isBlank() ? reason : "Tạm giữ chờ kiểm tra đối soát / tranh chấp");
                    return settlementRepository.save(s);
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> releaseSettlementHold(Long id) {
        return settlementRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy phiếu quyết toán #" + id)))
                .flatMap(s -> {
                    if (!"ON_HOLD".equalsIgnoreCase(s.getStatus())) {
                        return Mono.just(s);
                    }
                    s.setStatus("PENDING");
                    s.setHoldReason(null);
                    return settlementRepository.save(s);
                });
    }

    // =========================================================================
    // 6. EXECUTIVE ARCHITECTURE OVERVIEW (ALL 10 KPIs FROM SECTION 15)
    // =========================================================================
    public Mono<Map<String, Object>> getExecutiveOverview() {
        return Mono.zip(
                Mono.zip(
                        legacyLedgerRepository.findAll().collectList(),
                        settlementRepository.findAll().collectList(),
                        balanceRepository.findAll().collectList(),
                        reconciliationRepository.findAll().collectList()
                ),
                Mono.zip(
                        getAccountingStatements(),
                        getPaymentsAndRefunds(),
                        getSubscriptionOverview()
                )
        ).map(outer -> {
            var core = outer.getT1();
            var ext = outer.getT2();

            List<FinancialLedger> ledgers = core.getT1();
            List<Settlement> settlements = core.getT2();
            List<HostAccountBalance> balances = core.getT3();
            List<ReconciliationRecord> recs = core.getT4();

            Map<String, Object> accounting = ext.getT1();
            Map<String, Object> payRefund = ext.getT2();
            Map<String, Object> subOverview = ext.getT3();

            // GMV (Intermediary volume — strictly separate from accounting revenue!)
            BigDecimal gmvFromBalances = balances.stream().map(b -> nz(b.getTotalGmv())).reduce(BigDecimal.ZERO, BigDecimal::add);
            BigDecimal gmvFromLedger = ledgers.stream()
                    .filter(l -> "BOOKING_PAYMENT".equalsIgnoreCase(l.getTransactionType()))
                    .map(l -> nz(l.getAmount())).reduce(BigDecimal.ZERO, BigDecimal::add);
            BigDecimal totalGmv = gmvFromBalances.max(gmvFromLedger);

            // Accounting Commission Revenue & Net Revenue
            BigDecimal commissionFromBalances = balances.stream().map(b -> nz(b.getCommissionDue())).reduce(BigDecimal.ZERO, BigDecimal::add);
            BigDecimal subscriptionMrr = (BigDecimal) subOverview.getOrDefault("mrr", BigDecimal.ZERO);
            BigDecimal netRevenue = commissionFromBalances.add(subscriptionMrr);

            BigDecimal takeRatePct = totalGmv.signum() > 0
                    ? commissionFromBalances.multiply(BigDecimal.valueOf(100)).divide(totalGmv, 2, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO;

            // Hotel Payable & Pending Payout
            BigDecimal hotelPayable = balances.stream().map(b -> nz(b.getAvailablePayoutBalance())).reduce(BigDecimal.ZERO, BigDecimal::add);
            BigDecimal pendingPayout = settlements.stream()
                    .filter(s -> "PLATFORM_PAYOUT".equalsIgnoreCase(s.getSettlementType())
                            && ("PENDING".equalsIgnoreCase(s.getStatus()) || "ON_HOLD".equalsIgnoreCase(s.getStatus())))
                    .map(s -> nz(s.getPayoutAmount()).signum() > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            long onHoldCount = settlements.stream().filter(s -> "ON_HOLD".equalsIgnoreCase(s.getStatus())).count();

            // Reconciliation Accuracy (%)
            long totalMatchedItems = recs.stream().mapToLong(r -> r.getMatchedCount() != null ? r.getMatchedCount() : 0).sum();
            long totalMismatchedItems = recs.stream().mapToLong(r -> r.getMismatchedCount() != null ? r.getMismatchedCount() : 0).sum();
            long totalReconItems = totalMatchedItems + totalMismatchedItems;
            double reconciliationAccuracy = totalReconItems > 0
                    ? Math.round((totalMatchedItems * 1000.0) / totalReconItems) / 10.0
                    : 100.0;

            Map<String, Object> kpis = new LinkedHashMap<>();
            kpis.put("gmv", totalGmv);
            kpis.put("takeRatePct", takeRatePct);
            kpis.put("commissionRevenue", commissionFromBalances);
            kpis.put("subscriptionMrr", subscriptionMrr);
            kpis.put("netRevenue", netRevenue);
            kpis.put("hotelPayable", hotelPayable);
            kpis.put("pendingPayout", pendingPayout);
            kpis.put("onHoldSettlementCount", onHoldCount);
            kpis.put("refundRatePct", payRefund.get("refundRate"));
            kpis.put("paymentSuccessRatePct", payRefund.get("paymentSuccessRate"));
            kpis.put("reconciliationAccuracyPct", reconciliationAccuracy);
            kpis.put("totalMatchedItems", totalMatchedItems);
            kpis.put("totalMismatchedItems", totalMismatchedItems);

            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("kpis", kpis);
            resp.put("accounting", accounting);
            resp.put("subscriptionStats", Map.of(
                    "mrr", subscriptionMrr,
                    "arr", subOverview.get("arr"),
                    "activeCount", subOverview.get("activeCount"),
                    "trialCount", subOverview.get("trialCount"),
                    "pastDueCount", subOverview.get("pastDueCount")
            ));
            resp.put("paymentStats", Map.of(
                    "totalCaptured", payRefund.get("totalCaptured"),
                    "totalRefunded", payRefund.get("totalRefunded"),
                    "paymentSuccessRate", payRefund.get("paymentSuccessRate"),
                    "refundRate", payRefund.get("refundRate")
            ));
            return resp;
        });
    }

    // =========================================================================
    // 7. PLATFORM BANK STATEMENT (SAO KÊ CHUYỂN / NHẬN TIỀN NGÂN HÀNG SÀN)
    // =========================================================================
    public Mono<Map<String, Object>> getPlatformBankStatement(
            String dateFrom, String dateTo, String directionFilter, String categoryFilter
    ) {
        return Mono.zip(
                paymentRepository.findAll().collectList(),
                refundRepository.findAll().collectList(),
                settlementRepository.findAll().collectList(),
                subscriptionInvoiceRepository.findAll().collectList(),
                balanceRepository.findAll().collectList(),
                journalLineRepository.findAll().collectList()
        ).map(tuple -> {
            List<Payment> payments = tuple.getT1();
            List<FinanceRefund> refunds = tuple.getT2();
            List<Settlement> settlements = tuple.getT3();
            List<SubscriptionInvoice> invoices = tuple.getT4();
            List<HostAccountBalance> balances = tuple.getT5();
            List<FinanceJournalLine> journalLines = tuple.getT6();

            Map<String, HostAccountBalance> balMap = new HashMap<>();
            BigDecimal totalHostWalletsAvailable = BigDecimal.ZERO;
            BigDecimal totalHostPendingReceivable = BigDecimal.ZERO;
            for (HostAccountBalance b : balances) {
                if (b.getHostId() != null) balMap.put(b.getHostId(), b);
                totalHostWalletsAvailable = totalHostWalletsAvailable.add(nz(b.getAvailablePayoutBalance()));
                totalHostPendingReceivable = totalHostPendingReceivable.add(nz(b.getNetBalance()));
            }

            BigDecimal vatTaxReserve = BigDecimal.ZERO;
            BigDecimal platformOwnedRevenue = BigDecimal.ZERO;
            for (FinanceJournalLine jl : journalLines) {
                String code = jl.getAccountCode() != null ? jl.getAccountCode().trim() : "";
                if ("2020".equals(code)) {
                    vatTaxReserve = vatTaxReserve.add(nz(jl.getCredit())).subtract(nz(jl.getDebit()));
                } else if ("4000".equals(code) || "4010".equals(code) || "4020".equals(code)) {
                    platformOwnedRevenue = platformOwnedRevenue.add(nz(jl.getCredit())).subtract(nz(jl.getDebit()));
                }
            }
            vatTaxReserve = vatTaxReserve.max(BigDecimal.ZERO);
            platformOwnedRevenue = platformOwnedRevenue.max(BigDecimal.ZERO);

            List<Map<String, Object>> rawRows = new ArrayList<>();

            // 1. Customer Online Payments -> IN to Platform Bank
            for (Payment p : payments) {
                BigDecimal amt = nz(p.getAmount());
                if (amt.signum() <= 0) continue;
                String st = p.getStatus() != null ? p.getStatus().toUpperCase() : "PENDING";
                boolean settled = "COMPLETED".equals(st) || "CAPTURED".equals(st) || "SUCCESS".equals(st);
                String gw = "GATEWAY";
                String ref = p.getGatewayReference() != null ? p.getGatewayReference() : p.getTransactionId();
                if (ref != null) {
                    String up = ref.toUpperCase();
                    if (up.contains("VNPAY")) gw = "VNPay";
                    else if (up.contains("MOMO")) gw = "MoMo";
                    else if (up.contains("STRIPE") || up.startsWith("CH_")) gw = "Stripe";
                    else if (up.contains("QR")) gw = "VietQR";
                }

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("id", "PAY-" + p.getId());
                row.put("code", p.getTransactionId() != null ? p.getTransactionId() : ("PAY-" + p.getId()));
                row.put("referenceCode", p.getGatewayReference() != null ? p.getGatewayReference() : p.getIdempotencyKey());
                row.put("direction", "IN");
                row.put("category", "CUSTOMER_PAYMENT");
                row.put("categoryLabel", "Thu tiền Khách đặt phòng Online");
                row.put("counterpartyName", p.getAccountId() != null ? ("Tài khoản #" + p.getAccountId()) : "Khách lưu trú");
                row.put("sourceLabel", "Khách hàng · Cổng " + gw);
                row.put("destinationLabel", "Quỹ Sàn SmartStay (SSW-PLATFORM-1010)");
                row.put("paymentMethod", gw.toUpperCase());
                row.put("amount", amt);
                row.put("grossAmount", amt);
                row.put("deductionAmount", BigDecimal.ZERO);
                row.put("status", settled ? "SETTLED" : st);
                row.put("affectsBalance", settled);
                row.put("note", "Thanh toán đặt phòng Online qua " + gw + (p.getGatewayReference() != null ? (" · Ref: " + p.getGatewayReference()) : ""));
                row.put("createdAt", p.getCreatedAt() != null ? p.getCreatedAt().toString() : null);
                row.put("completedAt", settled && p.getCreatedAt() != null ? p.getCreatedAt().toString() : null);
                rawRows.add(row);
            }

            // 2. Customer Refunds -> OUT from Platform Bank
            for (FinanceRefund r : refunds) {
                BigDecimal amt = nz(r.getAmount());
                if (amt.signum() <= 0) continue;
                String st = r.getStatus() != null ? r.getStatus().toUpperCase() : "PENDING";
                boolean settled = "COMPLETED".equals(st) || "SETTLED".equals(st) || "SUCCESS".equals(st);

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("id", "REF-" + r.getId());
                row.put("code", r.getRefundCode() != null ? r.getRefundCode() : ("REF-" + r.getId()));
                row.put("referenceCode", r.getPaymentTransactionId());
                row.put("direction", "OUT");
                row.put("category", "CUSTOMER_REFUND");
                row.put("categoryLabel", "Hoàn tiền cho Khách (" + (r.getRefundType() != null ? r.getRefundType() : "REFUND") + ")");
                row.put("counterpartyName", r.getBookingId() != null ? ("Đơn " + r.getBookingId()) : "Khách hàng");
                row.put("sourceLabel", "Quỹ Sàn SmartStay (SSW-PLATFORM-1010)");
                row.put("destinationLabel", "Khách hàng · Hoàn GD " + (r.getPaymentTransactionId() != null ? r.getPaymentTransactionId() : ""));
                row.put("paymentMethod", "GATEWAY_REFUND");
                row.put("amount", amt);
                row.put("grossAmount", amt);
                row.put("deductionAmount", BigDecimal.ZERO);
                row.put("status", settled ? "SETTLED" : st);
                row.put("affectsBalance", settled);
                row.put("note", r.getReason() != null && !r.getReason().isBlank() ? r.getReason() : "Hoàn tiền giao dịch khách hàng");
                row.put("createdAt", r.getCreatedAt() != null ? r.getCreatedAt().toString() : null);
                row.put("completedAt", r.getCompletedAt() != null ? r.getCompletedAt().toString() : null);
                rawRows.add(row);
            }

            // 3. Settlements: Host Bank Withdrawals (OUT), Host Fee Payments (IN), Platform->Wallet Allocations (INTERNAL)
            for (Settlement s : settlements) {
                BigDecimal amt = nz(s.getPayoutAmount()).signum() > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue());
                if (amt.signum() <= 0) continue;
                String sType = s.getSettlementType() != null ? s.getSettlementType().toUpperCase() : "";
                String sStatus = s.getStatus() != null ? s.getStatus().toUpperCase() : "PENDING";
                boolean settled = "SETTLED".equals(sStatus) || "PAID".equals(sStatus) || "COMPLETED".equals(sStatus);
                HostAccountBalance hb = s.getHostId() != null ? balMap.get(s.getHostId()) : null;
                String hostName = s.getHostName() != null && !s.getHostName().isBlank()
                        ? s.getHostName()
                        : (hb != null && hb.getHostName() != null ? hb.getHostName() : ("Host #" + s.getHostId()));
                String wCode = s.getWalletCode() != null && !s.getWalletCode().isBlank()
                        ? s.getWalletCode()
                        : FinanceService.resolveWalletCode(hb != null ? hb.getWalletCode() : null, s.getHostId());

                String dir;
                String cat;
                String catLbl;
                String srcLbl;
                String dstLbl;
                boolean affectsBank;

                if ("PLATFORM_PAYOUT".equals(sType)) {
                    dir = "OUT";
                    cat = "HOST_BANK_WITHDRAWAL";
                    catLbl = "Giải ngân Host rút Ví → Ngân hàng";
                    srcLbl = "Quỹ Sàn SmartStay (SSW-PLATFORM-1010)";
                    dstLbl = hostName + " · " + (s.getBankName() != null && !s.getBankName().isBlank() ? s.getBankName() : "Ngân hàng Host")
                            + (s.getBankAccount() != null && !s.getBankAccount().isBlank() ? (" · " + s.getBankAccount()) : "");
                    affectsBank = settled;
                } else if ("PLATFORM_WALLET_PAYOUT".equals(sType)) {
                    dir = "INTERNAL";
                    cat = "PLATFORM_TO_HOST_WALLET";
                    catLbl = "Chi trả Quỹ giữ hộ → Ví Host (TK 2000→2040)";
                    srcLbl = "Quỹ giữ hộ Host (TK 2000)";
                    dstLbl = hostName + " · Ví " + wCode;
                    affectsBank = false;
                } else {
                    boolean isAutoWalletDebit = "HOST_WALLET_AUTO_DEBIT".equalsIgnoreCase(s.getPaymentMethod());
                    dir = isAutoWalletDebit ? "INTERNAL" : "IN";
                    cat = "HOST_COMMISSION_PAYMENT";
                    catLbl = isAutoWalletDebit ? "Tự động trừ nợ từ Ví Host (TK 2040→4000)" : "Host nộp Hoa hồng & VAT về Sàn";
                    srcLbl = isAutoWalletDebit ? (hostName + " · Ví " + wCode) : (hostName + " · " + (s.getPaymentMethod() != null ? s.getPaymentMethod() : "VietQR"));
                    dstLbl = "Quỹ Sàn SmartStay (SSW-PLATFORM-1010)";
                    affectsBank = settled && !isAutoWalletDebit;
                }

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("id", "ST-" + s.getId());
                row.put("code", s.getSettlementCode() != null ? s.getSettlementCode() : ("ST-" + s.getId()));
                row.put("referenceCode", wCode);
                row.put("hostId", s.getHostId());
                row.put("direction", dir);
                row.put("category", cat);
                row.put("categoryLabel", catLbl);
                row.put("counterpartyName", hostName);
                row.put("sourceLabel", srcLbl);
                row.put("destinationLabel", dstLbl);
                row.put("paymentMethod", s.getPaymentMethod() != null ? s.getPaymentMethod() : "BANK_TRANSFER");
                row.put("amount", amt);
                row.put("grossAmount", nz(s.getTotalGmv()).signum() > 0 ? nz(s.getTotalGmv()) : amt);
                row.put("deductionAmount", nz(s.getTotalCommission()).add(nz(s.getTotalTax())));
                row.put("status", sStatus);
                row.put("affectsBalance", affectsBank);
                row.put("note", s.getNote() != null && !s.getNote().isBlank() ? s.getNote() : catLbl);
                row.put("createdAt", s.getCreatedAt() != null ? s.getCreatedAt().toString() : null);
                row.put("completedAt", s.getPaidAt() != null ? s.getPaidAt().toString() : null);
                rawRows.add(row);
            }

            // 4. Paid Subscription Invoices -> IN to Platform Bank
            for (SubscriptionInvoice inv : invoices) {
                BigDecimal amt = nz(inv.getTotalAmount()).signum() > 0 ? nz(inv.getTotalAmount()) : nz(inv.getAmount());
                if (amt.signum() <= 0) continue;
                String st = inv.getStatus() != null ? inv.getStatus().toUpperCase() : "PENDING";
                boolean settled = "PAID".equals(st) || "SETTLED".equals(st);

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("id", "SUB-" + inv.getId());
                row.put("code", inv.getInvoiceCode() != null ? inv.getInvoiceCode() : ("SUB-" + inv.getId()));
                row.put("referenceCode", inv.getBillingPeriod());
                row.put("hostId", inv.getHostId());
                row.put("direction", "IN");
                row.put("category", "SUBSCRIPTION_BILLING");
                row.put("categoryLabel", "Thu phí Gói thuê bao KS (" + (inv.getPlanCode() != null ? inv.getPlanCode() : "SaaS") + ")");
                row.put("counterpartyName", inv.getHostName() != null ? inv.getHostName() : ("Host #" + inv.getHostId()));
                row.put("sourceLabel", (inv.getHostName() != null ? inv.getHostName() : ("Host #" + inv.getHostId())) + " · Kỳ " + (inv.getBillingPeriod() != null ? inv.getBillingPeriod() : ""));
                row.put("destinationLabel", "Quỹ Sàn SmartStay (SSW-PLATFORM-1010)");
                row.put("paymentMethod", "SUBSCRIPTION");
                row.put("amount", amt);
                row.put("grossAmount", nz(inv.getAmount()));
                row.put("deductionAmount", nz(inv.getTaxAmount()));
                row.put("status", settled ? "SETTLED" : st);
                row.put("affectsBalance", settled);
                row.put("note", "Thanh toán gói thuê bao " + (inv.getPlanCode() != null ? inv.getPlanCode() : "") + " kỳ " + (inv.getBillingPeriod() != null ? inv.getBillingPeriod() : ""));
                LocalDateTime dt = inv.getPaidAt() != null ? inv.getPaidAt() : inv.getCreatedAt();
                row.put("createdAt", dt != null ? dt.toString() : null);
                row.put("completedAt", inv.getPaidAt() != null ? inv.getPaidAt().toString() : null);
                rawRows.add(row);
            }

            // Sort ASC chronologically to compute exact Forward Running Bank Balance (balanceBefore -> balanceAfter)
            rawRows.sort((a, b) -> {
                String ca = a.get("createdAt") != null ? String.valueOf(a.get("createdAt")) : "";
                String cb = b.get("createdAt") != null ? String.valueOf(b.get("createdAt")) : "";
                int cmp = ca.compareTo(cb);
                if (cmp != 0) return cmp;
                return String.valueOf(a.getOrDefault("id", "")).compareTo(String.valueOf(b.getOrDefault("id", "")));
            });

            BigDecimal runningBankBalance = BigDecimal.ZERO;
            BigDecimal totalCreditIn = BigDecimal.ZERO;
            BigDecimal totalDebitOut = BigDecimal.ZERO;
            BigDecimal totalInternalAllocated = BigDecimal.ZERO;

            for (Map<String, Object> row : rawRows) {
                BigDecimal amt = row.get("amount") instanceof BigDecimal bd ? bd : BigDecimal.ZERO;
                String dir = String.valueOf(row.getOrDefault("direction", ""));
                boolean affects = Boolean.TRUE.equals(row.get("affectsBalance"));

                BigDecimal balBefore = runningBankBalance;
                BigDecimal balAfter = runningBankBalance;

                if (affects) {
                    if ("IN".equals(dir)) {
                        balAfter = balBefore.add(amt);
                        totalCreditIn = totalCreditIn.add(amt);
                    } else if ("OUT".equals(dir)) {
                        balAfter = balBefore.subtract(amt);
                        totalDebitOut = totalDebitOut.add(amt);
                    }
                    runningBankBalance = balAfter;
                } else if ("INTERNAL".equals(dir) && "SETTLED".equalsIgnoreCase(String.valueOf(row.getOrDefault("status", "")))) {
                    totalInternalAllocated = totalInternalAllocated.add(amt);
                }

                row.put("balanceBefore", balBefore);
                row.put("balanceAfter", balAfter);
                row.put("currency", "VND");
            }

            // Reverse to DESC (newest first) for presentation
            Collections.reverse(rawRows);

            // Apply backend filters (dateFrom/dateTo, direction, category) AFTER computing true historical running balances!
            String dirFlt = directionFilter != null ? directionFilter.trim().toUpperCase() : "";
            String catFlt = categoryFilter != null ? categoryFilter.trim().toUpperCase() : "";

            List<Map<String, Object>> filtered = rawRows.stream()
                    .filter(r -> FinanceService.matchesDateRange(dateFrom, dateTo, r.get("createdAt"), r.get("completedAt")))
                    .filter(r -> dirFlt.isEmpty() || "ALL".equals(dirFlt) || dirFlt.equalsIgnoreCase(String.valueOf(r.getOrDefault("direction", ""))))
                    .filter(r -> catFlt.isEmpty() || "ALL".equals(catFlt) || catFlt.equalsIgnoreCase(String.valueOf(r.getOrDefault("category", ""))))
                    .toList();

            BigDecimal periodCreditIn = BigDecimal.ZERO;
            BigDecimal periodDebitOut = BigDecimal.ZERO;
            BigDecimal periodInternal = BigDecimal.ZERO;
            for (Map<String, Object> r : filtered) {
                BigDecimal amt = r.get("amount") instanceof BigDecimal bd ? bd : BigDecimal.ZERO;
                String dir = String.valueOf(r.getOrDefault("direction", ""));
                boolean affects = Boolean.TRUE.equals(r.get("affectsBalance"));
                if (affects && "IN".equals(dir)) periodCreditIn = periodCreditIn.add(amt);
                else if (affects && "OUT".equals(dir)) periodDebitOut = periodDebitOut.add(amt);
                else if ("INTERNAL".equals(dir)) periodInternal = periodInternal.add(amt);
            }

            Map<String, Object> account = new LinkedHashMap<>();
            account.put("accountCode", "SSW-PLATFORM-1010");
            account.put("accountName", "Tài khoản Quỹ Ngân hàng Sàn SmartStay (TK 1010)");
            account.put("bankName", "Vietcombank · Tài khoản Chuyên dụng Thu hộ & Quyết toán Sàn");
            account.put("currency", "VND");
            account.put("currentBalance", runningBankBalance);
            account.put("totalCreditIn", totalCreditIn);
            account.put("totalDebitOut", totalDebitOut);
            account.put("totalInternalAllocated", totalInternalAllocated);
            account.put("periodCreditIn", periodCreditIn);
            account.put("periodDebitOut", periodDebitOut);
            account.put("periodInternalAllocated", periodInternal);
            account.put("periodNetChange", periodCreditIn.subtract(periodDebitOut));
            account.put("platformOwnedRevenue", platformOwnedRevenue);
            account.put("hostEscrowLiability", totalHostWalletsAvailable);
            account.put("hostPendingReceivable", totalHostPendingReceivable);
            account.put("vatTaxReserve", vatTaxReserve);
            account.put("totalTransactionsCount", rawRows.size());
            account.put("filteredTransactionsCount", filtered.size());

            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("account", account);
            resp.put("transactions", filtered);
            return resp;
        });
    }
}
