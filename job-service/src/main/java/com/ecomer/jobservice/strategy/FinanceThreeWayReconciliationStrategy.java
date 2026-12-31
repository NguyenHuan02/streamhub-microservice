package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class FinanceThreeWayReconciliationStrategy extends AbstractPaymentFinanceJobStrategy {

    @Override
    public JobType getJobType() {
        return JobType.FINANCE_THREE_WAY_RECONCILIATION;
    }

    @Override
    protected String getEndpointPath() {
        return "/api/v1/finance/internal/reconciliations/run";
    }

    @Override
    protected String getDefaultSuccessMessage() {
        return "Auto-Job đối soát 3 chiều (Sổ cái ↔ Cổng Thanh toán ↔ Quyết toán) hoàn tất.";
    }
}
