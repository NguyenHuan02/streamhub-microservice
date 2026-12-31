package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.MarketplaceListing;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface MarketplaceListingRepository extends JpaRepository<MarketplaceListing, Long> {
    List<MarketplaceListing> findByIsListedOnline(Boolean isListedOnline);
    Optional<MarketplaceListing> findByRoomTypeId(Long roomTypeId);
    List<MarketplaceListing> findByPropertyId(Long propertyId);
    List<MarketplaceListing> findByPropertyIdAndIsListedOnline(Long propertyId, Boolean isListedOnline);
}
