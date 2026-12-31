package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.DestinationProfile;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface DestinationProfileRepository extends JpaRepository<DestinationProfile, Long> {
    Optional<DestinationProfile> findByCityKey(String cityKey);
    Optional<DestinationProfile> findByCityNameIgnoreCase(String cityName);
    List<DestinationProfile> findAllByOrderByCityNameAsc();
}
