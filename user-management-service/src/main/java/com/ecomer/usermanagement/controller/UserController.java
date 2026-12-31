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

    @GetMapping("/{id:[0-9]+}")
    public ResponseEntity<UserDTO> getUserById(@PathVariable Long id) {
        log.info("GET request to fetch user with ID: {}", id);
        UserDTO user = userService.getUserById(id);
        return ResponseEntity.ok(user);
    }

    @GetMapping("/username/{username}")
    public ResponseEntity<UserDTO> getUserByUsername(@PathVariable String username) {
        log.info("GET request to fetch user with username: {}", username);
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
            return ResponseEntity.ok(user);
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

    @PutMapping("/{id}")
    public ResponseEntity<UserDTO> updateUser(@PathVariable Long id, @Valid @RequestBody UserDTO userDTO) {
        log.info("PUT request to update user with ID: {}", id);
        UserDTO updatedUser = userService.updateUser(id, userDTO);
        return ResponseEntity.ok(updatedUser);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteUser(@PathVariable Long id) {
        log.info("DELETE request for user with ID: {}", id);
        userService.deleteUser(id);
        return ResponseEntity.status(HttpStatus.NO_CONTENT).build();
    }

    @PutMapping("/{id}/activate")
    public ResponseEntity<UserDTO> activateUser(@PathVariable Long id) {
        log.info("PUT request to activate user with ID: {}", id);
        UserDTO user = userService.activateUser(id);
        return ResponseEntity.ok(user);
    }

    @PutMapping("/{id}/deactivate")
    public ResponseEntity<UserDTO> deactivateUser(@PathVariable Long id) {
        log.info("PUT request to deactivate user with ID: {}", id);
        UserDTO user = userService.deactivateUser(id);
        return ResponseEntity.ok(user);
    }

    @GetMapping("/agents/hierarchy")
    public ResponseEntity<List<com.ecomer.usermanagement.dto.AgentHierarchyDTO>> getAgentHierarchy() {
        log.info("GET request for agent hierarchy structure");
        List<com.ecomer.usermanagement.dto.AgentHierarchyDTO> hierarchy = userService.getAgentHierarchy();
        return ResponseEntity.ok(hierarchy);
    }

    @GetMapping("/agents/{parentAgentId}/staff")
    public ResponseEntity<List<UserDTO>> getStaffByParentAgent(@PathVariable Long parentAgentId) {
        log.info("GET request for staff of parent agent ID: {}", parentAgentId);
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
            @RequestBody java.util.Map<String, Object> body
    ) {
        log.info("PUT request to update permissions for user ID: {}", id);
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
            return ResponseEntity.ok(java.util.Map.of("message", "Đổi mật khẩu thành công!"));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(java.util.Map.of("message", ex.getMessage()));
        }
    }
}
