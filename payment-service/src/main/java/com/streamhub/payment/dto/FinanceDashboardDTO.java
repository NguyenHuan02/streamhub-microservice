package com.streamhub.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FinanceDashboardDTO {
    private BigDecimal totalGmv;
    private BigDecimal platformRevenue;
    private BigDecimal totalCommission;
    private BigDecimal totalCommissionVat;
    private BigDecimal hostPayable;
    private BigDecimal hostReceivable;
    private BigDecimal collectedAmount;
    private BigDecimal outstandingAmount;
    private BigDecimal refundAmount;
    private Long totalTransactions;
    private Long settledSettlementsCount;
    private Long pendingSettlementsCount;
    private List<Map<String, Object>> recentTransactions;
}
