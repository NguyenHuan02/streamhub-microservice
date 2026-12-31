package com.ecomer.ai.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiChatResponseDTO {
    private String reply;
    private String engineMode;
    private String modelName;
    private Map<String, Object> extractedFilters;
    private List<String> filterChips;
    private List<AiRoomRecommendation> recommendations;
    private List<AiBlogArticleCard> articles;
    private int totalMatchedCount;
    private List<String> followUpSuggestions;
    private Map<String, Object> searchQueryParams;
    private List<AiNavAction> navigationActions;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class AiBlogArticleCard {
        private Long id;
        private String slug;
        private String title;
        private String summary;
        private String coverImageUrl;
        private String category;
        private String city;
        private String authorName;
        private String authorRole;
        private Long propertyId;
        private String propertyName;
        private Integer viewCount;
        private Integer readTimeMinutes;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class AiNavAction {
        private String label;
        private String route;
        private String description;
        private String icon;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class AiRoomRecommendation {
        private Long listingId;
        private Long propertyId;
        private String propertyName;
        private String propertyType;
        private String city;
        private Long roomTypeId;
        private String roomTypeName;
        private String imageUrl;
        private Double areaSquareMeter;
        private Integer maxOccupants;
        private BigDecimal otaPrice;
        private Integer discountPercent;
        private BigDecimal finalOnlinePrice;
        private Double rating;
        private Integer reviewsCount;
        private Integer availableRoomsCount;
        private Boolean instantBooking;
        private int matchPercent;
        private List<String> matchReasons;
    }
}
