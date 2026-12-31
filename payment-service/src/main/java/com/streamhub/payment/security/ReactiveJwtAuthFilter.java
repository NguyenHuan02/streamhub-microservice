package com.streamhub.payment.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.annotation.Order;
import org.springframework.core.io.buffer.DataBuffer;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.web.server.WebFilter;
import org.springframework.web.server.WebFilterChain;
import reactor.core.publisher.Mono;

import javax.crypto.Mac;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;

/**
 * Payment Service Reactive Auth Filter.
 * - Verifies HMAC-SHA256 X-Gateway-Signature before trusting Gateway-forwarded RBAC headers
 *   (prevents header spoofing if called directly bypassing Gateway).
 * - Removes hardcoded role checks when Gateway has already verified live DB RBAC.
 * - Supports direct JWT authentication as defense-in-depth.
 */
@Slf4j
@Component
@Order(-50)
public class ReactiveJwtAuthFilter implements WebFilter {

    private static final long MAX_CLOCK_SKEW_MS = 5 * 60 * 1000L;

    @Value("${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String jwtSecret;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    private SecretKey getSigningKey() {
        return Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, WebFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();
        String path = request.getURI().getPath();
        HttpMethod method = request.getMethod();

        // 1. Allow preflight OPTIONS & Infra
        if (HttpMethod.OPTIONS.equals(method)
                || path.startsWith("/actuator")
                || path.startsWith("/v3/api-docs")
                || path.startsWith("/swagger-ui")) {
            return chain.filter(exchange);
        }

        // 1.5. Allow internal service-to-service calls when X-Internal-Secret matches
        if (path.startsWith("/api/v1/finance/internal/")) {
            String providedSecret = request.getHeaders().getFirst("X-Internal-Secret");
            if (StringUtils.hasText(providedSecret) && MessageDigest.isEqual(
                    internalSecret.getBytes(StandardCharsets.UTF_8),
                    providedSecret.getBytes(StandardCharsets.UTF_8))) {
                return chain.filter(exchange);
            }
            return onError(exchange, HttpStatus.FORBIDDEN, "Forbidden internal endpoint");
        }

        // 2. Check HMAC-signed Gateway trust headers (Gateway already checked live DB api_endpoint_permissions)
        String gwTs = request.getHeaders().getFirst("X-Gateway-Timestamp");
        String gwSig = request.getHeaders().getFirst("X-Gateway-Signature");
        String gwUser = request.getHeaders().getFirst("X-Username");
        String gwSubRole = request.getHeaders().getFirst("X-Sub-Role");
        if (!StringUtils.hasText(gwSubRole)) {
            gwSubRole = request.getHeaders().getFirst("X-SubRole");
        }
        String gwOwner = request.getHeaders().getFirst("X-Owner-Agent");
        String gwActions = request.getHeaders().getFirst("X-Allowed-Actions");
        String gwModules = request.getHeaders().getFirst("X-Allowed-Modules");

        if (StringUtils.hasText(gwUser) && verifyGatewaySignature(
                gwTs, gwSig, gwUser, gwSubRole, gwOwner, gwActions, gwModules)) {
            return chain.filter(exchange);
        }

        // 3. Direct call bypassing Gateway — verify JWT Bearer token
        String authHeader = request.getHeaders().getFirst(HttpHeaders.AUTHORIZATION);
        if (!StringUtils.hasText(authHeader) || !authHeader.startsWith("Bearer ")) {
            log.warn("PaymentService unauthenticated access blocked: {} {}", method, path);
            return onError(exchange, HttpStatus.UNAUTHORIZED, "Authentication required to access Payment Service");
        }

        String token = authHeader.substring(7).trim();
        try {
            Claims claims = Jwts.parser()
                    .verifyWith(getSigningKey())
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();

            String username = claims.getSubject();
            String allowedActions = claims.get("allowedActions", String.class);
            if (!StringUtils.hasText(username)) {
                return onError(exchange, HttpStatus.UNAUTHORIZED, "Invalid JWT subject");
            }

            // Direct-call defense-in-depth for platform-only mutation/admin endpoints
            boolean isPlatformOnlyPath = path.startsWith("/api/v1/finance/admin")
                    || (HttpMethod.POST.equals(method) && path.startsWith("/api/v1/finance/platform-settings"))
                    || path.startsWith("/api/v1/finance/platform-settings/history");
            if (isPlatformOnlyPath && !hasAnyAction(allowedActions, "*", "SYSTEM_CONFIG_FULL", "COMMISSION_FULL", "PAYMENT_FULL", "SETTLEMENT_FULL", "REPORT_FULL")) {
                log.warn("PaymentService direct admin access forbidden for user: {} on path: {}", username, path);
                return onError(exchange, HttpStatus.FORBIDDEN, "Access denied: Insufficient platform finance permissions");
            }

            return chain.filter(exchange);
        } catch (Exception e) {
            log.warn("Invalid JWT in PaymentService for path {}: {}", path, e.getMessage());
            return onError(exchange, HttpStatus.UNAUTHORIZED, "Invalid or expired JWT token");
        }
    }

    private boolean verifyGatewaySignature(String timestamp, String signature, String username,
                                           String subRole, String ownerAgent,
                                           String allowedActions, String allowedModules) {
        if (!StringUtils.hasText(timestamp) || !StringUtils.hasText(signature)) return false;
        try {
            long ts = Long.parseLong(timestamp.trim());
            if (Math.abs(System.currentTimeMillis() - ts) > MAX_CLOCK_SKEW_MS) return false;

            String payload = String.join("|",
                    nullSafe(timestamp),
                    nullSafe(username),
                    nullSafe(subRole),
                    nullSafe(ownerAgent),
                    nullSafe(allowedActions),
                    nullSafe(allowedModules));
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(internalSecret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            String expected = Base64.getEncoder().encodeToString(mac.doFinal(payload.getBytes(StandardCharsets.UTF_8)));
            return MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), signature.getBytes(StandardCharsets.UTF_8));
        } catch (Exception e) {
            return false;
        }
    }

    private boolean hasAnyAction(String actionsCsv, String... required) {
        if (!StringUtils.hasText(actionsCsv)) return false;
        for (String token : actionsCsv.split(",")) {
            String clean = token.trim();
            for (String r : required) {
                if (clean.equals(r)) return true;
            }
        }
        return false;
    }

    private String nullSafe(String s) {
        return s != null ? s : "";
    }

    private Mono<Void> onError(ServerWebExchange exchange, HttpStatus status, String message) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(status);
        response.getHeaders().setContentType(MediaType.APPLICATION_JSON);

        String json = String.format("{\"timestamp\": %d, \"status\": %d, \"error\": \"%s\", \"message\": \"%s\"}",
                System.currentTimeMillis(), status.value(), status.getReasonPhrase(),
                message != null ? message.replace("\"", "'") : status.getReasonPhrase());

        DataBuffer buffer = response.bufferFactory().wrap(json.getBytes(StandardCharsets.UTF_8));
        return response.writeWith(Mono.just(buffer));
    }
}
