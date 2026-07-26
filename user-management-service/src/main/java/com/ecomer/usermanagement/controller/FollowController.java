package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.FollowResponse;
import com.ecomer.usermanagement.dto.FollowStatsResponse;
import com.ecomer.usermanagement.service.FollowService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
public class FollowController {

    private final FollowService followService;

    @PostMapping("/follow/{targetUsername}")
    public ResponseEntity<Void> followUser(@PathVariable String targetUsername, Principal principal) {
        if (principal == null) {
            return ResponseEntity.status(401).build();
        }
        followService.followUser(principal.getName(), targetUsername);
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/unfollow/{targetUsername}")
    public ResponseEntity<Void> unfollowUser(@PathVariable String targetUsername, Principal principal) {
        if (principal == null) {
            return ResponseEntity.status(401).build();
        }
        followService.unfollowUser(principal.getName(), targetUsername);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/{username}/followers")
    public ResponseEntity<List<FollowResponse>> getFollowers(@PathVariable String username, Principal principal) {
        String currentUsername = principal != null ? principal.getName() : null;
        return ResponseEntity.ok(followService.getFollowers(username, currentUsername));
    }

    @GetMapping("/{username}/following")
    public ResponseEntity<List<FollowResponse>> getFollowing(@PathVariable String username, Principal principal) {
        String currentUsername = principal != null ? principal.getName() : null;
        return ResponseEntity.ok(followService.getFollowing(username, currentUsername));
    }

    @GetMapping("/{username}/follow-stats")
    public ResponseEntity<FollowStatsResponse> getFollowStats(@PathVariable String username, Principal principal) {
        String currentUsername = principal != null ? principal.getName() : null;
        return ResponseEntity.ok(followService.getFollowStats(username, currentUsername));
    }
}
