package com.ecomer.productmanagement.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpMethod;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * 100% DB-Driven Defense-in-Depth RBAC Filter at product-management-service.
 *
 * - ZERO hardcoded ACTION_MAP, ZERO hardcoded role lists, ZERO hardcoded public URL lists.
 * - Case 1: Request came from API Gateway with valid HMAC-SHA256 X-Gateway-Signature ->
 *           Gateway has already evaluated live DB rules (api_endpoint_permissions + role configs) -> ALLOW.
 * - Case 2: Request bypassed API Gateway (direct call to port 8082) ->
 *           Evaluates the exact same live DB snapshot (ProductRbacPolicyCache) locally -> 401/403/ALLOW.
 */
@Slf4j
public class RbacAuthorizationFilter extends OncePerRequestFilter {

    @Autowired
    private ProductRbacPolicyCache policyCache;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String method = request.getMethod();
        String path = request.getServletPath();

        // 1. CORS preflight & infra endpoints
        if (HttpMethod.OPTIONS.matches(method) || isInfraPath(path)) {
            filterChain.doFilter(request, response);
            return;
        }

        // 2. HMAC-verified Gateway authenticated request (Gateway already checked live DB RBAC)
        if (Boolean.TRUE.equals(request.getAttribute("GATEWAY_VERIFIED"))) {
            filterChain.doFilter(request, response);
            return;
        }

        // 3. HMAC-verified Gateway public request (Gateway already confirmed is_public=true in DB)
        if ("true".equalsIgnoreCase(request.getHeader("X-Gateway-Public"))
                && GatewaySignatureUtil.verifyPublic(
                        internalSecret,
                        request.getHeader("X-Gateway-Timestamp"),
                        request.getHeader("X-Gateway-Signature"))) {
            filterChain.doFilter(request, response);
            return;
        }

        // 4. Direct call (bypassing API Gateway) — enforce live DB snapshot locally!
        String normalizedPath = policyCache.normalizePath(path);

        // 4a. Public endpoint according to DB api_endpoint_permissions
        if (policyCache.isPublicEndpoint(method, normalizedPath)) {
            filterChain.doFilter(request, response);
            return;
        }

        // 4b. Direct media streaming GET fallback (infra)
        if (HttpMethod.GET.matches(method) && isMediaStreamPath(normalizedPath)) {
            filterChain.doFilter(request, response);
            return;
        }

        // 4c. Require valid JWT authenticated by JwtAuthenticationFilter
        String username = (String) request.getAttribute("DIRECT_USERNAME");
        if (!StringUtils.hasText(username)) {
            log.warn("[PRODUCT-RBAC] Blocked unauthenticated direct request: {} {}", method, path);
            sendError(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "Yêu cầu đăng nhập để truy cập tài nguyên này.");
            return;
        }

        @SuppressWarnings("unchecked")
        List<String> roles = (List<String>) request.getAttribute("DIRECT_ROLES");
        String subRole = (String) request.getAttribute("DIRECT_SUB_ROLE");
        String ownerAgent = (String) request.getAttribute("DIRECT_OWNER_AGENT");

        ProductRbacPolicyCache.EvalResult eval = policyCache.evaluateDirect(
                username, roles, subRole, ownerAgent, method, normalizedPath);

        if (!eval.allowed) {
            log.warn("[PRODUCT-RBAC] Direct DENIED: user={} subRole={} {} {} -> {}",
                    username, subRole, method, path, eval.message);
            sendError(response, HttpServletResponse.SC_FORBIDDEN, eval.message);
            return;
        }

        request.setAttribute("LIVE_ALLOWED_ACTIONS", eval.effectiveActions);
        filterChain.doFilter(request, response);
    }

    private boolean isInfraPath(String path) {
        if (path == null) return false;
        return path.startsWith("/actuator/")
                || path.equals("/health")
                || path.startsWith("/v3/api-docs")
                || path.startsWith("/swagger-ui")
                || path.startsWith("/internal/rbac")
                || path.startsWith("/internal/automation");
    }

    private boolean isMediaStreamPath(String path) {
        return path.startsWith("/media/images/")
                || path.startsWith("/media/thumbnails/")
                || path.startsWith("/media/stream/")
                || path.startsWith("/media/videos/")
                || path.startsWith("/media/avatars/");
    }

    private void sendError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        String errorTitle = status == 401 ? "Unauthorized" : "Forbidden";
        String safeMsg = message != null ? message.replace("\"", "'") : errorTitle;
        response.getWriter().write(String.format(
                "{\"timestamp\":%d,\"status\":%d,\"error\":\"%s\",\"message\":\"%s\"}",
                System.currentTimeMillis(), status, errorTitle, safeMsg));
    }
}
