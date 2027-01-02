package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Self-service Forgot Password / OTP Reset Password Service.
 * Generates 6-digit time-limited OTP codes (10 min expiry, max 5 failed attempts)
 * and persists BCrypt-encoded new passwords with full audit logging.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PasswordResetService {

    private static final long OTP_TTL_SECONDS = 600L; // 10 minutes
    private static final int MAX_ATTEMPTS = 5;

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final PlatformAuditLogService auditLogService;
    private final TokenRevocationPublisher tokenRevocationPublisher;
    private final SecureRandom secureRandom = new SecureRandom();

    @Value("${app.auth.expose-dev-otp:false}")
    private boolean exposeDevOtp;

    @Value("${notification-service.url:http://localhost:8083}")
    private String notificationServiceUrl;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    private final Map<String, OtpRecord> activeOtps = new ConcurrentHashMap<>();

    public Map<String, Object> requestPasswordReset(String identifier, String ipAddress) {
        if (identifier == null || identifier.isBlank()) {
            throw new IllegalArgumentException("Vui lòng nhập tên đăng nhập hoặc email đã đăng ký.");
        }
        String key = identifier.trim();
        User user = userRepository.findByUsernameOrEmail(key, key)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài khoản khớp với \"" + key + "\"."));

        // Never allow public unauthenticated self-service OTP password reset for platform ADMIN accounts
        if (user.getRole() == User.UserRole.ADMIN) {
            auditLogService.record(
                    user.getUsername(),
                    user.getSubRole() != null ? user.getSubRole() : "ADMIN",
                    "PASSWORD_RESET_BLOCKED",
                    "user:" + user.getUsername(),
                    "CRITICAL",
                    ipAddress,
                    "Từ chối yêu cầu đặt lại mật khẩu công khai cho tài khoản Quản trị viên."
            );
            throw new IllegalArgumentException("Tài khoản Quản trị viên không hỗ trợ đặt lại mật khẩu công khai. Vui lòng liên hệ Super Admin nội bộ.");
        }

        String otp = String.format("%06d", secureRandom.nextInt(1_000_000));
        Instant expiresAt = Instant.now().plusSeconds(OTP_TTL_SECONDS);
        activeOtps.put(user.getUsername().toLowerCase(), new OtpRecord(otp, expiresAt, 0));

        log.info("[PASSWORD-RESET] Generated OTP for user [{}] (email={}, expires in 10m)",
                user.getUsername(), maskEmail(user.getEmail()));

        // Dispatch real transactional OTP email via notification-service (SMTP or local HTML outbox)
        dispatchOtpEmailAsync(user.getEmail(), user.getUsername(), otp);

        auditLogService.record(
                user.getUsername(),
                user.getSubRole() != null ? user.getSubRole() : String.valueOf(user.getRole()),
                "PASSWORD_RESET_REQUEST",
                "user:" + user.getUsername(),
                "WARNING",
                ipAddress,
                "Yêu cầu mã OTP khôi phục mật khẩu (hiệu lực 10 phút)."
        );

        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("success", true);
        resp.put("username", user.getUsername());
        resp.put("maskedEmail", maskEmail(user.getEmail()));
        resp.put("expiresInSeconds", OTP_TTL_SECONDS);
        // Only expose devOtpCode when explicitly enabled in local dev config (default: false)
        if (exposeDevOtp) {
            resp.put("devOtpCode", otp);
        }
        resp.put("message", "Đã tạo mã xác thực OTP 6 chữ số (hiệu lực 10 phút) cho tài khoản " + user.getUsername() + ".");
        return resp;
    }

    @Transactional
    public Map<String, Object> confirmPasswordReset(String identifier, String otp, String newPassword, String ipAddress) {
        if (identifier == null || identifier.isBlank() || otp == null || otp.isBlank()) {
            throw new IllegalArgumentException("Vui lòng nhập đầy đủ tài khoản và mã OTP 6 số.");
        }
        if (newPassword == null || newPassword.length() < 6) {
            throw new IllegalArgumentException("Mật khẩu mới phải có tối thiểu 6 ký tự.");
        }

        String key = identifier.trim();
        User user = userRepository.findByUsernameOrEmail(key, key)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài khoản."));

        String mapKey = user.getUsername().toLowerCase();
        OtpRecord rec = activeOtps.get(mapKey);
        if (rec == null) {
            throw new IllegalArgumentException("Chưa có mã OTP hoặc mã đã hết hạn. Vui lòng yêu cầu gửi lại mã mới.");
        }
        if (Instant.now().isAfter(rec.expiresAt)) {
            activeOtps.remove(mapKey);
            throw new IllegalArgumentException("Mã OTP đã hết hạn (quá 10 phút). Vui lòng yêu cầu mã mới.");
        }
        if (!rec.code.equals(otp.trim())) {
            int nextAttempts = rec.attempts + 1;
            if (nextAttempts >= MAX_ATTEMPTS) {
                activeOtps.remove(mapKey);
                throw new IllegalArgumentException("Nhập sai mã OTP quá 5 lần. Mã đã bị hủy, vui lòng yêu cầu lại.");
            }
            activeOtps.put(mapKey, new OtpRecord(rec.code, rec.expiresAt, nextAttempts));
            throw new IllegalArgumentException("Mã OTP không chính xác! Còn " + (MAX_ATTEMPTS - nextAttempts) + " lần thử.");
        }

        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
        activeOtps.remove(mapKey);
        tokenRevocationPublisher.revokeAllUserSessions(user.getUsername(), "password-reset");

        auditLogService.record(
                user.getUsername(),
                user.getSubRole() != null ? user.getSubRole() : String.valueOf(user.getRole()),
                "PASSWORD_RESET",
                "user:" + user.getUsername(),
                "WARNING",
                ipAddress,
                "Người dùng đã đặt lại mật khẩu thành công qua mã xác thực OTP."
        );

        return Map.of(
                "success", true,
                "message", "Đặt lại mật khẩu thành công! Bạn có thể đăng nhập bằng mật khẩu mới ngay bây giờ."
        );
    }

    private String maskEmail(String email) {
        if (email == null || !email.contains("@")) return "***@***";
        String[] parts = email.split("@", 2);
        String name = parts[0];
        String visible = name.length() <= 2 ? name.substring(0, 1) : name.substring(0, 2);
        return visible + "***@" + parts[1];
    }

    private void dispatchOtpEmailAsync(String toEmail, String username, String otp) {
        if (toEmail == null || toEmail.isBlank()) return;
        java.util.concurrent.CompletableFuture.runAsync(() -> {
            try {
                org.springframework.http.client.SimpleClientHttpRequestFactory rf = new org.springframework.http.client.SimpleClientHttpRequestFactory();
                rf.setConnectTimeout(1500);
                rf.setReadTimeout(2500);
                org.springframework.web.client.RestTemplate rt = new org.springframework.web.client.RestTemplate(rf);
                org.springframework.http.HttpHeaders headers = new org.springframework.http.HttpHeaders();
                headers.setContentType(org.springframework.http.MediaType.APPLICATION_JSON);
                headers.set("X-Internal-Secret", internalSecret);
                Map<String, Object> body = Map.of(
                        "toEmail", toEmail,
                        "username", username,
                        "purpose", "Đặt lại mật khẩu SmartStay",
                        "otpCode", otp,
                        "ttlMinutes", 10
                );
                rt.postForEntity(notificationServiceUrl + "/api/v1/notifications/internal/email/otp",
                        new org.springframework.http.HttpEntity<>(body, headers), String.class);
            } catch (Exception ex) {
                log.warn("[PASSWORD-RESET] Could not dispatch OTP email via notification-service: {}", ex.getMessage());
            }
        });
    }

    private record OtpRecord(String code, Instant expiresAt, int attempts) {}
}
