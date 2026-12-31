package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.config.RabbitMQConfig;
import com.ecomer.usermanagement.dto.AgentUpgradeRequestDTO;
import com.ecomer.usermanagement.entity.AgentUpgradeRequest;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.exception.ResourceNotFoundException;
import com.ecomer.usermanagement.repository.AgentUpgradeRequestRepository;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(rollbackFor = Throwable.class)
public class AgentUpgradeRequestService {

    private final AgentUpgradeRequestRepository requestRepository;
    private final UserRepository userRepository;
    private final RabbitTemplate rabbitTemplate;
    private final DirectNotificationClient notificationClient;

    @CacheEvict(value = "users", allEntries = true)
    public AgentUpgradeRequestDTO submitUpgradeRequest(String username, Map<String, String> payload) {
        User user = userRepository.findByUsername(username.trim()).orElse(null);

        if (user != null && (user.getRole() == User.UserRole.MODERATOR || user.getRole() == User.UserRole.ADMIN)) {
            throw new IllegalStateException("Tài khoản của bạn đã là Agent hoặc Admin!");
        }

        String channelName = payload.getOrDefault("channelName", username + " Creator Channel");
        String propertyName = payload.getOrDefault("propertyName", channelName);
        String reason = payload.getOrDefault("reason", "Tôi muốn đăng ký trở thành đối tác cơ sở lưu trú.");
        Long propertyId = null;
        if (payload.get("propertyId") != null && !payload.get("propertyId").isBlank()) {
            try {
                propertyId = Long.parseLong(payload.get("propertyId"));
            } catch (Exception ignored) {}
        }

        final Long finalPropertyId = propertyId;
        AgentUpgradeRequest request = requestRepository.findTopByUsernameOrderByCreatedAtDesc(username)
                .map(existing -> {
                    log.info("Updating existing agent upgrade request (ID: {}) for user: {}", existing.getId(), username);
                    existing.setChannelName(channelName);
                    existing.setPropertyName(propertyName);
                    if (finalPropertyId != null) existing.setPropertyId(finalPropertyId);
                    existing.setReason(reason);
                    existing.setStatus(AgentUpgradeRequest.RequestStatus.PENDING);
                    existing.setAdminNote("Phiếu đã được người dùng cập nhật lại.");
                    return existing;
                })
                .orElseGet(() -> {
                    log.info("Creating new agent upgrade request for user: {}", username);
                    return AgentUpgradeRequest.builder()
                            .userId(user != null ? user.getId() : 0L)
                            .username(username)
                            .email(user != null ? user.getEmail() : payload.getOrDefault("email", username + "@stay.vn"))
                            .fullName(user != null ? (user.getFirstName() + " " + user.getLastName()).trim() : payload.getOrDefault("fullName", username))
                            .channelName(channelName)
                            .propertyName(propertyName)
                            .propertyId(finalPropertyId)
                            .reason(reason)
                            .status(AgentUpgradeRequest.RequestStatus.PENDING)
                            .build();
                });

        AgentUpgradeRequest saved = requestRepository.save(request);

        // Cập nhật đồng bộ bảng users trong CÙNG 1 transaction — nếu lỗi sẽ rollback cả request vừa lưu
        if (user != null) {
            if (propertyName != null && !propertyName.isBlank()) user.setPropertyName(propertyName);
            if (finalPropertyId != null) user.setPropertyId(finalPropertyId);
            userRepository.save(user);
        }

        // Gửi thông báo trực tiếp tới notification-service (lưu DB + đẩy SSE real-time tới tất cả Admin & xác nhận cho User)
        final String savedUsername = saved.getUsername();
        final String savedOwnerName = (saved.getFullName() != null && !saved.getFullName().isBlank()) ? saved.getFullName() : savedUsername;
        final String savedPropName = (saved.getPropertyName() != null && !saved.getPropertyName().isBlank()) ? saved.getPropertyName() : saved.getChannelName();
        executeAfterCommit(() -> {
            notificationClient.sendToAllAdmins(
                    savedUsername,
                    "HOST_REQUEST",
                    "Đơn đăng ký mở cơ sở lưu trú mới",
                    "\"" + savedPropName + "\" — Chủ cơ sở: " + savedOwnerName + " (@" + savedUsername + ") đang chờ Ban Quản Trị xét duyệt.",
                    "/admin",
                    "fas fa-hotel text-primary",
                    "bg-primary bg-opacity-15"
            );
            notificationClient.sendToUser(
                    savedUsername,
                    "System Admin",
                    "HOST_REQUEST_SUBMITTED",
                    "Đã tiếp nhận hồ sơ đăng ký Chủ cơ sở",
                    "Hồ sơ mở cơ sở \"" + savedPropName + "\" của bạn đã được gửi tới Ban Quản Trị. Bạn sẽ nhận thông báo ngay khi có kết quả xét duyệt.",
                    "/profile?tab=partner",
                    "fas fa-file-signature text-primary",
                    "bg-primary bg-opacity-15"
            );
        });

        return convertToDTO(saved);
    }

