package com.ecomer.apigateway.security;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class RbacPolicyServiceTest {

    private RbacPolicyService policyService;

    @BeforeEach
    void setUp() {
        policyService = new RbacPolicyService();
        ReflectionTestUtils.setField(policyService, "defaultDeny", true);
        loadSnapshot(buildBaseSnapshot(1L, List.of("HOST_ROOMS"), List.of("ROOM_VIEW")));
    }

    private void loadSnapshot(RbacPolicyService.RbacSnapshotPayload payload) {
        RbacPolicyService.RbacSnapshot snap = RbacPolicyService.RbacSnapshot.fromPayload(payload);
        ReflectionTestUtils.setField(policyService, "currentSnapshot", snap);
    }

    private RbacPolicyService.RbacSnapshotPayload buildBaseSnapshot(
            long version, List<String> bookingStaffModules, List<String> bookingStaffActions) {
        List<RbacPolicyService.EndpointPayload> endpoints = List.of(
                ep("GET", "/stay-manager/properties", "PUBLIC", null, true),
                ep("GET", "/stay-manager/rooms", "ROOM_VIEW", "HOST_ROOMS", false),
                ep("POST", "/stay-manager/rooms", "ROOM_CREATE", "HOST_ROOMS", false),
                ep("PUT", "/stay-manager/rooms/*", "ROOM_EDIT", "HOST_ROOMS", false),
                ep("PUT", "/stay-manager/rooms/*/status", "ROOM_STATUS_CHANGE", "HOST_ROOMS", false),
                ep("DELETE", "/stay-manager/rooms/*", "ROOM_DELETE", "HOST_ROOMS", false),
                ep("PUT", "/stay-manager/customers/*", "CUSTOMER_EDIT", "HOST_CUSTOMERS", false),
                ep("PUT", "/stay-manager/customers/*/toggle-police", "CUSTOMER_POLICE", "HOST_CUSTOMERS", false),
                ep("GET", "/stay-manager/maintenance-tickets", "HOUSEKEEPING_VIEW", "HOST_HOUSEKEEPING", false),
                ep("POST", "/stay-manager/maintenance-tickets", "MAINTENANCE_CREATE", "HOST_HOUSEKEEPING", false),
                ep("PUT", "/stay-manager/maintenance-tickets/*/status", "MAINTENANCE_RESOLVE,HOUSEKEEPING_DONE", "HOST_HOUSEKEEPING", false),
                ep("GET", "/stay-manager/transactions", "FINANCE_VIEW", "HOST_LEDGER", false),
                ep("POST", "/stay-manager/transactions", "FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE", "HOST_LEDGER", false),
                ep("POST", "/stay-manager/bookings", "BOOKING_CREATE", "HOST_BOOKINGS", false),
                ep("DELETE", "/stay-manager/bookings/*", "BOOKING_CANCEL", "HOST_BOOKINGS", false),
                ep("GET", "/finance/admin/**", "PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,REPORT_FULL", null, false),
                ep("POST", "/finance/platform-settings", "SYSTEM_CONFIG_FULL,COMMISSION_FULL", null, false),
                ep("POST", "/permissions/endpoints", "SYSTEM_CONFIG_FULL", null, false),
                ep("GET", "/notifications/stream/*", "PUBLIC", null, true),
                ep("GET", "/notifications/**", "AUTHENTICATED", null, false)
        );

        List<RbacPolicyService.AgentRolePayload> agentRoles = List.of(
                new RbacPolicyService.AgentRolePayload(
                        "nhuan465", "AGENT_ADMIN", "ALL_PROPERTIES",
                        List.of("HOST_ROOMS", "HOST_BOOKINGS", "HOST_HOUSEKEEPING", "HOST_LEDGER", "HOST_CUSTOMERS"),
                        List.of("ROOM_VIEW", "ROOM_CREATE", "ROOM_EDIT", "ROOM_STATUS_CHANGE", "ROOM_DELETE",
                                "BOOKING_VIEW", "BOOKING_CREATE", "BOOKING_CANCEL", "HOUSEKEEPING_VIEW",
                                "MAINTENANCE_CREATE", "MAINTENANCE_RESOLVE", "FINANCE_VIEW", "FINANCE_RECEIPT_CREATE")
                ),
                new RbacPolicyService.AgentRolePayload(
                        "nhuan465", "BOOKING_STAFF", "ASSIGNED_PROPERTY",
                        bookingStaffModules, bookingStaffActions
                ),
                new RbacPolicyService.AgentRolePayload(
                        "nhuan465", "KY_THUAT_VIEN", "ASSIGNED_PROPERTY",
                        List.of("HOST_HOUSEKEEPING"),
                        List.of("HOUSEKEEPING_VIEW", "MAINTENANCE_CREATE", "MAINTENANCE_RESOLVE")
                )
        );

        List<RbacPolicyService.PlatformRolePayload> platformRoles = List.of(
                new RbacPolicyService.PlatformRolePayload("SUPER_ADMIN", "PLATFORM", "ALL", List.of("*")),
                new RbacPolicyService.PlatformRolePayload("FINANCE_ADMIN", "PLATFORM", "ALL",
                        List.of("PAYMENT_FULL", "COMMISSION_FULL", "SETTLEMENT_FULL", "FINANCE_VIEW")),
                new RbacPolicyService.PlatformRolePayload("USER", "CUSTOMER", "PERSONAL",
                        List.of("ROOM_VIEW", "BOOKING_CREATE", "CUSTOMER_CREATE"))
        );

        Map<String, String> actionModuleMap = Map.ofEntries(
                Map.entry("ROOM_VIEW", "HOST_ROOMS"),
                Map.entry("ROOM_CREATE", "HOST_ROOMS"),
                Map.entry("ROOM_EDIT", "HOST_ROOMS"),
                Map.entry("ROOM_STATUS_CHANGE", "HOST_ROOMS"),
                Map.entry("ROOM_DELETE", "HOST_ROOMS"),
                Map.entry("CUSTOMER_EDIT", "HOST_CUSTOMERS"),
                Map.entry("CUSTOMER_POLICE", "HOST_CUSTOMERS"),
                Map.entry("HOUSEKEEPING_VIEW", "HOST_HOUSEKEEPING"),
                Map.entry("MAINTENANCE_CREATE", "HOST_HOUSEKEEPING"),
                Map.entry("MAINTENANCE_RESOLVE", "HOST_HOUSEKEEPING"),
                Map.entry("HOUSEKEEPING_DONE", "HOST_HOUSEKEEPING"),
                Map.entry("FINANCE_VIEW", "HOST_LEDGER"),
                Map.entry("FINANCE_RECEIPT_CREATE", "HOST_LEDGER"),
                Map.entry("FINANCE_PAYMENT_CREATE", "HOST_LEDGER"),
                Map.entry("BOOKING_CREATE", "HOST_BOOKINGS"),
                Map.entry("BOOKING_CANCEL", "HOST_BOOKINGS")
        );

        return RbacPolicyService.RbacSnapshotPayload.builder()
                .version(version)
                .endpoints(endpoints)
                .agentRoles(agentRoles)
                .platformRoles(platformRoles)
                .actionModuleMap(actionModuleMap)
                .build();
    }

    private RbacPolicyService.EndpointPayload ep(String method, String pattern, String action, String mod, boolean pub) {
        return new RbacPolicyService.EndpointPayload(null, method, pattern, action, mod, "product-service", pub, "");
    }

    @Test
    void specificityMatching_beatsWildcardPrefix() {
        RbacPolicyService.EndpointRule roomStatus = policyService.matchEndpoint("PUT", "/stay-manager/rooms/42/status");
        assertNotNull(roomStatus);
        assertEquals("ROOM_STATUS_CHANGE", roomStatus.requiredAction);

        RbacPolicyService.EndpointRule roomEdit = policyService.matchEndpoint("PUT", "/stay-manager/rooms/42");
        assertNotNull(roomEdit);
        assertEquals("ROOM_EDIT", roomEdit.requiredAction);

        RbacPolicyService.EndpointRule police = policyService.matchEndpoint("PUT", "/stay-manager/customers/9/toggle-police");
        assertNotNull(police);
        assertEquals("CUSTOMER_POLICE", police.requiredAction);

        assertTrue(policyService.isPublicEndpoint("GET", "/notifications/stream/nhuan465"));
        assertFalse(policyService.isPublicEndpoint("GET", "/notifications/recipient/nhuan465"));
    }

    @Test
    void realtimeDbUpdate_appliesImmediatelyWithoutRelogin() {
        // User holds an OLD JWT with allowedActions="ROOM_VIEW"
        RbacPolicyService.UserIdentity staff = new RbacPolicyService.UserIdentity(
                "dkhanh02", "5", List.of("ROLE_MODERATOR"), "BOOKING_STAFF", "nhuan465", "ROOM_VIEW", "HOST_ROOMS");

        // Initially: only ROOM_VIEW allowed
        assertTrue(policyService.evaluateAccess(staff, "GET", "/stay-manager/rooms").allowed);
        assertFalse(policyService.evaluateAccess(staff, "POST", "/stay-manager/rooms").allowed);
        assertFalse(policyService.evaluateAccess(staff, "POST", "/stay-manager/maintenance-tickets").allowed);

        // Admin updates BOOKING_STAFF in DB to add HOST_HOUSEKEEPING + MAINTENANCE_CREATE
        loadSnapshot(buildBaseSnapshot(2L,
                List.of("HOST_ROOMS", "HOST_HOUSEKEEPING"),
                List.of("ROOM_VIEW", "MAINTENANCE_CREATE")));

        // With the EXACT SAME old JWT -> immediately allowed!
        assertTrue(policyService.evaluateAccess(staff, "POST", "/stay-manager/maintenance-tickets").allowed);

        // Admin turns OFF HOST_HOUSEKEEPING module while keeping action in list -> BR-05 blocks immediately!
        loadSnapshot(buildBaseSnapshot(3L,
                List.of("HOST_ROOMS"),
                List.of("ROOM_VIEW", "MAINTENANCE_CREATE")));
        assertFalse(policyService.evaluateAccess(staff, "POST", "/stay-manager/maintenance-tickets").allowed);
    }

    @Test
    void customDynamicRole_worksWithoutAnyCodeChanges() {
        RbacPolicyService.UserIdentity techStaff = new RbacPolicyService.UserIdentity(
                "tech01", "99", List.of("ROLE_MODERATOR"), "KY_THUAT_VIEN", "nhuan465", "", "");

        assertTrue(policyService.evaluateAccess(techStaff, "GET", "/stay-manager/maintenance-tickets").allowed);
        assertTrue(policyService.evaluateAccess(techStaff, "POST", "/stay-manager/maintenance-tickets").allowed);
        assertTrue(policyService.evaluateAccess(techStaff, "PUT", "/stay-manager/maintenance-tickets/7/status").allowed);
        assertFalse(policyService.evaluateAccess(techStaff, "GET", "/stay-manager/transactions").allowed);
        assertFalse(policyService.evaluateAccess(techStaff, "GET", "/stay-manager/rooms").allowed);
    }

    @Test
    void privilegeSeparation_agentAdminCannotAccessPlatformSuperAdminEndpoints() {
        RbacPolicyService.UserIdentity agentAdmin = new RbacPolicyService.UserIdentity(
                "nhuan465", "2", List.of("ROLE_MODERATOR"), "AGENT_ADMIN", "nhuan465", "", "");

        assertTrue(policyService.evaluateAccess(agentAdmin, "POST", "/stay-manager/rooms").allowed);
        assertTrue(policyService.evaluateAccess(agentAdmin, "DELETE", "/stay-manager/rooms/1").allowed);
        // Must NOT access platform super admin finance or RBAC endpoint config!
        assertFalse(policyService.evaluateAccess(agentAdmin, "GET", "/finance/admin/dashboard").allowed);
        assertFalse(policyService.evaluateAccess(agentAdmin, "POST", "/finance/platform-settings").allowed);
        assertFalse(policyService.evaluateAccess(agentAdmin, "POST", "/permissions/endpoints").allowed);

        RbacPolicyService.UserIdentity financeAdmin = new RbacPolicyService.UserIdentity(
                "finadmin", "3", List.of("ROLE_ADMIN"), "FINANCE_ADMIN", "finadmin", "", "");
        assertTrue(policyService.evaluateAccess(financeAdmin, "GET", "/finance/admin/dashboard").allowed);
        assertTrue(policyService.evaluateAccess(financeAdmin, "POST", "/finance/platform-settings").allowed);
        assertFalse(policyService.evaluateAccess(financeAdmin, "DELETE", "/stay-manager/rooms/1").allowed);

        RbacPolicyService.UserIdentity superAdmin = new RbacPolicyService.UserIdentity(
                "admin", "1", List.of("ROLE_ADMIN"), "SUPER_ADMIN", "admin", "*", "*");
        assertTrue(policyService.evaluateAccess(superAdmin, "POST", "/finance/platform-settings").allowed);
        assertTrue(policyService.evaluateAccess(superAdmin, "POST", "/permissions/endpoints").allowed);
        assertTrue(policyService.evaluateAccess(superAdmin, "GET", "/unregistered/admin-recovery").allowed);
    }

    @Test
    void defaultDeny_blocksUnregisteredEndpointsForNonSuperAdmin() {
        RbacPolicyService.UserIdentity customer = new RbacPolicyService.UserIdentity(
                "minh_nguyen", "10", List.of("ROLE_USER"), "USER", "minh_nguyen", "", "");

        assertTrue(policyService.evaluateAccess(customer, "GET", "/stay-manager/rooms").allowed);
        assertTrue(policyService.evaluateAccess(customer, "POST", "/stay-manager/bookings").allowed);
        assertFalse(policyService.evaluateAccess(customer, "DELETE", "/stay-manager/bookings/5").allowed);
        assertFalse(policyService.evaluateAccess(customer, "GET", "/stay-manager/unregistered-secret").allowed);
    }

    @Test
    void hmacSignature_isTamperProof() {
        String secret = "super-secret-test-key-32-chars-minimum";
        String ts = String.valueOf(System.currentTimeMillis());
        String sig = GatewaySignatureUtil.sign(secret, ts, "dkhanh02", "BOOKING_STAFF", "nhuan465", "ROOM_VIEW", "HOST_ROOMS");
        String sigTampered = GatewaySignatureUtil.sign(secret, ts, "dkhanh02", "SUPER_ADMIN", "nhuan465", "*", "*");

        assertTrue(GatewaySignatureUtil.constantTimeEquals(sig, sig));
        assertFalse(GatewaySignatureUtil.constantTimeEquals(sig, sigTampered));
    }
}
