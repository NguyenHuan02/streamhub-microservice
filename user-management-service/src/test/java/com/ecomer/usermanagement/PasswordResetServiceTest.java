package com.ecomer.usermanagement;

import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.UserRepository;
import com.ecomer.usermanagement.service.PasswordResetService;
import com.ecomer.usermanagement.service.PlatformAuditLogService;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Map;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class PasswordResetServiceTest {

    @Test
    void generatesAndVerifiesOtpAndUpdatesPassword() {
        UserRepository repo = mock(UserRepository.class);
        PlatformAuditLogService audit = mock(PlatformAuditLogService.class);
        PasswordEncoder encoder = new BCryptPasswordEncoder();

        User user = new User();
        user.setId(1L);
        user.setUsername("tester");
        user.setEmail("tester@smartstay.vn");
        user.setPassword(encoder.encode("oldpass"));

        when(repo.findByUsernameOrEmail("tester", "tester")).thenReturn(Optional.of(user));
        when(repo.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        PasswordResetService service = new PasswordResetService(repo, encoder, audit);

        Map<String, Object> reqRes = service.requestPasswordReset("tester", "127.0.0.1");
        assertEquals(true, reqRes.get("success"));
        String otp = String.valueOf(reqRes.get("devOtpCode"));
        assertEquals(6, otp.length());

        // Wrong OTP rejected
        assertThrows(IllegalArgumentException.class,
                () -> service.confirmPasswordReset("tester", "000000", "newpass123", "127.0.0.1"));

        // Correct OTP succeeds & encodes new password
        Map<String, Object> confirmRes = service.confirmPasswordReset("tester", otp, "newpass123", "127.0.0.1");
        assertEquals(true, confirmRes.get("success"));
        assertTrue(encoder.matches("newpass123", user.getPassword()));

        // Reusing same OTP fails
        assertThrows(IllegalArgumentException.class,
                () -> service.confirmPasswordReset("tester", otp, "another123", "127.0.0.1"));
    }
}
