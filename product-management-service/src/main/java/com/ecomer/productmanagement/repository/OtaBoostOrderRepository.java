package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.OtaBoostOrder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface OtaBoostOrderRepository extends JpaRepository<OtaBoostOrder, Long> {
    List<OtaBoostOrder> findByListingIdOrderByCreatedAtDesc(Long listingId);
    List<OtaBoostOrder> findByPropertyIdOrderByCreatedAtDesc(Long propertyId);
}
