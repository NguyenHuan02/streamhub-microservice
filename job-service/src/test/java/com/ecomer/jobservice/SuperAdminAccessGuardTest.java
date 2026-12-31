package com.ecomer.jobservice;

import com.ecomer.jobservice.exception.ForbiddenException;
import com.ecomer.jobservice.security.GatewaySignatureUtil;
import com.ecomer.jobservice.security.SuperAdminAccessGuard;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.test.util.ReflectionTestUtils;

import static org.junit.jupiter.api.Assertions.*;

class SuperAdminAccessGuardTest {

    private static final String SECRET = "test-secret-key-at-least-32-characters-long";

    private SuperAdminAccessGuard createGuard() {
        SuperAdminAccessGuard guard = new SuperAdminAccessGuard();
        ReflectionTestUtils.setField(guard, "internalSecret", SECRET);
        return guard;
    }

    private MockHttpServletRequest signedRequest(String username, String subRole, String roles, String actions) {
        MockHttpServletRequest req = new MockHttpServletRequest("POST", "/api/v1/jobs/system/stop");
        String ts = String.valueOf(System.currentTimeMillis());
        String sig = GatewaySignatureUtil.sign(SECRET, ts, username, subRole, username, actions, "*");
        req.addHeader("X-Gateway-Timestamp", ts);
        req.addHeader("X-Gateway-Signature", sig);
        req.addHeader("X-Username", username);
        req.addHeader("X-Sub-Role", subRole);
        req.addHeader("X-Owner-Agent", username);
        req.addHeader("X-User-Roles", roles);
        req.addHeader("X-Allowed-Actions", actions);
        req.addHeader("X-Allowed-Modules", "*");
        return req;
    }

    @Test
    void allowsValidSignedSuperAdmin() {
        SuperAdminAccessGuard guard = createGuard();
        MockHttpServletRequest req = signedRequest("admin", "SUPER_ADMIN", "ROLE_ADMIN", "*");
        assertEquals("admin", guard.requireSuperAdmin(req));
    }

    @Test
    void rejectsRestrictedFinanceAdmin() {
        SuperAdminAccessGuard guard = createGuard();
        MockHttpServletRequest req = signedRequest("fin_admin", "FINANCE_ADMIN", "ROLE_ADMIN", "PAYMENT_FULL");
        assertThrows(ForbiddenException.class, () -> guard.requireSuperAdmin(req));
    }

    @Test
    void rejectsAgentAdmin() {
        SuperAdminAccessGuard guard = createGuard();
        MockHttpServletRequest req = signedRequest("host01", "AGENT_ADMIN", "ROLE_AGENT", "ROOM_VIEW");
        assertThrows(ForbiddenException.class, () -> guard.requireSuperAdmin(req));
    }

    @Test
    void rejectsUnsignedDirectSpoof() {
        SuperAdminAccessGuard guard = createGuard();
        MockHttpServletRequest req = new MockHttpServletRequest("POST", "/api/v1/jobs/system/stop");
        req.addHeader("X-Username", "admin");
        req.addHeader("X-Sub-Role", "SUPER_ADMIN");
        req.addHeader("X-User-Roles", "ROLE_ADMIN");
        req.addHeader("X-Allowed-Actions", "*");
        assertThrows(ForbiddenException.class, () -> guard.requireSuperAdmin(req));
    }
}
