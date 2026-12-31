package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class CheckoutExpiredStrategy extends AbstractAutomationSweepStrategy {

    @Override
    public JobType getJobType() {
        return JobType.BOOKING_CHECKOUT_EXPIRED;
    }

    @Override
    protected String getInternalEndpointPath() {
        return "/internal/automation/sweep-checkout";
    }
}
