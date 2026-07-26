package com.ecomer.usermanagement.config;

import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Arrays;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        if (userRepository.count() == 0) {
            log.info("Seeding initial users into database...");
            String encodedPassword = passwordEncoder.encode("password");

            User admin = User.builder()
                    .username("admin")
                    .email("admin@gmail.com")
                    .password(encodedPassword)
                    .firstName("StreamHub")
                    .lastName("Admin")
                    .role(User.UserRole.ADMIN)
                    .isActive(true)
                    .isEmailVerified(true)
                    .createdAt(LocalDateTime.now())
                    .updatedAt(LocalDateTime.now())
                    .build();

            User agent = User.builder()
                    .username("agent")
                    .email("agent@gmail.com")
                    .password(encodedPassword)
                    .firstName("Nguyen")
                    .lastName("Agent")
                    .role(User.UserRole.MODERATOR)
                    .isActive(true)
                    .isEmailVerified(true)
                    .createdAt(LocalDateTime.now())
                    .updatedAt(LocalDateTime.now())
                    .build();

            User dkhanh = User.builder()
                    .username("dkhanh02")
                    .email("dkhanh2002@gmail.com")
                    .password(encodedPassword)
                    .firstName("Duy")
                    .lastName("Khanh")
                    .role(User.UserRole.MODERATOR)
                    .isActive(true)
                    .isEmailVerified(true)
                    .createdAt(LocalDateTime.now())
                    .updatedAt(LocalDateTime.now())
                    .build();

            User hominh = User.builder()
                    .username("hominh2002")
                    .email("nqhuan2001@gmail.com")
                    .password(encodedPassword)
                    .firstName("Minh")
                    .lastName("Ho")
                    .role(User.UserRole.USER)
                    .isActive(true)
                    .isEmailVerified(true)
                    .createdAt(LocalDateTime.now())
                    .updatedAt(LocalDateTime.now())
                    .build();

            User thuhai = User.builder()
                    .username("thuhai2002")
                    .email("ntthu2002@gmail.com")
                    .password(encodedPassword)
                    .firstName("Thu")
                    .lastName("Hai")
                    .role(User.UserRole.USER)
                    .isActive(true)
                    .isEmailVerified(true)
                    .createdAt(LocalDateTime.now())
                    .updatedAt(LocalDateTime.now())
                    .build();

            userRepository.saveAll(Arrays.asList(admin, agent, dkhanh, hominh, thuhai));
            log.info("Successfully seeded 5 initial users!");
        }
    }
}
