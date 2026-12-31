package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.repository.PropertyRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.*;
import java.util.concurrent.CompletableFuture;

/**
 * Publishes real-time notifications from Stay/Automation domain events to notification-service (SSE Push),
 * strictly after PostgreSQL transaction commit so frontend live-reloads always read committed state.
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class AutomationNotificationPublisher {

    private final PropertyRepository propertyRepository;
    private final ObjectMapper objectMapper = new ObjectMapper();

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(3))
            .build();

    @Value("${user-service.url:http://localhost:8081}")
    private String userServiceUrl;

    @Value("${notification-service.url:http://localhost:8083}")
    private String notificationServiceUrl;

    public void notifyPropertyTeamAfterCommit(
            Long propertyId,
            Long agentId,
            List<String> fallbackUsernames,
            String type,
            String title,
            String message,
            String targetUrl,
            String icon,
            String bgClass
    ) {
        Long resolvedAgentId = resolveAgentId(propertyId, agentId);
        List<String> safeFallbacks = fallbackUsernames != null ? new ArrayList<>(fallbackUsernames) : List.of();

        Runnable dispatchTask = () -> CompletableFuture.runAsync(() -> {
            try {
                Set<String> recipients = resolveRecipients(propertyId, resolvedAgentId, safeFallbacks);
                for (String recipient : recipients) {
                    postToNotificationService(recipient, type, title, message, targetUrl, icon, bgClass);
                }
            } catch (Exception ex) {
                log.warn("[AUTO-NOTIF] Could not dispatch real-time notification [{}]: {}", type, ex.getMessage());
            }
        });

        if (TransactionSynchronizationManager.isActualTransactionActive()
                && TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    dispatchTask.run();
                }
            });
        } else {
            dispatchTask.run();
        }
    }

    private Long resolveAgentId(Long propertyId, Long agentId) {
        if (agentId != null && agentId > 0) return agentId;
        if (propertyId != null) {
            return propertyRepository.findById(propertyId)
                    .map(Property::getAgentId)
                    .orElse(null);
        }
        return null;
    }

    private Set<String> resolveRecipients(Long propertyId, Long agentId, List<String> fallbacks) {
        LinkedHashSet<String> recipients = new LinkedHashSet<>();
        try {
            StringBuilder url = new StringBuilder(userServiceUrl)
                    .append("/api/v1/users/public/property-team?");
            boolean hasParam = false;
            if (propertyId != null) {
                url.append("propertyId=").append(propertyId);
                hasParam = true;
            }
            if (agentId != null) {
                if (hasParam) url.append("&");
                url.append("agentId=").append(agentId);
            }
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(url.toString()))
                    .timeout(Duration.ofSeconds(3))
                    .GET()
                    .build();
            HttpResponse<String> resp = httpClient.send(req, HttpResponse.BodyHandlers.ofString());
            if (resp.statusCode() >= 200 && resp.statusCode() < 300 && resp.body() != null) {
                List<String> team = objectMapper.readValue(resp.body(), new TypeReference<List<String>>() {});
                for (String u : team) {
                    if (isValidSystemRecipient(u)) {
                        recipients.add(u.trim());
                    }
                }
            }
        } catch (Exception ex) {
            log.debug("[AUTO-NOTIF] Fallback recipient resolution for propertyId={}: {}", propertyId, ex.getMessage());
        }

        // Only use fallback usernames when property team resolution returned empty
        // (prevents leaking property/booking notifications to admin or external customer usernames)
        if (recipients.isEmpty()) {
            for (String fb : fallbacks) {
                if (isValidSystemRecipient(fb)) {
                    recipients.add(fb.trim());
                }
            }
        }

        return recipients;
    }

    private boolean isValidSystemRecipient(String username) {
        if (username == null || username.isBlank()) return false;
        String u = username.trim();
        return !"admin".equalsIgnoreCase(u)
                && !"superadmin".equalsIgnoreCase(u)
                && !"super_admin".equalsIgnoreCase(u)
                && !"guest_ota".equalsIgnoreCase(u)
                && !"host".equalsIgnoreCase(u)
                && !"anonymousUser".equalsIgnoreCase(u)
                && !"SYSTEM AUTO-JOB".equalsIgnoreCase(u)
                && !"system-scheduler".equalsIgnoreCase(u)
                && !"manual-trigger".equalsIgnoreCase(u);
    }

    private void postToNotificationService(
            String recipientUsername,
            String type,
            String title,
            String message,
            String targetUrl,
            String icon,
            String bgClass
    ) {
        try {
            Map<String, String> payload = new LinkedHashMap<>();
            payload.put("recipientUsername", recipientUsername);
            payload.put("senderUsername", "SYSTEM_AUTO_JOB");
            payload.put("type", type);
            payload.put("title", title);
            payload.put("message", message);
            if (targetUrl != null) payload.put("targetUrl", targetUrl);
            if (icon != null) payload.put("icon", icon);
            if (bgClass != null) payload.put("bgClass", bgClass);

            String json = objectMapper.writeValueAsString(payload);
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(notificationServiceUrl + "/api/v1/notifications"))
                    .timeout(Duration.ofSeconds(4))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(json))
                    .build();

            HttpResponse<String> resp = httpClient.send(req, HttpResponse.BodyHandlers.ofString());
            log.info("[AUTO-NOTIF] Sent [{}] to @{} -> HTTP {}", type, recipientUsername, resp.statusCode());
        } catch (Exception ex) {
            log.warn("[AUTO-NOTIF] Failed sending to @{}: {}", recipientUsername, ex.getMessage());
        }
    }
}
