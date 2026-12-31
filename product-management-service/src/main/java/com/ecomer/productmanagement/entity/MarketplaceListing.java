package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "marketplace_listings")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MarketplaceListing {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "room_type_id", nullable = false)
    private Long roomTypeId;

    @Column(name = "title")
    private String title; // Highlight title for listing

    @Column(name = "property_name", nullable = false)
    private String propertyName;

    @Column(name = "property_type", nullable = false)
    private String propertyType; // HOTEL, HOMESTAY, RENTAL_HOUSE

    @Column(name = "room_type_name")
    private String roomTypeName;

    // We can keep specific overrides for OTA here
    @Column(name = "image_url", columnDefinition = "TEXT")
    private String imageUrl;

    @Column(name = "gallery_images", columnDefinition = "TEXT")
    private String galleryImages;

    @Column(name = "video_url", columnDefinition = "TEXT")
    private String videoUrl;
    
    @Column(columnDefinition = "TEXT")
    private String amenities; // Overridden amenities for OTA

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "area_m2")
    private Double areaSquareMeter;

    @Column(name = "max_occupants")
    private Integer maxOccupants;

    @Column(name = "ota_price")
    private BigDecimal otaPrice;

    @Column(name = "discount_percent")
    private Integer discountPercent;

    @Column(name = "final_online_price")
    private BigDecimal finalOnlinePrice;

    @Column(name = "is_listed_online")
    private Boolean isListedOnline;

    @Column(name = "instant_booking")
    private Boolean instantBooking;

    @Column(name = "cancellation_policy", length = 50)
    private String cancellationPolicy;

    @Column(name = "commission_rate_percent")
    private Integer commissionRatePercent;

    @Column(name = "vat_inclusive")
    private Boolean vatInclusive;

    @Column(name = "vat_rate")
    private Integer vatRate;

    @Column(name = "views_count")
    private Integer viewsCount;

    @Column(name = "wishlist_count")
    private Integer wishlistCount;

    @Column(name = "total_bookings_count")
    private Integer totalBookingsCount;

    private Double rating;

    @Column(name = "reviews_count")
    private Integer reviewsCount;

    @Column(name = "rank_badge", length = 50)
    private String rankBadge;

    @Column(name = "is_featured_boosted")
    private Boolean isFeaturedBoosted;

    /** Boost monetization mode: NONE | COMMISSION_BOOST | PREPAID_PACKAGE */
    @Column(name = "boost_mode", length = 32)
    private String boostMode;

    /** Extra commission % when boostMode = COMMISSION_BOOST (e.g. 3, 5, 8); 0 otherwise */
    @Column(name = "boost_extra_commission_percent")
    private Integer boostExtraCommissionPercent;

    /** Selected tier/package code: COMM_3, COMM_5, COMM_8, PKG_7D, PKG_15D, PKG_30D */
    @Column(name = "boost_package_code", length = 32)
    private String boostPackageCode;

    /** Prepaid package price paid (VND) when boostMode = PREPAID_PACKAGE */
    @Column(name = "boost_package_price", precision = 15, scale = 2)
    private BigDecimal boostPackagePrice;

    @Column(name = "boost_started_at")
    private LocalDateTime boostStartedAt;

    /** Expiration timestamp for PREPAID_PACKAGE (null for COMMISSION_BOOST until manually stopped) */
    @Column(name = "boost_expires_at")
    private LocalDateTime boostExpiresAt;

    /** Rolling impression counter for Fair Rotation & Impression Pacing when many hosts boost simultaneously */
    @Column(name = "boost_impressions_count")
    private Integer boostImpressionsCount;

    @Column(name = "boost_last_rotated_at")
    private LocalDateTime boostLastRotatedAt;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    public void prePersist() {
        if (this.validFlag == null) { this.validFlag = 1; }
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
