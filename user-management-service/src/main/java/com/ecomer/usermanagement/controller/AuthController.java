package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.AuthRequest;
import com.ecomer.usermanagement.dto.AuthResponse;
import com.ecomer.usermanagement.dto.GoogleAuthRequest;
import com.ecomer.usermanagement.dto.SignUpRequest;
import com.ecomer.usermanagement.service.AuthenticationService;
import com.ecomer.usermanagement.service.GoogleAuthService;
import com.ecomer.usermanagement.service.PasswordResetService;
import com.ecomer.usermanagement.service.PlatformAuditLogService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/auth")
@Slf4j
public class AuthController {

    @Autowired
    private AuthenticationService authenticationService;

    @Autowired
    private PasswordResetService passwordResetService;

    @Autowired
    private PlatformAuditLogService auditLogService;

    @Autowired
    private GoogleAuthService googleAuthService;

    @Autowired
    private com.ecomer.usermanagement.service.TokenRevocationPublisher tokenRevocationPublisher;

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody AuthRequest authRequest, HttpServletRequest request) {
        log.info("Login request for user: {}", authRequest.getUsername());
        try {
            AuthResponse response = authenticationService.login(authRequest);
            auditLogService.record(
                    authRequest.getUsername(),
                    response.getUser() != null && response.getUser().getSubRole() != null
                            ? response.getUser().getSubRole() : "USER",
                    "LOGIN",
                    "auth/login",
                    "INFO",
                    request.getRemoteAddr(),
                    "Đăng nhập thành công vào hệ thống SmartStay."
            );
            return ResponseEntity.ok(response);
        } catch (RuntimeException ex) {
            auditLogService.record(
                    authRequest.getUsername(),
                    "UNKNOWN",
                    "LOGIN_FAILED",
                    "auth/login",
                    "WARNING",
                    request.getRemoteAddr(),
                    "Đăng nhập thất bại: " + (ex.getMessage() != null ? ex.getMessage() : "Sai thông tin đăng nhập")
            );
            throw ex;
        }
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody SignUpRequest signUpRequest, HttpServletRequest request) {
        log.info("Registration request for user: {}", signUpRequest.getUsername());
        AuthResponse response = authenticationService.register(signUpRequest);
        auditLogService.record(
                signUpRequest.getUsername(),
                "USER",
                "REGISTER",
                "auth/register",
                "INFO",
                request.getRemoteAddr(),
                "Đăng ký tài khoản mới thành công (" + signUpRequest.getEmail() + ")."
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/google/config")
    public ResponseEntity<Map<String, Object>> getGoogleAuthConfig() {
        return ResponseEntity.ok(googleAuthService.getPublicConfig());
    }

    @PutMapping("/google/config")
    public ResponseEntity<?> updateGoogleAuthConfig(
            @RequestBody Map<String, String> body,
            org.springframework.security.core.Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated()
                || authentication.getAuthorities().stream().noneMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()))) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("message", "Chỉ Quản trị viên hệ thống mới được phép thay đổi cấu hình Google OAuth."));
        }
        try {
            String clientId = body != null ? body.get("clientId") : "";
            return ResponseEntity.ok(googleAuthService.updateRuntimeClientId(clientId));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/google")
    public ResponseEntity<?> loginWithGoogle(@RequestBody GoogleAuthRequest googleRequest, HttpServletRequest request) {
        try {
            GoogleAuthService.GoogleAuthResult result = googleAuthService.authenticateWithGoogle(googleRequest);
            AuthResponse response = result.authResponse();
            String username = response.getUser() != null ? response.getUser().getUsername() : "google-user";
            String email = response.getUser() != null ? response.getUser().getEmail() : "";
            auditLogService.record(
                    username,
                    response.getUser() != null && response.getUser().getSubRole() != null
                            ? response.getUser().getSubRole() : "USER",
                    result.newlyCreated() ? "GOOGLE_REGISTER" : "GOOGLE_LOGIN",
                    "auth/google",
                    "INFO",
                    request.getRemoteAddr(),
                    result.newlyCreated()
                            ? "Tạo mới & lưu tài khoản Google (" + email + ") vào DB thành công."
                            : "Đăng nhập bằng Email Google (" + email + ") thành công."
            );
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<?> forgotPassword(@RequestBody Map<String, String> body, HttpServletRequest request) {
        try {
            String identifier = body.get("identifier") != null ? body.get("identifier") : body.get("username");
            return ResponseEntity.ok(passwordResetService.requestPasswordReset(identifier, request.getRemoteAddr()));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", ex.getMessage()));
        }
    }

    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(@RequestBody Map<String, String> body, HttpServletRequest request) {
        try {
            String identifier = body.get("identifier") != null ? body.get("identifier") : body.get("username");
            return ResponseEntity.ok(passwordResetService.confirmPasswordReset(
                    identifier, body.get("otp"), body.get("newPassword"), request.getRemoteAddr()));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", ex.getMessage()));
        }
    }

    @PostMapping("/refresh")
    public ResponseEntity<AuthResponse> refreshToken(@RequestHeader("Authorization") String authorizationHeader) {
        log.info("Token refresh request");
        String token = authorizationHeader.startsWith("Bearer ") ?
                authorizationHeader.substring(7) : authorizationHeader;
        AuthResponse response = authenticationService.refreshToken(token);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/logout")
    public ResponseEntity<?> logout(@RequestHeader(value = "Authorization", required = false) String authorizationHeader) {
        log.info("Logout request");
        if (authorizationHeader != null && authorizationHeader.startsWith("Bearer ")) {
            tokenRevocationPublisher.revokeToken(authorizationHeader.substring(7).trim());
        }
        authenticationService.logout();
        return ResponseEntity.ok("Logged out successfully");
    }
}
