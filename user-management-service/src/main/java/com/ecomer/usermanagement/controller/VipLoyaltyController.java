package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.service.UserService;
import com.ecomer.usermanagement.service.VipLoyaltyService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/users/vip")
@RequiredArgsConstructor
public class VipLoyaltyController {

    private final VipLoyaltyService vipService;
    private final UserService userService;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String internalSecret;

    @GetMapping("/internal/policy/{username}")
    public ResponseEntity<?> getInternalVipPolicy(
            @PathVariable String username,
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (secret == null || !secret.equals(internalSecret)) {
            return ResponseEntity.status(403).body(Map.of("message", "Forbidden internal endpoint"));
        }
        return ResponseEntity.ok(vipService.getVipDiscountPolicyForUser(username));
    }

    @GetMapping("/internal/admin-usernames")
    public ResponseEntity<?> getInternalAdminUsernames(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (secret == null || !secret.equals(internalSecret)) {
            return ResponseEntity.status(403).body(Map.of("message", "Forbidden internal endpoint"));
        }
        return ResponseEntity.ok(vipService.getAllAdminUsernames());
    }

    @GetMapping("/internal/username/{userId}")
    public ResponseEntity<?> resolveInternalUsername(
            @PathVariable Long userId,
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (secret == null || !secret.equals(internalSecret)) {
            return ResponseEntity.status(403).body(Map.of("message", "Forbidden internal endpoint"));
        }
        return ResponseEntity.ok(vipService.resolveUsernameById(userId));
    }

    @PutMapping("/internal/hosts/{hostId}/lock-status")
    public ResponseEntity<?> updateInternalHostLockStatus(
            @PathVariable Long hostId,
            @RequestBody(required = false) Map<String, Object> body,
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (secret == null || !secret.equals(internalSecret)) {
            return ResponseEntity.status(403).body(Map.of("message", "Forbidden internal endpoint"));
        }
        boolean locked = body != null && Boolean.TRUE.equals(body.get("locked"));
        if (locked) {
            userService.deactivateUser(hostId);
        } else {
            userService.activateUser(hostId);
        }
        return ResponseEntity.ok(Map.of(
                "hostId", hostId,
                "locked", locked,
                "status", locked ? "LOCKED" : "ACTIVE"
        ));
    }

    @GetMapping("/tiers")
    public ResponseEntity<Map<String, Object>> getVipTiersCatalog() {
        return ResponseEntity.ok(vipService.getPublicVipCatalog());
    }

    @GetMapping("/me")
    public ResponseEntity<Map<String, Object>> getMyVipProfile(Authentication auth) {
        if (auth == null || auth.getName() == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Vui lòng đăng nhập để xem thông tin VIP."));
        }
        return ResponseEntity.ok(vipService.getVipProfile(auth.getName()));
    }

    /**
     * Server-verified sync from real CHECKED_OUT bookings in product-management-service.
     * Completely ignores any client-submitted spend/trip counts.
     */
    @PostMapping("/sync-bookings")
    public ResponseEntity<?> syncFromBookings(
            Authentication auth,
            HttpServletRequest request) {
        if (auth == null || auth.getName() == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            String authHeader = request.getHeader("Authorization");
            return ResponseEntity.ok(vipService.syncFromBookings(auth.getName(), authHeader));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(503).body(Map.of("message", e.getMessage()));
        }
    }

    /**
     * Legacy /upgrade-pass endpoint now creates a PENDING_PAYMENT order (NEVER free instant VIP!).
     */
    @PostMapping("/upgrade-pass")
    public ResponseEntity<?> createPassOrderLegacy(
            Authentication auth,
            @RequestBody Map<String, String> body) {
        return createPassOrder(auth, body);
    }

