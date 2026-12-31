package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class NoShowAutoCancelStrategy extends AbstractAutomationSweepStrategy {

    @Override
    public JobType getJobType() {
        return JobType.BOOKING_NOSHOW_AUTO_CANCEL;
    }

    @Override
    protected String getInternalEndpointPath() {
        return "/internal/automation/sweep-noshow";
    }
}
