package com.ecomer.jobservice.service;

import com.ecomer.jobservice.dto.JobResourceConfigRequest;
import com.ecomer.jobservice.dto.JobServiceStatusDTO;
import com.ecomer.jobservice.dto.ResourceMetricPointDTO;
import com.ecomer.jobservice.entity.JobServiceRuntimeConfig;
import com.ecomer.jobservice.entity.ResourceAuditLog;
import com.ecomer.jobservice.repository.JobRecordRepository;
import com.ecomer.jobservice.repository.JobServiceRuntimeConfigRepository;
import com.ecomer.jobservice.repository.ResourceAuditLogRepository;
import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;
import java.lang.management.OperatingSystemMXBean;
import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentLinkedDeque;
import java.util.concurrent.ScheduledThreadPoolExecutor;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Central Runtime Resource Governor for job-service.
 * Enforces:
 * - Master ON/OFF state (persisted in DB)
 * - Soft/hard RAM ceiling (MB & %) + CPU load guardrail (%)
 * - Auto Safe-Mode (auto-stops Job Service and notifies Super Admin on consecutive overloads)
 * - 60-point in-memory telemetry ring buffer for realtime Admin Portal charts
 * - Immutable ResourceAuditLog persistence & DB retention cleanup
 */
@Slf4j
@Service
public class JobResourceGovernorService {

    private static final long BYTES_PER_MB = 1024L * 1024L;
    private static final int MAX_METRIC_HISTORY_POINTS = 60;

    private final JobServiceRuntimeConfigRepository configRepo;
    private final ResourceAuditLogRepository auditLogRepo;
    private final JobRecordRepository jobRecordRepo;
    private final RestTemplate restTemplate;
    private final ThreadPoolTaskExecutor jobTaskExecutor;
    private final ThreadPoolTaskScheduler automationTaskScheduler;

    @Value("${app.job.engine.auto-start:false}")
    private boolean defaultAutoStart;

    @Value("${app.job.engine.dispatcher-tick-seconds:60}")
    private int defaultTickSeconds;

    @Value("${app.job.engine.max-ram-mb:256}")
    private int defaultMaxRamMb;

    @Value("${app.job.engine.max-heap-usage-percent:75}")
    private int defaultMaxHeapPercent;

    @Value("${app.job.engine.max-cpu-load-percent:70}")
    private int defaultMaxCpuPercent;

    @Value("${app.job.engine.max-concurrent-jobs:2}")
    private int defaultMaxConcurrentJobs;

    @Value("${app.job.engine.max-upload-file-size-mb:20}")
    private int defaultMaxUploadMb;

    @Value("${app.job.engine.failure-backoff-seconds:120}")
    private int defaultFailureBackoffSeconds;

    @Value("${app.job.engine.pause-batch-jobs-when-stopped:false}")
    private boolean defaultPauseBatchWhenStopped;

    @Value("${app.job.thread-pool.core-size:2}")
    private int defaultCoreThreads;

    @Value("${app.job.thread-pool.max-size:4}")
    private int defaultMaxThreads;

    @Value("${app.job.scheduler.pool-size:2}")
    private int defaultSchedulerPoolSize;

    @Value("${app.notification-service.url:http://localhost:8083}")
    private String notificationServiceUrl;

    private volatile JobServiceRuntimeConfig cachedConfig;
    private final AtomicInteger activeJobs = new AtomicInteger(0);
    private final AtomicLong throttledCount = new AtomicLong(0);
    private final AtomicInteger consecutiveOverloadStrikes = new AtomicInteger(0);
    private final AtomicBoolean safeModeTriggered = new AtomicBoolean(false);
    private volatile String lastThrottleReason;
    private volatile LocalDateTime lastThrottleAt;
    private volatile LocalDateTime engineStartedAt;
    private volatile LocalDateTime engineStoppedAt;
    private final AtomicLong lastGcRequestMs = new AtomicLong(0);
    private final AtomicLong lastSampleRecordMs = new AtomicLong(0);
    private final Deque<ResourceMetricPointDTO> metricHistory = new ConcurrentLinkedDeque<>();

