package com.ecomer.apigateway.security;

import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;
import java.util.Date;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * In-memory TTL JWT Revocation & User Session Invalidation store at API Gateway.
 * - Immediately invalidates logged-out JWT tokens (by SHA-256 hash) until expiry.
 * - Immediately invalidates all prior tokens of a user on password change, password reset,
 *   account lock, or deletion via revokedBeforeEpochMs.
 */
@Slf4j
@Service
public class TokenBlacklistService {

    private static final long DEFAULT_TOKEN_TTL_MS = 24L * 60 * 60 * 1000L;

    // SHA-256(token) -> expiresAtEpochMs
    private final Map<String, Long> revokedTokens = new ConcurrentHashMap<>();
    // lowercase(username) -> revokedBeforeEpochMs (any JWT issued strictly before this timestamp is rejected)
    private final Map<String, Long> userRevokedBefore = new ConcurrentHashMap<>();

    public void revokeToken(String rawToken, Long expiresAtMs) {
        if (!StringUtils.hasText(rawToken)) return;
        long exp = (expiresAtMs != null && expiresAtMs > System.currentTimeMillis())
                ? expiresAtMs
                : System.currentTimeMillis() + DEFAULT_TOKEN_TTL_MS;
        revokedTokens.put(hashToken(rawToken.trim()), exp);
        log.info("[JWT-BLACKLIST] Revoked single token (active entries={})", revokedTokens.size());
    }

    public void revokeAllUserTokens(String username) {
        if (!StringUtils.hasText(username)) return;
        long now = System.currentTimeMillis();
        userRevokedBefore.put(username.trim().toLowerCase(), now);
        log.info("[JWT-BLACKLIST] Revoked all prior sessions for user={}", username.trim());
    }

    public boolean isRevoked(String rawToken, String username, Date issuedAt) {
        long now = System.currentTimeMillis();
        if (StringUtils.hasText(rawToken)) {
            Long exp = revokedTokens.get(hashToken(rawToken.trim()));
            if (exp != null) {
                if (exp > now) {
                    return true;
                }
                revokedTokens.remove(hashToken(rawToken.trim()));
            }
        }
        if (StringUtils.hasText(username)) {
            Long cutoff = userRevokedBefore.get(username.trim().toLowerCase());
            if (cutoff != null) {
                // Reject tokens issued before (or without iat) the revocation cutoff
                long iatMs = issuedAt != null ? issuedAt.getTime() : 0L;
                // JWT iat has second precision; allow 1000ms margin only if issued strictly after cutoff
                if (iatMs + 1000L <= cutoff) {
                    return true;
                }
            }
        }
        return false;
    }

    @Scheduled(fixedDelay = 10 * 60 * 1000L)
    public void cleanupExpired() {
        long now = System.currentTimeMillis();
        revokedTokens.entrySet().removeIf(e -> e.getValue() <= now);
        // Drop user revocation markers older than 8 days (longer than max 7d refresh token)
        long maxAgeCutoff = now - (8L * 24 * 60 * 60 * 1000L);
        userRevokedBefore.entrySet().removeIf(e -> e.getValue() < maxAgeCutoff);
    }

    private String hashToken(String token) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            return Base64.getEncoder().encodeToString(md.digest(token.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            return Integer.toHexString(token.hashCode());
        }
    }
}
