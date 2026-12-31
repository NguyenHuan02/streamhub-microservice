package com.streamhub.payment.controller;

import com.streamhub.payment.dto.*;
import com.streamhub.payment.dto.FinanceRequests.*;
import com.streamhub.payment.model.*;
import com.streamhub.payment.service.FeeTaxConfigService;
import com.streamhub.payment.service.FinanceArchitectureService;
import com.streamhub.payment.service.FinanceService;
import com.streamhub.payment.service.PlatformSettingsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/v1/finance")
@RequiredArgsConstructor
public class FinanceController {

    private final FinanceService financeService;
    private final PlatformSettingsService platformSettingsService;
    private final FinanceArchitectureService architectureService;
    private final FeeTaxConfigService feeTaxConfigService;

    // Platform System Settings & Fee Engine
    @GetMapping("/platform-settings")
    public Mono<ResponseEntity<PlatformSettingsDTO>> getPlatformSettings() {
        return platformSettingsService.getActiveSettingsDTO().map(ResponseEntity::ok);
    }

    @PostMapping("/platform-settings")
    public Mono<ResponseEntity<PlatformSettingsDTO>> updatePlatformSettings(@RequestBody PlatformSettingsDTO request) {
        return platformSettingsService.updateSettings(request).map(ResponseEntity::ok);
    }

    @GetMapping("/platform-settings/history")
    public Flux<PlatformSettingsDTO> getPlatformSettingsHistory() {
        return platformSettingsService.getSettingsHistory();
    }

    // Admin Dashboard Summary
    @GetMapping("/admin/dashboard")
    public Mono<ResponseEntity<FinanceDashboardDTO>> getAdminDashboard() {
        return financeService.getAdminDashboard().map(ResponseEntity::ok);
    }

    // Host Dashboard & Wallet Summary
    @GetMapping("/host/{hostId}/dashboard")
    public Mono<ResponseEntity<HostFinanceDashboardDTO>> getHostDashboard(
            @PathVariable String hostId,
            @RequestParam(required = false) String transferDateFrom,
            @RequestParam(required = false) String transferDateTo,
            @RequestParam(required = false) String scheduleDateFrom,
            @RequestParam(required = false) String scheduleDateTo,
            @RequestParam(required = false) String invDateFrom,
            @RequestParam(required = false) String invDateTo
    ) {
        return financeService.getHostDashboard(
                hostId,
                transferDateFrom, transferDateTo,
                scheduleDateFrom, scheduleDateTo,
                invDateFrom, invDateTo
        ).map(ResponseEntity::ok);
    }

    // Host Account Balances (Admin Overview)
    @GetMapping("/host-balances")
    public Flux<HostAccountBalance> getHostBalances() {
        return financeService.getHostBalances();
    }

    // Host Payout Bank Account Configuration
    @PutMapping("/host/{hostId}/bank-account")
    public Mono<ResponseEntity<HostAccountBalance>> updateHostBankAccount(
            @PathVariable String hostId,
            @RequestBody UpdateHostBankAccountRequest request
    ) {
        return financeService.updateHostBankAccount(hostId, request).map(ResponseEntity::ok);
    }

    // Admin View: Cash Booking Receivables / Amount Due by Hosts
    @GetMapping("/admin/host-receivables")
    public Flux<HostReceivableDTO> getHostReceivables(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return financeService.getHostReceivables(dateFrom, dateTo);
    }

    // Admin Confirms Single Cash Receivable Paid
    @PostMapping("/admin/receivables/{ledgerId}/mark-paid")
    public Mono<ResponseEntity<HostReceivableDTO>> markReceivablePaid(@PathVariable Long ledgerId) {
        return financeService.markReceivablePaid(ledgerId).map(ResponseEntity::ok);
    }

    // Host View: List of Cash Bookings with Commission Owed to Platform
    @GetMapping("/host/{hostId}/amount-due")
    public Flux<HostReceivableDTO> getHostAmountDue(
            @PathVariable String hostId,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return financeService.getHostAmountDue(hostId, dateFrom, dateTo);
    }

