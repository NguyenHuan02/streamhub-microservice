package com.streamhub.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CommissionCalculationDTO {
    private String bookingId;
    private String hostId;
    private String hotelId;
    private BigDecimal roomAmount;
    private BigDecimal discountAmount;
    private BigDecimal eligibleBaseAmount;
    private BigDecimal commissionRatePercent;
    private BigDecimal commissionAmount;
    private BigDecimal taxRatePercent;
    private BigDecimal taxAmount;
    private BigDecimal totalHostOwesOrSettlement;
    private String paymentMethod; // CASH or ONLINE
}
