package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("platform_system_settings")
public class PlatformSystemSettings {
    @Id
    private Long id;
    private Integer version;
    private BigDecimal defaultCommissionRate;
    private BigDecimal vatTaxRate;
    private String currency;
    private Boolean autoPayoutEnabled;
    private Integer payoutHoldDays;
    private String hostPayoutTime; // HH:mm e.g. "18:00"
    private BigDecimal noShowCancelHostPayoutPercent; // e.g. 40.00%
    private BigDecimal seniorApprovalThreshold; // e.g. 5,000,000 VND
    private Boolean requireSeniorApprovalForBankPayout; // true = CFO/Super Admin must approve bank payouts
    private Boolean autoApproveHotelRegistration;
    private BigDecimal maxVoucherDiscountRate;
    private String supportEmail;
    private String supportHotline;
    private Boolean vnpayEnabled;
    private Boolean momoEnabled;
    private Boolean zalopayEnabled;
    private Boolean stripeEnabled;
    private Integer freeCancelHours;
    private Integer penaltyPercent;
    private Integer statusFlag; // 1: ACTIVE, 2: INVALIDATED / HISTORICAL
    private LocalDateTime createdAt;
    private LocalDateTime invalidatedAt;
}
