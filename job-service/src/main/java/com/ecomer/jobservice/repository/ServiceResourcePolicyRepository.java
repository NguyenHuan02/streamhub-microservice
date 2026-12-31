package com.ecomer.jobservice.repository;

import com.ecomer.jobservice.entity.ServiceResourcePolicy;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ServiceResourcePolicyRepository extends JpaRepository<ServiceResourcePolicy, String> {
    List<ServiceResourcePolicy> findAllByOrderBySortOrderAsc();
}
