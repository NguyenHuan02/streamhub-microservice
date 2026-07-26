package com.ecomer.notification.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "notifications")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "recipient_username", nullable = false)
    private String recipientUsername;

    @Column(name = "sender_username")
    private String senderUsername;

    @Column(nullable = false)
    private String type; // NEW_FOLLOW, NEW_VIDEO, NEW_COMMENT, REPLY_COMMENT, NEW_LIKE, SYSTEM

    @Column(nullable = false)
    private String title;

    @Column(length = 1000)
    private String message;

    private String targetUrl;

    private String icon;

    private String bgClass;

    @Column(name = "is_read", nullable = false)
    private Boolean isRead;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;
}
