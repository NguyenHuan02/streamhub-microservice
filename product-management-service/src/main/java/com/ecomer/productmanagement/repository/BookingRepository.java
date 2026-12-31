package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Booking;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface BookingRepository extends JpaRepository<Booking, Long> {
    List<Booking> findByRoomId(Long roomId);
    List<Booking> findByCustomerId(Long customerId);
    List<Booking> findByStatus(String status);
    List<Booking> findByStatusIn(Collection<String> statuses);
    List<Booking> findByPropertyId(Long propertyId);
    List<Booking> findByAgentId(Long agentId);
    List<Booking> findByCreatedByUserIgnoreCaseOrderByIdDesc(String createdByUser);
    List<Booking> findByCustomerPhoneOrderByIdDesc(String customerPhone);
}
