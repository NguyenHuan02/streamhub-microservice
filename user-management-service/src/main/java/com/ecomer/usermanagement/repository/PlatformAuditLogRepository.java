package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.PlatformAuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PlatformAuditLogRepository extends JpaRepository<PlatformAuditLog, Long> {
    List<PlatformAuditLog> findTop200ByOrderByCreatedAtDesc();
    List<PlatformAuditLog> findTop1000ByOrderByCreatedAtDesc();
}