    public JobResourceGovernorService(
            JobServiceRuntimeConfigRepository configRepo,
            ResourceAuditLogRepository auditLogRepo,
            JobRecordRepository jobRecordRepo,
            RestTemplate restTemplate,
            @Qualifier("jobTaskExecutor") ThreadPoolTaskExecutor jobTaskExecutor,
            @Qualifier("automationTaskScheduler") ThreadPoolTaskScheduler automationTaskScheduler) {
        this.configRepo = configRepo;
        this.auditLogRepo = auditLogRepo;
        this.jobRecordRepo = jobRecordRepo;
        this.restTemplate = restTemplate;
        this.jobTaskExecutor = jobTaskExecutor;
        this.automationTaskScheduler = automationTaskScheduler;
    }

    @PostConstruct
    public void init() {
        JobServiceRuntimeConfig cfg = configRepo.findById(JobServiceRuntimeConfig.SINGLETON_ID)
                .orElseGet(() -> configRepo.save(JobServiceRuntimeConfig.builder()
                        .id(JobServiceRuntimeConfig.SINGLETON_ID)
                        .engineEnabled(defaultAutoStart)
                        .maxRamMb(defaultMaxRamMb)
                        .maxHeapUsagePercent(defaultMaxHeapPercent)
                        .maxCpuLoadPercent(defaultMaxCpuPercent)
                        .workerCoreThreads(defaultCoreThreads)
                        .workerMaxThreads(Math.max(defaultCoreThreads, defaultMaxThreads))
                        .schedulerPoolSize(defaultSchedulerPoolSize)
                        .maxConcurrentJobs(defaultMaxConcurrentJobs)
                        .dispatcherTickSeconds(defaultTickSeconds)
                        .maxUploadFileSizeMb(defaultMaxUploadMb)
                        .failureBackoffSeconds(defaultFailureBackoffSeconds)
                        .pauseBatchJobsWhenStopped(defaultPauseBatchWhenStopped)
                        .autoSafeModeEnabled(true)
                        .safeModeTriggerStrikes(3)
                        .historyRetentionDays(30)
                        .updatedBy("system-init")
                        .build()));
        this.cachedConfig = cfg;
        if (Boolean.TRUE.equals(cfg.getEngineEnabled())) {
            this.engineStartedAt = LocalDateTime.now();
        } else {
            this.engineStoppedAt = LocalDateTime.now();
        }
        applyThreadPoolSizing(cfg);
        recordSamplePointIfDue(true);
        log.info("[JOB-GOVERNOR] Loaded runtime config: engineEnabled={}, maxRamMb={}MB, maxCpu={}%, safeMode={} ({} strikes)",
                cfg.getEngineEnabled(), cfg.getMaxRamMb(), cfg.getMaxCpuLoadPercent(),
                cfg.getAutoSafeModeEnabled(), cfg.getSafeModeTriggerStrikes());
    }

    public JobServiceRuntimeConfig getConfig() {
        if (cachedConfig == null) {
            init();
        }
        return cachedConfig;
    }

    public boolean isEngineEnabled() {
        return Boolean.TRUE.equals(getConfig().getEngineEnabled());
    }

    public void recordAudit(String actor, String action, String targetService, String severity, String summary) {
        try {
            auditLogRepo.save(ResourceAuditLog.builder()
                    .actor(actor != null && !actor.isBlank() ? actor : "SUPER_ADMIN")
                    .action(action)
                    .targetService(targetService != null ? targetService : "job-service")
                    .severity(severity != null ? severity : "INFO")
                    .summary(summary)
                    .build());
        } catch (Exception e) {
            log.warn("[JOB-AUDIT] Could not persist audit log: {}", e.getMessage());
        }
    }

    public List<ResourceAuditLog> getRecentAuditLogs() {
        return auditLogRepo.findTop100ByOrderByCreatedAtDesc();
    }

    public List<ResourceMetricPointDTO> getMetricHistory() {
        recordSamplePointIfDue(false);
        return new ArrayList<>(metricHistory);
    }

