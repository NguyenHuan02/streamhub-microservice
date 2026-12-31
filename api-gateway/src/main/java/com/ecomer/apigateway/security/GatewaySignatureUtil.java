package com.ecomer.apigateway.security;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;

/**
 * Shared HMAC-SHA256 signer for tamper-proof internal Gateway -> Downstream headers.
 */
public final class GatewaySignatureUtil {

    private static final String HMAC_ALGO = "HmacSHA256";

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
            throw new IllegalStateException("Failed to sign gateway trust header", e);
        }
    }

    public static boolean constantTimeEquals(String a, String b) {
        if (a == null || b == null) return false;
        return MessageDigest.isEqual(
                a.getBytes(StandardCharsets.UTF_8),
                b.getBytes(StandardCharsets.UTF_8));
    }

    private static String nullSafe(String s) {
        return s != null ? s : "";
    }
}
