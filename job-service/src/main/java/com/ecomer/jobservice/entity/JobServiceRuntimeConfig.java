package com.ecomer.jobservice.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Singleton DB-backed runtime configuration for job-service engine control (ON/OFF)
 * and resource quotas (RAM, CPU, concurrency, thread pools, tick interval).
 * Managed exclusively by SUPER_ADMIN from the Admin Portal with zero restart required.
 */
@Entity
@Table(name = "job_service_runtime_config")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class JobServiceRuntimeConfig {

    public static final Long SINGLETON_ID = 1L;

    @Id
    private Long id;

    /** Master switch: when false, background scheduler ticks are completely cancelled (0% CPU). */
    @Builder.Default
    @Column(name = "engine_enabled", nullable = false)
    private Boolean engineEnabled = false;

    /** Soft/hard runtime heap RAM ceiling in MB. Jobs are throttled if JVM heap used exceeds this limit. */
    @Builder.Default
    @Column(name = "max_ram_mb", nullable = false)
    private Integer maxRamMb = 256;

    /** Max allowed heap percentage of effective RAM budget before throttling (40..95%). */
    @Builder.Default
    @Column(name = "max_heap_usage_percent", nullable = false)
    private Integer maxHeapUsagePercent = 75;

    /** Max allowed process/system CPU load percentage before throttling background sweeps (20..95%). */
    @Builder.Default
    @Column(name = "max_cpu_load_percent", nullable = false)
    private Integer maxCpuLoadPercent = 70;

    /** Core worker threads for batch job executor (1..16). */
    @Builder.Default
    @Column(name = "worker_core_threads", nullable = false)
    private Integer workerCoreThreads = 2;

    /** Max worker threads for batch job executor (1..32). */
    @Builder.Default
    @Column(name = "worker_max_threads", nullable = false)
    private Integer workerMaxThreads = 4;

    /** Scheduler thread pool size for recurring automation sweeps (1..8). */
    @Builder.Default
    @Column(name = "scheduler_pool_size", nullable = false)
    private Integer schedulerPoolSize = 2;

    /** Global concurrency cap (Semaphore) across scheduled + batch jobs (1..16). */
    @Builder.Default
    @Column(name = "max_concurrent_jobs", nullable = false)
    private Integer maxConcurrentJobs = 2;

    /** Dispatcher tick interval in seconds when engine is ON (15..600s). */
    @Builder.Default
    @Column(name = "dispatcher_tick_seconds", nullable = false)
    private Integer dispatcherTickSeconds = 60;

    /** Max upload file size allowed for Excel/CSV batch jobs in MB (1..100). */
    @Builder.Default
    @Column(name = "max_upload_file_size_mb", nullable = false)
    private Integer maxUploadFileSizeMb = 20;

    /** Cooldown backoff seconds after consecutive downstream failures (30..3600s). */
    @Builder.Default
    @Column(name = "failure_backoff_seconds", nullable = false)
    private Integer failureBackoffSeconds = 120;

    /** If true, also rejects new on-demand Excel/batch uploads while engine is OFF. */
    @Builder.Default
    @Column(name = "pause_batch_jobs_when_stopped", nullable = false)
    private Boolean pauseBatchJobsWhenStopped = false;

    /** Auto Safe-Mode: automatically stops Job Service and alerts Super Admin after consecutive overloads. */
    @Builder.Default
    @Column(name = "auto_safe_mode_enabled", nullable = false)
    private Boolean autoSafeModeEnabled = true;

    /** Number of consecutive RAM/CPU overload strikes before triggering Auto Safe-Mode (2..20). */
    @Builder.Default
    @Column(name = "safe_mode_trigger_strikes", nullable = false)
    private Integer safeModeTriggerStrikes = 3;

    /** Retention days for job_records & resource_audit_logs automatic DB cleanup (1..365). */
    @Builder.Default
    @Column(name = "history_retention_days", nullable = false)
    private Integer historyRetentionDays = 30;

    @Column(name = "updated_by", length = 100)
    private String updatedBy;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @PrePersist
    @PreUpdate
    public void touch() {
        if (id == null) id = SINGLETON_ID;
        if (engineEnabled == null) engineEnabled = false;
        if (maxRamMb == null) maxRamMb = 256;
        if (maxHeapUsagePercent == null) maxHeapUsagePercent = 75;
        if (maxCpuLoadPercent == null) maxCpuLoadPercent = 70;
        if (workerCoreThreads == null) workerCoreThreads = 2;
        if (workerMaxThreads == null) workerMaxThreads = 4;
        if (schedulerPoolSize == null) schedulerPoolSize = 2;
        if (maxConcurrentJobs == null) maxConcurrentJobs = 2;
        if (dispatcherTickSeconds == null) dispatcherTickSeconds = 60;
        if (maxUploadFileSizeMb == null) maxUploadFileSizeMb = 20;
        if (failureBackoffSeconds == null) failureBackoffSeconds = 120;
        if (pauseBatchJobsWhenStopped == null) pauseBatchJobsWhenStopped = false;
        if (autoSafeModeEnabled == null) autoSafeModeEnabled = true;
        if (safeModeTriggerStrikes == null) safeModeTriggerStrikes = 3;
        if (historyRetentionDays == null) historyRetentionDays = 30;
        updatedAt = LocalDateTime.now();
    }
}