    @Transactional(readOnly = true)
    public List<AgentUpgradeRequestDTO> getAllUpgradeRequests() {
        return requestRepository.findAllByOrderByCreatedAtDesc().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    // Có thể ghi DB khi đồng bộ trạng thái thu hồi quyền -> không dùng readOnly = true
    public Optional<AgentUpgradeRequestDTO> getMyUpgradeStatus(String username) {
        Optional<User> userOpt = userRepository.findByUsername(username);

        return requestRepository.findTopByUsernameOrderByCreatedAtDesc(username)
                .map(req -> {
                    if (req.getStatus() == AgentUpgradeRequest.RequestStatus.APPROVED &&
                            userOpt.isPresent() && userOpt.get().getRole() == User.UserRole.USER) {
                        req.setStatus(AgentUpgradeRequest.RequestStatus.REJECTED);
                        req.setAdminNote("Quyền Creator đã bị thu hồi bởi Admin.");
                        requestRepository.save(req);
                    }
                    return convertToDTO(req);
                });
    }

    @CacheEvict(value = "users", allEntries = true)
    public AgentUpgradeRequestDTO approveRequest(Long id, Map<String, String> payload) {
        AgentUpgradeRequest request = requestRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Upgrade request not found: " + id));

        User user = userRepository.findById(request.getUserId())
                .or(() -> userRepository.findByUsername(request.getUsername()))
                .orElseThrow(() -> new ResourceNotFoundException("User not found for request: " + id));

        // 1. Nâng cấp User trong DB
        user.setRole(User.UserRole.MODERATOR);
        user.setSubRole("AGENT_ADMIN");
        if (request.getPropertyId() != null) {
            user.setPropertyId(request.getPropertyId());
        }
        if (request.getPropertyName() != null && !request.getPropertyName().isBlank()) {
            user.setPropertyName(request.getPropertyName());
        } else if (request.getChannelName() != null) {
            user.setPropertyName(request.getChannelName());
        }
        userRepository.save(user);

        // 2. Cập nhật trạng thái phiếu duyệt — nếu lỗi sẽ rollback cả bước 1
        String note = payload != null ? payload.getOrDefault("note", "Đã duyệt nâng cấp lên Chủ Cơ Sở (Agent Admin).") : "Đã duyệt nâng cấp lên Chủ Cơ Sở (Agent Admin).";
        request.setStatus(AgentUpgradeRequest.RequestStatus.APPROVED);
        request.setAdminNote(note);
        requestRepository.save(request);

        log.info("Successfully upgraded user {} (ID: {}) to MODERATOR / AGENT_ADMIN role with propertyId: {} and propertyName: {}.",
                user.getUsername(), user.getId(), user.getPropertyId(), user.getPropertyName());

        // 3. Đẩy thông báo trực tiếp (lưu DB + SSE real-time) cho user sau khi commit thành công
        final String targetUsername = request.getUsername();
        final String approvedProp = (request.getPropertyName() != null && !request.getPropertyName().isBlank()) ? request.getPropertyName() : request.getChannelName();
        final String finalNote = note;
        executeAfterCommit(() -> notificationClient.sendToUser(
                targetUsername,
                "System Admin",
                "AGENT_UPGRADE_APPROVED",
                "Hồ sơ Chủ cơ sở đã được phê duyệt",
                "Chúc mừng! Yêu cầu mở cơ sở \"" + approvedProp + "\" đã được Ban Quản Trị phê duyệt. Ghi chú: " + finalNote + " Vui lòng đăng xuất và đăng nhập lại để sử dụng Agent Portal.",
                "/profile?tab=partner",
                "fas fa-circle-check text-primary",
                "bg-primary bg-opacity-15"
        ));

        return convertToDTO(request);
    }

    public AgentUpgradeRequestDTO rejectRequest(Long id, Map<String, String> payload) {
        AgentUpgradeRequest request = requestRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Upgrade request not found: " + id));

        String note = payload != null ? payload.getOrDefault("note", "Yêu cầu chưa đủ điều kiện nâng cấp.") : "Yêu cầu chưa đủ điều kiện nâng cấp.";
        request.setStatus(AgentUpgradeRequest.RequestStatus.REJECTED);
        request.setAdminNote(note);
        requestRepository.save(request);

        log.info("Rejected agent upgrade request ID: {} for user: {}", id, request.getUsername());

        final String targetUsername = request.getUsername();
        final String rejectedProp = (request.getPropertyName() != null && !request.getPropertyName().isBlank()) ? request.getPropertyName() : request.getChannelName();
        final String finalNote = note;
        executeAfterCommit(() -> notificationClient.sendToUser(
                targetUsername,
                "System Admin",
                "AGENT_UPGRADE_REJECTED",
                "Hồ sơ Chủ cơ sở chưa được phê duyệt",
                "Rất tiếc, hồ sơ mở cơ sở \"" + rejectedProp + "\" chưa được phê duyệt. Lý do: " + finalNote + " Bạn có thể bổ sung thông tin và gửi lại.",
                "/profile?tab=partner",
                "fas fa-circle-xmark text-danger",
                "bg-danger bg-opacity-15"
        ));

        return convertToDTO(request);
    }

    private void executeAfterCommit(Runnable action) {
        if (TransactionSynchronizationManager.isActualTransactionActive()
                && TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    action.run();
                }
            });
        } else {
            action.run();
        }
    }

    private AgentUpgradeRequestDTO convertToDTO(AgentUpgradeRequest req) {
        return AgentUpgradeRequestDTO.builder()
                .id(req.getId())
                .userId(req.getUserId())
                .username(req.getUsername())
                .email(req.getEmail())
                .fullName(req.getFullName())
                .channelName(req.getChannelName())
                .propertyId(req.getPropertyId())
                .propertyName(req.getPropertyName() != null ? req.getPropertyName() : req.getChannelName())
                .reason(req.getReason())
                .status(req.getStatus())
                .adminNote(req.getAdminNote())
                .createdAt(req.getCreatedAt())
                .updatedAt(req.getUpdatedAt())
                .build();
    }
}
