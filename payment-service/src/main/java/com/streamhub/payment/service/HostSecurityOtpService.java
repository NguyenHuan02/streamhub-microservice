package com.streamhub.payment.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 2FA Security OTP Service for sensitive Host Wallet operations:
 * - Changing linked bank account (BANK_CHANGE)
 * - High-value instant withdrawals exceeding threshold (HIGH_VALUE_WITHDRAWAL)
 * Dispatches transactional OTP email via notification-service (:8083).
 */
@Slf4j
@Service
public class HostSecurityOtpService {

    private static final long OTP_TTL_SECONDS = 300L; // 5 minutes
    private static final int MAX_ATTEMPTS = 5;

    private final SecureRandom secureRandom = new SecureRandom();
    private final Map<String, OtpEntry> otpStore = new ConcurrentHashMap<>();
    private final WebClient webClient = WebClient.builder().build();

    @Value("${notification-service.url:http://localhost:8083}")
    private String notificationServiceUrl;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @Value("${finance.security.require-bank-change-otp:false}")
    private boolean requireBankChangeOtp;

    @Value("${finance.security.withdrawal-otp-threshold:50000000}")
    private BigDecimal withdrawalOtpThreshold;

    @Value("${finance.security.require-high-value-withdrawal-otp:false}")
    private boolean requireHighValueWithdrawalOtp;

    public boolean isBankChangeOtpRequired() {
        return requireBankChangeOtp;
    }

    public boolean isWithdrawalOtpRequired(BigDecimal amount) {
        return requireHighValueWithdrawalOtp
                && amount != null
                && withdrawalOtpThreshold != null
                && amount.compareTo(withdrawalOtpThreshold) >= 0;
    }

    public Mono<Map<String, Object>> requestOtp(String hostId, String username, String email, String purpose) {
        String normalizedPurpose = StringUtils.hasText(purpose) ? purpose.trim().toUpperCase() : "BANK_CHANGE";
        String key = buildKey(hostId, normalizedPurpose);
        String otp = String.format("%06d", secureRandom.nextInt(1_000_000));
        Instant expiresAt = Instant.now().plusSeconds(OTP_TTL_SECONDS);
        otpStore.put(key, new OtpEntry(otp, expiresAt, 0));

        log.info("[FINANCE-OTP] Issued 5m security OTP for hostId={} purpose={}", hostId, normalizedPurpose);

        Map<String, Object> emailBody = Map.of(
                "toEmail", StringUtils.hasText(email) ? email.trim() : "",
                "username", StringUtils.hasText(username) ? username : ("Host #" + hostId),
                "purpose", "BANK_CHANGE".equals(normalizedPurpose)
                        ? "Thay đổi tài khoản ngân hàng nhận tiền Ví Host"
                        : "Rút tiền giá trị cao từ Ví điện tử Host",
                "otpCode", otp,
                "ttlMinutes", 5
        );

        Mono<Void> dispatchEmail = StringUtils.hasText(email)
                ? webClient.post()
                        .uri(notificationServiceUrl + "/api/v1/notifications/internal/email/otp")
                        .header("X-Internal-Secret", internalSecret)
                        .contentType(MediaType.APPLICATION_JSON)
                        .bodyValue(emailBody)
                        .retrieve()
                        .bodyToMono(String.class)
                        .timeout(Duration.ofSeconds(3))
                        .onErrorResume(ex -> {
                            log.warn("[FINANCE-OTP] Email dispatch deferred: {}", ex.getMessage());
                            return Mono.empty();
                        })
                        .then()
                : Mono.empty();

        return dispatchEmail.then(Mono.fromSupplier(() -> {
            Map<String, Object> res = new LinkedHashMap<>();
            res.put("success", true);
            res.put("hostId", hostId);
            res.put("purpose", normalizedPurpose);
            res.put("expiresInSeconds", OTP_TTL_SECONDS);
            res.put("message", "Đã gửi mã xác thực OTP 6 số (hiệu lực 5 phút) tới email đăng ký của chủ cơ sở.");
            return res;
        }));
    }

    public boolean verifyAndConsume(String hostId, String purpose, String providedOtp) {
        if (!StringUtils.hasText(hostId) || !StringUtils.hasText(providedOtp)) {
            return false;
        }
        String key = buildKey(hostId, StringUtils.hasText(purpose) ? purpose.trim().toUpperCase() : "BANK_CHANGE");
        OtpEntry entry = otpStore.get(key);
        if (entry == null) return false;
        if (Instant.now().isAfter(entry.expiresAt)) {
            otpStore.remove(key);
            return false;
        }
        boolean matched = MessageDigest.isEqual(
                entry.code.getBytes(StandardCharsets.UTF_8),
                providedOtp.trim().getBytes(StandardCharsets.UTF_8));
        if (!matched) {
            int nextAttempts = entry.attempts + 1;
            if (nextAttempts >= MAX_ATTEMPTS) {
                otpStore.remove(key);
            } else {
                otpStore.put(key, new OtpEntry(entry.code, entry.expiresAt, nextAttempts));
            }
            return false;
        }
        otpStore.remove(key);
        return true;
    }

    // Package-visible helper for unit tests
    String peekCodeForTest(String hostId, String purpose) {
        OtpEntry e = otpStore.get(buildKey(hostId, purpose.toUpperCase()));
        return e != null ? e.code : null;
    }

    private String buildKey(String hostId, String purpose) {
        return hostId.trim() + "::" + purpose.trim().toUpperCase();
    }

    private record OtpEntry(String code, Instant expiresAt, int attempts) {}
}