    public synchronized JobServiceRuntimeConfig setEngineEnabled(boolean enabled, String actor) {
        JobServiceRuntimeConfig cfg = configRepo.findById(JobServiceRuntimeConfig.SINGLETON_ID)
                .orElseGet(this::getConfig);
        cfg.setEngineEnabled(enabled);
        cfg.setUpdatedBy(actor != null && !actor.isBlank() ? actor : "SUPER_ADMIN");
        cfg = configRepo.save(cfg);
        this.cachedConfig = cfg;
        if (enabled) {
            this.engineStartedAt = LocalDateTime.now();
            this.consecutiveOverloadStrikes.set(0);
            this.safeModeTriggered.set(false);
            recordAudit(cfg.getUpdatedBy(), "ENGINE_START", "job-service", "INFO",
                    "Super Admin đã BẬT Job Service Engine (RAM trần " + cfg.getMaxRamMb() + " MB, CPU ≤ " + cfg.getMaxCpuLoadPercent() + "%).");
            log.info("[JOB-GOVERNOR] Job Service Engine STARTED by [{}]", cfg.getUpdatedBy());
        } else {
            this.engineStoppedAt = LocalDateTime.now();
            if (!"AUTO-SAFE-MODE".equals(cfg.getUpdatedBy())) {
                recordAudit(cfg.getUpdatedBy(), "ENGINE_STOP", "job-service", "INFO",
                        "Super Admin đã TẮT Job Service Engine — dừng toàn bộ tác vụ nền (0% CPU).");
            }
            log.info("[JOB-GOVERNOR] Job Service Engine STOPPED by [{}]", cfg.getUpdatedBy());
        }
        recordSamplePointIfDue(true);
        return cfg;
    }

