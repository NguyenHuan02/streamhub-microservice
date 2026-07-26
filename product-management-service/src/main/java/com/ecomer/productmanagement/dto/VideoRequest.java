package com.ecomer.productmanagement.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class VideoRequest {

    @NotBlank(message = "Video title is required")
    private String title;

    private String description;

    private String thumbnailUrl;

    private String videoUrl;

    @NotNull(message = "Category ID is required")
    private Long categoryId;

    private Long userId;

    private String uploaderUsername;

    private String uploaderFullName;

    @Builder.Default
    private Integer duration = 0;

    @Builder.Default
    private String status = "PUBLISHED";

    @Builder.Default
    private Boolean isActive = true;

    @Builder.Default
    private String videoType = "LONG";
}
