package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class FinanceDailySettlementBatchStrategy extends AbstractPaymentFinanceJobStrategy {

    @Override
    public JobType getJobType() {
        return JobType.FINANCE_DAILY_SETTLEMENT_BATCH;
    }

    @Override
    protected String getEndpointPath() {
        return "/api/v1/finance/internal/settlements/run-daily";
    }

    @Override
    protected String getDefaultSuccessMessage() {
        return "Auto-Job đã gom đơn đối soát và lập phiếu quyết toán ngày (chờ phê duyệt giải ngân).";
    }
}