    // Host Pays Commission Settlement (VietQR / Bank / Gateway)
    @PostMapping("/host/pay-commission")
    public Mono<ResponseEntity<Settlement>> payHostCommission(@RequestBody PayCommissionRequest request) {
        return financeService.payHostCommission(request).map(ResponseEntity::ok);
    }

    // Dynamic Calculation Engine
    @PostMapping("/calculate-commission")
    public Mono<ResponseEntity<CommissionCalculationDTO>> calculateCommission(@RequestBody CommissionCalculationDTO request) {
        return financeService.calculateCommissionAndTax(request).map(ResponseEntity::ok);
    }

    // Commission Rules CRUD
    @GetMapping("/commission-rules")
    public Flux<CommissionRule> getCommissionRules() {
        return financeService.getCommissionRules();
    }

    @PostMapping("/commission-rules")
    public Mono<ResponseEntity<CommissionRule>> saveCommissionRule(@RequestBody CommissionRule rule) {
        return financeService.saveCommissionRule(rule).map(ResponseEntity::ok);
    }

    @DeleteMapping("/commission-rules/{id}")
    public Mono<ResponseEntity<Void>> deleteCommissionRule(@PathVariable Long id) {
        return financeService.deleteCommissionRule(id).then(Mono.just(ResponseEntity.noContent().build()));
    }

    // Tax Rules CRUD
    @GetMapping("/tax-rules")
    public Flux<TaxRule> getTaxRules() {
        return financeService.getTaxRules();
    }

    @PostMapping("/tax-rules")
    public Mono<ResponseEntity<TaxRule>> saveTaxRule(@RequestBody TaxRule rule) {
        return financeService.saveTaxRule(rule).map(ResponseEntity::ok);
    }

    @DeleteMapping("/tax-rules/{id}")
    public Mono<ResponseEntity<Void>> deleteTaxRule(@PathVariable Long id) {
        return financeService.deleteTaxRule(id).then(Mono.just(ResponseEntity.noContent().build()));
    }

    // Unified Revenue, Cost/Fee, Tax (ON/OFF 0%-X%) & Commission Matrix
    @GetMapping("/fee-tax-configs")
    public Flux<FeeTaxConfig> getFeeTaxConfigs() {
        return feeTaxConfigService.getAllConfigs();
    }

    @PostMapping("/fee-tax-configs")
    public Mono<ResponseEntity<FeeTaxConfig>> saveFeeTaxConfig(@RequestBody FeeTaxConfig config) {
        return feeTaxConfigService.saveConfig(config).map(ResponseEntity::ok);
    }

    @PutMapping("/fee-tax-configs/{id}/toggle-tax")
    public Mono<ResponseEntity<FeeTaxConfig>> toggleFeeTaxConfigTax(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body
    ) {
        boolean enabled = body != null && Boolean.TRUE.equals(body.get("taxEnabled"));
        BigDecimal rate = body != null && body.get("taxRatePercent") != null
                ? new BigDecimal(body.get("taxRatePercent").toString())
                : null;
        return feeTaxConfigService.toggleTax(id, enabled, rate).map(ResponseEntity::ok);
    }

    @DeleteMapping("/fee-tax-configs/{id}")
    public Mono<ResponseEntity<Void>> deleteFeeTaxConfig(@PathVariable Long id) {
        return feeTaxConfigService.deleteConfig(id).then(Mono.just(ResponseEntity.noContent().build()));
    }

    @PostMapping("/fee-tax-configs/simulate")
    public Mono<ResponseEntity<Map<String, Object>>> simulateFeeTaxConfig(@RequestBody Map<String, Object> body) {
        String itemCode = body != null && body.get("itemCode") != null ? body.get("itemCode").toString() : "PLATFORM_COMMISSION";
        BigDecimal baseAmount = body != null && body.get("baseAmount") != null
                ? new BigDecimal(body.get("baseAmount").toString())
                : BigDecimal.valueOf(2000000);
        BigDecimal discountAmount = body != null && body.get("discountAmount") != null
                ? new BigDecimal(body.get("discountAmount").toString())
                : BigDecimal.ZERO;
        return feeTaxConfigService.simulateItem(itemCode, baseAmount, discountAmount).map(ResponseEntity::ok);
    }

