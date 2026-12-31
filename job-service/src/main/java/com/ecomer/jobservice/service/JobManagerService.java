package com.ecomer.jobservice.service;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.core.JobExecutionEngine;
import com.ecomer.jobservice.core.JobStrategyRegistry;
import com.ecomer.jobservice.dto.JobResponseDTO;
import com.ecomer.jobservice.dto.RowErrorDetail;
import com.ecomer.jobservice.entity.JobRecord;
import com.ecomer.jobservice.enums.JobStatus;
import com.ecomer.jobservice.enums.JobType;
import com.ecomer.jobservice.repository.JobRecordRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class JobManagerService {

    private final JobRecordRepository jobRecordRepository;
    private final JobExecutionEngine executionEngine;
    private final JobStrategyRegistry strategyRegistry;
    private final JobResourceGovernorService resourceGovernor;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Transactional(rollbackFor = Throwable.class)
    public JobResponseDTO createAndSubmitJob(
            JobType jobType,
            String agentUsername,
            Long propertyId,
            MultipartFile file,
            Boolean rollbackOnError
    ) throws Exception {
        var runtimeCfg = resourceGovernor.getConfig();
        if (!Boolean.TRUE.equals(runtimeCfg.getEngineEnabled())
                && Boolean.TRUE.equals(runtimeCfg.getPauseBatchJobsWhenStopped())) {
            throw new IllegalStateException("Job Service đang được Super Admin tạm dừng (bao gồm tác vụ batch). Vui lòng thử lại sau!");
        }

        JobResourceGovernorService.GuardResult guard = resourceGovernor.checkResourceBudget(false);
        if (!guard.allowed()) {
            throw new IllegalStateException("Job Service đang vượt ngưỡng RAM cho phép: " + guard.reason());
        }

        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng tải lên tệp tin hợp lệ!");
        }

        long maxBytes = (long) Math.max(1, runtimeCfg.getMaxUploadFileSizeMb()) * 1024L * 1024L;
        if (file.getSize() > maxBytes) {
            throw new IllegalArgumentException("Tệp tải lên vượt quá giới hạn cho phép (" + runtimeCfg.getMaxUploadFileSizeMb() + " MB) để bảo vệ RAM máy chủ.");
        }

        String originalFilename = file.getOriginalFilename();
        if (originalFilename == null || (!originalFilename.endsWith(".xlsx") && !originalFilename.endsWith(".xls") && !originalFilename.endsWith(".csv"))) {
            throw new IllegalArgumentException("Định dạng tệp không hợp lệ! Vui lòng chỉ sử dụng tệp Excel (.xlsx, .xls) hoặc CSV.");
        }

        String jobCode = "JOB-" + System.currentTimeMillis() + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        boolean rollback = rollbackOnError != null ? rollbackOnError : true;

        byte[] fileBytes = file.getBytes();

        JobRecord record = JobRecord.builder()
                .jobCode(jobCode)
                .jobType(jobType)
                .agentUsername(agentUsername != null ? agentUsername : "host")
                .propertyId(propertyId != null ? propertyId : 1L)
                .fileName(originalFilename)
                .fileSize(file.getSize())
                .status(JobStatus.QUEUED)
                .rollbackOnError(rollback)
                .totalRecords(0)
                .processedRecords(0)
                .successCount(0)
                .failedCount(0)
                .progressPercent(0)
                .createdAt(LocalDateTime.now())
                .build();

        JobRecord saved = jobRecordRepository.save(record);
        log.info("Created new Job Record [{}] with Code [{}] for Agent [{}]", saved.getId(), jobCode, agentUsername);

        // Build Job Context and Dispatch Asynchronously to Thread Pool
        JobContext context = JobContext.builder()
                .jobCode(jobCode)
                .jobType(jobType)
                .agentUsername(agentUsername)
                .propertyId(propertyId)
                .fileName(originalFilename)
                .fileBytes(fileBytes)
                .rollbackOnError(rollback)
                .build();

        // Chỉ đẩy job sang worker thread SAU KHI bản ghi JobRecord đã commit vào DB (tránh race condition & rollback an toàn)
        final Long savedJobId = saved.getId();
        if (TransactionSynchronizationManager.isActualTransactionActive()
                && TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    executionEngine.submitJobAsync(savedJobId, context);
                }
            });
        } else {
            executionEngine.submitJobAsync(savedJobId, context);
        }

        return JobResponseDTO.fromEntity(saved, Collections.emptyList());
    }

    @Transactional(readOnly = true)
    public JobResponseDTO getJobByCode(String jobCode) {
        JobRecord record = jobRecordRepository.findByJobCode(jobCode)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tác vụ với mã: " + jobCode));

        List<RowErrorDetail> errorDetails = Collections.emptyList();
        if (record.getErrorDetailsJson() != null && !record.getErrorDetailsJson().isBlank()) {
            try {
                errorDetails = objectMapper.readValue(record.getErrorDetailsJson(), new TypeReference<List<RowErrorDetail>>() {});
            } catch (Exception e) {
                log.warn("Failed to parse errorDetailsJson for Job [{}]: {}", jobCode, e.getMessage());
            }
        }

        return JobResponseDTO.fromEntity(record, errorDetails);
    }

    @Transactional(readOnly = true)
    public List<JobResponseDTO> getJobHistory(String agentUsername, Long propertyId) {
        List<JobRecord> list;
        if (propertyId != null && propertyId > 0) {
            list = jobRecordRepository.findTop100ByPropertyIdOrderByCreatedAtDesc(propertyId);
        } else if (agentUsername != null && !agentUsername.isBlank()) {
            list = jobRecordRepository.findTop100ByAgentUsernameOrderByCreatedAtDesc(agentUsername);
        } else {
            list = jobRecordRepository.findTop100ByOrderByCreatedAtDesc();
        }

        return list.stream()
                .map(r -> {
                    List<RowErrorDetail> errors = Collections.emptyList();
                    if (r.getErrorDetailsJson() != null && !r.getErrorDetailsJson().isBlank()) {
                        try {
                            errors = objectMapper.readValue(r.getErrorDetailsJson(), new TypeReference<List<RowErrorDetail>>() {});
                        } catch (Exception ignored) {}
                    }
                    return JobResponseDTO.fromEntity(r, errors);
                })
                .collect(Collectors.toList());
    }

    public byte[] getTemplateForJobType(JobType jobType) throws Exception {
        return strategyRegistry.getStrategy(jobType)
                .orElseThrow(() -> new IllegalArgumentException("Không có Strategy cho loại tác vụ: " + jobType))
                .generateSampleTemplate();
    }
}
