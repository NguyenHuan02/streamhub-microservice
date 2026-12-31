package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.MaintenanceTicket;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MaintenanceTicketRepository extends JpaRepository<MaintenanceTicket, Long> {
    List<MaintenanceTicket> findByRoomNumber(String roomNumber);
    List<MaintenanceTicket> findByStatus(String status);
    List<MaintenanceTicket> findByPropertyId(Long propertyId);
    List<MaintenanceTicket> findByAgentId(Long agentId);
}
