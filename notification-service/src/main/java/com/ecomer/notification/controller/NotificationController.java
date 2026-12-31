package com.ecomer.notification.controller;

import com.ecomer.notification.dto.NotificationDTO;
import com.ecomer.notification.service.NotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/notifications")
@RequiredArgsConstructor
@Slf4j
public class NotificationController {

    private final NotificationService notificationService;
    private final com.ecomer.notification.service.SseNotificationService sseNotificationService;

    @GetMapping(value = "/stream/{username}", produces = org.springframework.http.MediaType.TEXT_EVENT_STREAM_VALUE)
    public org.springframework.web.servlet.mvc.method.annotation.SseEmitter subscribeNotificationStream(@PathVariable String username) {
        log.info("SSE subscription request for stream: {}", username);
        return sseNotificationService.subscribe(username);
    }

    @GetMapping("/recipient/{username}")
    public ResponseEntity<List<NotificationDTO>> getNotificationsForRecipient(@PathVariable String username) {
        log.info("GET request for recipient notifications: {}", username);
        return ResponseEntity.ok(notificationService.getNotificationsForUser(username));
    }

    @GetMapping("/recipient/{username}/unread-count")
    public ResponseEntity<Map<String, Long>> getUnreadCount(@PathVariable String username) {
        long count = notificationService.getUnreadCount(username);
        return ResponseEntity.ok(Map.of("unreadCount", count));
    }

    @PutMapping("/{id}/read")
    public ResponseEntity<NotificationDTO> markAsRead(@PathVariable Long id) {
        log.info("PUT request to mark notification {} as read", id);
        return ResponseEntity.ok(notificationService.markAsRead(id));
    }

    @PutMapping("/recipient/{username}/read-all")
    public ResponseEntity<?> markAllAsRead(@PathVariable String username) {
        log.info("PUT request to mark all notifications for {} as read", username);
        notificationService.markAllAsRead(username);
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteNotification(@PathVariable Long id) {
        log.info("DELETE request to remove notification id: {}", id);
        notificationService.deleteNotification(id);
        return ResponseEntity.noContent().build();
    }

    @PostMapping
    public ResponseEntity<NotificationDTO> createNotification(@RequestBody Map<String, String> payload) {
        String recipient = payload.getOrDefault("recipientUsername", "ALL");
        String sender = payload.get("senderUsername");
        String type = payload.getOrDefault("type", "SYSTEM");
        String title = payload.getOrDefault("title", "Thông báo mới");
        String message = payload.get("message");
        String targetUrl = payload.get("targetUrl");
        String icon = payload.get("icon");
        String bgClass = payload.get("bgClass");

        return ResponseEntity.ok(notificationService.createNotification(recipient, sender, type, title, message, targetUrl, icon, bgClass));
    }

    
}
