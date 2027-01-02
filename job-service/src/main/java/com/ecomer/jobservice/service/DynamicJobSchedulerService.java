package com.ecomer.jobservice.service;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.core.JobStrategy;
import com.ecomer.jobservice.core.JobStrategyRegistry;
import com.ecomer.jobservice.entity.JobRecord;
import com.ecomer.jobservice.entity.JobServiceRuntimeConfig;
import com.ecomer.jobservice.entity.ScheduledJobConfig;
import com.ecomer.jobservice.enums.JobStatus;
import com.ecomer.jobservice.enums.JobType;
import com.ecomer.jobservice.repository.JobRecordRepository;
import com.ecomer.jobservice.repository.ScheduledJobConfigRepository;
import jakarta.annotation.PreDestroy;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Resource-Aware Dynamic Background Job Coordinator.
 * - Master ON/OFF switch controlled exclusively by SUPER_ADMIN (persisted in DB).
 * - When STOPPED, the dispatcher timer is completely cancelled (0 ticks, 0 DB polls, 0% CPU).
 * - When RUNNING, checks RAM/CPU quotas via JobResourceGovernorService and applies failure backoff
 *   before dispatching due jobs within maxConcurrentJobs.
 */
@Slf4j
@Service
public class DynamicJobSchedulerService implements ApplicationRunner {

    private final ScheduledJobConfigRepository scheduleRepo;
    private final JobRecordRepository jobRecordRepo;
    private final JobStrategyRegistry strategyRegistry;
    private final JobLockService lockService;
    private final JobResourceGovernorService resourceGovernor;
    private final ThreadPoolTaskScheduler automationScheduler;

    private final Object lifecycleLock = new Object();
    private volatile ScheduledFuture<?> dispatcherFuture;
    private volatile int activeTickSeconds = -1;

    // Per-job failure backoff state to avoid hammering downstream when product-service is down
    private final Map<JobType, AtomicInteger> consecutiveFailures = new ConcurrentHashMap<>();
    private final Map<JobType, Instant> backoffUntilMap = new ConcurrentHashMap<>();

    public DynamicJobSchedulerService(
            ScheduledJobConfigRepository scheduleRepo,
            JobRecordRepository jobRecordRepo,
            JobStrategyRegistry strategyRegistry,
            JobLockService lockService,
            JobResourceGovernorService resourceGovernor,
            @Qualifier("automationTaskScheduler") ThreadPoolTaskScheduler automationScheduler) {
        this.scheduleRepo = scheduleRepo;
        this.jobRecordRepo = jobRecordRepo;
        this.strategyRegistry = strategyRegistry;
        this.lockService = lockService;
        this.resourceGovernor = resourceGovernor;
        this.automationScheduler = automationScheduler;
    }

    @Override
    public void run(ApplicationArguments args) {
        seedDefaultSchedules();
        syncDispatcherLifecycle();
    }

    @PreDestroy
    public void shutdown() {
        cancelDispatcher();
    }

