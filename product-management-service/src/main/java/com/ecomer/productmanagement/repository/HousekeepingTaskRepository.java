package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.HousekeepingTask;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface HousekeepingTaskRepository extends JpaRepository<HousekeepingTask, Long> {
    List<HousekeepingTask> findByPropertyIdOrderByIdDesc(Long propertyId);
    List<HousekeepingTask> findByAgentIdOrderByIdDesc(Long agentId);
    List<HousekeepingTask> findAllByOrderByIdDesc();
    List<HousekeepingTask> findByPropertyIdAndRoomNumberAndStatusNot(Long propertyId, String roomNumber, String status);
}
