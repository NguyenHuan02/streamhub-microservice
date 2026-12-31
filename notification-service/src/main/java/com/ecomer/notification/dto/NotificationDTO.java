package com.ecomer.notification.dto;

import com.ecomer.notification.entity.Notification;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NotificationDTO {
    private Long id;
    private String recipientUsername;
    private String senderUsername;
    private String type;
    private String title;
    private String message;
    private String targetUrl;
    private String icon;
    private String bgClass;
    private Boolean isRead;
    private LocalDateTime createdAt;
    private String timeFormatted;

    public static NotificationDTO fromEntity(Notification entity) {
        return NotificationDTO.builder()
                .id(entity.getId())
                .recipientUsername(entity.getRecipientUsername())
                .senderUsername(entity.getSenderUsername())
                .type(entity.getType())
                .title(entity.getTitle())
                .message(entity.getMessage())
                .targetUrl(entity.getTargetUrl())
                .icon(entity.getIcon())
                .bgClass(entity.getBgClass())
                .isRead(entity.getIsRead())
                .createdAt(entity.getCreatedAt())
                .build();
    }

}
