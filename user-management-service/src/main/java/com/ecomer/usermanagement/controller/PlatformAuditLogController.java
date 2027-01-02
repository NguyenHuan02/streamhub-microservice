package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.entity.PlatformAuditLog;
import com.ecomer.usermanagement.service.PlatformAuditLogService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/users/audit-logs")
@RequiredArgsConstructor
public class PlatformAuditLogController {

    private final PlatformAuditLogService auditLogService;

    @GetMapping
    public ResponseEntity<List<PlatformAuditLog>> listAuditLogs(
            @RequestParam(required = false) String actionType,
            @RequestParam(required = false) String targetResource,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String severity,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String keyword) {
        String effectiveStatus = (status != null && !status.isBlank()) ? status : severity;
        return ResponseEntity.ok(auditLogService.listFiltered(
                actionType, targetResource, effectiveStatus, dateFrom, dateTo, keyword
        ));
    }

    @GetMapping("/reports")
    public ResponseEntity<List<Map<String, Object>>> listArchivedReports() {
        return ResponseEntity.ok(auditLogService.listArchivedReports());
    }

    @PostMapping("/reports/archive")
    public ResponseEntity<Map<String, Object>> archiveFilteredAuditReport(
            @RequestBody(required = false) Map<String, String> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        Map<String, String> p = body != null ? body : Map.of();
        String actor = (username != null && !username.isBlank()) ? username : "admin";
        return ResponseEntity.ok(auditLogService.archiveAuditReport(
                p.get("actionType"),
                p.get("targetResource"),
                p.get("status") != null ? p.get("status") : p.get("severity"),
                p.get("dateFrom"),
                p.get("dateTo"),
                p.get("keyword"),
                "MANUAL",
                actor,
                p.get("lang")
        ));
    }

    @GetMapping("/reports/download")
    public ResponseEntity<ByteArrayResource> downloadArchivedReport(@RequestParam String path) throws Exception {
        Path target = auditLogService.resolveReportFileSafely(path);
        byte[] bytes = Files.readAllBytes(target);
        String fileName = target.getFileName().toString();

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(new MediaType("text", "csv", StandardCharsets.UTF_8));
        headers.setContentDisposition(ContentDisposition.attachment().filename(fileName, StandardCharsets.UTF_8).build());
        return ResponseEntity.ok()
                .headers(headers)
                .contentLength(bytes.length)
                .body(new ByteArrayResource(bytes));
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
