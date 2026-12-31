package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.repository.PropertyRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Direct HTTP notification dispatcher from product-management-service -> notification-service (:8083),
 * resolving Host usernames & Admin usernames via user-management-service (:8081).
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class DirectNotificationDispatcher {

    private final PropertyRepository propertyRepository;

    @Value("${app.notification-service-url:http://localhost:8083/api/v1/notifications}")
    private String notificationServiceUrl;

    @Value("${app.user-service-url:http://localhost:8081/api/v1}")
    private String userServiceUrl;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String internalSecret;

    private final Map<Long, String> userIdToUsernameCache = new ConcurrentHashMap<>();

    private RestTemplate createRestTemplate() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(2500);
        factory.setReadTimeout(3500);
        return new RestTemplate(factory);
    }

    public void sendToUser(String recipientUsername, String senderUsername, String type, String title, String message, String targetUrl) {
        if (recipientUsername == null || recipientUsername.isBlank()) return;
        try {
            Map<String, String> payload = new LinkedHashMap<>();
            payload.put("recipientUsername", recipientUsername.trim());
            if (senderUsername != null && !senderUsername.isBlank()) payload.put("senderUsername", senderUsername.trim());
            payload.put("type", type != null ? type : "SYSTEM");
            payload.put("title", title != null ? title : "Thông báo hệ thống");
            payload.put("message", message != null ? message : "");
            if (targetUrl != null && !targetUrl.isBlank()) payload.put("targetUrl", targetUrl);
            payload.put("icon", resolveIcon(type));
            payload.put("bgClass", "bg-primary bg-opacity-15");

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            createRestTemplate().postForEntity(notificationServiceUrl, new HttpEntity<>(payload, headers), String.class);
            log.info("Dispatched notification [{}] to {}", type, recipientUsername);
        } catch (Exception e) {
            log.warn("Failed to dispatch notification [{}] to {}: {}", type, recipientUsername, e.getMessage());
        }
    }

    public void sendToHostByAgentOrProperty(Long agentId, Long propertyId, String senderUsername, String type, String title, String message, String targetUrl) {
        Long resolvedAgentId = agentId;
        if (resolvedAgentId == null && propertyId != null) {
            resolvedAgentId = propertyRepository.findById(propertyId).map(Property::getAgentId).orElse(null);
        }
        String hostUsername = resolveUsernameByUserId(resolvedAgentId);
        if (hostUsername != null && !hostUsername.isBlank()) {
            sendToUser(hostUsername, senderUsername, type, title, message, targetUrl);
        }
    }

    public void sendToAllAdmins(String senderUsername, String type, String title, String message, String targetUrl) {
        List<String> admins = fetchAdminUsernames();
        for (String admin : admins) {
            if (senderUsername != null && admin.equalsIgnoreCase(senderUsername)) continue;
            sendToUser(admin, senderUsername, type, title, message, targetUrl);
        }
    }

    public String resolvePropertyName(Long propertyId) {
        if (propertyId == null) return "Cơ sở SmartStay";
        return propertyRepository.findById(propertyId).map(Property::getName).orElse("Cơ sở #" + propertyId);
    }

    private String resolveUsernameByUserId(Long userId) {
        if (userId == null) return null;
        String cached = userIdToUsernameCache.get(userId);
        if (cached != null) return cached;
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.set("X-Internal-Secret", internalSecret);
            ResponseEntity<Map<String, Object>> resp = createRestTemplate().exchange(
                    userServiceUrl + "/users/vip/internal/username/" + userId,
                    HttpMethod.GET,
                    new HttpEntity<>(headers),
                    new ParameterizedTypeReference<>() {}
            );
            Map<String, Object> body = resp.getBody();
            if (body != null && body.get("username") != null) {
                String uname = String.valueOf(body.get("username")).trim();
                if (!uname.isBlank()) {
                    userIdToUsernameCache.put(userId, uname);
                    return uname;
                }
            }
        } catch (Exception e) {
            log.warn("Could not resolve username for userId={}: {}", userId, e.getMessage());
        }
        return null;
    }

    private List<String> fetchAdminUsernames() {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.set("X-Internal-Secret", internalSecret);
            ResponseEntity<List<String>> resp = createRestTemplate().exchange(
                    userServiceUrl + "/users/vip/internal/admin-usernames",
                    HttpMethod.GET,
                    new HttpEntity<>(headers),
                    new ParameterizedTypeReference<>() {}
            );
            if (resp.getBody() != null && !resp.getBody().isEmpty()) {
                return resp.getBody();
            }
        } catch (Exception e) {
            log.warn("Could not fetch admin usernames: {}", e.getMessage());
        }
        return List.of("admin");
    }

    private String resolveIcon(String type) {
        String t = type != null ? type.toUpperCase() : "";
        if (t.contains("CANCEL")) return "fas fa-calendar-xmark text-danger";
        if (t.contains("BOOKING")) return "fas fa-suitcase-rolling text-primary";
        if (t.contains("REVIEW")) return "fas fa-star text-primary";
        if (t.contains("BOOST")) return "fas fa-rocket text-primary";
        return "fas fa-bell text-primary";
    }
}
