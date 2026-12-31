package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.DynamicPriceRule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface DynamicPriceRuleRepository extends JpaRepository<DynamicPriceRule, Long> {
    Optional<DynamicPriceRule> findByRoomType(String roomType);
    Optional<DynamicPriceRule> findByPropertyIdAndRoomType(Long propertyId, String roomType);
    java.util.List<DynamicPriceRule> findByPropertyId(Long propertyId);
    java.util.List<DynamicPriceRule> findByAgentId(Long agentId);
}
