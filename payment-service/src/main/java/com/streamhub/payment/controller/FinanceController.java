package com.streamhub.payment.controller;

import com.streamhub.payment.dto.*;
import com.streamhub.payment.dto.FinanceRequests.*;
import com.streamhub.payment.model.*;
import com.streamhub.payment.security.ReactiveJwtAuthFilter;
import com.streamhub.payment.service.FeeTaxConfigService;
import com.streamhub.payment.service.FinanceArchitectureService;
import com.streamhub.payment.service.FinanceService;
import com.streamhub.payment.service.PlatformSettingsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.server.ServerWebExchange;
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
    private final com.streamhub.payment.service.HostSecurityOtpService hostSecurityOtpService;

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

    private boolean isPlatformAdmin(ServerWebExchange exchange) {
        return exchange != null && Boolean.TRUE.equals(exchange.getAttribute(ReactiveJwtAuthFilter.ATTR_IS_PLATFORM_ADMIN));
    }

    private String verifiedAttr(ServerWebExchange exchange, String key) {
        if (exchange == null) return "";
        Object val = exchange.getAttribute(key);
        return val != null ? val.toString().trim() : "";
    }

    private String resolveCallerHostId(ServerWebExchange exchange) {
        String parentAgentId = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_PARENT_AGENT_ID);
        if (!parentAgentId.isBlank()) {
            return parentAgentId;
        }
        return verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USER_ID);
    }

    private boolean canAccessHost(ServerWebExchange exchange, String targetHostId) {
        if (isPlatformAdmin(exchange)) {
            return true;
        }
        if (targetHostId == null || targetHostId.isBlank()) {
            return false;
        }
        String cleanTarget = targetHostId.trim();
        String callerHostId = resolveCallerHostId(exchange);
        String callerUserId = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USER_ID);
        String callerOwner = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_OWNER_AGENT);
        String callerUser = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME);
        return (!callerHostId.isBlank() && cleanTarget.equals(callerHostId))
                || (!callerUserId.isBlank() && cleanTarget.equals(callerUserId))
                || (!callerOwner.isBlank() && cleanTarget.equalsIgnoreCase(callerOwner))
                || (!callerUser.isBlank() && cleanTarget.equalsIgnoreCase(callerUser));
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
            @RequestParam(required = false) String invDateTo,
            ServerWebExchange exchange
    ) {
        if (!canAccessHost(exchange, hostId)) {
            log.warn("[FINANCE-IDOR] Blocked cross-host dashboard access: caller={} targetHostId={}",
                    verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME), hostId);
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        return financeService.getHostDashboard(
                hostId,
                transferDateFrom, transferDateTo,
                scheduleDateFrom, scheduleDateTo,
                invDateFrom, invDateTo
        ).map(ResponseEntity::ok);
    }

    // Host Account Balances (Admin Overview)
    @GetMapping("/host-balances")
    public Flux<HostAccountBalance> getHostBalances(ServerWebExchange exchange) {
        if (!isPlatformAdmin(exchange)) {
            return Flux.error(new ResponseStatusException(HttpStatus.FORBIDDEN, "Chỉ Quản trị viên Sàn mới có quyền xem toàn bộ số dư ví Host."));
        }
        return financeService.getHostBalances();
    }

    // Host Security 2FA OTP for Bank Account Change / High-Value Withdrawal
    @PostMapping("/host/{hostId}/security-otp/request")
    public Mono<ResponseEntity<Map<String, Object>>> requestHostSecurityOtp(
            @PathVariable String hostId,
            @RequestBody(required = false) Map<String, String> body,
            ServerWebExchange exchange) {
        if (!canAccessHost(exchange, hostId)) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        String purpose = body != null ? body.getOrDefault("purpose", "BANK_CHANGE") : "BANK_CHANGE";
        String email = body != null ? body.getOrDefault("email", "") : "";
        String username = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME);
        return hostSecurityOtpService.requestOtp(hostId, username, email, purpose).map(ResponseEntity::ok);
    }

    // Host Payout Bank Account Configuration
    @PutMapping("/host/{hostId}/bank-account")
    public Mono<ResponseEntity<HostAccountBalance>> updateHostBankAccount(
            @PathVariable String hostId,
            @RequestHeader(value = "X-Security-Otp", required = false) String otpHeader,
            @RequestBody UpdateHostBankAccountRequest request,
            ServerWebExchange exchange
    ) {
        if (!canAccessHost(exchange, hostId)) {
            log.warn("[FINANCE-IDOR] Blocked cross-host bank-account update: caller={} targetHostId={}",
                    verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME), hostId);
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        if (!isPlatformAdmin(exchange) && hostSecurityOtpService.isBankChangeOtpRequired()) {
            if (!hostSecurityOtpService.verifyAndConsume(hostId, "BANK_CHANGE", otpHeader)) {
                return Mono.error(new ResponseStatusException(HttpStatus.FORBIDDEN,
                        "Yêu cầu mã OTP bảo mật hợp lệ (header X-Security-Otp) để thay đổi tài khoản ngân hàng nhận tiền."));
            }
        }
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
            @RequestParam(required = false) String dateTo,
            ServerWebExchange exchange
    ) {
        if (!canAccessHost(exchange, hostId)) {
            log.warn("[FINANCE-IDOR] Blocked cross-host amount-due access: caller={} targetHostId={}",
                    verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME), hostId);
            return Flux.error(new ResponseStatusException(HttpStatus.FORBIDDEN, "Không có quyền truy cập công nợ của Host khác."));
        }
        return financeService.getHostAmountDue(hostId, dateFrom, dateTo);
    }

    // Host Pays Commission Settlement (VietQR / Bank / Gateway)
    @PostMapping("/host/pay-commission")
    public Mono<ResponseEntity<Settlement>> payHostCommission(
            @RequestBody PayCommissionRequest request,
            ServerWebExchange exchange) {
        if (request == null || !canAccessHost(exchange, request.getHostId())) {
            log.warn("[FINANCE-IDOR] Blocked cross-host pay-commission: caller={} targetHostId={}",
                    verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME),
                    request != null ? request.getHostId() : "null");
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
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
            @RequestParam(required = false) String dateTo,
            ServerWebExchange exchange
    ) {
        String scopedHostId = hostId;
        if (!isPlatformAdmin(exchange)) {
            if (hostId != null && !hostId.isBlank() && !canAccessHost(exchange, hostId)) {
                return Flux.error(new ResponseStatusException(HttpStatus.FORBIDDEN, "Không có quyền xem sổ cái tài chính của Host khác."));
            }
            scopedHostId = resolveCallerHostId(exchange);
        }
        return financeService.getLedgerEntries(scopedHostId, type, dateFrom, dateTo);
    }

    @PostMapping("/ledger/manual-entry")
    public Mono<ResponseEntity<FinancialLedger>> createManualLedgerEntry(
            @RequestBody ManualLedgerEntryRequest request,
            ServerWebExchange exchange) {
        if (!isPlatformAdmin(exchange)) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        return financeService.createManualLedgerEntry(request).map(ResponseEntity::ok);
    }

    // Settlements & Host Payout Requests
    @GetMapping("/settlements")
    public Flux<Settlement> getSettlements(
            @RequestParam(required = false) String hostId,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            ServerWebExchange exchange
    ) {
        String scopedHostId = hostId;
        if (!isPlatformAdmin(exchange)) {
            if (hostId != null && !hostId.isBlank() && !canAccessHost(exchange, hostId)) {
                return Flux.error(new ResponseStatusException(HttpStatus.FORBIDDEN, "Không có quyền xem phiếu quyết toán của Host khác."));
            }
            scopedHostId = resolveCallerHostId(exchange);
        }
        return financeService.getSettlements(scopedHostId, dateFrom, dateTo);
    }

    @PostMapping("/settlements")
    public Mono<ResponseEntity<Settlement>> createSettlement(
            @RequestHeader(value = "X-Security-Otp", required = false) String otpHeader,
            @RequestBody CreateSettlementRequest request,
            ServerWebExchange exchange) {
        if (!isPlatformAdmin(exchange)) {
            if (request == null || !canAccessHost(exchange, request.getHostId())) {
                log.warn("[FINANCE-IDOR] Blocked cross-host settlement creation: caller={} targetHostId={}",
                        verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME),
                        request != null ? request.getHostId() : "null");
                return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
            }
            String reqType = request.getSettlementType() != null ? request.getSettlementType().trim().toUpperCase() : "PLATFORM_PAYOUT";
            if ("PLATFORM_WALLET_PAYOUT".equals(reqType)) {
                log.warn("[FINANCE-AUTHZ] Blocked non-admin attempt to credit host wallet via PLATFORM_WALLET_PAYOUT: caller={}",
                        verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME));
                return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
            }
            if ("PLATFORM_PAYOUT".equals(reqType) && hostSecurityOtpService.isWithdrawalOtpRequired(request.getPayoutAmount())) {
                if (!hostSecurityOtpService.verifyAndConsume(request.getHostId(), "HIGH_VALUE_WITHDRAWAL", otpHeader)) {
                    return Mono.error(new ResponseStatusException(HttpStatus.FORBIDDEN,
                            "Giao dịch rút tiền giá trị cao yêu cầu mã OTP bảo mật hợp lệ (header X-Security-Otp)."));
                }
            }
        }
        return financeService.createSettlement(request).map(ResponseEntity::ok);
    }

    @PutMapping("/settlements/{id}/approve")
    public Mono<ResponseEntity<Settlement>> approveSettlement(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body,
            ServerWebExchange exchange
    ) {
        if (!isPlatformAdmin(exchange)) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        String username = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME);
        String note = body != null ? body.get("note") : null;
        return financeService.approveSettlement(id, !username.isBlank() ? username : "ADMIN", false, note).map(ResponseEntity::ok);
    }

    // Tier-2 Senior Approval Gate (CFO / Super Admin final sign-off before Bank Payout / High-Value Disbursement)
    // Strictly FAIL-CLOSED using HMAC/JWT-verified exchange attributes (never trusts raw X-User-Role header!)
    @PutMapping("/settlements/{id}/senior-approve")
    public Mono<ResponseEntity<Settlement>> seniorApproveSettlement(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body,
            ServerWebExchange exchange
    ) {
        if (!isPlatformAdmin(exchange)) {
            log.warn("[FINANCE-SENIOR] Blocked non-admin senior approval: caller={} settlementId={}",
                    verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME), id);
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        String subRole = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_SUB_ROLE).toUpperCase();
        String actions = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_ACTIONS);
        boolean isSenior = !subRole.isBlank() && (
                subRole.contains("SUPER_ADMIN") || "ADMIN".equals(subRole)
                        || subRole.contains("CFO") || subRole.contains("DIRECTOR") || subRole.contains("FINANCE")
        ) || (actions.contains("*") || actions.contains("SETTLEMENT_FULL"));
        if (!isSenior) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
        String username = verifiedAttr(exchange, ReactiveJwtAuthFilter.ATTR_VERIFIED_USERNAME);
        String note = body != null ? body.get("note") : null;
        return financeService.approveSettlement(id, !username.isBlank() ? username : "SUPER_ADMIN", true, note)
                .map(ResponseEntity::ok);
    }

    @PutMapping("/settlements/{id}/reject")
    public Mono<ResponseEntity<Settlement>> rejectSettlement(
            @PathVariable Long id,
            @RequestBody(required = false) RejectSettlementRequest request,
            ServerWebExchange exchange
    ) {
        if (!isPlatformAdmin(exchange)) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN).build());
        }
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
