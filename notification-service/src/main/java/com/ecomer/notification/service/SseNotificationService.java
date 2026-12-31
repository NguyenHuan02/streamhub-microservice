package com.ecomer.notification.service;

import com.ecomer.notification.dto.NotificationDTO;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

@Service
@Slf4j
public class SseNotificationService {

    private final Map<String, CopyOnWriteArrayList<SseEmitter>> emittersByUser = new ConcurrentHashMap<>();

    public SseEmitter subscribe(String username) {
        SseEmitter emitter = new SseEmitter(3600000L); // 1 hour per stream, auto-reconnected by EventSource
        String key = username.trim().toLowerCase();
        CopyOnWriteArrayList<SseEmitter> list = emittersByUser.computeIfAbsent(key, k -> new CopyOnWriteArrayList<>());
        list.add(emitter);

        Runnable cleanup = () -> removeEmitter(key, emitter);
        emitter.onCompletion(cleanup);
        emitter.onTimeout(cleanup);
        emitter.onError((e) -> cleanup.run());

        try {
            emitter.send(SseEmitter.event()
                    .name("INIT")
                    .data("Connected to real-time notification stream for " + username));
            log.info("Client subscribed to SSE notification stream: {} (active tabs={})", username, list.size());
        } catch (IOException e) {
            removeEmitter(key, emitter);
        }

        return emitter;
    }

    /**
     * Keep-alive heartbeat every 10s so API Gateway Netty HttpClient never drops idle SSE streams.
     */
    @Scheduled(fixedRate = 10000)
    public void sendHeartbeat() {
        if (emittersByUser.isEmpty()) return;
        emittersByUser.forEach((key, list) -> {
            for (SseEmitter emitter : list) {
                try {
                    emitter.send(SseEmitter.event().name("HEARTBEAT").data("ping"));
                } catch (Exception e) {
                    removeEmitter(key, emitter);
                }
            }
        });
    }

    public void sendNotificationToUser(String recipientUsername, NotificationDTO notification) {
        if (recipientUsername == null || recipientUsername.isBlank()) return;
        String targetKey = recipientUsername.trim().toLowerCase();

        emittersByUser.forEach((subscriberKey, list) -> {
            boolean isMatch = subscriberKey.equalsIgnoreCase(targetKey)
                    || "all".equalsIgnoreCase(targetKey)
                    || (isAgentAlias(targetKey) && isAgentAlias(subscriberKey));

            if (isMatch) {
                for (SseEmitter sseEmitter : list) {
                    try {
                        sseEmitter.send(SseEmitter.event().name("NOTIFICATION").data(notification));
                        log.info("Sent real-time SSE notification [{}] to subscriber: {}", notification.getType(), subscriberKey);
                    } catch (Exception e) {
                        removeEmitter(subscriberKey, sseEmitter);
                    }
                }
            }
        });
    }

    private void removeEmitter(String key, SseEmitter emitter) {
        List<SseEmitter> list = emittersByUser.get(key);
        if (list != null) {
            list.remove(emitter);
            if (list.isEmpty()) {
                emittersByUser.remove(key, list);
            }
        }
    }

    private boolean isAgentAlias(String username) {
        if (username == null) return false;
        String u = username.toLowerCase();
        return u.equals("agent") || u.equals("nguyen_agent");
    }
}
