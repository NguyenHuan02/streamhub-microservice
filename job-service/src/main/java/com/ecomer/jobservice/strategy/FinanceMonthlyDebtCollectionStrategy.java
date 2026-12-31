package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class FinanceMonthlyDebtCollectionStrategy extends AbstractPaymentFinanceJobStrategy {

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
}
