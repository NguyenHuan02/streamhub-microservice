package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.RoomAuditLog;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Append-only repository for RoomAuditLog. Never expose update or delete operations.
 */
@Repository
public interface RoomAuditLogRepository extends JpaRepository<RoomAuditLog, Long> {
    List<RoomAuditLog> findByPropertyIdOrderByCreatedAtDesc(Long propertyId, Pageable pageable);
    List<RoomAuditLog> findByPropertyIdAndActorTypeOrderByCreatedAtDesc(Long propertyId, String actorType, Pageable pageable);
    List<RoomAuditLog> findByRoomIdOrderByCreatedAtDesc(Long roomId, Pageable pageable);
    List<RoomAuditLog> findAllByOrderByCreatedAtDesc(Pageable pageable);
}
