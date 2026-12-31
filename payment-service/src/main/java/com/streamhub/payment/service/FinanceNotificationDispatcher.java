package com.streamhub.payment.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

import java.time.Duration;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Non-blocking reactive HTTP notification dispatcher for payment-service -> notification-service (:8083).
 */
@Slf4j
@Service
public class FinanceNotificationDispatcher {

    private final WebClient webClient = WebClient.builder().build();
    private final Map<String, String> hostIdToUsernameCache = new ConcurrentHashMap<>();

    @Value("${app.notification-service-url:http://localhost:8083/api/v1/notifications}")
    private String notificationServiceUrl;

    @Value("${app.user-service-url:http://localhost:8081/api/v1}")
    private String userServiceUrl;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String internalSecret;

    public void notifyHostByHostId(String hostId, String sender, String type, String title, String message, String targetUrl) {
        if (hostId == null || hostId.isBlank()) return;
        resolveUsername(hostId.trim())
                .flatMap(username -> postNotification(username, sender, type, title, message, targetUrl))
                .subscribe(
                        ok -> {},
                        err -> log.warn("Finance notification to hostId={} failed: {}", hostId, err.getMessage())
                );
    }

    public void notifyAllAdmins(String sender, String type, String title, String message, String targetUrl) {
        fetchAdminUsernames()
                .flatMapIterable(list -> list)
                .flatMap(admin -> postNotification(admin, sender, type, title, message, targetUrl))
                .subscribe(
                        ok -> {},
                        err -> log.warn("Finance notification to admins failed: {}", err.getMessage())
                );
    }

    public Mono<Boolean> setHostAccountLockStatus(String hostId, boolean locked, String reason) {
        if (hostId == null || hostId.isBlank()) return Mono.just(false);
        return webClient.put()
                .uri(userServiceUrl + "/users/vip/internal/hosts/" + hostId.trim() + "/lock-status")
                .header("X-Internal-Secret", internalSecret)
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(Map.of("locked", locked, "reason", reason != null ? reason : ""))
                .retrieve()
                .bodyToMono(String.class)
                .timeout(Duration.ofSeconds(4))
                .map(resp -> true)
                .onErrorResume(e -> {
                    log.warn("Failed to set lock={} for hostId={}: {}", locked, hostId, e.getMessage());
                    return Mono.just(false);
                });
    }

    private Mono<String> resolveUsername(String hostId) {
        String cached = hostIdToUsernameCache.get(hostId);
        if (cached != null) return Mono.just(cached);
        return webClient.get()
                .uri(userServiceUrl + "/users/vip/internal/username/" + hostId)
                .header("X-Internal-Secret", internalSecret)
                .retrieve()
                .bodyToMono(new ParameterizedTypeReference<Map<String, Object>>() {})
                .timeout(Duration.ofSeconds(3))
                .mapNotNull(map -> map != null && map.get("username") != null ? String.valueOf(map.get("username")).trim() : null)
                .filter(u -> !u.isBlank())
                .doOnNext(u -> hostIdToUsernameCache.put(hostId, u))
                .onErrorResume(e -> Mono.empty());
    }

    private Mono<List<String>> fetchAdminUsernames() {
        return webClient.get()
                .uri(userServiceUrl + "/users/vip/internal/admin-usernames")
                .header("X-Internal-Secret", internalSecret)
                .retrieve()
                .bodyToMono(new ParameterizedTypeReference<List<String>>() {})
                .timeout(Duration.ofSeconds(3))
                .onErrorReturn(List.of("admin"));
    }

    private Mono<String> postNotification(String recipient, String sender, String type, String title, String message, String targetUrl) {
        Map<String, String> payload = new LinkedHashMap<>();
        payload.put("recipientUsername", recipient);
        if (sender != null && !sender.isBlank()) payload.put("senderUsername", sender);
        payload.put("type", type);
        payload.put("title", title);
        payload.put("message", message);
        if (targetUrl != null && !targetUrl.isBlank()) payload.put("targetUrl", targetUrl);
        String icon = type.contains("LOCK")
                ? "fas fa-lock text-danger"
                : (type.contains("WARNING") || type.contains("DEBT")
                    ? "fas fa-triangle-exclamation text-warning"
                    : (type.contains("REJECT") ? "fas fa-circle-xmark text-danger" : "fas fa-file-invoice-dollar text-primary"));
        String bg = type.contains("LOCK") || type.contains("REJECT")
                ? "bg-danger bg-opacity-15"
                : (type.contains("WARNING") ? "bg-warning bg-opacity-15" : "bg-primary bg-opacity-15");
        payload.put("icon", icon);
        payload.put("bgClass", bg);

        return webClient.post()
                .uri(notificationServiceUrl)
                .contentType(MediaType.APPLICATION_JSON)
                .bodyValue(payload)
                .retrieve()
                .bodyToMono(String.class)
                .timeout(Duration.ofSeconds(4))
                .onErrorResume(e -> {
                    log.warn("POST notification [{}] to {} failed: {}", type, recipient, e.getMessage());
                    return Mono.empty();
                });
    }
}
