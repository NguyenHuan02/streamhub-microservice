package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class VoucherExpireSweepStrategy extends AbstractAutomationSweepStrategy {

    @Override
    public JobType getJobType() {
        return JobType.VOUCHER_EXPIRE_SWEEP;
    }

    @Override
    protected String getInternalEndpointPath() {
        return "/internal/automation/sweep-vouchers";
    }
}