    @PostMapping("/pass-orders")
    public ResponseEntity<?> createPassOrder(
            Authentication auth,
            @RequestBody Map<String, String> body) {
        if (auth == null || auth.getName() == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            String passCode = body != null ? body.get("passCode") : "";
            return ResponseEntity.ok(vipService.createVipPassOrder(auth.getName(), passCode));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/pass-orders/{orderId}/confirm-payment")
    public ResponseEntity<?> confirmPassOrderPayment(
            Authentication auth,
            @PathVariable Long orderId,
            @RequestBody(required = false) Map<String, String> body) {
        if (auth == null || auth.getName() == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            String ref = body != null ? body.get("transferReference") : null;
            return ResponseEntity.ok(vipService.submitVipPassPayment(auth.getName(), orderId, ref));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/pass-orders/{orderId}/cancel")
    public ResponseEntity<?> cancelPassOrder(
            Authentication auth,
            @PathVariable Long orderId) {
        if (auth == null || auth.getName() == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            return ResponseEntity.ok(vipService.cancelVipPassOrder(auth.getName(), orderId));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/redeem-points")
    public ResponseEntity<?> redeemPoints(
            Authentication auth,
            @RequestBody Map<String, String> body) {
        if (auth == null || auth.getName() == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            String packCode = body != null ? body.get("packCode") : "";
            return ResponseEntity.ok(vipService.redeemPoints(auth.getName(), packCode));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @GetMapping("/admin/overview")
    public ResponseEntity<Map<String, Object>> getAdminVipOverview() {
        return ResponseEntity.ok(vipService.getAdminVipOverview());
    }

    @GetMapping("/admin/config")
    public ResponseEntity<Map<String, Object>> getAdminVipConfig() {
        return ResponseEntity.ok(vipService.getAdminVipConfig());
    }

    @PutMapping("/admin/config")
    public ResponseEntity<?> updateAdminVipConfig(
            @RequestBody Map<String, Object> body,
            Authentication auth) {
        try {
            String actor = auth != null ? auth.getName() : "admin";
            return ResponseEntity.ok(vipService.updateAdminVipConfig(body, actor));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/admin/config/reset")
    public ResponseEntity<Map<String, Object>> resetAdminVipConfig(Authentication auth) {
        String actor = auth != null ? auth.getName() : "admin";
        return ResponseEntity.ok(vipService.resetAdminVipConfig(actor));
    }

    @GetMapping("/admin/pass-orders")
    public ResponseEntity<Map<String, Object>> adminListPassOrders(
            @RequestParam(required = false) String status) {
        return ResponseEntity.ok(vipService.adminListPassOrders(status));
    }

    @PostMapping("/admin/pass-orders/{orderId}/approve")
    public ResponseEntity<?> adminApprovePassOrder(
            @PathVariable Long orderId,
            @RequestBody(required = false) Map<String, String> body,
            Authentication auth) {
        try {
            String note = body != null ? body.get("adminNote") : null;
            String actor = auth != null ? auth.getName() : "admin";
            return ResponseEntity.ok(vipService.adminApprovePassOrder(orderId, note, actor));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/admin/pass-orders/{orderId}/reject")
    public ResponseEntity<?> adminRejectPassOrder(
            @PathVariable Long orderId,
            @RequestBody(required = false) Map<String, String> body,
            Authentication auth) {
        try {
            String note = body != null ? body.get("adminNote") : null;
            String actor = auth != null ? auth.getName() : "admin";
            return ResponseEntity.ok(vipService.adminRejectPassOrder(orderId, note, actor));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/admin/{userId}")
    public ResponseEntity<?> adminUpdateUserVip(
            @PathVariable Long userId,
            @RequestBody Map<String, Object> body,
            Authentication auth) {
        try {
            String tier = body.get("vipTier") != null ? String.valueOf(body.get("vipTier")) : null;
            Integer addPoints = body.get("addPoints") instanceof Number n ? n.intValue() : null;
            Integer setPoints = body.get("setPoints") instanceof Number n ? n.intValue() : null;
            Integer extendMonths = body.get("extendMonths") instanceof Number n ? n.intValue() : null;
            String note = body.get("note") != null ? String.valueOf(body.get("note")) : null;
            String actor = auth != null ? auth.getName() : "admin";
            return ResponseEntity.ok(vipService.adminUpdateUserVip(userId, tier, addPoints, setPoints, extendMonths, note, actor));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }
}
