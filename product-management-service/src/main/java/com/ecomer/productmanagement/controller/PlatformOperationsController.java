package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.entity.Booking;
import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.entity.PromotionVoucher;
import com.ecomer.productmanagement.repository.BookingRepository;
import com.ecomer.productmanagement.repository.PromotionVoucherRepository;
import com.ecomer.productmanagement.repository.PropertyRepository;
import com.ecomer.productmanagement.repository.RoomRepository;
import com.ecomer.productmanagement.service.PlatformTrafficService;
import jakarta.annotation.PostConstruct;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Provides:
 * 1. Real DB-backed public voucher discovery, validation & status toggling
 * 2. Real DB-aggregated Platform Analytics Summary for Super Admin Dashboard
 */
@Slf4j
@RestController
@RequestMapping("/stay-manager")
@RequiredArgsConstructor
public class PlatformOperationsController {

    private final PromotionVoucherRepository voucherRepo;
    private final BookingRepository bookingRepo;
    private final PropertyRepository propertyRepo;
    private final RoomRepository roomRepo;
    private final PlatformTrafficService platformTrafficService;

    @PostConstruct
    public void seedDefaultPlatformVouchersIfEmpty() {
        try {
            List<PromotionVoucher> existing = voucherRepo.findAll();
            boolean changed = false;
            for (PromotionVoucher v : existing) {
                if (v.getGeoScopeType() == null || v.getTargetFeature() == null || v.getCampaignName() == null) {
                    if (v.getCampaignName() == null || v.getCampaignName().isBlank()) {
                        v.setCampaignName(v.getAppliedTargetDisplay() != null ? v.getAppliedTargetDisplay() : "Chiến dịch " + v.getCode());
                    }
                    if (v.getTargetFeature() == null || v.getTargetFeature().isBlank()) v.setTargetFeature("ALL_FEATURES");
                    if (v.getGeoScopeType() == null || v.getGeoScopeType().isBlank()) v.setGeoScopeType("ALL_VIETNAM");
                    if (v.getTargetPropertyTypes() == null || v.getTargetPropertyTypes().isBlank()) v.setTargetPropertyTypes("ALL");
                    v.setAppliedTargetDisplay(com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.buildHumanScopeLabel(v));
                    changed = true;
                }
            }
            if (changed) {
                voucherRepo.saveAll(existing);
            }

            // Seed rich regional & feature-specific campaigns if missing
            seedIfAbsent(PromotionVoucher.builder()
                    .campaignName("Ưu Đãi Toàn Quốc SmartStay (Apply All)")
                    .description("Áp dụng cho toàn bộ tính năng và toàn bộ tỉnh/thành trên hệ thống.")
                    .code("SMARTSTAY10")
                    .discountPercent(10)
                    .minBookingValue(BigDecimal.valueOf(500000))
                    .maxDiscount(BigDecimal.valueOf(300000))
                    .validFrom("2026-01-01")
                    .validUntil("2026-12-31")
                    .usageLimitType("LIMITED")
                    .maxUsageCount(500)
                    .usedCount(12)
                    .status("ACTIVE")
                    .scopeType("ALL_ROOMS")
                    .targetFeature("ALL_FEATURES")
                    .geoScopeType("ALL_VIETNAM")
                    .targetPropertyTypes("ALL")
                    .build());

            seedIfAbsent(PromotionVoucher.builder()
                    .campaignName("Biển Xanh Miền Trung — Đà Nẵng, Huế & Khánh Hoà")
                    .description("Chiến dịch kích cầu đặt phòng nghỉ dưỡng tại Đà Nẵng, Huế và Khánh Hoà.")
                    .code("MIENTRUNG20")
                    .discountPercent(20)
                    .minBookingValue(BigDecimal.valueOf(1200000))
                    .maxDiscount(BigDecimal.valueOf(600000))
                    .validFrom("2026-01-01")
                    .validUntil("2026-12-31")
                    .usageLimitType("LIMITED")
                    .maxUsageCount(300)
                    .usedCount(28)
                    .status("ACTIVE")
                    .scopeType("ALL_ROOMS")
                    .targetFeature("ROOM_BOOKING")
                    .geoScopeType("BY_PROVINCE")
                    .targetProvinceCodes("48,46,56")
                    .targetProvinceNames("Đà Nẵng,Huế,Khánh Hoà")
                    .targetPropertyTypes("HOTEL,RESORT,VILLA")
                    .build());

            seedIfAbsent(PromotionVoucher.builder()
                    .campaignName("Khám Phá Miền Bắc — Flash Sale Cuối Tuần")
                    .description("Giảm giá Flash Sale cuối tuần cho toàn bộ cơ sở khu vực Miền Bắc.")
                    .code("BACFLASH15")
                    .discountPercent(15)
                    .minBookingValue(BigDecimal.valueOf(800000))
                    .maxDiscount(BigDecimal.valueOf(450000))
                    .validFrom("2026-01-01")
                    .validUntil("2026-12-31")
                    .usageLimitType("LIMITED")
                    .maxUsageCount(250)
                    .usedCount(19)
                    .status("ACTIVE")
                    .scopeType("ALL_ROOMS")
                    .targetFeature("FLASH_DEAL")
                    .geoScopeType("BY_REGION")
                    .targetRegions("NORTH")
                    .targetPropertyTypes("ALL")
                    .build());

            seedIfAbsent(PromotionVoucher.builder()
                    .campaignName("Thuê Dài Hạn Miền Nam — TP.HCM & Cần Thơ")
                    .description("Hỗ trợ ưu đãi hợp đồng thuê dài hạn tại khu vực Miền Nam.")
                    .code("LEASE_NAM12")
                    .discountPercent(12)
                    .minBookingValue(BigDecimal.valueOf(3000000))
                    .maxDiscount(BigDecimal.valueOf(1200000))
                    .validFrom("2026-01-01")
                    .validUntil("2026-12-31")
                    .usageLimitType("LIMITED")
                    .maxUsageCount(150)
                    .usedCount(7)
                    .status("ACTIVE")
                    .scopeType("ALL_ROOMS")
                    .targetFeature("LONG_TERM_LEASE")
                    .geoScopeType("BY_REGION")
                    .targetRegions("SOUTH")
                    .targetPropertyTypes("RENTAL_HOUSE,HOMESTAY")
                    .build());

            seedIfAbsent(PromotionVoucher.builder()
                    .campaignName("Combo Dịch Vụ Đưa Đón & Spa Toàn Quốc")
                    .description("Giảm 25% cho các dịch vụ phụ trợ (đưa đón sân bay, ăn sáng, spa) trên toàn quốc.")
                    .code("SERVICE25")
                    .discountPercent(25)
                    .minBookingValue(BigDecimal.valueOf(300000))
                    .maxDiscount(BigDecimal.valueOf(250000))
                    .validFrom("2026-01-01")
                    .validUntil("2026-12-31")
                    .usageLimitType("LIMITED")
                    .maxUsageCount(400)
                    .usedCount(34)
                    .status("ACTIVE")
                    .scopeType("ALL_ROOMS")
                    .targetFeature("SERVICE_ADDON")
                    .geoScopeType("ALL_VIETNAM")
                    .targetPropertyTypes("ALL")
                    .build());
            seedIfAbsent(PromotionVoucher.builder()
                    .campaignName("Đặc Quyền Hội Viên VIP Club — Giảm 20% Toàn Sàn")
                    .description("Ưu đãi độc quyền dành riêng cho thành viên từ hạng VIP Bạc (Silver) trở lên.")
                    .code("VIPCLUB20")
                    .discountPercent(20)
                    .minBookingValue(BigDecimal.valueOf(800000))
                    .maxDiscount(BigDecimal.valueOf(800000))
                    .validFrom("2026-01-01")
                    .validUntil("2026-12-31")
                    .usageLimitType("LIMITED")
                    .maxUsageCount(500)
                    .usedCount(14)
                    .status("ACTIVE")
                    .scopeType("ALL_ROOMS")
                    .targetFeature("VIP_LOYALTY")
                    .geoScopeType("ALL_VIETNAM")
                    .targetPropertyTypes("ALL")
                    .build());
        } catch (Exception e) {
            log.warn("[VOUCHERS] Initial seed skipped: {}", e.getMessage());
        }
    }

