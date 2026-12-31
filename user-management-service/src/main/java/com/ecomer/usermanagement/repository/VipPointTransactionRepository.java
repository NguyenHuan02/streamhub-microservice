package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.VipPointTransaction;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface VipPointTransactionRepository extends JpaRepository<VipPointTransaction, Long> {
    List<VipPointTransaction> findTop30ByUserIdOrderByCreatedAtDesc(Long userId);
}
