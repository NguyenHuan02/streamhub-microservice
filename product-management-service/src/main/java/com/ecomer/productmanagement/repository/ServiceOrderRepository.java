package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.ServiceOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ServiceOrderRepository extends JpaRepository<ServiceOrder, Long> {
    List<ServiceOrder> findByRoomNumber(String roomNumber);
    List<ServiceOrder> findByStatus(String status);
    List<ServiceOrder> findByPropertyId(Long propertyId);
    List<ServiceOrder> findByAgentId(Long agentId);
}
