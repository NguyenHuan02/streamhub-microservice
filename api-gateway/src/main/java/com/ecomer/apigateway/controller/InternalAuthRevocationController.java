package com.ecomer.apigateway.controller;

import com.ecomer.apigateway.security.GatewaySignatureUtil;
import com.ecomer.apigateway.security.TokenBlacklistService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Mono;

import java.util.Map;

/**
 * Internal Gateway endpoint called by user-management-service on logout, password change,
 * password reset, or account lock/deactivation to immediately invalidate active JWTs.
 */
@Slf4j
@RestController
@RequestMapping("/api/v1/internal/auth")
@RequiredArgsConstructor
public class InternalAuthRevocationController {

    private final TokenBlacklistService tokenBlacklistService;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @PostMapping("/revoke")
    public Mono<ResponseEntity<Map<String, Object>>> revokeSession(
            @RequestHeader(value = "X-Internal-Secret", required = false) String providedSecret,
            @RequestBody Map<String, Object> body) {
        if (!StringUtils.hasText(providedSecret)
                || !GatewaySignatureUtil.constantTimeEquals(internalSecret, providedSecret)) {
            return Mono.just(ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("error", "Invalid internal secret")));
        }
        String token = body != null && body.get("token") != null ? body.get("token").toString() : null;
        String username = body != null && body.get("username") != null ? body.get("username").toString() : null;
        Long expiresAtMs = null;
        if (body != null && body.get("expiresAtMs") instanceof Number n) {
            expiresAtMs = n.longValue();
        }
        if (StringUtils.hasText(token)) {
            tokenBlacklistService.revokeToken(token, expiresAtMs);
        }
        if (StringUtils.hasText(username)) {
            tokenBlacklistService.revokeAllUserTokens(username);
        }
        return Mono.just(ResponseEntity.ok(Map.of("revoked", true)));
    }
}
