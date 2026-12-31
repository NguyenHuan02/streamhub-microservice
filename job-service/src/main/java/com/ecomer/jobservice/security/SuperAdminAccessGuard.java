package com.ecomer.jobservice.security;

import com.ecomer.jobservice.exception.ForbiddenException;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.util.Arrays;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Defense-in-depth SUPER_ADMIN guard for job-service control endpoints.
 * Validates the HMAC-SHA256 signature attached by API Gateway and enforces
 * that only the highest platform role (SUPER_ADMIN) can start/stop the engine
 * or modify runtime RAM/CPU/thread quotas.
 */
@Slf4j
@Component
public class SuperAdminAccessGuard {

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String internalSecret;

    public String requireSuperAdmin(HttpServletRequest request) {
        String timestamp = request.getHeader("X-Gateway-Timestamp");
        String signature = request.getHeader("X-Gateway-Signature");
        String username = request.getHeader("X-Username");
        String subRole = request.getHeader("X-Sub-Role");
        if (!StringUtils.hasText(subRole)) {
            subRole = request.getHeader("X-SubRole");
        }
        String ownerAgent = request.getHeader("X-Owner-Agent");
        String allowedActions = request.getHeader("X-Allowed-Actions");
        String allowedModules = request.getHeader("X-Allowed-Modules");
        String userRoles = request.getHeader("X-User-Roles");

        boolean validSignature = GatewaySignatureUtil.verify(
                internalSecret, timestamp, signature,
                username, subRole, ownerAgent, allowedActions, allowedModules
        );

        if (!validSignature) {
            log.warn("[JOB-RBAC] Blocked unverified or direct access attempt to {} {}",
                    request.getMethod(), request.getRequestURI());
            throw new ForbiddenException("Truy cập bị từ chối: Yêu cầu phải đi qua API Gateway và được xác thực bởi Super Admin.");
        }

        if (!isSuperAdmin(subRole, userRoles, allowedActions)) {
            log.warn("[JOB-RBAC] Blocked non-SUPER_ADMIN user={} subRole={} roles={} from {} {}",
                    username, subRole, userRoles, request.getMethod(), request.getRequestURI());
            throw new ForbiddenException("Quyền hạn bị từ chối: Chỉ tài khoản SUPER_ADMIN (quyền cao nhất) mới được phép điều khiển và cấu hình tài nguyên Job Service.");
        }

        return StringUtils.hasText(username) ? username.trim() : "SUPER_ADMIN";
    }

    private boolean isSuperAdmin(String subRole, String userRolesCsv, String allowedActionsCsv) {
        String normalizedSub = normalizeRole(subRole);
        if ("SUPER_ADMIN".equals(normalizedSub)) {
            return true;
        }
        // Reject restricted platform sub-roles like FINANCE_ADMIN, CONTENT_ADMIN, etc.
        if (StringUtils.hasText(normalizedSub) && !"ADMIN".equals(normalizedSub)) {
            return false;
        }
        Set<String> roles = splitRoles(userRolesCsv);
        boolean hasAdminRole = roles.contains("ADMIN") || roles.contains("SUPER_ADMIN");
        boolean hasWildcardAction = StringUtils.hasText(allowedActionsCsv)
                && Arrays.stream(allowedActionsCsv.split(",")).map(String::trim).anyMatch("*"::equals);
        return hasAdminRole && hasWildcardAction;
    }

    private Set<String> splitRoles(String csv) {
        if (!StringUtils.hasText(csv)) return Set.of();
        return Arrays.stream(csv.split(","))
                .map(this::normalizeRole)
                .filter(StringUtils::hasText)
                .collect(Collectors.toSet());
    }

    private String normalizeRole(String role) {
        if (!StringUtils.hasText(role)) return "";
        String clean = role.trim().toUpperCase();
        return clean.startsWith("ROLE_") ? clean.substring(5) : clean;
    }
}
