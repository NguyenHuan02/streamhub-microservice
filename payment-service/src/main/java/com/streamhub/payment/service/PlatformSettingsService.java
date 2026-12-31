package com.streamhub.payment.service;

import com.streamhub.payment.dto.PlatformSettingsDTO;
import com.streamhub.payment.model.PlatformSystemSettings;
import com.streamhub.payment.repository.PlatformSystemSettingsRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Objects;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(rollbackFor = Throwable.class)
public class PlatformSettingsService {

    private final PlatformSystemSettingsRepository settingsRepository;

    public Mono<PlatformSettingsDTO> getActiveSettingsDTO() {
        return getActiveSettingsEntity()
                .map(entity -> PlatformSettingsDTO.fromEntity(entity, false));
    }

    public Mono<PlatformSystemSettings> getActiveSettingsEntity() {
        return settingsRepository.findFirstByStatusFlagOrderByVersionDesc(1)
                .switchIfEmpty(Mono.defer(() -> {
                    log.info("No active platform settings found in database. Initializing version 1 default settings.");
                    PlatformSystemSettings initial = PlatformSystemSettings.builder()
                            .version(1)
                            .defaultCommissionRate(BigDecimal.valueOf(10.00))
                            .vatTaxRate(BigDecimal.valueOf(8.00))
                            .currency("VND")
                            .autoPayoutEnabled(true)
                            .payoutHoldDays(3)
                            .hostPayoutTime("18:00")
                            .noShowCancelHostPayoutPercent(BigDecimal.valueOf(40.00))
                            .seniorApprovalThreshold(BigDecimal.valueOf(5000000.00))
                            .requireSeniorApprovalForBankPayout(true)
                            .autoApproveHotelRegistration(false)
                            .maxVoucherDiscountRate(BigDecimal.valueOf(40.00))
                            .supportEmail("support@smartstay.vn")
                            .supportHotline("1900 8899")
                            .vnpayEnabled(true)
                            .momoEnabled(true)
                            .zalopayEnabled(true)
                            .stripeEnabled(true)
                            .freeCancelHours(48)
                            .penaltyPercent(100)
                            .statusFlag(1)
                            .createdAt(LocalDateTime.now())
                            .build();
                    return settingsRepository.save(initial);
                }));
    }

    public Mono<PlatformSettingsDTO> updateSettings(PlatformSettingsDTO incoming) {
        return getActiveSettingsEntity().flatMap(current -> {
            boolean hasChanged = checkDifferences(current, incoming);

            if (!hasChanged) {
                log.info("Platform settings unchanged. No database write required.");
                return Mono.just(PlatformSettingsDTO.fromEntity(current, false));
            }

            log.info("Differences detected in platform settings. Invalidating old version (v{}) with status_flag=2 and inserting new active version (v{}).",
                    current.getVersion(), current.getVersion() + 1);

            // 1. Invalidate old record
            current.setStatusFlag(2); // 2 = INVALIDATED
            current.setInvalidatedAt(LocalDateTime.now());

            // 2. Prepare new active record (defaultCommissionRate & vatTaxRate are protected
            //    and managed exclusively via Finance Portal -> Commission & Tax Rules)
            PlatformSystemSettings newVersion = PlatformSystemSettings.builder()
                    .version(current.getVersion() + 1)
                    .defaultCommissionRate(current.getDefaultCommissionRate())
                    .vatTaxRate(current.getVatTaxRate())
                    .currency(incoming.getCurrency() != null ? incoming.getCurrency() : current.getCurrency())
                    .autoPayoutEnabled(incoming.getAutoPayoutEnabled() != null ? incoming.getAutoPayoutEnabled() : current.getAutoPayoutEnabled())
                    .payoutHoldDays(incoming.getPayoutHoldDays() != null ? incoming.getPayoutHoldDays() : current.getPayoutHoldDays())
                    .hostPayoutTime(incoming.getHostPayoutTime() != null && !incoming.getHostPayoutTime().isBlank() ? incoming.getHostPayoutTime().trim() : (current.getHostPayoutTime() != null ? current.getHostPayoutTime() : "18:00"))
                    .noShowCancelHostPayoutPercent(incoming.getNoShowCancelHostPayoutPercent() != null ? incoming.getNoShowCancelHostPayoutPercent() : (current.getNoShowCancelHostPayoutPercent() != null ? current.getNoShowCancelHostPayoutPercent() : BigDecimal.valueOf(40.00)))
                    .seniorApprovalThreshold(incoming.getSeniorApprovalThreshold() != null ? incoming.getSeniorApprovalThreshold() : (current.getSeniorApprovalThreshold() != null ? current.getSeniorApprovalThreshold() : BigDecimal.valueOf(5000000.00)))
                    .requireSeniorApprovalForBankPayout(incoming.getRequireSeniorApprovalForBankPayout() != null ? incoming.getRequireSeniorApprovalForBankPayout() : (current.getRequireSeniorApprovalForBankPayout() != null ? current.getRequireSeniorApprovalForBankPayout() : Boolean.TRUE))
                    .autoApproveHotelRegistration(incoming.getAutoApproveHotelRegistration() != null ? incoming.getAutoApproveHotelRegistration() : current.getAutoApproveHotelRegistration())
                    .maxVoucherDiscountRate(incoming.getMaxVoucherDiscountRate() != null ? incoming.getMaxVoucherDiscountRate() : current.getMaxVoucherDiscountRate())
                    .supportEmail(incoming.getSupportEmail() != null ? incoming.getSupportEmail() : current.getSupportEmail())
                    .supportHotline(incoming.getSupportHotline() != null ? incoming.getSupportHotline() : current.getSupportHotline())
                    .vnpayEnabled(incoming.getPaymentGateways() != null && incoming.getPaymentGateways().getVnpay() != null ? incoming.getPaymentGateways().getVnpay() : current.getVnpayEnabled())
                    .momoEnabled(incoming.getPaymentGateways() != null && incoming.getPaymentGateways().getMomo() != null ? incoming.getPaymentGateways().getMomo() : current.getMomoEnabled())
                    .zalopayEnabled(incoming.getPaymentGateways() != null && incoming.getPaymentGateways().getZalopay() != null ? incoming.getPaymentGateways().getZalopay() : current.getZalopayEnabled())
                    .stripeEnabled(incoming.getPaymentGateways() != null && incoming.getPaymentGateways().getStripe() != null ? incoming.getPaymentGateways().getStripe() : current.getStripeEnabled())
                    .freeCancelHours(incoming.getCancellationPolicy() != null && incoming.getCancellationPolicy().getFreeCancelHoursBeforeCheckin() != null ? incoming.getCancellationPolicy().getFreeCancelHoursBeforeCheckin() : current.getFreeCancelHours())
                    .penaltyPercent(incoming.getCancellationPolicy() != null && incoming.getCancellationPolicy().getPenaltyPercentAfterDeadline() != null ? incoming.getCancellationPolicy().getPenaltyPercentAfterDeadline() : current.getPenaltyPercent())
                    .statusFlag(1) // 1 = ACTIVE
                    .createdAt(LocalDateTime.now())
                    .build();

            return settingsRepository.save(current)
                    .then(settingsRepository.save(newVersion))
                    .map(saved -> PlatformSettingsDTO.fromEntity(saved, true));
        });
    }