    public synchronized JobServiceRuntimeConfig updateConfig(JobResourceConfigRequest req, String actor) {
        JobServiceRuntimeConfig cfg = configRepo.findById(JobServiceRuntimeConfig.SINGLETON_ID)
                .orElseGet(this::getConfig);

        if (req.getEngineEnabled() != null) {
            boolean prev = Boolean.TRUE.equals(cfg.getEngineEnabled());
            boolean next = req.getEngineEnabled();
            cfg.setEngineEnabled(next);
            if (!prev && next) {
                this.engineStartedAt = LocalDateTime.now();
                this.consecutiveOverloadStrikes.set(0);
                this.safeModeTriggered.set(false);
            }
            if (prev && !next) this.engineStoppedAt = LocalDateTime.now();
        }
        if (req.getMaxRamMb() != null) {
            validateRange("Giới hạn RAM tối đa (MB)", req.getMaxRamMb(), 64, 4096);
            cfg.setMaxRamMb(req.getMaxRamMb());
        }
        if (req.getMaxHeapUsagePercent() != null) {
            validateRange("Ngưỡng % Heap tối đa", req.getMaxHeapUsagePercent(), 40, 95);
            cfg.setMaxHeapUsagePercent(req.getMaxHeapUsagePercent());
        }
        if (req.getMaxCpuLoadPercent() != null) {
            validateRange("Ngưỡng % CPU tối đa", req.getMaxCpuLoadPercent(), 20, 95);
            cfg.setMaxCpuLoadPercent(req.getMaxCpuLoadPercent());
        }
        if (req.getWorkerCoreThreads() != null) {
            validateRange("Số luồng Worker cơ bản", req.getWorkerCoreThreads(), 1, 16);
            cfg.setWorkerCoreThreads(req.getWorkerCoreThreads());
        }
        if (req.getWorkerMaxThreads() != null) {
            validateRange("Số luồng Worker tối đa", req.getWorkerMaxThreads(), 1, 32);
            cfg.setWorkerMaxThreads(req.getWorkerMaxThreads());
        }
        if (cfg.getWorkerMaxThreads() < cfg.getWorkerCoreThreads()) {
            cfg.setWorkerMaxThreads(cfg.getWorkerCoreThreads());
        }
        if (req.getSchedulerPoolSize() != null) {
            validateRange("Số luồng Scheduler", req.getSchedulerPoolSize(), 1, 8);
            cfg.setSchedulerPoolSize(req.getSchedulerPoolSize());
        }
        if (req.getMaxConcurrentJobs() != null) {
            validateRange("Số Job chạy song song tối đa", req.getMaxConcurrentJobs(), 1, 16);
            cfg.setMaxConcurrentJobs(req.getMaxConcurrentJobs());
        }
        if (req.getDispatcherTickSeconds() != null) {
            validateRange("Chu kỳ quét lịch (giây)", req.getDispatcherTickSeconds(), 15, 600);
            cfg.setDispatcherTickSeconds(req.getDispatcherTickSeconds());
        }
        if (req.getMaxUploadFileSizeMb() != null) {
            validateRange("Dung lượng file upload tối đa (MB)", req.getMaxUploadFileSizeMb(), 1, 100);
            cfg.setMaxUploadFileSizeMb(req.getMaxUploadFileSizeMb());
        }
        if (req.getFailureBackoffSeconds() != null) {
            validateRange("Thời gian giãn cách khi lỗi (giây)", req.getFailureBackoffSeconds(), 30, 3600);
            cfg.setFailureBackoffSeconds(req.getFailureBackoffSeconds());
        }
        if (req.getPauseBatchJobsWhenStopped() != null) {
            cfg.setPauseBatchJobsWhenStopped(req.getPauseBatchJobsWhenStopped());
        }
        if (req.getAutoSafeModeEnabled() != null) {
            cfg.setAutoSafeModeEnabled(req.getAutoSafeModeEnabled());
        }
        if (req.getSafeModeTriggerStrikes() != null) {
            validateRange("Số lần quá tải kích hoạt Safe-Mode", req.getSafeModeTriggerStrikes(), 2, 20);
            cfg.setSafeModeTriggerStrikes(req.getSafeModeTriggerStrikes());
        }
        if (req.getHistoryRetentionDays() != null) {
            validateRange("Số ngày lưu lịch sử Job", req.getHistoryRetentionDays(), 1, 365);
            cfg.setHistoryRetentionDays(req.getHistoryRetentionDays());
        }

        cfg.setUpdatedBy(actor != null && !actor.isBlank() ? actor : "SUPER_ADMIN");
        cfg = configRepo.save(cfg);
        this.cachedConfig = cfg;
        applyThreadPoolSizing(cfg);

        recordAudit(cfg.getUpdatedBy(), "CONFIG_UPDATE", "job-service", "INFO",
                String.format("Cập nhật giới hạn: RAM=%dMB (%d%%), CPU=%d%%, Threads=%d/%d, Concurrent=%d, Tick=%ds, SafeMode=%s (%d strikes), Retention=%dd",
                        cfg.getMaxRamMb(), cfg.getMaxHeapUsagePercent(), cfg.getMaxCpuLoadPercent(),
                        cfg.getWorkerCoreThreads(), cfg.getWorkerMaxThreads(), cfg.getMaxConcurrentJobs(),
                        cfg.getDispatcherTickSeconds(), cfg.getAutoSafeModeEnabled(), cfg.getSafeModeTriggerStrikes(),
                        cfg.getHistoryRetentionDays()));
        return cfg;
    }

    private void applyThreadPoolSizing(JobServiceRuntimeConfig cfg) {
        try {
            ThreadPoolExecutor tpe = jobTaskExecutor.getThreadPoolExecutor();
            int targetCore = Math.max(1, cfg.getWorkerCoreThreads());
            int targetMax = Math.max(targetCore, cfg.getWorkerMaxThreads());
            if (targetMax >= tpe.getCorePoolSize()) {
                tpe.setMaximumPoolSize(targetMax);
                tpe.setCorePoolSize(targetCore);
            } else {
                tpe.setCorePoolSize(targetCore);
                tpe.setMaximumPoolSize(targetMax);
            }
        } catch (Exception e) {
            log.warn("[JOB-GOVERNOR] Could not dynamically resize jobTaskExecutor: {}", e.getMessage());
        }

        try {
            ScheduledThreadPoolExecutor stpe = automationTaskScheduler.getScheduledThreadPoolExecutor();
            int targetSched = Math.max(1, cfg.getSchedulerPoolSize());
            stpe.setCorePoolSize(targetSched);
        } catch (Exception e) {
            log.warn("[JOB-GOVERNOR] Could not dynamically resize automationTaskScheduler: {}", e.getMessage());
        }
    }

