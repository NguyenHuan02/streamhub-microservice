package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.*;

/**
 * Direct HTTP dispatcher to notification-service (:8083).
 * Guarantees real-time SSE + DB persistence even when RabbitMQ is offline.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class DirectNotificationClient {

    private final UserRepository userRepository;

    @Value("${app.notification-service-url:http://localhost:8083/api/v1/notifications}")
    private String notificationServiceUrl;

    private RestTemplate createRestTemplate() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(3000);
        factory.setReadTimeout(4000);
        return new RestTemplate(factory);
    }

    public void sendToUser(
            String recipientUsername,
            String senderUsername,
            String type,
            String title,
            String message,
            String targetUrl,
            String icon,
            String bgClass) {
        if (recipientUsername == null || recipientUsername.isBlank()) {
            return;
        }
        try {
            Map<String, String> payload = new LinkedHashMap<>();
            payload.put("recipientUsername", recipientUsername.trim());
            if (senderUsername != null) payload.put("senderUsername", senderUsername);
            payload.put("type", type != null ? type : "SYSTEM");
            payload.put("title", title != null ? title : "Thông báo hệ thống");
            payload.put("message", message != null ? message : "");
            if (targetUrl != null && !targetUrl.isBlank()) payload.put("targetUrl", targetUrl);
            if (icon != null && !icon.isBlank()) payload.put("icon", icon);
            if (bgClass != null && !bgClass.isBlank()) payload.put("bgClass", bgClass);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            createRestTemplate().postForEntity(notificationServiceUrl, new HttpEntity<>(payload, headers), String.class);
            log.info("Dispatched direct notification [{}] to recipient={}", type, recipientUsername);
        } catch (Exception e) {
            log.warn("Direct notification dispatch failed for recipient={} type={}: {}", recipientUsername, type, e.getMessage());
        }
    }

    public void sendToAllAdmins(
            String senderUsername,
            String type,
            String title,
            String message,
            String targetUrl,
            String icon,
            String bgClass) {
        Set<String> adminUsernames = new LinkedHashSet<>();
        try {
            for (User u : userRepository.findAll()) {
                if (u.getRole() == User.UserRole.ADMIN && u.getUsername() != null && !u.getUsername().isBlank()) {
                    adminUsernames.add(u.getUsername().trim());
                }
            }
        } catch (Exception e) {
            log.warn("Could not query admin users for notification fan-out: {}", e.getMessage());
        }
        if (adminUsernames.isEmpty()) {
            adminUsernames.add("admin");
        }
        for (String adminUser : adminUsernames) {
            sendToUser(adminUser, senderUsername, type, title, message, targetUrl, icon, bgClass);
        }
    }
}