    @Transactional(readOnly = true)
    public Flux<PlatformSettingsDTO> getSettingsHistory() {
        return settingsRepository.findAllByOrderByVersionDesc()
                .map(e -> PlatformSettingsDTO.fromEntity(e, false));
    }

    private boolean checkDifferences(PlatformSystemSettings current, PlatformSettingsDTO incoming) {
        // defaultCommissionRate & vatTaxRate are protected and managed exclusively in Finance Rules
        if (incoming.getCurrency() != null && !Objects.equals(current.getCurrency(), incoming.getCurrency())) return true;
        if (incoming.getAutoPayoutEnabled() != null && !Objects.equals(current.getAutoPayoutEnabled(), incoming.getAutoPayoutEnabled())) return true;
        if (incoming.getPayoutHoldDays() != null && !Objects.equals(current.getPayoutHoldDays(), incoming.getPayoutHoldDays())) return true;
        if (incoming.getHostPayoutTime() != null && !Objects.equals(current.getHostPayoutTime() != null ? current.getHostPayoutTime() : "18:00", incoming.getHostPayoutTime().trim())) return true;
        if (incoming.getNoShowCancelHostPayoutPercent() != null && (current.getNoShowCancelHostPayoutPercent() == null || current.getNoShowCancelHostPayoutPercent().compareTo(incoming.getNoShowCancelHostPayoutPercent()) != 0)) return true;
        if (incoming.getSeniorApprovalThreshold() != null && (current.getSeniorApprovalThreshold() == null || current.getSeniorApprovalThreshold().compareTo(incoming.getSeniorApprovalThreshold()) != 0)) return true;
        if (incoming.getRequireSeniorApprovalForBankPayout() != null && !Objects.equals(current.getRequireSeniorApprovalForBankPayout() != null ? current.getRequireSeniorApprovalForBankPayout() : Boolean.TRUE, incoming.getRequireSeniorApprovalForBankPayout())) return true;
        if (incoming.getAutoApproveHotelRegistration() != null && !Objects.equals(current.getAutoApproveHotelRegistration(), incoming.getAutoApproveHotelRegistration())) return true;
        if (incoming.getMaxVoucherDiscountRate() != null && current.getMaxVoucherDiscountRate().compareTo(incoming.getMaxVoucherDiscountRate()) != 0) return true;
        if (incoming.getSupportEmail() != null && !Objects.equals(current.getSupportEmail(), incoming.getSupportEmail())) return true;
        if (incoming.getSupportHotline() != null && !Objects.equals(current.getSupportHotline(), incoming.getSupportHotline())) return true;

        if (incoming.getPaymentGateways() != null) {
            if (incoming.getPaymentGateways().getVnpay() != null && !Objects.equals(current.getVnpayEnabled(), incoming.getPaymentGateways().getVnpay())) return true;
            if (incoming.getPaymentGateways().getMomo() != null && !Objects.equals(current.getMomoEnabled(), incoming.getPaymentGateways().getMomo())) return true;
            if (incoming.getPaymentGateways().getZalopay() != null && !Objects.equals(current.getZalopayEnabled(), incoming.getPaymentGateways().getZalopay())) return true;
            if (incoming.getPaymentGateways().getStripe() != null && !Objects.equals(current.getStripeEnabled(), incoming.getPaymentGateways().getStripe())) return true;
        }

        if (incoming.getCancellationPolicy() != null) {
            if (incoming.getCancellationPolicy().getFreeCancelHoursBeforeCheckin() != null && !Objects.equals(current.getFreeCancelHours(), incoming.getCancellationPolicy().getFreeCancelHoursBeforeCheckin())) return true;
            if (incoming.getCancellationPolicy().getPenaltyPercentAfterDeadline() != null && !Objects.equals(current.getPenaltyPercent(), incoming.getCancellationPolicy().getPenaltyPercentAfterDeadline())) return true;
        }

        return false;
    }