    // Financial Ledger Explorer & Manual Entry
    @GetMapping("/ledger")
    public Flux<FinancialLedger> getLedger(
            @RequestParam(required = false) String hostId,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return financeService.getLedgerEntries(hostId, type, dateFrom, dateTo);
    }

    @PostMapping("/ledger/manual-entry")
    public Mono<ResponseEntity<FinancialLedger>> createManualLedgerEntry(@RequestBody ManualLedgerEntryRequest request) {
        return financeService.createManualLedgerEntry(request).map(ResponseEntity::ok);
    }

    // Settlements & Host Payout Requests
    @GetMapping("/settlements")
    public Flux<Settlement> getSettlements(
            @RequestParam(required = false) String hostId,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return financeService.getSettlements(hostId, dateFrom, dateTo);
    }

    @PostMapping("/settlements")
    public Mono<ResponseEntity<Settlement>> createSettlement(@RequestBody CreateSettlementRequest request) {
        return financeService.createSettlement(request).map(ResponseEntity::ok);
    }

    @PutMapping("/settlements/{id}/approve")
    public Mono<ResponseEntity<Settlement>> approveSettlement(
            @PathVariable Long id,
            @RequestHeader(value = "X-Username", required = false) String username,
            @RequestBody(required = false) Map<String, String> body
    ) {
        String note = body != null ? body.get("note") : null;
        return financeService.approveSettlement(id, username, false, note).map(ResponseEntity::ok);
    }

    // Tier-2 Senior Approval Gate (CFO / Super Admin final sign-off before Bank Payout / High-Value Disbursement)
    @PutMapping("/settlements/{id}/senior-approve")
    public Mono<ResponseEntity<Settlement>> seniorApproveSettlement(
            @PathVariable Long id,
            @RequestHeader(value = "X-Username", required = false) String username,
            @RequestHeader(value = "X-User-Role", required = false) String role,
            @RequestBody(required = false) Map<String, String> body
    ) {
        String r = role != null ? role.toUpperCase() : "";
        boolean isSenior = r.isBlank() || r.contains("ADMIN") || r.contains("CFO") || r.contains("DIRECTOR") || r.contains("FINANCE_LEAD");
        if (!isSenior) {
            return Mono.just(ResponseEntity.status(403).build());
        }
        String note = body != null ? body.get("note") : null;
        return financeService.approveSettlement(id, username != null ? username : "SUPER_ADMIN", true, note)
                .map(ResponseEntity::ok);
    }

    @PutMapping("/settlements/{id}/reject")
    public Mono<ResponseEntity<Settlement>> rejectSettlement(
            @PathVariable Long id,
            @RequestBody(required = false) RejectSettlementRequest request
    ) {
        String reason = request != null ? request.getReason() : null;
        return financeService.rejectSettlement(id, reason).map(ResponseEntity::ok);
    }

    // Reconciliation Management
    @GetMapping("/reconciliations")
    public Flux<ReconciliationRecord> getReconciliations(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return financeService.getReconciliations(dateFrom, dateTo);
    }

    @PostMapping("/reconciliations/run")
    public Mono<ResponseEntity<ReconciliationRecord>> runReconciliation(
            @RequestBody(required = false) RunReconciliationRequest request
    ) {
        return financeService.runReconciliation(request).map(ResponseEntity::ok);
    }

    @PutMapping("/reconciliations/{id}/resolve")
    public Mono<ResponseEntity<ReconciliationRecord>> resolveReconciliation(
            @PathVariable Long id,
            @RequestBody(required = false) ResolveReconciliationRequest request
    ) {
        return financeService.resolveReconciliation(id, request).map(ResponseEntity::ok);
    }

    // =========================================================================
    // FINANCE ARCHITECTURE v1.0 ADMIN ENDPOINTS (/api/v1/finance/admin/**)
    // =========================================================================

