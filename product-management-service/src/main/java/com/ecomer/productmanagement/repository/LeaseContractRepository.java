package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.LeaseContract;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LeaseContractRepository extends JpaRepository<LeaseContract, Long> {
    Optional<LeaseContract> findByContractCode(String contractCode);
    List<LeaseContract> findByRoomNumber(String roomNumber);
    List<LeaseContract> findByStatus(String status);
    List<LeaseContract> findByPropertyId(Long propertyId);
    List<LeaseContract> findByAgentId(Long agentId);
}