    /**
     * Two-way reverse sync: when Admin updates a global default CommissionRule or active VAT TaxRule
     * in Finance Portal (/admin/finance), persist a new versioned PlatformSystemSettings record so
     * /admin/settings, Agent Portal, and storefront /public/tax-policy stay 100% consistent.
     * Intentionally does NOT call syncRulesWithNewSettings() to prevent recursion.
     */
    public Mono<Void> syncRatesFromFinanceRules(BigDecimal newCommissionRate, BigDecimal newVatTaxRate) {
        return getActiveSettingsEntity().flatMap(current -> {
            boolean commChanged = newCommissionRate != null
                    && (current.getDefaultCommissionRate() == null
                    || current.getDefaultCommissionRate().compareTo(newCommissionRate) != 0);
            boolean vatChanged = newVatTaxRate != null
                    && (current.getVatTaxRate() == null
                    || current.getVatTaxRate().compareTo(newVatTaxRate) != 0);

            if (!commChanged && !vatChanged) {
                return Mono.empty();
            }

            log.info("Two-way sync from Finance Rules -> PlatformSystemSettings v{} (commission: {} -> {}, vat: {} -> {})",
                    current.getVersion() + 1,
                    current.getDefaultCommissionRate(), commChanged ? newCommissionRate : current.getDefaultCommissionRate(),
                    current.getVatTaxRate(), vatChanged ? newVatTaxRate : current.getVatTaxRate());

            current.setStatusFlag(2);
            current.setInvalidatedAt(LocalDateTime.now());

            PlatformSystemSettings nextVersion = PlatformSystemSettings.builder()
                    .version(current.getVersion() + 1)
                    .defaultCommissionRate(commChanged ? newCommissionRate : current.getDefaultCommissionRate())
                    .vatTaxRate(vatChanged ? newVatTaxRate : current.getVatTaxRate())
                    .currency(current.getCurrency())
                    .autoPayoutEnabled(current.getAutoPayoutEnabled())
                    .payoutHoldDays(current.getPayoutHoldDays())
                    .hostPayoutTime(current.getHostPayoutTime() != null ? current.getHostPayoutTime() : "18:00")
                    .noShowCancelHostPayoutPercent(current.getNoShowCancelHostPayoutPercent() != null ? current.getNoShowCancelHostPayoutPercent() : BigDecimal.valueOf(40.00))
                    .seniorApprovalThreshold(current.getSeniorApprovalThreshold() != null ? current.getSeniorApprovalThreshold() : BigDecimal.valueOf(5000000.00))
                    .requireSeniorApprovalForBankPayout(current.getRequireSeniorApprovalForBankPayout() != null ? current.getRequireSeniorApprovalForBankPayout() : Boolean.TRUE)
                    .autoApproveHotelRegistration(current.getAutoApproveHotelRegistration())
                    .maxVoucherDiscountRate(current.getMaxVoucherDiscountRate())
                    .supportEmail(current.getSupportEmail())
                    .supportHotline(current.getSupportHotline())
                    .vnpayEnabled(current.getVnpayEnabled())
                    .momoEnabled(current.getMomoEnabled())
                    .zalopayEnabled(current.getZalopayEnabled())
                    .stripeEnabled(current.getStripeEnabled())
                    .freeCancelHours(current.getFreeCancelHours())
                    .penaltyPercent(current.getPenaltyPercent())
                    .statusFlag(1)
                    .createdAt(LocalDateTime.now())
                    .build();

            return settingsRepository.save(current)
                    .then(settingsRepository.save(nextVersion))
                    .then();
        });
    }
}
