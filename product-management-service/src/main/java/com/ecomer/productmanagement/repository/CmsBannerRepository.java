package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.CmsBanner;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CmsBannerRepository extends JpaRepository<CmsBanner, Long> {
    List<CmsBanner> findAllByOrderByDisplayOrderAscIdDesc();
    List<CmsBanner> findByIsActiveTrueOrderByDisplayOrderAscIdDesc();
    List<CmsBanner> findByIsActiveTrueAndPlacementOrderByDisplayOrderAscIdDesc(String placement);
}
