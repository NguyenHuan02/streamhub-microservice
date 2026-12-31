package com.ecomer.apigateway.controller;

import com.ecomer.apigateway.security.GatewaySignatureUtil;
import com.ecomer.apigateway.security.RbacPolicyService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Mono;

import java.util.Map;

/**
 * Internal cache-invalidation endpoint called by user-management-service
 * whenever agent_role_configs, platform_role_configs or api_endpoint_permissions change in DB.
 */
@RestController
@RequestMapping("/api/v1/internal/rbac")
@RequiredArgsConstructor
@Slf4j
public class InternalRbacController {

    private final RbacPolicyService rbacPolicyService;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @PostMapping("/refresh")
    public Mono<ResponseEntity<Map<String, Object>>> refreshCache(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestHeader(value = "X-RBAC-Reason", required = false) String reason) {
        if (!GatewaySignatureUtil.constantTimeEquals(internalSecret, secret)) {
            log.warn("[RBAC-INTERNAL] Rejected unauthorized refresh attempt");
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("error", "Invalid internal secret")));
        }

        log.info("[RBAC-INTERNAL] Refreshing RBAC cache (reason={})", reason);
        return rbacPolicyService.refreshNow().map(ok -> {
            RbacPolicyService.RbacSnapshot snap = rbacPolicyService.getSnapshot();
            return ResponseEntity.ok(Map.of(
                    "refreshed", ok,
                    "version", snap.version,
                    "endpoints", snap.endpoints.size(),
                    "agentRoles", snap.agentRoles.size(),
                    "platformRoles", snap.platformRoles.size()
            ));
        });
    }

    @GetMapping("/status")
    public Mono<ResponseEntity<Map<String, Object>>> getStatus(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret) {
        if (!GatewaySignatureUtil.constantTimeEquals(internalSecret, secret)) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("error", "Invalid internal secret")));
        }
        RbacPolicyService.RbacSnapshot snap = rbacPolicyService.getSnapshot();
        return Mono.just(ResponseEntity.ok(Map.of(
                "loaded", snap.isLoaded(),
                "version", snap.version,
                "endpoints", snap.endpoints.size(),
                "agentRoles", snap.agentRoles.size(),
                "platformRoles", snap.platformRoles.size()
        )));
    }
}
