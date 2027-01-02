package com.streamhub.payment.service;

import com.streamhub.payment.dto.*;
import com.streamhub.payment.dto.FinanceRequests.*;
import com.streamhub.payment.model.*;
import com.streamhub.payment.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.r2dbc.core.DatabaseClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class FinanceService {

    private final FinancialLedgerRepository ledgerRepository;
    private final CommissionRuleRepository commissionRuleRepository;
    private final TaxRuleRepository taxRuleRepository;
    private final HostAccountBalanceRepository balanceRepository;
    private final SettlementRepository settlementRepository;
    private final ReconciliationRecordRepository reconciliationRepository;
    private final PlatformSettingsService platformSettingsService;
    private final FinanceNotificationDispatcher notificationDispatcher;
    private final FinanceArchitectureService financeArchitectureService;
    private final PartnerTaxProfileRepository partnerTaxProfileRepository;
    private final HotelSubscriptionRepository hotelSubscriptionRepository;
    private final SubscriptionPlanRepository subscriptionPlanRepository;
    private final SubscriptionInvoiceRepository subscriptionInvoiceRepository;
    private final FinanceJournalLineRepository financeJournalLineRepository;
    private final DatabaseClient databaseClient;

    private static BigDecimal nz(BigDecimal v) {
        return v != null ? v : BigDecimal.ZERO;
    }

    /**
     * Generates a deterministic, unique Electronic Wallet Code tied directly to hostId.
     * Format: SSW-H{4-digit padded hostId}-{6 uppercase hex MD5}
     */
    public static String generateWalletCode(String hostId) {
        String clean = (hostId == null || hostId.isBlank()) ? "0" : hostId.trim();
        String padded = clean.length() < 4 ? "0".repeat(4 - clean.length()) + clean : clean;
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("MD5");
            byte[] digest = md.digest(("SMARTSTAY_WALLET:" + clean).getBytes(java.nio.charset.StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(6);
            for (int i = 0; i < 3; i++) {
                hex.append(String.format("%02X", digest[i]));
            }
            return "SSW-H" + padded + "-" + hex;
        } catch (Exception e) {
            return "SSW-H" + padded + "-000000";
        }
    }

    public static String resolveWalletCode(String existing, String hostId) {
        return (existing != null && !existing.isBlank()) ? existing.trim() : generateWalletCode(hostId);
    }

    // -------------------------------------------------------------
    // 1. Commission & Tax Calculation Engine (Non-hardcoded)
    // -------------------------------------------------------------
    @Transactional(rollbackFor = Throwable.class)
    public Mono<CommissionCalculationDTO> calculateCommissionAndTax(CommissionCalculationDTO input) {
        BigDecimal base = nz(input.getRoomAmount());
        if (input.getDiscountAmount() != null) {
            base = base.subtract(input.getDiscountAmount()).max(BigDecimal.ZERO);
        }
        final BigDecimal eligibleBase = base;
        input.setEligibleBaseAmount(eligibleBase);

        return platformSettingsService.getActiveSettingsEntity().flatMap(activeSettings -> {
            BigDecimal fallbackRate = activeSettings.getDefaultCommissionRate() != null
                    ? activeSettings.getDefaultCommissionRate()
                    : BigDecimal.valueOf(10.00);
            BigDecimal fallbackVatRate = activeSettings.getVatTaxRate() != null
                    ? activeSettings.getVatTaxRate()
                    : BigDecimal.valueOf(8.00);

            return commissionRuleRepository.findByStatus("ACTIVE")
                    .collectList()
                    .flatMap(rules -> {
                        BigDecimal rate = fallbackRate;
                        BigDecimal fixed = BigDecimal.ZERO;

                        if (!rules.isEmpty()) {
                            Optional<CommissionRule> matched = rules.stream()
                                    .filter(r -> input.getHostId() != null && !input.getHostId().isBlank() && input.getHostId().equals(r.getHostId()))
                                    .findFirst();
                            if (matched.isEmpty()) {
                                matched = rules.stream().filter(r -> r.getHostId() == null || r.getHostId().isBlank()).findFirst();
                            }
                            if (matched.isPresent()) {
                                rate = nz(matched.get().getRatePercent());
                                fixed = nz(matched.get().getFixedFee());
                            }
                        }

                        BigDecimal commission = eligibleBase.multiply(rate)
                                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP)
                                .add(fixed);
                        input.setCommissionRatePercent(rate);
                        input.setCommissionAmount(commission);

                        return taxRuleRepository.findByStatus("ACTIVE")
                                .filter(t -> "PLATFORM_COMMISSION".equalsIgnoreCase(t.getApplicableService())
                                        || "ALL".equalsIgnoreCase(t.getApplicableService()))
                                .sort(Comparator.comparing(TaxRule::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                                .collectList()
                                .map(taxRules -> {
                                    BigDecimal taxRate = fallbackVatRate;
                                    boolean taxInclusive = false;
                                    if (!taxRules.isEmpty()) {
                                        taxRate = nz(taxRules.get(0).getRatePercent());
                                        taxInclusive = Boolean.TRUE.equals(taxRules.get(0).getIsInclusive());
                                    }
                                    input.setTaxRatePercent(taxRate);
                                    if (taxInclusive) {
                                        // Inclusive mode: total platform fee = commission; back-out VAT payable to State (TK 2020)
                                        BigDecimal vat = commission.multiply(taxRate)
                                                .divide(BigDecimal.valueOf(100).add(taxRate), 2, RoundingMode.HALF_UP);
                                        input.setCommissionAmount(commission.subtract(vat));
                                        input.setTaxAmount(vat);
                                        input.setTotalHostOwesOrSettlement(commission);
                                    } else {
                                        // Exclusive B2B mode (default): Platform keeps 100% commission (TK 4000);
                                        // Host pays additional VAT on service fee for Platform to remit to State (TK 2020)
                                        BigDecimal vat = commission.multiply(taxRate)
                                                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                                        input.setTaxAmount(vat);
                                        input.setTotalHostOwesOrSettlement(commission.add(vat));
                                    }
                                    return input;
                                });
                    });
        });
    }

    // -------------------------------------------------------------
    // 2. Admin Dashboard Aggregations (100% Real PostgreSQL)
    // -------------------------------------------------------------
    public Mono<FinanceDashboardDTO> getAdminDashboard() {
        return Mono.zip(
                ledgerRepository.findAll().collectList(),
                settlementRepository.findAll().collectList(),
                balanceRepository.findAll().collectList()
        ).map(tuple -> {
            List<FinancialLedger> ledgers = tuple.getT1();
            List<Settlement> settlements = tuple.getT2();
            List<HostAccountBalance> balances = tuple.getT3();

            BigDecimal ledgerGmv = BigDecimal.ZERO;
            BigDecimal commission = BigDecimal.ZERO;
            BigDecimal commissionVat = BigDecimal.ZERO;
            BigDecimal unpaidReceivable = BigDecimal.ZERO;
            BigDecimal collected = BigDecimal.ZERO;
            BigDecimal refund = BigDecimal.ZERO;

            for (FinancialLedger entry : ledgers) {
                String type = entry.getTransactionType() != null ? entry.getTransactionType().toUpperCase() : "";
                String status = entry.getStatus() != null ? entry.getStatus().toUpperCase() : "";
                switch (type) {
                    case "BOOKING_PAYMENT" -> ledgerGmv = ledgerGmv.add(nz(entry.getAmount()));
                    case "COMMISSION", "COMMISSION_DUE" -> {
                        commission = commission.add(nz(entry.getAmount()));
                        commissionVat = commissionVat.add(nz(entry.getTaxAmount()));
                    }
                    case "COMMISSION_TAX" -> commissionVat = commissionVat.add(
                            nz(entry.getTaxAmount()).compareTo(BigDecimal.ZERO) > 0 ? nz(entry.getTaxAmount()) : nz(entry.getAmount()));
                    case "HOST_PAYABLE" -> {
                        commission = commission.add(nz(entry.getAmount()));
                        commissionVat = commissionVat.add(nz(entry.getTaxAmount()));
                        if (!"SETTLED".equals(status)) {
                            unpaidReceivable = unpaidReceivable.add(nz(entry.getNetAmount()).compareTo(BigDecimal.ZERO) > 0
                                    ? nz(entry.getNetAmount()) : nz(entry.getAmount()).add(nz(entry.getTaxAmount())));
                        }
                    }
                    case "HOST_SETTLEMENT", "HOST_PAYOUT" -> {
                        if ("SETTLED".equals(status)) {
                            collected = collected.add(nz(entry.getAmount()));
                        }
                    }
                    case "REFUND", "REFUND_TAX" -> refund = refund.add(nz(entry.getAmount()));
                    default -> {}
                }
            }

            BigDecimal balancesGmv = balances.stream()
                    .map(b -> nz(b.getTotalGmv()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            BigDecimal gmv = ledgerGmv.max(balancesGmv);

            BigDecimal settledPayoutSum = settlements.stream()
                    .filter(s -> "SETTLED".equalsIgnoreCase(s.getStatus()))
                    .map(s -> nz(s.getPayoutAmount()).compareTo(BigDecimal.ZERO) > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            BigDecimal platformRev = commission.add(commissionVat);
            BigDecimal totalCollectedOrSettled = collected.max(settledPayoutSum);

            long settledCount = settlements.stream().filter(s -> "SETTLED".equalsIgnoreCase(s.getStatus())).count();
            long pendingCount = settlements.stream().filter(s -> "PENDING".equalsIgnoreCase(s.getStatus()) || "OVERDUE".equalsIgnoreCase(s.getStatus())).count();

            List<FinancialLedger> sortedLedgers = new ArrayList<>(ledgers);
            sortedLedgers.sort(Comparator.comparing(FinancialLedger::getId, Comparator.nullsLast(Comparator.reverseOrder())));

            List<Map<String, Object>> recent = new ArrayList<>();
            for (int i = 0; i < Math.min(10, sortedLedgers.size()); i++) {
                FinancialLedger l = sortedLedgers.get(i);
                Map<String, Object> map = new LinkedHashMap<>();
                map.put("id", l.getId());
                map.put("transactionId", l.getTransactionId());
                map.put("bookingId", l.getBookingId());
                map.put("hostId", l.getHostId());
                map.put("type", l.getTransactionType());
                map.put("direction", l.getDirection());
                map.put("amount", l.getAmount());
                map.put("taxAmount", l.getTaxAmount());
                map.put("status", l.getStatus());
                map.put("createdAt", l.getCreatedAt());
                recent.add(map);
            }

            return FinanceDashboardDTO.builder()
                    .totalGmv(gmv)
                    .platformRevenue(platformRev)
                    .totalCommission(commission)
                    .totalCommissionVat(commissionVat)
                    .hostPayable(gmv.subtract(platformRev).max(BigDecimal.ZERO))
                    .hostReceivable(unpaidReceivable)
                    .collectedAmount(totalCollectedOrSettled)
                    .outstandingAmount(unpaidReceivable)
                    .refundAmount(refund)
                    .totalTransactions((long) ledgers.size())
                    .settledSettlementsCount(settledCount)
                    .pendingSettlementsCount(pendingCount)
                    .recentTransactions(recent)
                    .build();
        });
    }

    // -------------------------------------------------------------
    // 3. Host Dashboard & Partner Finance Architecture Aggregations
    // -------------------------------------------------------------
    private static final java.util.regex.Pattern ISO_DATE_RX = java.util.regex.Pattern.compile("(\\d{4}-\\d{2}-\\d{2})");
    private static final java.util.regex.Pattern VN_DATE_RX = java.util.regex.Pattern.compile("(\\d{2})/(\\d{2})/(\\d{4})");
    private static final java.util.regex.Pattern YM_DATE_RX = java.util.regex.Pattern.compile("^(\\d{4}-\\d{2})$");

    public static boolean matchesDateRange(String dateFrom, String dateTo, Object... candidates) {
        String from = dateFrom != null ? dateFrom.trim() : "";
        String to = dateTo != null ? dateTo.trim() : "";
        if (from.isEmpty() && to.isEmpty()) return true;
        if (!from.isEmpty() && !to.isEmpty() && from.compareTo(to) > 0) {
            String tmp = from;
            from = to;
            to = tmp;
        }
        if (candidates == null || candidates.length == 0) return false;
        for (Object raw : candidates) {
            if (raw == null) continue;
            String rawStr;
            if (raw instanceof LocalDate ld) {
                rawStr = ld.toString();
            } else if (raw instanceof LocalDateTime ldt) {
                rawStr = ldt.toLocalDate().toString();
            } else {
                rawStr = raw.toString().trim();
            }
            if (rawStr.isEmpty()) continue;

            java.util.regex.Matcher isoM = ISO_DATE_RX.matcher(rawStr);
            if (isoM.find()) {
                String iso = isoM.group(1);
                if (!from.isEmpty() && iso.compareTo(from) < 0) return false;
                if (!to.isEmpty() && iso.compareTo(to) > 0) return false;
                return true;
            }
            java.util.regex.Matcher vnM = VN_DATE_RX.matcher(rawStr);
            if (vnM.find()) {
                String iso = vnM.group(3) + "-" + vnM.group(2) + "-" + vnM.group(1);
                if (!from.isEmpty() && iso.compareTo(from) < 0) return false;
                if (!to.isEmpty() && iso.compareTo(to) > 0) return false;
                return true;
            }
            java.util.regex.Matcher ymM = YM_DATE_RX.matcher(rawStr);
            if (ymM.matches()) {
                String ym = ymM.group(1);
                String monthStart = ym + "-01";
                String monthEnd = ym + "-31";
                if (!from.isEmpty() && monthEnd.compareTo(from) < 0) return false;
                if (!to.isEmpty() && monthStart.compareTo(to) > 0) return false;
                return true;
            }
        }
        return false;
    }

    public Mono<HostFinanceDashboardDTO> getHostDashboard(String hostId) {
        return getHostDashboard(hostId, null, null, null, null, null, null);
    }

    public Mono<HostFinanceDashboardDTO> getHostDashboard(
            String hostId,
            String transferDateFrom, String transferDateTo,
            String scheduleDateFrom, String scheduleDateTo,
            String invDateFrom, String invDateTo
    ) {
        String bookingSql = """
                SELECT b.id, b.room_number, b.booking_source, b.status,
                       CAST(b.check_in_date AS TEXT) AS check_in_date,
                       CAST(b.check_out_date AS TEXT) AS check_out_date,
                       b.total_amount, b.deposit_paid, b.deposit,
                       COALESCE(b.host_payout_status, 'PENDING') AS host_payout_status,
                       COALESCE(b.host_payout_amount, 0) AS host_payout_amount,
                       TO_CHAR(b.host_payout_at, 'YYYY-MM-DD"T"HH24:MI:SS') AS host_payout_at,
                       TO_CHAR(b.created_at, 'YYYY-MM-DD"T"HH24:MI:SS') AS created_at,
                       COALESCE(p.name, '') AS property_name,
                       COALESCE(b.notes, '') AS notes
                FROM bookings b
                LEFT JOIN properties p ON p.id = b.property_id
                WHERE COALESCE(b.valid_flag, 1) = 1
                  AND CAST(COALESCE(p.agent_id, b.agent_id) AS TEXT) = :hostId
                  AND (
                       UPPER(COALESCE(b.booking_source, '')) IN ('ONLINE_MARKETPLACE', 'ONLINE_OTA')
                       OR LOWER(COALESCE(b.notes, '')) LIKE '%storefront%'
                       OR LOWER(COALESCE(b.notes, '')) LIKE '%sàn ota%'
                       OR LOWER(COALESCE(b.notes, '')) LIKE '%đặt hạng phòng%'
                       OR COALESCE(b.host_payout_status, 'PENDING') <> 'PENDING'
                  )
                ORDER BY b.id DESC
                LIMIT 100
                """;

        Mono<List<Map<String, Object>>> hostOnlineBookingsMono = databaseClient.sql(bookingSql)
                .bind("hostId", hostId)
                .map((row, meta) -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("id", row.get("id", Long.class));
                    m.put("roomNumber", row.get("room_number", String.class));
                    m.put("bookingSource", row.get("booking_source", String.class));
                    m.put("status", row.get("status", String.class));
                    m.put("checkInDate", row.get("check_in_date", String.class));
                    m.put("checkOutDate", row.get("check_out_date", String.class));
                    m.put("totalAmount", row.get("total_amount", BigDecimal.class));
                    m.put("depositPaid", row.get("deposit_paid", BigDecimal.class));
                    m.put("deposit", row.get("deposit", BigDecimal.class));
                    m.put("hostPayoutStatus", row.get("host_payout_status", String.class));
                    m.put("hostPayoutAmount", row.get("host_payout_amount", BigDecimal.class));
                    m.put("hostPayoutAt", row.get("host_payout_at", String.class));
                    m.put("createdAt", row.get("created_at", String.class));
                    m.put("propertyName", row.get("property_name", String.class));
                    return m;
                })
                .all()
                .collectList()
                .onErrorReturn(Collections.emptyList());

        return Mono.zip(
                Mono.zip(
                        ledgerRepository.findByHostId(hostId).collectList(),
                        balanceRepository.findByHostId(hostId).defaultIfEmpty(new HostAccountBalance()),
                        settlementRepository.findByHostId(hostId).collectList(),
                        partnerTaxProfileRepository.findByHostId(hostId).defaultIfEmpty(new PartnerTaxProfile())
                ),
                Mono.zip(
                        hotelSubscriptionRepository.findByHostId(hostId).collectList(),
                        subscriptionPlanRepository.findAll().collectList(),
                        subscriptionInvoiceRepository.findAll()
                                .filter(inv -> hostId.equals(inv.getHostId()))
                                .collectList(),
                        financeJournalLineRepository.findAll()
                                .filter(ln -> hostId.equals(ln.getHostId()))
                                .collectList()
                ),
                Mono.zip(
                        platformSettingsService.getActiveSettingsEntity(),
                        hostOnlineBookingsMono
                )
        ).map(outer -> {
            var core = outer.getT1();
            var ext = outer.getT2();
            var payoutTuple = outer.getT3();
            PlatformSystemSettings activeSettings = payoutTuple.getT1();
            List<Map<String, Object>> hostOnlineBookings = payoutTuple.getT2();

            List<FinancialLedger> entries = core.getT1();
            HostAccountBalance balance = core.getT2();
            List<Settlement> settlements = core.getT3();
            PartnerTaxProfile taxProfileEntity = core.getT4();

            List<HotelSubscription> subs = ext.getT1();
            List<SubscriptionPlan> plans = ext.getT2();
            List<SubscriptionInvoice> invoices = ext.getT3();
            List<FinanceJournalLine> journalLines = ext.getT4();

            BigDecimal gmv = BigDecimal.ZERO;
            BigDecimal commission = BigDecimal.ZERO;
            BigDecimal vat = BigDecimal.ZERO;
            BigDecimal amountDue = BigDecimal.ZERO;
            BigDecimal paid = BigDecimal.ZERO;
            BigDecimal refund = BigDecimal.ZERO;
            BigDecimal pendingBookingBalance = BigDecimal.ZERO;

            for (FinancialLedger e : entries) {
                String type = e.getTransactionType() != null ? e.getTransactionType().toUpperCase() : "";
                String status = e.getStatus() != null ? e.getStatus().toUpperCase() : "";
                switch (type) {
                    case "BOOKING_PAYMENT" -> {
                        gmv = gmv.add(nz(e.getAmount()));
                        if ("PENDING".equals(status) || "PROCESSING".equals(status)) {
                            pendingBookingBalance = pendingBookingBalance.add(nz(e.getNetAmount()));
                        }
                    }
                    case "COMMISSION", "COMMISSION_DUE" -> {
                        commission = commission.add(nz(e.getAmount()));
                        vat = vat.add(nz(e.getTaxAmount()));
                    }
                    case "COMMISSION_TAX" -> vat = vat.add(nz(e.getTaxAmount()).compareTo(BigDecimal.ZERO) > 0
                            ? nz(e.getTaxAmount()) : nz(e.getAmount()));
                    case "HOST_PAYABLE" -> {
                        commission = commission.add(nz(e.getAmount()));
                        vat = vat.add(nz(e.getTaxAmount()));
                        if (!"SETTLED".equals(status)) {
                            amountDue = amountDue.add(nz(e.getNetAmount()).compareTo(BigDecimal.ZERO) > 0
                                    ? nz(e.getNetAmount()) : nz(e.getAmount()).add(nz(e.getTaxAmount())));
                        }
                    }
                    case "HOST_SETTLEMENT" -> paid = paid.add(nz(e.getAmount()));
                    case "REFUND" -> refund = refund.add(nz(e.getAmount()));
                    default -> {}
                }
            }

            if (balance.getTotalGmv() != null && balance.getTotalGmv().compareTo(gmv) > 0) {
                gmv = balance.getTotalGmv();
            }
            if (commission.compareTo(BigDecimal.ZERO) == 0 && balance.getCommissionDue() != null) {
                commission = balance.getCommissionDue();
            }
            if (vat.compareTo(BigDecimal.ZERO) == 0 && balance.getTaxDue() != null) {
                vat = balance.getTaxDue();
            }
            if (paid.compareTo(BigDecimal.ZERO) == 0 && balance.getPaymentReceived() != null) {
                paid = balance.getPaymentReceived();
            }

            BigDecimal processingPayout = settlements.stream()
                    .filter(s -> "PLATFORM_PAYOUT".equalsIgnoreCase(s.getSettlementType())
                            && ("PENDING".equalsIgnoreCase(s.getStatus()) || "PROCESSING".equalsIgnoreCase(s.getStatus())))
                    .map(s -> nz(s.getPayoutAmount()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            BigDecimal reservedBalance = settlements.stream()
                    .filter(s -> "ON_HOLD".equalsIgnoreCase(s.getStatus()))
                    .map(s -> nz(s.getPayoutAmount()).signum() > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            BigDecimal totalWithdrawn = settlements.stream()
                    .filter(s -> "PLATFORM_PAYOUT".equalsIgnoreCase(s.getSettlementType())
                            && "SETTLED".equalsIgnoreCase(s.getStatus()))
                    .map(s -> nz(s.getPayoutAmount()))
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            BigDecimal netEarnings = gmv.subtract(commission).subtract(vat).subtract(refund).max(BigDecimal.ZERO);
            BigDecimal baseAvailable = balance.getAvailablePayoutBalance() != null
                    ? balance.getAvailablePayoutBalance()
                    : netEarnings.subtract(totalWithdrawn).max(BigDecimal.ZERO);
            BigDecimal availablePayout = baseAvailable.subtract(processingPayout).subtract(reservedBalance).max(BigDecimal.ZERO);

            String hostName = balance.getHostName() != null && !balance.getHostName().isBlank()
                    ? balance.getHostName()
                    : "Đơn vị Lưu trú #" + hostId;

            String rawAcc = balance.getBankAccount();
            String maskedAcc = (rawAcc != null && rawAcc.length() > 4)
                    ? "•••• •••• " + rawAcc.substring(rawAcc.length() - 4)
                    : (rawAcc != null ? rawAcc : "Chưa liên kết");

            // Tax Profile Map
            Map<String, Object> taxMap = new LinkedHashMap<>();
            taxMap.put("legalName", taxProfileEntity.getLegalName() != null ? taxProfileEntity.getLegalName() : hostName);
            taxMap.put("entityType", taxProfileEntity.getEntityType() != null ? taxProfileEntity.getEntityType() : "COMPANY");
            taxMap.put("taxCode", taxProfileEntity.getTaxCode() != null ? taxProfileEntity.getTaxCode() : "");
            taxMap.put("taxAddress", taxProfileEntity.getTaxAddress() != null ? taxProfileEntity.getTaxAddress() : "");
            taxMap.put("invoiceEmail", taxProfileEntity.getInvoiceEmail() != null ? taxProfileEntity.getInvoiceEmail() : "");
            taxMap.put("verificationStatus", taxProfileEntity.getVerificationStatus() != null ? taxProfileEntity.getVerificationStatus() : "PENDING_VERIFY");

            // Active Subscription (enriched with maxRooms & maxStaff from subscription_plans; defaults to FREE 20 rooms / 5 staff)
            Map<String, SubscriptionPlan> planByCode = new HashMap<>();
            for (SubscriptionPlan pl : plans) {
                if (pl.getPlanCode() != null) {
                    planByCode.put(pl.getPlanCode().toUpperCase(), pl);
                }
            }
            SubscriptionPlan freePlan = planByCode.get("FREE");
            subs.sort(Comparator.comparing(HotelSubscription::getId, Comparator.nullsLast(Comparator.reverseOrder())));
            Map<String, Object> activeSubMap = new LinkedHashMap<>();
            if (!subs.isEmpty()) {
                HotelSubscription s = subs.get(0);
                SubscriptionPlan matchedPlan = s.getPlanCode() != null
                        ? planByCode.get(s.getPlanCode().toUpperCase())
                        : null;
                activeSubMap.put("id", s.getId());
                activeSubMap.put("subscriptionCode", s.getSubscriptionCode());
                activeSubMap.put("planCode", s.getPlanCode());
                activeSubMap.put("planName", s.getPlanName());
                activeSubMap.put("monthlyPrice", nz(s.getMonthlyPrice()));
                activeSubMap.put("maxRooms", matchedPlan != null && matchedPlan.getMaxRooms() != null ? matchedPlan.getMaxRooms() : 20);
                activeSubMap.put("maxStaff", matchedPlan != null && matchedPlan.getMaxStaff() != null ? matchedPlan.getMaxStaff() : 5);
                activeSubMap.put("status", s.getStatus());
                activeSubMap.put("currentPeriodStart", s.getCurrentPeriodStart());
                activeSubMap.put("currentPeriodEnd", s.getCurrentPeriodEnd());
                activeSubMap.put("autoRenew", Boolean.TRUE.equals(s.getAutoRenew()));
            } else {
                activeSubMap.put("id", 0L);
                activeSubMap.put("subscriptionCode", "FREE-DEFAULT");
                activeSubMap.put("planCode", freePlan != null ? freePlan.getPlanCode() : "FREE");
                activeSubMap.put("planName", freePlan != null ? freePlan.getName() : "Free");
                activeSubMap.put("monthlyPrice", freePlan != null ? nz(freePlan.getMonthlyPrice()) : BigDecimal.ZERO);
                activeSubMap.put("maxRooms", freePlan != null && freePlan.getMaxRooms() != null ? freePlan.getMaxRooms() : 20);
                activeSubMap.put("maxStaff", freePlan != null && freePlan.getMaxStaff() != null ? freePlan.getMaxStaff() : 5);
                activeSubMap.put("status", "ACTIVE");
                activeSubMap.put("currentPeriodStart", LocalDate.now());
                activeSubMap.put("currentPeriodEnd", LocalDate.now().plusYears(10));
                activeSubMap.put("autoRenew", true);
            }

            plans.sort(Comparator.comparing(SubscriptionPlan::getMonthlyPrice));
            List<Map<String, Object>> planMaps = plans.stream().map(pl -> {
                Map<String, Object> pm = new LinkedHashMap<>();
                pm.put("planCode", pl.getPlanCode());
                pm.put("name", pl.getName());
                pm.put("monthlyPrice", nz(pl.getMonthlyPrice()));
                pm.put("maxRooms", pl.getMaxRooms());
                pm.put("maxStaff", pl.getMaxStaff());
                pm.put("features", pl.getFeatures());
                return pm;
            }).toList();

            invoices.sort(Comparator.comparing(SubscriptionInvoice::getId, Comparator.nullsLast(Comparator.reverseOrder())));
            List<Map<String, Object>> invMaps = invoices.stream().map(inv -> {
                Map<String, Object> im = new LinkedHashMap<>();
                im.put("invoiceCode", inv.getInvoiceCode());
                im.put("planCode", inv.getPlanCode());
                im.put("billingPeriod", inv.getBillingPeriod());
                im.put("amount", nz(inv.getAmount()));
                im.put("taxAmount", nz(inv.getTaxAmount()));
                im.put("totalAmount", nz(inv.getTotalAmount()));
                im.put("status", inv.getStatus());
                im.put("paidAt", inv.getPaidAt());
                return im;
            }).toList();

            journalLines.sort(Comparator.comparing(FinanceJournalLine::getId, Comparator.nullsLast(Comparator.reverseOrder())));
            List<Map<String, Object>> jLineMaps = journalLines.stream().limit(30).map(jl -> {
                Map<String, Object> jm = new LinkedHashMap<>();
                jm.put("id", jl.getId());
                jm.put("journalEntryId", jl.getJournalEntryId());
                jm.put("accountCode", jl.getAccountCode());
                jm.put("accountName", jl.getAccountName());
                jm.put("debit", nz(jl.getDebit()));
                jm.put("credit", nz(jl.getCredit()));
                jm.put("memo", jl.getMemo());
                return jm;
            }).toList();

            List<FinancialLedger> sorted = new ArrayList<>(entries);
            sorted.sort(Comparator.comparing(FinancialLedger::getId, Comparator.nullsLast(Comparator.reverseOrder())));
            List<Map<String, Object>> recent = new ArrayList<>();
            for (int i = 0; i < Math.min(12, sorted.size()); i++) {
                FinancialLedger l = sorted.get(i);
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", l.getId());
                m.put("transactionId", l.getTransactionId());
                m.put("bookingId", l.getBookingId());
                m.put("transactionType", l.getTransactionType());
                m.put("direction", l.getDirection());
                m.put("amount", l.getAmount());
                m.put("taxAmount", l.getTaxAmount());
                m.put("netAmount", l.getNetAmount());
                m.put("status", l.getStatus());
                m.put("description", l.getDescription());
                m.put("createdAt", l.getCreatedAt());
                recent.add(m);
            }

            String resolvedWalletCode = resolveWalletCode(balance.getWalletCode(), hostId);

            // =================================================================
            // A. Platform Split & Daily Payout Schedule (Lịch tiền ăn chia Sàn -> Ví Host)
            // =================================================================
            String payoutTimeStr = (activeSettings != null && activeSettings.getHostPayoutTime() != null && !activeSettings.getHostPayoutTime().isBlank())
                    ? activeSettings.getHostPayoutTime().trim()
                    : "18:00";
            boolean autoPayoutEnabled = activeSettings == null || !Boolean.FALSE.equals(activeSettings.getAutoPayoutEnabled());
            BigDecimal cfgCommRate = (activeSettings != null && activeSettings.getDefaultCommissionRate() != null)
                    ? activeSettings.getDefaultCommissionRate()
                    : BigDecimal.valueOf(10.00);
            BigDecimal cfgVatRate = (activeSettings != null && activeSettings.getVatTaxRate() != null)
                    ? activeSettings.getVatTaxRate()
                    : BigDecimal.valueOf(8.00);
            BigDecimal cfgNoShowPct = (activeSettings != null && activeSettings.getNoShowCancelHostPayoutPercent() != null)
                    ? activeSettings.getNoShowCancelHostPayoutPercent()
                    : BigDecimal.valueOf(40.00);

            java.time.LocalTime parsedPayoutTime;
            try {
                parsedPayoutTime = java.time.LocalTime.parse(payoutTimeStr.length() == 5 ? payoutTimeStr : "18:00");
            } catch (Exception e) {
                parsedPayoutTime = java.time.LocalTime.of(18, 0);
                payoutTimeStr = "18:00";
            }
            LocalDate today = LocalDate.now();
            String nextRunLabel = java.time.LocalTime.now().isBefore(parsedPayoutTime)
                    ? ("Hôm nay (" + today.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM")) + ") lúc " + payoutTimeStr)
                    : ("Ngày mai (" + today.plusDays(1).format(java.time.format.DateTimeFormatter.ofPattern("dd/MM")) + ") lúc " + payoutTimeStr);

            List<Map<String, Object>> payoutSchedule = new ArrayList<>();
            BigDecimal pendingPayoutTotal = BigDecimal.ZERO;
            BigDecimal paidToWalletTotal = BigDecimal.ZERO;
            int pendingPayoutCount = 0;
            int paidPayoutCount = 0;

            for (Map<String, Object> bk : hostOnlineBookings) {
                Long bkId = (Long) bk.get("id");
                String bkStatus = bk.get("status") != null ? String.valueOf(bk.get("status")).toUpperCase() : "CONFIRMED";
                String pStatus = bk.get("hostPayoutStatus") != null ? String.valueOf(bk.get("hostPayoutStatus")).toUpperCase() : "PENDING";
                String checkInRaw = bk.get("checkInDate") != null ? String.valueOf(bk.get("checkInDate")) : "";
                String checkOutRaw = bk.get("checkOutDate") != null ? String.valueOf(bk.get("checkOutDate")) : "";
                String checkInIso = checkInRaw.length() >= 10 ? checkInRaw.substring(0, 10) : checkInRaw;
                String checkOutIso = checkOutRaw.length() >= 10 ? checkOutRaw.substring(0, 10) : checkOutRaw;
                LocalDate checkInLocal = null;
                try {
                    if (checkInIso.length() == 10) checkInLocal = LocalDate.parse(checkInIso);
                } catch (Exception ignored) {}

                BigDecimal depPaid = nz((BigDecimal) bk.get("depositPaid"));
                BigDecimal dep = nz((BigDecimal) bk.get("deposit"));
                BigDecimal totalAmt = nz((BigDecimal) bk.get("totalAmount"));
                BigDecimal collectedOnline = depPaid.signum() > 0 ? depPaid : (dep.signum() > 0 ? dep : totalAmt);

                boolean isCancelOrNoShow = "CANCELLED".equals(bkStatus) || "NO_SHOW".equals(bkStatus);
                boolean isCheckedIn = "CHECKED_IN".equals(bkStatus) || "CHECKED_OUT".equals(bkStatus);

                BigDecimal effectiveCommRate = isCancelOrNoShow ? BigDecimal.ZERO : cfgCommRate;
                BigDecimal commAmt = isCancelOrNoShow
                        ? BigDecimal.ZERO
                        : collectedOnline.multiply(cfgCommRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
                BigDecimal vatAmt;
                if (cfgVatRate.signum() > 0) {
                    vatAmt = isCancelOrNoShow
                            ? collectedOnline.multiply(cfgVatRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
                            : collectedOnline.multiply(cfgVatRate).divide(BigDecimal.valueOf(100).add(cfgVatRate), 0, RoundingMode.HALF_UP);
                } else {
                    vatAmt = BigDecimal.ZERO;
                }
                BigDecimal net100 = collectedOnline.subtract(commAmt).subtract(vatAmt).max(BigDecimal.ZERO);

                BigDecimal ratioPct = isCancelOrNoShow ? cfgNoShowPct : BigDecimal.valueOf(100);
                BigDecimal expectedPayout = isCancelOrNoShow
                        ? net100.multiply(cfgNoShowPct).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
                        : net100;

                boolean alreadyPaid = "PAID_CHECKIN".equals(pStatus) || "PAID_NOSHOW_CANCEL".equals(pStatus);
                BigDecimal recordedPaid = nz((BigDecimal) bk.get("hostPayoutAmount"));
                BigDecimal displayPayout = alreadyPaid && recordedPaid.signum() > 0 ? recordedPaid : expectedPayout;

                String scheduleStatus;
                if (alreadyPaid) {
                    scheduleStatus = pStatus;
                    paidToWalletTotal = paidToWalletTotal.add(displayPayout);
                    paidPayoutCount++;
                } else if (isCheckedIn || isCancelOrNoShow) {
                    scheduleStatus = (checkInLocal != null && !checkInLocal.isAfter(today)) ? "READY_TODAY" : "SCHEDULED_UPCOMING";
                    pendingPayoutTotal = pendingPayoutTotal.add(displayPayout);
                    pendingPayoutCount++;
                } else {
                    scheduleStatus = (checkInLocal != null && !checkInLocal.isAfter(today)) ? "PENDING_CHECKIN" : "SCHEDULED_UPCOMING";
                    pendingPayoutTotal = pendingPayoutTotal.add(displayPayout);
                    pendingPayoutCount++;
                }

                String scheduledDateStr = checkInLocal != null
                        ? (checkInLocal.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy")) + " " + payoutTimeStr)
                        : ("Ngày check-in " + payoutTimeStr);

                Map<String, Object> row = new LinkedHashMap<>();
                row.put("bookingId", "BK-" + bkId);
                row.put("propertyName", bk.get("propertyName"));
                row.put("roomNumber", bk.get("roomNumber"));
                row.put("bookingStatus", bkStatus);
                row.put("checkInDate", checkInIso);
                row.put("checkOutDate", checkOutIso);
                row.put("totalAmount", totalAmt);
                row.put("collectedOnline", collectedOnline);
                row.put("commissionRate", effectiveCommRate);
                row.put("commissionAmount", commAmt);
                row.put("vatRate", cfgVatRate);
                row.put("vatAmount", vatAmt);
                row.put("netAfterTaxAndComm", net100);
                row.put("payoutRatioPercent", ratioPct);
                row.put("payoutAmount", displayPayout);
                row.put("scheduleStatus", scheduleStatus);
                row.put("scheduledPayoutAt", scheduledDateStr);
                row.put("paidAt", bk.get("hostPayoutAt"));
                row.put("walletCode", resolvedWalletCode);
                payoutSchedule.add(row);
            }

            // =================================================================
            // B. Unified Wallet Transfer History (Nhận tiền từ Sàn -> Ví & Rút Ví -> Ngân hàng & Nộp phí sàn)
            // =================================================================
            List<Map<String, Object>> transferHistory = new ArrayList<>();
            Set<String> seenSettlementCodes = new HashSet<>();
            BigDecimal totalInFromPlatform = BigDecimal.ZERO;
            BigDecimal totalOutToBank = BigDecimal.ZERO;
            BigDecimal totalFeePaid = BigDecimal.ZERO;

            for (Settlement s : settlements) {
                if (s.getSettlementCode() != null) {
                    seenSettlementCodes.add(s.getSettlementCode());
                }
                String sType = s.getSettlementType() != null ? s.getSettlementType().toUpperCase() : "";
                String sStatus = s.getStatus() != null ? s.getStatus().toUpperCase() : "PENDING";
                String sWallet = s.getWalletCode() != null && !s.getWalletCode().isBlank() ? s.getWalletCode() : resolvedWalletCode;
                BigDecimal amt = nz(s.getPayoutAmount()).signum() > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue());
                BigDecimal grossAmt = nz(s.getTotalGmv());
                BigDecimal deductionAmt = nz(s.getTotalCommission()).add(nz(s.getTotalTax()));

                String direction;
                String category;
                String categoryLabel;
                String sourceLabel;
                String destinationLabel;

                if ("PLATFORM_WALLET_PAYOUT".equals(sType)) {
                    direction = "IN";
                    category = "PLATFORM_TO_WALLET";
                    categoryLabel = "Sàn chi trả → Ví điện tử";
                    sourceLabel = "Quỹ chi trả Sàn SmartStay";
                    destinationLabel = "Ví " + sWallet;
                    if ("SETTLED".equals(sStatus) || "PAID".equals(sStatus)) {
                        totalInFromPlatform = totalInFromPlatform.add(amt);
                    }
                } else if ("PLATFORM_PAYOUT".equals(sType)) {
                    direction = "OUT";
                    category = "WALLET_TO_BANK";
                    categoryLabel = "Rút Ví → Tài khoản Ngân hàng";
                    sourceLabel = "Ví " + sWallet;
                    destinationLabel = (s.getBankName() != null && !s.getBankName().isBlank() ? s.getBankName() : "Ngân hàng đối tác")
                            + (s.getBankAccount() != null && !s.getBankAccount().isBlank() ? (" · " + s.getBankAccount()) : "");
                    if ("SETTLED".equals(sStatus) || "PAID".equals(sStatus)) {
                        totalOutToBank = totalOutToBank.add(amt);
                    }
                } else {
                    direction = "OUT";
                    category = "PLATFORM_FEE_PAYMENT";
                    categoryLabel = "HOST_WALLET_AUTO_DEBIT".equalsIgnoreCase(s.getPaymentMethod())
                            ? "Sàn tự động trừ phí cuối tháng"
                            : "Nộp hoa hồng & VAT về Sàn";
                    sourceLabel = "HOST_WALLET_AUTO_DEBIT".equalsIgnoreCase(s.getPaymentMethod())
                            ? ("Ví " + sWallet)
                            : (s.getPaymentMethod() != null ? s.getPaymentMethod() : "VietQR / Chuyển khoản");
                    destinationLabel = "Tài khoản Sàn SmartStay";
                    if ("SETTLED".equals(sStatus) || "PAID".equals(sStatus)) {
                        totalFeePaid = totalFeePaid.add(amt);
                    }
                }

                Map<String, Object> th = new LinkedHashMap<>();
                th.put("id", "ST-" + s.getId());
                th.put("code", s.getSettlementCode());
                th.put("direction", direction);
                th.put("category", category);
                th.put("categoryLabel", categoryLabel);
                th.put("sourceLabel", sourceLabel);
                th.put("destinationLabel", destinationLabel);
                th.put("paymentMethod", s.getPaymentMethod());
                th.put("walletCode", sWallet);
                th.put("grossAmount", grossAmt);
                th.put("deductionAmount", deductionAmt);
                th.put("amount", amt);
                th.put("status", sStatus);
                th.put("note", s.getNote() != null && !s.getNote().isBlank()
                        ? s.getNote()
                        : (s.getHoldReason() != null ? s.getHoldReason() : (s.getRejectReason() != null ? s.getRejectReason() : "")));
                th.put("holdReason", s.getHoldReason());
                th.put("rejectReason", s.getRejectReason());
                th.put("createdAt", s.getCreatedAt() != null ? s.getCreatedAt().toString() : null);
                th.put("completedAt", s.getPaidAt() != null ? s.getPaidAt().toString() : null);
                transferHistory.add(th);
            }

            // Include relevant ledger transfer entries not already represented by a Settlement record
            for (FinancialLedger l : sorted) {
                String refId = l.getReferenceId();
                if (refId != null && seenSettlementCodes.contains(refId)) {
                    continue;
                }
                String lType = l.getTransactionType() != null ? l.getTransactionType().toUpperCase() : "";
                if (!"WALLET_CREDIT".equals(lType) && !"HOST_PAYOUT".equals(lType)
                        && !"HOST_SETTLEMENT".equals(lType) && !"BOOKING_PAYMENT".equals(lType)) {
                    continue;
                }
                BigDecimal lAmt = nz(l.getNetAmount()).signum() > 0 ? nz(l.getNetAmount()) : nz(l.getAmount());
                String lStatus = l.getStatus() != null ? l.getStatus().toUpperCase() : "SETTLED";

                String direction;
                String category;
                String categoryLabel;
                String sourceLabel;
                String destinationLabel;

                if ("WALLET_CREDIT".equals(lType) || "BOOKING_PAYMENT".equals(lType)) {
                    direction = "IN";
                    category = "PLATFORM_TO_WALLET";
                    categoryLabel = "WALLET_CREDIT".equals(lType) ? "Sàn chi trả → Ví điện tử" : "Thu tiền đơn Online về Sàn";
                    sourceLabel = l.getBookingId() != null && !l.getBookingId().isBlank()
                            ? ("Đơn " + l.getBookingId() + " · Sàn SmartStay")
                            : "Quỹ chi trả Sàn SmartStay";
                    destinationLabel = "Ví " + resolvedWalletCode;
                    if ("SETTLED".equals(lStatus) || "PAID".equals(lStatus)) {
                        totalInFromPlatform = totalInFromPlatform.add(lAmt);
                    }
                } else if ("HOST_PAYOUT".equals(lType)) {
                    direction = "OUT";
                    category = "WALLET_TO_BANK";
                    categoryLabel = "Rút Ví → Tài khoản Ngân hàng";
                    sourceLabel = "Ví " + resolvedWalletCode;
                    destinationLabel = (balance.getBankName() != null ? balance.getBankName() : "Ngân hàng đối tác")
                            + (maskedAcc != null ? (" · " + maskedAcc) : "");
                    if ("SETTLED".equals(lStatus) || "PAID".equals(lStatus)) {
                        totalOutToBank = totalOutToBank.add(lAmt);
                    }
                } else {
                    direction = "OUT";
                    category = "PLATFORM_FEE_PAYMENT";
                    categoryLabel = "Nộp hoa hồng & VAT về Sàn";
                    sourceLabel = l.getBookingId() != null && !l.getBookingId().isBlank()
                            ? ("Đơn " + l.getBookingId())
                            : ("Ví / VietQR · Host #" + hostId);
                    destinationLabel = "Tài khoản Sàn SmartStay";
                    if ("SETTLED".equals(lStatus) || "PAID".equals(lStatus)) {
                        totalFeePaid = totalFeePaid.add(lAmt);
                    }
                }

                Map<String, Object> th = new LinkedHashMap<>();
                th.put("id", "LG-" + l.getId());
                th.put("code", l.getTransactionId());
                th.put("direction", direction);
                th.put("category", category);
                th.put("categoryLabel", categoryLabel);
                th.put("sourceLabel", sourceLabel);
                th.put("destinationLabel", destinationLabel);
                th.put("paymentMethod", l.getReferenceType() != null ? l.getReferenceType() : lType);
                th.put("walletCode", resolvedWalletCode);
                th.put("grossAmount", nz(l.getAmount()));
                th.put("deductionAmount", nz(l.getTaxAmount()));
                th.put("amount", lAmt);
                th.put("status", lStatus);
                th.put("note", l.getDescription() != null ? l.getDescription() : "");
                th.put("createdAt", l.getCreatedAt() != null ? l.getCreatedAt().toString() : null);
                th.put("completedAt", "SETTLED".equals(lStatus) && l.getUpdatedAt() != null ? l.getUpdatedAt().toString() : null);
                transferHistory.add(th);
            }

            transferHistory.sort((a, b) -> {
                String ca = a.get("createdAt") != null ? String.valueOf(a.get("createdAt")) : "";
                String cb = b.get("createdAt") != null ? String.valueOf(b.get("createdAt")) : "";
                int cmp = cb.compareTo(ca);
                if (cmp != 0) return cmp;
                return String.valueOf(b.getOrDefault("id", "")).compareTo(String.valueOf(a.getOrDefault("id", "")));
            });

            // Compute Bank-Style Running Balance (balanceBefore -> balanceAfter) walking backward from current availablePayout
            // Done BEFORE date filtering so filtered statements keep 100% accurate historical balances!
            BigDecimal runningWalletBal = availablePayout;
            for (Map<String, Object> th : transferHistory) {
                String st = String.valueOf(th.getOrDefault("status", "")).toUpperCase();
                String dir = String.valueOf(th.getOrDefault("direction", "OUT")).toUpperCase();
                String cat = String.valueOf(th.getOrDefault("category", "")).toUpperCase();
                String pm = String.valueOf(th.getOrDefault("paymentMethod", "")).toUpperCase();
                BigDecimal rowAmt = th.get("amount") instanceof BigDecimal bd ? bd : BigDecimal.ZERO;

                boolean isSettled = "SETTLED".equals(st) || "PAID".equals(st) || "COMPLETED".equals(st);
                boolean impactsWallet = isSettled && (
                        "PLATFORM_TO_WALLET".equals(cat)
                                || "WALLET_TO_BANK".equals(cat)
                                || ("PLATFORM_FEE_PAYMENT".equals(cat) && "HOST_WALLET_AUTO_DEBIT".equals(pm))
                );

                if (impactsWallet) {
                    BigDecimal balAfter = runningWalletBal;
                    BigDecimal balBefore = "IN".equals(dir)
                            ? runningWalletBal.subtract(rowAmt).max(BigDecimal.ZERO)
                            : runningWalletBal.add(rowAmt);
                    th.put("balanceBefore", balBefore);
                    th.put("balanceAfter", balAfter);
                    th.put("affectsBalance", true);
                    runningWalletBal = balBefore;
                } else {
                    th.put("balanceBefore", runningWalletBal);
                    th.put("balanceAfter", runningWalletBal);
                    th.put("affectsBalance", false);
                }
                th.put("currency", "VND");
            }

            Map<String, Object> payoutPolicyMap = new LinkedHashMap<>();
            payoutPolicyMap.put("hostPayoutTime", payoutTimeStr);
            payoutPolicyMap.put("autoPayoutEnabled", autoPayoutEnabled);
            payoutPolicyMap.put("defaultCommissionRate", cfgCommRate);
            payoutPolicyMap.put("vatTaxRate", cfgVatRate);
            payoutPolicyMap.put("checkInHostPayoutPercent", BigDecimal.valueOf(100));
            payoutPolicyMap.put("noShowCancelHostPayoutPercent", cfgNoShowPct);
            payoutPolicyMap.put("nextScheduledRunLabel", nextRunLabel);
            payoutPolicyMap.put("walletCode", resolvedWalletCode);
            payoutPolicyMap.put("pendingPayoutTotal", pendingPayoutTotal);
            payoutPolicyMap.put("paidToWalletTotal", paidToWalletTotal);
            payoutPolicyMap.put("pendingPayoutCount", pendingPayoutCount);
            payoutPolicyMap.put("paidPayoutCount", paidPayoutCount);
            payoutPolicyMap.put("totalInFromPlatform", totalInFromPlatform);
            payoutPolicyMap.put("totalOutToBank", totalOutToBank);
            payoutPolicyMap.put("totalFeePaid", totalFeePaid);
            payoutPolicyMap.put("processingOutAmount", processingPayout);

            BigDecimal effectivePendingBalance = pendingBookingBalance.max(pendingPayoutTotal);

            List<Map<String, Object>> filteredInvMaps = invMaps.stream()
                    .filter(im -> matchesDateRange(invDateFrom, invDateTo, im.get("paidAt"), im.get("billingPeriod")))
                    .toList();

            List<Map<String, Object>> filteredPayoutSchedule = payoutSchedule.stream()
                    .filter(row -> matchesDateRange(scheduleDateFrom, scheduleDateTo, row.get("checkInDate"), row.get("paidAt")))
                    .toList();

            List<Map<String, Object>> filteredTransferHistory = transferHistory.stream()
                    .filter(th -> matchesDateRange(transferDateFrom, transferDateTo, th.get("createdAt"), th.get("completedAt")))
                    .toList();

            return HostFinanceDashboardDTO.builder()
                    .hostId(hostId)
                    .hostName(hostName)
                    .walletCode(resolvedWalletCode)
                    .totalBookingValue(gmv)
                    .totalCommission(commission)
                    .commissionVat(vat)
                    .amountDue(amountDue)
                    .paidAmount(paid)
                    .pendingPayment(amountDue)
                    .refundAmount(refund)
                    .netEarnings(netEarnings)
                    .pendingBalance(effectivePendingBalance)
                    .availablePayoutBalance(availablePayout)
                    .pendingPayoutAmount(processingPayout)
                    .reservedBalance(reservedBalance)
                    .totalWithdrawnAmount(totalWithdrawn)
                    .openingBalance(nz(balance.getOpeningBalance()))
                    .closingBalance(amountDue)
                    .bankName(balance.getBankName())
                    .bankAccount(balance.getBankAccount())
                    .maskedBankAccount(maskedAcc)
                    .bankOwner(balance.getBankOwner())
                    .bankVerificationStatus(taxProfileEntity.getBankVerificationStatus() != null ? taxProfileEntity.getBankVerificationStatus() : "VERIFIED")
                    .debtWarningSentAt(balance.getDebtWarningSentAt())
                    .debtLockDeadline(balance.getDebtLockDeadline())
                    .debtLockStatus(balance.getDebtLockStatus() != null ? balance.getDebtLockStatus() : "CLEAR")
                    .taxProfile(taxMap)
                    .activeSubscription(activeSubMap)
                    .availablePlans(planMaps)
                    .subscriptionInvoices(filteredInvMaps)
                    .partnerJournalLines(jLineMaps)
                    .recentTransactions(recent)
                    .payoutPolicy(payoutPolicyMap)
                    .payoutSchedule(filteredPayoutSchedule)
                    .walletTransferHistory(filteredTransferHistory)
                    .build();
        });
    }

    // -------------------------------------------------------------
    // 4. Host Balances & Bank Account Settings
    // -------------------------------------------------------------
    public Flux<HostAccountBalance> getHostBalances() {
        return balanceRepository.findAll()
                .map(b -> {
                    if (b.getWalletCode() == null || b.getWalletCode().isBlank()) {
                        b.setWalletCode(generateWalletCode(b.getHostId()));
                    }
                    return b;
                })
                .sort(Comparator.comparing(HostAccountBalance::getAvailablePayoutBalance, Comparator.nullsLast(Comparator.reverseOrder()))
                        .thenComparing(HostAccountBalance::getTotalGmv, Comparator.nullsLast(Comparator.reverseOrder())));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<HostAccountBalance> updateHostBankAccount(String hostId, UpdateHostBankAccountRequest req) {
        return balanceRepository.findByHostId(hostId)
                .defaultIfEmpty(HostAccountBalance.builder()
                        .hostId(hostId)
                        .hostName(req.getHostName() != null && !req.getHostName().isBlank() ? req.getHostName() : "Host #" + hostId)
                        .walletCode(generateWalletCode(hostId))
                        .openingBalance(BigDecimal.ZERO)
                        .totalGmv(BigDecimal.ZERO)
                        .commissionDue(BigDecimal.ZERO)
                        .taxDue(BigDecimal.ZERO)
                        .paymentReceived(BigDecimal.ZERO)
                        .refundAdjustment(BigDecimal.ZERO)
                        .netBalance(BigDecimal.ZERO)
                        .availablePayoutBalance(BigDecimal.ZERO)
                        .currency("VND")
                        .build())
                .flatMap(bal -> {
                    if (bal.getWalletCode() == null || bal.getWalletCode().isBlank()) {
                        bal.setWalletCode(generateWalletCode(hostId));
                    }
                    if (req.getHostName() != null && !req.getHostName().isBlank()) bal.setHostName(req.getHostName().trim());
                    bal.setBankName(req.getBankName() != null ? req.getBankName().trim() : bal.getBankName());
                    bal.setBankAccount(req.getBankAccount() != null ? req.getBankAccount().trim() : bal.getBankAccount());
                    bal.setBankOwner(req.getBankOwner() != null ? req.getBankOwner().trim().toUpperCase() : bal.getBankOwner());
                    bal.setUpdatedAt(LocalDateTime.now());
                    return balanceRepository.save(bal).flatMap(savedBal -> {
                        Mono<Void> taxUpdate = Mono.empty();
                        if (req.getLegalName() != null || req.getTaxCode() != null || req.getEntityType() != null || req.getInvoiceEmail() != null) {
                            taxUpdate = partnerTaxProfileRepository.findByHostId(hostId)
                                    .defaultIfEmpty(PartnerTaxProfile.builder()
                                            .hostId(hostId)
                                            .legalName(savedBal.getHostName())
                                            .entityType("COMPANY")
                                            .verificationStatus("VERIFIED")
                                            .bankVerificationStatus("VERIFIED")
                                            .build())
                                    .flatMap(tp -> {
                                        if (req.getLegalName() != null && !req.getLegalName().isBlank()) tp.setLegalName(req.getLegalName().trim());
                                        if (req.getEntityType() != null && !req.getEntityType().isBlank()) tp.setEntityType(req.getEntityType().trim().toUpperCase());
                                        if (req.getTaxCode() != null) tp.setTaxCode(req.getTaxCode().trim());
                                        if (req.getTaxAddress() != null) tp.setTaxAddress(req.getTaxAddress().trim());
                                        if (req.getInvoiceEmail() != null) tp.setInvoiceEmail(req.getInvoiceEmail().trim());
                                        tp.setUpdatedAt(LocalDateTime.now());
                                        return partnerTaxProfileRepository.save(tp);
                                    }).then();
                        }

                        Mono<Void> subUpdate = Mono.empty();
                        if (req.getSubscribePlanCode() != null && !req.getSubscribePlanCode().isBlank()) {
                            String planCode = req.getSubscribePlanCode().trim().toUpperCase();
                            subUpdate = hotelSubscriptionRepository.findByHostId(hostId).collectList()
                                    .flatMap(existingSubs -> {
                                        if (!existingSubs.isEmpty()) {
                                            existingSubs.sort(Comparator.comparing(HotelSubscription::getId, Comparator.nullsLast(Comparator.reverseOrder())));
                                            return financeArchitectureService.updateSubscriptionStatusOrRenew(existingSubs.get(0).getId(), "RENEW", planCode, req.getAutoRenewSubscription()).then();
                                        }
                                        return financeArchitectureService.createHotelSubscription(hostId, savedBal.getHostName(), planCode, "ACTIVE").then();
                                    });
                        } else if (req.getAutoRenewSubscription() != null) {
                            Boolean desiredAutoRenew = req.getAutoRenewSubscription();
                            subUpdate = hotelSubscriptionRepository.findByHostId(hostId).collectList()
                                    .flatMap(existingSubs -> {
                                        if (existingSubs.isEmpty()) return Mono.empty();
                                        existingSubs.sort(Comparator.comparing(HotelSubscription::getId, Comparator.nullsLast(Comparator.reverseOrder())));
                                        HotelSubscription activeSub = existingSubs.get(0);
                                        return financeArchitectureService.updateSubscriptionStatusOrRenew(activeSub.getId(), "TOGGLE_AUTO_RENEW", null, desiredAutoRenew).then();
                                    });
                        }

                        return taxUpdate.then(subUpdate).thenReturn(savedBal);
                    });
                });
    }

    // -------------------------------------------------------------
    // 5. Host Receivables (Admin & Host Breakdown)
    // -------------------------------------------------------------
    public Flux<HostReceivableDTO> getHostReceivables() {
        return getHostReceivables(null, null);
    }

    public Flux<HostReceivableDTO> getHostReceivables(String dateFrom, String dateTo) {
        return balanceRepository.findAll()
                .collectMap(HostAccountBalance::getHostId, b -> b)
                .flatMapMany(balanceMap -> ledgerRepository.findAll()
                        .filter(l -> "HOST_PAYABLE".equalsIgnoreCase(l.getTransactionType())
                                || "COMMISSION_DUE".equalsIgnoreCase(l.getTransactionType()))
                        .filter(l -> matchesDateRange(dateFrom, dateTo, l.getCreatedAt(), l.getUpdatedAt()))
                        .sort(Comparator.comparing(FinancialLedger::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                        .map(l -> mapLedgerToReceivable(l, balanceMap.get(l.getHostId()))));
    }

    public Flux<HostReceivableDTO> getHostAmountDue(String hostId) {
        return getHostAmountDue(hostId, null, null);
    }

    public Flux<HostReceivableDTO> getHostAmountDue(String hostId, String dateFrom, String dateTo) {
        return balanceRepository.findByHostId(hostId)
                .map(Optional::of)
                .defaultIfEmpty(Optional.empty())
                .flatMapMany(optBal -> ledgerRepository.findByHostId(hostId)
                        .filter(l -> "HOST_PAYABLE".equalsIgnoreCase(l.getTransactionType())
                                || "COMMISSION_DUE".equalsIgnoreCase(l.getTransactionType()))
                        .filter(l -> matchesDateRange(dateFrom, dateTo, l.getCreatedAt(), l.getUpdatedAt()))
                        .sort(Comparator.comparing(FinancialLedger::getId, Comparator.nullsLast(Comparator.reverseOrder())))
                        .map(l -> mapLedgerToReceivable(l, optBal.orElse(null))));
    }

    private HostReceivableDTO mapLedgerToReceivable(FinancialLedger l, HostAccountBalance bal) {
        BigDecimal commission = nz(l.getAmount());
        BigDecimal vat = l.getTaxAmount() != null ? l.getTaxAmount() : commission.multiply(BigDecimal.valueOf(0.10)).setScale(2, RoundingMode.HALF_UP);
        BigDecimal total = l.getNetAmount() != null && l.getNetAmount().compareTo(BigDecimal.ZERO) > 0
                ? l.getNetAmount() : commission.add(vat);
        BigDecimal approxBookingGmv = commission.multiply(BigDecimal.valueOf(10));

        LocalDateTime created = l.getCreatedAt() != null ? l.getCreatedAt() : LocalDateTime.now();
        LocalDateTime due = created.plusDays(5);
        int daysOverdue = 0;
        String effectiveStatus = l.getStatus() != null ? l.getStatus() : "PENDING";
        if (!"SETTLED".equalsIgnoreCase(effectiveStatus) && LocalDateTime.now().isAfter(due)) {
            daysOverdue = (int) Math.max(1, ChronoUnit.DAYS.between(due, LocalDateTime.now()));
            effectiveStatus = "OVERDUE";
        }

        String hostDisplay = bal != null && bal.getHostName() != null
                ? bal.getHostName()
                : "Host #" + (l.getHostId() != null ? l.getHostId() : "N/A");
        String hotelDisplay = hostDisplay.contains("(") && hostDisplay.contains(")")
                ? hostDisplay.substring(hostDisplay.indexOf('(') + 1, hostDisplay.indexOf(')'))
                : "Cơ sở lưu trú #" + (l.getHostId() != null ? l.getHostId() : "01");

        BigDecimal vatRate = commission.compareTo(BigDecimal.ZERO) > 0
                ? vat.multiply(BigDecimal.valueOf(100)).divide(commission, 1, RoundingMode.HALF_UP)
                : BigDecimal.valueOf(10.0);

        return HostReceivableDTO.builder()
                .ledgerId(l.getId())
                .transactionId(l.getTransactionId())
                .bookingId(l.getBookingId() != null ? l.getBookingId() : l.getTransactionId())
                .hostId(l.getHostId() != null ? l.getHostId() : "N/A")
                .hostName(hostDisplay)
                .hotelName(hotelDisplay)
                .paymentMethod("CASH")
                .bookingAmount(approxBookingGmv)
                .commissionRate(BigDecimal.valueOf(10.0))
                .commissionAmount(commission)
                .vatRate(vatRate)
                .vatAmount(vat)
                .totalAmountDue(total)
                .status(effectiveStatus)
                .daysOverdue(daysOverdue)
                .bookingDate(created)
                .dueDate(due)
                .description(l.getDescription())
                .build();
    }

    // -------------------------------------------------------------
    // 6. Admin Marks Single Receivable as Paid
    // -------------------------------------------------------------
    @Transactional(rollbackFor = Throwable.class)
    public Mono<HostReceivableDTO> markReceivablePaid(Long ledgerId) {
        return ledgerRepository.findById(ledgerId)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy khoản công nợ #" + ledgerId)))
                .flatMap(entry -> {
                    if ("SETTLED".equalsIgnoreCase(entry.getStatus())) {
                        return balanceRepository.findByHostId(entry.getHostId())
                                .map(Optional::of).defaultIfEmpty(Optional.empty())
                                .map(b -> mapLedgerToReceivable(entry, b.orElse(null)));
                    }
                    LocalDateTime now = LocalDateTime.now();
                    entry.setStatus("SETTLED");
                    entry.setUpdatedAt(now);

                    BigDecimal paidAmount = nz(entry.getNetAmount()).compareTo(BigDecimal.ZERO) > 0
                            ? nz(entry.getNetAmount()) : nz(entry.getAmount()).add(nz(entry.getTaxAmount()));
                    String code = "ST-RCV-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

                    FinancialLedger credit = FinancialLedger.builder()
                            .transactionId("TX-RCV-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                            .bookingId(entry.getBookingId())
                            .hostId(entry.getHostId())
                            .transactionType("HOST_SETTLEMENT")
                            .direction("CREDIT")
                            .currency("VND")
                            .amount(paidAmount)
                            .taxAmount(BigDecimal.ZERO)
                            .netAmount(paidAmount)
                            .status("SETTLED")
                            .referenceType("RECEIVABLE_CONFIRM")
                            .referenceId(code)
                            .description("Admin xác nhận đã thu công nợ tiền mặt đơn " + entry.getBookingId())
                            .createdAt(now)
                            .updatedAt(now)
                            .build();

                    return ledgerRepository.save(entry)
                            .then(ledgerRepository.save(credit))
                            .then(adjustHostBalanceOnCommissionPaid(entry.getHostId(), paidAmount))
                            .flatMap(bal -> Mono.just(mapLedgerToReceivable(entry, bal)));
                });
    }

    // -------------------------------------------------------------
    // 7. Host Pays Commission to Platform (Clears Unpaid Receivables!)
    // -------------------------------------------------------------
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> payHostCommission(PayCommissionRequest req) {
        if (req.getHostId() == null || req.getHostId().isBlank()) {
            return Mono.error(new IllegalArgumentException("Thiếu mã Host."));
        }
        if (req.getAmount() == null || req.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            return Mono.error(new IllegalArgumentException("Số tiền thanh toán phải lớn hơn 0."));
        }

        String code = "ST-PAY-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        LocalDateTime now = LocalDateTime.now();

        return balanceRepository.findByHostId(req.getHostId())
                .defaultIfEmpty(HostAccountBalance.builder().hostId(req.getHostId()).hostName("Host #" + req.getHostId()).build())
                .flatMap(bal -> {
                    String resolvedHostName = req.getHostName() != null && !req.getHostName().isBlank()
                            ? req.getHostName()
                            : (bal.getHostName() != null ? bal.getHostName() : "Host #" + req.getHostId());

                    Settlement settlement = Settlement.builder()
                            .settlementCode(code)
                            .hostId(req.getHostId())
                            .hostName(resolvedHostName)
                            .periodStart(now.minusDays(30))
                            .periodEnd(now)
                            .totalGmv(req.getAmount().multiply(BigDecimal.valueOf(10)))
                            .totalCommission(req.getAmount().divide(BigDecimal.valueOf(1.10), 2, RoundingMode.HALF_UP))
                            .totalTax(req.getAmount().subtract(req.getAmount().divide(BigDecimal.valueOf(1.10), 2, RoundingMode.HALF_UP)))
                            .amountDue(req.getAmount())
                            .payoutAmount(req.getAmount())
                            .paymentMethod(req.getPaymentMethod() != null ? req.getPaymentMethod() : "VIETQR")
                            .settlementType("HOST_PAYABLE_COMMISSION")
                            .status("SETTLED")
                            .dueDate(now)
                            .paidAt(now)
                            .bankName(bal.getBankName() != null ? bal.getBankName() : "MB Bank (VietQR)")
                            .bankAccount(bal.getBankAccount() != null ? bal.getBankAccount() : "1029384756")
                            .bankOwner(bal.getBankOwner() != null ? bal.getBankOwner() : resolvedHostName)
                            .note(req.getTransactionNote() != null && !req.getTransactionNote().isBlank()
                                    ? req.getTransactionNote()
                                    : "Host thanh toán hoa hồng thu hộ tiền mặt qua " + (req.getPaymentMethod() != null ? req.getPaymentMethod() : "VIETQR"))
                            .createdAt(now)
                            .build();

                    FinancialLedger ledger = FinancialLedger.builder()
                            .transactionId("TX-SETTLE-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                            .hostId(req.getHostId())
                            .transactionType("HOST_SETTLEMENT")
                            .direction("CREDIT")
                            .currency("VND")
                            .amount(req.getAmount())
                            .taxAmount(BigDecimal.ZERO)
                            .netAmount(req.getAmount())
                            .status("SETTLED")
                            .referenceType("SETTLEMENT")
                            .referenceId(code)
                            .description("Host thanh toán hoa hồng cho sàn StayManager (" + settlement.getPaymentMethod() + "): " + req.getAmount() + " VND")
                            .createdAt(now)
                            .updatedAt(now)
                            .build();

                    // Mark unpaid HOST_PAYABLE / COMMISSION_DUE entries of this host as SETTLED
                    Set<String> targetBookings = req.getBookingIds() != null && !req.getBookingIds().isEmpty()
                            ? new HashSet<>(req.getBookingIds())
                            : null;

                    Mono<Void> settleReceivables = ledgerRepository.findByHostId(req.getHostId())
                            .filter(e -> ("HOST_PAYABLE".equalsIgnoreCase(e.getTransactionType())
                                    || "COMMISSION_DUE".equalsIgnoreCase(e.getTransactionType()))
                                    && !"SETTLED".equalsIgnoreCase(e.getStatus()))
                            .filter(e -> targetBookings == null || (e.getBookingId() != null && targetBookings.contains(e.getBookingId())))
                            .flatMap(e -> {
                                e.setStatus("SETTLED");
                                e.setUpdatedAt(now);
                                return ledgerRepository.save(e);
                            })
                            .then();

                    return settleReceivables
                            .then(ledgerRepository.save(ledger))
                            .then(adjustHostBalanceOnCommissionPaid(req.getHostId(), req.getAmount()))
                            .then(settlementRepository.save(settlement));
                });
    }

    private Mono<HostAccountBalance> adjustHostBalanceOnCommissionPaid(String hostId, BigDecimal paidAmount) {
        if (hostId == null || hostId.isBlank()) return Mono.empty();
        return balanceRepository.findByHostId(hostId)
                .flatMap(bal -> {
                    boolean wasLocked = "LOCKED".equalsIgnoreCase(bal.getDebtLockStatus());
                    bal.setPaymentReceived(nz(bal.getPaymentReceived()).add(paidAmount));
                    BigDecimal remaining = nz(bal.getNetBalance()).subtract(paidAmount).max(BigDecimal.ZERO);
                    bal.setNetBalance(remaining);
                    if (remaining.compareTo(BigDecimal.ZERO) <= 0) {
                        bal.setDebtLockStatus("CLEAR");
                        bal.setDebtWarningSentAt(null);
                        bal.setDebtLockDeadline(null);
                    }
                    bal.setUpdatedAt(LocalDateTime.now());
                    return balanceRepository.save(bal).flatMap(saved -> {
                        if (wasLocked && remaining.compareTo(BigDecimal.ZERO) <= 0) {
                            return notificationDispatcher.setHostAccountLockStatus(hostId, false, "Đã thanh toán đủ công nợ phí sàn")
                                    .doOnSuccess(ok -> notificationDispatcher.notifyHostByHostId(
                                            hostId,
                                            "SmartStay Finance",
                                            "HOST_ACCOUNT_UNLOCKED",
                                            "Tài khoản chủ cơ sở đã được mở khóa",
                                            "Hệ thống đã nhận đủ khoản thanh toán công nợ phí sàn. Tài khoản chủ cơ sở của bạn đã hoạt động trở lại bình thường.",
                                            "/agent"
                                    ))
                                    .thenReturn(saved);
                        }
                        return Mono.just(saved);
                    });
                })
                .defaultIfEmpty(HostAccountBalance.builder().hostId(hostId).build());
    }

    // -------------------------------------------------------------
    // 7B. Record Offline Checkout Commission & VAT Debt (Thu cuối tháng)
    // -------------------------------------------------------------
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> recordOfflineCheckoutDebt(
            String hostId, String hostName, String bookingId, String roomNumber, BigDecimal roomAmount) {
        if (hostId == null || hostId.isBlank() || roomAmount == null || roomAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return Mono.just(Map.of("recorded", false, "reason", "Invalid hostId or zero roomAmount"));
        }
        String cleanBookingId = (bookingId != null && !bookingId.isBlank())
                ? bookingId.trim()
                : ("OFF-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());

        return ledgerRepository.findByHostId(hostId)
                .filter(l -> "HOST_PAYABLE".equalsIgnoreCase(l.getTransactionType())
                        && cleanBookingId.equalsIgnoreCase(l.getBookingId()))
                .collectList()
                .flatMap(existing -> {
                    if (!existing.isEmpty()) {
                        FinancialLedger ex = existing.get(0);
                        return Mono.just(Map.<String, Object>of(
                                "recorded", false,
                                "duplicate", true,
                                "bookingId", cleanBookingId,
                                "totalDebt", nz(ex.getNetAmount())
                        ));
                    }

                    return calculateCommissionAndTax(CommissionCalculationDTO.builder()
                            .hostId(hostId)
                            .roomAmount(roomAmount)
                            .build())
                            .flatMap(calc -> {
                                BigDecimal comm = nz(calc.getCommissionAmount());
                                BigDecimal vat = nz(calc.getTaxAmount());
                                BigDecimal totalDebt = comm.add(vat);
                                if (totalDebt.compareTo(BigDecimal.ZERO) <= 0) {
                                    return Mono.just(Map.<String, Object>of("recorded", false, "reason", "Zero commission/tax"));
                                }

                                LocalDateTime now = LocalDateTime.now();
                                String walletCode = generateWalletCode(hostId);
                                String txId = "TX-DEBT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

                                FinancialLedger debtEntry = FinancialLedger.builder()
                                        .transactionId(txId)
                                        .bookingId(cleanBookingId)
                                        .hostId(hostId)
                                        .transactionType("HOST_PAYABLE")
                                        .direction("DEBIT")
                                        .currency("VND")
                                        .amount(comm)
                                        .taxAmount(vat)
                                        .netAmount(totalDebt)
                                        .status("PENDING")
                                        .referenceType("OFFLINE_CHECKOUT")
                                        .referenceId(cleanBookingId)
                                        .description("Ghi nợ hoa hồng (" + calc.getCommissionRatePercent() + "%) & VAT ("
                                                + calc.getTaxRatePercent() + "%) đơn Offline " + cleanBookingId
                                                + (roomNumber != null && !roomNumber.isBlank() ? (" · Phòng #" + roomNumber) : "")
                                                + " — Sàn thu vào cuối tháng")
                                        .createdAt(now)
                                        .updatedAt(now)
                                        .build();

                                Mono<HostAccountBalance> balMono = balanceRepository.findByHostId(hostId)
                                        .defaultIfEmpty(HostAccountBalance.builder()
                                                .hostId(hostId)
                                                .hostName(hostName != null && !hostName.isBlank() ? hostName : ("Host #" + hostId))
                                                .walletCode(walletCode)
                                                .openingBalance(BigDecimal.ZERO)
                                                .totalGmv(BigDecimal.ZERO)
                                                .commissionDue(BigDecimal.ZERO)
                                                .taxDue(BigDecimal.ZERO)
                                                .paymentReceived(BigDecimal.ZERO)
                                                .refundAdjustment(BigDecimal.ZERO)
                                                .netBalance(BigDecimal.ZERO)
                                                .availablePayoutBalance(BigDecimal.ZERO)
                                                .debtLockStatus("CLEAR")
                                                .currency("VND")
                                                .build())
                                        .flatMap(bal -> {
                                            if (bal.getWalletCode() == null || bal.getWalletCode().isBlank()) {
                                                bal.setWalletCode(walletCode);
                                            }
                                            bal.setTotalGmv(nz(bal.getTotalGmv()).add(roomAmount));
                                            bal.setCommissionDue(nz(bal.getCommissionDue()).add(comm));
                                            bal.setTaxDue(nz(bal.getTaxDue()).add(vat));
                                            bal.setNetBalance(nz(bal.getNetBalance()).add(totalDebt));
                                            bal.setUpdatedAt(now);
                                            return balanceRepository.save(bal);
                                        });

                                List<FinanceArchitectureService.JournalLineSpec> jLines = new ArrayList<>();
                                jLines.add(new FinanceArchitectureService.JournalLineSpec(
                                        "1100", "Platform Receivable", hostId, totalDebt, BigDecimal.ZERO,
                                        "Ghi nợ công nợ đơn Offline " + cleanBookingId + " (thu cuối tháng)"));
                                if (comm.signum() > 0) {
                                    jLines.add(new FinanceArchitectureService.JournalLineSpec(
                                            "4000", "Commission Revenue", hostId, BigDecimal.ZERO, comm,
                                            "Doanh thu hoa hồng sàn đơn Offline " + cleanBookingId));
                                }
                                if (vat.signum() > 0) {
                                    jLines.add(new FinanceArchitectureService.JournalLineSpec(
                                            "2020", "Tax Payable", hostId, BigDecimal.ZERO, vat,
                                            "Thuế VAT trên phí hoa hồng đơn Offline " + cleanBookingId));
                                }

                                return ledgerRepository.save(debtEntry)
                                        .then(balMono)
                                        .flatMap(savedBal -> financeArchitectureService.postBalancedJournal(
                                                        "OFFLINE_CHECKOUT_DEBT",
                                                        cleanBookingId,
                                                        "COMMISSION_RECEIVABLE_POSTED",
                                                        "Ghi nợ hoa hồng & VAT đơn Offline " + cleanBookingId + " cho " + savedBal.getHostName(),
                                                        "SYSTEM",
                                                        jLines
                                                ).onErrorResume(e -> Mono.empty())
                                                .thenReturn(Map.<String, Object>of(
                                                        "recorded", true,
                                                        "transactionId", txId,
                                                        "bookingId", cleanBookingId,
                                                        "hostId", hostId,
                                                        "commissionAmount", comm,
                                                        "vatAmount", vat,
                                                        "totalDebt", totalDebt,
                                                        "hostNetDebtBalance", nz(savedBal.getNetBalance())
                                                )));
                            });
                });
    }

    // -------------------------------------------------------------
    // 7C. End-of-Month Debt Collection Engine (Auto-Debit Wallet -> 2-Day Warning -> Auto-Lock Host)
    // -------------------------------------------------------------
    @Scheduled(cron = "0 0 23 L * *")
    public void scheduledEndOfMonthDebtCollection() {
        runMonthlyDebtCollection(false, false)
                .subscribe(
                        res -> {},
                        err -> {}
                );
    }

    @Scheduled(cron = "0 0 9 * * *")
    public void scheduledDailyOverdueLockEnforcement() {
        runMonthlyDebtCollection(true, false)
                .subscribe(
                        res -> {},
                        err -> {}
                );
    }

    // -------------------------------------------------------------
    // 7D. Daily Check-In & No-Show/Cancel Host Payout Auto-Job (Default 18:00 daily)
    // -------------------------------------------------------------
    @Scheduled(cron = "0 */5 * * * *")
    public void scheduledDailyHostCheckInPayoutCheck() {
        runDailyHostCheckInPayoutJob(false)
                .subscribe(
                        res -> {
                            Object affected = res.get("affectedCount");
                            if (affected instanceof Number n && n.intValue() > 0) {
                                log.info("[AUTO-PAYOUT-JOB] Disbursed {} bookings -> {}", n.intValue(), res.get("message"));
                            }
                        },
                        err -> log.warn("[AUTO-PAYOUT-JOB] Failed: {}", err.getMessage())
                );
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> runDailyHostCheckInPayoutJob(boolean forceRunIgnoreTime) {
        return platformSettingsService.getActiveSettingsEntity().flatMap(settings -> {
            String payoutTimeStr = (settings.getHostPayoutTime() != null && !settings.getHostPayoutTime().isBlank())
                    ? settings.getHostPayoutTime().trim()
                    : "18:00";
            java.time.LocalTime configuredTime;
            try {
                configuredTime = java.time.LocalTime.parse(payoutTimeStr.length() == 5 ? payoutTimeStr : "18:00");
            } catch (Exception e) {
                configuredTime = java.time.LocalTime.of(18, 0);
                payoutTimeStr = "18:00";
            }

            BigDecimal noShowCancelPct = settings.getNoShowCancelHostPayoutPercent() != null
                    ? settings.getNoShowCancelHostPayoutPercent().max(BigDecimal.ZERO).min(BigDecimal.valueOf(100))
                    : BigDecimal.valueOf(40.00);
            BigDecimal commRate = settings.getDefaultCommissionRate() != null
                    ? settings.getDefaultCommissionRate()
                    : BigDecimal.valueOf(10.00);
            BigDecimal vatRate = settings.getVatTaxRate() != null
                    ? settings.getVatTaxRate()
                    : BigDecimal.valueOf(8.00);

            if (!forceRunIgnoreTime) {
                if (!Boolean.TRUE.equals(settings.getAutoPayoutEnabled())) {
                    return Mono.just(Map.<String, Object>of(
                            "scannedCount", 0,
                            "affectedCount", 0,
                            "skipped", true,
                            "hostPayoutTime", payoutTimeStr,
                            "noShowCancelHostPayoutPercent", noShowCancelPct,
                            "message", "Tự động chi trả Host đang tắt trong Cấu hình sàn."
                    ));
                }
                if (java.time.LocalTime.now().isBefore(configuredTime)) {
                    return Mono.just(Map.<String, Object>of(
                            "scannedCount", 0,
                            "affectedCount", 0,
                            "skipped", true,
                            "hostPayoutTime", payoutTimeStr,
                            "noShowCancelHostPayoutPercent", noShowCancelPct,
                            "message", "Chưa tới khung giờ chi trả tự động (" + payoutTimeStr + " hàng ngày)."
                    ));
                }
            }

            final String finalPayoutTime = payoutTimeStr;

            String sql = """
                    SELECT b.id, b.room_number, b.booking_source, b.status,
                           CAST(b.check_in_date AS TEXT) AS check_in_date_str,
                           b.customer_name,
                           b.total_amount, b.deposit_paid, b.deposit, b.notes,
                           COALESCE(p.agent_id, b.agent_id) AS host_id,
                           p.name AS property_name
                    FROM bookings b
                    LEFT JOIN properties p ON p.id = b.property_id
                    WHERE COALESCE(b.valid_flag, 1) = 1
                      AND COALESCE(b.host_payout_status, 'PENDING') = 'PENDING'
                      AND LEFT(CAST(b.check_in_date AS TEXT), 10) <= TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD')
                      AND (
                           UPPER(COALESCE(b.booking_source, '')) IN ('ONLINE_MARKETPLACE', 'ONLINE_OTA')
                           OR LOWER(COALESCE(b.notes, '')) LIKE '%storefront%'
                           OR LOWER(COALESCE(b.notes, '')) LIKE '%sàn ota%'
                           OR LOWER(COALESCE(b.notes, '')) LIKE '%đặt hạng phòng%'
                      )
                      AND (
                           UPPER(COALESCE(b.status, '')) IN ('CHECKED_IN', 'CHECKED_OUT', 'CANCELLED', 'NO_SHOW')
                           OR (
                                UPPER(COALESCE(b.status, '')) = 'CONFIRMED'
                                AND LEFT(CAST(b.check_in_date AS TEXT), 10) < TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD')
                           )
                      )
                    ORDER BY b.check_in_date ASC, b.id ASC
                    """;

            return databaseClient.sql(sql)
                    .map((row, meta) -> {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("id", row.get("id", Long.class));
                        m.put("roomNumber", row.get("room_number", String.class));
                        m.put("status", row.get("status", String.class));
                        m.put("checkInDate", row.get("check_in_date_str", String.class));
                        m.put("customerName", row.get("customer_name", String.class));
                        m.put("totalAmount", row.get("total_amount", BigDecimal.class));
                        m.put("depositPaid", row.get("deposit_paid", BigDecimal.class));
                        m.put("deposit", row.get("deposit", BigDecimal.class));
                        m.put("hostId", row.get("host_id") != null ? String.valueOf(row.get("host_id")) : null);
                        m.put("propertyName", row.get("property_name", String.class));
                        return m;
                    })
                    .all()
                    .collectList()
                    .flatMap(candidates -> {
                        int scannedCount = candidates.size();
                        int[] checkInPaidCount = {0};
                        int[] noShowCancelPaidCount = {0};
                        int[] autoMarkedNoShowCount = {0};
                        BigDecimal[] totalDisbursed = {BigDecimal.ZERO};
                        BigDecimal[] totalPlatformNoShowShare = {BigDecimal.ZERO};
                        List<Map<String, Object>> details = new ArrayList<>();

                        return Flux.fromIterable(candidates).concatMap(bk -> {
                            Long bookingId = (Long) bk.get("id");
                            String hostId = (String) bk.get("hostId");
                            String rawStatus = bk.get("status") != null ? String.valueOf(bk.get("status")).toUpperCase() : "";
                            boolean autoMarkAsNoShow = "CONFIRMED".equals(rawStatus);
                            String status = autoMarkAsNoShow ? "NO_SHOW" : rawStatus;
                            String roomNum = bk.get("roomNumber") != null ? String.valueOf(bk.get("roomNumber")) : "";
                            if (bookingId == null || hostId == null || hostId.isBlank()) {
                                return Mono.empty();
                            }

                            BigDecimal depPaid = nz((BigDecimal) bk.get("depositPaid"));
                            BigDecimal dep = nz((BigDecimal) bk.get("deposit"));
                            BigDecimal totalAmt = nz((BigDecimal) bk.get("totalAmount"));
                            BigDecimal collectedOnline = depPaid.signum() > 0 ? depPaid : (dep.signum() > 0 ? dep : totalAmt);
                            if (collectedOnline.compareTo(BigDecimal.ZERO) <= 0) {
                                return Mono.empty();
                            }

                            boolean isCheckedIn = "CHECKED_IN".equals(status) || "CHECKED_OUT".equals(status);
                            boolean isCancelOrNoShow = "CANCELLED".equals(status) || "NO_SHOW".equals(status);
                            if (!isCheckedIn && !isCancelOrNoShow) {
                                return Mono.empty();
                            }

                            // Đơn Check-in: trừ VAT & hoa hồng sàn.
                            // Đơn No-Show / Hủy phòng: KHÔNG trừ hoa hồng (0%), chỉ trừ thuế VAT trên tổng tiền thu (vd: 1000 - 8% = 920), rồi ăn chia theo % cấu hình (Host 40% = 368, Sàn 60% = 552).
                            BigDecimal commissionAmt = isCancelOrNoShow
                                    ? BigDecimal.ZERO
                                    : collectedOnline.multiply(commRate).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                            BigDecimal vatAmt;
                            if (vatRate.signum() > 0) {
                                vatAmt = isCancelOrNoShow
                                        ? collectedOnline.multiply(vatRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
                                        : collectedOnline.multiply(vatRate).divide(BigDecimal.valueOf(100).add(vatRate), 2, RoundingMode.HALF_UP);
                            } else {
                                vatAmt = BigDecimal.ZERO;
                            }
                            BigDecimal netAfterTaxAndComm = collectedOnline.subtract(commissionAmt).subtract(vatAmt).max(BigDecimal.ZERO);

                            BigDecimal payoutAmount = isCheckedIn
                                    ? netAfterTaxAndComm
                                    : netAfterTaxAndComm.multiply(noShowCancelPct).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
                            BigDecimal platformNoShowShare = isCheckedIn
                                    ? BigDecimal.ZERO
                                    : netAfterTaxAndComm.subtract(payoutAmount).max(BigDecimal.ZERO);
                            BigDecimal platformSharePct = BigDecimal.valueOf(100).subtract(noShowCancelPct).max(BigDecimal.ZERO);
                            String nextPayoutStatus = isCheckedIn ? "PAID_CHECKIN" : "PAID_NOSHOW_CANCEL";

                            if (payoutAmount.compareTo(BigDecimal.ZERO) <= 0 && platformNoShowShare.compareTo(BigDecimal.ZERO) <= 0) {
                                return databaseClient.sql(
                                                "UPDATE bookings SET status = :bkSt, host_payout_status = :st, host_payout_amount = 0, platform_no_show_share = 0, host_payout_at = NOW() " +
                                                "WHERE id = :id AND COALESCE(host_payout_status, 'PENDING') = 'PENDING'")
                                        .bind("bkSt", status)
                                        .bind("st", nextPayoutStatus)
                                        .bind("id", bookingId)
                                        .fetch().rowsUpdated().then();
                            }

                            String walletCode = generateWalletCode(hostId);
                            String payoutNote = isCheckedIn
                                    ? ("Auto-Job (" + finalPayoutTime + ") chi trả 100% tiền phòng sau thuế VAT (" + vatRate + "%) & hoa hồng (" + commRate + "%) — Khách đã nhận phòng đơn BK-" + bookingId + (roomNum.isBlank() ? "" : " · P." + roomNum) + " vào Ví " + walletCode)
                                    : ("Auto-Job (" + finalPayoutTime + ") " + (autoMarkAsNoShow ? "tự chốt NO_SHOW & " : "") + "ăn chia No-Show/Hủy phòng: Host " + noShowCancelPct.stripTrailingZeros().toPlainString() + "% · Sàn " + platformSharePct.stripTrailingZeros().toPlainString() + "% (sau VAT " + vatRate + "%, không trừ hoa hồng) — Đơn BK-" + bookingId + (roomNum.isBlank() ? "" : " · P." + roomNum) + " vào Ví " + walletCode);

                            // Idempotent lock-and-mark on bookings before crediting Host Electronic Wallet & recording Platform Share
                            return databaseClient.sql(
                                            "UPDATE bookings SET status = :bkSt, host_payout_status = :st, host_payout_amount = :amt, platform_no_show_share = :pshare, host_payout_at = NOW() " +
                                            "WHERE id = :id AND COALESCE(host_payout_status, 'PENDING') = 'PENDING'")
                                    .bind("bkSt", status)
                                    .bind("st", nextPayoutStatus)
                                    .bind("amt", payoutAmount)
                                    .bind("pshare", platformNoShowShare)
                                    .bind("id", bookingId)
                                    .fetch()
                                    .rowsUpdated()
                                    .flatMap(updatedRows -> {
                                        if (updatedRows == null || updatedRows == 0L) {
                                            return Mono.empty();
                                        }
                                        Mono<Settlement> hostCreditMono = payoutAmount.compareTo(BigDecimal.ZERO) > 0
                                                ? creditHostWallet(hostId, payoutAmount, payoutNote)
                                                : Mono.empty();
                                        Mono<Void> platformLedgerMono = platformNoShowShare.compareTo(BigDecimal.ZERO) > 0
                                                ? ledgerRepository.save(FinancialLedger.builder()
                                                        .transactionId("NOSHOW-PLT-" + bookingId + "-" + System.currentTimeMillis())
                                                        .bookingId("BK-" + bookingId)
                                                        .hostId(hostId)
                                                        .transactionType("NOSHOW_PLATFORM_SHARE")
                                                        .direction("CREDIT")
                                                        .currency("VND")
                                                        .amount(platformNoShowShare)
                                                        .taxAmount(BigDecimal.ZERO)
                                                        .netAmount(platformNoShowShare)
                                                        .status("SETTLED")
                                                        .referenceType("BOOKING")
                                                        .referenceId("BK-" + bookingId)
                                                        .description("Auto-Job phần Sàn giữ lại (" + platformSharePct.stripTrailingZeros().toPlainString() + "% sau VAT, không trừ HH) đơn No-Show/Hủy BK-" + bookingId + " · Host nhận " + noShowCancelPct.stripTrailingZeros().toPlainString() + "% (" + payoutAmount.longValue() + "đ)")
                                                        .createdAt(LocalDateTime.now())
                                                        .updatedAt(LocalDateTime.now())
                                                        .build()).then()
                                                : Mono.empty();

                                        return hostCreditMono
                                                .flatMap(settle -> platformLedgerMono.thenReturn(settle))
                                                .switchIfEmpty(platformLedgerMono.then(Mono.empty()))
                                                .doOnSuccess(settle -> {
                                                    if (isCheckedIn) checkInPaidCount[0]++;
                                                    else {
                                                        noShowCancelPaidCount[0]++;
                                                        if (autoMarkAsNoShow) autoMarkedNoShowCount[0]++;
                                                    }
                                                    totalDisbursed[0] = totalDisbursed[0].add(payoutAmount);
                                                    totalPlatformNoShowShare[0] = totalPlatformNoShowShare[0].add(platformNoShowShare);
                                                    Map<String, Object> d = new LinkedHashMap<>();
                                                    d.put("bookingId", "BK-" + bookingId);
                                                    d.put("propertyName", bk.get("propertyName") != null ? String.valueOf(bk.get("propertyName")) : "");
                                                    d.put("roomNumber", roomNum);
                                                    d.put("checkInDate", bk.get("checkInDate") != null ? String.valueOf(bk.get("checkInDate")) : "");
                                                    d.put("customerName", bk.get("customerName") != null ? String.valueOf(bk.get("customerName")) : "");
                                                    d.put("hostId", hostId);
                                                    d.put("walletCode", walletCode);
                                                    d.put("bookingStatus", status);
                                                    d.put("autoMarkedNoShow", autoMarkAsNoShow);
                                                    d.put("payoutType", nextPayoutStatus);
                                                    d.put("collectedOnline", collectedOnline);
                                                    d.put("commissionDeducted", commissionAmt);
                                                    d.put("vatDeducted", vatAmt);
                                                    d.put("netAfterTaxAndComm", netAfterTaxAndComm);
                                                    d.put("payoutRatioPercent", isCheckedIn ? BigDecimal.valueOf(100) : noShowCancelPct);
                                                    d.put("platformSharePercent", isCheckedIn ? BigDecimal.ZERO : platformSharePct);
                                                    d.put("hostPayoutAmount", payoutAmount);
                                                    d.put("platformNoShowShare", platformNoShowShare);
                                                    d.put("settlementCode", settle != null ? settle.getSettlementCode() : null);
                                                    details.add(d);
                                                }).then();
                                    });
                        }).then(Mono.fromSupplier(() -> {
                            int affected = checkInPaidCount[0] + noShowCancelPaidCount[0];
                            BigDecimal platformSharePct = BigDecimal.valueOf(100).subtract(noShowCancelPct).max(BigDecimal.ZERO);
                            String msg = String.format(
                                    "Auto-Job quét %d đơn Online: xử lý %d đơn (%d nhận phòng 100%%, %d hủy/no-show [%d tự chốt NO_SHOW] chia Host %s%% / Sàn %s%%) · Trả Ví Host: %,dđ · Sàn hưởng No-Show: %,dđ",
                                    scannedCount, affected, checkInPaidCount[0], noShowCancelPaidCount[0], autoMarkedNoShowCount[0],
                                    noShowCancelPct.stripTrailingZeros().toPlainString(),
                                    platformSharePct.stripTrailingZeros().toPlainString(),
                                    totalDisbursed[0].longValue(),
                                    totalPlatformNoShowShare[0].longValue()
                            );
                            Map<String, Object> out = new LinkedHashMap<>();
                            out.put("scannedCount", scannedCount);
                            out.put("affectedCount", affected);
                            out.put("checkInPaidCount", checkInPaidCount[0]);
                            out.put("noShowCancelPaidCount", noShowCancelPaidCount[0]);
                            out.put("autoMarkedNoShowCount", autoMarkedNoShowCount[0]);
                            out.put("totalDisbursed", totalDisbursed[0]);
                            out.put("totalPlatformNoShowShare", totalPlatformNoShowShare[0]);
                            out.put("hostPayoutTime", finalPayoutTime);
                            out.put("noShowCancelHostPayoutPercent", noShowCancelPct);
                            out.put("platformNoShowSharePercent", platformSharePct);
                            out.put("message", msg);
                            out.put("details", details);
                            return out;
                        }));
                    });
        });
    }

    /**
     * Admin view: Complete Host vs Platform split breakdown for Online-paid No-Show / Cancelled bookings
     * (plus overdue CONFIRMED online bookings past check-in date where guest has not arrived).
     */
    public Mono<Map<String, Object>> getAdminNoShowSplits() {
        return getAdminNoShowSplits(null, null);
    }

    public Mono<Map<String, Object>> getAdminNoShowSplits(String dateFrom, String dateTo) {
        return platformSettingsService.getActiveSettingsEntity().flatMap(settings -> {
            BigDecimal commRate = settings.getDefaultCommissionRate() != null ? settings.getDefaultCommissionRate() : BigDecimal.valueOf(10);
            BigDecimal vatRate = settings.getVatTaxRate() != null ? settings.getVatTaxRate() : BigDecimal.valueOf(8);
            BigDecimal hostSharePct = settings.getNoShowCancelHostPayoutPercent() != null
                    ? settings.getNoShowCancelHostPayoutPercent()
                    : BigDecimal.valueOf(40);
            BigDecimal platformSharePct = BigDecimal.valueOf(100).subtract(hostSharePct).max(BigDecimal.ZERO);
            String payoutTime = (settings.getHostPayoutTime() != null && !settings.getHostPayoutTime().isBlank())
                    ? settings.getHostPayoutTime().trim()
                    : "18:00";

            String normFrom = dateFrom != null ? dateFrom.trim() : "";
            String normTo = dateTo != null ? dateTo.trim() : "";
            if (!normFrom.isEmpty() && !normTo.isEmpty() && normFrom.compareTo(normTo) > 0) {
                String tmp = normFrom;
                normFrom = normTo;
                normTo = tmp;
            }
            final String finalFrom = normFrom;
            final String finalTo = normTo;

            StringBuilder sqlBuilder = new StringBuilder("""
                    SELECT b.id, b.room_number, b.booking_source, b.status,
                           CAST(b.check_in_date AS TEXT) AS check_in_date_str,
                           b.customer_name,
                           b.total_amount, b.deposit_paid, b.deposit, b.notes,
                           COALESCE(b.host_payout_status, 'PENDING') AS host_payout_status,
                           COALESCE(b.host_payout_amount, 0) AS host_payout_amount,
                           COALESCE(b.platform_no_show_share, 0) AS platform_no_show_share,
                           TO_CHAR(b.host_payout_at, 'YYYY-MM-DD"T"HH24:MI:SS') AS host_payout_at_str,
                           COALESCE(p.agent_id, b.agent_id) AS host_id,
                           p.name AS property_name,
                           (LEFT(CAST(b.check_in_date AS TEXT), 10) < TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD')) AS is_past_checkin
                    FROM bookings b
                    LEFT JOIN properties p ON p.id = b.property_id
                    WHERE COALESCE(b.valid_flag, 1) = 1
                      AND (
                           UPPER(COALESCE(b.booking_source, '')) IN ('ONLINE_MARKETPLACE', 'ONLINE_OTA')
                           OR LOWER(COALESCE(b.notes, '')) LIKE '%storefront%'
                           OR LOWER(COALESCE(b.notes, '')) LIKE '%sàn ota%'
                           OR LOWER(COALESCE(b.notes, '')) LIKE '%đặt hạng phòng%'
                      )
                      AND (
                           UPPER(COALESCE(b.status, '')) IN ('CANCELLED', 'NO_SHOW')
                           OR (UPPER(COALESCE(b.status, '')) = 'CONFIRMED' AND LEFT(CAST(b.check_in_date AS TEXT), 10) < TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD'))
                      )
                    """);
            if (!finalFrom.isEmpty()) {
                sqlBuilder.append(" AND LEFT(CAST(b.check_in_date AS TEXT), 10) >= :dateFrom ");
            }
            if (!finalTo.isEmpty()) {
                sqlBuilder.append(" AND LEFT(CAST(b.check_in_date AS TEXT), 10) <= :dateTo ");
            }
            sqlBuilder.append(" ORDER BY b.id DESC LIMIT 200 ");

            org.springframework.r2dbc.core.DatabaseClient.GenericExecuteSpec spec = databaseClient.sql(sqlBuilder.toString());
            if (!finalFrom.isEmpty()) {
                spec = spec.bind("dateFrom", finalFrom);
            }
            if (!finalTo.isEmpty()) {
                spec = spec.bind("dateTo", finalTo);
            }

            return Mono.zip(
                    spec.map((row, meta) -> {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("id", row.get("id", Long.class));
                        m.put("roomNumber", row.get("room_number", String.class));
                        m.put("status", row.get("status", String.class));
                        m.put("checkInDate", row.get("check_in_date_str", String.class));
                        m.put("customerName", row.get("customer_name", String.class));
                        m.put("totalAmount", row.get("total_amount", BigDecimal.class));
                        m.put("depositPaid", row.get("deposit_paid", BigDecimal.class));
                        m.put("deposit", row.get("deposit", BigDecimal.class));
                        m.put("hostPayoutStatus", row.get("host_payout_status", String.class));
                        m.put("hostPayoutAmount", row.get("host_payout_amount", BigDecimal.class));
                        m.put("platformNoShowShare", row.get("platform_no_show_share", BigDecimal.class));
                        m.put("hostPayoutAt", row.get("host_payout_at_str", String.class));
                        m.put("hostId", row.get("host_id") != null ? String.valueOf(row.get("host_id")) : "");
                        m.put("propertyName", row.get("property_name", String.class));
                        m.put("isPastCheckIn", Boolean.TRUE.equals(row.get("is_past_checkin", Boolean.class)));
                        return m;
                    }).all().collectList(),
                    balanceRepository.findAll().collectList()
            ).map(tuple -> {
                List<Map<String, Object>> rows = tuple.getT1();
                Map<String, HostAccountBalance> balByHost = new HashMap<>();
                for (HostAccountBalance b : tuple.getT2()) {
                    if (b.getHostId() != null) balByHost.put(b.getHostId(), b);
                }

                List<Map<String, Object>> items = new ArrayList<>();
                int settledCount = 0;
                int pendingCount = 0;
                int overdueUncheckedInCount = 0;

                BigDecimal totalCollectedOnline = BigDecimal.ZERO;
                BigDecimal totalVatDeducted = BigDecimal.ZERO;
                BigDecimal totalCommissionDeducted = BigDecimal.ZERO;
                BigDecimal totalNetSplittable = BigDecimal.ZERO;
                BigDecimal totalHostShare = BigDecimal.ZERO;
                BigDecimal totalPlatformShare = BigDecimal.ZERO;
                BigDecimal settledHostShare = BigDecimal.ZERO;
                BigDecimal settledPlatformShare = BigDecimal.ZERO;
                BigDecimal pendingHostShare = BigDecimal.ZERO;
                BigDecimal pendingPlatformShare = BigDecimal.ZERO;

                for (Map<String, Object> r : rows) {
                    Long bkId = (Long) r.get("id");
                    String bkStatus = r.get("status") != null ? String.valueOf(r.get("status")).toUpperCase() : "";
                    String hostId = String.valueOf(r.getOrDefault("hostId", ""));
                    BigDecimal depPaid = nz((BigDecimal) r.get("depositPaid"));
                    BigDecimal dep = nz((BigDecimal) r.get("deposit"));
                    BigDecimal totalAmt = nz((BigDecimal) r.get("totalAmount"));
                    BigDecimal collectedOnline = depPaid.signum() > 0 ? depPaid : (dep.signum() > 0 ? dep : totalAmt);
                    if (collectedOnline.compareTo(BigDecimal.ZERO) <= 0) continue;

                    // Khoản ăn chia No-Show / Hủy phòng: KHÔNG tính hoa hồng sàn (0%), chỉ trừ thuế VAT (vd: 1000 - 8% = 920), sau đó chia Host 40% (368) / Sàn 60% (552)
                    BigDecimal commissionAmt = BigDecimal.ZERO;
                    BigDecimal vatAmt = vatRate.signum() > 0
                            ? collectedOnline.multiply(vatRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
                            : BigDecimal.ZERO;
                    BigDecimal netAfterTaxAndComm = collectedOnline.subtract(vatAmt).max(BigDecimal.ZERO);

                    String payoutStatus = String.valueOf(r.getOrDefault("hostPayoutStatus", "PENDING")).toUpperCase();
                    boolean isSettled = "PAID_NOSHOW_CANCEL".equals(payoutStatus) || "PAID_CHECKIN".equals(payoutStatus);
                    boolean isOverdueCandidate = "CONFIRMED".equals(bkStatus) && Boolean.TRUE.equals(r.get("isPastCheckIn"));

                    BigDecimal savedHostAmt = nz((BigDecimal) r.get("hostPayoutAmount"));
                    BigDecimal savedPlatformAmt = nz((BigDecimal) r.get("platformNoShowShare"));

                    BigDecimal hostShareAmt = (isSettled && savedHostAmt.signum() > 0)
                            ? savedHostAmt
                            : netAfterTaxAndComm.multiply(hostSharePct).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
                    BigDecimal platformShareAmt = (isSettled && savedPlatformAmt.signum() > 0)
                            ? savedPlatformAmt
                            : netAfterTaxAndComm.subtract(hostShareAmt).max(BigDecimal.ZERO);

                    if (isSettled) {
                        settledCount++;
                        settledHostShare = settledHostShare.add(hostShareAmt);
                        settledPlatformShare = settledPlatformShare.add(platformShareAmt);
                    } else if (isOverdueCandidate) {
                        overdueUncheckedInCount++;
                        pendingHostShare = pendingHostShare.add(hostShareAmt);
                        pendingPlatformShare = pendingPlatformShare.add(platformShareAmt);
                    } else {
                        pendingCount++;
                        pendingHostShare = pendingHostShare.add(hostShareAmt);
                        pendingPlatformShare = pendingPlatformShare.add(platformShareAmt);
                    }

                    totalCollectedOnline = totalCollectedOnline.add(collectedOnline);
                    totalVatDeducted = totalVatDeducted.add(vatAmt);
                    totalCommissionDeducted = totalCommissionDeducted.add(commissionAmt);
                    totalNetSplittable = totalNetSplittable.add(netAfterTaxAndComm);
                    totalHostShare = totalHostShare.add(hostShareAmt);
                    totalPlatformShare = totalPlatformShare.add(platformShareAmt);

                    HostAccountBalance hb = balByHost.get(hostId);
                    String hostName = hb != null && hb.getHostName() != null ? hb.getHostName() : ("Host #" + hostId);
                    String walletCode = hb != null && hb.getWalletCode() != null && !hb.getWalletCode().isBlank()
                            ? hb.getWalletCode()
                            : generateWalletCode(hostId);
                    String checkInRaw = r.get("checkInDate") != null ? String.valueOf(r.get("checkInDate")) : "";
                    String checkInShort = checkInRaw.length() >= 10 ? checkInRaw.substring(0, 10) : checkInRaw;

                    Map<String, Object> item = new LinkedHashMap<>();
                    item.put("bookingId", bkId);
                    item.put("bookingCode", "BK-" + bkId);
                    item.put("hostId", hostId);
                    item.put("hostName", hostName);
                    item.put("walletCode", walletCode);
                    item.put("propertyName", r.get("propertyName") != null ? r.get("propertyName") : "Cơ sở lưu trú");
                    item.put("roomNumber", r.get("roomNumber") != null ? r.get("roomNumber") : "");
                    item.put("checkInDate", checkInShort);
                    item.put("bookingStatus", bkStatus);
                    item.put("isOverdueNoShowCandidate", isOverdueCandidate);
                    item.put("payoutStatus", isSettled ? "SETTLED" : (isOverdueCandidate ? "OVERDUE_UNMARKED" : "PENDING_SPLIT"));
                    item.put("collectedOnline", collectedOnline);
                    item.put("vatAmount", vatAmt);
                    item.put("commissionAmount", commissionAmt);
                    item.put("netAfterTaxAndComm", netAfterTaxAndComm);
                    item.put("hostSharePercent", hostSharePct);
                    item.put("hostShareAmount", hostShareAmt);
                    item.put("platformSharePercent", platformSharePct);
                    item.put("platformShareAmount", platformShareAmt);
                    item.put("paidAt", r.get("hostPayoutAt"));
                    items.add(item);
                }

                Map<String, Object> policy = new LinkedHashMap<>();
                policy.put("autoPayoutEnabled", Boolean.TRUE.equals(settings.getAutoPayoutEnabled()));
                policy.put("hostPayoutTime", payoutTime);
                policy.put("hostSharePercent", hostSharePct);
                policy.put("platformSharePercent", platformSharePct);
                policy.put("commissionRate", BigDecimal.ZERO);
                policy.put("vatRate", vatRate);

                Map<String, Object> summary = new LinkedHashMap<>();
                summary.put("totalCases", items.size());
                summary.put("settledCount", settledCount);
                summary.put("pendingCount", pendingCount);
                summary.put("overdueUncheckedInCount", overdueUncheckedInCount);
                summary.put("totalCollectedOnline", totalCollectedOnline);
                summary.put("totalVatDeducted", totalVatDeducted);
                summary.put("totalCommissionDeducted", totalCommissionDeducted);
                summary.put("totalNetSplittable", totalNetSplittable);
                summary.put("totalHostShare", totalHostShare);
                summary.put("totalPlatformShare", totalPlatformShare);
                summary.put("settledHostShare", settledHostShare);
                summary.put("settledPlatformShare", settledPlatformShare);
                summary.put("pendingHostShare", pendingHostShare);
                summary.put("pendingPlatformShare", pendingPlatformShare);

                Map<String, Object> out = new LinkedHashMap<>();
                out.put("policy", policy);
                out.put("summary", summary);
                out.put("items", items);
                return out;
            });
        });
    }

    /**
     * Admin 1-click action: Mark an overdue CONFIRMED booking as NO_SHOW (if needed)
     * and immediately execute the Host vs Platform split (e.g. Host 40% -> Electronic Wallet, Platform 60% -> Ledger).
     */
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> settleSingleNoShowBooking(Long bookingId) {
        if (bookingId == null) {
            return Mono.error(new IllegalArgumentException("Thiếu mã đơn đặt phòng."));
        }
        return platformSettingsService.getActiveSettingsEntity().flatMap(settings -> {
            BigDecimal commRate = settings.getDefaultCommissionRate() != null ? settings.getDefaultCommissionRate() : BigDecimal.valueOf(10);
            BigDecimal vatRate = settings.getVatTaxRate() != null ? settings.getVatTaxRate() : BigDecimal.valueOf(8);
            BigDecimal hostSharePct = settings.getNoShowCancelHostPayoutPercent() != null
                    ? settings.getNoShowCancelHostPayoutPercent()
                    : BigDecimal.valueOf(40);
            BigDecimal platformSharePct = BigDecimal.valueOf(100).subtract(hostSharePct).max(BigDecimal.ZERO);

            String fetchSql = """
                    SELECT b.id, b.room_number, b.status, b.total_amount, b.deposit_paid, b.deposit,
                           COALESCE(b.host_payout_status, 'PENDING') AS host_payout_status,
                           COALESCE(p.agent_id, b.agent_id) AS host_id
                    FROM bookings b
                    LEFT JOIN properties p ON p.id = b.property_id
                    WHERE b.id = :id AND COALESCE(b.valid_flag, 1) = 1
                    """;

            return databaseClient.sql(fetchSql)
                    .bind("id", bookingId)
                    .map((row, meta) -> {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("id", row.get("id", Long.class));
                        m.put("roomNumber", row.get("room_number", String.class));
                        m.put("status", row.get("status", String.class));
                        m.put("totalAmount", row.get("total_amount", BigDecimal.class));
                        m.put("depositPaid", row.get("deposit_paid", BigDecimal.class));
                        m.put("deposit", row.get("deposit", BigDecimal.class));
                        m.put("hostPayoutStatus", row.get("host_payout_status", String.class));
                        m.put("hostId", row.get("host_id") != null ? String.valueOf(row.get("host_id")) : "");
                        return m;
                    })
                    .one()
                    .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy đơn BK-" + bookingId)))
                    .flatMap(bk -> {
                        String payoutStatus = String.valueOf(bk.getOrDefault("hostPayoutStatus", "PENDING")).toUpperCase();
                        if (!"PENDING".equals(payoutStatus)) {
                            return Mono.error(new IllegalStateException("Đơn BK-" + bookingId + " đã được chia tiền trước đó (" + payoutStatus + ")."));
                        }
                        String hostId = String.valueOf(bk.getOrDefault("hostId", ""));
                        String curStatus = String.valueOf(bk.getOrDefault("status", "")).toUpperCase();
                        String nextBookingStatus = ("CANCELLED".equals(curStatus) || "NO_SHOW".equals(curStatus)) ? curStatus : "NO_SHOW";
                        String roomNum = bk.get("roomNumber") != null ? String.valueOf(bk.get("roomNumber")) : "";

                        BigDecimal depPaid = nz((BigDecimal) bk.get("depositPaid"));
                        BigDecimal dep = nz((BigDecimal) bk.get("deposit"));
                        BigDecimal totalAmt = nz((BigDecimal) bk.get("totalAmount"));
                        BigDecimal collectedOnline = depPaid.signum() > 0 ? depPaid : (dep.signum() > 0 ? dep : totalAmt);
                        if (collectedOnline.compareTo(BigDecimal.ZERO) <= 0) {
                            return Mono.error(new IllegalStateException("Đơn BK-" + bookingId + " chưa có số tiền thanh toán Online."));
                        }

                        // Ăn chia No-Show / Hủy phòng: KHÔNG tính hoa hồng sàn (0%), chỉ trừ thuế VAT trên số tiền thu từ khách (vd: 1000 - 8% = 920), chia Host % cấu hình (40% = 368)
                        BigDecimal commissionAmt = BigDecimal.ZERO;
                        BigDecimal vatAmt = vatRate.signum() > 0
                                ? collectedOnline.multiply(vatRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
                                : BigDecimal.ZERO;
                        BigDecimal netAfterTaxAndComm = collectedOnline.subtract(vatAmt).max(BigDecimal.ZERO);
                        BigDecimal hostShareAmt = netAfterTaxAndComm.multiply(hostSharePct)
                                .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
                        BigDecimal platformShareAmt = netAfterTaxAndComm.subtract(hostShareAmt).max(BigDecimal.ZERO);
                        String walletCode = generateWalletCode(hostId);

                        String payoutNote = "Admin chốt ăn chia No-Show/Hủy phòng: Host "
                                + hostSharePct.stripTrailingZeros().toPlainString() + "% · Sàn "
                                + platformSharePct.stripTrailingZeros().toPlainString() + "% (sau VAT "
                                + vatRate + "%, không trừ hoa hồng) — Đơn BK-" + bookingId
                                + (roomNum.isBlank() ? "" : " · P." + roomNum) + " vào Ví " + walletCode;

                        return databaseClient.sql(
                                        "UPDATE bookings SET status = :bkSt, host_payout_status = 'PAID_NOSHOW_CANCEL', " +
                                        "host_payout_amount = :hAmt, platform_no_show_share = :pAmt, host_payout_at = NOW() " +
                                        "WHERE id = :id AND COALESCE(host_payout_status, 'PENDING') = 'PENDING'")
                                .bind("bkSt", nextBookingStatus)
                                .bind("hAmt", hostShareAmt)
                                .bind("pAmt", platformShareAmt)
                                .bind("id", bookingId)
                                .fetch()
                                .rowsUpdated()
                                .flatMap(rows -> {
                                    if (rows == null || rows == 0L) {
                                        return Mono.error(new IllegalStateException("Đơn BK-" + bookingId + " đã được xử lý đồng thời."));
                                    }
                                    Mono<Void> hostMono = hostShareAmt.compareTo(BigDecimal.ZERO) > 0
                                            ? creditHostWallet(hostId, hostShareAmt, payoutNote).then()
                                            : Mono.empty();
                                    Mono<Void> platformMono = platformShareAmt.compareTo(BigDecimal.ZERO) > 0
                                            ? ledgerRepository.save(FinancialLedger.builder()
                                                    .transactionId("NOSHOW-PLT-" + bookingId + "-" + System.currentTimeMillis())
                                                    .bookingId("BK-" + bookingId)
                                                    .hostId(hostId)
                                                    .transactionType("NOSHOW_PLATFORM_SHARE")
                                                    .direction("CREDIT")
                                                    .currency("VND")
                                                    .amount(platformShareAmt)
                                                    .taxAmount(BigDecimal.ZERO)
                                                    .netAmount(platformShareAmt)
                                                    .status("SETTLED")
                                                    .referenceType("BOOKING")
                                                    .referenceId("BK-" + bookingId)
                                                    .description("Phần Sàn giữ lại (" + platformSharePct.stripTrailingZeros().toPlainString() + "% sau VAT, không trừ HH) đơn No-Show/Hủy BK-" + bookingId + " · Host nhận " + hostSharePct.stripTrailingZeros().toPlainString() + "% (" + hostShareAmt.longValue() + "đ)")
                                                    .createdAt(LocalDateTime.now())
                                                    .updatedAt(LocalDateTime.now())
                                                    .build()).then()
                                            : Mono.empty();

                                    return hostMono.then(platformMono).then(Mono.fromSupplier(() -> {
                                        Map<String, Object> out = new LinkedHashMap<>();
                                        out.put("bookingCode", "BK-" + bookingId);
                                        out.put("bookingStatus", nextBookingStatus);
                                        out.put("hostId", hostId);
                                        out.put("walletCode", walletCode);
                                        out.put("hostSharePercent", hostSharePct);
                                        out.put("hostShareAmount", hostShareAmt);
                                        out.put("platformSharePercent", platformSharePct);
                                        out.put("platformShareAmount", platformShareAmt);
                                        out.put("message", String.format(
                                                "Đã chốt ăn chia BK-%d: Ví Host %s nhận %,dđ (%s%%) · Sàn giữ lại %,dđ (%s%%).",
                                                bookingId, walletCode, hostShareAmt.longValue(),
                                                hostSharePct.stripTrailingZeros().toPlainString(),
                                                platformShareAmt.longValue(),
                                                platformSharePct.stripTrailingZeros().toPlainString()
                                        ));
                                        return out;
                                    }));
                                });
                    });
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Map<String, Object>> runMonthlyDebtCollection(boolean enforceExpiredLocksOnly, boolean forceLockOverdueNow) {
        LocalDateTime now = LocalDateTime.now();
        java.time.format.DateTimeFormatter fmt = java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

        return Mono.zip(
                balanceRepository.findAll().collectList(),
                ledgerRepository.findAll().collectList()
        ).flatMap(tuple -> {
            List<HostAccountBalance> balances = tuple.getT1();
            List<FinancialLedger> allLedgers = tuple.getT2();

            Map<String, List<FinancialLedger>> unpaidByHost = new HashMap<>();
            for (FinancialLedger l : allLedgers) {
                if (("HOST_PAYABLE".equalsIgnoreCase(l.getTransactionType())
                        || "COMMISSION_DUE".equalsIgnoreCase(l.getTransactionType()))
                        && !"SETTLED".equalsIgnoreCase(l.getStatus())
                        && l.getHostId() != null) {
                    unpaidByHost.computeIfAbsent(l.getHostId(), k -> new ArrayList<>()).add(l);
                }
            }

            List<Map<String, Object>> details = new ArrayList<>();
            int[] autoCollectedCount = {0};
            int[] warnedCount = {0};
            int[] lockedCount = {0};
            BigDecimal[] totalCollectedAmount = {BigDecimal.ZERO};

            return Flux.fromIterable(balances).concatMap(bal -> {
                String hostId = bal.getHostId();
                List<FinancialLedger> unpaidItems = unpaidByHost.getOrDefault(hostId, Collections.emptyList());
                BigDecimal ledgerDebt = unpaidItems.stream()
                        .map(l -> nz(l.getNetAmount()).signum() > 0 ? nz(l.getNetAmount()) : nz(l.getAmount()).add(nz(l.getTaxAmount())))
                        .reduce(BigDecimal.ZERO, BigDecimal::add);
                BigDecimal debt = ledgerDebt.max(nz(bal.getNetBalance()));

                if (debt.compareTo(BigDecimal.ZERO) <= 0) {
                    return Mono.empty();
                }

                String walletCode = resolveWalletCode(bal.getWalletCode(), hostId);
                bal.setWalletCode(walletCode);
                BigDecimal walletAvail = nz(bal.getAvailablePayoutBalance());

                // CASE 1: Host Electronic Wallet has enough balance -> Auto-deduct straight from Wallet!
                if (!enforceExpiredLocksOnly && walletAvail.compareTo(debt) >= 0) {
                    String settleCode = "ST-MTH-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
                    BigDecimal commPart = unpaidItems.stream().map(l -> nz(l.getAmount())).reduce(BigDecimal.ZERO, BigDecimal::add);
                    BigDecimal taxPart = unpaidItems.stream().map(l -> nz(l.getTaxAmount())).reduce(BigDecimal.ZERO, BigDecimal::add);
                    if (commPart.signum() == 0 && taxPart.signum() == 0) {
                        commPart = debt;
                    }

                    Settlement autoSettle = Settlement.builder()
                            .settlementCode(settleCode)
                            .hostId(hostId)
                            .hostName(bal.getHostName() != null ? bal.getHostName() : ("Host #" + hostId))
                            .walletCode(walletCode)
                            .periodStart(now.minusDays(30))
                            .periodEnd(now)
                            .totalGmv(commPart.multiply(BigDecimal.valueOf(10)))
                            .totalCommission(commPart)
                            .totalTax(taxPart)
                            .amountDue(debt)
                            .payoutAmount(debt)
                            .paymentMethod("HOST_WALLET_AUTO_DEBIT")
                            .settlementType("HOST_PAYABLE_COMMISSION")
                            .status("SETTLED")
                            .dueDate(now)
                            .paidAt(now)
                            .bankName("Ví điện tử SmartStay")
                            .bankAccount(walletCode)
                            .bankOwner(bal.getHostName())
                            .note("Tự động khấu trừ công nợ phí sàn & VAT cuối tháng từ Ví điện tử " + walletCode)
                            .createdAt(now)
                            .build();

                    FinancialLedger creditEntry = FinancialLedger.builder()
                            .transactionId("TX-MTH-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                            .hostId(hostId)
                            .transactionType("HOST_SETTLEMENT")
                            .direction("CREDIT")
                            .currency("VND")
                            .amount(debt)
                            .taxAmount(BigDecimal.ZERO)
                            .netAmount(debt)
                            .status("SETTLED")
                            .referenceType("MONTHLY_WALLET_DEBIT")
                            .referenceId(settleCode)
                            .description("Sàn tự động thu " + debt + " VND phí hoa hồng & VAT cuối tháng từ Ví " + walletCode)
                            .createdAt(now)
                            .updatedAt(now)
                            .build();

                    boolean wasLocked = "LOCKED".equalsIgnoreCase(bal.getDebtLockStatus());
                    bal.setAvailablePayoutBalance(walletAvail.subtract(debt).max(BigDecimal.ZERO));
                    bal.setPaymentReceived(nz(bal.getPaymentReceived()).add(debt));
                    bal.setNetBalance(BigDecimal.ZERO);
                    bal.setDebtLockStatus("CLEAR");
                    bal.setDebtWarningSentAt(null);
                    bal.setDebtLockDeadline(null);
                    bal.setUpdatedAt(now);

                    List<FinanceArchitectureService.JournalLineSpec> jLines = List.of(
                            new FinanceArchitectureService.JournalLineSpec("2040", "Host Electronic Wallet", hostId, debt, BigDecimal.ZERO,
                                    "Khấu trừ tự động công nợ cuối tháng từ Ví " + walletCode),
                            new FinanceArchitectureService.JournalLineSpec("1100", "Platform Receivable", hostId, BigDecimal.ZERO, debt,
                                    "Tất toán công nợ phải thu cuối tháng " + settleCode)
                    );

                    Mono<Void> markUnpaid = Flux.fromIterable(unpaidItems)
                            .flatMap(item -> {
                                item.setStatus("SETTLED");
                                item.setUpdatedAt(now);
                                return ledgerRepository.save(item);
                            }).then();

                    return markUnpaid
                            .then(settlementRepository.save(autoSettle))
                            .then(ledgerRepository.save(creditEntry))
                            .then(balanceRepository.save(bal))
                            .then(financeArchitectureService.postBalancedJournal(
                                    "MONTHLY_DEBT_COLLECTION", settleCode, "RECEIVABLE_AUTO_DEBITED",
                                    "Thu công nợ cuối tháng tự động từ Ví " + walletCode + " (" + bal.getHostName() + ")",
                                    "SYSTEM", jLines
                            ).onErrorResume(e -> Mono.empty()))
                            .then(wasLocked
                                    ? notificationDispatcher.setHostAccountLockStatus(hostId, false, "Đã tự động trừ đủ công nợ cuối tháng từ ví").then()
                                    : Mono.empty())
                            .doOnSuccess(v -> {
                                autoCollectedCount[0]++;
                                totalCollectedAmount[0] = totalCollectedAmount[0].add(debt);
                                String amtStr = String.format("%,dđ", debt.longValue());
                                notificationDispatcher.notifyHostByHostId(
                                        hostId,
                                        "SmartStay Finance",
                                        "DEBT_AUTO_COLLECTED",
                                        "Đã tự động thu " + amtStr + " phí sàn cuối tháng từ Ví " + walletCode,
                                        "Hệ thống đã khấu trừ " + amtStr + " công nợ hoa hồng & VAT các đơn Offline từ Ví điện tử " + walletCode + " (Phiếu " + settleCode + ").",
                                        "/agent"
                                );
                                Map<String, Object> row = new LinkedHashMap<>();
                                row.put("hostId", hostId);
                                row.put("hostName", bal.getHostName());
                                row.put("walletCode", walletCode);
                                row.put("debtAmount", debt);
                                row.put("walletBalanceBefore", walletAvail);
                                row.put("action", "AUTO_DEBITED_FROM_WALLET");
                                row.put("settlementCode", settleCode);
                                details.add(row);
                            });
                }

                // CASE 2: Insufficient Wallet Balance -> 2-Day Warning OR Auto-Lock Host if past 2-day deadline
                boolean alreadyWarned = bal.getDebtLockDeadline() != null;
                boolean deadlineExpired = alreadyWarned && (now.isAfter(bal.getDebtLockDeadline()) || forceLockOverdueNow);

                if (deadlineExpired) {
                    if ("LOCKED".equalsIgnoreCase(bal.getDebtLockStatus())) {
                        return Mono.empty();
                    }
                    bal.setDebtLockStatus("LOCKED");
                    bal.setUpdatedAt(now);

                    return balanceRepository.save(bal)
                            .then(notificationDispatcher.setHostAccountLockStatus(hostId, true,
                                    "Tự động khóa do quá hạn 2 ngày chưa thanh toán công nợ phí sàn cuối tháng (" + debt + "đ)"))
                            .doOnSuccess(lockedOk -> {
                                lockedCount[0]++;
                                String amtStr = String.format("%,dđ", debt.longValue());
                                notificationDispatcher.notifyHostByHostId(
                                        hostId,
                                        "SmartStay Finance",
                                        "HOST_ACCOUNT_LOCKED_DEBT",
                                        "Tài khoản chủ cơ sở đã bị khóa do quá hạn thanh toán công nợ",
                                        "Đã quá hạn 2 ngày kể từ cảnh báo nhưng công nợ phí sàn " + amtStr + " chưa được tất toán. Tài khoản chủ cơ sở đã tạm khóa — vui lòng liên hệ Tài chính SmartStay để thanh toán và mở khóa.",
                                        "/agent"
                                );
                                notificationDispatcher.notifyAllAdmins(
                                        "SmartStay Auto-Debt",
                                        "HOST_ACCOUNT_LOCKED_DEBT",
                                        "Đã tự động khóa tài khoản Host #" + hostId + " (Quá hạn nợ 2 ngày)",
                                        "Chủ cơ sở " + bal.getHostName() + " (#" + hostId + ") chưa thanh toán " + amtStr + " sau 2 ngày cảnh báo và đã bị khóa tài khoản tự động.",
                                        "/admin"
                                );
                                Map<String, Object> row = new LinkedHashMap<>();
                                row.put("hostId", hostId);
                                row.put("hostName", bal.getHostName());
                                row.put("walletCode", walletCode);
                                row.put("debtAmount", debt);
                                row.put("walletBalance", walletAvail);
                                row.put("action", "HOST_LOCKED_OVERDUE_2D");
                                row.put("userServiceLocked", lockedOk);
                                details.add(row);
                            }).then();
                } else if (!enforceExpiredLocksOnly) {
                    LocalDateTime warningAt = bal.getDebtWarningSentAt() != null ? bal.getDebtWarningSentAt() : now;
                    LocalDateTime deadline = bal.getDebtLockDeadline() != null ? bal.getDebtLockDeadline() : now.plusDays(2);
                    bal.setDebtWarningSentAt(warningAt);
                    bal.setDebtLockDeadline(deadline);
                    bal.setDebtLockStatus("WARNING_2D");
                    bal.setUpdatedAt(now);

                    Mono<Void> markOverdue = Flux.fromIterable(unpaidItems)
                            .flatMap(item -> {
                                item.setStatus("OVERDUE");
                                item.setUpdatedAt(now);
                                return ledgerRepository.save(item);
                            }).then();

                    return markOverdue
                            .then(balanceRepository.save(bal))
                            .doOnSuccess(saved -> {
                                warnedCount[0]++;
                                BigDecimal shortage = debt.subtract(walletAvail).max(BigDecimal.ZERO);
                                String debtStr = String.format("%,dđ", debt.longValue());
                                String walletStr = String.format("%,dđ", walletAvail.longValue());
                                String shortStr = String.format("%,dđ", shortage.longValue());
                                String deadlineStr = deadline.format(fmt);

                                notificationDispatcher.notifyHostByHostId(
                                        hostId,
                                        "SmartStay Finance",
                                        "DEBT_COLLECTION_WARNING",
                                        "Cảnh báo công nợ phí sàn cuối tháng — Hạn 2 ngày trước khi khóa tài khoản",
                                        "Ví điện tử " + walletCode + " hiện có " + walletStr + ", không đủ để trừ công nợ hoa hồng & VAT cuối tháng (" + debtStr
                                                + ", còn thiếu " + shortStr + "). Vui lòng thanh toán trước " + deadlineStr
                                                + " (trong vòng 2 ngày), quá hạn tài khoản chủ cơ sở sẽ bị khóa tự động.",
                                        "/agent"
                                );
                                notificationDispatcher.notifyAllAdmins(
                                        "SmartStay Auto-Debt",
                                        "DEBT_COLLECTION_WARNING",
                                        "Cảnh báo nợ 2 ngày · Host #" + hostId + " (" + debtStr + ")",
                                        "Ví " + walletCode + " của " + bal.getHostName() + " không đủ số dư (" + walletStr + " < " + debtStr
                                                + "). Đã gửi cảnh báo hệ thống tới Host; hạn khóa tự động: " + deadlineStr + ".",
                                        "/admin"
                                );
                                Map<String, Object> row = new LinkedHashMap<>();
                                row.put("hostId", hostId);
                                row.put("hostName", bal.getHostName());
                                row.put("walletCode", walletCode);
                                row.put("debtAmount", debt);
                                row.put("walletBalance", walletAvail);
                                row.put("shortage", shortage);
                                row.put("lockDeadline", deadline);
                                row.put("action", "WARNING_2D_SENT");
                                details.add(row);
                            }).then();
                }

                return Mono.empty();
            }).then(Mono.fromSupplier(() -> {
                Map<String, Object> summary = new LinkedHashMap<>();
                summary.put("executedAt", now);
                summary.put("autoCollectedCount", autoCollectedCount[0]);
                summary.put("autoCollectedAmount", totalCollectedAmount[0]);
                summary.put("warnedCount", warnedCount[0]);
                summary.put("lockedCount", lockedCount[0]);
                summary.put("details", details);
                return summary;
            }));
        });
    }

    // -------------------------------------------------------------
    // 8. Create Settlement / Host Payout Withdrawal Request
    // -------------------------------------------------------------
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> createSettlement(CreateSettlementRequest req) {
        if (req.getHostId() == null || req.getHostId().isBlank()) {
            return Mono.error(new IllegalArgumentException("Thiếu mã Host."));
        }
        String type = req.getSettlementType() != null && !req.getSettlementType().isBlank()
                ? req.getSettlementType().toUpperCase()
                : "PLATFORM_PAYOUT";

        BigDecimal gmv = nz(req.getTotalGmv());
        BigDecimal requestedPayout = nz(req.getPayoutAmount());
        BigDecimal requestedDue = nz(req.getAmountDue());

        boolean isWalletPayout = "PLATFORM_WALLET_PAYOUT".equals(type);
        boolean isBankWithdraw = "PLATFORM_PAYOUT".equals(type);

        if ((isBankWithdraw || isWalletPayout) && requestedPayout.compareTo(BigDecimal.ZERO) <= 0 && gmv.compareTo(BigDecimal.ZERO) <= 0) {
            return Mono.error(new IllegalArgumentException("Số tiền chi trả / rút tiền phải lớn hơn 0."));
        }

        LocalDateTime now = LocalDateTime.now();
        String prefix = isWalletPayout ? "ST-WL-" : (isBankWithdraw ? "ST-PO-" : "ST-CM-");
        String code = prefix + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

        Mono<CommissionCalculationDTO> calcMono = gmv.compareTo(BigDecimal.ZERO) > 0
                ? calculateCommissionAndTax(CommissionCalculationDTO.builder()
                        .hostId(req.getHostId())
                        .roomAmount(gmv)
                        .build())
                : Mono.just(CommissionCalculationDTO.builder()
                        .commissionAmount(BigDecimal.ZERO)
                        .taxAmount(BigDecimal.ZERO)
                        .totalHostOwesOrSettlement(BigDecimal.ZERO)
                        .build());

        return Mono.zip(
                calcMono,
                balanceRepository.findByHostId(req.getHostId()).defaultIfEmpty(new HostAccountBalance())
        ).flatMap(tuple -> {
            CommissionCalculationDTO calc = tuple.getT1();
            HostAccountBalance bal = tuple.getT2();

            BigDecimal totalComm = nz(calc.getCommissionAmount());
            BigDecimal totalTax = nz(calc.getTaxAmount());
            String walletCode = resolveWalletCode(bal.getWalletCode(), req.getHostId());

            BigDecimal finalPayout;
            BigDecimal finalDue;
            if (isWalletPayout || isBankWithdraw) {
                finalPayout = requestedPayout.compareTo(BigDecimal.ZERO) > 0
                        ? requestedPayout
                        : gmv.subtract(totalComm).subtract(totalTax).max(BigDecimal.ZERO);
                finalDue = finalPayout;
            } else {
                finalDue = requestedDue.compareTo(BigDecimal.ZERO) > 0
                        ? requestedDue
                        : totalComm.add(totalTax);
                finalPayout = BigDecimal.ZERO;
            }

            String hostName = req.getHostName() != null && !req.getHostName().isBlank()
                    ? req.getHostName()
                    : (bal.getHostName() != null ? bal.getHostName() : "Host #" + req.getHostId());

            Settlement s = Settlement.builder()
                    .settlementCode(code)
                    .hostId(req.getHostId())
                    .hostName(hostName)
                    .walletCode(walletCode)
                    .periodStart(now.minusDays(15))
                    .periodEnd(now)
                    .totalGmv(gmv.compareTo(BigDecimal.ZERO) > 0 ? gmv : finalPayout)
                    .totalCommission(totalComm)
                    .totalTax(totalTax)
                    .amountDue(finalDue)
                    .payoutAmount(finalPayout)
                    .paymentMethod(isWalletPayout ? "HOST_WALLET" : (req.getPaymentMethod() != null && !req.getPaymentMethod().isBlank() ? req.getPaymentMethod() : "BANK_TRANSFER"))
                    .settlementType(type)
                    .status("PENDING")
                    .dueDate(now.plusDays(3))
                    .bankName(isWalletPayout ? "Ví điện tử SmartStay" : (req.getBankName() != null && !req.getBankName().isBlank() ? req.getBankName() : bal.getBankName()))
                    .bankAccount(isWalletPayout ? walletCode : (req.getBankAccount() != null && !req.getBankAccount().isBlank() ? req.getBankAccount() : bal.getBankAccount()))
                    .bankOwner(req.getBankOwner() != null && !req.getBankOwner().isBlank() ? req.getBankOwner() : (bal.getBankOwner() != null ? bal.getBankOwner() : hostName))
                    .note(req.getNote() != null && !req.getNote().isBlank()
                            ? req.getNote()
                            : (isWalletPayout
                                    ? ("Sàn chi trả vào Ví điện tử " + walletCode)
                                    : (isBankWithdraw
                                            ? ("Host rút từ Ví " + walletCode + " về tài khoản ngân hàng")
                                            : "Kỳ quyết toán hoa hồng sàn")))
                    .createdAt(now)
                    .build();

            // HOST SELF-SERVICE INSTANT BANK WITHDRAWAL (PLATFORM_PAYOUT):
            // Host can freely withdraw from their Electronic Wallet to their Bank Account instantly with zero Admin approval!
            // Uses an ATOMIC PostgreSQL conditional UPDATE (row-level lock) to eliminate double-spend race conditions.
            if (isBankWithdraw) {
                BigDecimal availableNow = nz(bal.getAvailablePayoutBalance());
                if (bal.getId() == null || availableNow.compareTo(finalPayout) < 0) {
                    return Mono.error(new IllegalStateException(String.format(
                            "Số dư khả dụng trong Ví %s (%,dđ) không đủ để rút %,dđ.",
                            walletCode, availableNow.longValue(), finalPayout.longValue()
                    )));
                }
                s.setStatus("SETTLED");
                s.setPaidAt(now);
                s.setRequiresSeniorApproval(false);
                s.setApprovalNote("Host tự rút trực tiếp từ Ví điện tử về Ngân hàng (tức thì)");

                FinancialLedger withdrawLedger = FinancialLedger.builder()
                        .transactionId("TX-WDR-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                        .hostId(req.getHostId())
                        .transactionType("HOST_PAYOUT")
                        .direction("DEBIT")
                        .currency("VND")
                        .amount(finalPayout)
                        .taxAmount(BigDecimal.ZERO)
                        .netAmount(finalPayout)
                        .status("SETTLED")
                        .referenceType("SETTLEMENT")
                        .referenceId(code)
                        .description("Host tự rút " + finalPayout.longValue() + " VND từ Ví " + walletCode + " về "
                                + (s.getBankName() != null ? s.getBankName() : "Ngân hàng") + " "
                                + (s.getBankAccount() != null ? s.getBankAccount() : ""))
                        .createdAt(now)
                        .updatedAt(now)
                        .build();

                return databaseClient.sql(
                                "UPDATE host_account_balances " +
                                "SET available_payout_balance = available_payout_balance - :amount, " +
                                "    wallet_code = COALESCE(NULLIF(wallet_code, ''), :walletCode), " +
                                "    updated_at = NOW() " +
                                "WHERE host_id = :hostId " +
                                "  AND COALESCE(available_payout_balance, 0) >= :amount")
                        .bind("amount", finalPayout)
                        .bind("walletCode", walletCode)
                        .bind("hostId", req.getHostId())
                        .fetch()
                        .rowsUpdated()
                        .flatMap(updated -> {
                            if (updated == null || updated == 0L) {
                                return Mono.error(new IllegalStateException(String.format(
                                        "Số dư khả dụng trong Ví %s không đủ để rút %,dđ (giao dịch đồng thời đã bị chặn).",
                                        walletCode, finalPayout.longValue()
                                )));
                            }
                            return settlementRepository.save(s);
                        })
                        .flatMap(saved -> ledgerRepository.save(withdrawLedger)
                                .then(financeArchitectureService.postSettlementJournal(saved, finalPayout, true).onErrorResume(e -> Mono.empty()))
                                .thenReturn(saved))
                        .doOnSuccess(saved -> {
                            if (saved == null) return;
                            String amtStr = String.format("%,dđ", finalPayout.longValue());
                            notificationDispatcher.notifyHostByHostId(
                                    saved.getHostId(),
                                    "SmartStay Wallet",
                                    "WALLET_WITHDRAW_SUCCESS",
                                    "Rút " + amtStr + " về ngân hàng thành công",
                                    "Đã giải ngân tức thì " + amtStr + " từ Ví " + walletCode + " về "
                                            + (saved.getBankName() != null ? saved.getBankName() : "tài khoản ngân hàng")
                                            + (saved.getBankAccount() != null ? (" " + saved.getBankAccount()) : "")
                                            + " (Mã GD: " + saved.getSettlementCode() + ").",
                                    "/agent"
                            );
                        });
            }

            return settlementRepository.save(s).doOnSuccess(saved -> {
                if (saved == null) return;
                BigDecimal val = nz(saved.getPayoutAmount()).compareTo(BigDecimal.ZERO) > 0 ? nz(saved.getPayoutAmount()) : nz(saved.getAmountDue());
                String amtStr = String.format("%,dđ", val.longValue());
                notificationDispatcher.notifyAllAdmins(
                        saved.getHostName(),
                        "SETTLEMENT_CREATED",
                        "Hồ sơ quyết toán mới " + saved.getSettlementCode(),
                        "Đối tác " + saved.getHostName() + " (#" + saved.getHostId() + ") · Giá trị: " + amtStr + " đang chờ phê duyệt.",
                        "/admin"
                );
                notificationDispatcher.notifyHostByHostId(
                        saved.getHostId(),
                        "SmartStay Finance",
                        "SETTLEMENT_CREATED",
                        "Đã tạo hồ sơ quyết toán " + saved.getSettlementCode(),
                        "Hồ sơ quyết toán trị giá " + amtStr + " đã được khởi tạo và đang chờ bộ phận Tài chính xét duyệt.",
                        "/agent"
                );
            });
        });
    }

    // -------------------------------------------------------------
    // 9. Settlements List, Approve & Reject (With Ledger & Balance Sync)
    // -------------------------------------------------------------
    public Flux<Settlement> getSettlements(String hostId) {
        return getSettlements(hostId, null, null);
    }

    public Flux<Settlement> getSettlements(String hostId, String dateFrom, String dateTo) {
        Flux<Settlement> src = (hostId != null && !hostId.isEmpty() && !"ALL".equalsIgnoreCase(hostId))
                ? settlementRepository.findByHostId(hostId)
                : settlementRepository.findAll();
        return platformSettingsService.getActiveSettingsEntity()
                .flatMapMany(settings -> {
                    BigDecimal seniorThreshold = settings.getSeniorApprovalThreshold() != null
                            ? settings.getSeniorApprovalThreshold()
                            : BigDecimal.valueOf(5000000.00);
                    boolean requireBankSenior = settings.getRequireSeniorApprovalForBankPayout() == null
                            || Boolean.TRUE.equals(settings.getRequireSeniorApprovalForBankPayout());
                    return src
                            .filter(s -> matchesDateRange(dateFrom, dateTo, s.getCreatedAt(), s.getPaidAt()))
                            .map(s -> {
                                boolean isWalletCredit = "PLATFORM_WALLET_PAYOUT".equalsIgnoreCase(s.getSettlementType());
                                BigDecimal txAmt = isWalletCredit
                                        ? (nz(s.getPayoutAmount()).compareTo(BigDecimal.ZERO) > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue()))
                                        : nz(s.getAmountDue());
                                // Host bank withdrawals (PLATFORM_PAYOUT) are instant self-service; Senior Approval applies to large platform disbursements
                                boolean needsSenior = isWalletCredit && (Boolean.TRUE.equals(s.getRequiresSeniorApproval()) || txAmt.compareTo(seniorThreshold) >= 0);
                                s.setRequiresSeniorApproval(needsSenior);
                                return s;
                            })
                            .sort(Comparator.comparing(Settlement::getId, Comparator.nullsLast(Comparator.reverseOrder())));
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> approveSettlement(Long id) {
        return approveSettlement(id, "FINANCE_OPERATOR", false, null);
    }

    /**
     * 2-Tier Maker -> Checker Payout Approval Gate:
     * - Tier 1 (isSeniorApproval=false): If settlement is a Bank Payout (when policy enabled) or >= seniorApprovalThreshold,
     *   transitions PENDING -> AWAITING_SENIOR_APPROVAL (no money moves yet!). Otherwise settles immediately.
     * - Tier 2 (isSeniorApproval=true): Senior CFO / Super Admin final sign-off -> executes ledger, journal & balance disbursement.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> approveSettlement(Long id, String operator, boolean isSeniorApproval, String approvalNote) {
        String actor = (operator != null && !operator.isBlank()) ? operator.trim() : (isSeniorApproval ? "SUPER_ADMIN" : "FINANCE_OPERATOR");
        return Mono.zip(
                settlementRepository.findById(id)
                        .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy hồ sơ quyết toán #" + id))),
                platformSettingsService.getActiveSettingsEntity()
        ).flatMap(tuple -> {
            Settlement s = tuple.getT1();
            PlatformSystemSettings settings = tuple.getT2();

            if ("SETTLED".equalsIgnoreCase(s.getStatus())) {
                return Mono.just(s);
            }
            if ("REJECTED".equalsIgnoreCase(s.getStatus())) {
                return Mono.error(new IllegalStateException("Phiếu quyết toán #" + id + " đã bị từ chối trước đó."));
            }

            boolean isWalletCredit = "PLATFORM_WALLET_PAYOUT".equalsIgnoreCase(s.getSettlementType());
            boolean isBankWithdraw = "PLATFORM_PAYOUT".equalsIgnoreCase(s.getSettlementType());
            boolean isPayout = isWalletCredit || isBankWithdraw;
            BigDecimal txAmount = isPayout
                    ? (nz(s.getPayoutAmount()).compareTo(BigDecimal.ZERO) > 0 ? nz(s.getPayoutAmount()) : nz(s.getAmountDue()))
                    : nz(s.getAmountDue());

            BigDecimal seniorThreshold = settings.getSeniorApprovalThreshold() != null
                    ? settings.getSeniorApprovalThreshold()
                    : BigDecimal.valueOf(5000000.00);
            // Host bank withdrawals (PLATFORM_PAYOUT) are self-service instant; Senior Gate applies to large platform disbursements (>= threshold)
            boolean needsSenior = isWalletCredit && (Boolean.TRUE.equals(s.getRequiresSeniorApproval()) || txAmount.compareTo(seniorThreshold) >= 0);

            LocalDateTime now = LocalDateTime.now();

            // TIER 1 GATE: Needs Senior Approval and caller is Tier-1 -> hold at AWAITING_SENIOR_APPROVAL (no disbursement!)
            if (needsSenior && !isSeniorApproval) {
                s.setRequiresSeniorApproval(true);
                s.setStatus("AWAITING_SENIOR_APPROVAL");
                s.setSubmittedBy(actor);
                s.setSubmittedAt(now);
                s.setRejectReason(null);
                if (approvalNote != null && !approvalNote.isBlank()) {
                    s.setApprovalNote(approvalNote.trim());
                }
                return settlementRepository.save(s);
            }

            // TIER 2 (Senior Approval) or Below-Threshold Immediate Settlement -> Disburse & Post Accounting
            if (isSeniorApproval) {
                s.setRequiresSeniorApproval(true);
                if (s.getSubmittedBy() == null || s.getSubmittedBy().isBlank()) {
                    s.setSubmittedBy(actor);
                    s.setSubmittedAt(now);
                }
                s.setSeniorApprovedBy(actor);
                s.setSeniorApprovedAt(now);
                if (approvalNote != null && !approvalNote.isBlank()) {
                    s.setApprovalNote(approvalNote.trim());
                }
            }

            s.setStatus("SETTLED");
            s.setPaidAt(now);
            s.setRejectReason(null);

            String walletCode = resolveWalletCode(s.getWalletCode(), s.getHostId());
            s.setWalletCode(walletCode);

            if (!isPayout && nz(s.getPayoutAmount()).compareTo(BigDecimal.ZERO) == 0) {
                s.setPayoutAmount(txAmount);
            }

            String ledgerType = isWalletCredit ? "WALLET_CREDIT" : (isBankWithdraw ? "HOST_PAYOUT" : "HOST_SETTLEMENT");
            String ledgerDir = isBankWithdraw ? "DEBIT" : "CREDIT";
            String seniorSuffix = isSeniorApproval ? (" · Cấp cao duyệt: " + actor) : "";
            String ledgerDesc = isWalletCredit
                    ? ("Sàn chi trả +" + txAmount + " VND vào Ví điện tử " + walletCode + " (Host #" + s.getHostId() + ")" + seniorSuffix)
                    : (isBankWithdraw
                            ? ("Rút từ Ví " + walletCode + " về " + (s.getBankName() != null ? s.getBankName() : "Ngân hàng") + " " + (s.getBankAccount() != null ? s.getBankAccount() : "") + seniorSuffix)
                            : ("Admin duyệt tất toán thu hoa hồng " + txAmount + " VND từ " + s.getHostName() + seniorSuffix));

            FinancialLedger ledger = FinancialLedger.builder()
                    .transactionId("TX-APR-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                    .hostId(s.getHostId())
                    .transactionType(ledgerType)
                    .direction(ledgerDir)
                    .currency("VND")
                    .amount(txAmount)
                    .taxAmount(BigDecimal.ZERO)
                    .netAmount(txAmount)
                    .status("SETTLED")
                    .referenceType("SETTLEMENT")
                    .referenceId(s.getSettlementCode())
                    .description(ledgerDesc)
                    .createdAt(now)
                    .updatedAt(now)
                    .build();

            Mono<Void> balanceUpdate = balanceRepository.findByHostId(s.getHostId())
                    .defaultIfEmpty(HostAccountBalance.builder()
                            .hostId(s.getHostId())
                            .hostName(s.getHostName())
                            .walletCode(walletCode)
                            .openingBalance(BigDecimal.ZERO)
                            .totalGmv(BigDecimal.ZERO)
                            .commissionDue(BigDecimal.ZERO)
                            .taxDue(BigDecimal.ZERO)
                            .paymentReceived(BigDecimal.ZERO)
                            .refundAdjustment(BigDecimal.ZERO)
                            .netBalance(BigDecimal.ZERO)
                            .availablePayoutBalance(BigDecimal.ZERO)
                            .currency("VND")
                            .build())
                    .flatMap(bal -> {
                        if (bal.getWalletCode() == null || bal.getWalletCode().isBlank()) {
                            bal.setWalletCode(walletCode);
                        }
                        if (isWalletCredit) {
                            bal.setAvailablePayoutBalance(nz(bal.getAvailablePayoutBalance()).add(txAmount));
                        } else if (isBankWithdraw) {
                            bal.setAvailablePayoutBalance(nz(bal.getAvailablePayoutBalance()).subtract(txAmount).max(BigDecimal.ZERO));
                        } else {
                            bal.setPaymentReceived(nz(bal.getPaymentReceived()).add(txAmount));
                            bal.setNetBalance(nz(bal.getNetBalance()).subtract(txAmount).max(BigDecimal.ZERO));
                        }
                        bal.setUpdatedAt(now);
                        return balanceRepository.save(bal);
                    })
                    .then();

            return settlementRepository.save(s)
                    .flatMap(saved -> ledgerRepository.save(ledger)
                            .then(balanceUpdate)
                            .then(financeArchitectureService.postSettlementJournal(saved, txAmount, isPayout).onErrorResume(e -> Mono.empty()))
                            .thenReturn(saved))
                    .doOnSuccess(saved -> {
                        if (saved == null) return;
                        String amtStr = String.format("%,dđ", txAmount.longValue());
                        String notifTitle = isWalletCredit
                                ? ("Ví " + walletCode + " nhận +" + amtStr + " từ sàn")
                                : ("Quyết toán " + saved.getSettlementCode() + " đã được phê duyệt");
                        String notifMsg = isWalletCredit
                                ? ("Sàn đã chi trả " + amtStr + " vào Ví điện tử " + walletCode + ". Bạn có thể rút về tài khoản ngân hàng bất kỳ lúc nào.")
                                : (isBankWithdraw
                                        ? ("Bộ phận Cấp cao đã duyệt giải ngân " + amtStr + " từ Ví " + walletCode + " về " + (saved.getBankName() != null ? saved.getBankName() : "ngân hàng") + " " + (saved.getBankAccount() != null ? saved.getBankAccount() : "") + ".")
                                        : ("Ban Quản Trị đã duyệt và tất toán " + amtStr + " cho hồ sơ " + saved.getSettlementCode() + "."));
                        notificationDispatcher.notifyHostByHostId(
                                saved.getHostId(),
                                "SmartStay Finance",
                                "SETTLEMENT_APPROVED",
                                notifTitle,
                                notifMsg,
                                "/agent"
                        );
                    });
        });
    }

    /**
     * Direct Platform -> Host Electronic Wallet credit (1-click settlement into Host's unique walletCode).
     */
    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> creditHostWallet(String hostId, BigDecimal amount, String note) {
        if (hostId == null || hostId.isBlank()) {
            return Mono.error(new IllegalArgumentException("Thiếu mã Host."));
        }
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            return Mono.error(new IllegalArgumentException("Số tiền chi trả vào ví phải lớn hơn 0."));
        }
        LocalDateTime now = LocalDateTime.now();
        String code = "ST-WL-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

        return balanceRepository.findByHostId(hostId)
                .defaultIfEmpty(HostAccountBalance.builder()
                        .hostId(hostId)
                        .hostName("Host #" + hostId)
                        .walletCode(generateWalletCode(hostId))
                        .openingBalance(BigDecimal.ZERO)
                        .totalGmv(BigDecimal.ZERO)
                        .commissionDue(BigDecimal.ZERO)
                        .taxDue(BigDecimal.ZERO)
                        .paymentReceived(BigDecimal.ZERO)
                        .refundAdjustment(BigDecimal.ZERO)
                        .netBalance(BigDecimal.ZERO)
                        .availablePayoutBalance(BigDecimal.ZERO)
                        .currency("VND")
                        .build())
                .flatMap(bal -> {
                    String walletCode = resolveWalletCode(bal.getWalletCode(), hostId);
                    bal.setWalletCode(walletCode);
                    String hostName = bal.getHostName() != null && !bal.getHostName().isBlank() ? bal.getHostName() : ("Host #" + hostId);

                    Settlement s = Settlement.builder()
                            .settlementCode(code)
                            .hostId(hostId)
                            .hostName(hostName)
                            .walletCode(walletCode)
                            .periodStart(now.minusDays(15))
                            .periodEnd(now)
                            .totalGmv(amount)
                            .totalCommission(BigDecimal.ZERO)
                            .totalTax(BigDecimal.ZERO)
                            .amountDue(amount)
                            .payoutAmount(amount)
                            .paymentMethod("HOST_WALLET")
                            .settlementType("PLATFORM_WALLET_PAYOUT")
                            .status("PENDING")
                            .dueDate(now)
                            .bankName("Ví điện tử SmartStay")
                            .bankAccount(walletCode)
                            .bankOwner(bal.getBankOwner() != null ? bal.getBankOwner() : hostName)
                            .note(note != null && !note.isBlank()
                                    ? note.trim()
                                    : ("Sàn chi trả doanh thu lưu trú vào Ví điện tử " + walletCode))
                            .createdAt(now)
                            .build();

                    return settlementRepository.save(s)
                            .flatMap(saved -> approveSettlement(saved.getId()));
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Settlement> rejectSettlement(Long id, String reason) {
        return settlementRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy hồ sơ quyết toán #" + id)))
                .flatMap(s -> {
                    s.setStatus("REJECTED");
                    s.setRejectReason(reason != null && !reason.isBlank() ? reason.trim() : "Từ chối bởi bộ phận Tài chính");
                    return settlementRepository.save(s).doOnSuccess(saved -> {
                        if (saved == null) return;
                        notificationDispatcher.notifyHostByHostId(
                                saved.getHostId(),
                                "SmartStay Finance",
                                "SETTLEMENT_REJECTED",
                                "Hồ sơ quyết toán " + saved.getSettlementCode() + " chưa được duyệt",
                                "Hồ sơ quyết toán bị từ chối. Lý do: " + saved.getRejectReason(),
                                "/agent"
                        );
                    });
                });
    }

    // -------------------------------------------------------------
    // 10. Commission & Tax Rules CRUD
    // -------------------------------------------------------------
    public Flux<CommissionRule> getCommissionRules() {
        return commissionRuleRepository.findAll()
                .sort(Comparator.comparing(CommissionRule::getId, Comparator.nullsLast(Comparator.reverseOrder())));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<CommissionRule> saveCommissionRule(CommissionRule rule) {
        if (rule.getCreatedAt() == null) rule.setCreatedAt(LocalDateTime.now());
        if (rule.getStatus() == null || rule.getStatus().isBlank()) rule.setStatus("ACTIVE");
        if (rule.getCommissionType() == null || rule.getCommissionType().isBlank()) rule.setCommissionType("PERCENTAGE");
        if (rule.getFixedFee() == null) rule.setFixedFee(BigDecimal.ZERO);
        return commissionRuleRepository.save(rule)
                .flatMap(saved -> {
                    boolean isGlobalActive = "ACTIVE".equalsIgnoreCase(saved.getStatus())
                            && (saved.getHostId() == null || saved.getHostId().isBlank())
                            && saved.getRatePercent() != null;
                    if (isGlobalActive) {
                        return platformSettingsService.syncRatesFromFinanceRules(saved.getRatePercent(), null)
                                .thenReturn(saved);
                    }
                    return Mono.just(saved);
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Void> deleteCommissionRule(Long id) {
        return commissionRuleRepository.deleteById(id);
    }

    public Flux<TaxRule> getTaxRules() {
        return taxRuleRepository.findAll()
                .sort(Comparator.comparing(TaxRule::getId, Comparator.nullsLast(Comparator.reverseOrder())));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<TaxRule> saveTaxRule(TaxRule rule) {
        if (rule.getCreatedAt() == null) rule.setCreatedAt(LocalDateTime.now());
        if (rule.getStatus() == null || rule.getStatus().isBlank()) rule.setStatus("ACTIVE");
        if (rule.getCountry() == null || rule.getCountry().isBlank()) rule.setCountry("VN");
        if (rule.getEntityType() == null || rule.getEntityType().isBlank()) rule.setEntityType("ALL");
        if (rule.getWithholdingRequired() == null) rule.setWithholdingRequired(false);
        if (rule.getIsInclusive() == null) rule.setIsInclusive(false);
        return taxRuleRepository.save(rule)
                .flatMap(saved -> {
                    String svc = saved.getApplicableService() != null ? saved.getApplicableService().toUpperCase() : "PLATFORM_COMMISSION";
                    boolean isGlobalVatActive = "ACTIVE".equalsIgnoreCase(saved.getStatus())
                            && saved.getRatePercent() != null
                            && ("PLATFORM_COMMISSION".equals(svc) || "ALL".equals(svc));
                    if (isGlobalVatActive) {
                        Mono<Void> alignSiblings = taxRuleRepository.findByStatus("ACTIVE")
                                .filter(other -> other.getId() != null && !other.getId().equals(saved.getId()))
                                .filter(other -> "PLATFORM_COMMISSION".equalsIgnoreCase(other.getApplicableService())
                                        || "ALL".equalsIgnoreCase(other.getApplicableService()))
                                .flatMap(other -> {
                                    other.setRatePercent(saved.getRatePercent());
                                    return taxRuleRepository.save(other);
                                }).then();
                        return alignSiblings
                                .then(platformSettingsService.syncRatesFromFinanceRules(null, saved.getRatePercent()))
                                .thenReturn(saved);
                    }
                    return Mono.just(saved);
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Void> deleteTaxRule(Long id) {
        return taxRuleRepository.deleteById(id);
    }

    // -------------------------------------------------------------
    // 11. Financial Ledger Explorer & Manual Adjustment
    // -------------------------------------------------------------
    public Flux<FinancialLedger> getLedgerEntries(String hostId, String type) {
        return getLedgerEntries(hostId, type, null, null);
    }

    public Flux<FinancialLedger> getLedgerEntries(String hostId, String type, String dateFrom, String dateTo) {
        Flux<FinancialLedger> base = (hostId != null && !hostId.isBlank() && !"ALL".equalsIgnoreCase(hostId))
                ? ledgerRepository.findByHostId(hostId)
                : ledgerRepository.findAll();

        if (type != null && !type.isBlank() && !"ALL".equalsIgnoreCase(type)) {
            base = base.filter(l -> type.equalsIgnoreCase(l.getTransactionType()));
        }
        base = base.filter(l -> matchesDateRange(dateFrom, dateTo, l.getCreatedAt(), l.getUpdatedAt()));
        return base.sort(Comparator.comparing(FinancialLedger::getId, Comparator.nullsLast(Comparator.reverseOrder())));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<FinancialLedger> createManualLedgerEntry(ManualLedgerEntryRequest req) {
        if (req.getAmount() == null || req.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            return Mono.error(new IllegalArgumentException("Số tiền bút toán phải lớn hơn 0."));
        }
        LocalDateTime now = LocalDateTime.now();
        BigDecimal amt = req.getAmount();
        BigDecimal tax = nz(req.getTaxAmount());
        String txType = req.getTransactionType() != null && !req.getTransactionType().isBlank()
                ? req.getTransactionType().toUpperCase() : "ADJUSTMENT";
        String dir = req.getDirection() != null && !req.getDirection().isBlank()
                ? req.getDirection().toUpperCase() : "CREDIT";

        FinancialLedger entry = FinancialLedger.builder()
                .transactionId("TX-MAN-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase())
                .bookingId(req.getBookingId() != null && !req.getBookingId().isBlank() ? req.getBookingId().trim() : null)
                .hostId(req.getHostId() != null && !req.getHostId().isBlank() ? req.getHostId().trim() : null)
                .transactionType(txType)
                .direction(dir)
                .currency("VND")
                .amount(amt)
                .taxAmount(tax)
                .netAmount(amt.add(tax))
                .status("HOST_PAYABLE".equals(txType) ? "PENDING" : "SETTLED")
                .referenceType("MANUAL_ENTRY")
                .referenceId("ADMIN-" + now.format(DateTimeFormatter.ofPattern("yyyyMMddHHmm")))
                .description(req.getDescription() != null && !req.getDescription().isBlank()
                        ? req.getDescription().trim()
                        : "Bút toán điều chỉnh thủ công bởi Finance Admin")
                .createdAt(now)
                .updatedAt(now)
                .build();

        return ledgerRepository.save(entry).flatMap(saved -> {
            if (saved.getHostId() == null) return Mono.just(saved);
            return balanceRepository.findByHostId(saved.getHostId())
                    .flatMap(bal -> {
                        if ("HOST_PAYABLE".equals(txType)) {
                            bal.setNetBalance(nz(bal.getNetBalance()).add(saved.getNetAmount()));
                        } else if ("REFUND".equals(txType)) {
                            bal.setRefundAdjustment(nz(bal.getRefundAdjustment()).add(amt));
                            bal.setAvailablePayoutBalance(nz(bal.getAvailablePayoutBalance()).subtract(amt).max(BigDecimal.ZERO));
                        } else if ("BOOKING_PAYMENT".equals(txType)) {
                            bal.setTotalGmv(nz(bal.getTotalGmv()).add(amt));
                            bal.setAvailablePayoutBalance(nz(bal.getAvailablePayoutBalance()).add(amt));
                        }
                        bal.setUpdatedAt(now);
                        return balanceRepository.save(bal).thenReturn(saved);
                    })
                    .defaultIfEmpty(saved);
        });
    }

    // -------------------------------------------------------------
    // 12. Real Financial Reconciliation Engine
    // -------------------------------------------------------------
    public Flux<ReconciliationRecord> getReconciliations() {
        return getReconciliations(null, null);
    }

    public Flux<ReconciliationRecord> getReconciliations(String dateFrom, String dateTo) {
        return reconciliationRepository.findAll()
                .filter(r -> matchesDateRange(dateFrom, dateTo, r.getReconciledAt(), r.getPeriod()))
                .sort(Comparator.comparing(ReconciliationRecord::getId, Comparator.nullsLast(Comparator.reverseOrder())));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<ReconciliationRecord> runReconciliation(RunReconciliationRequest req) {
        return Mono.zip(
                ledgerRepository.findAll().collectList(),
                settlementRepository.findAll().collectList()
        ).flatMap(tuple -> {
            List<FinancialLedger> ledgers = tuple.getT1();
            List<Settlement> settlements = tuple.getT2();

            BigDecimal expected = BigDecimal.ZERO;
            BigDecimal received = BigDecimal.ZERO;
            int matched = 0;
            int mismatched = 0;

            for (FinancialLedger l : ledgers) {
                if ("HOST_PAYABLE".equalsIgnoreCase(l.getTransactionType()) || "COMMISSION".equalsIgnoreCase(l.getTransactionType())) {
                    BigDecimal val = nz(l.getNetAmount()).compareTo(BigDecimal.ZERO) > 0
                            ? nz(l.getNetAmount()) : nz(l.getAmount()).add(nz(l.getTaxAmount()));
                    expected = expected.add(val);
                    if ("SETTLED".equalsIgnoreCase(l.getStatus())) {
                        received = received.add(val);
                        matched++;
                    } else {
                        mismatched++;
                    }
                }
            }
            for (Settlement s : settlements) {
                if ("SETTLED".equalsIgnoreCase(s.getStatus())) matched++;
                else if ("OVERDUE".equalsIgnoreCase(s.getStatus())) mismatched++;
            }

            BigDecimal diff = expected.subtract(received).max(BigDecimal.ZERO);
            String status = diff.compareTo(BigDecimal.ZERO) == 0 && mismatched == 0 ? "MATCHED" : "MISMATCH";

            LocalDate today = LocalDate.now();
            DateTimeFormatter df = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            String period = (req != null && req.getPeriod() != null && !req.getPeriod().isBlank())
                    ? req.getPeriod().trim()
                    : today.minusDays(14).format(df) + " - " + today.format(df);
            String code = "RC-" + today.format(DateTimeFormatter.ofPattern("yyyyMMdd")) + "-"
                    + UUID.randomUUID().toString().substring(0, 4).toUpperCase();
            String actor = (req != null && req.getReconciledBy() != null && !req.getReconciledBy().isBlank())
                    ? req.getReconciledBy().trim() : "superadmin";
            String notes = (req != null && req.getNotes() != null && !req.getNotes().isBlank())
                    ? req.getNotes().trim()
                    : ("MATCHED".equals(status)
                        ? "Đối soát tự động khớp 100% giữa Sổ Cái Kép và các kỳ Quyết toán."
                        : "Phát hiện " + mismatched + " khoản công nợ/quyết toán chưa tất toán với chênh lệch " + diff.toPlainString() + " VND.");

            ReconciliationRecord rec = ReconciliationRecord.builder()
                    .reconciliationCode(code)
                    .period(period)
                    .expectedAmount(expected)
                    .receivedAmount(received)
                    .difference(diff)
                    .status(status)
                    .matchedCount(matched)
                    .mismatchedCount(mismatched)
                    .reconciledBy(actor)
                    .reconciledAt(LocalDateTime.now())
                    .notes(notes)
                    .build();

            return reconciliationRepository.save(rec);
        });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<ReconciliationRecord> resolveReconciliation(Long id, ResolveReconciliationRequest req) {
        return reconciliationRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy phiên đối soát #" + id)))
                .flatMap(rec -> {
                    rec.setStatus("RESOLVED");
                    if (req != null && req.getResolvedBy() != null && !req.getResolvedBy().isBlank()) {
                        rec.setReconciledBy(req.getResolvedBy().trim());
                    }
                    if (req != null && req.getNotes() != null && !req.getNotes().isBlank()) {
                        rec.setNotes(req.getNotes().trim());
                    } else {
                        rec.setNotes((rec.getNotes() != null ? rec.getNotes() + " | " : "") + "Đã xác nhận xử lý chênh lệch.");
                    }
                    rec.setReconciledAt(LocalDateTime.now());
                    return reconciliationRepository.save(rec);
                });
    }
}
