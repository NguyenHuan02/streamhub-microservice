package com.ecomer.productmanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Represents an available Room Type (category) for storefront search —
 * intentionally exposes ONLY room-type level inventory (availableRoomsCount)
 * and NEVER physical room numbers.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AvailableRoomTypeDTO {
    private Long listingId;
    private Long propertyId;
    private String propertyName;
    private String propertyType;
    private String city;
    private String address;

    private Long roomTypeId;
    private String roomTypeName;
    private String title;

    private String imageUrl;
    private String galleryImages;
    private String videoUrl;
    private String amenities;
    private String description;
    private Double areaSquareMeter;
    private Integer maxOccupants;

    private BigDecimal otaPrice;
    private Integer discountPercent;
    private BigDecimal finalOnlinePrice;

    private Boolean instantBooking;
    private String cancellationPolicy;
    private Double rating;
    private Integer reviewsCount;
    private String rankBadge;
    private Boolean isFeaturedBoosted;
    private String boostMode;
    private String boostPackageCode;
    private Double boostPowerScore;
    private Double searchRankScore;
    private Integer realBookingsCount;

    private Integer totalRoomsCount;
    private Integer availableRoomsCount;
}
