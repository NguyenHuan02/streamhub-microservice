package com.ecomer.jobservice.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FleetResourceOverviewDTO {
    private HardwareInfoDTO hardware;
    private List<ServiceLiveResourceDTO> services;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class HardwareInfoDTO {
        private long totalPhysicalRamMb;
        private long freePhysicalRamMb;
        private int cpuCores;
        private String osName;
        private String osArch;
        private long safeTotalHeapBudgetMb;
        private long configuredTotalMinRamMb;
        private long configuredTotalMaxRamMb;
        private long configuredTotalMetaspaceMb;
        private long liveTotalUsedHeapMb;
        private int onlineServiceCount;
        private int totalServiceCount;
        private double budgetUsagePercent;
        private boolean exceedsSafeHardwareBudget;
        private String hardwareRecommendation;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ServiceLiveResourceDTO {
        private String serviceKey;
        private String displayName;
        private int port;
        private String tier;
        private int minRamMb;
        private int maxRamMb;
        private int maxMetaspaceMb;
        private int maxThreads;
        private int maxDbPool;
        private String vmOptions;
        private String updatedBy;
        private LocalDateTime updatedAt;

        // Live telemetry from Actuator / JVM
        private boolean online;
        private long usedHeapMb;
        private long committedHeapMb;
        private long actualJvmMaxMb;
        private double cpuPercent;
        private int liveThreads;
        private boolean jvmLimitMismatch;
    }
}
