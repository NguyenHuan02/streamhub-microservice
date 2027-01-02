package com.ecomer.finderservice.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.Base64;

/**
 * Defense-in-depth Zero-Trust filter for finder-service (:8086).
 * Blocks unauthenticated or non-Admin direct access to filesystem endpoints (/finder/**),
 * requiring either an HMAC-SHA256 signed request from API Gateway (with ADMIN + SYSTEM_CONFIG_FULL/AUDIT_LOG_FULL)
 * or a matching X-Internal-Secret for internal backend calls.
 */
@Slf4j
@Component
public class FinderGatewayAuthFilter extends OncePerRequestFilter {

    private static final long MAX_CLOCK_SKEW_MS = 5 * 60 * 1000L;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String path = request.getRequestURI();
        if (HttpMethod.OPTIONS.matches(request.getMethod())
                || path.endsWith("/actuator/health")
                || path.contains("/actuator/health/")) {
            filterChain.doFilter(request, response);
            return;
        }

        // 1. Internal service-to-service secret
        String providedSecret = request.getHeader("X-Internal-Secret");
        if (StringUtils.hasText(providedSecret) && MessageDigest.isEqual(
                internalSecret.getBytes(StandardCharsets.UTF_8),
                providedSecret.getBytes(StandardCharsets.UTF_8))) {
            filterChain.doFilter(request, response);
            return;
        }

        // 2. Verify HMAC-SHA256 Gateway signature + Platform Admin privilege
        String gwTs = request.getHeader("X-Gateway-Timestamp");
        String gwSig = request.getHeader("X-Gateway-Signature");
        String gwUser = request.getHeader("X-Username");
        String gwSubRole = request.getHeader("X-Sub-Role");
        if (!StringUtils.hasText(gwSubRole)) {
            gwSubRole = request.getHeader("X-SubRole");
        }
        String gwOwner = request.getHeader("X-Owner-Agent");
        String gwActions = request.getHeader("X-Allowed-Actions");
        String gwModules = request.getHeader("X-Allowed-Modules");
        String gwRoles = request.getHeader("X-User-Roles");

        if (!StringUtils.hasText(gwUser) || !verifyGatewaySignature(
                gwTs, gwSig, gwUser, gwSubRole, gwOwner, gwActions, gwModules)) {
            log.warn("[FINDER-SEC] Blocked unverified or direct access: {} {}", request.getMethod(), path);
            writeError(response, HttpServletResponse.SC_FORBIDDEN,
                    "Truy cập Finder bị từ chối: Yêu cầu xác thực qua API Gateway.");
            return;
        }

        boolean isAdmin = hasAnyToken(gwRoles, "ADMIN", "ROLE_ADMIN", "SUPER_ADMIN", "ROLE_SUPER_ADMIN");
        boolean hasFinderPerm = hasAnyToken(gwActions, "*", "SYSTEM_CONFIG_FULL", "AUDIT_LOG_FULL");
        if (!isAdmin || !hasFinderPerm) {
            log.warn("[FINDER-SEC] Blocked non-Admin user={} roles={} on {} {}",
                    gwUser, gwRoles, request.getMethod(), path);
            writeError(response, HttpServletResponse.SC_FORBIDDEN,
                    "Chỉ Quản trị viên hệ thống có quyền truy cập Kho Tài liệu & Báo cáo Finder.");
            return;
        }

        filterChain.doFilter(request, response);
    }

    private boolean verifyGatewaySignature(String timestamp, String signature, String username,
                                           String subRole, String ownerAgent,
                                           String allowedActions, String allowedModules) {
        if (!StringUtils.hasText(timestamp) || !StringUtils.hasText(signature)) return false;
        try {
            long ts = Long.parseLong(timestamp.trim());
            if (Math.abs(System.currentTimeMillis() - ts) > MAX_CLOCK_SKEW_MS) return false;
            String payload = String.join("|",
                    ns(timestamp), ns(username), ns(subRole), ns(ownerAgent), ns(allowedActions), ns(allowedModules));
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(internalSecret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            String expected = Base64.getEncoder().encodeToString(mac.doFinal(payload.getBytes(StandardCharsets.UTF_8)));
            return MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), signature.getBytes(StandardCharsets.UTF_8));
        } catch (Exception e) {
            return false;
        }
    }

    private boolean hasAnyToken(String csv, String... targets) {
        if (!StringUtils.hasText(csv)) return false;
        return Arrays.stream(csv.split(","))
                .map(s -> s.trim().toUpperCase())
                .anyMatch(t -> Arrays.stream(targets).anyMatch(r -> r.equalsIgnoreCase(t)));
    }

    private String ns(String s) {
        return s != null ? s : "";
    }

    private void writeError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.getWriter().write(String.format(
                "{\"timestamp\":%d,\"status\":%d,\"error\":\"Forbidden\",\"message\":\"%s\"}",
                System.currentTimeMillis(), status, message.replace("\"", "'")));
    }
}