    private void seedIfAbsent(PromotionVoucher v) {
        if (voucherRepo.findByCode(v.getCode()).isEmpty()) {
            v.setAppliedTargetDisplay(com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.buildHumanScopeLabel(v));
            voucherRepo.save(v);
        }
    }

    // =========================================================================
    // 1. REAL PUBLIC VOUCHERS, GEO/FEATURE VALIDATION & STATUS TOGGLE
    // =========================================================================

    @GetMapping("/vouchers/public")
    public ResponseEntity<List<PromotionVoucher>> getPublicActiveVouchers(
            @RequestParam(required = false) Long propertyId,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String featureType) {
        LocalDate today = LocalDate.now();
        Property prop = propertyId != null ? propertyRepo.findById(propertyId).orElse(null) : null;
        String effectiveCity = (city != null && !city.isBlank()) ? city : (prop != null ? prop.getCity() : null);
        String effectiveAddress = prop != null ? prop.getAddress() : null;
        String effectivePropType = prop != null ? prop.getPropertyType() : null;

        List<PromotionVoucher> active = voucherRepo.findByStatusIgnoreCase("ACTIVE").stream()
                .filter(v -> com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesProperty(v, propertyId))
                .filter(v -> !isExpired(v, today))
                .filter(v -> !isDepleted(v))
                .filter(v -> com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesGeography(v, effectiveCity, effectiveAddress))
                .filter(v -> com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesFeature(v, featureType))
                .filter(v -> com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesPropertyType(v, effectivePropType))
                .toList();
        return ResponseEntity.ok(active);
    }

