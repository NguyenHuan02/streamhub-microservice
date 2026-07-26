package com.ecomer.productmanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VideoResponse {
    private Long id;
    private String title;
    private String slug;
    private String description;
    private String thumbnailUrl;
    private String videoUrl;
    private CategoryResponse category;
    private Long userId;
    private String uploaderUsername;
    private String uploaderFullName;
    private Integer duration;
    private Long views;
    private String status;
    private Boolean isActive;
    private String videoType;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
