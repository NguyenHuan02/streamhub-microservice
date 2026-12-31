package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.AuthResponse;
import com.ecomer.usermanagement.dto.GoogleAuthRequest;
import com.ecomer.usermanagement.dto.UserDTO;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.entity.VipPointTransaction;
import com.ecomer.usermanagement.repository.UserRepository;
import com.ecomer.usermanagement.repository.VipPointTransactionRepository;
import com.ecomer.usermanagement.security.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.LocalDateTime;
import java.util.*;
import java.util.regex.Pattern;

@Slf4j
@Service
@RequiredArgsConstructor
public class GoogleAuthService {

    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private final UserRepository userRepository;
    private final UserService userService;
    private final VipPointTransactionRepository vipTxRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider tokenProvider;

    @Value("${app.google.client-id:}")
    private String googleClientId;

    @Value("${app.google.allow-dev-mode:true}")
    private boolean allowDevMode;

    private final RestTemplate restTemplate = new RestTemplate();

    public record GoogleAuthResult(AuthResponse authResponse, boolean newlyCreated) {}

    public Map<String, Object> getPublicConfig() {
        boolean configured = googleClientId != null && !googleClientId.isBlank();
        Map<String, Object> cfg = new LinkedHashMap<>();
        cfg.put("clientId", configured ? googleClientId.trim() : "");
        cfg.put("configured", configured);
        cfg.put("devModeEnabled", allowDevMode);
        return cfg;
    }

    public Map<String, Object> updateRuntimeClientId(String clientId) {
        String clean = clientId != null ? clientId.trim() : "";
        if (!clean.isEmpty() && !clean.endsWith(".apps.googleusercontent.com")) {
            throw new IllegalArgumentException("Google Client ID không hợp lệ (phải kết thúc bằng .apps.googleusercontent.com).");
        }
        this.googleClientId = clean;
        log.info("[GOOGLE-AUTH] Updated Google OAuth Client ID (configured={})", !clean.isEmpty());
        return getPublicConfig();
    }

