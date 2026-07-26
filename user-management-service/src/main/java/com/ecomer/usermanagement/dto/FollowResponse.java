package com.ecomer.usermanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FollowResponse {
    private Long id;
    private String username;
    private String fullName;
    private LocalDateTime createdAt;
    private boolean isFollowing;
}
