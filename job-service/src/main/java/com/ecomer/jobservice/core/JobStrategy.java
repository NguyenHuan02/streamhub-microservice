package com.ecomer.jobservice.core;

import com.ecomer.jobservice.enums.JobType;

public interface JobStrategy {
    JobType getJobType();
    void execute(JobContext context) throws Exception;
    byte[] generateSampleTemplate() throws Exception;
}