    /**
     * Checks live RAM & CPU quotas before launching a scheduled or batch job.
     * Triggers Auto Safe-Mode (stops Job Service + notifies Super Admin) if consecutive overload strikes hit threshold.
     */
    public GuardResult checkResourceBudget(boolean isScheduledSweep) {
        JobServiceRuntimeConfig cfg = getConfig();
        recordSamplePointIfDue(false);
        long usedMb = getUsedHeapMb();
        long jvmMaxMb = getJvmMaxHeapMb();
        long effectiveLimitMb = Math.min(jvmMaxMb, cfg.getMaxRamMb());
        double heapPctOfEffective = effectiveLimitMb > 0 ? (usedMb * 100.0) / effectiveLimitMb : 0.0;

        if (usedMb >= effectiveLimitMb || heapPctOfEffective >= cfg.getMaxHeapUsagePercent()) {
            String reason = String.format(
                    "Vượt ngưỡng RAM cho phép: đang dùng %d MB / giới hạn %d MB (%.1f%% >= %d%%)",
                    usedMb, effectiveLimitMb, heapPctOfEffective, cfg.getMaxHeapUsagePercent());
            boolean tripped = recordThrottleAndCheckSafeMode(reason, isScheduledSweep);
            return GuardResult.deny(reason, tripped);
        }

        if (isScheduledSweep) {
            double procCpu = getProcessCpuPercent();
            double sysCpu = getSystemCpuPercent();
            double maxObserved = Math.max(procCpu, sysCpu);
            if (maxObserved >= cfg.getMaxCpuLoadPercent()) {
                String reason = String.format(
                        "CPU đang cao (Process: %.1f%%, System: %.1f%% >= ngưỡng %d%%) — tạm hoãn quét để giảm nhiệt máy",
                        procCpu, sysCpu, cfg.getMaxCpuLoadPercent());
                boolean tripped = recordThrottleAndCheckSafeMode(reason, true);
                return GuardResult.deny(reason, tripped);
            }
            // Healthy tick -> reset strike streak
            consecutiveOverloadStrikes.set(0);
        }

        return GuardResult.allow();
    }

    public boolean tryAcquireJobSlot() {
        int limit = Math.max(1, getConfig().getMaxConcurrentJobs());
        while (true) {
            int current = activeJobs.get();
            if (current >= limit) {
                throttledCount.incrementAndGet();
                this.lastThrottleReason = "Đạt giới hạn tối đa " + limit + " job chạy song song.";
                this.lastThrottleAt = LocalDateTime.now();
                return false;
            }
            if (activeJobs.compareAndSet(current, current + 1)) {
                return true;
            }
        }
    }

    public void releaseJobSlot() {
        activeJobs.updateAndGet(v -> Math.max(0, v - 1));
    }

    private boolean recordThrottleAndCheckSafeMode(String reason, boolean countForSafeMode) {
        throttledCount.incrementAndGet();
        this.lastThrottleReason = reason;
        this.lastThrottleAt = LocalDateTime.now();
        log.warn("[JOB-GOVERNOR] THROTTLED: {}", reason);

        if (!countForSafeMode) return false;
        JobServiceRuntimeConfig cfg = getConfig();
        if (!Boolean.TRUE.equals(cfg.getAutoSafeModeEnabled())) return false;

        int strikes = consecutiveOverloadStrikes.incrementAndGet();
        int threshold = Math.max(2, cfg.getSafeModeTriggerStrikes() != null ? cfg.getSafeModeTriggerStrikes() : 3);
        if (strikes >= threshold && Boolean.TRUE.equals(cfg.getEngineEnabled())) {
            this.safeModeTriggered.set(true);
            setEngineEnabled(false, "AUTO-SAFE-MODE");
            String alertMsg = String.format(
                    "AUTO SAFE-MODE đã tự động TẮT Job Service sau %d lần quá tải liên tiếp để bảo vệ máy chủ. Nguyên nhân: %s",
                    strikes, reason);
            recordAudit("AUTO-SAFE-MODE", "AUTO_SAFE_MODE", "job-service", "CRITICAL", alertMsg);
            notifySuperAdminSafeMode(alertMsg);
            log.error("[JOB-GOVERNOR] {}", alertMsg);
            return true;
        }
        return false;
    }

