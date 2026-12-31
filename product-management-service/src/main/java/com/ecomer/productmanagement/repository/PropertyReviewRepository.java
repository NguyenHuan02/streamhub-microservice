package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.PropertyReview;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface PropertyReviewRepository extends JpaRepository<PropertyReview, Long> {
    List<PropertyReview> findAllByOrderByCreatedAtDesc();
    List<PropertyReview> findByPropertyIdOrderByCreatedAtDesc(Long propertyId);
    List<PropertyReview> findByPropertyIdAndStatusOrderByCreatedAtDesc(Long propertyId, String status);
    List<PropertyReview> findByStatusOrderByCreatedAtDesc(String status);
    List<PropertyReview> findByUsernameIgnoreCaseOrderByCreatedAtDesc(String username);
    Optional<PropertyReview> findByBookingId(Long bookingId);
}
