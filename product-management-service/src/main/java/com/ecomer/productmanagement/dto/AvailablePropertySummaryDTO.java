package com.ecomer.productmanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Summary of a hotel/property that currently has available rooms for the requested date range.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AvailablePropertySummaryDTO {
    private Long propertyId;
    private String propertyName;
    private String propertyType;
    private String city;
    private String address;
    private Integer availableRoomTypesCount;
    private Integer totalAvailableRooms;
    private BigDecimal minPrice;
    private Boolean isFeaturedBoosted;
    private Double maxBoostPowerScore;
    private Integer realBookingsCount;
}
