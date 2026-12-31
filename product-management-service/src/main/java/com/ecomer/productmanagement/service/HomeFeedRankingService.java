package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.AvailableRoomTypeDTO;
import com.ecomer.productmanagement.dto.HomeFeedResponseDTO;
import com.ecomer.productmanagement.dto.HomeFeedResponseDTO.*;
import com.ecomer.productmanagement.entity.*;
import com.ecomer.productmanagement.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.Normalizer;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.stream.Collectors;

/**
 * SmartRank v3.0 — Anti-Chaos OTA Ad Auction, 50/50 Sponsored/Organic Quota & Fair Rotation Engine.
 *
 * Solves the "Everyone Boosts" (Boost Inflation) problem with 4 real-world OTA layers:
 * 1. Quality-Adjusted AdRank: AdRank = BidMultiplier * OrganicQuality * FairRotationMultiplier.
 *    Low-quality rooms (Bayesian rating < 4.0 or content trust < 6/15) fail the Quality Floor
 *    and CANNOT buy top homepage slots.
 * 2. Strict 50/50 Sponsored/Organic Quota: Top Picks shelf allocates AT MOST 2 Sponsored slots
 *    and GUARANTEES AT LEAST 2 pure Organic slots (interleaved S1, O1, S2, O2).
 * 3. Weighted Fair Rotation + Impression Pacing: When many properties boost at similar tiers,
 *    deterministic 15-minute time buckets + impression pacing penalty rotate winners fairly
 *    while preserving higher Share-of-Voice for higher packages (VIP 30d / +8% > 15d / +5% > 7d / +3%).
 * 4. Anti-Spam Property & City Diversity Cap: Max 1 room type per property across any shelf,
 *    max 1 sponsored slot per city (when multiple cities exist).
 */
@Service
@RequiredArgsConstructor
@Slf4j
@Transactional(readOnly = true)
public class HomeFeedRankingService {

    private static final double BAYESIAN_PRIOR_MEAN = 4.5;
    private static final double BAYESIAN_MIN_REVIEWS = 15.0;

    private static final double SPONSORED_MIN_BAYESIAN_RATING = 4.0;
    private static final double SPONSORED_MIN_TRUST_SCORE = 6.0;

    private static final int TOP_PICKS_LIMIT = 4;
    private static final int MAX_HOME_SPONSORED_SLOTS = 2; // 50/50 rule: max 2 Sponsored + min 2 Organic
    private static final int MAX_SEARCH_SPONSORED_SLOTS = 2;
    private static final int HOT_DEALS_LIMIT = 4;
    private static final int CATEGORY_SHELF_LIMIT = 4;
    private static final int TRENDING_CITIES_LIMIT = 4;
    private static final int ROTATION_WINDOW_MINUTES = 15;

    private final PropertyRepository propertyRepository;
    private final RoomTypeRepository roomTypeRepository;
    private final RoomRepository roomRepository;
    private final BookingRepository bookingRepository;
    private final MarketplaceListingRepository marketplaceListingRepository;
    private final PropertyReviewService propertyReviewService;
    private final SuspendedOwnerVisibilityService suspendedOwnerVisibilityService;
    private final SeasonalDestinationRankingService seasonalDestinationRankingService;
    private final DestinationProfileRepository destinationProfileRepository;

