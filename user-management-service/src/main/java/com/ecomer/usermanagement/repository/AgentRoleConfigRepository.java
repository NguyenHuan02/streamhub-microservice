package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.AgentRoleConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AgentRoleConfigRepository extends JpaRepository<AgentRoleConfig, Long> {
    List<AgentRoleConfig> findByAgentUsernameOrderByCreatedAtAsc(String agentUsername);
    Optional<AgentRoleConfig> findByAgentUsernameAndRoleCode(String agentUsername, String roleCode);
    void deleteByAgentUsernameAndRoleCode(String agentUsername, String roleCode);
}
