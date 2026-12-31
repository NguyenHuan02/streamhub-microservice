package com.ecomer.jobservice.core;

import com.ecomer.jobservice.enums.JobStatus;
import com.ecomer.jobservice.repository.JobRecordRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * Bean tách riêng khỏi JobExecutionEngine để đảm bảo Spring AOP proxy
 * kích hoạt đúng Propagation.REQUIRES_NEW (tránh lỗi self-invocation).
 * Nhờ vậy, kể cả khi Strategy rollback toàn bộ transaction dữ liệu,
 * trạng thái FAILED/tiến độ của JobRecord vẫn được ghi nhận an toàn.
 */
@Service
@RequiredArgsConstructor
public class JobStatusPersistenceService {

    private final JobRecordRepository jobRecordRepository;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Transactional(propagation = Propagation.REQUIRES_NEW, rollbackFor = Throwable.class)
    public void markJobProcessing(Long jobRecordId) {
        jobRecordRepository.findById(jobRecordId).ifPresent(job -> {
            job.setStatus(JobStatus.PROCESSING);
            job.setStartedAt(LocalDateTime.now());
            job.setProgressPercent(5);
            jobRecordRepository.save(job);
        });
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW, rollbackFor = Throwable.class)
    public void updateJobProgress(Long jobRecordId, int percent, int processed, int total) {
        jobRecordRepository.findById(jobRecordId).ifPresent(job -> {
            job.setProgressPercent(percent);
            job.setProcessedRecords(processed);
            job.setTotalRecords(total);
            jobRecordRepository.save(job);
        });
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW, rollbackFor = Throwable.class)
    public void markJobCompleted(Long jobRecordId, JobContext context, long elapsedMs) {
        jobRecordRepository.findById(jobRecordId).ifPresent(job -> {
            job.setStatus(JobStatus.COMPLETED);
            job.setProgressPercent(100);
            job.setTotalRecords(context.getTotalRecords());
            job.setProcessedRecords(context.getProcessedRecords());
            job.setSuccessCount(context.getSuccessCount());
            job.setFailedCount(context.getFailedCount());
            job.setExecutionTimeMs(elapsedMs);
            job.setCompletedAt(LocalDateTime.now());

            if (!context.getErrors().isEmpty()) {
                try {
                    job.setErrorDetailsJson(objectMapper.writeValueAsString(context.getErrors()));
                } catch (Exception ignored) {}
            }
            jobRecordRepository.save(job);
        });
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW, rollbackFor = Throwable.class)
    public void markJobFailed(Long jobRecordId, JobContext context, Throwable ex, long elapsedMs) {
        jobRecordRepository.findById(jobRecordId).ifPresent(job -> {
            job.setStatus(JobStatus.FAILED);
            job.setErrorSummary(ex.getMessage() != null ? ex.getMessage() : "Lỗi không xác định trong quá trình thực thi Job.");
            job.setExecutionTimeMs(elapsedMs);
            job.setCompletedAt(LocalDateTime.now());
            job.setTotalRecords(context.getTotalRecords());
            job.setProcessedRecords(context.getProcessedRecords());
            job.setSuccessCount(0); // 100% Rolled back
            job.setFailedCount(context.getFailedCount() > 0 ? context.getFailedCount() : context.getTotalRecords());

            if (!context.getErrors().isEmpty()) {
                try {
                    job.setErrorDetailsJson(objectMapper.writeValueAsString(context.getErrors()));
                } catch (Exception ignored) {}
            }
            jobRecordRepository.save(job);
        });
    }
}
