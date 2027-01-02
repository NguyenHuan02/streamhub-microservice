package com.ecomer.apigateway.security;

import org.junit.jupiter.api.Test;

import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;

class TokenBlacklistAndRateLimitTest {

    @Test
    void singleTokenRevocationBlocksOnlyRevokedToken() {
        TokenBlacklistService service = new TokenBlacklistService();
        String tokenA = "eyJhbGciOiJIUzUxMiJ9.payloadA.sigA";
        String tokenB = "eyJhbGciOiJIUzUxMiJ9.payloadB.sigB";

        service.revokeToken(tokenA, System.currentTimeMillis() + 60_000L);

        assertTrue(service.isRevoked(tokenA, "user1", new Date()));
        assertFalse(service.isRevoked(tokenB, "user1", new Date()));
    }

    @Test
    void userRevocationBlocksPriorTokensAndAllowsFreshTokens() {
        TokenBlacklistService service = new TokenBlacklistService();
        Date oldIssuedAt = new Date(System.currentTimeMillis() - 10_000L);
        service.revokeAllUserTokens("host_demo");

        assertTrue(service.isRevoked("old-token", "host_demo", oldIssuedAt));

        Date freshIssuedAt = new Date(System.currentTimeMillis() + 5_000L);
        assertFalse(service.isRevoked("new-token", "host_demo", freshIssuedAt));
    }

    @Test
    void rateLimiterEnforcesPerWindowLimit() {
        GatewayRateLimitFilter filter = new GatewayRateLimitFilter();
        assertTrue(filter.allowRequest("AUTH:10.0.0.1", 3));
        assertTrue(filter.allowRequest("AUTH:10.0.0.1", 3));
        assertTrue(filter.allowRequest("AUTH:10.0.0.1", 3));
        assertFalse(filter.allowRequest("AUTH:10.0.0.1", 3));
        // Separate IP bucket remains unaffected
        assertTrue(filter.allowRequest("AUTH:10.0.0.2", 3));
    }

    @Test
    void gatewayHmacSignatureDetectsPayloadTampering() {
        String secret = "test-strong-secret-key-for-hmac-sha256-verification-0123456789";
        String ts = String.valueOf(System.currentTimeMillis());
        String sig = GatewaySignatureUtil.sign(secret, ts, "host1", "AGENT_ADMIN", "host1", "FINANCE_VIEW", "HOST_FINANCE");
        String tampered = GatewaySignatureUtil.sign(secret, ts, "host1", "SUPER_ADMIN", "host1", "*", "*");

        assertTrue(GatewaySignatureUtil.constantTimeEquals(sig, sig));
        assertFalse(GatewaySignatureUtil.constantTimeEquals(sig, tampered));
    }
}
