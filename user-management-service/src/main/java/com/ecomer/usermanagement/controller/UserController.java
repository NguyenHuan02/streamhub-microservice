package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.UserDTO;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.service.UserService;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import com.ecomer.usermanagement.dto.PagedResponse;

@RestController
@RequestMapping("/users")
public class UserController {

    private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger(UserController.class);

    @Autowired
    private UserService userService;

    @Autowired
    private com.ecomer.usermanagement.service.TokenRevocationPublisher tokenRevocationPublisher;

    @GetMapping("/search")
    public ResponseEntity<PagedResponse<UserDTO>> searchUsers(
            @RequestParam(required = false, defaultValue = "") String keyword,
            @RequestParam(required = false, defaultValue = "ALL") String role,
            @RequestParam(required = false, defaultValue = "ALL") String subRole,
            @RequestParam(required = false) Long parentAgentId,
            @RequestParam(required = false, defaultValue = "ALL") String status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        log.info("GET /users/search - keyword={}, role={}, subRole={}, parentAgentId={}, status={}, page={}, size={}", keyword, role, subRole, parentAgentId, status, page, size);
        PagedResponse<UserDTO> response = userService.searchUsers(keyword, role, subRole, parentAgentId, status, page, size);
        return ResponseEntity.ok(response);
    }

    private boolean isPlatformAdmin(org.springframework.security.core.Authentication auth) {
        return auth != null && auth.isAuthenticated()
                && auth.getAuthorities().stream().anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }

    private boolean isModeratorOrAdmin(org.springframework.security.core.Authentication auth) {
        return auth != null && auth.isAuthenticated()
                && auth.getAuthorities().stream().anyMatch(a ->
                "ROLE_ADMIN".equals(a.getAuthority()) || "ROLE_MODERATOR".equals(a.getAuthority()));
    }

    @GetMapping("/{id:[0-9]+}")
    public ResponseEntity<UserDTO> getUserById(
            @PathVariable Long id,
            org.springframework.security.core.Authentication authentication) {
        log.info("GET request to fetch user with ID: {}", id);
        if (!isModeratorOrAdmin(authentication)) {
            if (authentication == null || !authentication.isAuthenticated()) {
                throw new org.springframework.security.access.AccessDeniedException("Yêu cầu đăng nhập.");
            }
            UserDTO current = userService.getUserByUsername(authentication.getName());
            if (current == null || !id.equals(current.getId())) {
                throw new org.springframework.security.access.AccessDeniedException("Bạn chỉ có quyền xem hồ sơ của chính mình.");
            }
        }
        UserDTO user = userService.getUserById(id);
        return ResponseEntity.ok(user);
    }

    @GetMapping("/username/{username}")
    public ResponseEntity<UserDTO> getUserByUsername(
            @PathVariable String username,
            org.springframework.security.core.Authentication authentication) {
        log.info("GET request to fetch user with username: {}", username);
        if (!isModeratorOrAdmin(authentication)) {
            if (authentication == null || !authentication.isAuthenticated()
                    || !username.equalsIgnoreCase(authentication.getName())) {
                throw new org.springframework.security.access.AccessDeniedException("Bạn chỉ có quyền xem hồ sơ của chính mình.");
            }
        }
        UserDTO user = userService.getUserByUsername(username);
        return ResponseEntity.ok(user);
    }