    @PostMapping("/vouchers/vip-redeem")
    public ResponseEntity<PromotionVoucher> createVipRedeemedVoucher(@RequestBody Map<String, Object> body) {
        String code = body.get("code") != null ? String.valueOf(body.get("code")).trim().toUpperCase() : ("VIP-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        int discountPercent = body.get("discountPercent") instanceof Number n ? n.intValue() : 15;
        long maxDiscount = body.get("maxDiscount") instanceof Number n ? n.longValue() : 200000L;
        long minBooking = body.get("minBookingValue") instanceof Number n ? n.longValue() : 500000L;
        String username = body.get("username") != null ? String.valueOf(body.get("username")) : "VIP";

        LocalDate today = LocalDate.now();
        PromotionVoucher voucher = PromotionVoucher.builder()
                .campaignName("Voucher Đổi Điểm VIP (" + username + ")")
                .description("Mã giảm giá cá nhân được đổi từ điểm thưởng SmartStay VIP Club (1 lượt dùng).")
                .code(code)
                .discountPercent(discountPercent)
                .minBookingValue(BigDecimal.valueOf(minBooking))
                .maxDiscount(BigDecimal.valueOf(maxDiscount))
                .validFrom(today.toString())
                .validUntil(today.plusDays(90).toString())
                .usageLimitType("LIMITED")
                .maxUsageCount(1)
                .usedCount(0)
                .status("ACTIVE")
                .scopeType("ALL_ROOMS")
                .targetFeature("VIP_LOYALTY")
                .geoScopeType("ALL_VIETNAM")
                .targetPropertyTypes("ALL")
                .appliedTargetDisplay("Khách hàng VIP · Toàn quốc (Apply All)")
                .stackableWithVip(true)
                .build();
        return ResponseEntity.ok(voucherRepo.save(voucher));
    }

    @PostMapping("/vouchers/validate")
    public ResponseEntity<Map<String, Object>> validateVoucher(@RequestBody Map<String, Object> body) {
        String code = body.get("code") != null ? String.valueOf(body.get("code")).trim().toUpperCase() : "";
        BigDecimal bookingAmount = body.get("bookingAmount") instanceof Number n
                ? BigDecimal.valueOf(n.doubleValue()) : BigDecimal.ZERO;
        Long propertyId = body.get("propertyId") instanceof Number n ? n.longValue() : null;
        String cityParam = body.get("city") != null ? String.valueOf(body.get("city")).trim() : null;
        String featureType = body.get("featureType") != null ? String.valueOf(body.get("featureType")).trim() : "ROOM_BOOKING";
        String userVipTier = body.get("userVipTier") != null ? String.valueOf(body.get("userVipTier")).trim().toUpperCase() : "MEMBER";

        if (code.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("valid", false, "message", "Vui lòng nhập mã khuyến mãi!"));
        }

        Optional<PromotionVoucher> opt = voucherRepo.findByCode(code);
        if (opt.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("valid", false, "message", "Mã voucher \"" + code + "\" không tồn tại!"));
        }
        PromotionVoucher v = opt.get();
        if (!"ACTIVE".equalsIgnoreCase(v.getStatus())) {
            return ResponseEntity.badRequest().body(Map.of("valid", false, "message", "Mã voucher \"" + code + "\" hiện không hoạt động (" + v.getStatus() + ")."));
        }
        if (isExpired(v, LocalDate.now())) {
            return ResponseEntity.badRequest().body(Map.of("valid", false, "message", "Mã voucher \"" + code + "\" đã hết hạn sử dụng."));
        }
        if (isDepleted(v)) {
            return ResponseEntity.badRequest().body(Map.of("valid", false, "message", "Mã voucher \"" + code + "\" đã hết lượt sử dụng."));
        }
        if (!com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesProperty(v, propertyId)) {
            String targetHotels = v.getTargetPropertyNames() != null && !v.getTargetPropertyNames().isBlank()
                    ? v.getTargetPropertyNames()
                    : "cơ sở được chỉ định";
            return ResponseEntity.badRequest().body(Map.of(
                    "valid", false,
                    "message", "Mã voucher \"" + code + "\" chỉ áp dụng cho cơ sở lưu trú: " + targetHotels + "."
            ));
        }

