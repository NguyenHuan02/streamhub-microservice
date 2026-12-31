package com.ecomer.jobservice.repository;

import com.ecomer.jobservice.entity.JobServiceRuntimeConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface JobServiceRuntimeConfigRepository extends JpaRepository<JobServiceRuntimeConfig, Long> {
}