    // Platform Bank Statement (Admin Treasury Account SSW-PLATFORM-1010 with Current Balance & Running Balance)
    @GetMapping("/admin/bank-statement")
    public Mono<ResponseEntity<Map<String, Object>>> getPlatformBankStatement(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String direction,
            @RequestParam(required = false) String category
    ) {
        return architectureService.getPlatformBankStatement(dateFrom, dateTo, direction, category)
                .map(ResponseEntity::ok);
    }

    // Executive Overview & 10 Architecture KPIs
    @GetMapping("/admin/overview")
    public Mono<ResponseEntity<Map<String, Object>>> getExecutiveOverview() {
        return architectureService.getExecutiveOverview().map(ResponseEntity::ok);
    }

    // Double-Entry Accounting: Journals, Statements (Trial Balance, P&L, Balance Sheet) & Reversal
    @GetMapping("/admin/accounting/journals")
    public Mono<ResponseEntity<List<Map<String, Object>>>> getAccountingJournals(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return architectureService.getJournalEntriesWithLines(dateFrom, dateTo).map(ResponseEntity::ok);
    }

    @GetMapping("/admin/accounting/statements")
    public Mono<ResponseEntity<Map<String, Object>>> getAccountingStatements() {
        return architectureService.getAccountingStatements().map(ResponseEntity::ok);
    }

    @PostMapping("/admin/accounting/journals/{id}/reverse")
    public Mono<ResponseEntity<Map<String, Object>>> reverseJournal(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body
    ) {
        String reason = body != null ? body.get("reason") : null;
        String operator = body != null ? body.get("operator") : "ADMIN";
        return architectureService.reverseJournal(id, reason, operator).map(ResponseEntity::ok);
    }

