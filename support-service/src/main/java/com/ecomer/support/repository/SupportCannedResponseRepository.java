package com.ecomer.support.repository;

import com.ecomer.support.entity.SupportCannedResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface SupportCannedResponseRepository extends JpaRepository<SupportCannedResponse, Long> {
    Optional<SupportCannedResponse> findByCode(String code);
    List<SupportCannedResponse> findAllByOrderByUsageCountDescIdAsc();
}
