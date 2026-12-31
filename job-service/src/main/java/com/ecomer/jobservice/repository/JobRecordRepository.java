package com.ecomer.jobservice.repository;

import com.ecomer.jobservice.entity.JobRecord;
import com.ecomer.jobservice.enums.JobType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface JobRecordRepository extends JpaRepository<JobRecord, Long> {
    Optional<JobRecord> findByJobCode(String jobCode);
    List<JobRecord> findTop100ByOrderByCreatedAtDesc();
    List<JobRecord> findTop50ByOrderByCreatedAtDesc();
    List<JobRecord> findTop30ByPropertyIdOrderByCreatedAtDesc(Long propertyId);
    List<JobRecord> findTop100ByAgentUsernameOrderByCreatedAtDesc(String agentUsername);
    List<JobRecord> findTop100ByPropertyIdOrderByCreatedAtDesc(Long propertyId);
    List<JobRecord> findByAgentUsernameOrderByCreatedAtDesc(String agentUsername);
    List<JobRecord> findByPropertyIdOrderByCreatedAtDesc(Long propertyId);
    List<JobRecord> findByPropertyIdAndJobTypeOrderByCreatedAtDesc(Long propertyId, JobType jobType);
    long deleteByCreatedAtBefore(LocalDateTime cutoff);
}