    @Transactional(rollbackFor = Throwable.class)
    public GoogleAuthResult authenticateWithGoogle(GoogleAuthRequest req) {
        if (req == null) {
            throw new IllegalArgumentException("Thiếu thông tin đăng nhập Google.");
        }

        String googleSub;
        String email;
        String firstName;
        String lastName;
        String avatarUrl;

        if (req.getAccessToken() != null && !req.getAccessToken().isBlank()) {
            // 1A. REAL GOOGLE OAUTH2 ACCESS TOKEN (from accounts.google.com Account Chooser)
            Map<String, Object> profile = fetchGoogleUserInfo(req.getAccessToken().trim());
            googleSub = str(profile.get("sub"));
            email = str(profile.get("email")).toLowerCase(Locale.ROOT);
            String emailVerified = str(profile.get("email_verified"));
            if (!emailVerified.isEmpty() && !"true".equalsIgnoreCase(emailVerified)) {
                throw new IllegalArgumentException("Email Google chưa được xác minh.");
            }
            firstName = str(profile.get("given_name"));
            lastName = str(profile.get("family_name"));
            if (firstName.isEmpty() && lastName.isEmpty()) {
                String[] parts = splitFullName(str(profile.get("name")), email);
                firstName = parts[0];
                lastName = parts[1];
            }
            avatarUrl = str(profile.get("picture"));
        } else if (req.getIdToken() != null && !req.getIdToken().isBlank()) {
            // 1B. REAL PRODUCTION GOOGLE ID TOKEN VERIFICATION via Google tokeninfo API
            Map<String, Object> claims = verifyGoogleIdToken(req.getIdToken().trim());
            googleSub = str(claims.get("sub"));
            email = str(claims.get("email")).toLowerCase(Locale.ROOT);
            String emailVerified = str(claims.get("email_verified"));
            if (!"true".equalsIgnoreCase(emailVerified)) {
                throw new IllegalArgumentException("Email Google chưa được xác minh.");
            }
            if (googleClientId != null && !googleClientId.isBlank()) {
                String aud = str(claims.get("aud"));
                if (!googleClientId.trim().equals(aud)) {
                    throw new IllegalArgumentException("Google Token không thuộc ứng dụng SmartStay (sai Client ID).");
                }
            }
            firstName = str(claims.get("given_name"));
            lastName = str(claims.get("family_name"));
            if (firstName.isEmpty() && lastName.isEmpty()) {
                String[] parts = splitFullName(str(claims.get("name")), email);
                firstName = parts[0];
                lastName = parts[1];
            }
            avatarUrl = str(claims.get("picture"));
        } else if (allowDevMode) {
            // 2. LOCAL / DEV GOOGLE EMAIL FLOW (still 100% persisted into PostgreSQL stay_users.users)
            email = req.getEmail() != null ? req.getEmail().trim().toLowerCase(Locale.ROOT) : "";
            if (!EMAIL_PATTERN.matcher(email).matches()) {
                throw new IllegalArgumentException("Địa chỉ Email Google không hợp lệ.");
            }
            googleSub = (req.getGoogleSub() != null && !req.getGoogleSub().isBlank())
                    ? req.getGoogleSub().trim()
                    : "google-" + sha256Hex(email).substring(0, 18);

            if (req.getFirstName() != null && !req.getFirstName().isBlank()) {
                firstName = req.getFirstName().trim();
                lastName = req.getLastName() != null ? req.getLastName().trim() : "";
            } else {
                String[] parts = splitFullName(req.getFullName(), email);
                firstName = parts[0];
                lastName = parts[1];
            }
            avatarUrl = req.getAvatarUrl() != null && !req.getAvatarUrl().isBlank()
                    ? req.getAvatarUrl().trim()
                    : "https://ui-avatars.com/api/?name=" + urlEncode(firstName + " " + lastName) + "&background=4285F4&color=ffffff&bold=true";
        } else {
            throw new IllegalArgumentException("Thiếu Google ID Token hợp lệ.");
        }

        if (email.isEmpty()) {
            throw new IllegalArgumentException("Không đọc được địa chỉ Email từ tài khoản Google.");
        }

        // 3. UPSERT ACCOUNT IN POSTGRESQL stay_users.users (raw lookup bypasses @SQLRestriction to detect deleted/locked accounts)
        Optional<User> existingOpt = userRepository.findRawByGoogleIdOrEmail(googleSub, email);

        boolean newlyCreated = false;
        User user;
        LocalDateTime now = LocalDateTime.now();

        if (existingOpt.isPresent()) {
            user = existingOpt.get();
            // Enforce exact valid_flag = 2 (deleted) / valid_flag = 3 (locked) role/owner-aware messages
            userService.validateAccountLoginAccess(user);
            if (user.getGoogleId() == null || user.getGoogleId().isBlank()) {
                user.setGoogleId(googleSub);
            }
            if (user.getAuthProvider() == null || user.getAuthProvider().isBlank() || "LOCAL".equalsIgnoreCase(user.getAuthProvider())) {
                user.setAuthProvider("GOOGLE");
            }
            if (avatarUrl != null && !avatarUrl.isBlank()) {
                user.setAvatarUrl(avatarUrl);
            }
            user.setIsEmailVerified(true);
            user.setLastLogin(now);
            user.setIsOnline(true);
            user = userRepository.save(user);
            log.info("[GOOGLE-AUTH] Existing user signed in & linked: id={}, username={}, email={}", user.getId(), user.getUsername(), user.getEmail());
        } else {
            String uniqueUsername = generateUniqueUsername(email);
            String randomStrongPassword = passwordEncoder.encode("GOOGLE-OAUTH-" + UUID.randomUUID() + "-" + System.nanoTime());

            user = User.builder()
                    .userUid(userService.generateUniqueUserUid())
                    .username(uniqueUsername)
                    .email(email)
                    .password(randomStrongPassword)
                    .firstName(firstName)
                    .lastName(lastName)
                    .role(User.UserRole.USER)
                    .subRole("USER")
                    .authProvider("GOOGLE")
                    .googleId(googleSub)
                    .avatarUrl(avatarUrl)
                    .isActive(true)
                    .validFlag(1)
                    .isEmailVerified(true)
                    .isOnline(true)
                    .vipTier("MEMBER")
                    .vipPoints(100) // Welcome bonus +100 VIP points
                    .vipTotalSpent(BigDecimal.ZERO)
                    .vipCompletedTrips(0)
                    .createdAt(now)
                    .updatedAt(now)
                    .lastLogin(now)
                    .build();

            user = userRepository.save(user);
            newlyCreated = true;

            // Record welcome VIP point bonus transaction
            vipTxRepository.save(VipPointTransaction.builder()
                    .userId(user.getId())
                    .username(user.getUsername())
                    .txType("TIER_BONUS")
                    .pointsDelta(100)
                    .balanceAfter(100)
                    .tierAfter("MEMBER")
                    .referenceCode("GOOGLE-WELCOME")
                    .description("Quà chào mừng +100 điểm VIP khi đăng ký nhanh bằng Email Google (" + email + ")")
                    .createdAt(now)
                    .build());

            log.info("[GOOGLE-AUTH] Created & persisted new Google user in PostgreSQL: id={}, username={}, email={}", user.getId(), user.getUsername(), user.getEmail());
        }

        // 4. ISSUE REAL SMARTSTAY JWT ACCESS & REFRESH TOKENS
        String accessToken = tokenProvider.generateAccessToken(user);
        String refreshToken = tokenProvider.generateRefreshToken(user);

        AuthResponse authResponse = AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .type("Bearer")
                .expiresIn(tokenProvider.getTokenExpirationTime() / 1000)
                .user(UserDTO.fromEntity(user))
                .build();

        return new GoogleAuthResult(authResponse, newlyCreated);
    }

