package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.VipPassOrder;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface VipPassOrderRepository extends JpaRepository<VipPassOrder, Long> {
    List<VipPassOrder> findByUserIdOrderByCreatedAtDesc(Long userId);
    List<VipPassOrder> findByUserIdAndStatusIn(Long userId, Collection<String> statuses);
    Optional<VipPassOrder> findByIdAndUserId(Long id, Long userId);
    List<VipPassOrder> findAllByOrderByCreatedAtDesc();
    List<VipPassOrder> findByStatusOrderByCreatedAtDesc(String status);
    long countByStatusIn(Collection<String> statuses);
}
