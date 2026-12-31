package com.ecomer.productmanagement.security;

import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class ProductRbacSecurityTest {

    @Test
    void gatewaySignature_verifiesValidAndRejectsTamperedOrExpired() {
        String secret = "test-secret-key-at-least-32-characters-long";
        String nowTs = String.valueOf(System.currentTimeMillis());
        String sig = GatewaySignatureUtil.sign(secret, nowTs, "dkhanh02", "BOOKING_STAFF", "nhuan465", "ROOM_VIEW", "HOST_ROOMS");

        assertTrue(GatewaySignatureUtil.verify(secret, nowTs, sig, "dkhanh02", "BOOKING_STAFF", "nhuan465", "ROOM_VIEW", "HOST_ROOMS"));
        assertFalse(GatewaySignatureUtil.verify(secret, nowTs, sig, "admin", "SUPER_ADMIN", "admin", "*", "*"));

        String expiredTs = String.valueOf(System.currentTimeMillis() - 10 * 60 * 1000L);
        String expiredSig = GatewaySignatureUtil.sign(secret, expiredTs, "dkhanh02", "BOOKING_STAFF", "nhuan465", "ROOM_VIEW", "HOST_ROOMS");
        assertFalse(GatewaySignatureUtil.verify(secret, expiredTs, expiredSig, "dkhanh02", "BOOKING_STAFF", "nhuan465", "ROOM_VIEW", "HOST_ROOMS"));
    }

    @Test
    void directAccessEvaluation_enforcesDbSnapshotStrictly() {
        ProductRbacPolicyCache cache = new ProductRbacPolicyCache();
        ReflectionTestUtils.setField(cache, "defaultDeny", true);

        ProductRbacPolicyCache.SnapshotPayload payload = new ProductRbacPolicyCache.SnapshotPayload();
        payload.setVersion(1L);

        ProductRbacPolicyCache.EndpointPayload getRooms = new ProductRbacPolicyCache.EndpointPayload();
        getRooms.setHttpMethod("GET");
        getRooms.setUrlPattern("/stay-manager/rooms");
        getRooms.setRequiredAction("ROOM_VIEW");
        getRooms.setRequiredModule("HOST_ROOMS");
        getRooms.setIsPublic(false);

        ProductRbacPolicyCache.EndpointPayload postMaint = new ProductRbacPolicyCache.EndpointPayload();
        postMaint.setHttpMethod("POST");
        postMaint.setUrlPattern("/stay-manager/maintenance-tickets");
        postMaint.setRequiredAction("MAINTENANCE_CREATE");
        postMaint.setRequiredModule("HOST_HOUSEKEEPING");
        postMaint.setIsPublic(false);

        payload.setEndpoints(List.of(getRooms, postMaint));

        ProductRbacPolicyCache.AgentRolePayload staffRole = new ProductRbacPolicyCache.AgentRolePayload();
        staffRole.setAgentUsername("nhuan465");
        staffRole.setRoleCode("BOOKING_STAFF");
        staffRole.setAllowedModules(List.of("HOST_ROOMS"));
        staffRole.setAllowedActions(List.of("ROOM_VIEW"));
        payload.setAgentRoles(List.of(staffRole));
        payload.setPlatformRoles(List.of());
        payload.setActionModuleMap(Map.of("ROOM_VIEW", "HOST_ROOMS", "MAINTENANCE_CREATE", "HOST_HOUSEKEEPING"));

        ReflectionTestUtils.setField(cache, "snapshot", ProductRbacPolicyCache.Snapshot.fromPayload(payload));

        assertTrue(cache.evaluateDirect("dkhanh02", List.of("ROLE_MODERATOR"), "BOOKING_STAFF", "nhuan465", "GET", "/stay-manager/rooms").allowed);
        assertFalse(cache.evaluateDirect("dkhanh02", List.of("ROLE_MODERATOR"), "BOOKING_STAFF", "nhuan465", "POST", "/stay-manager/maintenance-tickets").allowed);
    }
}