    @GetMapping("/public/property-team")
    public ResponseEntity<List<String>> getPropertyTeamUsernames(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) Long agentId) {
        return ResponseEntity.ok(userService.getTeamUsernamesForPropertyOrAgent(propertyId, agentId));
    }

    @GetMapping("/public/suspended-owners")
    public ResponseEntity<java.util.Map<String, Object>> getSuspendedOwnersSnapshot() {
        return ResponseEntity.ok(userService.getSuspendedOwnersSnapshot());
    }

    @GetMapping("/public/{username}")
    public ResponseEntity<UserDTO> getPublicUserProfile(@PathVariable String username) {
        log.info("GET request for public user profile with username: {}", username);
        try {
            UserDTO user = userService.getUserByUsername(username);
            // Strip sensitive PII from public endpoint (never expose email, phone, CCCD, address, birthDate, permissions)
            UserDTO safePublic = UserDTO.builder()
                    .id(user.getId())
                    .username(user.getUsername())
                    .firstName(user.getFirstName())
                    .lastName(user.getLastName())
                    .avatarUrl(user.getAvatarUrl())
                    .role(user.getRole())
                    .isActive(user.getIsActive())
                    .build();
            return ResponseEntity.ok(safePublic);
        } catch (Exception e) {
            log.warn("User not found with username: {}, returning public fallback DTO", username);
            UserDTO fallback = UserDTO.builder()
                    .username(username)
                    .firstName(username.equalsIgnoreCase("agent") || username.equalsIgnoreCase("nguyen_agent") ? "Nguyen" : username)
                    .lastName(username.equalsIgnoreCase("agent") || username.equalsIgnoreCase("nguyen_agent") ? "Agent" : "User")
                    .role(User.UserRole.USER)
                    .isActive(true)
                    .build();
            return ResponseEntity.ok(fallback);
        }
    }

    @GetMapping
    public ResponseEntity<List<UserDTO>> getAllUsers() {
        log.info("GET request to fetch all users");
        List<UserDTO> users = userService.getAllUsers();
        return ResponseEntity.ok(users);
    }

    private static final java.util.Set<String> RESERVED_PLATFORM_SUBROLES = java.util.Set.of(
            "ADMIN", "SUPER_ADMIN", "SYSTEM_ADMIN", "FINANCE_ADMIN",
            "BOOKING_ADMIN", "CONTENT_ADMIN", "REPORT_ADMIN", "SUPPORT_ADMIN"
    );

    private void requireAdminOrOwnStaff(Long targetUserId, org.springframework.security.core.Authentication auth, String deniedMsg) {
        if (isPlatformAdmin(auth)) {
            return;
        }
        if (auth == null || !auth.isAuthenticated()) {
            throw new org.springframework.security.access.AccessDeniedException(deniedMsg);
        }
        UserDTO current = userService.getUserByUsername(auth.getName());
        UserDTO target = userService.getUserById(targetUserId);
        boolean isOwnStaff = current != null && target != null
                && target.getParentAgentId() != null
                && target.getParentAgentId().equals(current.getId());
        if (!isOwnStaff) {
            throw new org.springframework.security.access.AccessDeniedException(deniedMsg);
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<UserDTO> updateUser(
            @PathVariable Long id,
            @Valid @RequestBody UserDTO userDTO,
            org.springframework.security.core.Authentication authentication) {
        log.info("PUT request to update user with ID: {}", id);
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new org.springframework.security.access.AccessDeniedException("Yêu cầu đăng nhập.");
        }
        if (!isPlatformAdmin(authentication)) {
            UserDTO current = userService.getUserByUsername(authentication.getName());
            UserDTO target = userService.getUserById(id);
            boolean isSelf = current != null && id.equals(current.getId());
            boolean isOwnStaff = current != null && target != null
                    && target.getParentAgentId() != null
                    && target.getParentAgentId().equals(current.getId());

            if (!isSelf && !isOwnStaff) {
                throw new org.springframework.security.access.AccessDeniedException("Bạn không có quyền chỉnh sửa tài khoản người khác!");
            }

            // Anti-Mass-Assignment: non-Admin callers can NEVER escalate role or re-parent accounts
            userDTO.setRole(null);
            userDTO.setParentAgentId(null);

            if (isSelf) {
                // Self-profile update cannot alter subRole, active status, or bypass currentPassword check
                userDTO.setSubRole(null);
                userDTO.setIsActive(null);
                userDTO.setPassword(null);
            } else if (userDTO.getSubRole() != null
                    && RESERVED_PLATFORM_SUBROLES.contains(userDTO.getSubRole().trim().toUpperCase())) {
                throw new org.springframework.security.access.AccessDeniedException("Không thể gán vai trò Quản trị Sàn cho nhân viên cơ sở!");
            }
        }
        UserDTO updatedUser = userService.updateUser(id, userDTO);
        return ResponseEntity.ok(updatedUser);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteUser(
            @PathVariable Long id,
            org.springframework.security.core.Authentication authentication) {
        log.info("DELETE request for user with ID: {}", id);
        requireAdminOrOwnStaff(id, authentication, "Bạn không có quyền xóa tài khoản này!");
        UserDTO target = userService.getUserById(id);
        userService.deleteUser(id);
        if (target != null && target.getUsername() != null) {
            tokenRevocationPublisher.revokeAllUserSessions(target.getUsername(), "deleted");
        }
        return ResponseEntity.status(HttpStatus.NO_CONTENT).build();
    }

    @PutMapping("/{id}/activate")
    public ResponseEntity<UserDTO> activateUser(
            @PathVariable Long id,
            org.springframework.security.core.Authentication authentication) {
        log.info("PUT request to activate user with ID: {}", id);
        requireAdminOrOwnStaff(id, authentication, "Bạn không có quyền kích hoạt tài khoản này!");
        UserDTO user = userService.activateUser(id);
        return ResponseEntity.ok(user);
    }

    @PutMapping("/{id}/deactivate")
    public ResponseEntity<UserDTO> deactivateUser(
            @PathVariable Long id,
            org.springframework.security.core.Authentication authentication) {
        log.info("PUT request to deactivate user with ID: {}", id);
        requireAdminOrOwnStaff(id, authentication, "Bạn không có quyền khóa tài khoản này!");
        UserDTO user = userService.deactivateUser(id);
        if (user != null && user.getUsername() != null) {
            tokenRevocationPublisher.revokeAllUserSessions(user.getUsername(), "deactivated");
        }
        return ResponseEntity.ok(user);
    }

    @GetMapping("/agents/hierarchy")
    public ResponseEntity<List<com.ecomer.usermanagement.dto.AgentHierarchyDTO>> getAgentHierarchy() {
        log.info("GET request for agent hierarchy structure");
        List<com.ecomer.usermanagement.dto.AgentHierarchyDTO> hierarchy = userService.getAgentHierarchy();
        return ResponseEntity.ok(hierarchy);
    }

    @GetMapping("/agents/{parentAgentId}/staff")
    public ResponseEntity<List<UserDTO>> getStaffByParentAgent(
            @PathVariable Long parentAgentId,
            org.springframework.security.core.Authentication authentication) {
        log.info("GET request for staff of parent agent ID: {}", parentAgentId);
        if (!isPlatformAdmin(authentication)) {
            if (authentication == null || !authentication.isAuthenticated()) {
                throw new org.springframework.security.access.AccessDeniedException("Yêu cầu đăng nhập.");
            }
            UserDTO current = userService.getUserByUsername(authentication.getName());
            boolean allowed = current != null && (parentAgentId.equals(current.getId())
                    || (current.getParentAgentId() != null && parentAgentId.equals(current.getParentAgentId())));
            if (!allowed) {
                throw new org.springframework.security.access.AccessDeniedException("Bạn không có quyền xem danh sách nhân sự của cơ sở khác!");
            }
        }
        List<UserDTO> staff = userService.getStaffByParentAgent(parentAgentId);
        return ResponseEntity.ok(staff);
    }

    @PostMapping("/agents/{parentAgentId}/staff")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<UserDTO> createStaffForAgent(
            @PathVariable Long parentAgentId,
            @Valid @RequestBody com.ecomer.usermanagement.dto.CreateStaffRequest request,
            org.springframework.security.core.Authentication authentication
    ) {
        String currentUsername = authentication.getName();
        // Additional security check: ensure the current user is the parent agent
        UserDTO currentUser = userService.getUserByUsername(currentUsername);
        if (!currentUser.getId().equals(parentAgentId) && !authentication.getAuthorities().stream().anyMatch(a -> a.getAuthority().equals("ROLE_ADMIN"))) {
            throw new org.springframework.security.access.AccessDeniedException("Bạn không có quyền tạo nhân viên cho cơ sở khác!");
        }

        log.info("POST request to create staff under parent agent ID: {}", parentAgentId);
        UserDTO createdStaff = userService.createStaffForAgent(parentAgentId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(createdStaff);
    }

    @PutMapping("/{id}/permissions")
    public ResponseEntity<UserDTO> updateUserPermissions(
            @PathVariable Long id,
            @RequestBody java.util.Map<String, Object> body,
            org.springframework.security.core.Authentication authentication
    ) {
        log.info("PUT request to update permissions for user ID: {}", id);
        requireAdminOrOwnStaff(id, authentication, "Bạn không có quyền thay đổi quyền hạn của tài khoản này!");
        Object perms = body.get("permissions");
        String permissionsStr = perms != null ? perms.toString() : "";
        UserDTO updated = userService.updateUserPermissions(id, permissionsStr);
        return ResponseEntity.ok(updated);
    }

    @PostMapping("/change-password")
    public ResponseEntity<java.util.Map<String, String>> changePassword(
            @RequestBody java.util.Map<String, String> body,
            org.springframework.security.core.Authentication authentication
    ) {
        if (authentication == null || !authentication.isAuthenticated()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(java.util.Map.of("message", "Chưa đăng nhập"));
        }
        String currentPassword = body.get("currentPassword");
        String newPassword = body.get("newPassword");
        try {
            userService.changePassword(authentication.getName(), currentPassword, newPassword);
            tokenRevocationPublisher.revokeAllUserSessions(authentication.getName(), "password-change");
            return ResponseEntity.ok(java.util.Map.of("message", "Đổi mật khẩu thành công!"));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(java.util.Map.of("message", ex.getMessage()));
        }
    }
}
