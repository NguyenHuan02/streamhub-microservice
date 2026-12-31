package com.streamhub.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class HostReceivableDTO {
    private Long ledgerId;
    private String transactionId;
    private String bookingId;
    private String hostId;
    private String hostName;
    private String hotelName;
    private String paymentMethod; // CASH, ONLINE
    private BigDecimal bookingAmount;
    private BigDecimal commissionRate;
    private BigDecimal commissionAmount;
    private BigDecimal vatRate;
    private BigDecimal vatAmount;
    private BigDecimal totalAmountDue; // commission + vat
    private String status; // PENDING, OVERDUE, SETTLED
    private Integer daysOverdue;
    private LocalDateTime bookingDate;
    private LocalDateTime dueDate;
    private String description;
}
