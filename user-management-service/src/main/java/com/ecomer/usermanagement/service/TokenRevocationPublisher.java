package com.ecomer.usermanagement.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestTemplate;

import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

/**
 * Pushes immediate JWT revocation events to API Gateway on logout, password change,
 * password reset, account lock/deactivation, or deletion.
 */
@Slf4j
@Service
public class TokenRevocationPublisher {

    @Value("${api-gateway.url:http://localhost:8080}")
    private String gatewayUrl;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    private final RestTemplate restTemplate;

    public TokenRevocationPublisher() {
        SimpleClientHttpRequestFactory rf = new SimpleClientHttpRequestFactory();
        rf.setConnectTimeout(1500);
        rf.setReadTimeout(2000);
        this.restTemplate = new RestTemplate(rf);
    }

    public void revokeToken(String rawToken) {
        if (!StringUtils.hasText(rawToken)) return;
        Map<String, Object> body = new HashMap<>();
        body.put("token", rawToken.trim());
        pushAsync(body, "token-logout");
    }

    public void revokeAllUserSessions(String username, String reason) {
        if (!StringUtils.hasText(username)) return;
        Map<String, Object> body = new HashMap<>();
        body.put("username", username.trim());
        pushAsync(body, "user-" + reason + ":" + username.trim());
    }

    private void pushAsync(Map<String, Object> body, String tag) {
        CompletableFuture.runAsync(() -> {
            try {
                HttpHeaders headers = new HttpHeaders();
                headers.setContentType(MediaType.APPLICATION_JSON);
                headers.set("X-Internal-Secret", internalSecret);
                HttpEntity<Map<String, Object>> req = new HttpEntity<>(body, headers);
                restTemplate.postForEntity(gatewayUrl + "/api/v1/internal/auth/revoke", req, String.class);
                log.info("[JWT-REVOKE] Pushed revocation [{}] to API Gateway", tag);
            } catch (Exception ex) {
                log.warn("[JWT-REVOKE] Could not push revocation [{}] to Gateway: {}", tag, ex.getMessage());
            }
        });
    }
}
