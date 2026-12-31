package com.streamhub.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PayCommissionRequest {
    private String hostId;
    private String hostName;
    private List<String> bookingIds; // specific bookings or empty for all
    private BigDecimal amount;
    private String paymentMethod; // VIETQR, BANK_TRANSFER, GATEWAY
    private String transactionNote;
}