    private void seedDefaultSchedules() {
        ensureSchedule(
                JobType.BOOKING_NOSHOW_AUTO_CANCEL,
                "Tự động hủy đơn Check-in trễ (No-Show)",
                "Quét định kỳ các đơn PENDING/CONFIRMED quá hạn giờ Check-in + thời gian trễ cho phép của từng Host -> Hủy đơn, trả phòng về trống (AVAILABLE) và ghi lịch sử bất biến.",
                true,
                180
        );
        ensureSchedule(
                JobType.BOOKING_CHECKOUT_EXPIRED,
                "Tự động xử lý quá giờ Check-out",
                "Quét định kỳ các đơn CHECKED_IN quá giờ Check-out + gia hạn -> Tự chốt CHECKED_OUT + chuyển phòng CLEANING hoặc bắn cảnh báo Realtime 1 lần duy nhất vào chuông Lễ tân.",
                true,
                180
        );
        ensureSchedule(
                JobType.BOOKING_UNPAID_EXPIRE,
                "Tự hủy đơn online quá hạn thanh toán cọc",
                "Giải phóng phòng tự động cho các đơn PENDING chưa thanh toán tiền cọc sau thời gian giữ chỗ.",
                true,
                180
        );
        ensureSchedule(
                JobType.VOUCHER_EXPIRE_SWEEP,
                "Quét mã khuyến mãi hết hạn",
                "Tự động chuyển trạng thái các mã voucher quá ngày hiệu lực sang EXPIRED.",
                true,
                3600
        );
        ensureSchedule(
                JobType.OTA_BOOST_SWEEP,
                "Quét gói Đẩy Top OTA hết hạn & cân bằng xoay vòng",
                "Tự động tắt các gói Đẩy Top cố định quá hạn (7/15/30 ngày), cập nhật trạng thái đơn EXPIRED và làm mới bộ đếm pacing xoay vòng SmartRank v3.0.",
                true,
                600
        );
        ensureSchedule(
                JobType.HOST_DAILY_CHECKIN_PAYOUT,
                "Auto-Job Chi trả Ví Host & Ăn chia No-Show (18:00 hàng ngày)",
                "Job-Service tự động gọi Payment-Service mỗi 5 phút (kích hoạt từ giờ cấu hình, mặc định 18:00): trả 100% tiền net sau VAT & HH cho đơn khách đã check-in vào Ví Host; tự chốt NO_SHOW cho đơn quá ngày check-in chưa nhận phòng và tự động ăn chia Host % (mặc định 40% vào Ví Host) / Sàn % (mặc định 60% vào sổ cái Sàn).",
                true,
                300
        );
        ensureSchedule(
                JobType.FINANCE_DAILY_SETTLEMENT_BATCH,
                "Auto-Job Gom phiếu Quyết toán ngày (Chờ duyệt chi)",
                "Chạy ngầm định kỳ gọi Payment-Service gom các giao dịch đã đối soát lập phiếu quyết toán (PENDING) cho từng Host — không tự giải ngân ra ngân hàng; các lệnh rút ngân hàng / giá trị lớn bắt buộc qua Phê duyệt Cấp cao.",
                true,
                1800
        );
        ensureSchedule(
                JobType.FINANCE_MONTHLY_DEBT_COLLECTION,
                "Auto-Job Thu công nợ phí sàn cuối tháng & Khóa quá hạn",
                "Chạy ngầm gọi Payment-Service quét công nợ phí sàn (đơn tiền mặt offline): tự trừ Ví điện tử Host nếu đủ tiền, gửi cảnh báo 2 ngày nếu thiếu, và tự khóa tài khoản Host nếu quá hạn 2 ngày chưa thanh toán.",
                true,
                3600
        );
        ensureSchedule(
                JobType.FINANCE_THREE_WAY_RECONCILIATION,
                "Auto-Job Đối soát 3 chiều (Sổ cái ↔ Cổng TT ↔ Ngân hàng)",
                "Chạy ngầm gọi Payment-Service đối soát tự động 3 chiều giữa Sổ cái nội bộ, Cổng thanh toán (VNPay/MoMo/VietQR) và Quyết toán; tự gắn cờ MISMATCH để kế toán rà soát.",
                true,
                3600
        );
        ensureSchedule(
                JobType.FINANCE_SUBSCRIPTION_AUTO_RENEW,
                "Auto-Job Gia hạn Gói thuê bao hàng tháng (Tự trừ Ví Host)",
                "Chạy ngầm gọi Payment-Service quét các gói thuê bao trả phí đến hạn: nếu Host bật Auto gia hạn sẽ tự động trừ tiền từ Ví điện tử Host và gia hạn 30 ngày; nếu tắt sẽ chuyển RENEWAL_DUE để Host tự gia hạn.",
                true,
                3600
        );
        log.info("[AUTO-SCHEDULER] Initialized {} recurring automation jobs.", scheduleRepo.count());
    }

    private void ensureSchedule(JobType type, String name, String desc, boolean enabled, int intervalSec) {
        var existingOpt = scheduleRepo.findByJobType(type);
        if (existingOpt.isEmpty()) {
            scheduleRepo.save(ScheduledJobConfig.builder()
                    .jobType(type)
                    .displayName(name)
                    .description(desc)
                    .enabled(enabled)
                    .intervalSeconds(intervalSec)
                    .lastStatus("IDLE")
                    .lastMessage("Sẵn sàng chạy theo lịch")
                    .build());
        } else {
            ScheduledJobConfig existing = existingOpt.get();
            if (!desc.equals(existing.getDescription())) {
                existing.setDescription(desc);
                scheduleRepo.save(existing);
            }
        }
    }

