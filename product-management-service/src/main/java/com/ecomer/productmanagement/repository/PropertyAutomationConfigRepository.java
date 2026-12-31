package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.PropertyAutomationConfig;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface PropertyAutomationConfigRepository extends JpaRepository<PropertyAutomationConfig, Long> {
    Optional<PropertyAutomationConfig> findByPropertyId(Long propertyId);
    List<PropertyAutomationConfig> findByAutoCancelNoShowEnabledTrue();
    List<PropertyAutomationConfig> findByAutoCheckoutEnabledTrue();
    List<PropertyAutomationConfig> findByAutoCancelUnpaidEnabledTrue();
}
