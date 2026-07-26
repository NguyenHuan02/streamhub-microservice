package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "videos")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Video {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    @Column(unique = true, nullable = false)
    private String slug;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "thumbnail_url")
    private String thumbnailUrl;

    @Column(name = "video_url")
    private String videoUrl;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @Column(name = "user_id")
    private Long userId;

    @Column(name = "uploader_username")
    private String uploaderUsername;

    @Column(name = "uploader_full_name")
    private String uploaderFullName;

    @Builder.Default
    @Column(nullable = false)
    private Integer duration = 0; // Duration in seconds

    @Builder.Default
    @Column(nullable = false)
    private Long views = 0L;

    @Builder.Default
    @Column(nullable = false)
    private String status = "PUBLISHED"; // e.g. PUBLISHED, DRAFT, ARCHIVED

    @Column(name = "is_active")
    @Builder.Default
    private Boolean isActive = true;

    @Column(name = "video_type", nullable = false)
    @Builder.Default
    private String videoType = "LONG"; // LONG or SHORT

    @Column(name = "created_at")
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "updated_at")
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();

    @PreUpdate
    private void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