    /**
     * Synchronizes the dynamic dispatcher timer with the persisted JobServiceRuntimeConfig.
     * Cancels timer completely when engineEnabled=false so idle CPU is ~0%.
     */
    public void syncDispatcherLifecycle() {
        synchronized (lifecycleLock) {
            JobServiceRuntimeConfig cfg = resourceGovernor.getConfig();
            boolean shouldRun = Boolean.TRUE.equals(cfg.getEngineEnabled());
            int tickSeconds = Math.max(15, cfg.getDispatcherTickSeconds());

            if (!shouldRun) {
                cancelDispatcherLocked();
                log.info("[AUTO-SCHEDULER] Engine is STOPPED — background dispatcher timer cancelled (0% idle polling).");
                return;
            }

            if (dispatcherFuture != null && !dispatcherFuture.isCancelled() && !dispatcherFuture.isDone()
                    && activeTickSeconds == tickSeconds) {
                return;
            }

            cancelDispatcherLocked();
            Instant firstRun = Instant.now().plusSeconds(3);
            dispatcherFuture = automationScheduler.scheduleWithFixedDelay(
                    this::dispatchDueJobs,
                    firstRun,
                    Duration.ofSeconds(tickSeconds)
            );
            activeTickSeconds = tickSeconds;
            // Clear stale failure backoffs when manually started / reconfigured
            consecutiveFailures.clear();
            backoffUntilMap.clear();
            log.info("[AUTO-SCHEDULER] Engine STARTED — dispatcher tick scheduled every {}s.", tickSeconds);
        }
    }

    public void cancelDispatcher() {
        synchronized (lifecycleLock) {
            cancelDispatcherLocked();
        }
    }

    private void cancelDispatcherLocked() {
        if (dispatcherFuture != null) {
            dispatcherFuture.cancel(false);
            dispatcherFuture = null;
        }
        activeTickSeconds = -1;
    }

    /**
     * Dynamic dispatcher tick — ONLY invoked when master engineEnabled == true.
     */
    public void dispatchDueJobs() {
        if (!resourceGovernor.isEngineEnabled()) {
            cancelDispatcher();
            return;
        }

        JobResourceGovernorService.GuardResult guard = resourceGovernor.checkResourceBudget(true);
        if (!guard.allowed()) {
            log.warn("[AUTO-SCHEDULER] Skipping tick due to resource guard: {}", guard.reason());
            if (guard.safeModeTripped()) {
                cancelDispatcher();
            }
            return;
        }

        runDailyRetentionCleanupIfDue();

        LocalDateTime now = LocalDateTime.now();
        Instant nowInstant = Instant.now();
        List<ScheduledJobConfig> all = scheduleRepo.findAllByOrderByIdAsc();

        for (ScheduledJobConfig cfg : all) {
            if (!resourceGovernor.isEngineEnabled()) {
                return;
            }
            if (!Boolean.TRUE.equals(cfg.getEnabled())) continue;

            // Respect exponential backoff if this job failed recently
            Instant backoffUntil = backoffUntilMap.get(cfg.getJobType());
            if (backoffUntil != null && nowInstant.isBefore(backoffUntil)) {
                continue;
            }

            boolean due = cfg.getLastRunAt() == null
                    || cfg.getLastRunAt().plusSeconds(cfg.getIntervalSeconds()).isBefore(now);
            if (!due) continue;

            // Re-check resource budget & concurrency slot before queuing each sweep
            JobResourceGovernorService.GuardResult perJobGuard = resourceGovernor.checkResourceBudget(true);
            if (!perJobGuard.allowed()) {
                log.warn("[AUTO-SCHEDULER] Stopping dispatch loop for {}: {}", cfg.getJobType(), perJobGuard.reason());
                break;
            }

            if (!resourceGovernor.tryAcquireJobSlot()) {
                log.debug("[AUTO-SCHEDULER] Max concurrent jobs reached; deferring {} to next tick.", cfg.getJobType());
                break;
            }

            try {
                automationScheduler.execute(() -> {
                    try {
                        executeJobInternal(cfg.getJobType(), null, "system-scheduler", true);
                    } finally {
                        resourceGovernor.releaseJobSlot();
                    }
                });
            } catch (Exception submitEx) {
                resourceGovernor.releaseJobSlot();
                log.warn("[AUTO-SCHEDULER] Could not submit {}: {}", cfg.getJobType(), submitEx.getMessage());
            }
        }
    }

    private volatile LocalDateTime lastRetentionCleanupAt;

