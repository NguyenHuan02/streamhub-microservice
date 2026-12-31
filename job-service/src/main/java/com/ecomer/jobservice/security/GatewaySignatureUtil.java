package com.ecomer.jobservice.security;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;

/**
 * Shared HMAC-SHA256 verifier for tamper-proof API Gateway -> job-service headers.
 */
public final class GatewaySignatureUtil {

    private static final String HMAC_ALGO = "HmacSHA256";
    private static final long MAX_SKEW_MS = 5 * 60 * 1000L; // 5 minutes

    private GatewaySignatureUtil() {}

    public static String sign(String secret, String timestamp, String username,
                              String subRole, String ownerAgent,
                              String allowedActions, String allowedModules) {
        String payload = String.join("|",
                nullSafe(timestamp),
                nullSafe(username),
                nullSafe(subRole),
                nullSafe(ownerAgent),
                nullSafe(allowedActions),
                nullSafe(allowedModules));
        try {
            Mac mac = Mac.getInstance(HMAC_ALGO);
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), HMAC_ALGO));
            byte[] raw = mac.doFinal(payload.getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(raw);
        } catch (Exception e) {
            throw new IllegalStateException("Failed to compute gateway signature", e);
        }
    }

    public static boolean verify(String secret, String timestamp, String signature,
                                 String username, String subRole, String ownerAgent,
                                 String allowedActions, String allowedModules) {
        if (timestamp == null || timestamp.isBlank() || signature == null || signature.isBlank()) {
            return false;
        }
        try {
            long ts = Long.parseLong(timestamp.trim());
            if (Math.abs(System.currentTimeMillis() - ts) > MAX_SKEW_MS) {
                return false;
            }
        } catch (NumberFormatException e) {
            return false;
        }
        String expected = sign(secret, timestamp, username, subRole, ownerAgent, allowedActions, allowedModules);
        return MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.UTF_8),
                signature.getBytes(StandardCharsets.UTF_8));
    }

    private static String nullSafe(String s) {
        return s != null ? s : "";
    }
}
