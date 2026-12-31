package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Customer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface CustomerRepository extends JpaRepository<Customer, Long> {
    Optional<Customer> findByIdentityCard(String identityCard);
    Optional<Customer> findByPhone(String phone);
    java.util.List<Customer> findByPropertyId(Long propertyId);
    java.util.List<Customer> findByAgentId(Long agentId);
}
