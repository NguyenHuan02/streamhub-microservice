package com.ecomer.notification.service;

import com.ecomer.notification.dto.NotificationDTO;
import com.ecomer.notification.entity.Notification;
import com.ecomer.notification.repository.NotificationRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final SseNotificationService sseNotificationService;

    @Transactional(readOnly = true)
    public List<NotificationDTO> getNotificationsForUser(String username) {
        log.info("Fetching notifications for recipient: {}", username);
        return notificationRepository.findByRecipientUsernameIgnoreCase(username)
                .stream()
                .map(NotificationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public long getUnreadCount(String username) {
        return notificationRepository.countUnreadByRecipientUsername(username);
    }

    @Transactional(rollbackFor = Throwable.class)
    public NotificationDTO markAsRead(Long id) {
        Notification notification = notificationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Notification not found with id: " + id));
        notification.setIsRead(true);
        return NotificationDTO.fromEntity(notificationRepository.save(notification));
    }

    @Transactional(rollbackFor = Throwable.class)
    public void markAllAsRead(String username) {
        List<Notification> list = notificationRepository.findByRecipientUsernameIgnoreCase(username);
        list.forEach(n -> n.setIsRead(true));
        notificationRepository.saveAll(list);
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteNotification(Long id) {
        log.info("Deleting notification with id: {}", id);
        notificationRepository.deleteById(id);
    }

    @Transactional(rollbackFor = Throwable.class)
    public NotificationDTO createNotification(String recipient, String sender, String type, String title, String message, String targetUrl, String icon, String bgClass) {
        Notification notif = Notification.builder()
                .recipientUsername(recipient)
                .senderUsername(sender)
                .type(type)
                .title(title)
                .message(message)
                .targetUrl(targetUrl)
                .icon(icon != null ? icon : getDefaultIcon(type))
                .bgClass(bgClass != null ? bgClass : getDefaultBgClass(type))
                .isRead(false)
                .createdAt(LocalDateTime.now())
                .build();

        Notification saved = notificationRepository.save(notif);
        log.info("Created notification ID: {} for recipient: {}", saved.getId(), recipient);
        
        NotificationDTO dto = NotificationDTO.fromEntity(saved);
        if (sseNotificationService != null) {
            // Chỉ đẩy thông báo SSE tới client SAU KHI transaction DB đã commit thành công
            if (TransactionSynchronizationManager.isActualTransactionActive()
                    && TransactionSynchronizationManager.isSynchronizationActive()) {
                TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                    @Override
                    public void afterCommit() {
                        sseNotificationService.sendNotificationToUser(recipient, dto);
                    }
                });
            } else {
                sseNotificationService.sendNotificationToUser(recipient, dto);
            }
        }

        return dto;
    }

    private String getDefaultIcon(String type) {
        if ("NEW_FOLLOW".equalsIgnoreCase(type)) return "fas fa-user-plus text-info";
        if ("NEW_VIDEO".equalsIgnoreCase(type)) return "fas fa-video text-danger";
        if ("NEW_COMMENT".equalsIgnoreCase(type)) return "far fa-comment-dots text-primary";
        if ("REPLY_COMMENT".equalsIgnoreCase(type)) return "fas fa-reply text-success";
        if ("NEW_LIKE".equalsIgnoreCase(type)) return "fas fa-heart text-danger";
        return "fas fa-shield-alt text-warning";
    }

    private String getDefaultBgClass(String type) {
        if ("NEW_FOLLOW".equalsIgnoreCase(type)) return "bg-info bg-opacity-20";
        if ("NEW_VIDEO".equalsIgnoreCase(type)) return "bg-danger bg-opacity-20";
        if ("NEW_COMMENT".equalsIgnoreCase(type)) return "bg-primary bg-opacity-20";
        if ("REPLY_COMMENT".equalsIgnoreCase(type)) return "bg-success bg-opacity-20";
        if ("NEW_LIKE".equalsIgnoreCase(type)) return "bg-danger bg-opacity-20";
        return "bg-warning bg-opacity-20";
    }
}
