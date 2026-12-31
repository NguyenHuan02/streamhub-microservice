package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.AuthRequest;
import com.ecomer.usermanagement.dto.AuthResponse;
import com.ecomer.usermanagement.dto.SignUpRequest;
import com.ecomer.usermanagement.dto.UserDTO;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.UserRepository;
import com.ecomer.usermanagement.security.JwtTokenProvider;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Slf4j
public class AuthenticationService {

    @Autowired
    private UserService userService;

    @Autowired
    private AuthenticationManager authenticationManager;

    @Autowired
    private JwtTokenProvider tokenProvider;

    @Autowired
    private CustomUserDetailsService customUserDetailsService;

    @Autowired
    private UserRepository userRepository;

    @Transactional(rollbackFor = Throwable.class)
    public AuthResponse login(AuthRequest authRequest) {
        log.info("Login attempt for user: {}", authRequest.getUsername());

        // Pre-check raw account status (bypasses @SQLRestriction) so deleted (valid_flag=2)
        // and locked (valid_flag=3) accounts return exact role/owner-specific messages.
        if (authRequest.getUsername() != null && !authRequest.getUsername().isBlank()) {
            userRepository.findRawByUsernameOrEmail(authRequest.getUsername().trim())
                    .ifPresent(userService::validateAccountLoginAccess);
        }

        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        authRequest.getUsername(),
                        authRequest.getPassword()
                )
        );

        SecurityContextHolder.getContext().setAuthentication(authentication);
        User user = (User) authentication.getPrincipal();

        // Update last login
        userService.updateLastLogin(user);

        String accessToken = tokenProvider.generateAccessToken(user);
        String refreshToken = tokenProvider.generateRefreshToken(user);

        log.info("User logged in successfully: {}", user.getUsername());

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .type("Bearer")
                .expiresIn(tokenProvider.getTokenExpirationTime() / 1000)
                .user(UserDTO.fromEntity(user))
                .build();
    }

    @Transactional(rollbackFor = Throwable.class)
    public AuthResponse register(SignUpRequest signUpRequest) {
        log.info("Registration attempt for user: {}", signUpRequest.getUsername());

        UserDTO userDTO = userService.createUser(signUpRequest);
        User user = (User) customUserDetailsService.loadUserByUsername(signUpRequest.getUsername());

        String accessToken = tokenProvider.generateAccessToken(user);
        String refreshToken = tokenProvider.generateRefreshToken(user);

        log.info("User registered successfully: {}", signUpRequest.getUsername());

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .type("Bearer")
                .expiresIn(tokenProvider.getTokenExpirationTime() / 1000)
                .user(userDTO)
                .build();
    }

    @Transactional(readOnly = true)
    public AuthResponse refreshToken(String refreshToken) {
        log.info("Refreshing token");

        if (!tokenProvider.isTokenValid(refreshToken)) {
            throw new IllegalArgumentException("Invalid refresh token");
        }

        String username = tokenProvider.extractUsername(refreshToken);
        userRepository.findRawByUsernameOrEmail(username)
                .ifPresent(userService::validateAccountLoginAccess);
        User user = (User) customUserDetailsService.loadUserByUsername(username);

        String newAccessToken = tokenProvider.generateAccessToken(user);

        return AuthResponse.builder()
                .accessToken(newAccessToken)
                .refreshToken(refreshToken)
                .type("Bearer")
                .expiresIn(tokenProvider.getTokenExpirationTime() / 1000)
                .user(UserDTO.fromEntity(user))
                .build();
    }

    @Transactional(rollbackFor = Throwable.class)
    public void logout() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof User) {
            User user = (User) auth.getPrincipal();
            log.info("User logged out: {}", user.getUsername());
            userService.updateOnlineStatus(user.getId(), false);
        }
        SecurityContextHolder.clearContext();
    }
}
