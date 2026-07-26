package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.AuthRequest;
import com.ecomer.usermanagement.dto.AuthResponse;
import com.ecomer.usermanagement.dto.SignUpRequest;
import com.ecomer.usermanagement.dto.UserDTO;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.security.JwtTokenProvider;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

@Service
@Slf4j
public class AuthenticationService {

    @Autowired
    private UserService userService;

    @Autowired
    private AuthenticationManager authenticationManager;

    @Autowired
    private JwtTokenProvider tokenProvider;

    public AuthResponse login(AuthRequest authRequest) {
        log.info("Login attempt for user: {}", authRequest.getUsername());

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

    public AuthResponse register(SignUpRequest signUpRequest) {
        log.info("Registration attempt for user: {}", signUpRequest.getUsername());

        UserDTO userDTO = userService.createUser(signUpRequest);
        User user = userService.getUserEntityByUsername(signUpRequest.getUsername());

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

    public AuthResponse refreshToken(String refreshToken) {
        log.info("Refreshing token");

        if (!tokenProvider.isTokenValid(refreshToken)) {
            throw new IllegalArgumentException("Invalid refresh token");
        }

        String username = tokenProvider.extractUsername(refreshToken);
        User user = userService.getUserEntityByUsername(username);

        String newAccessToken = tokenProvider.generateAccessToken(user);

        return AuthResponse.builder()
                .accessToken(newAccessToken)
                .refreshToken(refreshToken)
                .type("Bearer")
                .expiresIn(tokenProvider.getTokenExpirationTime() / 1000)
                .user(UserDTO.fromEntity(user))
                .build();
    }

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
