package com.ecomer.productmanagement.security;

import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Map;

/**
 * Multi-Tenant Ownership Guard for product-management-service (:8082).
 * Prevents cross-Host IDOR where Host A attempts to modify or read Host B's properties,
 * room types, rooms, bookings, or portal bundle data.
 * Platform Admins (ROLE_ADMIN / SUPER_ADMIN / *) retain full platform oversight.
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class PropertyOwnershipGuard {

    private final JdbcTemplate jdbcTemplate;

    public boolean isPlatformAdmin(HttpServletRequest request) {
        String roles = attr(request, "VERIFIED_ROLES");
        if (containsAdminRole(roles)) return true;
        String actions = attr(request, "LIVE_ALLOWED_ACTIONS");
        if ("*".equals(actions)) return true;
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.isAuthenticated()) {
            return auth.getAuthorities().stream().anyMatch(a ->
                    "ROLE_ADMIN".equals(a.getAuthority())
                            || "ROLE_SUPER_ADMIN".equals(a.getAuthority())
                            || "*".equals(a.getAuthority()));
        }
        return false;
    }

    public Long resolveEffectiveAgentId(HttpServletRequest request) {
        Long parentId = parseLongSafe(attr(request, "VERIFIED_PARENT_AGENT_ID"));
        if (parentId != null) return parentId;
        return parseLongSafe(attr(request, "VERIFIED_USER_ID"));
    }

    public String resolveUsername(HttpServletRequest request) {
        String u = attr(request, "VERIFIED_USERNAME");
        if (StringUtils.hasText(u)) return u;
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        return auth != null ? auth.getName() : "";
    }

    public void requireAgentScope(HttpServletRequest request, Long targetAgentId) {
        if (targetAgentId == null || isPlatformAdmin(request)) return;
        Long callerAgentId = resolveEffectiveAgentId(request);
        if (callerAgentId != null && !callerAgentId.equals(targetAgentId)) {
            log.warn("[PMS-IDOR] Blocked cross-agent access: callerAgentId={} targetAgentId={} user={}",
                    callerAgentId, targetAgentId, resolveUsername(request));
            throw new AccessDeniedException("Bạn không có quyền truy cập dữ liệu của cơ sở lưu trú khác.");
        }
    }

    public void requirePropertyOwnership(HttpServletRequest request, Long propertyId) {
        if (propertyId == null || isPlatformAdmin(request)) return;
        Long callerAgentId = resolveEffectiveAgentId(request);
        if (callerAgentId == null) return; // direct JWT fallback without userId header
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT agent_id FROM properties WHERE id = ?", propertyId);
        if (rows.isEmpty()) return;
        Object ownerObj = rows.get(0).get("agent_id");
        Long ownerAgentId = ownerObj instanceof Number n ? n.longValue() : parseLongSafe(String.valueOf(ownerObj));
        if (ownerAgentId != null && !callerAgentId.equals(ownerAgentId)) {
            log.warn("[PMS-IDOR] Blocked cross-property mutation: callerAgentId={} propertyId={} ownerAgentId={}",
                    callerAgentId, propertyId, ownerAgentId);
            throw new AccessDeniedException("Bạn không có quyền chỉnh sửa tài nguyên của khách sạn khác.");
        }
    }

    public void requireRoomTypeOwnership(HttpServletRequest request, Long roomTypeId) {
        if (roomTypeId == null || isPlatformAdmin(request)) return;
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT property_id FROM room_types WHERE id = ?", roomTypeId);
        if (!rows.isEmpty() && rows.get(0).get("property_id") instanceof Number n) {
            requirePropertyOwnership(request, n.longValue());
        }
    }

    public void requireRoomOwnership(HttpServletRequest request, Long roomId) {
        if (roomId == null || isPlatformAdmin(request)) return;
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT property_id FROM rooms WHERE id = ?", roomId);
        if (!rows.isEmpty() && rows.get(0).get("property_id") instanceof Number n) {
            requirePropertyOwnership(request, n.longValue());
        }
    }

    public void requireBookingAccess(HttpServletRequest request, Long bookingId) {
        if (bookingId == null || isPlatformAdmin(request)) return;
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT property_id, created_by_user FROM bookings WHERE id = ?", bookingId);
        if (rows.isEmpty()) return;
        Map<String, Object> row = rows.get(0);
        String createdBy = row.get("created_by_user") != null ? row.get("created_by_user").toString() : "";
        String callerUser = resolveUsername(request);
        if (StringUtils.hasText(createdBy) && createdBy.equalsIgnoreCase(callerUser)) {
            return; // Customer accessing their own booking
        }
        if (row.get("property_id") instanceof Number n) {
            requirePropertyOwnership(request, n.longValue());
        }
    }

    private boolean containsAdminRole(String rolesCsv) {
        if (!StringUtils.hasText(rolesCsv)) return false;
        for (String r : rolesCsv.split(",")) {
            String clean = r.trim().toUpperCase();
            if ("ADMIN".equals(clean) || "ROLE_ADMIN".equals(clean)
                    || "SUPER_ADMIN".equals(clean) || "ROLE_SUPER_ADMIN".equals(clean)) {
                return true;
            }
        }
        return false;
    }

    private String attr(HttpServletRequest request, String name) {
        Object v = request.getAttribute(name);
        return v != null ? v.toString().trim() : "";
    }

    private Long parseLongSafe(String s) {
        if (!StringUtils.hasText(s)) return null;
        try {
            return Long.parseLong(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
