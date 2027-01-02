package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Invoice;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface InvoiceRepository extends JpaRepository<Invoice, Long> {
    List<Invoice> findByBookingId(Long bookingId);
    List<Invoice> findByRoomId(Long roomId);
    List<Invoice> findByStatus(String status);
    List<Invoice> findByBillingMonth(String billingMonth);
    List<Invoice> findByPropertyId(Long propertyId);
    List<Invoice> findByAgentId(Long agentId);
}