    private void runDailyRetentionCleanupIfDue() {
        LocalDateTime now = LocalDateTime.now();
        if (lastRetentionCleanupAt != null && lastRetentionCleanupAt.plusHours(24).isAfter(now)) {
            return;
        }
        lastRetentionCleanupAt = now;
        try {
            resourceGovernor.cleanupOldHistory(null, "auto-retention-cleaner");
        } catch (Exception e) {
            log.debug("[AUTO-SCHEDULER] Daily retention cleanup skipped: {}", e.getMessage());
        }
    }

    public List<ScheduledJobConfig> listScheduledJobs() {
        return scheduleRepo.findAllByOrderByIdAsc();
    }

    public ScheduledJobConfig updateSchedule(JobType jobType, Boolean enabled, Integer intervalSeconds) {
        ScheduledJobConfig cfg = scheduleRepo.findByJobType(jobType)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy cấu hình job: " + jobType));
        if (enabled != null) cfg.setEnabled(enabled);
        if (intervalSeconds != null) {
            if (intervalSeconds < 30 || intervalSeconds > 86400) {
                throw new IllegalArgumentException("Chu kỳ chạy phải từ 30 giây đến 86400 giây (24 giờ).");
            }
            cfg.setIntervalSeconds(intervalSeconds);
        }
        return scheduleRepo.save(cfg);
    }

    /**
     * Trigger immediate synchronous execution (for Host "Chạy quét ngay" or Super Admin "Run Now").
     */
    public Map<String, Object> runNow(JobType jobType, Long propertyId, String actorUsername) {
        return runNow(jobType, propertyId, actorUsername, "vi");
    }

    public Map<String, Object> runNow(JobType jobType, Long propertyId, String actorUsername, String language) {
        JobResourceGovernorService.GuardResult guard = resourceGovernor.checkResourceBudget(false);
        if (!guard.allowed()) {
            throw new IllegalStateException("Không thể chạy ngay do vượt giới hạn RAM: " + guard.reason());
        }
        if (!resourceGovernor.tryAcquireJobSlot()) {
            throw new IllegalStateException("Đang đạt giới hạn số job chạy song song tối đa. Vui lòng thử lại sau vài giây.");
        }
        try {
            return executeJobInternal(jobType, propertyId, actorUsername != null ? actorUsername : "manual-trigger", false, language);
        } finally {
            resourceGovernor.releaseJobSlot();
        }
    }

    public List<JobRecord> getRecentHistory(Long propertyId) {
        if (propertyId != null && propertyId > 0) {
            return jobRecordRepo.findTop30ByPropertyIdOrderByCreatedAtDesc(propertyId);
        }
        return jobRecordRepo.findTop50ByOrderByCreatedAtDesc();
    }

    private Map<String, Object> executeJobInternal(JobType jobType, Long propertyId, String actor, boolean isSystemTick) {
        return executeJobInternal(jobType, propertyId, actor, isSystemTick, "vi");
    }

