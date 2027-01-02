package com.ecomer.usermanagement;

import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.UserRepository;
import com.ecomer.usermanagement.service.PasswordResetService;
import com.ecomer.usermanagement.service.PlatformAuditLogService;
import com.ecomer.usermanagement.service.TokenRevocationPublisher;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class PasswordResetServiceTest {

    @Test
    void generatesAndVerifiesOtpUpdatesPasswordAndRevokesSessions() {
        UserRepository repo = mock(UserRepository.class);
        PlatformAuditLogService audit = mock(PlatformAuditLogService.class);
        TokenRevocationPublisher revoker = mock(TokenRevocationPublisher.class);
        PasswordEncoder encoder = new BCryptPasswordEncoder();

        User user = new User();
        user.setId(2L);
        user.setUsername("tester");
        user.setEmail("tester@smartstay.vn");
        user.setRole(User.UserRole.USER);
        user.setPassword(encoder.encode("oldpass"));

        when(repo.findByUsernameOrEmail("tester", "tester")).thenReturn(Optional.of(user));
        when(repo.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        PasswordResetService service = new PasswordResetService(repo, encoder, audit, revoker);
        ReflectionTestUtils.setField(service, "exposeDevOtp", true);

        Map<String, Object> reqRes = service.requestPasswordReset("tester", "127.0.0.1");
        assertEquals(true, reqRes.get("success"));
        String otp = String.valueOf(reqRes.get("devOtpCode"));
        assertEquals(6, otp.length());

        // Wrong OTP rejected
        assertThrows(IllegalArgumentException.class,
                () -> service.confirmPasswordReset("tester", "000000", "newpass123", "127.0.0.1"));

        // Correct OTP succeeds, encodes new password, and revokes prior sessions
        Map<String, Object> confirmRes = service.confirmPasswordReset("tester", otp, "newpass123", "127.0.0.1");
        assertEquals(true, confirmRes.get("success"));
        assertTrue(encoder.matches("newpass123", user.getPassword()));
        verify(revoker, times(1)).revokeAllUserSessions("tester", "password-reset");

        // Reusing same OTP fails
        assertThrows(IllegalArgumentException.class,
                () -> service.confirmPasswordReset("tester", otp, "another123", "127.0.0.1"));
    }

    @Test
    void blocksAdminPublicResetAndHidesDevOtpByDefault() {
        UserRepository repo = mock(UserRepository.class);
        PlatformAuditLogService audit = mock(PlatformAuditLogService.class);
        TokenRevocationPublisher revoker = mock(TokenRevocationPublisher.class);
        PasswordEncoder encoder = new BCryptPasswordEncoder();

        User admin = new User();
        admin.setId(1L);
        admin.setUsername("admin");
        admin.setEmail("admin@smartstay.vn");
        admin.setRole(User.UserRole.ADMIN);

        User guest = new User();
        guest.setId(3L);
        guest.setUsername("guest1");
        guest.setEmail("guest1@smartstay.vn");
        guest.setRole(User.UserRole.USER);

        when(repo.findByUsernameOrEmail("admin", "admin")).thenReturn(Optional.of(admin));
        when(repo.findByUsernameOrEmail("guest1", "guest1")).thenReturn(Optional.of(guest));

        PasswordResetService service = new PasswordResetService(repo, encoder, audit, revoker);

        // Public reset for ADMIN must be strictly blocked
        assertThrows(IllegalArgumentException.class,
                () -> service.requestPasswordReset("admin", "127.0.0.1"));

        // Default exposeDevOtp=false must NEVER expose devOtpCode in JSON response
        Map<String, Object> guestResp = service.requestPasswordReset("guest1", "127.0.0.1");
        assertEquals(true, guestResp.get("success"));
        assertFalse(guestResp.containsKey("devOtpCode"));
    }
}