    private Map<String, Object> fetchGoogleUserInfo(String accessToken) {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setBearerAuth(accessToken);
            HttpEntity<Void> entity = new HttpEntity<>(headers);
            ResponseEntity<Map<String, Object>> resp = restTemplate.exchange(
                    "https://www.googleapis.com/oauth2/v3/userinfo",
                    HttpMethod.GET,
                    entity,
                    new ParameterizedTypeReference<>() {});
            if (!resp.getStatusCode().is2xxSuccessful() || resp.getBody() == null) {
                throw new IllegalArgumentException("Phiên xác thực Google không hợp lệ hoặc đã hết hạn.");
            }
            return resp.getBody();
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            log.warn("[GOOGLE-AUTH] Failed calling Google userinfo API: {}", e.getMessage());
            throw new IllegalArgumentException("Không thể lấy thông tin tài khoản từ Google: " + e.getMessage());
        }
    }

    private Map<String, Object> verifyGoogleIdToken(String idToken) {
        try {
            String url = "https://oauth2.googleapis.com/tokeninfo?id_token=" + urlEncode(idToken);
            ResponseEntity<Map<String, Object>> resp = restTemplate.exchange(
                    url, HttpMethod.GET, null, new ParameterizedTypeReference<>() {});
            if (!resp.getStatusCode().is2xxSuccessful() || resp.getBody() == null) {
                throw new IllegalArgumentException("Google ID Token không hợp lệ hoặc đã hết hạn.");
            }
            return resp.getBody();
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            log.warn("[GOOGLE-AUTH] Failed verifying Google tokeninfo: {}", e.getMessage());
            throw new IllegalArgumentException("Không thể xác thực Google ID Token: " + e.getMessage());
        }
    }

    private String generateUniqueUsername(String email) {
        String local = email.contains("@") ? email.substring(0, email.indexOf('@')) : email;
        String base = local.replaceAll("[^a-zA-Z0-9._-]", "").toLowerCase(Locale.ROOT);
        if (base.length() < 3) base = "user_" + base;
        if (base.length() > 28) base = base.substring(0, 28);

        String candidate = base;
        int suffix = 1;
        while (userRepository.existsRawByUsername(candidate)) {
            candidate = base + suffix;
            suffix++;
        }
        return candidate;
    }

    private String[] splitFullName(String fullName, String email) {
        String clean = fullName != null ? fullName.trim().replaceAll("\\s+", " ") : "";
        if (clean.isEmpty()) {
            String prefix = email.contains("@") ? email.substring(0, email.indexOf('@')) : email;
            return new String[]{ capitalize(prefix), "" };
        }
        int lastSpace = clean.lastIndexOf(' ');
        if (lastSpace <= 0) return new String[]{ clean, "" };
        return new String[]{ clean.substring(0, lastSpace).trim(), clean.substring(lastSpace + 1).trim() };
    }

    private String capitalize(String s) {
        if (s == null || s.isEmpty()) return "User";
        return Character.toUpperCase(s.charAt(0)) + s.substring(1);
    }

    private String str(Object o) {
        return o != null ? String.valueOf(o).trim() : "";
    }

    private String urlEncode(String s) {
        return java.net.URLEncoder.encode(s != null ? s : "", StandardCharsets.UTF_8);
    }

    private String sha256Hex(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (Exception e) {
            return UUID.randomUUID().toString().replace("-", "");
        }
    }
}
