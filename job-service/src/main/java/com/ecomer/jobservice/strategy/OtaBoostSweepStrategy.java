package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class OtaBoostSweepStrategy extends AbstractAutomationSweepStrategy {

    @Override
    public JobType getJobType() {
        return JobType.OTA_BOOST_SWEEP;
    }

    @Override
    protected String getInternalEndpointPath() {
        return "/internal/automation/sweep-ota-boosts";
    }
}
