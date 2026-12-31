package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.PromotionVoucher;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface PromotionVoucherRepository extends JpaRepository<PromotionVoucher, Long> {
    Optional<PromotionVoucher> findByCode(String code);
    java.util.List<PromotionVoucher> findByStatusIgnoreCase(String status);
    java.util.List<PromotionVoucher> findByPropertyId(Long propertyId);
    java.util.List<PromotionVoucher> findByAgentId(Long agentId);
}