    /**
     * Full Hotel / Property Showcase payload for /hotels/:propertyId.
     * Shows ALL online room types listed by this property owner with real-time date availability,
     * pricing comparison, aggregated gallery, amenities, and verified guest reviews.
     */
    public Map<String, Object> buildPropertyShowcase(Long propertyId, LocalDate checkIn, LocalDate checkOut, Integer guests) {
        Property prop = propertyRepository.findById(propertyId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy cơ sở lưu trú #" + propertyId));

        if (suspendedOwnerVisibilityService.isPropertyOwnerSuspended(prop)) {
            throw new IllegalArgumentException("Cơ sở lưu trú này hiện đang tạm ngưng hoạt động trên sàn SmartStay.");
        }

        LocalDate effectiveCheckIn = checkIn != null ? checkIn : LocalDate.now();
        LocalDate effectiveCheckOut = (checkOut != null && checkOut.isAfter(effectiveCheckIn))
                ? checkOut
                : effectiveCheckIn.plusDays(1);
        long nights = Math.max(1, ChronoUnit.DAYS.between(effectiveCheckIn, effectiveCheckOut));
        int requestedGuests = (guests != null && guests > 0) ? guests : 2;

        Map<Long, RoomType> roomTypeMap = roomTypeRepository.findByPropertyId(propertyId).stream()
                .collect(Collectors.toMap(RoomType::getId, rt -> rt, (a, b) -> a));

        List<Room> propRooms = roomRepository.findByPropertyId(propertyId);
        List<Booking> activeBookings = bookingRepository.findAll().stream()
                .filter(b -> propertyId.equals(b.getPropertyId())
                        && b.getStatus() != null
                        && !"CANCELLED".equalsIgnoreCase(b.getStatus())
                        && !"CHECKED_OUT".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());
        Map<Long, List<Booking>> bookingsByRoomId = activeBookings.stream()
                .filter(b -> b.getRoomId() != null)
                .collect(Collectors.groupingBy(Booking::getRoomId));

        List<MarketplaceListing> propListings = marketplaceListingRepository.findAll().stream()
                .filter(l -> propertyId.equals(l.getPropertyId()))
                .filter(l -> !Boolean.FALSE.equals(l.getIsListedOnline()))
                .collect(Collectors.toList());

        List<Map<String, Object>> roomCards = new ArrayList<>();
        LinkedHashSet<String> heroImages = new LinkedHashSet<>();
        LinkedHashSet<String> amenitiesSet = new LinkedHashSet<>();
        int availableTypesCount = 0;
        int totalAvailableRooms = 0;
        int totalBookings = 0;
        double ratingWeightedSum = 0.0;
        int totalReviewsFromListings = 0;
        BigDecimal minPrice = null;
        BigDecimal maxPrice = null;

        for (MarketplaceListing l : propListings) {
            RoomType rt = l.getRoomTypeId() != null ? roomTypeMap.get(l.getRoomTypeId()) : null;
            String rtName = (rt != null && rt.getName() != null && !rt.getName().isBlank())
                    ? rt.getName()
                    : (l.getRoomTypeName() != null && !l.getRoomTypeName().isBlank() ? l.getRoomTypeName() : l.getTitle());

            List<Room> roomsOfType = findPhysicalRoomsForType(propRooms, propertyId, l.getRoomTypeId(), rtName);
            int totalOfType = roomsOfType.size();
            int freeCount = 0;
            for (Room rm : roomsOfType) {
                if (isRoomAvailableForRange(rm, bookingsByRoomId.getOrDefault(rm.getId(), Collections.emptyList()),
                        effectiveCheckIn, effectiveCheckOut)) {
                    freeCount++;
                }
            }

            BigDecimal effectivePrice = l.getFinalOnlinePrice() != null ? l.getFinalOnlinePrice()
                    : (l.getOtaPrice() != null ? l.getOtaPrice()
                    : (rt != null && rt.getBasePrice() != null ? rt.getBasePrice() : BigDecimal.valueOf(500000)));
            BigDecimal otaPrice = l.getOtaPrice() != null ? l.getOtaPrice() : effectivePrice;
            int maxOcc = l.getMaxOccupants() != null ? l.getMaxOccupants()
                    : (rt != null && rt.getMaxOccupants() != null ? rt.getMaxOccupants() : 2);

            String img = firstNonBlank(l.getImageUrl(), rt != null ? rt.getImageUrl() : null);
            String gallery = firstNonBlank(l.getGalleryImages(), rt != null ? rt.getGalleryImages() : null);
            String video = firstNonBlank(l.getVideoUrl(), rt != null ? rt.getVideoUrl() : null);
            String amStr = firstNonBlank(l.getAmenities(), rt != null ? rt.getAmenities() : null);
            String desc = firstNonBlank(l.getDescription(), rt != null ? rt.getDescription() : null);

            if (!img.isEmpty()) heroImages.add(img);
            if (!amStr.isEmpty()) {
                for (String a : amStr.split(",")) {
                    String clean = a.trim();
                    if (!clean.isEmpty() && amenitiesSet.size() < 14) amenitiesSet.add(clean);
                }
            }

            if (freeCount > 0) availableTypesCount++;
            totalAvailableRooms += freeCount;
            totalBookings += safeInt(l.getTotalBookingsCount());
            int revCnt = safeInt(l.getReviewsCount());
            double rScore = l.getRating() != null ? l.getRating() : 4.8;
            ratingWeightedSum += rScore * Math.max(1, revCnt);
            totalReviewsFromListings += revCnt;

            if (minPrice == null || effectivePrice.compareTo(minPrice) < 0) minPrice = effectivePrice;
            if (maxPrice == null || effectivePrice.compareTo(maxPrice) > 0) maxPrice = effectivePrice;

            boolean boostActive = isBoostCurrentlyActive(l);

            Map<String, Object> card = new LinkedHashMap<>();
            card.put("listingId", l.getId());
            card.put("propertyId", propertyId);
            card.put("propertyName", prop.getName());
            card.put("propertyType", prop.getPropertyType());
            card.put("city", prop.getCity());
            card.put("roomTypeId", l.getRoomTypeId());
            card.put("roomTypeName", rtName);
            card.put("title", l.getTitle() != null && !l.getTitle().isBlank() ? l.getTitle() : rtName);
            card.put("imageUrl", img.isEmpty() ? null : img);
            card.put("galleryImages", gallery.isEmpty() ? null : gallery);
            card.put("videoUrl", video.isEmpty() ? null : video);
            card.put("amenities", amStr);
            card.put("description", desc);
            card.put("areaSquareMeter", l.getAreaSquareMeter() != null ? l.getAreaSquareMeter() : (rt != null ? rt.getAreaSquareMeter() : 30.0));
            card.put("maxOccupants", maxOcc);
            card.put("otaPrice", otaPrice);
            card.put("discountPercent", safeInt(l.getDiscountPercent()));
            card.put("finalOnlinePrice", effectivePrice);
            card.put("instantBooking", Boolean.TRUE.equals(l.getInstantBooking()));
            card.put("cancellationPolicy", l.getCancellationPolicy() != null ? l.getCancellationPolicy() : "FLEXIBLE");
            card.put("rating", rScore);
            card.put("reviewsCount", revCnt);
            card.put("totalBookingsCount", safeInt(l.getTotalBookingsCount()));
            card.put("rankBadge", l.getRankBadge());
            card.put("isFeaturedBoosted", boostActive);
            card.put("boostMode", boostActive ? (l.getBoostMode() != null ? l.getBoostMode() : "COMMISSION_BOOST") : "NONE");
            card.put("totalRoomsCount", totalOfType);
            card.put("availableRoomsCount", freeCount);
            card.put("isAvailableForDates", freeCount > 0);
            card.put("meetsGuestCapacity", maxOcc >= requestedGuests);
            card.put("organicScore", round1(computeQuickOrganicScore(l, freeCount)));
            roomCards.add(card);
        }

        // Sort: available first, then meets guests, then lowest price / best organic score
        roomCards.sort((a, b) -> {
            boolean availA = Boolean.TRUE.equals(a.get("isAvailableForDates"));
            boolean availB = Boolean.TRUE.equals(b.get("isAvailableForDates"));
            if (availA != availB) return availA ? -1 : 1;
            boolean capA = Boolean.TRUE.equals(a.get("meetsGuestCapacity"));
            boolean capB = Boolean.TRUE.equals(b.get("meetsGuestCapacity"));
            if (capA != capB) return capA ? -1 : 1;
            BigDecimal pA = (BigDecimal) a.get("finalOnlinePrice");
            BigDecimal pB = (BigDecimal) b.get("finalOnlinePrice");
            return pA.compareTo(pB);
        });

        Map<String, Object> publicReviews = propertyReviewService.getPublicReviews(propertyId);
        int dbReviewsCount = publicReviews.get("totalCount") instanceof Number n ? n.intValue() : 0;
        double dbAvgRating = publicReviews.get("averageRating") instanceof Number n ? n.doubleValue() : 0.0;
        double finalAvgRating = dbReviewsCount > 0
                ? dbAvgRating
                : (propListings.isEmpty() ? 4.8 : round1(ratingWeightedSum / Math.max(1, totalReviewsFromListings > 0 ? totalReviewsFromListings : propListings.size())));

        Map<String, Object> summary = new LinkedHashMap<>();
        summary.put("totalOnlineRoomTypes", propListings.size());
        summary.put("availableRoomTypesCount", availableTypesCount);
        summary.put("totalAvailableRooms", totalAvailableRooms);
        summary.put("minPrice", minPrice != null ? minPrice : BigDecimal.ZERO);
        summary.put("maxPrice", maxPrice != null ? maxPrice : BigDecimal.ZERO);
        summary.put("averageRating", finalAvgRating);
        summary.put("totalReviews", Math.max(dbReviewsCount, totalReviewsFromListings));
        summary.put("verifiedReviewsCount", dbReviewsCount);
        summary.put("totalBookings", totalBookings);
        summary.put("topAmenities", new ArrayList<>(amenitiesSet));
        summary.put("heroImages", new ArrayList<>(heroImages).stream().limit(6).collect(Collectors.toList()));

        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("property", prop);
        resp.put("checkInDate", effectiveCheckIn.toString());
        resp.put("checkOutDate", effectiveCheckOut.toString());
        resp.put("nights", nights);
        resp.put("guests", requestedGuests);
        resp.put("summary", summary);
        resp.put("roomTypes", roomCards);
        resp.put("reviewsData", publicReviews);
        return resp;
    }

    public HomeFeedResponseDTO buildCuratedHomeFeed(
            LocalDate checkIn,
            LocalDate checkOut,
            Integer guests,
            String preferredCity,
            String wishlistIdsCsv) {

        LocalDate effectiveCheckIn = checkIn != null ? checkIn : LocalDate.now();
        LocalDate effectiveCheckOut = (checkOut != null && checkOut.isAfter(effectiveCheckIn))
                ? checkOut
                : effectiveCheckIn.plusDays(1);
        long nights = Math.max(1, ChronoUnit.DAYS.between(effectiveCheckIn, effectiveCheckOut));
        int minGuests = (guests != null && guests > 0) ? guests : 1;

        long rotationBucket = Instant.now().getEpochSecond() / (ROTATION_WINDOW_MINUTES * 60L);

        List<Property> allProps = propertyRepository.findAll();
        Set<Long> suspendedPropIds = suspendedOwnerVisibilityService.resolveSuspendedPropertyIds(allProps);
        Map<Long, Property> propMap = allProps.stream()
                .collect(Collectors.toMap(Property::getId, p -> p, (a, b) -> a));
        Map<Long, RoomType> roomTypeMap = roomTypeRepository.findAll().stream()
                .collect(Collectors.toMap(RoomType::getId, rt -> rt, (a, b) -> a));

        List<Room> allRooms = roomRepository.findAll();
        List<Booking> allBookings = bookingRepository.findAll();
        List<Booking> activeBookings = allBookings.stream()
                .filter(b -> b.getStatus() != null
                        && !"CANCELLED".equalsIgnoreCase(b.getStatus())
                        && !"CHECKED_OUT".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());
        List<Booking> validRealBookings = allBookings.stream()
                .filter(b -> b.getStatus() == null
                        || (!"CANCELLED".equalsIgnoreCase(b.getStatus()) && !"REJECTED".equalsIgnoreCase(b.getStatus())))
                .filter(b -> b.getPropertyId() == null || !suspendedPropIds.contains(b.getPropertyId()))
                .collect(Collectors.toList());
        Map<Long, List<Booking>> bookingsByRoomId = activeBookings.stream()
                .filter(b -> b.getRoomId() != null)
                .collect(Collectors.groupingBy(Booking::getRoomId));

        List<MarketplaceListing> onlineListings = marketplaceListingRepository.findAll().stream()
                .filter(l -> !Boolean.FALSE.equals(l.getIsListedOnline()))
                .filter(l -> l.getPropertyId() == null || !suspendedPropIds.contains(l.getPropertyId()))
                .collect(Collectors.toList());

        Set<Long> wishlistIds = parseLongSet(wishlistIdsCsv);
        Set<String> preferredTypes = new HashSet<>();
        Set<String> preferredCities = new HashSet<>();
        String normalizedPrefCity = normalizeCity(preferredCity);
        if (!normalizedPrefCity.isEmpty()) {
            preferredCities.add(normalizedPrefCity);
        }
        if (!wishlistIds.isEmpty()) {
            for (MarketplaceListing l : onlineListings) {
                if (l.getId() != null && wishlistIds.contains(l.getId())) {
                    Property p = l.getPropertyId() != null ? propMap.get(l.getPropertyId()) : null;
                    String pType = p != null && p.getPropertyType() != null ? p.getPropertyType() : l.getPropertyType();
                    if (pType != null && !pType.isBlank()) preferredTypes.add(pType.trim().toUpperCase(Locale.ROOT));
                    String pCity = p != null ? normalizeCity(p.getCity()) : "";
                    if (!pCity.isEmpty()) preferredCities.add(pCity);
                }
            }
        }

        // Step 1: Collect live-available candidates + normalization maxima
        List<Candidate> candidates = new ArrayList<>();
        int maxBookings = 1;
        int maxWishlist = 1;
        int maxViews = 1;
        int totalAvailablePhysicalRooms = 0;

        for (MarketplaceListing listing : onlineListings) {
            Property prop = listing.getPropertyId() != null ? propMap.get(listing.getPropertyId()) : null;
            RoomType rt = listing.getRoomTypeId() != null ? roomTypeMap.get(listing.getRoomTypeId()) : null;

            String pName = prop != null && prop.getName() != null ? prop.getName() : listing.getPropertyName();
            String pType = normalizePropertyType(prop != null ? prop.getPropertyType() : listing.getPropertyType());
            String pCity = prop != null && prop.getCity() != null ? prop.getCity().trim() : "";
            String pAddress = prop != null && prop.getAddress() != null ? prop.getAddress().trim() : "";
            String rtName = (rt != null && rt.getName() != null && !rt.getName().isBlank())
                    ? rt.getName()
                    : (listing.getRoomTypeName() != null && !listing.getRoomTypeName().isBlank()
                        ? listing.getRoomTypeName()
                        : listing.getTitle());

            int maxOcc = listing.getMaxOccupants() != null ? listing.getMaxOccupants()
                    : (rt != null && rt.getMaxOccupants() != null ? rt.getMaxOccupants() : 2);
            if (maxOcc < minGuests) continue;

            BigDecimal effectivePrice = listing.getFinalOnlinePrice() != null ? listing.getFinalOnlinePrice()
                    : (listing.getOtaPrice() != null ? listing.getOtaPrice()
                    : (rt != null && rt.getBasePrice() != null ? rt.getBasePrice() : BigDecimal.valueOf(500000)));
            if (effectivePrice.compareTo(BigDecimal.ZERO) <= 0) continue;

            List<Room> roomsOfType = findPhysicalRoomsForType(allRooms, listing.getPropertyId(), listing.getRoomTypeId(), rtName);
            int totalOfType = roomsOfType.size();
            int freeCount = 0;
            for (Room rm : roomsOfType) {
                if (isRoomAvailableForRange(rm, bookingsByRoomId.getOrDefault(rm.getId(), Collections.emptyList()),
                        effectiveCheckIn, effectiveCheckOut)) {
                    freeCount++;
                }
            }
            if (freeCount <= 0) continue;

            totalAvailablePhysicalRooms += freeCount;

            int bookingsCount = safeInt(listing.getTotalBookingsCount());
            int wishlistCount = safeInt(listing.getWishlistCount());
            int viewsCount = safeInt(listing.getViewsCount());
            maxBookings = Math.max(maxBookings, bookingsCount);
            maxWishlist = Math.max(maxWishlist, wishlistCount);
            maxViews = Math.max(maxViews, viewsCount);

            candidates.add(new Candidate(
                    listing, prop, rt, pName, pType, pCity, pAddress, rtName,
                    maxOcc, effectivePrice, totalOfType, freeCount,
                    bookingsCount, wishlistCount, viewsCount
            ));
        }

        Map<String, Double> medianPriceByType = computeMedianPricesByType(candidates);

        // Step 2: Score every candidate (both pure OrganicScore AND Quality-Adjusted AdRank)
        List<RankedRoomCard> allScored = new ArrayList<>(candidates.size());
        int activeBoostedCount = 0;
        int eligibleBoostedCount = 0;

        for (Candidate c : candidates) {
            RankedRoomCard card = scoreCandidate(c, maxBookings, maxWishlist, maxViews,
                    medianPriceByType, preferredCities, preferredTypes, rotationBucket);
            if (Boolean.TRUE.equals(card.getIsFeaturedBoosted())) {
                activeBoostedCount++;
                if (card.getAdRankScore() > 0) {
                    eligibleBoostedCount++;
                }
            }
            allScored.add(card);
        }

        // Pure Organic Pool (NEVER inflated by boost — guarantees honest organic competition!)
        List<RankedRoomCard> organicRanked = allScored.stream()
                .sorted(Comparator
                        .comparingDouble(RankedRoomCard::getOrganicScore).reversed()
                        .thenComparing(Comparator.comparingDouble(RankedRoomCard::getBayesianRating).reversed())
                        .thenComparing(Comparator.comparingInt((RankedRoomCard r) -> safeInt(r.getTotalBookingsCount())).reversed()))
                .collect(Collectors.toList());

        // Sponsored Auction Pool (Quality Floor passed + sorted by AdRank = Bid x Quality x FairRotation)
        List<RankedRoomCard> sponsoredAuctionPool = allScored.stream()
                .filter(r -> Boolean.TRUE.equals(r.getIsFeaturedBoosted()) && r.getAdRankScore() > 0)
                .sorted(Comparator
                        .comparingDouble(RankedRoomCard::getAdRankScore).reversed()
                        .thenComparing(Comparator.comparingDouble(RankedRoomCard::getOrganicScore).reversed()))
                .collect(Collectors.toList());

        // Step 3: Build Shelf 1 — Top Picks with STRICT 50/50 Sponsored / Organic Quota
        //   - Max 2 Sponsored slots (max 1 per property, max 1 per city)
        //   - Min 2 Pure Organic slots (proven quality gate, excluding already-picked properties)
        List<RankedRoomCard> sponsoredWinners = selectDiverseTopN(
                sponsoredAuctionPool, MAX_HOME_SPONSORED_SLOTS, 1, 1, Collections.emptySet(), Collections.emptySet()
        ).stream()
                .map(c -> withSlotType(c, "SPONSORED",
                        "PREPAID_PACKAGE".equalsIgnoreCase(c.getBoostMode()) ? "Tài trợ · Nổi bật" : "Đẩy Top OTA",
                        "PREPAID_PACKAGE".equalsIgnoreCase(c.getBoostMode()) ? "fa-gem" : "fa-rocket"))
                .collect(Collectors.toList());

        Set<Long> usedPropertyIdsInTop = sponsoredWinners.stream()
                .map(RankedRoomCard::getPropertyId).filter(Objects::nonNull).collect(Collectors.toSet());
        Set<Long> usedListingIdsInTop = sponsoredWinners.stream()
                .map(RankedRoomCard::getListingId).filter(Objects::nonNull).collect(Collectors.toSet());

        int neededOrganic = TOP_PICKS_LIMIT - sponsoredWinners.size();
        List<RankedRoomCard> provenOrganicPool = organicRanked.stream()
                .filter(r -> safeInt(r.getReviewsCount()) > 0 || safeInt(r.getTotalBookingsCount()) > 0)
                .collect(Collectors.toList());
        List<RankedRoomCard> organicSource = provenOrganicPool.size() >= neededOrganic ? provenOrganicPool : organicRanked;

        List<RankedRoomCard> organicWinners = selectDiverseTopN(
                organicSource, neededOrganic, 1, 2, usedListingIdsInTop, usedPropertyIdsInTop
        ).stream()
                .map(c -> withSlotType(c, "ORGANIC", c.getRecommendReason(), c.getRecommendIcon()))
                .collect(Collectors.toList());

        // Interleave cleanly: [S1, O1, S2, O2] so Sponsored & Organic feel balanced and transparent
        List<RankedRoomCard> topPicks = new ArrayList<>(TOP_PICKS_LIMIT);
        int maxPairs = Math.max(sponsoredWinners.size(), organicWinners.size());
        for (int i = 0; i < maxPairs; i++) {
            if (i < sponsoredWinners.size()) topPicks.add(sponsoredWinners.get(i));
            if (i < organicWinners.size()) topPicks.add(organicWinners.get(i));
        }

        // Step 4: Build Shelf 2 — Hot Deals & Best Value (pure deal x Bayesian quality, NO boost buying)
        Set<Long> topPickListingIds = topPicks.stream().map(RankedRoomCard::getListingId).collect(Collectors.toSet());
        List<RankedRoomCard> dealCandidates = organicRanked.stream()
                .filter(r -> safeInt(r.getDiscountPercent()) >= 10)
                .sorted(Comparator
                        .comparingDouble((RankedRoomCard r) -> {
                            double disc = safeInt(r.getDiscountPercent());
                            double freshPenalty = topPickListingIds.contains(r.getListingId()) ? -12.0 : 0.0;
                            return (disc * 2.2) + (r.getBayesianRating() * 8.0) + (r.getOrganicScore() * 0.35) + freshPenalty;
                        }).reversed())
                .collect(Collectors.toList());
        List<RankedRoomCard> hotDeals = selectDiverseTopN(dealCandidates, HOT_DEALS_LIMIT, 1, 2, Collections.emptySet(), Collections.emptySet())
                .stream()
                .map(card -> withSlotType(
                        card,
                        "ORGANIC",
                        safeInt(card.getDiscountPercent()) >= 15
                                ? "Flash Deal -" + card.getDiscountPercent() + "%"
                                : "Ưu đãi hời -" + card.getDiscountPercent() + "%",
                        "fa-bolt"
                ))
                .collect(Collectors.toList());

        // Step 5: Build Shelf 3 — Curated Category Highlights (max 1 Sponsored + 3 Organic per category!)
        Map<String, List<RankedRoomCard>> categoryHighlights = new LinkedHashMap<>();
        Map<String, Integer> categoryCounts = new LinkedHashMap<>();
        for (String cat : List.of("HOTEL", "HOMESTAY", "RENTAL_HOUSE")) {
            List<RankedRoomCard> catOrganic = organicRanked.stream()
                    .filter(r -> cat.equalsIgnoreCase(r.getPropertyType()))
                    .collect(Collectors.toList());
            List<RankedRoomCard> catSponsored = sponsoredAuctionPool.stream()
                    .filter(r -> cat.equalsIgnoreCase(r.getPropertyType()))
                    .collect(Collectors.toList());
            categoryCounts.put(cat, catOrganic.size());

            List<RankedRoomCard> catPicked = new ArrayList<>();
            Set<Long> catUsedProps = new HashSet<>();
            Set<Long> catUsedListings = new HashSet<>();

            // At most 1 Sponsored Winner per category tab
            if (!catSponsored.isEmpty()) {
                RankedRoomCard topCatSp = withSlotType(
                        catSponsored.get(0),
                        "SPONSORED",
                        "PREPAID_PACKAGE".equalsIgnoreCase(catSponsored.get(0).getBoostMode()) ? "Tài trợ · Nổi bật" : "Đẩy Top OTA",
                        "PREPAID_PACKAGE".equalsIgnoreCase(catSponsored.get(0).getBoostMode()) ? "fa-gem" : "fa-rocket"
                );
                catPicked.add(topCatSp);
                if (topCatSp.getPropertyId() != null) catUsedProps.add(topCatSp.getPropertyId());
                catUsedListings.add(topCatSp.getListingId());
            }

            int rem = CATEGORY_SHELF_LIMIT - catPicked.size();
            List<RankedRoomCard> catOrgPick = selectDiverseTopN(catOrganic, rem, 1, 4, catUsedListings, catUsedProps);
            if (catOrgPick.size() < Math.min(rem, Math.max(0, catOrganic.size() - catPicked.size()))) {
                catOrgPick = selectDiverseTopN(catOrganic, rem, 2, 4, catUsedListings, Collections.emptySet());
            }
            catOrgPick.forEach(item -> catPicked.add(withSlotType(item, "ORGANIC", item.getRecommendReason(), item.getRecommendIcon())));
            categoryHighlights.put(cat, catPicked);
        }

        // Step 6: Build ALL active nationwide destinations + Top-4 Trending Destinations from REAL DB data
        List<TrendingDestinationItem> nationwideDestinations = buildTrendingDestinations(
                candidates, allProps, onlineListings, propMap, suspendedPropIds, allRooms, validRealBookings, activeBookings);
        List<TrendingDestinationItem> trendingDestinations = nationwideDestinations.stream()
                .limit(TRENDING_CITIES_LIMIT)
                .collect(Collectors.toList());

        // Step 6B: SmartSeason v1.0 — Dynamic 4-season editorial spotlight from live DB + Vietnam climatology
        SeasonalSpotlightPayload activeSeasonalSpotlight = seasonalDestinationRankingService
                .buildSeasonalSpotlight(nationwideDestinations, null, null, 4);
        Map<String, SeasonalSpotlightPayload> allSeasonsMap = new LinkedHashMap<>();
        for (String sk : SeasonalDestinationRankingService.SEASONS) {
            allSeasonsMap.put(sk, seasonalDestinationRankingService.buildSeasonalSpotlight(nationwideDestinations, sk, null, 4));
        }

        Set<Long> uniqueHomepageListings = new HashSet<>();
        topPicks.forEach(r -> uniqueHomepageListings.add(r.getListingId()));
        hotDeals.forEach(r -> uniqueHomepageListings.add(r.getListingId()));

        int totalAvailableRoomTypes = allScored.size();
        int curatedCount = uniqueHomepageListings.size();

        CatalogStats stats = CatalogStats.builder()
                .totalProperties(allProps.size())
                .totalOnlineRoomTypes(onlineListings.size())
                .totalAvailableRoomTypes(totalAvailableRoomTypes)
                .totalAvailablePhysicalRooms(totalAvailablePhysicalRooms)
                .homepageCuratedCount(curatedCount)
                .discoverableInSearchCount(Math.max(0, totalAvailableRoomTypes - curatedCount))
                .build();

        AuctionStats auctionStats = AuctionStats.builder()
                .activeBoostedCount(activeBoostedCount)
                .eligibleBoostedCount(eligibleBoostedCount)
                .maxSponsoredSlots(MAX_HOME_SPONSORED_SLOTS)
                .sponsoredSlotsFilled(sponsoredWinners.size())
                .organicSlotsFilled(organicWinners.size())
                .rotationWindowMinutes(ROTATION_WINDOW_MINUTES)
                .rotationRule("AdRank = Mức gói × Chất lượng × Xoay vòng công bằng 15 phút · Khóa cứng tối đa 2 Tài trợ / 2 Tự nhiên")
                .build();

        return HomeFeedResponseDTO.builder()
                .checkInDate(effectiveCheckIn)
                .checkOutDate(effectiveCheckOut)
                .nights(nights)
                .algorithmName("SmartRank v3.0")
                .algorithmSummary("Đấu giá chất lượng (AdRank = Gói × Chất lượng × Xoay vòng 15 phút) · Khóa cứng 50/50 (tối đa 2 Tài trợ + 2 Tự nhiên) · Chống spam 1 phòng/khách sạn")
                .personalizedForCity(!normalizedPrefCity.isEmpty() ? preferredCity.trim() : null)
                .catalogStats(stats)
                .auctionStats(auctionStats)
                .trendingDestinations(trendingDestinations)
                .nationwideDestinations(nationwideDestinations)
                .seasonalSpotlight(activeSeasonalSpotlight)
                .allSeasonsSpotlight(allSeasonsMap)
                .topPicks(topPicks)
                .hotDeals(hotDeals)
                .categoryHighlights(categoryHighlights)
                .categoryCounts(categoryCounts)
                .build();
    }

    /**
     * Dedicated SmartSeason v1.0 seasonal destination ranking endpoint.
     * Dynamically evaluates ALL active provinces in DB for the requested season/month (or current real month).
     */
    public SeasonalSpotlightPayload buildSeasonalSpotlightOnly(String season, Integer month, int limit) {
        HomeFeedResponseDTO feed = buildCuratedHomeFeed(null, null, 2, null, null);
        return seasonalDestinationRankingService.buildSeasonalSpotlight(
                feed.getNationwideDestinations(), season, month, limit);
    }

    /**
     * Search Boost-Power Sequential Ranking for /search:
     * 1. All actively boosted listings (unexpired) surface FIRST in strict descending order of Boost Power
     *    (strongest boost tier/package on top: PKG_30D > COMM_8 > PKG_15D > COMM_5 > PKG_7D > COMM_3 > Legacy Boost).
     * 2. Ties within the exact same boost power tier are ordered by real booking demand + Bayesian rating + organic quality.
     * 3. All non-boosted (organic) listings follow immediately after, ordered purely by real booking demand + organic quality.
     * Note: Filtering (city, dates, guests, propertyType, price, amenities, keyword) ALWAYS runs before ranking,
     * and explicit user sort choices (PRICE_ASC, PRICE_DESC, RATING_DESC, MOST_AVAILABLE) override this default order.
     */
    public List<AvailableRoomTypeDTO> rankSearchResultsWithQuota(
            List<AvailableRoomTypeDTO> items,
            Map<Long, MarketplaceListing> listingById) {
        return rankSearchResultsByBoostPower(items, listingById, Collections.emptyMap());
    }

    public List<AvailableRoomTypeDTO> rankSearchResultsByBoostPower(
            List<AvailableRoomTypeDTO> items,
            Map<Long, MarketplaceListing> listingById,
            Map<Long, Integer> realBookingsByPropertyId) {
        if (items == null || items.isEmpty()) return items;

        for (AvailableRoomTypeDTO dto : items) {
            MarketplaceListing ml = dto.getListingId() != null ? listingById.get(dto.getListingId()) : null;
            int avail = dto.getAvailableRoomsCount() != null ? dto.getAvailableRoomsCount() : 0;
            int propRealBookings = dto.getPropertyId() != null
                    ? realBookingsByPropertyId.getOrDefault(dto.getPropertyId(), 0)
                    : 0;

            boolean activeBoost = ml != null && isBoostCurrentlyActive(ml);
            double boostPower = activeBoost ? computeBoostPowerScore(ml) : 0.0;
            double organicScore = computeQuickOrganicScore(ml, avail) + (Math.log1p(propRealBookings) * 8.0);

            dto.setIsFeaturedBoosted(activeBoost);
            dto.setBoostMode(activeBoost ? (ml.getBoostMode() != null && !ml.getBoostMode().isBlank() ? ml.getBoostMode() : "LEGACY") : "NONE");
            dto.setBoostPackageCode(activeBoost ? ml.getBoostPackageCode() : null);
            dto.setBoostPowerScore(round1(boostPower));
            dto.setSearchRankScore(round1(organicScore));
            dto.setRealBookingsCount(propRealBookings);
        }

        if (items.size() <= 1) return items;

        List<AvailableRoomTypeDTO> sorted = new ArrayList<>(items);
        sorted.sort(Comparator
                .comparingDouble((AvailableRoomTypeDTO d) -> d.getBoostPowerScore() != null ? d.getBoostPowerScore() : 0.0).reversed()
                .thenComparing(Comparator.comparingDouble((AvailableRoomTypeDTO d) -> d.getSearchRankScore() != null ? d.getSearchRankScore() : 0.0).reversed())
                .thenComparing(Comparator.comparingInt((AvailableRoomTypeDTO d) -> d.getRealBookingsCount() != null ? d.getRealBookingsCount() : 0).reversed())
                .thenComparing(Comparator.comparingDouble((AvailableRoomTypeDTO d) -> d.getRating() != null ? d.getRating() : 0.0).reversed())
                .thenComparingLong(d -> d.getListingId() != null ? d.getListingId() : Long.MAX_VALUE));
        return sorted;
    }

    /**
     * Explicit Boost Power Tier Score (0..100+):
     * Clearly ranks hotels/listings by how strongly they are boosting on the platform:
     *   PKG_30D (599k)  -> 100.0 (+ tiny bonus if higher custom price)
     *   COMM_8 (+8%)    -> 92.0  (or dynamic scaling for custom >8%)
     *   PKG_15D (349k)  -> 80.0
     *   COMM_5 (+5%)    -> 72.0
     *   PKG_7D (199k)   -> 60.0
     *   COMM_3 (+3%)    -> 52.0
     *   Legacy featured -> 40.0
     *   Not boosted     -> 0.0
     */
    public double computeBoostPowerScore(MarketplaceListing l) {
        if (!isBoostCurrentlyActive(l)) return 0.0;
        String mode = l.getBoostMode() != null ? l.getBoostMode().trim().toUpperCase(Locale.ROOT) : "";
        String pkg = l.getBoostPackageCode() != null ? l.getBoostPackageCode().trim().toUpperCase(Locale.ROOT) : "";

        if ("PREPAID_PACKAGE".equals(mode)) {
            double base = switch (pkg) {
                case "PKG_30D" -> 100.0;
                case "PKG_15D" -> 80.0;
                case "PKG_7D" -> 60.0;
                default -> 70.0;
            };
            double price = l.getBoostPackagePrice() != null ? l.getBoostPackagePrice().doubleValue() : 0.0;
            // Allow higher paid custom packages to outrank standard ones seamlessly
            double priceBonus = price > 0 ? Math.min(8.0, price / 200_000.0) : 0.0;
            return base + priceBonus;
        }
        if ("COMMISSION_BOOST".equals(mode)) {
            int extra = safeInt(l.getBoostExtraCommissionPercent());
            if (extra <= 0) {
                if ("COMM_8".equals(pkg)) extra = 8;
                else if ("COMM_5".equals(pkg)) extra = 5;
                else if ("COMM_3".equals(pkg)) extra = 3;
                else extra = 5;
            }
            if (extra >= 8) return 92.0 + Math.min(12.0, (extra - 8) * 3.0);
            if (extra >= 5) return 72.0 + ((extra - 5) * 6.0);
            return 40.0 + (extra * 4.0); // COMM_3 -> 52.0
        }
        return 40.0; // Legacy featured boost
    }

    public double computeQuickOrganicScore(MarketplaceListing listing, int availableRoomsCount) {
        if (listing == null) return 0.0;
        double bayesian = computeBayesianRating(listing);
        double score = (bayesian - 3.5) * 20.0;
        score += Math.log1p(safeInt(listing.getTotalBookingsCount())) * 5.0;
        score += Math.log1p(safeInt(listing.getWishlistCount())) * 2.2;
        score += Math.log1p(safeInt(listing.getViewsCount())) * 0.9;
        score += Math.min(10.0, safeInt(listing.getDiscountPercent()) * 0.5);
        if (Boolean.TRUE.equals(listing.getInstantBooking())) score += 2.0;
        if (availableRoomsCount > 0 && availableRoomsCount <= 2) score += 2.5;
        return score;
    }

    public boolean isBoostCurrentlyActive(MarketplaceListing l) {
        if (l == null || !Boolean.TRUE.equals(l.getIsFeaturedBoosted())) return false;
        if ("PREPAID_PACKAGE".equalsIgnoreCase(l.getBoostMode()) && l.getBoostExpiresAt() != null) {
            return l.getBoostExpiresAt().isAfter(LocalDateTime.now());
        }
        return true;
    }

    /**
     * Bid multiplier representing willingness to pay / tier priority:
     * Higher tier gets stronger auction weight (higher Share-of-Voice) without letting trash beat great stays.
     */
    public double getBidMultiplier(MarketplaceListing l) {
        if (!isBoostCurrentlyActive(l)) return 1.0;
        String mode = l.getBoostMode() != null ? l.getBoostMode().toUpperCase(Locale.ROOT) : "";
        String pkg = l.getBoostPackageCode() != null ? l.getBoostPackageCode().toUpperCase(Locale.ROOT) : "";
        if ("PREPAID_PACKAGE".equals(mode)) {
            return switch (pkg) {
                case "PKG_7D" -> 1.12;
                case "PKG_30D" -> 1.35;
                default -> 1.22; // PKG_15D
            };
        }
        if ("COMMISSION_BOOST".equals(mode)) {
            int extra = safeInt(l.getBoostExtraCommissionPercent());
            if (extra >= 8 || "COMM_8".equals(pkg)) return 1.30;
            if (extra >= 5 || "COMM_5".equals(pkg)) return 1.18;
            return 1.08; // COMM_3
        }
        return 1.10; // Legacy featured boost
    }

    /**
     * Weighted Fair Rotation + Impression Pacing Multiplier (~0.85..1.15):
     * - Rotates equally-matched boosted listings cleanly every 15 minutes using a deterministic hash
     *   of (listingId, 15-min time bucket), preventing permanent monopoly.
     * - Applies gentle impression pacing penalty so boosted listings with fewer impressions surface sooner.
     */
    public double computeFairRotationMultiplier(MarketplaceListing l, long rotationBucket) {
        long id = l.getId() != null ? l.getId() : 1L;
        long mix = (id * 6364136223846793005L) ^ (rotationBucket * 1442695040888963407L);
        mix ^= (mix >>> 33);
        mix *= 0xff51afd7ed558ccdL;
        mix ^= (mix >>> 33);
        // Normalize to [0.0, 1.0]
        double unit = ((mix >>> 11) & 0x1FFFFFL) / (double) 0x1FFFFFL;
        // Rotation factor in [0.92, 1.12]
        double timeRotation = 0.92 + (unit * 0.20);
        // Impression pacing factor: reduces weight slightly if listing already received many impressions
        int impressions = safeInt(l.getBoostImpressionsCount());
        double pacing = 1.0 / (1.0 + 0.08 * Math.log1p(impressions));
        return timeRotation * pacing;
    }

    public double computeBayesianRating(MarketplaceListing l) {
        int reviews = safeInt(l.getReviewsCount());
        double rawRating = l.getRating() != null && l.getRating() > 0 ? l.getRating() : 4.5;
        return ((reviews * rawRating) + (BAYESIAN_MIN_REVIEWS * BAYESIAN_PRIOR_MEAN))
                / (reviews + BAYESIAN_MIN_REVIEWS);
    }

    private RankedRoomCard scoreCandidate(
            Candidate c,
            int maxBookings,
            int maxWishlist,
            int maxViews,
            Map<String, Double> medianPriceByType,
            Set<String> preferredCities,
            Set<String> preferredTypes,
            long rotationBucket) {

        MarketplaceListing l = c.listing;
        RoomType rt = c.roomType;

        // 1. Bayesian Rating Score (0..30)
        int reviews = safeInt(l.getReviewsCount());
        double rawRating = l.getRating() != null && l.getRating() > 0 ? l.getRating() : 4.5;
        double bayesian = computeBayesianRating(l);
        double ratingScore = clamp(((bayesian - 3.5) / 1.5) * 30.0, 0.0, 30.0);

        // 2. Conversion & Engagement Velocity (0..28)
        double bookingsPart = 16.0 * (Math.log1p(c.bookingsCount) / Math.log1p(maxBookings));
        double wishlistPart = 7.0 * (Math.log1p(c.wishlistCount) / Math.log1p(maxWishlist));
        double viewsPart = 5.0 * (Math.log1p(c.viewsCount) / Math.log1p(maxViews));
        double popularityScore = clamp(bookingsPart + wishlistPart + viewsPart, 0.0, 28.0);

        // 3. Deal & Price Attractiveness (0..17)
        int discount = safeInt(l.getDiscountPercent());
        double discountPart = Math.min(13.0, discount * 0.65);
        double median = medianPriceByType.getOrDefault(c.propertyType, 1_500_000.0);
        double priceVal = c.effectivePrice.doubleValue();
        double priceCompetitiveness = priceVal <= median ? 4.0
                : (priceVal <= median * 1.4 ? 2.0 : 0.5);
        double dealScore = clamp(discountPart + priceCompetitiveness, 0.0, 17.0);

        // 4. Content Completeness & Trust (0..15)
        String imageUrl = firstNonBlank(l.getImageUrl(), rt != null ? rt.getImageUrl() : null);
        String gallery = firstNonBlank(l.getGalleryImages(), rt != null ? rt.getGalleryImages() : null);
        String video = firstNonBlank(l.getVideoUrl(), rt != null ? rt.getVideoUrl() : null);
        String amenities = firstNonBlank(l.getAmenities(), rt != null ? rt.getAmenities() : null);
        String desc = firstNonBlank(l.getDescription(), rt != null ? rt.getDescription() : null);

        double trustScore = 0.0;
        if (!imageUrl.isEmpty()) trustScore += 3.0;
        if (!gallery.isEmpty()) trustScore += 2.0;
        if (!video.isEmpty()) trustScore += 2.0;
        if (amenities.split(",").length >= 3) trustScore += 2.0;
        if (desc.length() >= 35) trustScore += 2.0;
        if (Boolean.TRUE.equals(l.getInstantBooking())) trustScore += 2.0;
        if ("FREE_24H".equalsIgnoreCase(l.getCancellationPolicy())
                || "FLEXIBLE".equalsIgnoreCase(l.getCancellationPolicy())) {
            trustScore += 2.0;
        }
        trustScore = clamp(trustScore, 0.0, 15.0);

        // 5. Real-Time Availability & Scarcity Signal (0..10)
        double availScore = 4.0;
        if (c.freeCount <= 2) availScore += 4.5;
        else if (c.freeCount <= 5) availScore += 3.0;
        else availScore += 2.0;
        if (c.totalOfType > 0 && c.freeCount < c.totalOfType) availScore += 1.5;
        availScore = clamp(availScore, 0.0, 10.0);

        // 6. Soft User Context Personalization (0..10 bonus)
        double personalScore = 0.0;
        String normCity = normalizeCity(c.city);
        if (!normCity.isEmpty() && preferredCities.contains(normCity)) personalScore += 6.0;
        if (preferredTypes.contains(c.propertyType)) personalScore += 4.0;

        // PURE ORGANIC SCORE (0..100 — completely immune to boost inflation!)
        double organicScore = clamp(
                ratingScore + popularityScore + dealScore + trustScore + availScore + personalScore,
                0.0, 100.0
        );

        // QUALITY-ADJUSTED AD AUCTION SCORE (AdRank = OrganicQuality * BidMultiplier * FairRotation)
        boolean boostActive = isBoostCurrentlyActive(l);
        boolean passesQualityFloor = bayesian >= SPONSORED_MIN_BAYESIAN_RATING && trustScore >= SPONSORED_MIN_TRUST_SCORE;
        double adRankScore = 0.0;
        double boostEquivalentPts = 0.0;

        if (boostActive && passesQualityFloor) {
            double bidMult = getBidMultiplier(l);
            double fairRot = computeFairRotationMultiplier(l, rotationBucket);
            // AdRank combines real organic quality + bid multiplier + fair 15-min rotation
            adRankScore = organicScore * bidMult * fairRot;
            boostEquivalentPts = clamp((bidMult - 1.0) * 40.0, 0.0, 15.0);
        }

        // Human-readable reason badge for organic display
        String reason;
        String icon;
        if (personalScore >= 6.0) {
            reason = "Phù hợp điểm đến bạn tìm";
            icon = "fa-wand-magic-sparkles";
        } else if (c.bookingsCount >= 45) {
            reason = "Đặt nhiều nhất tuần";
            icon = "fa-fire";
        } else if (discount >= 15) {
            reason = "Deal nổi bật -" + discount + "%";
            icon = "fa-bolt";
        } else if (bayesian >= 4.82 && reviews >= 60) {
            reason = "Đánh giá xuất sắc";
            icon = "fa-award";
        } else if (c.wishlistCount >= 60) {
            reason = "Được yêu thích nhiều";
            icon = "fa-heart";
        } else {
            reason = "Đề xuất tự nhiên";
            icon = "fa-sparkles";
        }

        return RankedRoomCard.builder()
                .listingId(l.getId())
                .propertyId(l.getPropertyId())
                .propertyName(c.propertyName)
                .propertyType(c.propertyType)
                .city(c.city)
                .address(c.address)
                .roomTypeId(l.getRoomTypeId())
                .roomTypeName(c.roomTypeName)
                .title(l.getTitle() != null && !l.getTitle().isBlank() ? l.getTitle() : c.roomTypeName)
                .imageUrl(imageUrl.isEmpty() ? null : imageUrl)
                .galleryImages(gallery.isEmpty() ? null : gallery)
                .videoUrl(video.isEmpty() ? null : video)
                .amenities(amenities.isEmpty() ? null : amenities)
                .description(desc.isEmpty() ? null : desc)
                .areaSquareMeter(l.getAreaSquareMeter() != null ? l.getAreaSquareMeter() : (rt != null ? rt.getAreaSquareMeter() : 30.0))
                .maxOccupants(c.maxOcc)
                .otaPrice(l.getOtaPrice() != null ? l.getOtaPrice() : c.effectivePrice)
                .discountPercent(discount)
                .finalOnlinePrice(c.effectivePrice)
                .instantBooking(l.getInstantBooking())
                .cancellationPolicy(l.getCancellationPolicy())
                .rating(rawRating)
                .reviewsCount(reviews)
                .totalBookingsCount(c.bookingsCount)
                .viewsCount(c.viewsCount)
                .wishlistCount(c.wishlistCount)
                .rankBadge(l.getRankBadge())
                .isFeaturedBoosted(boostActive)
                .boostMode(boostActive ? (l.getBoostMode() != null ? l.getBoostMode() : "COMMISSION_BOOST") : "NONE")
                .isSponsored(boostActive && "PREPAID_PACKAGE".equalsIgnoreCase(l.getBoostMode()))
                .totalRoomsCount(c.totalOfType)
                .availableRoomsCount(c.freeCount)
                .smartScore(round1(organicScore))
                .organicScore(round1(organicScore))
                .adRankScore(round1(adRankScore))
                .bayesianRating(round2(bayesian))
                .slotType("ORGANIC")
                .recommendReason(reason)
                .recommendIcon(icon)
                .scoreBreakdown(ScoreBreakdown.builder()
                        .ratingScore(round1(ratingScore))
                        .popularityScore(round1(popularityScore))
                        .dealScore(round1(dealScore))
                        .trustScore(round1(trustScore))
                        .availabilityScore(round1(availScore))
                        .boostScore(round1(boostEquivalentPts))
                        .personalizationScore(round1(personalScore))
                        .build())
                .build();
    }

    private List<RankedRoomCard> selectDiverseTopN(
            List<RankedRoomCard> sortedPool,
            int limit,
            int maxPerProperty,
            int maxPerCity,
            Set<Long> excludeListingIds,
            Set<Long> excludePropertyIds) {

        List<RankedRoomCard> selected = new ArrayList<>();
        Map<Long, Integer> propCounts = new HashMap<>();
        Map<String, Integer> cityCounts = new HashMap<>();

        for (RankedRoomCard item : sortedPool) {
            if (selected.size() >= limit) break;
            if (excludeListingIds.contains(item.getListingId())) continue;
            if (item.getPropertyId() != null && excludePropertyIds.contains(item.getPropertyId())) continue;

            Long pId = item.getPropertyId();
            String cityKey = normalizeCity(item.getCity());
            int pCount = pId != null ? propCounts.getOrDefault(pId, 0) : 0;
            int cCount = !cityKey.isEmpty() ? cityCounts.getOrDefault(cityKey, 0) : 0;
            if (pCount >= maxPerProperty) continue;
            if (!cityKey.isEmpty() && cCount >= maxPerCity) continue;

            selected.add(item);
            if (pId != null) propCounts.put(pId, pCount + 1);
            if (!cityKey.isEmpty()) cityCounts.put(cityKey, cCount + 1);
        }

        if (selected.size() < limit) {
            Set<Long> pickedIds = selected.stream().map(RankedRoomCard::getListingId).collect(Collectors.toSet());
            for (RankedRoomCard item : sortedPool) {
                if (selected.size() >= limit) break;
                if (pickedIds.contains(item.getListingId()) || excludeListingIds.contains(item.getListingId())) continue;
                if (item.getPropertyId() != null && excludePropertyIds.contains(item.getPropertyId())) continue;

                Long pId = item.getPropertyId();
                int pCount = pId != null ? propCounts.getOrDefault(pId, 0) : 0;
                if (pCount >= maxPerProperty) continue;

                selected.add(item);
                pickedIds.add(item.getListingId());
                if (pId != null) propCounts.put(pId, pCount + 1);
            }
        }
        return selected;
    }

    private RankedRoomCard withSlotType(RankedRoomCard src, String slotType, String reason, String icon) {
        return RankedRoomCard.builder()
                .listingId(src.getListingId())
                .propertyId(src.getPropertyId())
                .propertyName(src.getPropertyName())
                .propertyType(src.getPropertyType())
                .city(src.getCity())
                .address(src.getAddress())
                .roomTypeId(src.getRoomTypeId())
                .roomTypeName(src.getRoomTypeName())
                .title(src.getTitle())
                .imageUrl(src.getImageUrl())
                .galleryImages(src.getGalleryImages())
                .videoUrl(src.getVideoUrl())
                .amenities(src.getAmenities())
                .description(src.getDescription())
                .areaSquareMeter(src.getAreaSquareMeter())
                .maxOccupants(src.getMaxOccupants())
                .otaPrice(src.getOtaPrice())
                .discountPercent(src.getDiscountPercent())
                .finalOnlinePrice(src.getFinalOnlinePrice())
                .instantBooking(src.getInstantBooking())
                .cancellationPolicy(src.getCancellationPolicy())
                .rating(src.getRating())
                .reviewsCount(src.getReviewsCount())
                .totalBookingsCount(src.getTotalBookingsCount())
                .viewsCount(src.getViewsCount())
                .wishlistCount(src.getWishlistCount())
                .rankBadge(src.getRankBadge())
                .isFeaturedBoosted(src.getIsFeaturedBoosted())
                .boostMode(src.getBoostMode())
                .isSponsored("SPONSORED".equals(slotType))
                .totalRoomsCount(src.getTotalRoomsCount())
                .availableRoomsCount(src.getAvailableRoomsCount())
                .smartScore(src.getSmartScore())
                .organicScore(src.getOrganicScore())
                .adRankScore(src.getAdRankScore())
                .bayesianRating(src.getBayesianRating())
                .slotType(slotType)
                .recommendReason(reason)
                .recommendIcon(icon)
                .scoreBreakdown(src.getScoreBreakdown())
                .build();
    }

    /**
     * SmartTrend v2.0 — Real-Data Trending Destinations Algorithm (Strictly Top 4).
     * Ranks destinations primarily by REAL confirmed/active/completed bookings in the `bookings` table:
     *  - 7-day booking surge & upcoming trips (highest recency weight)
     *  - 30-day booking momentum
     *  - Cumulative real booking count & distinct travelers (anti-spam)
     *  - Real occupancy heat (booked rooms / total rooms)
     *  - Logarithmic tie-breaker from wishlist/views/rating/supply so equal-booking cities rank cleanly
     */
    private List<TrendingDestinationItem> buildTrendingDestinations(
            List<Candidate> candidates,
            List<Property> allProps,
            List<MarketplaceListing> onlineListings,
            Map<Long, Property> propMap,
            Set<Long> suspendedPropIds,
            List<Room> allRooms,
            List<Booking> validRealBookings,
            List<Booking> activeBookings) {

        Map<String, List<Candidate>> candidatesByCity = new LinkedHashMap<>();
        Map<String, String> displayCityName = new HashMap<>();
        Map<String, Set<Long>> propsByCity = new LinkedHashMap<>();
        Map<String, List<MarketplaceListing>> listingsByCity = new HashMap<>();

        for (Property p : allProps) {
            if (p == null || p.getId() == null || suspendedPropIds.contains(p.getId())) continue;
            if (p.getCity() == null || p.getCity().isBlank()) continue;
            String key = normalizeCityKey(p.getCity());
            if (key.isEmpty()) continue;
            propsByCity.computeIfAbsent(key, k -> new LinkedHashSet<>()).add(p.getId());
            displayCityName.putIfAbsent(key, cleanCityDisplay(p.getCity()));
        }

        for (MarketplaceListing ml : onlineListings) {
            Property p = ml.getPropertyId() != null ? propMap.get(ml.getPropertyId()) : null;
            if (p == null || p.getCity() == null || p.getCity().isBlank()) continue;
            String key = normalizeCityKey(p.getCity());
            if (key.isEmpty()) continue;
            listingsByCity.computeIfAbsent(key, k -> new ArrayList<>()).add(ml);
            propsByCity.computeIfAbsent(key, k -> new LinkedHashSet<>()).add(p.getId());
            displayCityName.putIfAbsent(key, cleanCityDisplay(p.getCity()));
        }

        for (Candidate c : candidates) {
            if (c.city == null || c.city.isBlank()) continue;
            String key = normalizeCityKey(c.city);
            if (key.isEmpty()) continue;
            candidatesByCity.computeIfAbsent(key, k -> new ArrayList<>()).add(c);
            displayCityName.putIfAbsent(key, cleanCityDisplay(c.city));
        }

        // Aggregate REAL bookings from DB `bookings` table per city
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime cutoff7d = now.minusDays(7);
        LocalDateTime cutoff30d = now.minusDays(30);
        LocalDate today = LocalDate.now();
        LocalDate upcoming14d = today.plusDays(14);
        LocalDate upcoming30d = today.plusDays(30);

        Map<String, Integer> realTotalMap = new HashMap<>();
        Map<String, Integer> recent7dMap = new HashMap<>();
        Map<String, Integer> recent30dMap = new HashMap<>();
        Map<String, Set<String>> uniqueGuestsMap = new HashMap<>();

        for (Booking b : validRealBookings) {
            Property p = b.getPropertyId() != null ? propMap.get(b.getPropertyId()) : null;
            if (p == null || p.getCity() == null || p.getCity().isBlank()) continue;
            String key = normalizeCityKey(p.getCity());
            if (key.isEmpty()) continue;

            realTotalMap.merge(key, 1, Integer::sum);

            boolean is7d = (b.getCreatedAt() != null && !b.getCreatedAt().isBefore(cutoff7d))
                    || (b.getCheckInDate() != null && !b.getCheckInDate().isBefore(today.minusDays(7)) && !b.getCheckInDate().isAfter(upcoming14d));
            if (is7d) recent7dMap.merge(key, 1, Integer::sum);

            boolean is30d = (b.getCreatedAt() != null && !b.getCreatedAt().isBefore(cutoff30d))
                    || (b.getCheckInDate() != null && !b.getCheckInDate().isBefore(today.minusDays(30)) && !b.getCheckInDate().isAfter(upcoming30d));
            if (is30d) recent30dMap.merge(key, 1, Integer::sum);

            String guestKey = resolveBookingGuestKey(b);
            uniqueGuestsMap.computeIfAbsent(key, k -> new HashSet<>()).add(guestKey);
        }

        // Physical rooms & currently booked rooms per city for real occupancy heat
        Map<String, Integer> totalRoomsByCity = new HashMap<>();
        for (Room rm : allRooms) {
            Property p = rm.getPropertyId() != null ? propMap.get(rm.getPropertyId()) : null;
            if (p == null || suspendedPropIds.contains(p.getId()) || p.getCity() == null || p.getCity().isBlank()) continue;
            String key = normalizeCityKey(p.getCity());
            if (!key.isEmpty()) totalRoomsByCity.merge(key, 1, Integer::sum);
        }
        Map<String, Set<Long>> activeBookedRoomsByCity = new HashMap<>();
        for (Booking b : activeBookings) {
            if (b.getRoomId() == null) continue;
            Property p = b.getPropertyId() != null ? propMap.get(b.getPropertyId()) : null;
            if (p == null || suspendedPropIds.contains(p.getId()) || p.getCity() == null || p.getCity().isBlank()) continue;
            String key = normalizeCityKey(p.getCity());
            if (!key.isEmpty()) activeBookedRoomsByCity.computeIfAbsent(key, k -> new HashSet<>()).add(b.getRoomId());
        }

        Map<String, DestinationProfile> dbProfilesBySlug = new HashMap<>();
        try {
            for (DestinationProfile dp : destinationProfileRepository.findAll()) {
                if (dp.getCityKey() != null && !dp.getCityKey().isBlank()) {
                    dbProfilesBySlug.put(dp.getCityKey().trim().toLowerCase(Locale.ROOT), dp);
                }
            }
        } catch (Exception ignored) {
        }

        List<TrendingDestinationItem> list = new ArrayList<>();
        for (Map.Entry<String, Set<Long>> entry : propsByCity.entrySet()) {
            String key = entry.getKey();
            Set<Long> cityProps = entry.getValue();
            List<Candidate> availItems = candidatesByCity.getOrDefault(key, Collections.emptyList());
            List<MarketplaceListing> cityListings = listingsByCity.getOrDefault(key, Collections.emptyList());
            // Only surface cities that have at least 1 online listing or real booking
            if (cityListings.isEmpty() && realTotalMap.getOrDefault(key, 0) == 0) continue;

            String cityName = displayCityName.get(key);
            String slug = com.ecomer.productmanagement.controller.DestinationProfileController.toSlug(cityName);
            DestinationProfile dbProfile = dbProfilesBySlug.get(slug);
            if (dbProfile != null && Boolean.FALSE.equals(dbProfile.getIsActive())) {
                continue; // Admin closed this destination
            }
            if (dbProfile != null && dbProfile.getCityName() != null && !dbProfile.getCityName().isBlank()) {
                cityName = dbProfile.getCityName();
            }
            int totalFree = availItems.stream().mapToInt(c -> c.freeCount).sum();
            BigDecimal minPrice = availItems.stream()
                    .map(c -> c.effectivePrice)
                    .filter(Objects::nonNull)
                    .min(BigDecimal::compareTo)
                    .orElseGet(() -> cityListings.stream()
                            .map(ml -> ml.getFinalOnlinePrice() != null ? ml.getFinalOnlinePrice() : ml.getOtaPrice())
                            .filter(Objects::nonNull)
                            .min(BigDecimal::compareTo)
                            .orElse(BigDecimal.ZERO));

            int realTotal = realTotalMap.getOrDefault(key, 0);
            int recent7d = recent7dMap.getOrDefault(key, 0);
            int recent30d = recent30dMap.getOrDefault(key, 0);
            int uniqueGuests = uniqueGuestsMap.getOrDefault(key, Collections.emptySet()).size();

            int totalPhysRooms = totalRoomsByCity.getOrDefault(key, 0);
            int bookedPhysRooms = activeBookedRoomsByCity.getOrDefault(key, Collections.emptySet()).size();
            double occupancyRate = totalPhysRooms > 0 ? Math.min(1.0, (double) bookedPhysRooms / totalPhysRooms) : 0.0;

            int wishlistSum = cityListings.stream().mapToInt(l -> safeInt(l.getWishlistCount())).sum();
            int viewsSum = cityListings.stream().mapToInt(l -> safeInt(l.getViewsCount())).sum();
            double avgRating = cityListings.stream()
                    .filter(l -> l.getRating() != null && l.getRating() > 0)
                    .mapToDouble(MarketplaceListing::getRating)
                    .average()
                    .orElse(4.6);

            // Real Booking-Driven SmartTrend Score
            double bookingDemandScore = (recent7d * 35.0)
                    + (recent30d * 18.0)
                    + (realTotal * 14.0)
                    + (uniqueGuests * 9.0);
            double occupancyHeatScore = occupancyRate * 20.0;
            double engagementTieBreaker = Math.log1p(wishlistSum) * 2.5
                    + Math.log1p(viewsSum) * 0.8
                    + Math.log1p(cityProps.size()) * 3.0
                    + Math.max(0.0, avgRating - 4.0) * 3.0;
            double trendScore = bookingDemandScore + occupancyHeatScore + engagementTieBreaker;

            String coverImg = (dbProfile != null && dbProfile.getImageUrl() != null && !dbProfile.getImageUrl().isBlank())
                    ? dbProfile.getImageUrl()
                    : resolveCityImage(cityName);
            String subtitle = (dbProfile != null && dbProfile.getSlogan() != null && !dbProfile.getSlogan().isBlank())
                    ? dbProfile.getSlogan()
                    : resolveCityCaption(cityName);
            String regionVal = (dbProfile != null && dbProfile.getRegion() != null && !dbProfile.getRegion().isBlank())
                    ? dbProfile.getRegion()
                    : resolveCityRegion(cityName);
            String seasonLabel = dbProfile != null ? dbProfile.getSeasonLabel() : null;
            String highlights = dbProfile != null ? dbProfile.getHighlights() : null;

            list.add(TrendingDestinationItem.builder()
                    .city(cityName)
                    .region(regionVal)
                    .subtitle(subtitle)
                    .imageUrl(coverImg)
                    .seasonLabel(seasonLabel)
                    .highlights(highlights)
                    .propertyCount(cityProps.size())
                    .availableRoomTypesCount(availItems.size())
                    .totalAvailableRooms(totalFree)
                    .realBookingsCount(realTotal)
                    .recentBookings30d(recent30d)
                    .uniqueGuestsCount(uniqueGuests)
                    .minPrice(minPrice)
                    .trendScore(round1(trendScore))
                    .build());
        }

        list.sort(Comparator.comparingDouble(TrendingDestinationItem::getTrendScore).reversed()
                .thenComparing(Comparator.comparingInt(TrendingDestinationItem::getPropertyCount).reversed())
                .thenComparing(Comparator.comparingInt(TrendingDestinationItem::getRealBookingsCount).reversed())
                .thenComparing(Comparator.comparingInt(TrendingDestinationItem::getRecentBookings30d).reversed())
                .thenComparing(Comparator.comparingInt(TrendingDestinationItem::getUniqueGuestsCount).reversed()));

        for (int i = 0; i < list.size(); i++) {
            list.get(i).setRankPosition(i + 1);
        }
        return list;
    }

    private String resolveCityRegion(String cityName) {
        String key = normalizeCityKey(cityName);
        if (key.contains("ha noi") || key.contains("quang ninh") || key.contains("ha long")
                || key.contains("lao cai") || key.contains("sa pa") || key.contains("ninh binh")
                || key.contains("hai phong") || key.contains("cat ba") || key.contains("son la")
                || key.contains("cao bang") || key.contains("tuyen quang") || key.contains("bac ninh")
                || key.contains("phu tho") || key.contains("hung yen") || key.contains("lang son")
                || key.contains("thai nguyen") || key.contains("dien bien") || key.contains("lai chau")) {
            return "NORTH";
        }
        if (key.contains("hue") || key.contains("da nang") || key.contains("khanh hoa")
                || key.contains("nha trang") || key.contains("lam dong") || key.contains("da lat")
                || key.contains("thanh hoa") || key.contains("nghe an") || key.contains("ha tinh")
                || key.contains("quang tri") || key.contains("quang binh") || key.contains("quang ngai")
                || key.contains("gia lai") || key.contains("quy nhon") || key.contains("binh dinh")
                || key.contains("dak lak") || key.contains("phu yen") || key.contains("hoi an")
                || key.contains("quang nam") || key.contains("binh thuan")) {
            return "CENTRAL";
        }
        return "SOUTH";
    }

    private String resolveBookingGuestKey(Booking b) {
        if (b.getCustomerEmail() != null && !b.getCustomerEmail().isBlank()) {
            return "email:" + b.getCustomerEmail().trim().toLowerCase(Locale.ROOT);
        }
        if (b.getCustomerPhone() != null && !b.getCustomerPhone().isBlank()) {
            return "phone:" + b.getCustomerPhone().replaceAll("\\s+", "");
        }
        if (b.getCustomerId() != null) {
            return "cid:" + b.getCustomerId();
        }
        return "bid:" + b.getId();
    }

    private String normalizeCityKey(String raw) {
        if (raw == null) return "";
        String cleaned = raw.trim().replaceAll("(?i)^(thành phố|tp\\.?|tỉnh)\\s+", "").trim();
        String ascii = Normalizer.normalize(cleaned, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D')
                .toLowerCase(Locale.ROOT)
                .replaceAll("\\s+", " ")
                .trim();
        return ascii;
    }

    private String resolveCityCaption(String cityName) {
        String key = normalizeCityKey(cityName);
        if (key.contains("ha noi")) return "Nghìn năm văn hiến & nét thanh lịch phố cổ";
        if (key.contains("hue")) return "Cố đô trầm mặc bên dòng Hương Giang thơ mộng";
        if (key.contains("da nang")) return "Thành phố biển năng động & cầu Rồng rực rỡ";
        if (key.contains("lam dong") || key.contains("da lat")) return "Cao nguyên sương mù & đồi thông lộng gió";
        if (key.contains("ho chi minh") || key.contains("sai gon") || key.contains("hcm")) return "Nhịp sống hiện đại giữa lòng phương Nam";
        if (key.contains("khanh hoa") || key.contains("nha trang")) return "Vịnh biển ngọc bích & nắng vàng rực rỡ";
        if (key.contains("quang ninh") || key.contains("ha long")) return "Kỳ quan di sản giữa vịnh xanh hùng vĩ";
        if (key.contains("phu quoc") || key.contains("kien giang")) return "Đảo ngọc hoàng hôn & nghỉ dưỡng riêng tư";
        if (key.contains("an giang")) return "Miền sông nước hữu tình & bình yên đất Chín Rồng";
        if (key.contains("hoi an") || key.contains("quang nam")) return "Phố cổ đèn lồng & nhịp sống an yên";
        if (key.contains("lao cai") || key.contains("sa pa") || key.contains("sapa")) return "Thị trấn trong mây giữa núi rừng Tây Bắc";
        if (key.contains("ba ria") || key.contains("vung tau")) return "Gió biển cuối tuần & khoảnh khắc thư thái";
        if (key.contains("binh thuan") || key.contains("phan thiet") || key.contains("mui ne")) return "Đồi cát nắng gió & thiên đường biển xanh";
        if (key.contains("ninh binh")) return "Non nước hữu tình & di sản Tràng An";
        if (key.contains("can tho")) return "Chợ nổi miền Tây & nét hiền hòa sông Hậu";
        if (key.contains("hai phong") || key.contains("cat ba")) return "Thành phố hoa phượng đỏ & vịnh Lan Hạ";
        if (key.contains("phu yen") || key.contains("quy nhon") || key.contains("binh dinh") || key.contains("gia lai")) return "Bờ biển nguyên sơ & cao nguyên xanh lộng gió";
        if (key.contains("son la") || key.contains("moc chau")) return "Đồi chè xanh ngát & thảo nguyên sương sớm";
        if (key.contains("cao bang")) return "Thác Bản Giốc hùng vĩ & non nước biên cương";
        if (key.contains("tuyen quang")) return "Cao nguyên đá trùng điệp & mùa hoa tam giác mạch";
        if (key.contains("bac ninh")) return "Miền quan họ trù phú & giao thương hiện đại";
        if (key.contains("phu tho")) return "Đất Tổ linh thiêng & suối khoáng nóng thư giãn";
        if (key.contains("thanh hoa")) return "Ruộng bậc thang Pù Luông & bãi biển Sầm Sơn";
        if (key.contains("nghe an")) return "Biển Cửa Lò êm dịu & quê hương đậm nghĩa tình";
        if (key.contains("quang tri") || key.contains("quang binh")) return "Vương quốc hang động Phong Nha & biển Nhật Lệ";
        if (key.contains("quang ngai")) return "Rừng thông Măng Đen se lạnh & đảo ngọc Lý Sơn";
        if (key.contains("dak lak")) return "Hương cà phê đại ngàn & bờ biển Gành Đá Đĩa";
        if (key.contains("dong nai")) return "Hồ Trị An bình yên & nghỉ dưỡng xanh gần Sài Gòn";
        if (key.contains("tay ninh")) return "Đỉnh núi Bà Đen hùng vĩ & hành trình an nhiên";
        if (key.contains("dong thap")) return "Làng hoa Sa Đéc rực rỡ & miệt vườn sông nước";
        if (key.contains("ca mau")) return "Đất Mũi cực Nam & rừng ngập mặn nguyên sinh";
        return "Điểm dừng chân nghỉ dưỡng đầy cảm hứng";
    }

    private String resolveCityImage(String cityName) {
        String slug = com.ecomer.productmanagement.controller.DestinationProfileController.toSlug(cityName);
        if (!slug.isEmpty()) {
            return "http://localhost:8080/api/v1/media/images/destinations/" + slug + ".jpg";
        }
        return "http://localhost:8080/api/v1/media/images/destinations/ha-noi.jpg";
    }

    private Map<String, Double> computeMedianPricesByType(List<Candidate> candidates) {
        Map<String, List<Double>> grouped = new HashMap<>();
        for (Candidate c : candidates) {
            grouped.computeIfAbsent(c.propertyType, k -> new ArrayList<>()).add(c.effectivePrice.doubleValue());
        }
        Map<String, Double> medians = new HashMap<>();
        for (Map.Entry<String, List<Double>> e : grouped.entrySet()) {
            List<Double> prices = e.getValue();
            Collections.sort(prices);
            int n = prices.size();
            double med = (n % 2 == 1) ? prices.get(n / 2) : (prices.get(n / 2 - 1) + prices.get(n / 2)) / 2.0;
            medians.put(e.getKey(), med);
        }
        return medians;
    }

    private List<Room> findPhysicalRoomsForType(List<Room> allRooms, Long propertyId, Long roomTypeId, String roomTypeName) {
        return allRooms.stream()
                .filter(rm -> propertyId == null || propertyId.equals(rm.getPropertyId()))
                .filter(rm -> (roomTypeId != null && roomTypeId.equals(rm.getRoomTypeId()))
                        || (roomTypeName != null && rm.getRoomType() != null && rm.getRoomType().equalsIgnoreCase(roomTypeName)))
                .collect(Collectors.toList());
    }

    private boolean isRoomAvailableForRange(Room room, List<Booking> activeRoomBookings, LocalDate checkIn, LocalDate checkOut) {
        if (room == null) return false;
        String status = room.getStatus() != null ? room.getStatus().toUpperCase(Locale.ROOT) : "AVAILABLE";
        if ("MAINTENANCE".equals(status)) return false;

        for (Booking b : activeRoomBookings) {
            LocalDate bStart = b.getCheckInDate();
            if (bStart == null) continue;
            LocalDate bEnd = b.getCheckOutDate() != null ? b.getCheckOutDate() : bStart.plusDays(1);
            if (bStart.isBefore(checkOut) && bEnd.isAfter(checkIn)) return false;
        }

        LocalDate today = LocalDate.now();
        boolean includesToday = !checkIn.isAfter(today) && checkOut.isAfter(today);
        if (includesToday && activeRoomBookings.isEmpty() && ("OCCUPIED".equals(status) || "CLEANING".equals(status))) {
            return false;
        }
        return true;
    }

    private String normalizePropertyType(String raw) {
        if (raw == null || raw.isBlank()) return "HOTEL";
        return raw.trim().toUpperCase(Locale.ROOT);
    }

    private String normalizeCity(String raw) {
        if (raw == null) return "";
        return raw.trim()
                .replaceAll("(?i)^(thành phố|tp\\.?|tỉnh)\\s+", "")
                .toLowerCase(Locale.ROOT)
                .trim();
    }

    private String cleanCityDisplay(String raw) {
        if (raw == null) return "";
        return raw.trim().replaceAll("(?i)^(Thành phố|TP\\.?)\\s+", "").trim();
    }

    private Set<Long> parseLongSet(String csv) {
        if (csv == null || csv.isBlank()) return Collections.emptySet();
        Set<Long> set = new HashSet<>();
        for (String part : csv.split(",")) {
            try {
                String clean = part.trim();
                if (!clean.isEmpty()) set.add(Long.parseLong(clean));
            } catch (NumberFormatException ignored) {}
        }
        return set;
    }

    private String firstNonBlank(String a, String b) {
        if (a != null && !a.isBlank()) return a.trim();
        if (b != null && !b.isBlank()) return b.trim();
        return "";
    }

    private int safeInt(Integer v) {
        return v != null ? v : 0;
    }

    private double clamp(double val, double min, double max) {
        return Math.max(min, Math.min(max, val));
    }

    private double round1(double val) {
        return Math.round(val * 10.0) / 10.0;
    }

    private double round2(double val) {
        return Math.round(val * 100.0) / 100.0;
    }

    private record Candidate(
            MarketplaceListing listing,
            Property property,
            RoomType roomType,
            String propertyName,
            String propertyType,
            String city,
            String address,
            String roomTypeName,
            int maxOcc,
            BigDecimal effectivePrice,
            int totalOfType,
            int freeCount,
            int bookingsCount,
            int wishlistCount,
            int viewsCount
    ) {}
}
