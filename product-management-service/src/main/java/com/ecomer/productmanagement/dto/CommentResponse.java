package com.ecomer.productmanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CommentResponse {

    private Long id;
    private Long videoId;
    private Long userId;
    private String username;
    private String userFullName;
    private String content;
    private Long parentId;
    private LocalDateTime createdAt;

    @Builder.Default
    private List<CommentResponse> replies = new ArrayList<>();
}
