package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.ServiceItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ServiceItemRepository extends JpaRepository<ServiceItem, Long> {
    List<ServiceItem> findByCategory(String category);
    List<ServiceItem> findByAgentId(Long agentId);
    List<ServiceItem> findByPropertyId(Long propertyId);
    List<ServiceItem> findByPropertyIdOrPropertyIdIsNull(Long propertyId);
    List<ServiceItem> findByPropertyNameIgnoreCase(String propertyName);
}
