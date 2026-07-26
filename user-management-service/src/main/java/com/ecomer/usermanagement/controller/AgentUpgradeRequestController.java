package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.config.RabbitMQConfig;
import com.ecomer.usermanagement.dto.AgentUpgradeRequestDTO;
import com.ecomer.usermanagement.entity.AgentUpgradeRequest;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.AgentUpgradeRequestRepository;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Slf4j
@RestController
@RequestMapping("/users/upgrade-requests")
@RequiredArgsConstructor
public class AgentUpgradeRequestController {

    private final AgentUpgradeRequestRepository requestRepository;
    private final UserRepository userRepository;
    private final RabbitTemplate rabbitTemplate;

    @PostMapping
    public ResponseEntity<?> submitUpgradeRequest(@RequestBody Map<String, String> payload, Principal principal) {
        if (principal == null) {
            return ResponseEntity.status(401).body(Map.of("message", "Full authentication required"));
        }

        String username = principal.getName();
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found: " + username));

        if (user.getRole() == User.UserRole.MODERATOR || user.getRole() == User.UserRole.ADMIN) {
            return ResponseEntity.badRequest().body(Map.of("message", "Tài khoản của bạn đã là Agent hoặc Admin!"));
        }

        String channelName = payload.getOrDefault("channelName", username + " Creator Channel");
        String reason = payload.getOrDefault("reason", "Tôi muốn đăng bài và sáng tạo nội dung video.");

        // Check if an existing upgrade request already exists for this user, if so update it
        AgentUpgradeRequest request = requestRepository.findTopByUsernameOrderByCreatedAtDesc(username)
                .map(existing -> {
                    log.info("Updating existing agent upgrade request (ID: {}) for user: {}", existing.getId(), username);
                    existing.setChannelName(channelName);
                    existing.setReason(reason);
                    existing.setStatus(AgentUpgradeRequest.RequestStatus.PENDING);
                    existing.setAdminNote("Phiếu đã được người dùng cập nhật lại.");
                    return existing;
                })
                .orElseGet(() -> {
                    log.info("Creating new agent upgrade request for user: {}", username);
                    return AgentUpgradeRequest.builder()
                            .userId(user.getId())
                            .username(user.getUsername())
                            .email(user.getEmail())
                            .fullName((user.getFirstName() + " " + user.getLastName()).trim())
                            .channelName(channelName)
                            .reason(reason)
                            .status(AgentUpgradeRequest.RequestStatus.PENDING)
                            .build();
                });

        requestRepository.save(request);
        return ResponseEntity.ok(convertToDTO(request));
    }

    @GetMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<List<AgentUpgradeRequestDTO>> getAllUpgradeRequests() {
        List<AgentUpgradeRequest> requests = requestRepository.findAllByOrderByCreatedAtDesc();
        List<AgentUpgradeRequestDTO> dtos = requests.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
        return ResponseEntity.ok(dtos);
    }

    @GetMapping("/my-status")
    public ResponseEntity<?> getMyUpgradeStatus(Principal principal) {
        if (principal == null) {
            return ResponseEntity.status(401).build();
        }
        String username = principal.getName();
        java.util.Optional<User> userOpt = userRepository.findByUsername(username);

        return requestRepository.findTopByUsernameOrderByCreatedAtDesc(username)
                .map(req -> {
                    if (req.getStatus() == AgentUpgradeRequest.RequestStatus.APPROVED &&
                            userOpt.isPresent() && userOpt.get().getRole() == User.UserRole.USER) {
                        req.setStatus(AgentUpgradeRequest.RequestStatus.REJECTED);
                        req.setAdminNote("Quyền Creator đã bị thu hồi bởi Admin.");
                        requestRepository.save(req);
                    }
                    return ResponseEntity.ok(convertToDTO(req));
                })
                .orElseGet(() -> ResponseEntity.ok().build());
    }

    @PutMapping("/{id}/approve")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> approveRequest(@PathVariable Long id, @RequestBody(required = false) Map<String, String> payload) {
        AgentUpgradeRequest request = requestRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Upgrade request not found: " + id));

        User user = userRepository.findById(request.getUserId())
                .or(() -> userRepository.findByUsername(request.getUsername()))
                .orElseThrow(() -> new RuntimeException("User not found for request: " + id));

        // Upgrade user role to MODERATOR (AGENT)
        user.setRole(User.UserRole.MODERATOR);
        userRepository.save(user);

        String note = payload != null ? payload.getOrDefault("note", "Đã duyệt nâng cấp lên Creator Agent.") : "Đã duyệt nâng cấp lên Creator Agent.";
        request.setStatus(AgentUpgradeRequest.RequestStatus.APPROVED);
        request.setAdminNote(note);
        requestRepository.save(request);

        log.info("Successfully upgraded user {} (ID: {}) to MODERATOR role.", user.getUsername(), user.getId());

        // Publish notification event to RabbitMQ for recipient user
        try {
            Map<String, Object> eventMap = Map.of(
                "eventType", "AGENT_UPGRADE_APPROVED",
                "recipientUsername", request.getUsername(),
                "adminNote", note,
                "timestamp", System.currentTimeMillis()
            );
            rabbitTemplate.convertAndSend(RabbitMQConfig.USER_EXCHANGE, "user.upgrade.approved", eventMap);
            log.info("Published AGENT_UPGRADE_APPROVED notification event for user: {}", request.getUsername());
        } catch (Exception e) {
            log.warn("Could not publish AGENT_UPGRADE_APPROVED event to RabbitMQ: {}", e.getMessage());
        }

        return ResponseEntity.ok(convertToDTO(request));
    }

    @PutMapping("/{id}/reject")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> rejectRequest(@PathVariable Long id, @RequestBody(required = false) Map<String, String> payload) {
        AgentUpgradeRequest request = requestRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Upgrade request not found: " + id));

        String note = payload != null ? payload.getOrDefault("note", "Yêu cầu chưa đủ điều kiện nâng cấp.") : "Yêu cầu chưa đủ điều kiện nâng cấp.";
        request.setStatus(AgentUpgradeRequest.RequestStatus.REJECTED);
        request.setAdminNote(note);
        requestRepository.save(request);

        log.info("Rejected agent upgrade request ID: {} for user: {}", id, request.getUsername());

        // Publish notification event to RabbitMQ for recipient user
        try {
            Map<String, Object> eventMap = Map.of(
                "eventType", "AGENT_UPGRADE_REJECTED",
                "recipientUsername", request.getUsername(),
                "adminNote", note,
                "timestamp", System.currentTimeMillis()
            );
            rabbitTemplate.convertAndSend(RabbitMQConfig.USER_EXCHANGE, "user.upgrade.rejected", eventMap);
            log.info("Published AGENT_UPGRADE_REJECTED notification event for user: {}", request.getUsername());
        } catch (Exception e) {
            log.warn("Could not publish AGENT_UPGRADE_REJECTED event to RabbitMQ: {}", e.getMessage());
        }

        return ResponseEntity.ok(convertToDTO(request));
    }

    private AgentUpgradeRequestDTO convertToDTO(AgentUpgradeRequest req) {
        return AgentUpgradeRequestDTO.builder()
                .id(req.getId())
                .userId(req.getUserId())
                .username(req.getUsername())
                .email(req.getEmail())
                .fullName(req.getFullName())
                .channelName(req.getChannelName())
                .reason(req.getReason())
                .status(req.getStatus())
                .adminNote(req.getAdminNote())
                .createdAt(req.getCreatedAt())
                .updatedAt(req.getUpdatedAt())
                .build();
    }
}
