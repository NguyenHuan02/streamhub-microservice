package com.ecomer.jobservice.dto;

import com.ecomer.jobservice.entity.JobRecord;
import com.ecomer.jobservice.enums.JobStatus;
import com.ecomer.jobservice.enums.JobType;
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
public class JobResponseDTO {
    private String jobCode;
    private JobType jobType;
    private String agentUsername;
    private Long propertyId;
    private String fileName;
    private Long fileSize;
    private String reportPath;
    private JobStatus status;
    private Boolean rollbackOnError;
    private Integer totalRecords;
    private Integer processedRecords;
    private Integer successCount;
    private Integer failedCount;
    private Integer progressPercent;
    private String errorSummary;
    private List<RowErrorDetail> errorDetails;
    private Long executionTimeMs;
    private LocalDateTime createdAt;
    private LocalDateTime startedAt;
    private LocalDateTime completedAt;

    public static JobResponseDTO fromEntity(JobRecord record, List<RowErrorDetail> parsedErrors) {
        if (record == null) return null;
        return JobResponseDTO.builder()
                .jobCode(record.getJobCode())
                .jobType(record.getJobType())
                .agentUsername(record.getAgentUsername())
                .propertyId(record.getPropertyId())
                .fileName(record.getFileName())
                .fileSize(record.getFileSize())
                .reportPath(record.getFilePath() != null && record.getFilePath().startsWith("reports/")
                        ? record.getFilePath()
                        : null)
                .status(record.getStatus())
                .rollbackOnError(record.getRollbackOnError())
                .totalRecords(record.getTotalRecords())
                .processedRecords(record.getProcessedRecords())
                .successCount(record.getSuccessCount())
                .failedCount(record.getFailedCount())
                .progressPercent(record.getProgressPercent())
                .errorSummary(record.getErrorSummary())
                .errorDetails(parsedErrors)
                .executionTimeMs(record.getExecutionTimeMs())
                .createdAt(record.getCreatedAt())
                .startedAt(record.getStartedAt())
                .completedAt(record.getCompletedAt())
                .build();
    }
}
