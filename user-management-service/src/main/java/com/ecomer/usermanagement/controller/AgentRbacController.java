package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.AgentRoleConfigDTO;
import com.ecomer.usermanagement.service.AgentRbacService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/agent-rbac")
@RequiredArgsConstructor
@Slf4j
public class AgentRbacController {

    private final AgentRbacService rbacService;

    @GetMapping
    public ResponseEntity<List<AgentRoleConfigDTO>> getRoles(
            @RequestParam(required = false, defaultValue = "DEFAULT") String agentUsername
    ) {
        log.info("GET /agent-rbac for agent: {}", agentUsername);
        List<AgentRoleConfigDTO> roles = rbacService.getRolesForAgent(agentUsername);
        return ResponseEntity.ok(roles);
    }

    /**
     * 100% DB-driven RBAC Action Check.
     * GET /agent-rbac/check?username=dkhanh02&subRole=BOOKING_STAFF&action=ROOM_CREATE
     */
    @GetMapping("/check")
    public ResponseEntity<Map<String, Object>> checkActionPermission(
            @RequestParam String username,
            @RequestParam String subRole,
            @RequestParam String action
    ) {
        boolean allowed = rbacService.isActionAllowedForUser(username, subRole, action);
        String reason = allowed
                ? "Action [" + action + "] is permitted for role [" + subRole + "]"
                : "Action [" + action + "] is NOT permitted by DB config for role [" + subRole + "] of user [" + username + "]";

        log.info("RBAC CHECK: user={} subRole={} action={} => allowed={}", username, subRole, action, allowed);
        return ResponseEntity.ok(Map.of("allowed", allowed, "reason", reason));
    }

    @PostMapping
    public ResponseEntity<AgentRoleConfigDTO> saveRole(
            @RequestParam(required = false, defaultValue = "DEFAULT") String agentUsername,
            @RequestBody AgentRoleConfigDTO dto
    ) {
        log.info("POST /agent-rbac saving role: {} for agent: {}", dto.getRoleCode(), agentUsername);
        AgentRoleConfigDTO saved = rbacService.saveOrUpdateRole(agentUsername, dto);
        return ResponseEntity.ok(saved);
    }

    @DeleteMapping("/{roleCode}")
    public ResponseEntity<Void> deleteRole(
            @RequestParam(required = false, defaultValue = "DEFAULT") String agentUsername,
            @PathVariable String roleCode
    ) {
        log.info("DELETE /agent-rbac/{} for agent: {}", roleCode, agentUsername);
        rbacService.deleteCustomRole(agentUsername, roleCode);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/reset")
    public ResponseEntity<List<AgentRoleConfigDTO>> resetRoles(
            @RequestParam(required = false, defaultValue = "DEFAULT") String agentUsername
    ) {
        log.info("POST /agent-rbac/reset for agent: {}", agentUsername);
        List<AgentRoleConfigDTO> roles = rbacService.resetToDefaults(agentUsername);
        return ResponseEntity.ok(roles);
    }
}
