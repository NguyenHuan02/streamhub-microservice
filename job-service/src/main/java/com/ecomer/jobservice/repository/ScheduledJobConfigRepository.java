package com.ecomer.jobservice.repository;

import com.ecomer.jobservice.entity.ScheduledJobConfig;
import com.ecomer.jobservice.enums.JobType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ScheduledJobConfigRepository extends JpaRepository<ScheduledJobConfig, Long> {
    Optional<ScheduledJobConfig> findByJobType(JobType jobType);
    List<ScheduledJobConfig> findAllByOrderByIdAsc();
}
