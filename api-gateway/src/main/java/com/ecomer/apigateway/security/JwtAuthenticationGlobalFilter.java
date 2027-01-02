package com.ecomer.apigateway.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.core.io.buffer.DataBuffer;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.util.AntPathMatcher;
import org.springframework.util.StringUtils;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.*;

/**
 * Central API Gateway Authentication & 100% Real-Time DB-Driven RBAC GlobalFilter.
 *
 * Luồng xử lý:
 * 1. Strip toàn bộ header nội bộ chống spoofing (X-Username, X-Allowed-Actions, X-Gateway-*...)
 * 2. OPTIONS -> pass (CORS preflight)
 * 3. Infra public paths (/auth/**, /health, /actuator, /swagger-ui, /internal/rbac/**, GET media streaming) -> pass
 * 4. Check DB api_endpoint_permissions: nếu khớp is_public=true -> pass + ký X-Gateway-Public
 * 5. Verify JWT -> nếu thiếu/sai -> 401 Unauthorized
 * 6. Tra cứu LIVE quyền thực tế của user từ DB snapshot (agent_role_configs / platform_role_configs)
 *    + so khớp endpoint cụ thể nhất bằng AntPathMatcher specificity comparator
 *    + áp dụng BR-05 (module phải bật thì action thuộc module đó mới có hiệu lực)
 *    + Default-Deny cho endpoint chưa đăng ký (trừ SUPER_ADMIN)
 * 7. Nếu DENIED -> 403 Forbidden với thông báo rõ ràng
 * 8. Nếu ALLOWED -> gắn identity + live effective actions/modules + HMAC X-Gateway-Signature forward xuống downstream
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class JwtAuthenticationGlobalFilter implements GlobalFilter, Ordered {

    @Value("${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String jwtSecret;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    private final RbacPolicyService rbacPolicyService;
    private final TokenBlacklistService tokenBlacklistService;
    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    // Infrastructure routes (strictly scoped — never open wildcard /auth/**, /actuator/**, or /permissions/rbac-snapshot!)
    private static final List<String> INFRA_PUBLIC_ANY_METHOD = List.of(
            "/health", "/api/v1/health",
            "/api/v1/system/client-config",
            "/api/v1/internal/rbac/**"
    );

    // Public authentication POST endpoints ONLY (PUT /auth/google/config MUST require Admin RBAC!)
    private static final List<String> INFRA_PUBLIC_POST_ONLY = List.of(
            "/api/v1/auth/login", "/auth/login",
            "/api/v1/auth/register", "/auth/register",
            "/api/v1/auth/refresh", "/auth/refresh",
            "/api/v1/auth/google", "/auth/google",
            "/api/v1/auth/forgot-password", "/auth/forgot-password",
            "/api/v1/auth/reset-password", "/auth/reset-password",
            "/api/v1/auth/logout", "/auth/logout"
    );

    // Media, health, locations & public profile streaming — strictly GET ONLY (never allow unauthenticated POST/PUT!)
    private static final List<String> INFRA_PUBLIC_GET_ONLY = List.of(
            "/actuator/health", "/actuator/health/**",
            "/api/v1/auth/google/config", "/auth/google/config",
            "/api/v1/locations/**", "/locations/**",
            "/api/v1/media/images/**", "/media/images/**",
            "/api/v1/media/thumbnails/**", "/media/thumbnails/**",
            "/api/v1/media/stream/**", "/media/stream/**",
            "/api/v1/media/videos/**", "/media/videos/**",
            "/api/v1/media/avatars/**", "/media/avatars/**",
            "/api/v1/users/public/**", "/users/public/**"
    );

    private static final List<String> SPOOFABLE_HEADERS = List.of(
            "X-Gateway-Public",
            "X-Gateway-Timestamp",
            "X-Gateway-Signature",
            "X-Internal-Secret",
            "X-Username",
            "X-User-Id",
            "X-User-Role",
            "X-User-Roles",
            "X-Sub-Role",
            "X-SubRole",
            "X-Owner-Agent",
            "X-Parent-Agent-Id",
            "X-Allowed-Actions",
            "X-Allowed-Modules",
            "X-Data-Scope"
    );

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest rawRequest = exchange.getRequest();
        String path = rawRequest.getURI().getPath();
        HttpMethod method = rawRequest.getMethod();
        String methodName = method != null ? method.name().toUpperCase() : "GET";

        // 1. CORS preflight
        if (HttpMethod.OPTIONS.equals(method)) {
            return chain.filter(exchange);
        }

        // Strip any client-supplied internal trust headers to prevent spoofing
        ServerHttpRequest sanitized = stripSpoofableHeaders(rawRequest);

        // 2. Infrastructure public paths
        if (isInfraPublic(methodName, path)) {
            ServerHttpRequest pubReq = attachPublicTrustHeaders(sanitized);
            return chain.filter(exchange.mutate().request(pubReq).build());
        }

        // 3. DB-configured public endpoints (api_endpoint_permissions.is_public = true)
        String normalizedPath = rbacPolicyService.normalizePath(path);
        if (rbacPolicyService.isPublicEndpoint(methodName, normalizedPath)) {
            ServerHttpRequest pubReq = attachPublicTrustHeaders(sanitized);
            return chain.filter(exchange.mutate().request(pubReq).build());
        }

        // 4. Verify JWT token
        String authHeader = sanitized.getHeaders().getFirst(HttpHeaders.AUTHORIZATION);
        if (!StringUtils.hasText(authHeader) || !authHeader.startsWith("Bearer ")) {
            log.warn("[RBAC] Blocked unauthenticated request: {} {}", methodName, path);
            return onError(exchange, HttpStatus.UNAUTHORIZED, "Yêu cầu đăng nhập để truy cập tài nguyên này");
        }

        String token = authHeader.substring(7).trim();
        Claims claims;
        try {
            claims = Jwts.parser()
                    .verifyWith(getSigningKey())
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();
        } catch (Exception e) {
            log.warn("[RBAC] Invalid JWT for {} {}: {}", methodName, path, e.getMessage());
            return onError(exchange, HttpStatus.UNAUTHORIZED, "Token không hợp lệ hoặc đã hết hạn");
        }

        // 5. Extract identity from JWT & check live revocation blacklist (logout / password change / account lock)
        String username = claims.getSubject();
        if (tokenBlacklistService.isRevoked(token, username, claims.getIssuedAt())) {
            log.warn("[RBAC] Blocked revoked JWT for user={} path={} {}", username, methodName, path);
            return onError(exchange, HttpStatus.UNAUTHORIZED, "Phiên đăng nhập đã bị thu hồi hoặc đã đăng xuất. Vui lòng đăng nhập lại.");
        }
        String userId = claims.get("userId") != null ? claims.get("userId").toString() : "";
        String parentAgentId = claims.get("parentAgentId") != null ? claims.get("parentAgentId").toString() : "";
        List<String> rolesList = extractRolesList(claims.get("roles"));
        String subRole = claims.get("subRole") != null ? claims.get("subRole").toString().trim() : "";
        String ownerAgent = claims.get("ownerAgent") != null ? claims.get("ownerAgent").toString().trim() : username;
        String jwtAllowedActions = claims.get("allowedActions", String.class);
        String jwtAllowedModules = claims.get("allowedModules", String.class);

        RbacPolicyService.UserIdentity identity = new RbacPolicyService.UserIdentity(
                username, userId, rolesList, subRole, ownerAgent, jwtAllowedActions, jwtAllowedModules
        );

        // 6. Evaluate LIVE DB-driven RBAC decision
        RbacPolicyService.AccessDecision decision = rbacPolicyService.evaluateAccess(identity, methodName, normalizedPath);

        if (!decision.allowed) {
            log.warn("[RBAC] DENIED: user={} ownerAgent={} subRole={} needed=[{}] liveActions=[{}] path={} {}",
                    username, ownerAgent, identity.effectiveRoleCode(), decision.matchedAction,
                    decision.policy.actionsCsv(), methodName, path);
            return onError(exchange, HttpStatus.FORBIDDEN, decision.denyMessage);
        }

        // 7. Forward request with HMAC-signed live RBAC headers
        String liveActions = decision.policy.actionsCsv();
        String liveModules = decision.policy.modulesCsv();
        String dataScope = decision.policy.dataScope;
        String effectiveSubRole = identity.effectiveRoleCode();
        String rolesStr = String.join(",", rolesList);
        String timestamp = String.valueOf(System.currentTimeMillis());
        String signature = GatewaySignatureUtil.sign(
                internalSecret, timestamp, username, effectiveSubRole, ownerAgent, liveActions, liveModules);

        ServerHttpRequest mutated = sanitized.mutate()
                .header("X-Username", username != null ? username : "")
                .header("X-User-Id", userId)
                .header("X-Parent-Agent-Id", parentAgentId)
                .header("X-User-Roles", rolesStr)
                .header("X-Sub-Role", effectiveSubRole)
                .header("X-SubRole", effectiveSubRole)
                .header("X-Owner-Agent", ownerAgent != null ? ownerAgent : "")
                .header("X-Allowed-Actions", liveActions)
                .header("X-Allowed-Modules", liveModules)
                .header("X-Data-Scope", dataScope)
                .header("X-Gateway-Timestamp", timestamp)
                .header("X-Gateway-Signature", signature)
                .build();

        return chain.filter(exchange.mutate().request(mutated).build());
    }

    private ServerHttpRequest stripSpoofableHeaders(ServerHttpRequest request) {
        return request.mutate().headers(httpHeaders -> {
            for (String h : SPOOFABLE_HEADERS) {
                httpHeaders.remove(h);
            }
        }).build();
    }

    private ServerHttpRequest attachPublicTrustHeaders(ServerHttpRequest request) {
        String timestamp = String.valueOf(System.currentTimeMillis());
        String signature = GatewaySignatureUtil.sign(
                internalSecret, timestamp, "PUBLIC", "PUBLIC", "PUBLIC", "PUBLIC", "PUBLIC");
        return request.mutate()
                .header("X-Gateway-Public", "true")
                .header("X-Gateway-Timestamp", timestamp)
                .header("X-Gateway-Signature", signature)
                .build();
    }

    private boolean isInfraPublic(String method, String path) {
        for (String pattern : INFRA_PUBLIC_ANY_METHOD) {
            if (pathMatcher.match(pattern, path)) {
                return true;
            }
        }
        if ("POST".equalsIgnoreCase(method)) {
            for (String pattern : INFRA_PUBLIC_POST_ONLY) {
                if (pathMatcher.match(pattern, path)) {
                    return true;
                }
            }
        }
        if ("GET".equalsIgnoreCase(method)) {
            for (String pattern : INFRA_PUBLIC_GET_ONLY) {
                if (pathMatcher.match(pattern, path)) {
                    return true;
                }
            }
        }
        return false;
    }

    @SuppressWarnings("unchecked")
    private List<String> extractRolesList(Object rolesObj) {
        if (rolesObj instanceof Collection<?> col) {
            List<String> list = new ArrayList<>();
            for (Object item : col) {
                if (item != null) list.add(item.toString());
            }
            return list;
        }
        if (rolesObj instanceof String s && StringUtils.hasText(s)) {
            return Arrays.stream(s.replace("[", "").replace("]", "").split(","))
                    .map(String::trim)
                    .filter(StringUtils::hasText)
                    .toList();
        }
        return Collections.emptyList();
    }

    private SecretKey getSigningKey() {
        return Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));
    }

    private Mono<Void> onError(ServerWebExchange exchange, HttpStatus status, String message) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(status);
        response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
        String safeMessage = message != null ? message.replace("\"", "'") : status.getReasonPhrase();
        String json = String.format(
                "{\"timestamp\":%d,\"status\":%d,\"error\":\"%s\",\"message\":\"%s\"}",
                System.currentTimeMillis(), status.value(), status.getReasonPhrase(), safeMessage);
        DataBuffer buffer = response.bufferFactory().wrap(json.getBytes(StandardCharsets.UTF_8));
        return response.writeWith(Mono.just(buffer));
    }

    @Override
    public int getOrder() {
        return -100;
    }
}
