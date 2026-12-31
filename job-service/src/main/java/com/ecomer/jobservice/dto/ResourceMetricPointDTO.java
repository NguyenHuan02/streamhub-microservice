package com.ecomer.jobservice.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ResourceMetricPointDTO {
    private LocalDateTime timestamp;
    private long usedRamMb;
    private long effectiveRamLimitMb;
    private double ramPercent;
    private double processCpuPercent;
    private double systemCpuPercent;
    private int activeJobs;
    private boolean engineEnabled;
}
