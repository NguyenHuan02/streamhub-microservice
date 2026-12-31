package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.security.GatewaySignatureUtil;
import com.ecomer.productmanagement.security.ProductRbacPolicyCache;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/internal/rbac")
@RequiredArgsConstructor
@Slf4j
public class InternalRbacController {

    private final ProductRbacPolicyCache policyCache;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @PostMapping("/refresh")
    public ResponseEntity<Map<String, Object>> refresh(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestHeader(value = "X-RBAC-Reason", required = false) String reason) {
        if (!GatewaySignatureUtil.constantTimeEquals(internalSecret, secret)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("error", "Invalid internal secret"));
        }
        boolean ok = policyCache.refreshNow();
        ProductRbacPolicyCache.Snapshot snap = policyCache.getSnapshot();
        log.info("[PRODUCT-RBAC] Refreshed cache via internal push (reason={}, ok={}, endpoints={})",
                reason, ok, snap.endpoints.size());
        return ResponseEntity.ok(Map.of(
                "refreshed", ok,
                "version", snap.version,
                "endpoints", snap.endpoints.size()
        ));
    }
}
