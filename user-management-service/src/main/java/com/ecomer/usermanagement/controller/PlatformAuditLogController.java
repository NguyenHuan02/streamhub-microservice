package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.entity.PlatformAuditLog;
import com.ecomer.usermanagement.service.PlatformAuditLogService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/users/audit-logs")
@RequiredArgsConstructor
public class PlatformAuditLogController {

    private final PlatformAuditLogService auditLogService;

    @GetMapping
    public ResponseEntity<List<PlatformAuditLog>> listAuditLogs() {
        return ResponseEntity.ok(auditLogService.listRecent());
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> recordClientAuditLog(
            @RequestBody Map<String, String> body,
            @RequestHeader(value = "X-Username", required = false) String username,
            @RequestHeader(value = "X-Sub-Role", required = false) String subRole,
            HttpServletRequest request) {
        auditLogService.record(
                username != null ? username : body.getOrDefault("actorUsername", "admin"),
                subRole != null ? subRole : body.getOrDefault("actorRole", "ADMIN"),
                body.getOrDefault("actionType", "ADMIN_ACTION"),
                body.getOrDefault("targetResource", "platform"),
                body.getOrDefault("severity", "INFO"),
                request.getRemoteAddr(),
                body.getOrDefault("details", "")
        );
        return ResponseEntity.ok(Map.of("recorded", true));
    }
}
