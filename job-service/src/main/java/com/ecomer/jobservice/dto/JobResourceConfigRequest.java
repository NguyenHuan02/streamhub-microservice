package com.ecomer.jobservice.dto;

import lombok.Data;

@Data
public class JobResourceConfigRequest {
    private Boolean engineEnabled;
    private Integer maxRamMb;
    private Integer maxHeapUsagePercent;
    private Integer maxCpuLoadPercent;
    private Integer workerCoreThreads;
    private Integer workerMaxThreads;
    private Integer schedulerPoolSize;
    private Integer maxConcurrentJobs;
    private Integer dispatcherTickSeconds;
    private Integer maxUploadFileSizeMb;
    private Integer failureBackoffSeconds;
    private Boolean pauseBatchJobsWhenStopped;
    private Boolean autoSafeModeEnabled;
    private Integer safeModeTriggerStrikes;
    private Integer historyRetentionDays;
}
