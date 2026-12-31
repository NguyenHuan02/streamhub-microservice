package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.entity.VipPassOrder;
import com.ecomer.usermanagement.entity.VipPointTransaction;
import com.ecomer.usermanagement.entity.VipSystemConfig;
import com.ecomer.usermanagement.exception.ResourceNotFoundException;
import com.ecomer.usermanagement.repository.UserRepository;
import com.ecomer.usermanagement.repository.VipPassOrderRepository;
import com.ecomer.usermanagement.repository.VipPointTransactionRepository;
import com.ecomer.usermanagement.repository.VipSystemConfigRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.util.UriComponentsBuilder;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class VipLoyaltyService {

    private final UserRepository userRepository;
    private final VipPointTransactionRepository txRepository;
    private final VipPassOrderRepository passOrderRepository;
    private final VipSystemConfigRepository systemConfigRepository;
    private final ObjectMapper objectMapper;
    private final DirectNotificationClient notificationClient;

    @Value("${app.product-service-url:http://localhost:8082/api/v1}")
    private String productServiceUrl;

    private static final String BANK_ID = "MB";
    private static final String BANK_NAME = "MB Bank (Quân Đội)";
    private static final String BANK_ACCOUNT = "0988686888";
    private static final String BANK_HOLDER = "CONG TY SMARTSTAY OTA";

    public record TierSpec(
            String code,
            String name,
            int level,
            int minPoints,
            long minSpentVnd,
            int minTrips,
            int autoDiscountPercent,
            long maxDiscountPerBookingVnd,
            int monthlyVipDiscountLimit, // 0 = none, >0 = max orders/month, -1 = unlimited
            String colorHex,
            String badgeClass,
            String icon,
            List<String> perks
    ) {}

    public record VipPassSpec(
            String passCode,
            String name,
            String targetTier,
            int durationMonths,
            long priceVnd,
            int bonusPoints,
            String tagline,
            List<String> benefits
    ) {}

    public record RewardPackSpec(
            String packCode,
            String title,
            int pointsCost,
            int discountPercent,
            long maxDiscountVnd,
            long minBookingVnd
    ) {}

    /**
     * Strict Organic Tier Ladder:
     * Quy đổi: 1 điểm VIP tích lũy = 10.000đ chi tiêu phòng thực tế (CHỈ tính đơn đã trả phòng CHECKED_OUT).
     * Điều kiện lên hạng tự nhiên BẮT BUỘC đạt ĐỒNG THỜI cả Số chuyến CHECKED_OUT VÀ Tổng chi tiêu tối thiểu (&&):
     *   - MEMBER   : 0 chuyến  & 0đ            (0 điểm)      -> 0%
     *   - SILVER   : >= 10 chuyến & >= 20tr    (2.000 điểm)  -> -3%
     *   - GOLD     : >= 20 chuyến & >= 45tr    (4.500 điểm)  -> -5%
     *   - PLATINUM : >= 35 chuyến & >= 95tr    (9.500 điểm)  -> -8%
     *   - DIAMOND  : >= 60 chuyến & >= 200tr   (20.000 điểm) -> -12%
     */
    private static final int GLOBAL_MAX_DISCOUNT_PERCENT = 30;

    private static final List<TierSpec> TIER_SPECS = List.of(
            new TierSpec("MEMBER", "Thành Viên", 1, 0, 0L, 0, 0, 0L, 0,
                    "#64748b", "tier-bronze", "fa-user-check",
                    List.of("Tích 1 điểm VIP / 10.000đ chi tiêu trên mỗi đơn hoàn tất (CHECKED_OUT)", "Hỗ trợ đặt phòng 24/7", "Lưu danh sách phòng yêu thích")),
            new TierSpec("SILVER", "VIP Bạc (Silver)", 2, 2000, 20_000_000L, 10, 3, 200_000L, 3,
                    "#94a3b8", "tier-silver", "fa-award",
                    List.of("Giảm tự động 3% (tối đa 200.000đ/đơn · 3 đơn/tháng)", "Ưu tiên nhận phòng sớm 1 giờ", "Mở khóa chiến dịch VIP_LOYALTY độc quyền")),
            new TierSpec("GOLD", "VIP Vàng (Gold)", 3, 4500, 45_000_000L, 20, 5, 400_000L, 5,
                    "#f59e0b", "tier-gold", "fa-medal",
                    List.of("Giảm tự động 5% (tối đa 400.000đ/đơn · 5 đơn/tháng)", "Nhận phòng sớm / trả phòng muộn 2 giờ", "Ưu tiên nâng hạng phòng khi có sẵn", "Tích điểm x1.25 mọi chuyến đi hoàn tất")),
            new TierSpec("PLATINUM", "VIP Bạch Kim (Platinum)", 4, 9500, 95_000_000L, 35, 8, 800_000L, 10,
                    "#38bdf8", "tier-platinum", "fa-gem",
                    List.of("Giảm tự động 8% (tối đa 800.000đ/đơn · 10 đơn/tháng)", "Tặng bữa sáng & Welcome Drink miễn phí", "Hủy phòng linh hoạt miễn phí trước 24h", "Hotline Chăm sóc VIP riêng 24/7")),
            new TierSpec("DIAMOND", "VIP Kim Cương (Diamond)", 5, 20000, 200_000_000L, 60, 12, 1_500_000L, -1,
                    "#a855f7", "tier-diamond", "fa-crown",
                    List.of("Giảm tự động 12% (tối đa 1.500.000đ/đơn · Không giới hạn lượt/tháng)", "Miễn phí đưa đón sân bay 1 chiều", "Trả phòng muộn đến 15:00 & nâng hạng Suite", "Tích điểm x1.5 + quà sinh nhật đặc biệt"))
    );

    /**
     * Fast-Track Paid Passes — Grants tier perks during the active subscription period + small non-abusable welcome bonus points.
     */
    private static final List<VipPassSpec> VIP_PASSES = List.of(
            new VipPassSpec(
                    "SILVER_3M",
                    "Gói VIP Bạc 3 Tháng",
                    "SILVER",
                    3,
                    299_000L,
                    50,
                    "Trải nghiệm đặc quyền VIP Bạc trong 3 tháng mà không cần chờ đủ 10 chuyến.",
                    List.of(
                            "Giảm tự động 3% (tối đa 200.000đ/đơn · tối đa 3 đơn/tháng)",
                            "Ưu tiên nhận phòng sớm 1 giờ (tuỳ tình trạng phòng)",
                            "Mở khóa toàn bộ mã ưu đãi VIP độc quyền"
                    )
            ),
            new VipPassSpec(
                    "GOLD_6M",
                    "Gói VIP Vàng 6 Tháng",
                    "GOLD",
                    6,
                    699_000L,
                    120,
                    "Tối ưu chi phí lưu trú suốt 6 tháng với ưu đãi hạng VIP Vàng.",
                    List.of(
                            "Giảm tự động 5% (tối đa 400.000đ/đơn · tối đa 5 đơn/tháng)",
                            "Nhận phòng sớm / trả phòng muộn linh hoạt 2 giờ",
                            "Ưu tiên nâng hạng phòng miễn phí khi còn phòng trống",
                            "Tích điểm x1.25 khi hoàn tất đơn lưu trú thật"
                    )
            ),
            new VipPassSpec(
                    "PLATINUM_12M",
                    "Gói VIP Bạch Kim 12 Tháng",
                    "PLATINUM",
                    12,
                    1_499_000L,
                    300,
                    "Đặc quyền lưu trú cao cấp trọn năm dành cho khách đi công tác & du lịch thường xuyên.",
                    List.of(
                            "Giảm tự động 8% (tối đa 800.000đ/đơn · tối đa 10 đơn/tháng)",
                            "Tặng bữa sáng & Welcome Drink miễn phí",
                            "Hủy phòng linh hoạt miễn phí trước 24 giờ",
                            "Hotline chăm sóc hội viên VIP riêng 24/7"
                    )
            )
    );

    private static final List<RewardPackSpec> REWARD_PACKS = List.of(
            new RewardPackSpec("REWARD_100K", "Voucher VIP Giảm 15% (Tối đa 150.000đ)", 500, 15, 150_000L, 500_000L),
            new RewardPackSpec("REWARD_300K", "Voucher VIP Giảm 20% (Tối đa 350.000đ)", 1000, 20, 350_000L, 1_000_000L),
            new RewardPackSpec("REWARD_700K", "Voucher VIP Giảm 25% (Tối đa 750.000đ)", 2000, 25, 750_000L, 2_000_000L)
    );

    private RestTemplate createRestTemplate() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(4000);
        factory.setReadTimeout(6000);
        return new RestTemplate(factory);
    }

    private static final long CONFIG_ROW_ID = 1L;

    public List<TierSpec> getActiveTiers() {
        return systemConfigRepository.findById(CONFIG_ROW_ID)
                .map(VipSystemConfig::getTiersJson)
                .filter(j -> j != null && !j.isBlank())
                .map(json -> {
                    try {
                        List<TierSpec> parsed = objectMapper.readValue(json, new TypeReference<List<TierSpec>>() {});
                        return (parsed != null && !parsed.isEmpty()) ? parsed : TIER_SPECS;
                    } catch (Exception e) {
                        log.warn("Failed to parse custom tiersJson, falling back to defaults: {}", e.getMessage());
                        return TIER_SPECS;
                    }
                })
                .orElse(TIER_SPECS);
    }

    public List<VipPassSpec> getActivePasses() {
        return systemConfigRepository.findById(CONFIG_ROW_ID)
                .map(VipSystemConfig::getPassesJson)
                .filter(j -> j != null)
                .map(json -> {
                    try {
                        List<VipPassSpec> parsed = objectMapper.readValue(json, new TypeReference<List<VipPassSpec>>() {});
                        return parsed != null ? parsed : VIP_PASSES;
                    } catch (Exception e) {
                        log.warn("Failed to parse custom passesJson, falling back to defaults: {}", e.getMessage());
                        return VIP_PASSES;
                    }
                })
                .orElse(VIP_PASSES);
    }

    public int getGlobalMaxDiscountPercent() {
        return systemConfigRepository.findById(CONFIG_ROW_ID)
                .map(VipSystemConfig::getGlobalMaxDiscountPercent)
                .filter(v -> v != null && v >= 5 && v <= 80)
                .orElse(GLOBAL_MAX_DISCOUNT_PERCENT);
    }

    @Transactional(readOnly = true)
    public Map<String, Object> getAdminVipConfig() {
        VipSystemConfig cfg = systemConfigRepository.findById(CONFIG_ROW_ID).orElse(null);
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("globalMaxDiscountPercent", getGlobalMaxDiscountPercent());
        res.put("tiers", getActiveTiers());
        res.put("passes", getActivePasses());
        res.put("updatedBy", cfg != null ? cfg.getUpdatedBy() : "SYSTEM_DEFAULT");
        res.put("updatedAt", cfg != null ? cfg.getUpdatedAt() : null);
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> updateAdminVipConfig(Map<String, Object> body, String actor) {
        int globalMax = getGlobalMaxDiscountPercent();
        if (body.get("globalMaxDiscountPercent") instanceof Number n) {
            int val = n.intValue();
            if (val < 5 || val > 80) {
                throw new IllegalArgumentException("Trần tổng chiết khấu phải nằm trong khoảng 5% - 80%.");
            }
            globalMax = val;
        }

        List<TierSpec> currentTiers = getActiveTiers();
        List<TierSpec> updatedTiers = new ArrayList<>();
        if (body.get("tiers") instanceof List<?> rawTiers && !rawTiers.isEmpty()) {
            Map<String, TierSpec> byCode = new LinkedHashMap<>();
            for (TierSpec t : currentTiers) byCode.put(t.code(), t);
            for (Object item : rawTiers) {
                if (!(item instanceof Map<?, ?> m)) continue;
                String code = m.get("code") != null ? String.valueOf(m.get("code")).trim().toUpperCase() : "";
                TierSpec base = byCode.get(code);
                if (base == null) continue;
                String name = m.get("name") != null && !String.valueOf(m.get("name")).isBlank()
                        ? String.valueOf(m.get("name")).trim() : base.name();
                long minSpent = m.get("minSpentVnd") instanceof Number n ? Math.max(0L, n.longValue()) : base.minSpentVnd();
                int minTrips = m.get("minTrips") instanceof Number n ? Math.max(0, n.intValue()) : base.minTrips();
                int minPoints = "MEMBER".equals(code) ? 0 : (int) (minSpent / 10_000L);
                int autoPct = m.get("autoDiscountPercent") instanceof Number n ? Math.max(0, Math.min(50, n.intValue())) : base.autoDiscountPercent();
                long maxDisc = m.get("maxDiscountPerBookingVnd") instanceof Number n ? Math.max(0L, n.longValue()) : base.maxDiscountPerBookingVnd();
                int monthlyLimit = m.get("monthlyVipDiscountLimit") instanceof Number n ? n.intValue() : base.monthlyVipDiscountLimit();

                List<String> perks = new ArrayList<>(base.perks());
                if (!"MEMBER".equals(code) && !perks.isEmpty()) {
                    String quotaLabel = monthlyLimit < 0 ? "Không giới hạn lượt/tháng" : (monthlyLimit + " đơn/tháng");
                    String capLabel = maxDisc > 0 ? ("tối đa " + formatVnd(maxDisc) + "/đơn") : "không giới hạn mức giảm";
                    perks.set(0, "Giảm tự động " + autoPct + "% (" + capLabel + " · " + quotaLabel + ")");
                }
                updatedTiers.add(new TierSpec(
                        base.code(), name, base.level(), minPoints, minSpent, minTrips,
                        autoPct, maxDisc, monthlyLimit, base.colorHex(), base.badgeClass(), base.icon(), perks
                ));
            }
        }
        if (updatedTiers.isEmpty()) updatedTiers = currentTiers;
        updatedTiers.sort(Comparator.comparingInt(TierSpec::level));

        List<VipPassSpec> currentPasses = getActivePasses();
        List<VipPassSpec> updatedPasses = new ArrayList<>();
        if (body.containsKey("passes") && body.get("passes") instanceof List<?> rawPasses) {
            Map<String, VipPassSpec> byCode = new LinkedHashMap<>();
            for (VipPassSpec p : currentPasses) byCode.put(p.passCode(), p);
            Map<String, TierSpec> tierMap = new LinkedHashMap<>();
            for (TierSpec t : updatedTiers) tierMap.put(t.code(), t);
            Set<String> seenCodes = new HashSet<>();

            int idx = 1;
            for (Object item : rawPasses) {
                if (!(item instanceof Map<?, ?> m)) continue;
                String rawCode = m.get("passCode") != null ? String.valueOf(m.get("passCode")).trim().toUpperCase().replaceAll("[^A-Z0-9_-]", "") : "";
                String targetTier = m.get("targetTier") != null ? normalizeTier(String.valueOf(m.get("targetTier"))) : "SILVER";
                if ("MEMBER".equals(targetTier)) targetTier = "SILVER";
                int months = m.get("durationMonths") instanceof Number n ? Math.max(1, Math.min(36, n.intValue())) : 3;

                String passCode = !rawCode.isBlank() ? rawCode : (targetTier + "_" + months + "M_" + idx);
                if (seenCodes.contains(passCode)) {
                    passCode = passCode + "_" + idx;
                }
                seenCodes.add(passCode);
                idx++;

                VipPassSpec base = byCode.get(passCode);
                TierSpec targetSpec = tierMap.getOrDefault(targetTier, updatedTiers.get(Math.min(1, updatedTiers.size() - 1)));

                String name = m.get("name") != null && !String.valueOf(m.get("name")).isBlank()
                        ? String.valueOf(m.get("name")).trim()
                        : (base != null ? base.name() : ("Gói " + targetSpec.name() + " " + months + " Tháng"));
                long price = m.get("priceVnd") instanceof Number n ? Math.max(10_000L, n.longValue())
                        : (base != null ? base.priceVnd() : 299_000L);
                int bonus = m.get("bonusPoints") instanceof Number n ? Math.max(0, Math.min(5000, n.intValue()))
                        : (base != null ? base.bonusPoints() : 0);
                String tagline = m.get("tagline") != null && !String.valueOf(m.get("tagline")).isBlank()
                        ? String.valueOf(m.get("tagline")).trim()
                        : (base != null ? base.tagline() : ("Hưởng trọn đặc quyền " + targetSpec.name() + " trong " + months + " tháng."));

                List<String> benefits = new ArrayList<>();
                if (m.get("benefits") instanceof List<?> bList) {
                    for (Object bObj : bList) {
                        if (bObj != null && !String.valueOf(bObj).trim().isEmpty()) {
                            benefits.add(String.valueOf(bObj).trim());
                        }
                    }
                }
                if (benefits.isEmpty()) {
                    if (targetSpec != null && targetSpec.perks() != null && !targetSpec.perks().isEmpty()) {
                        benefits.addAll(targetSpec.perks());
                    } else if (base != null && base.benefits() != null) {
                        benefits.addAll(base.benefits());
                    }
                }
                updatedPasses.add(new VipPassSpec(passCode, name, targetTier, months, price, bonus, tagline, benefits));
            }
        } else {
            updatedPasses = currentPasses;
        }

        try {
            VipSystemConfig entity = systemConfigRepository.findById(CONFIG_ROW_ID)
                    .orElse(VipSystemConfig.builder().id(CONFIG_ROW_ID).build());
            entity.setGlobalMaxDiscountPercent(globalMax);
            entity.setTiersJson(objectMapper.writeValueAsString(updatedTiers));
            entity.setPassesJson(objectMapper.writeValueAsString(updatedPasses));
            entity.setUpdatedBy(actor != null ? actor : "admin");
            entity.setUpdatedAt(LocalDateTime.now());
            systemConfigRepository.save(entity);
        } catch (Exception e) {
            throw new IllegalStateException("Không thể lưu cấu hình VIP: " + e.getMessage());
        }
        return getAdminVipConfig();
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> resetAdminVipConfig(String actor) {
        systemConfigRepository.deleteById(CONFIG_ROW_ID);
        return getAdminVipConfig();
    }

    public Map<String, Object> getPublicVipCatalog() {
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("tiers", getActiveTiers());
        res.put("passes", getActivePasses());
        res.put("rewardPacks", REWARD_PACKS);
        res.put("globalMaxDiscountPercent", getGlobalMaxDiscountPercent());
        res.put("pointRule", "1 điểm VIP = 10.000đ chi tiêu trên đơn đặt phòng đã hoàn tất (CHECKED_OUT). Lên hạng tự nhiên yêu cầu đạt ĐỒNG THỜI số chuyến hoàn tất VÀ tổng chi tiêu tối thiểu.");
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> getVipProfile(String username) {
        User user = resolveUser(username);
        enforceExpiryIfNeeded(user);
        return buildProfileResponse(user);
    }

    /**
     * Lightweight internal policy lookup for product-management-service server-side booking checkout pricing.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> getVipDiscountPolicyForUser(String username) {
        Map<String, Object> out = new LinkedHashMap<>();
        int globalMax = getGlobalMaxDiscountPercent();
        List<TierSpec> activeTiers = getActiveTiers();
        if (username == null || username.isBlank()) {
            TierSpec member = activeTiers.get(0);
            out.put("vipTier", member.code());
            out.put("tierName", member.name());
            out.put("autoDiscountPercent", 0);
            out.put("maxDiscountPerBookingVnd", 0L);
            out.put("monthlyVipDiscountLimit", 0);
            out.put("globalMaxDiscountPercent", globalMax);
            return out;
        }
        User user = userRepository.findByUsername(username)
                .or(() -> userRepository.findByEmail(username))
                .orElse(null);
        if (user == null) {
            TierSpec member = activeTiers.get(0);
            out.put("vipTier", member.code());
            out.put("tierName", member.name());
            out.put("autoDiscountPercent", 0);
            out.put("maxDiscountPerBookingVnd", 0L);
            out.put("monthlyVipDiscountLimit", 0);
            out.put("globalMaxDiscountPercent", globalMax);
            return out;
        }
        enforceExpiryIfNeeded(user);
        TierSpec current = findSpec(normalizeTier(user.getVipTier()));
        out.put("username", user.getUsername());
        out.put("vipTier", current.code());
        out.put("tierName", current.name());
        out.put("autoDiscountPercent", current.autoDiscountPercent());
        out.put("maxDiscountPerBookingVnd", current.maxDiscountPerBookingVnd());
        out.put("monthlyVipDiscountLimit", current.monthlyVipDiscountLimit());
        out.put("globalMaxDiscountPercent", globalMax);
        out.put("vipExpiresAt", user.getVipExpiresAt());
        return out;
    }

    @Transactional(readOnly = true)
    public List<String> getAllAdminUsernames() {
        List<String> admins = new ArrayList<>();
        for (User u : userRepository.findAll()) {
            if (u.getRole() == User.UserRole.ADMIN && u.getUsername() != null && !u.getUsername().isBlank()) {
                admins.add(u.getUsername().trim());
            }
        }
        if (admins.isEmpty()) admins.add("admin");
        return admins;
    }

    @Transactional(readOnly = true)
    public Map<String, Object> resolveUsernameById(Long userId) {
        Map<String, Object> out = new LinkedHashMap<>();
        if (userId == null) return out;
        userRepository.findById(userId).ifPresent(u -> {
            out.put("userId", u.getId());
            out.put("username", u.getUsername());
            out.put("fullName", ((u.getFirstName() != null ? u.getFirstName() : "") + " " + (u.getLastName() != null ? u.getLastName() : "")).trim());
            out.put("role", u.getRole() != null ? u.getRole().name() : "USER");
        });
        return out;
    }

    /**
     * Server-verified sync: fetches user's REAL bookings directly from product-management-service
     * and ONLY counts bookings with status == CHECKED_OUT. Client-supplied numbers are NEVER trusted.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> syncFromBookings(String username, String authorizationHeader) {
        User user = resolveUser(username);
        enforceExpiryIfNeeded(user);

        List<Map<String, Object>> bookings = fetchVerifiedBookingsFromProductService(user, authorizationHeader);
        if (bookings == null) {
            throw new IllegalStateException("Không thể kết nối máy chủ đặt phòng để xác thực lịch sử chuyến đi. Vui lòng thử lại sau.");
        }

        BigDecimal verifiedSpent = BigDecimal.ZERO;
        int verifiedTrips = 0;
        for (Map<String, Object> bk : bookings) {
            String status = bk.get("status") != null ? String.valueOf(bk.get("status")).trim().toUpperCase() : "";
            if (!"CHECKED_OUT".equals(status)) {
                continue;
            }
            verifiedTrips++;
            Object amtObj = bk.get("totalAmount");
            if (amtObj instanceof Number n) {
                BigDecimal amt = BigDecimal.valueOf(n.doubleValue());
                if (amt.compareTo(BigDecimal.ZERO) > 0) {
                    verifiedSpent = verifiedSpent.add(amt);
                }
            } else if (amtObj instanceof String s && !s.isBlank()) {
                try {
                    BigDecimal amt = new BigDecimal(s.trim());
                    if (amt.compareTo(BigDecimal.ZERO) > 0) {
                        verifiedSpent = verifiedSpent.add(amt);
                    }
                } catch (NumberFormatException ignored) {}
            }
        }

        BigDecimal prevSpent = user.getVipTotalSpent() != null ? user.getVipTotalSpent() : BigDecimal.ZERO;
        int prevPoints = user.getVipPoints() != null ? user.getVipPoints() : 0;

        BigDecimal deltaSpent = verifiedSpent.subtract(prevSpent).max(BigDecimal.ZERO);
        int earnedPoints = deltaSpent.divide(BigDecimal.valueOf(10_000), 0, RoundingMode.FLOOR).intValue();

        user.setVipTotalSpent(verifiedSpent);
        user.setVipCompletedTrips(verifiedTrips);

        if (earnedPoints > 0) {
            user.setVipPoints(prevPoints + earnedPoints);
        }

        String organicTier = computeOrganicTier(verifiedSpent, verifiedTrips);
        String currentTier = normalizeTier(user.getVipTier());
        boolean hasActivePaidPass = user.getVipExpiresAt() != null && user.getVipExpiresAt().isAfter(LocalDateTime.now());
        String finalTier = hasActivePaidPass ? maxTier(currentTier, organicTier) : maxTier(currentTier, organicTier);

        // If user has no active paid pass and no admin grant, keep strict organic tier (cannot exceed earned organic tier unless admin/pass granted)
        if (!hasActivePaidPass && !hasAdminGrant(user.getId())) {
            finalTier = organicTier;
        }

        user.setVipTier(finalTier);
        userRepository.save(user);

        if (earnedPoints > 0) {
            recordTx(user, "EARN_BOOKING", earnedPoints, "SYNC-VERIFIED",
                    "Xác thực " + verifiedTrips + " chuyến đã hoàn tất (CHECKED_OUT) · Tổng chi tiêu " + formatVnd(verifiedSpent.longValue()));
        }

        Map<String, Object> profile = buildProfileResponse(user);
        profile.put("verifiedCheckedOutTrips", verifiedTrips);
        profile.put("verifiedCheckedOutSpent", verifiedSpent);
        profile.put("newlyEarnedPoints", earnedPoints);
        return profile;
    }

    /**
     * Creates a PENDING_PAYMENT VIP Fast-Track Pass order with VietQR instructions.
     * NEVER upgrades tier immediately — user must pay & submit confirmation, then Admin approves.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> createVipPassOrder(String username, String passCode) {
        User user = resolveUser(username);
        enforceExpiryIfNeeded(user);

        VipPassSpec pass = getActivePasses().stream()
                .filter(p -> p.passCode().equalsIgnoreCase(passCode))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("Gói VIP Pass không hợp lệ: " + passCode));

        List<VipPassOrder> openOrders = passOrderRepository.findByUserIdAndStatusIn(
                user.getId(), List.of("PENDING_PAYMENT", "WAITING_APPROVAL"));
        if (!openOrders.isEmpty()) {
            VipPassOrder existing = openOrders.get(0);
            throw new IllegalArgumentException("Bạn đang có đơn mua gói " + existing.getPassName()
                    + " (" + existing.getOrderCode() + ") chưa hoàn tất. Vui lòng thanh toán hoặc hủy đơn cũ trước khi tạo đơn mới.");
        }

        String fullName = ((user.getFirstName() != null ? user.getFirstName() : "") + " "
                + (user.getLastName() != null ? user.getLastName() : "")).trim();
        if (fullName.isEmpty()) fullName = user.getUsername();

        String orderCode = "VIPPASS-" + UUID.randomUUID().toString().replace("-", "").substring(0, 6).toUpperCase();
        VipPassOrder order = VipPassOrder.builder()
                .orderCode(orderCode)
                .userId(user.getId())
                .username(user.getUsername())
                .fullName(fullName)
                .passCode(pass.passCode())
                .passName(pass.name())
                .targetTier(pass.targetTier())
                .durationMonths(pass.durationMonths())
                .priceVnd(pass.priceVnd())
                .bonusPoints(pass.bonusPoints())
                .status("PENDING_PAYMENT")
                .paymentMethod("VIETQR")
                .createdAt(LocalDateTime.now())
                .updatedAt(LocalDateTime.now())
                .build();
        order = passOrderRepository.save(order);

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("order", enrichOrder(order));
        res.put("profile", buildProfileResponse(user));
        res.put("message", "Đã tạo đơn mua " + pass.name() + " (" + orderCode + "). Vui lòng chuyển khoản đúng nội dung để Admin xác nhận kích hoạt VIP.");
        return res;
    }

    /**
     * User confirms they have completed bank transfer for their PENDING_PAYMENT VIP pass order.
     */
    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> submitVipPassPayment(String username, Long orderId, String transferReference) {
        User user = resolveUser(username);
        VipPassOrder order = passOrderRepository.findByIdAndUserId(orderId, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn mua gói VIP #" + orderId));

        if (!"PENDING_PAYMENT".equals(order.getStatus())) {
            throw new IllegalArgumentException("Đơn " + order.getOrderCode() + " không ở trạng thái chờ thanh toán (hiện tại: " + order.getStatus() + ").");
        }

        order.setStatus("WAITING_APPROVAL");
        if (transferReference != null && !transferReference.isBlank()) {
            order.setTransferReference(transferReference.trim());
        }
        order.setUpdatedAt(LocalDateTime.now());
        order = passOrderRepository.save(order);

        notificationClient.sendToAllAdmins(
                user.getUsername(),
                "VIP_PASS_ORDER",
                "Đơn mua gói VIP chờ duyệt đối soát",
                "@" + user.getUsername() + " vừa xác nhận chuyển khoản " + formatVnd(order.getPriceVnd())
                        + " cho " + order.getPassName() + " (" + order.getOrderCode() + ").",
                "/admin",
                "fas fa-crown text-primary",
                "bg-primary bg-opacity-15"
        );
        notificationClient.sendToUser(
                user.getUsername(),
                "System Admin",
                "VIP_PASS_SUBMITTED",
                "Đã tiếp nhận xác nhận thanh toán gói VIP",
                "Đơn " + order.getOrderCode() + " (" + order.getPassName() + " · " + formatVnd(order.getPriceVnd()) + ") đang chờ Ban Quản Trị đối soát và kích hoạt.",
                "/profile?tab=vip",
                "fas fa-crown text-primary",
                "bg-primary bg-opacity-15"
        );

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("order", enrichOrder(order));
        res.put("profile", buildProfileResponse(user));
        res.put("message", "Đã gửi xác nhận chuyển khoản cho đơn " + order.getOrderCode() + ". Ban Quản Trị sẽ đối soát và kích hoạt VIP cho bạn trong ít phút.");
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> cancelVipPassOrder(String username, Long orderId) {
        User user = resolveUser(username);
        VipPassOrder order = passOrderRepository.findByIdAndUserId(orderId, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn mua gói VIP #" + orderId));

        if (!"PENDING_PAYMENT".equals(order.getStatus()) && !"WAITING_APPROVAL".equals(order.getStatus())) {
            throw new IllegalArgumentException("Không thể hủy đơn ở trạng thái " + order.getStatus());
        }

        order.setStatus("CANCELLED");
        order.setUpdatedAt(LocalDateTime.now());
        passOrderRepository.save(order);

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("order", enrichOrder(order));
        res.put("profile", buildProfileResponse(user));
        res.put("message", "Đã hủy đơn mua gói VIP " + order.getOrderCode() + ".");
        return res;
    }

    @Transactional(readOnly = true)
    public Map<String, Object> adminListPassOrders(String status) {
        List<VipPassOrder> rows = (status != null && !status.isBlank() && !"ALL".equalsIgnoreCase(status))
                ? passOrderRepository.findByStatusOrderByCreatedAtDesc(status.trim().toUpperCase())
                : passOrderRepository.findAllByOrderByCreatedAtDesc();

        List<VipPassOrder> all = passOrderRepository.findAllByOrderByCreatedAtDesc();
        long waitingCount = all.stream().filter(o -> "WAITING_APPROVAL".equals(o.getStatus())).count();
        long pendingCount = all.stream().filter(o -> "PENDING_PAYMENT".equals(o.getStatus())).count();
        long approvedCount = all.stream().filter(o -> "APPROVED".equals(o.getStatus())).count();

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("orders", rows.stream().map(this::enrichOrder).toList());
        res.put("waitingApprovalCount", waitingCount);
        res.put("pendingPaymentCount", pendingCount);
        res.put("approvedCount", approvedCount);
        res.put("totalCount", all.size());
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> adminApprovePassOrder(Long orderId, String adminNote, String actor) {
        VipPassOrder order = passOrderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn mua gói VIP #" + orderId));

        if (!"WAITING_APPROVAL".equals(order.getStatus()) && !"PENDING_PAYMENT".equals(order.getStatus())) {
            throw new IllegalArgumentException("Đơn " + order.getOrderCode() + " đã được xử lý trước đó (" + order.getStatus() + ").");
        }

        User user = userRepository.findById(order.getUserId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản #" + order.getUserId()));
        enforceExpiryIfNeeded(user);

        String currentTier = normalizeTier(user.getVipTier());
        String upgradedTier = maxTier(currentTier, order.getTargetTier());
        int bonus = order.getBonusPoints() != null ? Math.max(0, order.getBonusPoints()) : 0;
        int nextPoints = (user.getVipPoints() != null ? user.getVipPoints() : 0) + bonus;
        LocalDateTime baseExpiry = (user.getVipExpiresAt() != null && user.getVipExpiresAt().isAfter(LocalDateTime.now()))
                ? user.getVipExpiresAt()
                : LocalDateTime.now();

        user.setVipTier(upgradedTier);
        user.setVipPoints(nextPoints);
        user.setVipExpiresAt(baseExpiry.plusMonths(order.getDurationMonths()));
        userRepository.save(user);

        order.setStatus("APPROVED");
        order.setReviewedBy(actor != null ? actor : "admin");
        order.setReviewedAt(LocalDateTime.now());
        order.setAdminNote(adminNote != null && !adminNote.isBlank() ? adminNote.trim() : "Đã đối soát thanh toán và kích hoạt đặc quyền VIP theo kỳ hạn.");
        order.setUpdatedAt(LocalDateTime.now());
        passOrderRepository.save(order);

        recordTx(user, "VIP_PASS_APPROVED", bonus, order.getOrderCode(),
                "Admin duyệt đơn " + order.getOrderCode() + " · Kích hoạt đặc quyền " + order.getPassName()
                        + " (hiệu lực " + order.getDurationMonths() + " tháng"
                        + (bonus > 0 ? ", quà chào mừng +" + bonus + " điểm)" : ")"));

        notificationClient.sendToUser(
                user.getUsername(),
                "System Admin",
                "VIP_PASS_APPROVED",
                "Gói VIP " + order.getPassName() + " đã được kích hoạt",
                "Đơn " + order.getOrderCode() + " đã được phê duyệt. Bạn đang hưởng toàn bộ đặc quyền hạng "
                        + order.getTargetTier() + " trong " + order.getDurationMonths() + " tháng"
                        + (bonus > 0 ? " (+ " + bonus + " điểm chào mừng)." : "."),
                "/profile?tab=vip",
                "fas fa-crown text-primary",
                "bg-primary bg-opacity-15"
        );

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("order", enrichOrder(order));
        res.put("profile", buildProfileResponse(user));
        res.put("message", "Đã phê duyệt đơn " + order.getOrderCode() + " và kích hoạt đặc quyền " + order.getPassName()
                + (bonus > 0 ? " (+" + bonus + " điểm chào mừng)" : "") + " cho @" + user.getUsername() + ".");
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> adminRejectPassOrder(Long orderId, String adminNote, String actor) {
        VipPassOrder order = passOrderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn mua gói VIP #" + orderId));

        if (!"WAITING_APPROVAL".equals(order.getStatus()) && !"PENDING_PAYMENT".equals(order.getStatus())) {
            throw new IllegalArgumentException("Đơn " + order.getOrderCode() + " đã được xử lý trước đó (" + order.getStatus() + ").");
        }

        order.setStatus("REJECTED");
        order.setReviewedBy(actor != null ? actor : "admin");
        order.setReviewedAt(LocalDateTime.now());
        order.setAdminNote(adminNote != null && !adminNote.isBlank() ? adminNote.trim() : "Chưa ghi nhận giao dịch chuyển khoản hợp lệ.");
        order.setUpdatedAt(LocalDateTime.now());
        passOrderRepository.save(order);

        notificationClient.sendToUser(
                order.getUsername(),
                "System Admin",
                "VIP_PASS_REJECTED",
                "Đơn mua gói VIP " + order.getOrderCode() + " chưa được duyệt",
                "Đơn mua " + order.getPassName() + " bị từ chối. Lý do: " + order.getAdminNote(),
                "/profile?tab=vip",
                "fas fa-circle-xmark text-danger",
                "bg-danger bg-opacity-15"
        );

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("order", enrichOrder(order));
        res.put("message", "Đã từ chối đơn mua gói VIP " + order.getOrderCode() + ".");
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> redeemPoints(String username, String packCode) {
        User user = resolveUser(username);
        enforceExpiryIfNeeded(user);

        RewardPackSpec pack = REWARD_PACKS.stream()
                .filter(r -> r.packCode().equalsIgnoreCase(packCode))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("Gói đổi điểm không hợp lệ: " + packCode));

        int currentPoints = user.getVipPoints() != null ? user.getVipPoints() : 0;
        if (currentPoints < pack.pointsCost()) {
            throw new IllegalArgumentException("Bạn cần tối thiểu " + pack.pointsCost() + " điểm VIP (hiện có " + currentPoints + " điểm).");
        }

        int remaining = currentPoints - pack.pointsCost();
        user.setVipPoints(remaining);
        userRepository.save(user);

        String voucherCode = "VIP" + pack.discountPercent() + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        recordTx(user, "REDEEM_VOUCHER", -pack.pointsCost(), voucherCode,
                "Đổi " + pack.pointsCost() + " điểm VIP lấy " + pack.title() + " [" + voucherCode + "]");

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("voucherCode", voucherCode);
        res.put("rewardPack", pack);
        res.put("remainingPoints", remaining);
        res.put("profile", buildProfileResponse(user));
        res.put("message", "Đổi điểm thành công! Mã voucher VIP của bạn là " + voucherCode);
        return res;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> adminUpdateUserVip(Long userId, String tier, Integer addPoints, Integer setPoints, Integer extendMonths, String note, String actor) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng #" + userId));

        int prevPoints = user.getVipPoints() != null ? user.getVipPoints() : 0;
        int nextPoints = prevPoints;
        if (setPoints != null && setPoints >= 0) {
            nextPoints = setPoints;
        } else if (addPoints != null && addPoints != 0) {
            nextPoints = Math.max(0, prevPoints + addPoints);
        }

        String nextTier = (tier != null && !tier.isBlank()) ? normalizeTier(tier) : normalizeTier(user.getVipTier());
        user.setVipTier(nextTier);
        user.setVipPoints(nextPoints);
        if (extendMonths != null && extendMonths > 0) {
            LocalDateTime base = (user.getVipExpiresAt() != null && user.getVipExpiresAt().isAfter(LocalDateTime.now()))
                    ? user.getVipExpiresAt() : LocalDateTime.now();
            user.setVipExpiresAt(base.plusMonths(extendMonths));
        } else if ("MEMBER".equals(nextTier)) {
            user.setVipExpiresAt(null);
        }
        userRepository.save(user);

        int delta = nextPoints - prevPoints;
        recordTx(user, "ADMIN_GRANT", delta, "ADMIN-" + (actor != null ? actor : "SUPER"),
                (note != null && !note.isBlank() ? note : "Super Admin điều chỉnh hạng VIP sang " + nextTier)
                        + " (Hạng: " + nextTier + ", Điểm: " + nextPoints + ")");

        notificationClient.sendToUser(
                user.getUsername(),
                "System Admin",
                "VIP_UPDATED",
                "Hạng thành viên VIP của bạn đã được cập nhật",
                "Ban Quản Trị đã điều chỉnh tài khoản của bạn sang hạng " + findSpec(nextTier).name()
                        + " (" + nextPoints + " điểm VIP)."
                        + (note != null && !note.isBlank() ? " Ghi chú: " + note : ""),
                "/profile?tab=vip",
                "fas fa-crown text-primary",
                "bg-primary bg-opacity-15"
        );

        return buildProfileResponse(user);
    }

    @Transactional(readOnly = true)
    public Map<String, Object> getAdminVipOverview() {
        List<User> all = userRepository.findAll();
        Map<String, Long> counts = new LinkedHashMap<>();
        for (TierSpec t : TIER_SPECS) counts.put(t.code(), 0L);

        long totalVipMembers = 0;
        long totalPoints = 0;
        for (User u : all) {
            String tier = normalizeTier(u.getVipTier());
            counts.merge(tier, 1L, Long::sum);
            if (!"MEMBER".equals(tier)) totalVipMembers++;
            totalPoints += (u.getVipPoints() != null ? u.getVipPoints() : 0);
        }

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("totalUsers", all.size());
        res.put("totalVipMembers", totalVipMembers);
        res.put("totalPointsInCirculation", totalPoints);
        res.put("tierDistribution", counts);
        res.put("pendingPassOrders", passOrderRepository.countByStatusIn(List.of("WAITING_APPROVAL", "PENDING_PAYMENT")));
        return res;
    }

    private void enforceExpiryIfNeeded(User user) {
        if (user.getVipExpiresAt() != null && user.getVipExpiresAt().isBefore(LocalDateTime.now())) {
            String organicTier = computeOrganicTier(user.getVipTotalSpent(), user.getVipCompletedTrips());
            String oldTier = normalizeTier(user.getVipTier());
            user.setVipTier(organicTier);
            user.setVipExpiresAt(null);
            userRepository.save(user);
            if (!oldTier.equals(organicTier)) {
                recordTx(user, "VIP_PASS_EXPIRED", 0, "EXPIRED",
                        "Gói VIP Pass đã hết hạn — hạng thành viên quay về mức tích lũy thực tế: " + findSpec(organicTier).name());
            }
        }
    }

    private boolean hasAdminGrant(Long userId) {
        return txRepository.findTop30ByUserIdOrderByCreatedAtDesc(userId).stream()
                .anyMatch(t -> "ADMIN_GRANT".equals(t.getTxType()));
    }

    private List<Map<String, Object>> fetchVerifiedBookingsFromProductService(User user, String authorizationHeader) {
        try {
            UriComponentsBuilder builder = UriComponentsBuilder
                    .fromHttpUrl(productServiceUrl + "/stay-manager/bookings/my");
            if (user.getPhoneNumber() != null && !user.getPhoneNumber().isBlank()) {
                builder.queryParam("phone", user.getPhoneNumber().trim());
            }
            HttpHeaders headers = new HttpHeaders();
            headers.set("X-Username", user.getUsername());
            if (authorizationHeader != null && !authorizationHeader.isBlank()) {
                headers.set("Authorization", authorizationHeader);
            }
            HttpEntity<Void> entity = new HttpEntity<>(headers);
            ResponseEntity<List<Map<String, Object>>> resp = createRestTemplate().exchange(
                    builder.toUriString(),
                    HttpMethod.GET,
                    entity,
                    new ParameterizedTypeReference<>() {}
            );
            return resp.getBody() != null ? resp.getBody() : List.of();
        } catch (Exception e) {
            log.warn("Failed to fetch verified bookings for {}: {}", user.getUsername(), e.getMessage());
            return null;
        }
    }

    private User resolveUser(String username) {
        return userRepository.findByUsername(username)
                .or(() -> userRepository.findByEmail(username))
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản: " + username));
    }

    private void recordTx(User user, String type, int delta, String ref, String desc) {
        txRepository.save(VipPointTransaction.builder()
                .userId(user.getId())
                .username(user.getUsername())
                .txType(type)
                .pointsDelta(delta)
                .balanceAfter(user.getVipPoints() != null ? user.getVipPoints() : 0)
                .tierAfter(normalizeTier(user.getVipTier()))
                .referenceCode(ref)
                .description(desc)
                .createdAt(LocalDateTime.now())
                .build());
    }

    private Map<String, Object> enrichOrder(VipPassOrder o) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", o.getId());
        m.put("orderCode", o.getOrderCode());
        m.put("userId", o.getUserId());
        m.put("username", o.getUsername());
        m.put("fullName", o.getFullName());
        m.put("passCode", o.getPassCode());
        m.put("passName", o.getPassName());
        m.put("targetTier", o.getTargetTier());
        m.put("durationMonths", o.getDurationMonths());
        m.put("priceVnd", o.getPriceVnd());
        m.put("bonusPoints", o.getBonusPoints());
        m.put("status", o.getStatus());
        m.put("paymentMethod", o.getPaymentMethod());
        m.put("transferReference", o.getTransferReference());
        m.put("adminNote", o.getAdminNote());
        m.put("reviewedBy", o.getReviewedBy());
        m.put("reviewedAt", o.getReviewedAt());
        m.put("createdAt", o.getCreatedAt());
        m.put("updatedAt", o.getUpdatedAt());

        String encodedMemo = URLEncoder.encode(o.getOrderCode(), StandardCharsets.UTF_8);
        String encodedHolder = URLEncoder.encode(BANK_HOLDER, StandardCharsets.UTF_8);
        String qrUrl = "https://img.vietqr.io/image/" + BANK_ID + "-" + BANK_ACCOUNT
                + "-compact2.png?amount=" + o.getPriceVnd()
                + "&addInfo=" + encodedMemo
                + "&accountName=" + encodedHolder;

        Map<String, Object> pay = new LinkedHashMap<>();
        pay.put("bankId", BANK_ID);
        pay.put("bankName", BANK_NAME);
        pay.put("accountNumber", BANK_ACCOUNT);
        pay.put("accountHolder", BANK_HOLDER);
        pay.put("amount", o.getPriceVnd());
        pay.put("transferContent", o.getOrderCode());
        pay.put("qrUrl", qrUrl);
        m.put("paymentInfo", pay);
        return m;
    }

    private Map<String, Object> buildProfileResponse(User user) {
        String tierCode = normalizeTier(user.getVipTier());
        List<TierSpec> activeTiers = getActiveTiers();
        TierSpec current = findSpec(tierCode);
        TierSpec next = activeTiers.stream().filter(t -> t.level() == current.level() + 1).findFirst().orElse(null);

        int points = user.getVipPoints() != null ? user.getVipPoints() : 0;
        BigDecimal spent = user.getVipTotalSpent() != null ? user.getVipTotalSpent() : BigDecimal.ZERO;
        int trips = user.getVipCompletedTrips() != null ? user.getVipCompletedTrips() : 0;
        int lifetimePoints = spent.divide(BigDecimal.valueOf(10_000), 0, RoundingMode.FLOOR).intValue();

        int progress = 100;
        int tripProgress = 100;
        int spendProgress = 100;
        int pointsToNext = 0;
        long spendToNext = 0;
        int tripsToNext = 0;

        if (next != null) {
            pointsToNext = Math.max(0, next.minPoints() - lifetimePoints);
            spendToNext = Math.max(0L, next.minSpentVnd() - spent.longValue());
            tripsToNext = Math.max(0, next.minTrips() - trips);

            double spendPct = next.minSpentVnd() > 0 ? Math.min(100.0, (spent.doubleValue() * 100.0) / next.minSpentVnd()) : 100.0;
            double tripPct = next.minTrips() > 0 ? Math.min(100.0, (trips * 100.0) / next.minTrips()) : 100.0;
            spendProgress = (int) Math.round(spendPct);
            tripProgress = (int) Math.round(tripPct);

            // Both criteria required: only 100% when BOTH trips AND spend reach 100%
            if (spendPct >= 100.0 && tripPct >= 100.0) {
                progress = 100;
            } else {
                progress = Math.min(99, (int) Math.round((spendPct + tripPct) / 2.0));
            }
        }

        List<VipPointTransaction> history = txRepository.findTop30ByUserIdOrderByCreatedAtDesc(user.getId());
        List<Map<String, Object>> passOrders = passOrderRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream().limit(10).map(this::enrichOrder).toList();

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("userId", user.getId());
        out.put("username", user.getUsername());
        out.put("fullName", ((user.getFirstName() != null ? user.getFirstName() : "") + " " + (user.getLastName() != null ? user.getLastName() : "")).trim());
        out.put("vipTier", current.code());
        out.put("tierName", current.name());
        out.put("level", current.level());
        out.put("isVip", current.level() >= 2);
        out.put("autoDiscountPercent", current.autoDiscountPercent());
        out.put("maxDiscountPerBookingVnd", current.maxDiscountPerBookingVnd());
        out.put("monthlyVipDiscountLimit", current.monthlyVipDiscountLimit());
        out.put("globalMaxDiscountPercent", getGlobalMaxDiscountPercent());
        out.put("badgeClass", current.badgeClass());
        out.put("icon", current.icon());
        out.put("colorHex", current.colorHex());
        out.put("perks", current.perks());
        out.put("vipPoints", points);
        out.put("lifetimePoints", lifetimePoints);
        out.put("vipTotalSpent", spent);
        out.put("vipCompletedTrips", trips);
        out.put("vipExpiresAt", user.getVipExpiresAt());
        out.put("organicTier", computeOrganicTier(spent, trips));
        out.put("nextTier", next);
        out.put("pointsToNextTier", pointsToNext);
        out.put("spendToNextTier", spendToNext);
        out.put("tripsToNextTier", tripsToNext);
        out.put("tripProgressPercent", tripProgress);
        out.put("spendProgressPercent", spendProgress);
        out.put("progressPercent", progress);
        out.put("tiers", activeTiers);
        out.put("passes", getActivePasses());
        out.put("rewardPacks", REWARD_PACKS);
        out.put("passOrders", passOrders);
        out.put("history", history);
        return out;
    }

    private String normalizeTier(String tier) {
        if (tier == null || tier.isBlank()) return "MEMBER";
        String u = tier.trim().toUpperCase();
        return getActiveTiers().stream().anyMatch(t -> t.code().equals(u)) ? u : "MEMBER";
    }

    private TierSpec findSpec(String code) {
        List<TierSpec> active = getActiveTiers();
        return active.stream().filter(t -> t.code().equalsIgnoreCase(code)).findFirst().orElse(active.get(0));
    }

    /**
     * Strict Organic Tier Calculation: MUST satisfy BOTH completed CHECKED_OUT trips AND minimum cumulative spend (&&).
     */
    private String computeOrganicTier(BigDecimal spent, int trips) {
        long spentVal = spent != null ? spent.longValue() : 0L;
        List<TierSpec> active = getActiveTiers();
        TierSpec best = active.get(0);
        for (TierSpec spec : active) {
            if (spentVal >= spec.minSpentVnd() && trips >= spec.minTrips()) {
                best = spec;
            }
        }
        return best.code();
    }

    private String maxTier(String a, String b) {
        return findSpec(a).level() >= findSpec(b).level() ? normalizeTier(a) : normalizeTier(b);
    }

    private String formatVnd(long amount) {
        return String.format("%,dđ", amount);
    }
}
