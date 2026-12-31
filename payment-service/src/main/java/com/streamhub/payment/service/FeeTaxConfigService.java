package com.streamhub.payment.service;

import com.streamhub.payment.model.CommissionRule;
import com.streamhub.payment.model.FeeTaxConfig;
import com.streamhub.payment.model.TaxRule;
import com.streamhub.payment.repository.CommissionRuleRepository;
import com.streamhub.payment.repository.FeeTaxConfigRepository;
import com.streamhub.payment.repository.PlatformSystemSettingsRepository;
import com.streamhub.payment.repository.TaxRuleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class FeeTaxConfigService {

    private final FeeTaxConfigRepository feeTaxConfigRepository;
    private final CommissionRuleRepository commissionRuleRepository;
    private final TaxRuleRepository taxRuleRepository;
    private final PlatformSystemSettingsRepository platformSettingsRepository;
    private final PlatformSettingsService platformSettingsService;

    private static BigDecimal nz(BigDecimal v) {
        return v != null ? v : BigDecimal.ZERO;
    }

    public Flux<FeeTaxConfig> getAllConfigs() {
        return feeTaxConfigRepository.findAll()
                .sort(Comparator.comparing((FeeTaxConfig c) -> "REVENUE".equalsIgnoreCase(c.getItemGroup()) ? 0 : 1)
                        .thenComparing(FeeTaxConfig::getId, Comparator.nullsLast(Comparator.naturalOrder())));
    }

    public Mono<BigDecimal> getEffectiveTaxRate(String itemCode, BigDecimal fallback) {
        if (itemCode == null || itemCode.isBlank()) {
            return Mono.just(nz(fallback));
        }
        return feeTaxConfigRepository.findByItemCodeIgnoreCase(itemCode.trim())
                .map(cfg -> {
                    if (!"ACTIVE".equalsIgnoreCase(cfg.getStatus()) || !Boolean.TRUE.equals(cfg.getTaxEnabled())) {
                        return BigDecimal.ZERO;
                    }
                    return nz(cfg.getTaxRatePercent()).max(BigDecimal.ZERO);
                })
                .defaultIfEmpty(nz(fallback));
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<FeeTaxConfig> saveConfig(FeeTaxConfig req) {
        if (req.getItemName() == null || req.getItemName().isBlank()) {
            return Mono.error(new IllegalArgumentException("Tên khoản mục nguồn thu / chi phí không được để trống."));
        }
        String rawCode = (req.getItemCode() != null && !req.getItemCode().isBlank())
                ? req.getItemCode().trim().toUpperCase().replaceAll("[^A-Z0-9_]", "_")
                : ("CUSTOM_" + System.currentTimeMillis() % 1000000);

        Mono<FeeTaxConfig> existingMono = req.getId() != null
                ? feeTaxConfigRepository.findById(req.getId())
                : feeTaxConfigRepository.findByItemCodeIgnoreCase(rawCode);

        return existingMono
                .defaultIfEmpty(FeeTaxConfig.builder()
                        .itemCode(rawCode)
                        .isSystemCore(false)
                        .createdAt(LocalDateTime.now())
                        .build())
                .flatMap(entity -> {
                    if (entity.getId() == null) {
                        entity.setItemCode(rawCode);
                        entity.setIsSystemCore(Boolean.TRUE.equals(req.getIsSystemCore()));
                    }
                    entity.setItemName(req.getItemName().trim());
                    entity.setItemGroup("COST_FEE".equalsIgnoreCase(req.getItemGroup()) ? "COST_FEE" : "REVENUE");
                    entity.setAccountCode(req.getAccountCode() != null && !req.getAccountCode().isBlank()
                            ? req.getAccountCode().trim()
                            : ("COST_FEE".equals(entity.getItemGroup()) ? "5020" : "4000"));
                    entity.setPayerType(req.getPayerType() != null && !req.getPayerType().isBlank()
                            ? req.getPayerType().trim().toUpperCase()
                            : "HOST");

                    boolean commOn = Boolean.TRUE.equals(req.getCommissionEnabled());
                    BigDecimal commPct = commOn ? nz(req.getCommissionRatePercent()).max(BigDecimal.ZERO).min(BigDecimal.valueOf(100)) : BigDecimal.ZERO;
                    BigDecimal fixedFee = nz(req.getFixedFeeAmount()).max(BigDecimal.ZERO);
                    entity.setCommissionEnabled(commOn);
                    entity.setCommissionRatePercent(commPct);
                    entity.setFixedFeeAmount(fixedFee);

                    boolean taxOn = Boolean.TRUE.equals(req.getTaxEnabled());
                    BigDecimal taxPct = taxOn ? nz(req.getTaxRatePercent()).max(BigDecimal.ZERO).min(BigDecimal.valueOf(100)) : BigDecimal.ZERO;
                    entity.setTaxEnabled(taxOn);
                    entity.setTaxRatePercent(taxPct);
                    entity.setTaxType(!taxOn || taxPct.signum() == 0
                            ? "NONE"
                            : (req.getTaxType() != null && !req.getTaxType().isBlank() && !"NONE".equalsIgnoreCase(req.getTaxType())
                            ? req.getTaxType().trim().toUpperCase()
                            : "VAT"));
                    entity.setTaxInclusive(Boolean.TRUE.equals(req.getTaxInclusive()));
                    entity.setEntityType(req.getEntityType() != null && !req.getEntityType().isBlank()
                            ? req.getEntityType().trim().toUpperCase()
                            : "ALL");
                    entity.setWithholdingRequired(Boolean.TRUE.equals(req.getWithholdingRequired()));
                    entity.setStatus("INACTIVE".equalsIgnoreCase(req.getStatus()) ? "INACTIVE" : "ACTIVE");
                    entity.setDescription(req.getDescription() != null ? req.getDescription().trim() : entity.getDescription());
                    entity.setUpdatedAt(LocalDateTime.now());

                    return feeTaxConfigRepository.save(entity).flatMap(this::syncLegacyRulesIfCore);
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<FeeTaxConfig> toggleTax(Long id, boolean taxEnabled, BigDecimal taxRatePercent) {
        return feeTaxConfigRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy cấu hình #" + id)))
                .flatMap(entity -> {
                    entity.setTaxEnabled(taxEnabled);
                    if (!taxEnabled) {
                        entity.setTaxRatePercent(BigDecimal.ZERO);
                        entity.setTaxType("NONE");
                    } else {
                        BigDecimal rate = (taxRatePercent != null && taxRatePercent.signum() >= 0)
                                ? taxRatePercent
                                : (nz(entity.getTaxRatePercent()).signum() > 0 ? entity.getTaxRatePercent() : BigDecimal.valueOf(8));
                        entity.setTaxRatePercent(rate.min(BigDecimal.valueOf(100)));
                        if (entity.getTaxType() == null || "NONE".equalsIgnoreCase(entity.getTaxType())) {
                            entity.setTaxType("VAT");
                        }
                    }
                    entity.setUpdatedAt(LocalDateTime.now());
                    return feeTaxConfigRepository.save(entity).flatMap(this::syncLegacyRulesIfCore);
                });
    }

    @Transactional(rollbackFor = Throwable.class)
    public Mono<Void> deleteConfig(Long id) {
        return feeTaxConfigRepository.findById(id)
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy cấu hình #" + id)))
                .flatMap(entity -> {
                    if (Boolean.TRUE.equals(entity.getIsSystemCore())) {
                        return Mono.error(new IllegalStateException(
                                "Đây là khoản mục cốt lõi của sàn. Bạn có thể tắt thuế (0%), chỉnh tỷ lệ về 0% hoặc chuyển trạng thái Ngừng áp dụng thay vì xóa."));
                    }
                    return feeTaxConfigRepository.deleteById(id);
                });
    }

    public Mono<Map<String, Object>> simulateItem(String itemCode, BigDecimal baseAmount, BigDecimal discountAmount) {
        BigDecimal gross = nz(baseAmount).max(BigDecimal.ZERO);
        BigDecimal disc = nz(discountAmount).max(BigDecimal.ZERO);
        BigDecimal eligibleBase = gross.subtract(disc).max(BigDecimal.ZERO);

        return feeTaxConfigRepository.findByItemCodeIgnoreCase(itemCode != null ? itemCode.trim() : "PLATFORM_COMMISSION")
                .switchIfEmpty(Mono.error(new IllegalArgumentException("Không tìm thấy loại nguồn thu / chi phí: " + itemCode)))
                .map(cfg -> {
                    boolean active = "ACTIVE".equalsIgnoreCase(cfg.getStatus());
                    boolean commOn = active && Boolean.TRUE.equals(cfg.getCommissionEnabled());
                    BigDecimal commPct = commOn ? nz(cfg.getCommissionRatePercent()) : BigDecimal.ZERO;
                    BigDecimal fixedFee = active ? nz(cfg.getFixedFeeAmount()) : BigDecimal.ZERO;

                    BigDecimal pctFeeAmt = commOn
                            ? eligibleBase.multiply(commPct).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
                            : BigDecimal.ZERO;
                    BigDecimal totalFeeAmt = pctFeeAmt.add(fixedFee);

                    boolean taxOn = active && Boolean.TRUE.equals(cfg.getTaxEnabled());
                    BigDecimal taxPct = taxOn ? nz(cfg.getTaxRatePercent()) : BigDecimal.ZERO;
                    boolean inclusive = Boolean.TRUE.equals(cfg.getTaxInclusive());

                    // For fee-based items (commission, gateway fee, customer service fee, withdrawal fee),
                    // VAT is calculated on the fee itself; for direct sale items (room, subscription, VIP pass, extras, custom), VAT is on eligibleBase.
                    String code = cfg.getItemCode() != null ? cfg.getItemCode().toUpperCase() : "";
                    boolean taxOnFee = "PLATFORM_COMMISSION".equals(code)
                            || "PAYMENT_GATEWAY_FEE".equals(code)
                            || "CUSTOMER_SERVICE_FEE".equals(code)
                            || "WITHDRAWAL_FEE".equals(code)
                            || "REFUND_FEE".equals(code);
                    BigDecimal taxableBase = (taxOnFee && totalFeeAmt.signum() > 0) ? totalFeeAmt : eligibleBase;

                    BigDecimal taxAmt = BigDecimal.ZERO;
                    if (taxOn && taxPct.signum() > 0 && taxableBase.signum() > 0) {
                        if (inclusive) {
                            taxAmt = taxableBase.multiply(taxPct)
                                    .divide(BigDecimal.valueOf(100).add(taxPct), 0, RoundingMode.HALF_UP);
                        } else {
                            taxAmt = taxableBase.multiply(taxPct)
                                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
                        }
                    }

                    BigDecimal totalPayableOrDeducted = taxOnFee
                            ? (inclusive ? totalFeeAmt : totalFeeAmt.add(taxAmt))
                            : (inclusive ? eligibleBase : eligibleBase.add(taxAmt));
                    BigDecimal netRemaining = eligibleBase.subtract(totalFeeAmt).subtract(inclusive ? BigDecimal.ZERO : taxAmt).max(BigDecimal.ZERO);

                    Map<String, Object> out = new LinkedHashMap<>();
                    out.put("itemCode", cfg.getItemCode());
                    out.put("itemName", cfg.getItemName());
                    out.put("itemGroup", cfg.getItemGroup());
                    out.put("payerType", cfg.getPayerType());
                    out.put("accountCode", cfg.getAccountCode());
                    out.put("eligibleBaseAmount", eligibleBase);
                    out.put("commissionEnabled", commOn);
                    out.put("commissionRatePercent", commPct);
                    out.put("fixedFeeAmount", fixedFee);
                    out.put("feeAmount", totalFeeAmt);
                    out.put("taxEnabled", taxOn);
                    out.put("taxType", cfg.getTaxType());
                    out.put("taxRatePercent", taxPct);
                    out.put("taxInclusive", inclusive);
                    out.put("taxableBase", taxableBase);
                    out.put("taxAmount", taxAmt);
                    out.put("totalCharge", totalPayableOrDeducted);
                    out.put("netRemaining", netRemaining);
                    out.put("taxOnFee", taxOnFee);
                    return out;
                });
    }

    /**
     * Keeps legacy platform_system_settings, commission_rules & tax_rules in 100% 2-way sync
     * when Admin updates core items in the unified Fee & Tax Matrix.
     */
    private Mono<FeeTaxConfig> syncLegacyRulesIfCore(FeeTaxConfig saved) {
        String code = saved.getItemCode() != null ? saved.getItemCode().toUpperCase() : "";
        BigDecimal effectiveTax = Boolean.TRUE.equals(saved.getTaxEnabled()) ? nz(saved.getTaxRatePercent()) : BigDecimal.ZERO;
        BigDecimal effectiveComm = Boolean.TRUE.equals(saved.getCommissionEnabled()) ? nz(saved.getCommissionRatePercent()) : BigDecimal.ZERO;

        if ("PLATFORM_COMMISSION".equals(code)) {
            Mono<Void> syncSettings = platformSettingsService.getActiveSettingsEntity()
                    .flatMap(ps -> {
                        ps.setDefaultCommissionRate(effectiveComm);
                        ps.setVatTaxRate(effectiveTax);
                        return platformSettingsRepository.save(ps);
                    }).then();

            Mono<Void> syncCommRules = commissionRuleRepository.findAll()
                    .filter(r -> r.getHostId() == null || r.getHostId().isBlank())
                    .flatMap(r -> {
                        r.setRatePercent(effectiveComm);
                        r.setFixedFee(nz(saved.getFixedFeeAmount()));
                        r.setStatus(saved.getStatus());
                        return commissionRuleRepository.save(r);
                    }).then();

            Mono<Void> syncTaxRules = upsertLegacyTaxRule("PLATFORM_COMMISSION", saved, effectiveTax);
            return syncSettings.then(syncCommRules).then(syncTaxRules).thenReturn(saved);
        }

        if ("ROOM_SERVICE".equals(code) || "SUBSCRIPTION".equals(code)) {
            return upsertLegacyTaxRule(code, saved, effectiveTax).thenReturn(saved);
        }

        if ("CANCELLATION_NOSHOW".equals(code) && Boolean.TRUE.equals(saved.getCommissionEnabled())) {
            BigDecimal hostPct = BigDecimal.valueOf(100).subtract(effectiveComm).max(BigDecimal.ZERO);
            return platformSettingsService.getActiveSettingsEntity()
                    .flatMap(ps -> {
                        ps.setNoShowCancelHostPayoutPercent(hostPct);
                        return platformSettingsRepository.save(ps);
                    })
                    .thenReturn(saved);
        }

        return Mono.just(saved);
    }

    private Mono<Void> upsertLegacyTaxRule(String applicableService, FeeTaxConfig saved, BigDecimal effectiveTax) {
        return taxRuleRepository.findAll()
                .filter(t -> applicableService.equalsIgnoreCase(t.getApplicableService()))
                .collectList()
                .flatMap(list -> {
                    TaxRule tr = list.isEmpty()
                            ? TaxRule.builder()
                            .applicableService(applicableService)
                            .country("VN")
                            .createdAt(LocalDateTime.now())
                            .build()
                            : list.get(0);
                    tr.setTaxType(saved.getTaxType() != null ? saved.getTaxType() : "VAT");
                    tr.setRatePercent(effectiveTax);
                    tr.setIsInclusive(Boolean.TRUE.equals(saved.getTaxInclusive()));
                    tr.setEntityType(saved.getEntityType() != null ? saved.getEntityType() : "ALL");
                    tr.setWithholdingRequired(Boolean.TRUE.equals(saved.getWithholdingRequired()));
                    tr.setStatus(Boolean.TRUE.equals(saved.getTaxEnabled()) && "ACTIVE".equalsIgnoreCase(saved.getStatus()) ? "ACTIVE" : "INACTIVE");
                    return taxRuleRepository.save(tr).then();
                });
    }
}
