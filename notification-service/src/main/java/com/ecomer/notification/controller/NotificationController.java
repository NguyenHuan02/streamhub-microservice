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
    private final com.ecomer.notification.service.EmailNotificationService emailNotificationService;

    @org.springframework.beans.factory.annotation.Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    private boolean isValidInternalSecret(String provided) {
        return provided != null && !provided.isBlank()
                && java.security.MessageDigest.isEqual(
                internalSecret.getBytes(java.nio.charset.StandardCharsets.UTF_8),
                provided.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    }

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

    @PostMapping("/internal/email/booking-confirmation")
    public ResponseEntity<Map<String, Object>> sendBookingConfirmationEmail(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestBody Map<String, String> payload) {
        if (!isValidInternalSecret(secret)) {
            return ResponseEntity.status(403).body(Map.of("error", "Forbidden internal email endpoint"));
        }
        return ResponseEntity.ok(emailNotificationService.sendBookingConfirmationWithQr(
                payload.get("toEmail"),
                payload.getOrDefault("guestName", "Quý khách"),
                payload.getOrDefault("bookingCode", "BK-000"),
                payload.getOrDefault("propertyName", "SmartStay Partner"),
                payload.getOrDefault("roomName", "Standard Room"),
                payload.getOrDefault("checkInDate", ""),
                payload.getOrDefault("checkOutDate", ""),
                payload.getOrDefault("totalAmount", "0đ"),
                payload.getOrDefault("vatNote", "Đã bao gồm VAT")));
    }

    @PostMapping("/internal/email/otp")
    public ResponseEntity<Map<String, Object>> sendOtpEmail(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestBody Map<String, Object> payload) {
        if (!isValidInternalSecret(secret)) {
            return ResponseEntity.status(403).body(Map.of("error", "Forbidden internal email endpoint"));
        }
        int ttl = payload.get("ttlMinutes") instanceof Number n ? n.intValue() : 10;
        return ResponseEntity.ok(emailNotificationService.sendOtpEmail(
                String.valueOf(payload.getOrDefault("toEmail", "")),
                String.valueOf(payload.getOrDefault("username", "")),
                String.valueOf(payload.getOrDefault("purpose", "Xác thực bảo mật")),
                String.valueOf(payload.getOrDefault("otpCode", "")),
                ttl));
    }

    @PostMapping("/internal/email/debt-warning")
    public ResponseEntity<Map<String, Object>> sendDebtWarningEmail(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestBody Map<String, String> payload) {
        if (!isValidInternalSecret(secret)) {
            return ResponseEntity.status(403).body(Map.of("error", "Forbidden internal email endpoint"));
        }
        return ResponseEntity.ok(emailNotificationService.sendHostDebtWarningEmail(
                payload.get("toEmail"),
                payload.getOrDefault("hostName", "Đối tác Host"),
                payload.getOrDefault("walletCode", ""),
                payload.getOrDefault("debtAmount", "0đ"),
                payload.getOrDefault("lockDeadline", "48 giờ")));
    }

    @PostMapping("/internal/email/withdrawal-receipt")
    public ResponseEntity<Map<String, Object>> sendWithdrawalReceiptEmail(
            @RequestHeader(value = "X-Internal-Secret", required = false) String secret,
            @RequestBody Map<String, String> payload) {
        if (!isValidInternalSecret(secret)) {
            return ResponseEntity.status(403).body(Map.of("error", "Forbidden internal email endpoint"));
        }
        return ResponseEntity.ok(emailNotificationService.sendWalletWithdrawalReceiptEmail(
                payload.get("toEmail"),
                payload.getOrDefault("hostName", "Đối tác Host"),
                payload.getOrDefault("walletCode", ""),
                payload.getOrDefault("settlementCode", ""),
                payload.getOrDefault("amount", "0đ"),
                payload.getOrDefault("bankInfo", "")));
    }
}
