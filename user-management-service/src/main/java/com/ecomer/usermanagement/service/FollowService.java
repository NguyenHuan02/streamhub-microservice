package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.FollowResponse;
import com.ecomer.usermanagement.dto.FollowStatsResponse;

import java.util.List;

public interface FollowService {
    void followUser(String followerUsername, String targetUsername);
    void unfollowUser(String followerUsername, String targetUsername);
    List<FollowResponse> getFollowers(String username, String currentUsername);
    List<FollowResponse> getFollowing(String username, String currentUsername);
    FollowStatsResponse getFollowStats(String username, String currentUsername);
}
