package com.ecomer.support.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.util.*;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Real-time SSE hub (with 15s keep-alive heartbeat, async non-blocking fan-out, and typing events)
 * + Direct Notification dispatcher (to notification-service :8083).
 */
@Slf4j
@Service
public class SupportRealtimeService {

    @Value("${app.notification-service-url:http://localhost:8083/api/v1/notifications}")
    private String notificationServiceUrl;

    @Value("${app.user-service-url:http://localhost:8081/api/v1}")
    private String userServiceUrl;

    private final CopyOnWriteArrayList<SseEmitter> emitters = new CopyOnWriteArrayList<>();
    private final RestTemplate restTemplate;
    private final ExecutorService sseExecutor = Executors.newCachedThreadPool(r -> {
        Thread t = new Thread(r, "support-sse-dispatch");
        t.setDaemon(true);
        return t;
    });

    public SupportRealtimeService() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(2000);
        factory.setReadTimeout(3000);
        this.restTemplate = new RestTemplate(factory);
    }

    public SseEmitter registerEmitter() {
        // 0L = no server-side idle timeout; keep-alive heartbeat keeps proxies & browsers alive
        SseEmitter emitter = new SseEmitter(0L);
        emitters.add(emitter);
        emitter.onCompletion(() -> emitters.remove(emitter));
        emitter.onTimeout(() -> emitters.remove(emitter));
        emitter.onError(e -> emitters.remove(emitter));
        try {
            emitter.send(SseEmitter.event()
                    .name("connected")
                    .data(Map.of(
                            "status", "connected",
                            "service", "support-service",
                            "timestamp", System.currentTimeMillis()
                    ), MediaType.APPLICATION_JSON));
        } catch (Exception ignored) {
            emitters.remove(emitter);
        }
        return emitter;
    }

    /**
     * Sends a lightweight SSE ping every 15s so API Gateway, Nginx, and browsers never close idle SSE streams.
     */
    @Scheduled(fixedDelay = 15000)
    public void sendHeartbeat() {
        if (emitters.isEmpty()) return;
        List<SseEmitter> dead = new ArrayList<>();
        Map<String, Object> pingPayload = Map.of("ts", System.currentTimeMillis());
        for (SseEmitter emitter : emitters) {
            try {
                emitter.send(SseEmitter.event().name("ping").data(pingPayload, MediaType.APPLICATION_JSON));
            } catch (Exception ex) {
                dead.add(emitter);
            }
        }
        if (!dead.isEmpty()) {
            emitters.removeAll(dead);
        }
    }

    public void broadcastEvent(String eventName, Object payload) {
        if (emitters.isEmpty()) return;
        sseExecutor.submit(() -> {
            List<SseEmitter> dead = new ArrayList<>();
            for (SseEmitter emitter : emitters) {
                try {
                    emitter.send(SseEmitter.event()
                            .id(UUID.randomUUID().toString())
                            .name(eventName)
                            .data(payload, MediaType.APPLICATION_JSON));
                } catch (Exception ex) {
                    dead.add(emitter);
                }
            }
            if (!dead.isEmpty()) {
                emitters.removeAll(dead);
            }
        });
    }

    public void broadcastTyping(Long ticketId, String senderUsername, String senderName, String senderRole, boolean typing) {
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("ticketId", ticketId);
        payload.put("senderUsername", senderUsername);
        payload.put("senderName", senderName);
        payload.put("senderRole", senderRole);
        payload.put("typing", typing);
        payload.put("ts", System.currentTimeMillis());
        broadcastEvent("typing", payload);
    }

    public int getActiveClientCount() {
        return emitters.size();
    }

    public void notifyUser(String recipientUsername, String senderUsername, String type, String title, String message, String targetUrl) {
        if (recipientUsername == null || recipientUsername.isBlank()) return;
        sseExecutor.submit(() -> {
            try {
                Map<String, String> payload = new LinkedHashMap<>();
                payload.put("recipientUsername", recipientUsername.trim());
                payload.put("senderUsername", senderUsername != null ? senderUsername : "support-system");
                payload.put("type", type);
                payload.put("title", title);
                payload.put("message", message);
                if (targetUrl != null && !targetUrl.isBlank()) payload.put("targetUrl", targetUrl);
                payload.put("icon", "fa-headset");
                payload.put("bgClass", "bg-primary");

                HttpHeaders headers = new HttpHeaders();
                headers.setContentType(MediaType.APPLICATION_JSON);
                restTemplate.postForEntity(notificationServiceUrl, new HttpEntity<>(payload, headers), String.class);
            } catch (Exception ex) {
                log.debug("[SUPPORT-NOTIFY] Could not dispatch notification to {}: {}", recipientUsername, ex.getMessage());
            }
        });
    }

    @SuppressWarnings("unchecked")
    public void notifyAdmins(String senderUsername, String type, String title, String message) {
        sseExecutor.submit(() -> {
            Set<String> admins = new LinkedHashSet<>();
            try {
                List<String> list = restTemplate.getForObject(userServiceUrl + "/users/vip/internal/admin-usernames", List.class);
                if (list != null) {
                    for (Object item : list) {
                        if (item != null && !String.valueOf(item).isBlank()) {
                            admins.add(String.valueOf(item).trim());
                        }
                    }
                }
            } catch (Exception ignored) {}
            if (admins.isEmpty()) admins.add("admin");

            for (String adminUser : admins) {
                notifyUser(adminUser, senderUsername, type, title, message, "/admin/support");
            }
        });
    }
}
