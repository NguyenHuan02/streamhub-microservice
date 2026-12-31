package com.ecomer.location.repository;

import com.ecomer.location.entity.LocationSyncLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LocationSyncLogRepository extends JpaRepository<LocationSyncLog, Long> {
    Optional<LocationSyncLog> findTopByOrderBySyncedAtDesc();
    List<LocationSyncLog> findTop20ByOrderBySyncedAtDesc();
}
