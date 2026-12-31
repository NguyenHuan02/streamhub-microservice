package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.LedgerTransaction;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LedgerTransactionRepository extends JpaRepository<LedgerTransaction, Long> {
    List<LedgerTransaction> findByType(String type);
    List<LedgerTransaction> findByCategory(String category);
    List<LedgerTransaction> findByPropertyId(Long propertyId);
    List<LedgerTransaction> findByAgentId(Long agentId);
}