    private void notifySuperAdminSafeMode(String message) {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            Map<String, Object> payload = new LinkedHashMap<>();
            payload.put("recipientUsername", "admin");
            payload.put("type", "SYSTEM_SAFE_MODE");
            payload.put("title", "🛡️ Auto Safe-Mode: Job Service đã tự tắt để chống quá tải");
            payload.put("message", message);
            payload.put("actionUrl", "/admin/jobs");
            payload.put("icon", "fas fa-shield-halved text-danger");
            payload.put("bgClass", "bg-danger bg-opacity-20");
            restTemplate.postForEntity(
                    notificationServiceUrl + "/api/v1/notifications",
                    new HttpEntity<>(payload, headers),
                    Map.class
            );
        } catch (Exception e) {
            log.debug("[JOB-GOVERNOR] Notification push skipped (notification-service unreachable): {}", e.getMessage());
        }
    }

    @Transactional
    public Map<String, Object> cleanupOldHistory(Integer overrideDays, String actor) {
        int days = overrideDays != null ? overrideDays
                : (getConfig().getHistoryRetentionDays() != null ? getConfig().getHistoryRetentionDays() : 30);
        validateRange("Số ngày giữ lại lịch sử", days, 1, 365);

        LocalDateTime cutoff = LocalDateTime.now().minusDays(days);
        long deletedJobs = jobRecordRepo.deleteByCreatedAtBefore(cutoff);
        long deletedAudits = auditLogRepo.deleteByCreatedAtBefore(cutoff);

        String msg = String.format("Đã dọn dẹp dữ liệu cũ hơn %d ngày: xóa %d bản ghi job_records và %d bản ghi audit.",
                days, deletedJobs, deletedAudits);
        recordAudit(actor, "DB_CLEANUP", "job-service", "INFO", msg);
        log.info("[JOB-GOVERNOR] {}", msg);

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("retentionDays", days);
        res.put("deletedJobRecords", deletedJobs);
        res.put("deletedAuditLogs", deletedAudits);
        res.put("message", msg);
        return res;
    }

    public Map<String, Object> requestMemoryCleanup(String actor) {
        long now = System.currentTimeMillis();
        long prev = lastGcRequestMs.get();
        if (now - prev < 10_000) {
            throw new IllegalArgumentException("Vui lòng đợi ít nhất 10 giây giữa các lần yêu cầu giải phóng RAM.");
        }
        lastGcRequestMs.set(now);
        long beforeMb = getUsedHeapMb();
        System.gc();
        long afterMb = getUsedHeapMb();
        long freedMb = Math.max(0, beforeMb - afterMb);
        String msg = String.format("Đã kích hoạt giải phóng bộ nhớ JVM: %d MB → %d MB (giải phóng ~%d MB).", beforeMb, afterMb, freedMb);
        recordAudit(actor, "MEMORY_GC", "job-service", "INFO", msg);
        recordSamplePointIfDue(true);
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("beforeMb", beforeMb);
        result.put("afterMb", afterMb);
        result.put("freedMb", freedMb);
        result.put("message", msg);
        return result;
    }

    private void recordSamplePointIfDue(boolean force) {
        long now = System.currentTimeMillis();
        long prev = lastSampleRecordMs.get();
        if (!force && now - prev < 4_000) {
            return;
        }
        if (!force && !lastSampleRecordMs.compareAndSet(prev, now)) {
            return;
        }
        if (force) {
            lastSampleRecordMs.set(now);
        }
        JobServiceRuntimeConfig cfg = cachedConfig;
        if (cfg == null) return;

        long usedMb = getUsedHeapMb();
        long effectiveLimitMb = Math.min(getJvmMaxHeapMb(), cfg.getMaxRamMb());
        double ramPct = effectiveLimitMb > 0 ? Math.min(100.0, Math.round((usedMb * 1000.0) / effectiveLimitMb) / 10.0) : 0.0;
        ResourceMetricPointDTO pt = ResourceMetricPointDTO.builder()
                .timestamp(LocalDateTime.now())
                .usedRamMb(usedMb)
                .effectiveRamLimitMb(effectiveLimitMb)
                .ramPercent(ramPct)
                .processCpuPercent(round1(getProcessCpuPercent()))
                .systemCpuPercent(round1(getSystemCpuPercent()))
                .activeJobs(activeJobs.get())
                .engineEnabled(Boolean.TRUE.equals(cfg.getEngineEnabled()))
                .build();
        metricHistory.addLast(pt);
        while (metricHistory.size() > MAX_METRIC_HISTORY_POINTS) {
            metricHistory.pollFirst();
        }
    }

    public JobServiceStatusDTO getStatusSnapshot() {
        JobServiceRuntimeConfig cfg = getConfig();
        recordSamplePointIfDue(false);

        MemoryMXBean memBean = ManagementFactory.getMemoryMXBean();
        MemoryUsage heap = memBean.getHeapMemoryUsage();
        MemoryUsage nonHeap = memBean.getNonHeapMemoryUsage();

        long usedMb = Math.max(1L, heap.getUsed() / BYTES_PER_MB);
        long committedMb = Math.max(1L, heap.getCommitted() / BYTES_PER_MB);
        long jvmMaxMb = getJvmMaxHeapMb();
        long effectiveLimitMb = Math.min(jvmMaxMb, cfg.getMaxRamMb());
        double ramPct = effectiveLimitMb > 0 ? Math.min(100.0, Math.round((usedMb * 1000.0) / effectiveLimitMb) / 10.0) : 0.0;
        long nonHeapMb = Math.max(0L, nonHeap.getUsed() / BYTES_PER_MB);

        double procCpu = round1(getProcessCpuPercent());
        double sysCpu = round1(getSystemCpuPercent());

        int activeWorker = 0;
        int poolSize = 0;
        int queueSize = 0;
        try {
            ThreadPoolExecutor tpe = jobTaskExecutor.getThreadPoolExecutor();
            activeWorker = tpe.getActiveCount();
            poolSize = tpe.getPoolSize();
            queueSize = tpe.getQueue().size();
        } catch (Exception ignored) {}

        int schedPool = 0;
        try {
            schedPool = automationTaskScheduler.getScheduledThreadPoolExecutor().getCorePoolSize();
        } catch (Exception ignored) {}

        boolean enabled = Boolean.TRUE.equals(cfg.getEngineEnabled());
        boolean overRam = usedMb >= effectiveLimitMb || ramPct >= cfg.getMaxHeapUsagePercent();
        boolean overCpu = Math.max(procCpu, sysCpu) >= cfg.getMaxCpuLoadPercent();

        String state;
        String stateMessage;
        if (!enabled) {
            state = safeModeTriggered.get() ? "SAFE_MODE" : "STOPPED";
            stateMessage = safeModeTriggered.get()
                    ? "AUTO SAFE-MODE đã tự động tắt Job Service do quá tải RAM/CPU liên tiếp. Hãy kiểm tra tài nguyên trước khi bật lại."
                    : "Job Service đang TẠM DỪNG — không chạy tác vụ định kỳ, tiêu thụ ~0% CPU.";
        } else if (overRam || overCpu) {
            state = "THROTTLED";
            stateMessage = overRam
                    ? String.format("Đang giới hạn tài nguyên do RAM đạt %d/%d MB (%.1f%%).", usedMb, effectiveLimitMb, ramPct)
                    : String.format("Đang giới hạn tài nguyên do CPU đạt %.1f%% (ngưỡng %d%%).", Math.max(procCpu, sysCpu), cfg.getMaxCpuLoadPercent());
        } else {
            state = "RUNNING";
            stateMessage = String.format("Job Service đang hoạt động ổn định (quét lịch mỗi %ds, tối đa %d luồng song song).",
                    cfg.getDispatcherTickSeconds(), cfg.getMaxConcurrentJobs());
        }

        long uptimeSec = ManagementFactory.getRuntimeMXBean().getUptime() / 1000L;
        String jvmHint = String.format("-Xms64m -Xmx%dm -XX:MaxMetaspaceSize=128m -XX:+UseG1GC -XX:MaxGCPauseMillis=100", cfg.getMaxRamMb());

        return JobServiceStatusDTO.builder()
                .engineEnabled(enabled)
                .state(state)
                .stateMessage(stateMessage)
                .usedRamMb(usedMb)
                .committedRamMb(committedMb)
                .jvmMaxRamMb(jvmMaxMb)
                .configuredMaxRamMb(cfg.getMaxRamMb())
                .effectiveRamLimitMb(effectiveLimitMb)
                .ramUsagePercent(ramPct)
                .nonHeapUsedMb(nonHeapMb)
                .processCpuPercent(procCpu)
                .systemCpuPercent(sysCpu)
                .availableProcessors(Runtime.getRuntime().availableProcessors())
                .activeWorkerThreads(activeWorker)
                .workerPoolSize(poolSize)
                .workerQueueSize(queueSize)
                .schedulerPoolSize(schedPool)
                .activeJobs(activeJobs.get())
                .maxConcurrentJobs(cfg.getMaxConcurrentJobs())
                .throttledCount(throttledCount.get())
                .consecutiveOverloadStrikes(consecutiveOverloadStrikes.get())
                .safeModeTriggered(safeModeTriggered.get())
                .lastThrottleReason(lastThrottleReason)
                .lastThrottleAt(lastThrottleAt)
                .engineStartedAt(engineStartedAt)
                .engineStoppedAt(engineStoppedAt)
                .uptimeSeconds(uptimeSec)
                .recommendedJvmArgs(jvmHint)
                .jvmExceedsConfiguredRam(jvmMaxMb > cfg.getMaxRamMb() + 32)
                .config(cfg)
                .build();
    }

    public long getUsedHeapMb() {
        return ManagementFactory.getMemoryMXBean().getHeapMemoryUsage().getUsed() / BYTES_PER_MB;
    }

    public long getJvmMaxHeapMb() {
        long max = Runtime.getRuntime().maxMemory();
        if (max <= 0 || max == Long.MAX_VALUE) {
            return 512L;
        }
        return Math.max(64L, max / BYTES_PER_MB);
    }

    public double getProcessCpuPercent() {
        try {
            OperatingSystemMXBean os = ManagementFactory.getOperatingSystemMXBean();
            if (os instanceof com.sun.management.OperatingSystemMXBean sunOs) {
                double load = sunOs.getProcessCpuLoad();
                return load >= 0 ? Math.min(100.0, load * 100.0) : 0.0;
            }
        } catch (Throwable ignored) {}
        return 0.0;
    }

    public double getSystemCpuPercent() {
        try {
            OperatingSystemMXBean os = ManagementFactory.getOperatingSystemMXBean();
            if (os instanceof com.sun.management.OperatingSystemMXBean sunOs) {
                double load = sunOs.getCpuLoad();
                return load >= 0 ? Math.min(100.0, load * 100.0) : 0.0;
            }
        } catch (Throwable ignored) {}
        return 0.0;
    }

    private static double round1(double v) {
        return Math.round(v * 10.0) / 10.0;
    }

    private static void validateRange(String label, int value, int min, int max) {
        if (value < min || value > max) {
            throw new IllegalArgumentException(String.format("%s phải nằm trong khoảng %d đến %d.", label, min, max));
        }
    }

    public record GuardResult(boolean allowed, String reason, boolean safeModeTripped) {
        public static GuardResult allow() { return new GuardResult(true, null, false); }
        public static GuardResult deny(String reason, boolean safeModeTripped) { return new GuardResult(false, reason, safeModeTripped); }
    }
}
