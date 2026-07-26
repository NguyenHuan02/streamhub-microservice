package com.ecomer.notification.service;

import com.ecomer.notification.dto.NotificationDTO;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Service
@Slf4j
public class SseNotificationService {

    private final Map<String, SseEmitter> emitters = new ConcurrentHashMap<>();

    public SseEmitter subscribe(String username) {
        SseEmitter emitter = new SseEmitter(1800000L);
        String key = username.toLowerCase();
        emitters.put(key, emitter);

        emitter.onCompletion(() -> emitters.remove(key));
        emitter.onTimeout(() -> emitters.remove(key));
        emitter.onError((e) -> emitters.remove(key));

        try {
            emitter.send(SseEmitter.event()
                    .name("INIT")
                    .data("Connected to real-time notification stream for " + username));
            log.info("Client subscribed to SSE notification stream: {}", username);
        } catch (IOException e) {
            emitters.remove(key);
        }

        return emitter;
    }

    public void sendNotificationToUser(String recipientUsername, NotificationDTO notification) {
        if (recipientUsername == null) return;
        String targetKey = recipientUsername.toLowerCase();
        
        emitters.forEach((subscriberKey, sseEmitter) -> {
            boolean isMatch = subscriberKey.equalsIgnoreCase(targetKey) 
                    || "all".equalsIgnoreCase(targetKey)
                    || (isAgentAlias(targetKey) && isAgentAlias(subscriberKey));

            if (isMatch) {
                try {
                    sseEmitter.send(SseEmitter.event().name("NOTIFICATION").data(notification));
                    log.info("Sent real-time SSE notification to subscriber: {}", subscriberKey);
                } catch (IOException e) {
                    emitters.remove(subscriberKey);
                }
            }
        });
    }

    private boolean isAgentAlias(String username) {
        if (username == null) return false;
        String u = username.toLowerCase();
        return u.equals("agent") || u.equals("nguyen_agent") || u.equals("admin");
    }
}
