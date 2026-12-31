package com.ecomer.jobservice.core;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

@Component
public class JobStrategyRegistry {

    private final Map<JobType, JobStrategy> strategyMap = new ConcurrentHashMap<>();

    public JobStrategyRegistry(List<JobStrategy> strategies) {
        if (strategies != null) {
            for (JobStrategy strategy : strategies) {
                strategyMap.put(strategy.getJobType(), strategy);
            }
        }
    }

    public Optional<JobStrategy> getStrategy(JobType jobType) {
        return Optional.ofNullable(strategyMap.get(jobType));
    }
}
