package com.ecomer.jobservice.dto;

import com.ecomer.jobservice.entity.JobServiceRuntimeConfig;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class JobServiceStatusDTO {
    private boolean engineEnabled;
    /** RUNNING, STOPPED, THROTTLED */
    private String state;
    private String stateMessage;

    // Memory telemetry (MB)
    private long usedRamMb;
    private long committedRamMb;
    private long jvmMaxRamMb;
    private int configuredMaxRamMb;
    private long effectiveRamLimitMb;
    private double ramUsagePercent;
    private long nonHeapUsedMb;

    // CPU telemetry (%)
    private double processCpuPercent;
    private double systemCpuPercent;
    private int availableProcessors;

    // Thread pool & concurrency telemetry
    private int activeWorkerThreads;
    private int workerPoolSize;
    private int workerQueueSize;
    private int schedulerPoolSize;
    private int activeJobs;
    private int maxConcurrentJobs;

    // Guardrail stats
    private long throttledCount;
    private int consecutiveOverloadStrikes;
    private boolean safeModeTriggered;
    private String lastThrottleReason;
    private LocalDateTime lastThrottleAt;
    private LocalDateTime engineStartedAt;
    private LocalDateTime engineStoppedAt;
    private long uptimeSeconds;

    // Helpful JVM hard-limit hint for ops/dev
    private String recommendedJvmArgs;
    private boolean jvmExceedsConfiguredRam;

    // Current persisted config
    private JobServiceRuntimeConfig config;
}
