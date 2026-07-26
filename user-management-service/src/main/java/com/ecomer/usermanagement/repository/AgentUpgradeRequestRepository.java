package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.AgentUpgradeRequest;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AgentUpgradeRequestRepository extends JpaRepository<AgentUpgradeRequest, Long> {
    List<AgentUpgradeRequest> findAllByOrderByCreatedAtDesc();
    Optional<AgentUpgradeRequest> findTopByUserIdOrderByCreatedAtDesc(Long userId);
    Optional<AgentUpgradeRequest> findTopByUsernameOrderByCreatedAtDesc(String username);
}
