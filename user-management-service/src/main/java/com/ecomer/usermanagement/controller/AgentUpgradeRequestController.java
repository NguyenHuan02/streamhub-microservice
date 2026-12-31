package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.AgentUpgradeRequestDTO;
import com.ecomer.usermanagement.service.AgentUpgradeRequestService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/users/upgrade-requests")
@RequiredArgsConstructor
public class AgentUpgradeRequestController {

    private final AgentUpgradeRequestService upgradeRequestService;

    @PostMapping
    public ResponseEntity<?> submitUpgradeRequest(@RequestBody Map<String, String> payload, Principal principal) {
        String username = principal != null ? principal.getName() : payload.get("username");
        if (username == null || username.trim().isEmpty()) {
            return ResponseEntity.status(400).body(Map.of("message", "Username is required"));
        }

        try {
            AgentUpgradeRequestDTO saved = upgradeRequestService.submitUpgradeRequest(username, payload);
            return ResponseEntity.ok(saved);
        } catch (IllegalStateException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @GetMapping
    public ResponseEntity<List<AgentUpgradeRequestDTO>> getAllUpgradeRequests() {
        return ResponseEntity.ok(upgradeRequestService.getAllUpgradeRequests());
    }

    @GetMapping("/my-status")
    public ResponseEntity<?> getMyUpgradeStatus(Principal principal) {
        if (principal == null) {
            return ResponseEntity.status(401).build();
        }
        return upgradeRequestService.getMyUpgradeStatus(principal.getName())
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.ok().build());
    }

    @PutMapping("/{id}/approve")
    public ResponseEntity<AgentUpgradeRequestDTO> approveRequest(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> payload) {
        return ResponseEntity.ok(upgradeRequestService.approveRequest(id, payload));
    }

    @PutMapping("/{id}/reject")
    public ResponseEntity<AgentUpgradeRequestDTO> rejectRequest(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> payload) {
        return ResponseEntity.ok(upgradeRequestService.rejectRequest(id, payload));
    }
}
