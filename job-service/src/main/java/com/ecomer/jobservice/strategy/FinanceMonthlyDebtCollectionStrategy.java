package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.enums.JobType;
import com.ecomer.jobservice.service.JobReportGeneratorService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Component
public class FinanceMonthlyDebtCollectionStrategy extends AbstractPaymentFinanceJobStrategy {

    @Autowired
    private JobReportGeneratorService reportGeneratorService;

    @Override
    public JobType getJobType() {
        return JobType.FINANCE_MONTHLY_DEBT_COLLECTION;
    }

    @Override
    protected String getEndpointPath() {
        return "/api/v1/finance/internal/debt-collection/run-monthly";
    }

    @Override
    protected String getDefaultSuccessMessage() {
        return "Auto-Job đã quét công nợ phí sàn cuối tháng (tự trừ ví Host / cảnh báo 2 ngày / khóa quá hạn).";
    }

    @Override
    protected void afterExecute(JobContext context, Map<String, Object> body, boolean manual) {
        int autoCollected = readInt(body, "autoCollectedCount", 0);
        int warned = readInt(body, "warnedCount", 0);
        int locked = readInt(body, "lockedCount", 0);
        int totalAffected = autoCollected + warned + locked;
        int detailsSize = body.get("details") instanceof List<?> list ? list.size() : totalAffected;
        int scanned = Math.max(detailsSize, totalAffected);

        long collectedAmt = 0L;
        Object rawAmt = body.get("autoCollectedAmount");
        if (rawAmt instanceof BigDecimal bd) collectedAmt = bd.longValue();
        else if (rawAmt instanceof Number n) collectedAmt = n.longValue();

        String summary = String.format(
                "Thu công nợ cuối tháng: Tự trừ Ví %d Host (%,dđ) · Cảnh báo hạn 2 ngày %d Host · Khóa quá hạn %d Host.",
                autoCollected, collectedAmt, warned, locked
        );

        String reportRelPath = reportGeneratorService.generateMonthlyDebtCollectionReport(context, body, manual);
        if (reportRelPath != null) {
            context.setReportRelativePath(reportRelPath);
        }

        context.setTotalRecords(scanned);
        context.setProcessedRecords(scanned);
        context.setSuccessCount(totalAffected);
        context.setFileName(summary);
    }
}
