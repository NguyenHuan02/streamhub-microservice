package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.dto.AutomationSweepResultDTO;
import com.ecomer.productmanagement.entity.Booking;
import com.ecomer.productmanagement.entity.PropertyAutomationConfig;
import com.ecomer.productmanagement.entity.RoomAuditLog;
import com.ecomer.productmanagement.service.PropertyAutomationService;
import com.ecomer.productmanagement.service.RoomAuditLogService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Clean REST Controller for:
 * 1. Host & Storefront property check-in/out schedule and automation settings (/stay-manager/properties/{id}/automation-*)
 * 2. Internal Job Service sweep hooks (/internal/automation/sweep-*) protected by X-Internal-Secret
 */
@RestController
@RequiredArgsConstructor
public class PropertyAutomationController {

    private final PropertyAutomationService automationService;
    private final RoomAuditLogService roomAuditLogService;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    // =========================================================================
    // HOST & STOREFRONT ENDPOINTS
    // =========================================================================

    @GetMapping("/stay-manager/properties/{propertyId}/automation-config")
    public ResponseEntity<PropertyAutomationConfig> getPropertyAutomationConfig(@PathVariable Long propertyId) {
        return ResponseEntity.ok(automationService.getOrCreateConfig(propertyId));
    }

    @PutMapping("/stay-manager/properties/{propertyId}/automation-config")
    public ResponseEntity<PropertyAutomationConfig> updatePropertyAutomationConfig(
            @PathVariable Long propertyId,
            @RequestBody PropertyAutomationConfig request,
            HttpServletRequest httpRequest,
            Authentication authentication) {
        String actor = httpRequest.getHeader("X-Username");
        if (!StringUtils.hasText(actor) && authentication != null) {
            actor = authentication.getName();
        }
        if (!StringUtils.hasText(actor)) {
            actor = "host";
        }
        return ResponseEntity.ok(automationService.updateConfig(propertyId, request, actor.trim()));
    }

    @GetMapping("/stay-manager/properties/{propertyId}/automation-history")
    public ResponseEntity<List<Booking>> getPropertyAutomationHistory(@PathVariable Long propertyId) {
        return ResponseEntity.ok(automationService.getAutoProcessedHistory(propertyId));
    }

    /**
     * READ-ONLY Immutable Room Audit History for AGENT_ADMIN / Property Managers.
     */
    @GetMapping("/stay-manager/properties/{propertyId}/room-audit-logs")
    public ResponseEntity<List<RoomAuditLog>> getRoomAuditLogs(
            @PathVariable Long propertyId,
            @RequestParam(required = false) String actorType,
            @RequestParam(defaultValue = "100") int limit) {
        return ResponseEntity.ok(roomAuditLogService.getPropertyLogs(propertyId, actorType, limit));
    }

    // =========================================================================
    // INTERNAL JOB-SERVICE ORCHESTRATION HOOKS
    // =========================================================================

    @PostMapping("/internal/automation/sweep-noshow")
    public ResponseEntity<?> sweepNoShow(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(defaultValue = "false") boolean manual) {
        if (!isValidSecret(secret)) return unauthorizedInternal();
        AutomationSweepResultDTO res = automationService.sweepNoShowBookings(propertyId);
        return ResponseEntity.ok(res);
    }

    @PostMapping("/internal/automation/sweep-checkout")
    public ResponseEntity<?> sweepExpiredCheckout(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(defaultValue = "false") boolean manual) {
        if (!isValidSecret(secret)) return unauthorizedInternal();
        AutomationSweepResultDTO res = automationService.sweepExpiredCheckouts(propertyId, manual);
        return ResponseEntity.ok(res);
    }

    @PostMapping("/internal/automation/sweep-unpaid")
    public ResponseEntity<?> sweepUnpaid(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(defaultValue = "false") boolean manual) {
        if (!isValidSecret(secret)) return unauthorizedInternal();
        AutomationSweepResultDTO res = automationService.sweepUnpaidExpiredBookings(propertyId);
        return ResponseEntity.ok(res);
    }

    @PostMapping("/internal/automation/sweep-vouchers")
    public ResponseEntity<?> sweepVouchers(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (!isValidSecret(secret)) return unauthorizedInternal();
        AutomationSweepResultDTO res = automationService.sweepExpiredVouchers();
        return ResponseEntity.ok(res);
    }

    @PostMapping("/internal/automation/sweep-ota-boosts")
    public ResponseEntity<?> sweepOtaBoosts(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (!isValidSecret(secret)) return unauthorizedInternal();
        AutomationSweepResultDTO res = automationService.sweepOtaBoostPackages();
        return ResponseEntity.ok(res);
    }

    private boolean isValidSecret(String provided) {
        return provided != null && provided.equals(internalSecret);
    }

    private ResponseEntity<Map<String, Object>> unauthorizedInternal() {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(Map.of("error", "Unauthorized internal automation call"));
    }
}
