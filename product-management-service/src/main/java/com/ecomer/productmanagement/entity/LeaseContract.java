package com.ecomer.productmanagement.entity;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "lease_contracts")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LeaseContract {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "contract_code", nullable = false, unique = true)
    private String contractCode;

    @Column(name = "room_number", nullable = false)
    private String roomNumber;

    @Column(name = "tenant_name", nullable = false)
    private String tenantName;

    @Column(nullable = false)
    private String phone;

    @Column(name = "identity_card")
    private String identityCard;

    @Column(name = "tenant_email")
    private String tenantEmail;

    @Column(name = "tenant_address", length = 512)
    private String tenantAddress;

    @Column(name = "occupants_count")
    private Integer occupantsCount;

    @Column(name = "landlord_name")
    private String landlordName;

    @Column(name = "landlord_phone")
    private String landlordPhone;

    @Column(name = "start_date", nullable = false)
    private String startDate;

    @Column(name = "end_date", nullable = false)
    private String endDate;

    @Column(name = "monthly_rent", nullable = false)
    private BigDecimal monthlyRent;

    @Column(name = "deposit_amount", nullable = false)
    private BigDecimal depositAmount;

    @Column(name = "payment_cycle_months")
    private Integer paymentCycleMonths;

    @Column(name = "payment_due_day")
    private Integer paymentDueDay;

    @Column(name = "electricity_rate")
    private BigDecimal electricityRate;

    @Column(name = "water_rate")
    private BigDecimal waterRate;

    @Column(name = "service_fee")
    private BigDecimal serviceFee;

    @Column(name = "notice_period_days")
    private Integer noticePeriodDays;

    @Column(name = "deposit_policy", length = 1024)
    private String depositPolicy;

    @Column(name = "house_rules", length = 2048)
    private String houseRules;

    @Column(name = "handover_assets", length = 2048)
    private String handoverAssets;

    @Column(name = "terms_and_conditions", length = 4000)
    private String termsAndConditions;

    @Column(name = "terms_accepted")
    private Boolean termsAccepted;

    @Column(name = "landlord_signature", columnDefinition = "TEXT")
    private String landlordSignature;

    @Column(name = "tenant_signature", columnDefinition = "TEXT")
    private String tenantSignature;

    @Column(name = "signed_at")
    private LocalDateTime signedAt;

    @Column(nullable = false)
    private String status; // ACTIVE, EXPIRING_SOON, EXPIRED, TERMINATED

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    @Transient
    @JsonProperty("daysRemaining")
    public long getDaysRemaining() {
        if (this.endDate == null || this.endDate.isBlank()) return 0L;
        try {
            LocalDate end = LocalDate.parse(this.endDate.substring(0, 10));
            return Math.max(0L, ChronoUnit.DAYS.between(LocalDate.now(), end));
        } catch (Exception e) {
            return 0L;
        }
    }

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void initValidFlag() {
        if (this.validFlag == null) { this.validFlag = 1; }
    }
}
