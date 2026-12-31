package com.ecomer.ai.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class ProductAvailabilityDTO {
    private String checkInDate;
    private String checkOutDate;
    private long nights;
    private List<AvailableRoomItem> availableRoomTypes;

    @Data
    @JsonIgnoreProperties(ignoreUnknown = true)
    public static class AvailableRoomItem {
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
        private String amenities;
        private String description;
        private Double areaSquareMeter;
        private Integer maxOccupants;
        private BigDecimal otaPrice;
        private Integer discountPercent;
        private BigDecimal finalOnlinePrice;
        private Boolean instantBooking;
        private Double rating;
        private Integer reviewsCount;
        private Integer availableRoomsCount;
    }
}
