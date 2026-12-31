package com.streamhub.payment.dto;

import com.streamhub.payment.model.PlatformSystemSettings;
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
public class PlatformSettingsDTO {
    private Long id;
    private Integer version;
    private BigDecimal defaultCommissionRate;
    private BigDecimal vatTaxRate;
    private String currency;
    private Boolean autoPayoutEnabled;
    private Integer payoutHoldDays;
    private String hostPayoutTime;
    private BigDecimal noShowCancelHostPayoutPercent;
    private BigDecimal seniorApprovalThreshold;
    private Boolean requireSeniorApprovalForBankPayout;
    private Boolean autoApproveHotelRegistration;
    private BigDecimal maxVoucherDiscountRate;
    private String supportEmail;
    private String supportHotline;
    private PaymentGatewaysDTO paymentGateways;
    private CancellationPolicyDTO cancellationPolicy;
    private Integer statusFlag;
    private LocalDateTime createdAt;
    private LocalDateTime invalidatedAt;
    private Boolean isUpdated; // Flag to tell client if an actual DB update was performed

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PaymentGatewaysDTO {
        private Boolean vnpay;
        private Boolean momo;
        private Boolean zalopay;
        private Boolean stripe;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class CancellationPolicyDTO {
        private Integer freeCancelHoursBeforeCheckin;
        private Integer penaltyPercentAfterDeadline;
    }

    public static PlatformSettingsDTO fromEntity(PlatformSystemSettings entity, boolean isUpdated) {
        if (entity == null) return null;
        return PlatformSettingsDTO.builder()
                .id(entity.getId())
                .version(entity.getVersion())
                .defaultCommissionRate(entity.getDefaultCommissionRate())
                .vatTaxRate(entity.getVatTaxRate())
                .currency(entity.getCurrency())
                .autoPayoutEnabled(entity.getAutoPayoutEnabled())
                .payoutHoldDays(entity.getPayoutHoldDays())
                .hostPayoutTime(entity.getHostPayoutTime() != null && !entity.getHostPayoutTime().isBlank() ? entity.getHostPayoutTime() : "18:00")
                .noShowCancelHostPayoutPercent(entity.getNoShowCancelHostPayoutPercent() != null ? entity.getNoShowCancelHostPayoutPercent() : BigDecimal.valueOf(40.00))
                .seniorApprovalThreshold(entity.getSeniorApprovalThreshold() != null ? entity.getSeniorApprovalThreshold() : BigDecimal.valueOf(5000000.00))
                .requireSeniorApprovalForBankPayout(entity.getRequireSeniorApprovalForBankPayout() != null ? entity.getRequireSeniorApprovalForBankPayout() : Boolean.TRUE)
                .autoApproveHotelRegistration(entity.getAutoApproveHotelRegistration())
                .maxVoucherDiscountRate(entity.getMaxVoucherDiscountRate())
                .supportEmail(entity.getSupportEmail())
                .supportHotline(entity.getSupportHotline())
                .paymentGateways(PaymentGatewaysDTO.builder()
                        .vnpay(Boolean.TRUE.equals(entity.getVnpayEnabled()))
                        .momo(Boolean.TRUE.equals(entity.getMomoEnabled()))
                        .zalopay(Boolean.TRUE.equals(entity.getZalopayEnabled()))
                        .stripe(Boolean.TRUE.equals(entity.getStripeEnabled()))
                        .build())
                .cancellationPolicy(CancellationPolicyDTO.builder()
                        .freeCancelHoursBeforeCheckin(entity.getFreeCancelHours() != null ? entity.getFreeCancelHours() : 48)
                        .penaltyPercentAfterDeadline(entity.getPenaltyPercent() != null ? entity.getPenaltyPercent() : 100)
                        .build())
                .statusFlag(entity.getStatusFlag())
                .createdAt(entity.getCreatedAt())
                .invalidatedAt(entity.getInvalidatedAt())
                .isUpdated(isUpdated)
                .build();
    }
}