    // Customer Payments & Full/Partial Refunds
    @GetMapping("/admin/payments-refunds")
    public Mono<ResponseEntity<Map<String, Object>>> getPaymentsAndRefunds(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String paymentDateFrom,
            @RequestParam(required = false) String paymentDateTo,
            @RequestParam(required = false) String refundDateFrom,
            @RequestParam(required = false) String refundDateTo
    ) {
        String pFrom = paymentDateFrom != null ? paymentDateFrom : dateFrom;
        String pTo = paymentDateTo != null ? paymentDateTo : dateTo;
        String rFrom = refundDateFrom != null ? refundDateFrom : dateFrom;
        String rTo = refundDateTo != null ? refundDateTo : dateTo;
        return architectureService.getPaymentsAndRefunds(pFrom, pTo, rFrom, rTo).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/payments/{paymentId}/refund")
    public Mono<ResponseEntity<FinanceRefund>> createPaymentRefund(
            @PathVariable Long paymentId,
            @RequestBody Map<String, Object> body
    ) {
        BigDecimal amount = body.get("amount") != null ? new BigDecimal(body.get("amount").toString()) : BigDecimal.ZERO;
        String reason = body.get("reason") != null ? body.get("reason").toString() : null;
        String idempotencyKey = body.get("idempotencyKey") != null ? body.get("idempotencyKey").toString() : null;
        String operator = body.get("operator") != null ? body.get("operator").toString() : "ADMIN";
        return architectureService.createRefund(paymentId, amount, reason, idempotencyKey, operator)
                .map(ResponseEntity::ok);
    }

    // Subscription Plans, Hotel Subscriptions & MRR Billing
    @GetMapping("/admin/subscriptions")
    public Mono<ResponseEntity<Map<String, Object>>> getSubscriptionOverview(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String subDateFrom,
            @RequestParam(required = false) String subDateTo,
            @RequestParam(required = false) String invDateFrom,
            @RequestParam(required = false) String invDateTo
    ) {
        String sFrom = subDateFrom != null ? subDateFrom : dateFrom;
        String sTo = subDateTo != null ? subDateTo : dateTo;
        String iFrom = invDateFrom != null ? invDateFrom : dateFrom;
        String iTo = invDateTo != null ? invDateTo : dateTo;
        return architectureService.getSubscriptionOverview(sFrom, sTo, iFrom, iTo).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/subscriptions/plans")
    public Mono<ResponseEntity<SubscriptionPlan>> saveSubscriptionPlan(@RequestBody SubscriptionPlan plan) {
        return architectureService.saveSubscriptionPlan(plan).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/subscriptions/sync-hosts")
    public Mono<ResponseEntity<Map<String, Object>>> syncHostsWithSubscriptions() {
        return architectureService.syncHostsWithSubscriptions().map(ResponseEntity::ok);
    }

    @PostMapping("/admin/subscriptions")
    public Mono<ResponseEntity<HotelSubscription>> createHotelSubscription(@RequestBody Map<String, String> body) {
        return architectureService.createHotelSubscription(
                body.getOrDefault("hostId", ""),
                body.getOrDefault("hostName", ""),
                body.getOrDefault("planCode", "STANDARD"),
                body.getOrDefault("status", "ACTIVE")
        ).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/subscriptions/{id}/action")
    public Mono<ResponseEntity<HotelSubscription>> updateSubscriptionAction(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body
    ) {
        String status = body != null && body.get("status") != null ? String.valueOf(body.get("status")) : null;
        String planCode = body != null && body.get("planCode") != null ? String.valueOf(body.get("planCode")) : null;
        Boolean autoRenew = body != null && body.get("autoRenew") != null ? Boolean.valueOf(String.valueOf(body.get("autoRenew"))) : null;
        return architectureService.updateSubscriptionStatusOrRenew(id, status, planCode, autoRenew)
                .map(ResponseEntity::ok);
    }

    @PostMapping("/admin/subscriptions/run-auto-renew")
    public Mono<ResponseEntity<Map<String, Object>>> runSubscriptionAutoRenewAdmin() {
        return architectureService.runSubscriptionAutoRenewalJob().map(ResponseEntity::ok);
    }

    // Daily Settlement Batch Engine & ON_HOLD / Release Controls
    @PostMapping("/admin/settlements/run-daily")
    public Mono<ResponseEntity<Map<String, Object>>> runDailySettlementBatch() {
        return architectureService.runDailySettlementBatch().map(ResponseEntity::ok);
    }

    // Platform -> Host Electronic Wallet Direct Payout Credit
    @PostMapping("/admin/wallets/{hostId}/credit")
    public Mono<ResponseEntity<Settlement>> creditHostWallet(
            @PathVariable String hostId,
            @RequestBody Map<String, Object> body
    ) {
        BigDecimal amount = body != null && body.get("amount") != null
                ? new BigDecimal(body.get("amount").toString())
                : BigDecimal.ZERO;
        String note = body != null && body.get("note") != null ? body.get("note").toString() : null;
        return financeService.creditHostWallet(hostId, amount, note).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/settlements/{id}/hold")
    public Mono<ResponseEntity<Settlement>> holdSettlement(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body
    ) {
        String reason = body != null ? body.get("reason") : null;
        return architectureService.holdSettlement(id, reason).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/settlements/{id}/release")
    public Mono<ResponseEntity<Settlement>> releaseSettlementHold(@PathVariable Long id) {
        return architectureService.releaseSettlementHold(id).map(ResponseEntity::ok);
    }

    // Internal server-to-server endpoint: Offline Checkout Commission & VAT Debt Recording
    @PostMapping("/internal/offline-checkout-debt")
    public Mono<ResponseEntity<Map<String, Object>>> recordOfflineCheckoutDebt(@RequestBody Map<String, Object> body) {
        String hostId = body != null && body.get("hostId") != null ? body.get("hostId").toString() : "";
        String hostName = body != null && body.get("hostName") != null ? body.get("hostName").toString() : "";
        String bookingId = body != null && body.get("bookingId") != null ? body.get("bookingId").toString() : "";
        String roomNumber = body != null && body.get("roomNumber") != null ? body.get("roomNumber").toString() : "";
        BigDecimal roomAmount = body != null && body.get("roomAmount") != null
                ? new BigDecimal(body.get("roomAmount").toString())
                : BigDecimal.ZERO;
        return financeService.recordOfflineCheckoutDebt(hostId, hostName, bookingId, roomNumber, roomAmount)
                .map(ResponseEntity::ok);
    }

    // End-of-Month Debt Collection Engine (Auto-Debit Wallet -> 2-Day Warning -> Auto-Lock Host)
    @PostMapping("/admin/debt-collection/run-monthly")
    public Mono<ResponseEntity<Map<String, Object>>> runMonthlyDebtCollection(
            @RequestBody(required = false) Map<String, Object> body
    ) {
        boolean enforceExpiredLocksOnly = body != null && Boolean.TRUE.equals(body.get("enforceExpiredLocksOnly"));
        boolean forceLockOverdueNow = body != null && Boolean.TRUE.equals(body.get("forceLockOverdueNow"));
        return financeService.runMonthlyDebtCollection(enforceExpiredLocksOnly, forceLockOverdueNow)
                .map(ResponseEntity::ok);
    }

    // Daily Host Check-In (100% net) & No-Show/Cancel (% configured, default 40% net) Auto-Payout Job
    @PostMapping("/admin/payouts/run-checkin-job")
    public Mono<ResponseEntity<Map<String, Object>>> runDailyCheckInPayoutAdmin(
            @RequestBody(required = false) Map<String, Object> body
    ) {
        boolean force = body == null || !Boolean.FALSE.equals(body.get("force"));
        return financeService.runDailyHostCheckInPayoutJob(force).map(ResponseEntity::ok);
    }

    @PostMapping("/internal/payouts/run-checkin-job")
    public Mono<ResponseEntity<Map<String, Object>>> runDailyCheckInPayoutInternal(
            @RequestParam(value = "manual", required = false, defaultValue = "false") boolean manual
    ) {
        return financeService.runDailyHostCheckInPayoutJob(manual).map(ResponseEntity::ok);
    }

    // Internal Auto-Job endpoints called by job-service (:8085) on background schedules
    @PostMapping("/internal/settlements/run-daily")
    public Mono<ResponseEntity<Map<String, Object>>> runDailySettlementBatchInternal() {
        return architectureService.runDailySettlementBatch().map(ResponseEntity::ok);
    }

    @PostMapping("/internal/debt-collection/run-monthly")
    public Mono<ResponseEntity<Map<String, Object>>> runMonthlyDebtCollectionInternal() {
        return financeService.runMonthlyDebtCollection(false, false).map(ResponseEntity::ok);
    }

    @PostMapping("/internal/reconciliations/run")
    public Mono<ResponseEntity<Map<String, Object>>> runThreeWayReconciliationInternal() {
        return financeService.runReconciliation(null)
                .map(rec -> Map.<String, Object>of(
                        "scannedCount", 1,
                        "affectedCount", 1,
                        "status", rec.getStatus() != null ? rec.getStatus() : "MATCHED",
                        "message", "Auto-Job đối soát 3 chiều hoàn tất: " + (rec.getStatus() != null ? rec.getStatus() : "MATCHED")
                                + " (Lệch: " + (rec.getDifference() != null ? rec.getDifference().longValue() : 0) + "đ)"
                ))
                .map(ResponseEntity::ok);
    }

    @PostMapping("/internal/subscriptions/run-auto-renew")
    public Mono<ResponseEntity<Map<String, Object>>> runSubscriptionAutoRenewInternal() {
        return architectureService.runSubscriptionAutoRenewalJob().map(ResponseEntity::ok);
    }

    // Admin View & 1-Click Settlement for No-Show / Cancelled Online Booking Splits (Host % vs Platform %)
    @GetMapping("/admin/noshow-splits")
    public Mono<ResponseEntity<Map<String, Object>>> getAdminNoShowSplits(
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo
    ) {
        return financeService.getAdminNoShowSplits(dateFrom, dateTo).map(ResponseEntity::ok);
    }

    @PostMapping("/admin/noshow-splits/{bookingId}/settle")
    public Mono<ResponseEntity<Map<String, Object>>> settleSingleNoShowBooking(@PathVariable Long bookingId) {
        return financeService.settleSingleNoShowBooking(bookingId).map(ResponseEntity::ok);
    }
}
