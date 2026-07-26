package com.ecomer.usermanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FollowStatsResponse {
    private String username;
    private long followerCount;
    private long followingCount;
    private boolean isFollowing;
}
