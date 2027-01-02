package com.ecomer.jobservice.controller;

import com.ecomer.jobservice.entity.JobRecord;
import com.ecomer.jobservice.entity.ScheduledJobConfig;
import com.ecomer.jobservice.enums.JobType;
import com.ecomer.jobservice.security.SuperAdminAccessGuard;
import com.ecomer.jobservice.service.DynamicJobSchedulerService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * REST API for managing parallel background automation jobs, live schedule toggles, and execution history.
 */
@RestController
@RequestMapping("/jobs")
@RequiredArgsConstructor
public class AutomationJobController {

    private final DynamicJobSchedulerService schedulerService;
    private final SuperAdminAccessGuard superAdminGuard;

    @GetMapping("/scheduled")
    public ResponseEntity<List<ScheduledJobConfig>> listScheduledJobs() {
        return ResponseEntity.ok(schedulerService.listScheduledJobs());
    }

    @PutMapping("/scheduled/{jobType}")
    public ResponseEntity<ScheduledJobConfig> updateScheduledJob(
            @PathVariable JobType jobType,
            @RequestBody Map<String, Object> body,
            HttpServletRequest request) {
        superAdminGuard.requireSuperAdmin(request);
        Boolean enabled = body.get("enabled") instanceof Boolean b ? b : null;
        Integer interval = body.get("intervalSeconds") instanceof Number n ? n.intValue() : null;
        return ResponseEntity.ok(schedulerService.updateSchedule(jobType, enabled, interval));
    }

    @PostMapping("/scheduled/{jobType}/run-now")
    public ResponseEntity<Map<String, Object>> runScheduledJobNow(
            @PathVariable JobType jobType,
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false, defaultValue = "vi") String lang,
            HttpServletRequest request) {
        String actor = superAdminGuard.requireSuperAdmin(request);
        return ResponseEntity.ok(schedulerService.runNow(jobType, propertyId, actor, lang));
    }

    @GetMapping("/scheduled/history")
    public ResponseEntity<List<JobRecord>> getAutomationJobHistory(@RequestParam(required = false) Long propertyId) {
        return ResponseEntity.ok(schedulerService.getRecentHistory(propertyId));
    }
}
