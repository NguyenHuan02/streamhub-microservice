package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class UnpaidBookingExpireStrategy extends AbstractAutomationSweepStrategy {

    @Override
    public JobType getJobType() {
        return JobType.BOOKING_UNPAID_EXPIRE;
    }

    @Override
    protected String getInternalEndpointPath() {
        return "/internal/automation/sweep-unpaid";
    }
}