        Property prop = propertyId != null ? propertyRepo.findById(propertyId).orElse(null) : null;
        String effectiveCity = (cityParam != null && !cityParam.isBlank()) ? cityParam : (prop != null ? prop.getCity() : null);
        String effectiveAddress = prop != null ? prop.getAddress() : null;
        String effectivePropType = prop != null ? prop.getPropertyType() : null;

        if (!com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesFeature(v, featureType)) {
            String expectedFeat = com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.getFeatureLabel(v.getTargetFeature());
            return ResponseEntity.badRequest().body(Map.of(
                    "valid", false,
                    "message", "Mã \"" + code + "\" chỉ áp dụng cho tính năng: " + expectedFeat + "."
            ));
        }

        if ("VIP_LOYALTY".equalsIgnoreCase(v.getTargetFeature())
                && ("MEMBER".equalsIgnoreCase(userVipTier) || userVipTier.isBlank())) {
            return ResponseEntity.badRequest().body(Map.of(
                    "valid", false,
                    "message", "Mã \"" + code + "\" chỉ dành riêng cho Thành viên VIP (từ hạng VIP Bạc trở lên). Hãy nâng hạng VIP trong Hồ sơ cá nhân!"
            ));
        }

        if (!com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesGeography(v, effectiveCity, effectiveAddress)) {
            String scopeLabel = com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.buildHumanScopeLabel(v);
            return ResponseEntity.badRequest().body(Map.of(
                    "valid", false,
                    "message", "Mã \"" + code + "\" chỉ áp dụng cho phạm vi: " + scopeLabel
                            + (effectiveCity != null ? " (cơ sở hiện tại thuộc " + effectiveCity + ")." : ".")
            ));
        }

        if (!com.ecomer.productmanagement.util.VietnamGeoRegionMatcher.matchesPropertyType(v, effectivePropType)) {
            return ResponseEntity.badRequest().body(Map.of(
                    "valid", false,
                    "message", "Mã \"" + code + "\" chỉ áp dụng cho loại hình cơ sở: " + v.getTargetPropertyTypes() + "."
            ));
        }

        BigDecimal minVal = v.getMinBookingValue() != null ? v.getMinBookingValue() : BigDecimal.ZERO;
        if (bookingAmount.compareTo(minVal) < 0) {
            return ResponseEntity.badRequest().body(Map.of(
                    "valid", false,
                    "message", String.format("Mã \"%s\" yêu cầu giá trị tối thiểu %,dđ.", code, minVal.longValue())
            ));
        }

