package com.ecomer.ai.repository;

import com.ecomer.ai.entity.AiEngineConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AiEngineConfigRepository extends JpaRepository<AiEngineConfig, Long> {
}
