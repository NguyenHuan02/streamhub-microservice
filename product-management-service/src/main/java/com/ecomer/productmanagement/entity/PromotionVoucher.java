package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "promotion_vouchers")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PromotionVoucher {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "campaign_name", length = 255)
    private String campaignName;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(nullable = false, unique = true)
    private String code;

    @Column(name = "discount_percent", nullable = false)
    private Integer discountPercent;

    @Column(name = "min_booking_value", nullable = false)
    private BigDecimal minBookingValue;

    @Column(name = "max_discount", nullable = false)
    private BigDecimal maxDiscount;

    @Column(name = "valid_from", nullable = false)
    private String validFrom;

    @Column(name = "valid_until", nullable = false)
    private String validUntil;

    @Column(name = "usage_limit_type", nullable = false)
    private String usageLimitType; // LIMITED, UNLIMITED

    @Column(name = "max_usage_count")
    private Integer maxUsageCount;

    @Column(name = "used_count")
    private Integer usedCount;

    @Column(nullable = false)
    private String status; // ACTIVE, SCHEDULED, UPCOMING, PAUSED, EXPIRED, DEPLETED

    @Column(name = "scope_type", nullable = false)
    private String scopeType; // ALL_ROOMS, SPECIFIC_ROOMS, SPECIFIC_ROOM_TYPES

    /**
     * Target platform feature:
     * ALL_FEATURES, ROOM_BOOKING, LONG_TERM_LEASE, SERVICE_ADDON, FLASH_DEAL, FIRST_BOOKING, VIP_LOYALTY
     */
    @Column(name = "target_feature", length = 64)
    private String targetFeature;

    /**
     * Geographic targeting mode:
     * ALL_VIETNAM (Apply All), BY_REGION (Miền Bắc / Trung / Nam), BY_PROVINCE (Specific provinces), BY_PROPERTY (Specific hotels/properties)
     */
    @Column(name = "geo_scope_type", length = 32)
    private String geoScopeType;

    /**
     * Comma-separated region codes when geoScopeType=BY_REGION: NORTH,CENTRAL,SOUTH
     */
    @Column(name = "target_regions", length = 255)
    private String targetRegions;

    /**
     * Comma-separated province codes (from location-service) when geoScopeType=BY_PROVINCE
     */
    @Column(name = "target_province_codes", columnDefinition = "TEXT")
    private String targetProvinceCodes;

    /**
     * Comma-separated province names for display & matching with Property.city
     */
    @Column(name = "target_province_names", columnDefinition = "TEXT")
    private String targetProvinceNames;

    /**
     * Optional comma-separated ward/commune codes (from location-service) for hyper-local campaigns
     */
    @Column(name = "target_ward_codes", columnDefinition = "TEXT")
    private String targetWardCodes;

    /**
     * Optional comma-separated ward/commune names for display & matching with Property.address
     */
    @Column(name = "target_ward_names", columnDefinition = "TEXT")
    private String targetWardNames;

    /**
     * Comma-separated property IDs when geoScopeType=BY_PROPERTY (specific hotels/homestays/villas)
     */
    @Column(name = "target_property_ids", columnDefinition = "TEXT")
    private String targetPropertyIds;

    /**
     * Comma-separated property names for display & reporting
     */
    @Column(name = "target_property_names", columnDefinition = "TEXT")
    private String targetPropertyNames;

    /**
     * Comma-separated property types or ALL: ALL, HOTEL, HOMESTAY, VILLA, RESORT, RENTAL_HOUSE
     */
    @Column(name = "target_property_types", length = 255)
    private String targetPropertyTypes;

    @Column(name = "applied_target_display", length = 512)
    private String appliedTargetDisplay;

    /**
     * Whether this voucher/campaign can stack with VIP automatic discount (via Waterfall calculation).
     * When false (e.g. deep Flash Sale >= 20%), checkout uses Best Discount Wins: MAX(VIP, Voucher).
     */
    @Column(name = "stackable_with_vip")
    private Boolean stackableWithVip;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    public boolean isEffectiveStackableWithVip() {
        if (this.stackableWithVip != null) {
            return this.stackableWithVip;
        }
        if ("VIP_LOYALTY".equalsIgnoreCase(this.targetFeature)) {
            return true;
        }
        if ("FLASH_DEAL".equalsIgnoreCase(this.targetFeature)) {
            return false;
        }
        return this.discountPercent == null || this.discountPercent < 20;
    }

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void initValidFlag() {
        if (this.validFlag == null) { this.validFlag = 1; }
    }
}
