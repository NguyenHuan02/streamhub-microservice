package com.ecomer.jobservice.core;

import com.ecomer.jobservice.service.JobResourceGovernorService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
public class JobExecutionEngine {

    private final JobStatusPersistenceService statusPersistenceService;
    private final JobStrategyRegistry strategyRegistry;
    private final JobResourceGovernorService resourceGovernor;

    @Async("jobTaskExecutor")
    public void submitJobAsync(Long jobRecordId, JobContext context) {
        long startTime = System.currentTimeMillis();
        boolean acquired = false;
        log.info("Starting worker execution for Job ID [{}] - Code [{}] - Type [{}] on Thread [{}]",
                jobRecordId, context.getJobCode(), context.getJobType(), Thread.currentThread().getName());

        try {
            JobResourceGovernorService.GuardResult guard = resourceGovernor.checkResourceBudget(false);
            if (!guard.allowed()) {
                throw new IllegalStateException("Hệ thống tạm từ chối xử lý tác vụ do giới hạn tài nguyên: " + guard.reason());
            }

            if (!resourceGovernor.tryAcquireJobSlot()) {
                throw new IllegalStateException("Hệ thống đang đạt số tác vụ chạy song song tối đa. Vui lòng thử lại sau vài giây.");
            }
            acquired = true;

            // 1. Mark Job as PROCESSING (REQUIRES_NEW qua bean riêng)
            statusPersistenceService.markJobProcessing(jobRecordId);

            // 2. Attach throttled Progress Listener (avoid excessive DB writes)
            final int[] lastReportedPercent = { -1 };
            context.setProgressListener(percent -> {
                if (percent - lastReportedPercent[0] >= 5 || percent >= 99) {
                    lastReportedPercent[0] = percent;
                    statusPersistenceService.updateJobProgress(
                            jobRecordId, percent, context.getProcessedRecords(), context.getTotalRecords());
                }
            });

            // 3. Find and Execute Strategy (bọc @Transactional(rollbackFor = Throwable.class))
            JobStrategy strategy = strategyRegistry.getStrategy(context.getJobType())
                    .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy Strategy xử lý cho JobType: " + context.getJobType()));

            strategy.execute(context);

            long elapsed = System.currentTimeMillis() - startTime;
            statusPersistenceService.markJobCompleted(jobRecordId, context, elapsed);
            log.info("Job [{}] COMPLETED in {} ms! Success: {} / Total: {}",
                    context.getJobCode(), elapsed, context.getSuccessCount(), context.getTotalRecords());

        } catch (Throwable ex) {
            long elapsed = System.currentTimeMillis() - startTime;
            log.error("Job [{}] FAILED with error: {}. Strategy transaction rolled back!",
                    context.getJobCode(), ex.getMessage(), ex);
            statusPersistenceService.markJobFailed(jobRecordId, context, ex, elapsed);
        } finally {
            // Release uploaded file buffer promptly so GC can reclaim heap
            context.setFileBytes(null);
            if (acquired) {
                resourceGovernor.releaseJobSlot();
            }
        }
    }
}
