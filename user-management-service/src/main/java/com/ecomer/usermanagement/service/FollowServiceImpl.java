package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.FollowResponse;
import com.ecomer.usermanagement.dto.FollowStatsResponse;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.entity.UserFollow;
import com.ecomer.usermanagement.repository.UserFollowRepository;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class FollowServiceImpl implements FollowService {

    private final UserFollowRepository userFollowRepository;
    private final UserRepository userRepository;
    private final org.springframework.amqp.rabbit.core.RabbitTemplate rabbitTemplate;

    @Override
    @Transactional
    public void followUser(String followerUsername, String targetUsername) {
        if (followerUsername == null || targetUsername == null) {
            return;
        }

        if (followerUsername.equalsIgnoreCase(targetUsername)) {
            log.info("User {} cannot follow self", followerUsername);
            return;
        }

        User targetUser = userRepository.findByUsername(targetUsername)
                .orElse(User.builder().username(targetUsername).firstName(targetUsername).lastName("Creator").build());

        User followerUser = userRepository.findByUsername(followerUsername)
                .orElse(User.builder().username(followerUsername).firstName(followerUsername).lastName("User").build());

        if (userFollowRepository.existsByFollowerUsernameAndFollowingUsername(followerUsername, targetUsername)) {
            log.info("User {} is already following {}", followerUsername, targetUsername);
            return;
        }

        String followerFullName = String.format("%s %s", 
                followerUser.getFirstName() != null ? followerUser.getFirstName() : "",
                followerUser.getLastName() != null ? followerUser.getLastName() : "").trim();

        String targetFullName = String.format("%s %s", 
                targetUser.getFirstName() != null ? targetUser.getFirstName() : "",
                targetUser.getLastName() != null ? targetUser.getLastName() : "").trim();

        UserFollow follow = UserFollow.builder()
                .followerUsername(followerUsername)
                .followerFullName(followerFullName.isEmpty() ? followerUsername : followerFullName)
                .followingUsername(targetUsername)
                .followingFullName(targetFullName.isEmpty() ? targetUsername : targetFullName)
                .build();

        userFollowRepository.save(follow);
        log.info("User {} successfully followed {}", followerUsername, targetUsername);

        try {
            java.util.Map<String, Object> eventMap = java.util.Map.of(
                "eventType", "USER_FOLLOWED",
                "followerUsername", followerUsername,
                "targetUsername", targetUsername,
                "timestamp", System.currentTimeMillis()
            );
            rabbitTemplate.convertAndSend(com.ecomer.usermanagement.config.RabbitMQConfig.USER_EXCHANGE, "user.followed", eventMap);
        } catch (Exception e) {
            log.warn("Could not publish user.followed event to RabbitMQ: {}", e.getMessage());
        }
    }

    @Override
    @Transactional
    public void unfollowUser(String followerUsername, String targetUsername) {
        if (followerUsername == null || targetUsername == null) {
            return;
        }

        Optional<UserFollow> followOpt = userFollowRepository.findByFollowerUsernameAndFollowingUsername(followerUsername, targetUsername);
        followOpt.ifPresent(userFollowRepository::delete);
        log.info("User {} unfollowed {}", followerUsername, targetUsername);
    }

    @Override
    @Transactional(readOnly = true)
    public List<FollowResponse> getFollowers(String username, String currentUsername) {
        List<UserFollow> followers = userFollowRepository.findByFollowingUsernameOrderByCreatedAtDesc(username);
        return followers.stream().map(f -> {
            boolean isFollowingBack = currentUsername != null && 
                    userFollowRepository.existsByFollowerUsernameAndFollowingUsername(currentUsername, f.getFollowerUsername());
            return FollowResponse.builder()
                    .id(f.getId())
                    .username(f.getFollowerUsername())
                    .fullName(f.getFollowerFullName())
                    .createdAt(f.getCreatedAt())
                    .isFollowing(isFollowingBack)
                    .build();
        }).collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<FollowResponse> getFollowing(String username, String currentUsername) {
        List<UserFollow> followingList = userFollowRepository.findByFollowerUsernameOrderByCreatedAtDesc(username);
        return followingList.stream().map(f -> {
            boolean isFollowing = currentUsername != null && 
                    userFollowRepository.existsByFollowerUsernameAndFollowingUsername(currentUsername, f.getFollowingUsername());
            return FollowResponse.builder()
                    .id(f.getId())
                    .username(f.getFollowingUsername())
                    .fullName(f.getFollowingFullName())
                    .createdAt(f.getCreatedAt())
                    .isFollowing(isFollowing)
                    .build();
        }).collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public FollowStatsResponse getFollowStats(String username, String currentUsername) {
        long followerCount = userFollowRepository.countByFollowingUsername(username);
        long followingCount = userFollowRepository.countByFollowerUsername(username);
        boolean isFollowing = currentUsername != null && 
                userFollowRepository.existsByFollowerUsernameAndFollowingUsername(currentUsername, username);

        return FollowStatsResponse.builder()
                .username(username)
                .followerCount(followerCount)
                .followingCount(followingCount)
                .isFollowing(isFollowing)
                .build();
    }
}
