package com.ecomer.jobservice.controller;

import com.ecomer.jobservice.dto.*;
import com.ecomer.jobservice.entity.ResourceAuditLog;
import com.ecomer.jobservice.entity.ServiceResourcePolicy;
import com.ecomer.jobservice.security.SuperAdminAccessGuard;
import com.ecomer.jobservice.service.*;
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
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Super-Admin-only Control Center API for:
 * - Starting/stopping job-service & configuring runtime RAM/CPU/thread guardrails
 * - Viewing realtime RAM/CPU metric timeline, job execution history (with row error details), and audit logs
 * - Managing Min/Max RAM across all 8 microservices + Start/Stop/Restart individual services + syncing Maven/IntelliJ/Docker
 */
@RestController
@RequestMapping("/jobs/system")
@RequiredArgsConstructor
public class JobSystemControlController {

    private final JobResourceGovernorService resourceGovernor;
    private final DynamicJobSchedulerService schedulerService;
    private final JobManagerService jobManagerService;
    private final FleetResourceManagerService fleetResourceManager;
    private final ServiceProcessControlService processControlService;
    private final JobReportGeneratorService jobReportGeneratorService;
    private final SuperAdminAccessGuard superAdminGuard;

    @GetMapping("/status")
    public ResponseEntity<JobServiceStatusDTO> getSystemStatus(HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(resourceGovernor.getStatusSnapshot());
    }

    @GetMapping("/metrics-history")
    public ResponseEntity<List<ResourceMetricPointDTO>> getMetricsHistory(HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(resourceGovernor.getMetricHistory());
    }

    @GetMapping("/audit-logs")
    public ResponseEntity<List<ResourceAuditLog>> getResourceAuditLogs(HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(resourceGovernor.getRecentAuditLogs());
    }

    @GetMapping("/history")
    public ResponseEntity<List<JobResponseDTO>> getFullJobHistory(
            @RequestParam(required = false) String agentUsername,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) String jobType,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(jobManagerService.getJobHistory(agentUsername, propertyId, jobType, status, dateFrom, dateTo));
    }

    @DeleteMapping("/history/cleanup")
    public ResponseEntity<Map<String, Object>> cleanupOldHistory(
            @RequestParam(required = false) Integer retentionDays,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(resourceGovernor.cleanupOldHistory(retentionDays, actor));
    }

    @GetMapping("/reports")
    public ResponseEntity<List<Map<String, Object>>> listBatchReports(
            @RequestParam(required = false) String jobType,
            HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(jobReportGeneratorService.listGeneratedReports(jobType));
    }

    @GetMapping("/reports/download")
    public ResponseEntity<ByteArrayResource> downloadBatchReport(
            @RequestParam String path,
            HttpServletRequest request) throws Exception {
        superAdminGuard.requireSuperAdmin(request);
        Path target = jobReportGeneratorService.resolveReportFileSafely(path);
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

    @PostMapping("/start")
    public ResponseEntity<JobServiceStatusDTO> startJobService(HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        resourceGovernor.setEngineEnabled(true, actor);
        schedulerService.syncDispatcherLifecycle();
        return ResponseEntity.ok(resourceGovernor.getStatusSnapshot());
    }

    @PostMapping("/stop")
    public ResponseEntity<JobServiceStatusDTO> stopJobService(HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        resourceGovernor.setEngineEnabled(false, actor);
        schedulerService.syncDispatcherLifecycle();
        return ResponseEntity.ok(resourceGovernor.getStatusSnapshot());
    }

    @PostMapping("/toggle")
    public ResponseEntity<JobServiceStatusDTO> toggleJobService(
            @RequestBody(required = false) Map<String, Object> body,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        boolean nextState = (body != null && body.get("enabled") instanceof Boolean b)
                ? b
                : !resourceGovernor.isEngineEnabled();
        resourceGovernor.setEngineEnabled(nextState, actor);
        schedulerService.syncDispatcherLifecycle();
        return ResponseEntity.ok(resourceGovernor.getStatusSnapshot());
    }

    @PutMapping("/config")
    public ResponseEntity<JobServiceStatusDTO> updateResourceConfig(
            @RequestBody JobResourceConfigRequest body,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        resourceGovernor.updateConfig(body, actor);
        schedulerService.syncDispatcherLifecycle();
        return ResponseEntity.ok(resourceGovernor.getStatusSnapshot());
    }

    @PostMapping("/gc")
    public ResponseEntity<Map<String, Object>> requestMemoryCleanup(HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        Map<String, Object> gcResult = resourceGovernor.requestMemoryCleanup(actor);
        Map<String, Object> response = new LinkedHashMap<>(gcResult);
        response.put("status", resourceGovernor.getStatusSnapshot());
        return ResponseEntity.ok(response);
    }

    // =========================================================================
    // FLEET-WIDE SERVICE MIN/MAX RAM & PROCESS CONTROL
    // =========================================================================

    @GetMapping("/fleet")
    public ResponseEntity<FleetResourceOverviewDTO> getFleetResourceOverview(HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(fleetResourceManager.getFleetOverview());
    }

    @PutMapping("/fleet/{serviceKey}")
    public ResponseEntity<ServiceResourcePolicy> updateServiceResourcePolicy(
            @PathVariable String serviceKey,
            @RequestBody ServiceResourcePolicyRequest body,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(fleetResourceManager.updateServicePolicy(serviceKey, body, actor));
    }

    @PostMapping("/fleet/{serviceKey}/action")
    public ResponseEntity<Map<String, Object>> controlServiceProcess(
            @PathVariable String serviceKey,
            @RequestBody Map<String, String> body,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        String action = body != null ? body.get("action") : "";
        return ResponseEntity.ok(processControlService.executeServiceAction(serviceKey, action, actor));
    }

    @PostMapping("/fleet/auto-tune")
    public ResponseEntity<FleetResourceOverviewDTO> autoTuneFleetForHardware(
            @RequestParam(defaultValue = "BALANCED") String profile,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(fleetResourceManager.autoTuneForHardware(profile, actor));
    }

    @PostMapping("/fleet/sync-configs")
    public ResponseEntity<Map<String, Object>> syncFleetConfigsToWorkspace(HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(fleetResourceManager.syncConfigsToWorkspace(actor));
    }
}
