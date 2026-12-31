package com.ecomer.jobservice.repository;

import com.ecomer.jobservice.entity.ResourceAuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface ResourceAuditLogRepository extends JpaRepository<ResourceAuditLog, Long> {
    List<ResourceAuditLog> findTop100ByOrderByCreatedAtDesc();
    long deleteByCreatedAtBefore(LocalDateTime cutoff);
}