        BigDecimal pct = BigDecimal.valueOf(v.getDiscountPercent() != null ? v.getDiscountPercent() : 0);
        BigDecimal rawDiscount = bookingAmount.multiply(pct).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
        BigDecimal maxDisc = v.getMaxDiscount() != null && v.getMaxDiscount().compareTo(BigDecimal.ZERO) > 0
                ? v.getMaxDiscount() : rawDiscount;
        BigDecimal finalDiscount = rawDiscount.min(maxDisc);

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("valid", true);
        res.put("voucher", v);
        res.put("stackableWithVip", v.isEffectiveStackableWithVip());
        res.put("discountAmount", finalDiscount);
        res.put("message", String.format("Áp dụng thành công mã %s — Giảm %,dđ!", v.getCode(), finalDiscount.longValue()));
        return ResponseEntity.ok(res);
    }

    @PutMapping("/vouchers/{id}/status")
    public ResponseEntity<PromotionVoucher> updateVoucherStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        PromotionVoucher v = voucherRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mã voucher #" + id));
        String status = body.get("status") != null ? body.get("status").trim().toUpperCase() : "ACTIVE";
        if (!Set.of("ACTIVE", "SCHEDULED", "PAUSED", "UPCOMING", "EXPIRED", "DEPLETED").contains(status)) {
            throw new IllegalArgumentException("Trạng thái voucher không hợp lệ: " + status);
        }
        v.setStatus(status);
        return ResponseEntity.ok(voucherRepo.save(v));
    }

    // =========================================================================
    // 2. REAL DB-BACKED TRAFFIC TRACKER & PLATFORM ANALYTICS SUMMARY
    // =========================================================================

    @PostMapping("/public/traffic/track")
    public ResponseEntity<Map<String, Object>> trackPageVisit(
            @RequestBody(required = false) Map<String, Object> body,
            HttpServletRequest request) {
        String path = body != null && body.get("path") != null ? String.valueOf(body.get("path")) : "/";
        String pageType = body != null && body.get("pageType") != null ? String.valueOf(body.get("pageType")) : null;
        String visitorId = body != null && body.get("visitorId") != null ? String.valueOf(body.get("visitorId")) : null;
        String deviceType = body != null && body.get("deviceType") != null ? String.valueOf(body.get("deviceType")) : null;
        if (deviceType == null || deviceType.isBlank()) {
            String ua = request != null ? request.getHeader("User-Agent") : "";
            deviceType = ua != null ? ua : "DESKTOP";
        }
        return ResponseEntity.ok(platformTrafficService.recordPageVisit(path, pageType, visitorId, deviceType));
    }

    @GetMapping("/reports/platform-summary")
    public ResponseEntity<Map<String, Object>> getPlatformAnalyticsSummary() {
        List<Property> allProps = propertyRepo.findAll();
        List<Booking> allBookings = bookingRepo.findAll();
        long totalRooms = roomRepo.count();

        Map<Long, Property> propById = allProps.stream()
                .collect(Collectors.toMap(Property::getId, p -> p, (a, b) -> a));

        List<Booking> activeBookings = allBookings.stream()
                .filter(b -> b.getStatus() != null && !"CANCELLED".equalsIgnoreCase(b.getStatus()))
                .toList();

        BigDecimal gmv = activeBookings.stream()
                .map(b -> b.getTotalAmount() != null ? b.getTotalAmount() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        BigDecimal commission = gmv.multiply(BigDecimal.valueOf(0.10)).setScale(0, RoundingMode.HALF_UP);

        // Category breakdown
        Map<String, Long> countByCategory = allProps.stream()
                .collect(Collectors.groupingBy(
                        p -> p.getPropertyType() != null ? p.getPropertyType().toUpperCase() : "HOTEL",
                        Collectors.counting()));
        long propTotal = Math.max(1L, allProps.size());
        List<Map<String, Object>> categoryBreakdown = countByCategory.entrySet().stream()
                .sorted(Map.Entry.<String, Long>comparingByValue().reversed())
                .map(e -> {
                    Map<String, Object> item = new LinkedHashMap<>();
                    item.put("category", e.getKey());
                    item.put("count", e.getValue());
                    item.put("percentage", Math.round((e.getValue() * 100.0) / propTotal));
                    return item;
                }).toList();

        // Top destinations by city
        Map<String, List<Booking>> bookingsByCity = new HashMap<>();
        for (Booking b : activeBookings) {
            Property p = b.getPropertyId() != null ? propById.get(b.getPropertyId()) : null;
            String city = (p != null && p.getCity() != null && !p.getCity().isBlank()) ? p.getCity().trim() : "Việt Nam";
            bookingsByCity.computeIfAbsent(city, k -> new ArrayList<>()).add(b);
        }
        List<Map<String, Object>> topDestinations = bookingsByCity.entrySet().stream()
                .map(e -> {
                    BigDecimal cityRev = e.getValue().stream()
                            .map(b -> b.getTotalAmount() != null ? b.getTotalAmount() : BigDecimal.ZERO)
                            .reduce(BigDecimal.ZERO, BigDecimal::add);
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("city", e.getKey());
                    row.put("bookings", e.getValue().size());
                    row.put("revenue", cityRev);
                    return row;
                })
                .sorted((a, b) -> Integer.compare((Integer) b.get("bookings"), (Integer) a.get("bookings")))
                .limit(6)
                .toList();

        // Real DB-backed traffic analytics (30-day series + today + devices + top pages)
        Map<String, Object> trafficAnalytics = platformTrafficService.getTrafficAnalyticsSummary();
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> dailyTraffic30d = (List<Map<String, Object>>) trafficAnalytics.getOrDefault("dailyTraffic30d", List.of());
        Map<String, Map<String, Object>> trafficByDateKey = new HashMap<>();
        for (Map<String, Object> t : dailyTraffic30d) {
            trafficByDateKey.put(String.valueOf(t.get("dateKey")), t);
        }

        // 7-day daily trend (bookings, GMV & real DB views/uniqueVisitors)
        DateTimeFormatter dayFmt = DateTimeFormatter.ofPattern("dd/MM");
        LocalDate today = LocalDate.now();
        List<Map<String, Object>> dailyTrend = new ArrayList<>();
        for (int i = 6; i >= 0; i--) {
            LocalDate d = today.minusDays(i);
            long dayBookings = activeBookings.stream()
                    .filter(b -> b.getCreatedAt() != null && b.getCreatedAt().toLocalDate().equals(d))
                    .count();
            BigDecimal dayRev = activeBookings.stream()
                    .filter(b -> b.getCreatedAt() != null && b.getCreatedAt().toLocalDate().equals(d))
                    .map(b -> b.getTotalAmount() != null ? b.getTotalAmount() : BigDecimal.ZERO)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            Map<String, Object> tPt = trafficByDateKey.get(d.toString());
            long dayViews = tPt != null && tPt.get("views") instanceof Number n ? n.longValue() : 0L;
            long dayUnique = tPt != null && tPt.get("uniqueVisitors") instanceof Number n ? n.longValue() : 0L;

            Map<String, Object> pt = new LinkedHashMap<>();
            pt.put("dateKey", d.toString());
            pt.put("date", d.format(dayFmt));
            pt.put("bookings", dayBookings);
            pt.put("revenue", dayRev);
            pt.put("views", dayViews);
            pt.put("uniqueVisitors", dayUnique);
            dailyTrend.add(pt);
        }

        Map<String, Object> summary = new LinkedHashMap<>();
        summary.put("grossMerchandiseVolume", gmv);
        summary.put("platformCommissionRevenue", commission);
        summary.put("totalProperties", allProps.size());
        summary.put("totalRooms", totalRooms);
        summary.put("totalBookings", allBookings.size());
        summary.put("activeBookings", activeBookings.size());
        summary.put("categoryBreakdown", categoryBreakdown);
        summary.put("topDestinations", topDestinations);
        summary.put("dailyTrafficData", dailyTrend);
        summary.put("trafficAnalytics", trafficAnalytics);
        return ResponseEntity.ok(summary);
    }

    private boolean isExpired(PromotionVoucher v, LocalDate today) {
        if (v.getValidUntil() == null || v.getValidUntil().isBlank()) return false;
        try {
            LocalDate exp = LocalDate.parse(v.getValidUntil().trim().substring(0, 10));
            return exp.isBefore(today);
        } catch (Exception e) {
            return false;
        }
    }

    private boolean isDepleted(PromotionVoucher v) {
        if (!"LIMITED".equalsIgnoreCase(v.getUsageLimitType())) return false;
        int max = v.getMaxUsageCount() != null ? v.getMaxUsageCount() : 0;
        int used = v.getUsedCount() != null ? v.getUsedCount() : 0;
        return max > 0 && used >= max;
    }
}