    private Map<String, Object> executeJobInternal(JobType jobType, Long propertyId, String actor, boolean isSystemTick, String language) {
        String lockName = "AUTO_JOB:" + jobType.name() + (propertyId != null ? (":" + propertyId) : "");
        if (!lockService.tryAcquire(lockName, 90)) {
            return Map.of("jobType", jobType.name(), "status", "SKIPPED", "message", "Job đang chạy ở một luồng khác.");
        }

        long startMs = System.currentTimeMillis();
        String jobCode = "AUTO-" + jobType.name().substring(0, Math.min(8, jobType.name().length()))
                + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        JobRecord record = null;

        try {
            if (!isSystemTick) {
                record = jobRecordRepo.save(JobRecord.builder()
                        .jobCode(jobCode)
                        .jobType(jobType)
                        .agentUsername(actor)
                        .propertyId(propertyId != null ? propertyId : 0L)
                        .status(JobStatus.PROCESSING)
                        .startedAt(LocalDateTime.now())
                        .build());
            }

            JobStrategy strategy = strategyRegistry.getStrategy(jobType)
                    .orElseThrow(() -> new IllegalArgumentException("Chưa đăng ký Strategy cho " + jobType));

            JobContext ctx = JobContext.builder()
                    .jobCode(jobCode)
                    .jobType(jobType)
                    .agentUsername(actor)
                    .propertyId(propertyId)
                    .language(language != null && !language.isBlank() ? language.trim().toLowerCase() : "vi")
                    .build();

            strategy.execute(ctx);

            // Reset backoff on success
            consecutiveFailures.remove(jobType);
            backoffUntilMap.remove(jobType);

            long elapsed = System.currentTimeMillis() - startMs;
            String summary = ctx.getFileName() != null ? ctx.getFileName() : "Hoàn tất quét tự động.";

            // Only persist JobRecord history when manually triggered, at least 1 record affected, or an audit report was exported
            if (record == null && (ctx.getSuccessCount() > 0 || ctx.getReportRelativePath() != null)) {
                record = JobRecord.builder()
                        .jobCode(jobCode)
                        .jobType(jobType)
                        .agentUsername(actor)
                        .propertyId(propertyId != null ? propertyId : 0L)
                        .startedAt(LocalDateTime.now().minusNanos(elapsed * 1_000_000L))
                        .build();
            }
            if (record != null) {
                String safeSummary = summary.length() > 250 ? summary.substring(0, 247) + "..." : summary;
                record.setStatus(JobStatus.COMPLETED);
                record.setFileName(safeSummary);
                if (ctx.getReportRelativePath() != null) {
                    record.setFilePath("reports/" + ctx.getReportRelativePath());
                }
                record.setTotalRecords(ctx.getTotalRecords());
                record.setProcessedRecords(ctx.getProcessedRecords());
                record.setSuccessCount(ctx.getSuccessCount());
                record.setProgressPercent(100);
                record.setExecutionTimeMs(elapsed);
                record.setCompletedAt(LocalDateTime.now());
                jobRecordRepo.save(record);
            }

            String scheduleMsg = ctx.getReportRelativePath() != null
                    ? (summary + " · Report: reports/" + ctx.getReportRelativePath())
                    : summary;
            updateScheduleMetrics(jobType, "SUCCESS", ctx.getTotalRecords(), ctx.getSuccessCount(), elapsed, scheduleMsg);

            java.util.LinkedHashMap<String, Object> result = new java.util.LinkedHashMap<>();
            result.put("jobCode", jobCode);
            result.put("jobType", jobType.name());
            result.put("status", "COMPLETED");
            result.put("scannedCount", ctx.getTotalRecords());
            result.put("affectedCount", ctx.getSuccessCount());
            result.put("durationMs", elapsed);
            result.put("message", summary);
            if (ctx.getReportRelativePath() != null) {
                result.put("reportPath", "reports/" + ctx.getReportRelativePath());
            }
            return result;
        } catch (Exception ex) {
            long elapsed = System.currentTimeMillis() - startMs;
            String errMsg = ex.getMessage() != null ? ex.getMessage() : "Lỗi thực thi job tự động";
            log.error("[AUTO-SCHEDULER] Job {} failed: {}", jobType, errMsg);

            // Apply exponential failure backoff so broken downstream never overheats CPU
            if (isSystemTick) {
                int fails = consecutiveFailures.computeIfAbsent(jobType, k -> new AtomicInteger(0)).incrementAndGet();
                long baseBackoff = Math.max(30, resourceGovernor.getConfig().getFailureBackoffSeconds());
                long multiplier = Math.min(4L, 1L << Math.min(2, fails - 1));
                long backoffSec = baseBackoff * multiplier;
                backoffUntilMap.put(jobType, Instant.now().plusSeconds(backoffSec));
                errMsg = errMsg + String.format(" (Tự giãn cách %ds sau %d lần lỗi)", backoffSec, fails);
            }

            if (record != null) {
                record.setStatus(JobStatus.FAILED);
                record.setErrorSummary(errMsg);
                record.setExecutionTimeMs(elapsed);
                record.setCompletedAt(LocalDateTime.now());
                jobRecordRepo.save(record);
            }

            updateScheduleMetrics(jobType, "FAILED", 0, 0, elapsed, errMsg);

            return Map.of(
                    "jobCode", jobCode,
                    "jobType", jobType.name(),
                    "status", "FAILED",
                    "durationMs", elapsed,
                    "message", errMsg
            );
        } finally {
            lockService.release(lockName);
        }
    }

    private void updateScheduleMetrics(JobType jobType, String status, int scanned, int affected, long durationMs, String msg) {
        scheduleRepo.findByJobType(jobType).ifPresent(cfg -> {
            cfg.setLastRunAt(LocalDateTime.now());
            cfg.setLastStatus(status);
            cfg.setLastScannedCount(scanned);
            cfg.setLastAffectedCount(affected);
            cfg.setLastDurationMs(durationMs);
            cfg.setLastMessage(msg);
            scheduleRepo.save(cfg);
        });
    }
}
