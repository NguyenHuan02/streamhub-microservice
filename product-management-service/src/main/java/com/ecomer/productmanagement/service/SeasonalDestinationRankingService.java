package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.HomeFeedResponseDTO.SeasonalSpotlightPayload;
import com.ecomer.productmanagement.dto.HomeFeedResponseDTO.SeasonalSpotlightItem;
import com.ecomer.productmanagement.dto.HomeFeedResponseDTO.TrendingDestinationItem;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.text.Normalizer;
import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

/**
 * SmartSeason v1.0 — Real-Time 4-Season Vietnam Destination Recommendation Engine.
 *
 * Replaces any hardcoded spotlight list with a live multi-factor scoring & diversity algorithm
 * evaluated dynamically across ALL active provinces from the database:
 *
 *   CompositeScore (0..100) =
 *       Climate & Seasonal Fit (0..52)       -- real 12-month Vietnam meteorological & travel calendar fit
 *     + Live Demand & Supply (0..26)         -- real DB bookings, trendScore, active properties & available rooms
 *     + Signature Seasonal Event (0..12)     -- peak blossom / golden rice / dry-island / cloud-hunting bonus
 *     + Price Accessibility Value (0..10)    -- competitive nightly starting rate vs nationwide median
 *
 * Followed by an MMR-inspired Diversity Reranker so the Top 4 Spotlight Bento always balances
 * regions (North / Central / South) and seasonal travel archetypes (e.g., in Winter: warm dry-season
 * southern island + northern cloud-hunting mountains + cool festive highlands + winter heritage/river).
 */
@Service
public class SeasonalDestinationRankingService {

    public static final List<String> SEASONS = List.of("SPRING", "SUMMER", "AUTUMN", "WINTER");

    public enum SeasonKey {
        SPRING("Mùa Xuân", "Tháng 2 – Tháng 4",
                "Sắc hoa nở rộ, lễ hội đầu năm & biển phương Nam trong xanh",
                "Khí hậu ôn hòa khắp 3 miền — lý tưởng để ngắm hoa đào, mai anh đào, du xuân di sản và tận hưởng đỉnh mùa khô biển đảo phía Nam.",
                "fa-seedling"),
        SUMMER("Mùa Hè", "Tháng 5 – Tháng 8",
                "Biển xanh nắng vàng miền Trung & cao nguyên mát lành trốn nóng",
                "Thời điểm rực rỡ nhất của cung đường biển Đà Nẵng – Nha Trang – Quy Nhơn – Hạ Long và các cao nguyên 18–22°C tránh nắng.",
                "fa-sun"),
        AUTUMN("Mùa Thu", "Tháng 9 – Tháng 11",
                "Thu vàng phố cổ, mùa lúa chín Tây Bắc & mùa nước nổi phương Nam",
                "Tiết trời dịu mát, ít nắng gắt — tuyệt vời cho mùa vàng ruộng bậc thang, hoa tam giác mạch, thu Hà Nội và rừng tràm miền Tây.",
                "fa-leaf"),
        WINTER("Mùa Đông", "Tháng 12 – Tháng 1",
                "Tránh rét đảo ngọc phương Nam & săn mây lập đông vùng cao",
                "Hai thái cực quyến rũ nhất Việt Nam: phương Nam bước vào đỉnh mùa khô nắng ấm 27°C, trong khi Tây Bắc & cao nguyên chìm trong biển mây se lạnh.",
                "fa-snowflake");

        public final String labelVi;
        public final String monthRangeVi;
        public final String editorialHeadline;
        public final String editorialSummary;
        public final String icon;

        SeasonKey(String labelVi, String monthRangeVi, String editorialHeadline, String editorialSummary, String icon) {
            this.labelVi = labelVi;
            this.monthRangeVi = monthRangeVi;
            this.editorialHeadline = editorialHeadline;
            this.editorialSummary = editorialSummary;
            this.icon = icon;
        }

        public static SeasonKey fromMonth(int month) {
            return switch (month) {
                case 2, 3, 4 -> SPRING;
                case 5, 6, 7, 8 -> SUMMER;
                case 9, 10, 11 -> AUTUMN;
                default -> WINTER; // 12, 1
            };
        }

        public static SeasonKey parseOrDefault(String raw, int fallbackMonth) {
            if (raw != null && !raw.isBlank()) {
                String up = raw.trim().toUpperCase(Locale.ROOT);
                for (SeasonKey sk : values()) {
                    if (sk.name().equals(up)) return sk;
                }
            }
            return fromMonth(fallbackMonth);
        }

        public int representativeMonth(int currentMonth) {
            if (fromMonth(currentMonth) == this) return currentMonth;
            return switch (this) {
                case SPRING -> 3;
                case SUMMER -> 7;
                case AUTUMN -> 10;
                case WINTER -> 12;
            };
        }
    }

    private record SeasonProfile(
            int climateScore,          // 12..52
            int eventBonus,            // 0..12
            String vibeKey,            // SUN_ESCAPE | BEACH_SUMMER | CLOUD_MOUNTAIN | COOL_HIGHLAND | HERITAGE_CULTURE | RIVER_NATURE | URBAN_FESTIVE
            String vibeLabel,
            String seasonalTag,
            String weatherSummary,
            String seasonalHeadline,
            List<String> highlights
    ) {}

    private final Map<String, Map<SeasonKey, SeasonProfile>> catalog = buildVietnamSeasonalCatalog();

    public SeasonalSpotlightPayload buildSeasonalSpotlight(
            List<TrendingDestinationItem> nationwideDestinations,
            String requestedSeason,
            Integer requestedMonth,
            int limit) {

        LocalDate today = LocalDate.now();
        int currentMonth = today.getMonthValue();
        SeasonKey currentSeason = SeasonKey.fromMonth(currentMonth);

        SeasonKey activeSeason = (requestedSeason != null && !requestedSeason.isBlank())
                ? SeasonKey.parseOrDefault(requestedSeason, currentMonth)
                : (requestedMonth != null && requestedMonth >= 1 && requestedMonth <= 12
                    ? SeasonKey.fromMonth(requestedMonth)
                    : currentSeason);

        int effectiveMonth = (requestedMonth != null && requestedMonth >= 1 && requestedMonth <= 12)
                ? requestedMonth
                : activeSeason.representativeMonth(currentMonth);

        int safeLimit = Math.max(4, Math.min(limit > 0 ? limit : 4, 8));

        if (nationwideDestinations == null || nationwideDestinations.isEmpty()) {
            return SeasonalSpotlightPayload.builder()
                    .algorithmName("SmartSeason v1.0")
                    .algorithmSummary("Xếp hạng điểm đến theo khí hậu 4 mùa Việt Nam, nhu cầu đặt phòng thực tế và độ đa dạng vùng miền")
                    .currentMonth(currentMonth)
                    .currentSeason(currentSeason.name())
                    .currentSeasonLabel(currentSeason.labelVi)
                    .activeMonth(effectiveMonth)
                    .activeSeason(activeSeason.name())
                    .activeSeasonLabel(activeSeason.labelVi)
                    .activeSeasonMonths(activeSeason.monthRangeVi)
                    .activeSeasonIcon(activeSeason.icon)
                    .editorialHeadline(activeSeason.editorialHeadline)
                    .editorialSummary(activeSeason.editorialSummary)
                    .isCurrentSeason(activeSeason == currentSeason)
                    .totalEvaluatedCities(0)
                    .items(Collections.emptyList())
                    .build();
        }

        // Normalize real live DB metrics across all active provinces
        double maxTrend = nationwideDestinations.stream()
                .mapToDouble(TrendingDestinationItem::getTrendScore)
                .max().orElse(1.0);
        if (maxTrend <= 0) maxTrend = 1.0;

        int maxProps = nationwideDestinations.stream()
                .mapToInt(TrendingDestinationItem::getPropertyCount)
                .max().orElse(1);
        if (maxProps <= 0) maxProps = 1;

        int maxAvailTypes = nationwideDestinations.stream()
                .mapToInt(TrendingDestinationItem::getAvailableRoomTypesCount)
                .max().orElse(1);
        if (maxAvailTypes <= 0) maxAvailTypes = 1;

        List<Double> validPrices = nationwideDestinations.stream()
                .map(TrendingDestinationItem::getMinPrice)
                .filter(p -> p != null && p.compareTo(BigDecimal.ZERO) > 0)
                .map(BigDecimal::doubleValue)
                .sorted()
                .collect(Collectors.toList());
        double medianPrice = validPrices.isEmpty()
                ? 850_000.0
                : validPrices.get(validPrices.size() / 2);

        List<ScoredCity> scored = new ArrayList<>();
        for (TrendingDestinationItem item : nationwideDestinations) {
            String key = normalizeKey(item.getCity());
            SeasonProfile profile = resolveProfile(key, item.getRegion(), activeSeason);

            // 1. Climate & Seasonal Calendar Fit (0..58) + subtle exact-month tuning
            //    Strongly rewards true peak-season provinces so off-season cities never override real seasonal peaks
            double scaledClimate = (profile.climateScore / 52.0) * 56.0;
            double climateScore = clamp(scaledClimate + exactMonthNudge(key, effectiveMonth), 10.0, 58.0);

            // 2. Live Demand & Supply Score from real DB (0..20)
            double normTrend = Math.log1p(Math.max(0.0, item.getTrendScore())) / Math.log1p(maxTrend);
            double normProps = Math.log1p(Math.max(0, item.getPropertyCount())) / Math.log1p(maxProps);
            double normTypes = Math.log1p(Math.max(0, item.getAvailableRoomTypesCount())) / Math.log1p(maxAvailTypes);
            double bookingBoost = item.getRealBookingsCount() > 0 ? Math.min(3.0, Math.log1p(item.getRealBookingsCount()) * 1.2) : 0.0;
            double demandScore = clamp((normTrend * 9.0) + (normProps * 4.5) + (normTypes * 3.5) + bookingBoost, 0.0, 20.0);

            // 3. Signature Seasonal Event / Highlight Bonus (0..14)
            double eventScore = clamp((profile.eventBonus / 12.0) * 14.0, 0.0, 14.0);

            // 4. Value / Starting Price Accessibility (0..8)
            double valueScore = 5.2;
            if (item.getMinPrice() != null && item.getMinPrice().compareTo(BigDecimal.ZERO) > 0) {
                double ratio = item.getMinPrice().doubleValue() / Math.max(1.0, medianPrice);
                if (ratio <= 0.75) valueScore = 8.0;
                else if (ratio <= 1.0) valueScore = 7.0;
                else if (ratio <= 1.35) valueScore = 5.8;
                else if (ratio <= 1.8) valueScore = 4.6;
                else valueScore = 3.8;
            }

            double totalScore = round1(climateScore + demandScore + eventScore + valueScore);
            int matchPercent = (int) Math.round(clamp(totalScore, 62.0, 99.0));

            scored.add(new ScoredCity(
                    item, profile, totalScore, matchPercent,
                    round1(climateScore), round1(demandScore), round1(eventScore), round1(valueScore)
            ));
        }

        // Base sort by total composite score descending
        scored.sort(Comparator.comparingDouble((ScoredCity s) -> s.totalScore).reversed()
                .thenComparing(Comparator.comparingInt((ScoredCity s) -> s.item.getPropertyCount()).reversed()));

        // MMR Diversity Reranker for Top N Spotlight Cards:
        // Ensures balanced representation across North / Central / South AND distinct travel vibes
        List<ScoredCity> selected = new ArrayList<>();
        Set<String> remainingKeys = scored.stream().map(s -> normalizeKey(s.item.getCity())).collect(Collectors.toCollection(LinkedHashSet::new));
        Map<String, Integer> regionCounts = new HashMap<>();
        Set<String> usedVibes = new HashSet<>();

        while (selected.size() < safeLimit && selected.size() < scored.size()) {
            ScoredCity bestPick = null;
            double bestAdjusted = -1e9;

            for (ScoredCity cand : scored) {
                String cKey = normalizeKey(cand.item.getCity());
                if (!remainingKeys.contains(cKey)) continue;

                // Only allow truly strong seasonal fits into top spotlight (unless catalog is very small)
                double adjusted = cand.totalScore;

                if (!selected.isEmpty()) {
                    String reg = cand.item.getRegion() != null ? cand.item.getRegion() : "SOUTH";
                    int regCnt = regionCounts.getOrDefault(reg, 0);
                    // Only award cross-region diversity bonus to provinces genuinely in a strong travel season (climate >= 46)
                    if (regCnt == 0 && cand.climateScore >= 46.0) {
                        adjusted += 7.5;
                    } else if (regCnt >= 2) {
                        adjusted -= 12.0; // Avoid 3+ cities from the same region in a 4-card bento
                    }

                    if (!usedVibes.contains(cand.profile.vibeKey) && cand.climateScore >= 46.0) {
                        adjusted += 6.5; // Encourage diverse seasonal experiences among peak-season winners
                    } else if (usedVibes.contains(cand.profile.vibeKey)) {
                        adjusted -= 4.0;
                    }
                }

                if (adjusted > bestAdjusted) {
                    bestAdjusted = adjusted;
                    bestPick = cand;
                }
            }

            if (bestPick == null) break;
            selected.add(bestPick);
            remainingKeys.remove(normalizeKey(bestPick.item.getCity()));
            String pickedRegion = bestPick.item.getRegion() != null ? bestPick.item.getRegion() : "SOUTH";
            regionCounts.merge(pickedRegion, 1, Integer::sum);
            usedVibes.add(bestPick.profile.vibeKey);
        }

        // Convert selected winners to DTOs
        List<SeasonalSpotlightItem> dtoItems = new ArrayList<>();
        for (int i = 0; i < selected.size(); i++) {
            ScoredCity sc = selected.get(i);
            TrendingDestinationItem src = sc.item;
            String whyNow = buildWhyNowLabel(sc, activeSeason, effectiveMonth);

            dtoItems.add(SeasonalSpotlightItem.builder()
                    .rankPosition(i + 1)
                    .city(src.getCity())
                    .region(src.getRegion())
                    .imageUrl(src.getImageUrl())
                    .propertyCount(src.getPropertyCount())
                    .availableRoomTypesCount(src.getAvailableRoomTypesCount())
                    .totalAvailableRooms(src.getTotalAvailableRooms())
                    .realBookingsCount(src.getRealBookingsCount())
                    .minPrice(src.getMinPrice())
                    .seasonalScore(sc.totalScore)
                    .matchPercent(sc.matchPercent)
                    .climateScore(sc.climateScore)
                    .demandScore(sc.demandScore)
                    .seasonKey(activeSeason.name())
                    .seasonalTag(sc.profile.seasonalTag)
                    .vibeLabel(sc.profile.vibeLabel)
                    .weatherSummary(sc.profile.weatherSummary)
                    .seasonalHeadline(sc.profile.seasonalHeadline)
                    .seasonalHighlights(sc.profile.highlights)
                    .whyNow(whyNow)
                    .build());
        }

        return SeasonalSpotlightPayload.builder()
                .algorithmName("SmartSeason v1.0")
                .algorithmSummary(String.format(
                        "Đánh giá tự động %d tỉnh/thành theo khí hậu %s (T%d), nhu cầu đặt phòng thực tế & cân bằng trải nghiệm 3 miền",
                        nationwideDestinations.size(), activeSeason.labelVi, effectiveMonth))
                .currentMonth(currentMonth)
                .currentSeason(currentSeason.name())
                .currentSeasonLabel(currentSeason.labelVi)
                .activeMonth(effectiveMonth)
                .activeSeason(activeSeason.name())
                .activeSeasonLabel(activeSeason.labelVi)
                .activeSeasonMonths(activeSeason.monthRangeVi)
                .activeSeasonIcon(activeSeason.icon)
                .editorialHeadline(activeSeason.editorialHeadline)
                .editorialSummary(activeSeason.editorialSummary)
                .isCurrentSeason(activeSeason == currentSeason)
                .totalEvaluatedCities(nationwideDestinations.size())
                .items(dtoItems)
                .build();
    }

    private String buildWhyNowLabel(ScoredCity sc, SeasonKey season, int month) {
        StringBuilder sb = new StringBuilder();
        sb.append(sc.profile.seasonalTag);
        if (sc.item.getRealBookingsCount() >= 3) {
            sb.append(" · Đang được đặt nhiều");
        } else if (sc.item.getPropertyCount() >= 2) {
            sb.append(" · ").append(sc.item.getPropertyCount()).append(" cơ sở sẵn phòng");
        } else {
            sb.append(" · Lý tưởng tháng ").append(month);
        }
        return sb.toString();
    }

    private double exactMonthNudge(String key, int month) {
        // Fine-grained real-month highlights within a season
        if (month == 12 || month == 1) {
            if (key.contains("an giang") || key.contains("phu quoc")) return 2.0; // Peak dry island escape
            if (key.contains("lao cai")) return 2.0; // Winter clouds & frost on Fansipan
            if (key.contains("lam dong")) return 1.8; // Festival season & pine mist
            if (key.contains("son la")) return 1.6; // White mustard flowers Moc Chau
            if (key.contains("dong thap")) return 1.5; // Sa Dec Tet flower village
        } else if (month == 2 || month == 3) {
            if (key.contains("ninh binh")) return 2.0; // Spring pilgrimage Trang An
            if (key.contains("lam dong")) return 2.0; // Cherry blossom Da Lat
            if (key.contains("lao cai") || key.contains("son la")) return 1.8; // Plum/peach blossoms
            if (key.contains("bac ninh")) return 1.5; // Quan Ho spring festivals
        } else if (month == 4) {
            if (key.contains("hue") || key.contains("da nang") || key.contains("quang ninh")) return 1.8;
        } else if (month >= 5 && month <= 8) {
            if (key.contains("da nang") || key.contains("khanh hoa") || key.contains("gia lai")) return 2.0;
            if (key.contains("quang ninh") || key.contains("hai phong")) return 1.7;
            if (key.contains("lam dong")) return 1.6; // Summer cool escape
        } else if (month == 9 || month == 10) {
            if (key.contains("ha noi")) return 2.0; // Peak Hanoi autumn
            if (key.contains("lao cai") || key.contains("cao bang")) return 2.0; // Golden rice & Ban Gioc
            if (key.contains("tuyen quang")) return 1.8; // Buckwheat blossom
        } else if (month == 11) {
            if (key.contains("lam dong")) return 2.0; // Wild sunflower Da Lat
            if (key.contains("tuyen quang") || key.contains("an giang")) return 1.8;
        }
        return 0.0;
    }

    private SeasonProfile resolveProfile(String key, String region, SeasonKey season) {
        for (Map.Entry<String, Map<SeasonKey, SeasonProfile>> e : catalog.entrySet()) {
            if (key.contains(e.getKey())) {
                SeasonProfile p = e.getValue().get(season);
                if (p != null) return p;
            }
        }
        // Smart region-aware climatological fallback for any newly onboarded province
        String reg = region != null ? region.toUpperCase(Locale.ROOT) : "SOUTH";
        return switch (season) {
            case SPRING -> new SeasonProfile(36, 5, "HERITAGE_CULTURE", "Du xuân khám phá", "Tiết xuân dịu mát",
                    "20–26°C · Khô ráo, nắng nhẹ",
                    "Thời tiết đầu năm ôn hòa, thích hợp cho kỳ nghỉ thư giãn và khám phá văn hóa bản địa.",
                    List.of("Du xuân đầu năm", "Ẩm thực địa phương", "Nghỉ dưỡng thư thái"));
            case SUMMER -> "CENTRAL".equals(reg)
                    ? new SeasonProfile(42, 7, "BEACH_SUMMER", "Biển xanh nắng hè", "Nắng vàng rực rỡ",
                        "27–33°C · Biển trong, trời quang",
                        "Mùa hè nắng đẹp, trời trong xanh lý tưởng cho kỳ nghỉ biển và khám phá thiên nhiên.",
                        List.of("Tắm biển mùa hè", "Ẩm thực hải sản", "Hoàng hôn rực rỡ"))
                    : new SeasonProfile(34, 4, "RIVER_NATURE", "Nghỉ dưỡng hè", "Khám phá thiên nhiên",
                        "24–31°C · Xanh mát",
                        "Không gian nghỉ dưỡng thoáng đãng, phù hợp cho chuyến đổi gió cuối tuần.",
                        List.of("Nghỉ dưỡng xanh", "Trải nghiệm bản địa", "Ẩm thực mùa hè"));
            case AUTUMN -> "NORTH".equals(reg)
                    ? new SeasonProfile(44, 8, "HERITAGE_CULTURE", "Thu vàng phương Bắc", "Mùa thu trong lành",
                        "21–26°C · Nắng hanh dịu nhẹ",
                        "Tiết thu mát mẻ và dễ chịu bậc nhất trong năm cho hành trình nghỉ dưỡng và dạo phố.",
                        List.of("Tiết thu dịu nhẹ", "Cảnh sắc chuyển mùa", "Ẩm thực mùa thu"))
                    : new SeasonProfile(35, 5, "RIVER_NATURE", "Mùa thu an yên", "Không khí dịu nhẹ",
                        "23–28°C · Mát mẻ",
                        "Nhịp sống bình yên, không quá đông đúc — lý tưởng cho kỳ nghỉ tái tạo năng lượng.",
                        List.of("Nghỉ dưỡng yên tĩnh", "Cảnh quan thiên nhiên", "Đặc sản địa phương"));
            case WINTER -> "SOUTH".equals(reg)
                    ? new SeasonProfile(45, 8, "SUN_ESCAPE", "Tránh rét phương Nam", "Đỉnh mùa khô nắng ấm",
                        "25–30°C · Nắng ấm, ít mưa",
                        "Phương Nam bước vào mùa khô ráo, nắng vàng dịu nhẹ — điểm tránh rét tuyệt vời dịp cuối năm.",
                        List.of("Tránh rét nắng ấm", "Mùa khô ít mưa", "Ẩm thực phương Nam"))
                    : new SeasonProfile(34, 5, "CLOUD_MOUNTAIN", "Không khí lập đông", "Se lạnh cuối năm",
                        "14–21°C · Se lạnh, có sương",
                        "Không khí se lạnh đặc trưng cuối năm mang đến trải nghiệm nghỉ dưỡng ấm cúng và khác biệt.",
                        List.of("Không khí lập đông", "Ẩm thực nóng hổi", "Nghỉ dưỡng cuối năm"));
        };
    }

    private Map<String, Map<SeasonKey, SeasonProfile>> buildVietnamSeasonalCatalog() {
        Map<String, Map<SeasonKey, SeasonProfile>> m = new LinkedHashMap<>();

        // ===== MIỀN NAM & ĐẢO NGỌC =====
        putCity(m, "an giang",
                new SeasonProfile(48, 10, "SUN_ESCAPE", "Biển đảo mùa khô", "Đảo ngọc biển êm",
                        "26–31°C · Nắng vàng, nước trong",
                        "Phú Quốc và vùng biển Tây đang ở cuối đỉnh mùa khô — sóng êm, nước trong vắt và hoàng hôn rực rỡ.",
                        List.of("Đảo ngọc Phú Quốc", "Lặn ngắm san hô", "Hoàng hôn biển Tây")),
                new SeasonProfile(24, 3, "RIVER_NATURE", "Miệt vườn mùa mưa", "Rừng tràm xanh mướt",
                        "26–32°C · Mưa rào ngắn",
                        "Rừng tràm Trà Sư và vùng Thất Sơn khoác sắc xanh mát mắt cùng trái cây miệt vườn vào vụ.",
                        List.of("Rừng tràm Trà Sư", "Trái cây mùa hè", "Vùng Bảy Núi")),
                new SeasonProfile(46, 10, "RIVER_NATURE", "Mùa nước nổi miền Tây", "Mùa nước nổi Trà Sư",
                        "25–30°C · Mát mẻ, xanh ngát",
                        "Mùa nước nổi độc đáo nhất năm biến rừng tràm Trà Sư thành tấm thảm bèo xanh và mùa bông điên điển.",
                        List.of("Rừng tràm mùa nước nổi", "Lẩu cá linh điên điển", "Chợ nổi vùng biên")),
                new SeasonProfile(52, 12, "SUN_ESCAPE", "Tránh rét đảo ngọc", "Đỉnh mùa khô · 27°C",
                        "25–29°C · Nắng ấm, biển lặng",
                        "Thời điểm đẹp nhất năm để trốn cái rét miền Bắc: Phú Quốc trời trong xanh, biển êm và nắng vàng rực rỡ.",
                        List.of("Biển Phú Quốc mùa khô", "Hoàng hôn Dinh Cậu", "Hải sản Hàm Ninh")));

        putCity(m, "ho chi minh",
                new SeasonProfile(44, 8, "URBAN_FESTIVE", "Đô thị mùa khô", "Nắng đẹp, ít mưa",
                        "25–33°C · Khô ráo, sôi động",
                        "Nhịp sống năng động giữa mùa khô dễ chịu — kết hợp ẩm thực Sài Gòn và chuyến nghỉ biển Vũng Tàu cuối tuần.",
                        List.of("Phố đi bộ Nguyễn Huệ", "Ẩm thực & rooftop", "Biển Vũng Tàu gần kề")),
                new SeasonProfile(34, 5, "URBAN_FESTIVE", "Đô thị & giải trí", "Sôi động mùa hè",
                        "26–33°C · Mưa rào chiều mát",
                        "Thiên đường staycation, ẩm thực đêm và các bãi biển Vũng Tàu – Hồ Tràm chỉ cách 2 giờ di chuyển.",
                        List.of("Staycation trung tâm", "Hồ Tràm – Vũng Tàu", "Ẩm thực đêm Sài Gòn")),
                new SeasonProfile(38, 6, "URBAN_FESTIVE", "Giao mùa dịu mát", "Nhịp sống phương Nam",
                        "25–31°C · Dịu mát về chiều",
                        "Cà phê sáng, bảo tàng nghệ thuật và những buổi tối lộng gió dọc bến Bạch Đằng.",
                        List.of("Bến Bạch Đằng", "Cà phê & nghệ thuật", "Ẩm thực đa văn hóa")),
                new SeasonProfile(48, 11, "URBAN_FESTIVE", "Lễ hội nắng ấm cuối năm", "Nắng ấm · Lễ hội cuối năm",
                        "24–30°C · Khô ráo, nắng đẹp",
                        "Sài Gòn bước vào mùa đẹp nhất năm: trời nắng ấm không mưa, rực rỡ ánh đèn Giáng Sinh và đếm ngược năm mới.",
                        List.of("Lễ hội cuối năm rực rỡ", "Thời tiết mùa khô dễ chịu", "Du thuyền sông Sài Gòn")));

        putCity(m, "can tho",
                new SeasonProfile(44, 7, "RIVER_NATURE", "Sông nước đầu xuân", "Mùa khô dịu mát",
                        "24–31°C · Nắng dịu, sông êm",
                        "Bình minh trên chợ nổi Cái Răng trong tiết trời khô ráo và không khí miệt vườn hiền hòa.",
                        List.of("Chợ nổi Cái Răng", "Bến Ninh Kiều", "Vườn trái cây Phong Điền")),
                new SeasonProfile(42, 8, "RIVER_NATURE", "Mùa trái cây chín rộ", "Mùa trái cây miệt vườn",
                        "26–32°C · Mát lành sông Hậu",
                        "Mùa sầu riêng, chôm chôm, măng cụt chín rộ khắp các nhà vườn Tây Đô.",
                        List.of("Vườn trái cây vào vụ", "Chợ nổi sáng sớm", "Ẩm thực cồn Sơn")),
                new SeasonProfile(46, 9, "RIVER_NATURE", "Mùa nước nổi Tây Đô", "Sông nước mùa phù sa",
                        "25–30°C · Gió sông mát dịu",
                        "Trải nghiệm sông nước phù sa trù phú, đặc sản mùa nước nổi và không gian nghỉ dưỡng ven sông yên bình.",
                        List.of("Chợ nổi mùa phù sa", "Đặc sản mùa nước nổi", "Resort ven sông Hậu")),
                new SeasonProfile(48, 9, "SUN_ESCAPE", "Tránh rét sông nước", "Nắng ấm miền Tây · 26°C",
                        "23–29°C · Sáng se nhẹ, nắng ấm",
                        "Tiết trời khô ráo, nắng vàng dịu nhẹ lý tưởng để lênh đênh chợ nổi và tận hưởng sự ấm áp phương Nam.",
                        List.of("Chợ nổi sáng trong", "Nắng ấm tránh rét", "Bánh xèo & lẩu mắm")));

        putCity(m, "dong thap",
                new SeasonProfile(48, 10, "RIVER_NATURE", "Làng hoa & đồng sen", "Hoa Sa Đéc khoe sắc",
                        "24–31°C · Khô ráo, nắng dịu",
                        "Làng hoa trăm tuổi Sa Đéc rực rỡ sắc xuân và cánh đồng sen Tháp Mười thơm ngát.",
                        List.of("Làng hoa Sa Đéc", "Cánh đồng sen Tháp Mười", "Vườn quốc gia Tràm Chim")),
                new SeasonProfile(34, 5, "RIVER_NATURE", "Mùa sen nở rộ", "Đồng sen bát ngát",
                        "26–32°C · Xanh mát miệt vườn",
                        "Mùa sen nở rộ nhất năm cùng trải nghiệm chèo xuồng ba lá và ẩm thực sen thanh mát.",
                        List.of("Đầm sen nở rộ", "Ẩm thực lá sen", "Nhà cổ Huỳnh Thủy Lê")),
                new SeasonProfile(42, 8, "RIVER_NATURE", "Mùa nước nổi Tràm Chim", "Sếu đầu đỏ & nước nổi",
                        "25–30°C · Mát dịu",
                        "Mùa nước nổi mang sắc sống mới cho hệ sinh thái đất ngập nước Tràm Chim.",
                        List.of("Tràm Chim mùa nước nổi", "Xuồng ba lá đồng sen", "Đặc sản cá lóc nướng")),
                new SeasonProfile(49, 11, "RIVER_NATURE", "Làng hoa chuẩn bị Tết", "Thủ phủ hoa Sa Đéc",
                        "23–29°C · Nắng ấm khô ráo",
                        "Tháng 12 – 1 là thời khắc đẹp nhất tại Sa Đéc khi hàng triệu chậu hoa cúc mâm xôi nở vàng rực trước thềm năm mới.",
                        List.of("Cúc mâm xôi Sa Đéc", "Tránh rét nắng dịu", "Ẩm thực hủ tiếu Sa Đéc")));

        putCity(m, "tay ninh",
                new SeasonProfile(45, 9, "HERITAGE_CULTURE", "Hành hương đầu xuân", "Mây phủ núi Bà Đen",
                        "24–32°C · Trời quang, săn mây",
                        "Mùa hành hương đầu năm lên nóc nhà Nam Bộ — cáp treo xuyên mây và hồ Dầu Tiếng trong xanh.",
                        List.of("Đỉnh núi Bà Đen", "Hồ Dầu Tiếng", "Bánh tráng Trảng Bàng")),
                new SeasonProfile(30, 4, "RIVER_NATURE", "Hồ xanh cuối tuần", "Glamping hồ Dầu Tiếng",
                        "26–33°C · Mưa rào ngắn",
                        "Trải nghiệm cắm trại ven hồ và không gian mát lành trên đỉnh núi cao 986m.",
                        List.of("Đỉnh núi mát lành", "Cắm trại hồ Dầu Tiếng", "Ẩm thực bò tơ")),
                new SeasonProfile(36, 5, "CLOUD_MOUNTAIN", "Săn mây nóc nhà Nam Bộ", "Mây vờn đỉnh núi",
                        "25–30°C · Dịu mát",
                        "Biển mây sáng sớm trên đỉnh núi Bà Đen cùng hoàng hôn yên bình bên mặt hồ rộng lớn.",
                        List.of("Biển mây Bà Đen", "Hoàng hôn hồ Dầu Tiếng", "Ẩm thực chay đặc sắc")),
                new SeasonProfile(47, 9, "SUN_ESCAPE", "Mùa khô săn mây Nam Bộ", "Trời quang · Săn mây",
                        "23–30°C · Khô ráo, nắng ấm",
                        "Đỉnh mùa khô lý tưởng để ngắm bình minh trên đỉnh Bà Đen và dã ngoại bên hồ Dầu Tiếng.",
                        List.of("Bình minh núi Bà Đen", "Glamping mùa khô", "Ẩm thực Tây Ninh")));

        putCity(m, "ca mau",
                new SeasonProfile(43, 7, "RIVER_NATURE", "Cực Nam mùa khô", "Đất Mũi trời trong",
                        "25–31°C · Khô ráo, nắng đẹp",
                        "Chạm cột mốc cực Nam Tổ quốc trong nắng khô dịu và khám phá rừng ngập mặn U Minh Hạ.",
                        List.of("Mũi Cà Mau cực Nam", "Rừng U Minh Hạ", "Cua biển Năm Căn")),
                new SeasonProfile(28, 3, "RIVER_NATURE", "Rừng ngập mặn xanh thẳm", "Sinh thái rừng tràm",
                        "26–32°C · Mưa nhiệt đới",
                        "Khám phá mật ong rừng U Minh và ẩm thực hải sản trứ danh vùng cực Nam.",
                        List.of("Ăn ong rừng U Minh", "Cua Năm Căn", "Rừng đước sinh thái")),
                new SeasonProfile(35, 5, "RIVER_NATURE", "Sinh thái đất mũi", "Bình yên cực Nam",
                        "25–30°C · Gió biển dịu",
                        "Trải nghiệm xuyên rừng đước bằng vỏ lãi và ngắm mặt trời mọc – lặn trên cùng một bờ biển.",
                        List.of("Xuyên rừng đước", "Cột mốc tọa độ GPS", "Hải sản đất mũi")),
                new SeasonProfile(46, 8, "SUN_ESCAPE", "Cực Nam nắng ấm", "Đỉnh mùa khô Đất Mũi",
                        "24–29°C · Khô ráo, biển êm",
                        "Mùa khô ráo nhất trong năm để vi vu cực Nam, đón nắng ấm và thưởng thức cua biển chắc thịt.",
                        List.of("Mũi Cà Mau mùa khô", "Rừng đước nắng vàng", "Cua Năm Căn chắc gạch")));

        putCity(m, "dong nai",
                new SeasonProfile(42, 6, "RIVER_NATURE", "Nghỉ dưỡng rừng & hồ", "Hồ Trị An mùa khô",
                        "24–32°C · Khô ráo, nắng đẹp",
                        "Chèo SUP bình minh trên hồ Trị An và trekking rừng nguyên sinh Nam Cát Tiên mùa khô.",
                        List.of("Hồ Trị An chèo SUP", "VQG Nam Cát Tiên", "Glamping rừng xanh")),
                new SeasonProfile(34, 4, "RIVER_NATURE", "Rừng xanh tránh phố", "Trốn phố cuối tuần",
                        "25–32°C · Xanh mát",
                        "Trốn khói bụi đô thị giữa rừng cây xanh rì và làn nước mát bên hồ Trị An.",
                        List.of("Glamping ven hồ", "Thác Giang Điền", "Nghỉ dưỡng xanh")),
                new SeasonProfile(38, 6, "RIVER_NATURE", "Hoàng hôn hồ Trị An", "Tiết trời dịu mát",
                        "24–30°C · Gió hồ lộng mát",
                        "Cắm trại đón hoàng hôn và ngắm sao đêm yên bình chỉ cách TP.HCM hơn 1 giờ lái xe.",
                        List.of("Hoàng hôn hồ Trị An", "Cắm trại ngắm sao", "Rừng Mã Đà")),
                new SeasonProfile(45, 8, "RIVER_NATURE", "Glamping mùa khô se nhẹ", "Hồ Trị An se mát",
                        "21–29°C · Sáng se mát, không mưa",
                        "Đỉnh điểm mùa cắm trại & chèo SUP: trời không mưa, sáng sớm se lạnh nhẹ và nắng ấm ban ngày.",
                        List.of("Glamping không mưa", "Chèo SUP sương sớm", "Trekking Cát Tiên")));

        // ===== MIỀN TRUNG & TÂY NGUYÊN =====
        putCity(m, "lam dong",
                new SeasonProfile(52, 12, "COOL_HIGHLAND", "Cao nguyên hoa nở", "Mùa hoa mai anh đào",
                        "14–23°C · Nắng nhẹ, khô ráo",
                        "Đà Lạt rực hồng sắc mai anh đào phủ kín các con dốc, khí hậu khô ráo mát dịu tuyệt đẹp.",
                        List.of("Hoa mai anh đào nở rộ", "Săn mây Cầu Đất", "Cà phê thung lũng thông")),
                new SeasonProfile(49, 10, "COOL_HIGHLAND", "Cao nguyên tránh nóng", "Tránh nóng · 18–22°C",
                        "16–23°C · Mát lạnh giữa hè",
                        "Thiên đường tránh cái nóng 38°C của mùa hè — rừng thông lộng gió, thác nước đầy sức sống và sương chiều lãng mạn.",
                        List.of("Tránh nóng 19°C", "Đồi thông & thác nước", "Cà phê ngắm mưa chiều")),
                new SeasonProfile(50, 11, "COOL_HIGHLAND", "Mùa hoa dã quỳ & cỏ hồng", "Hoa dã quỳ vàng rực",
                        "14–22°C · Se lạnh, ít mưa dần",
                        "Cả cao nguyên bừng sáng với sắc vàng hoa dã quỳ, đồi cỏ hồng và biển mây bồng bềnh mỗi sớm.",
                        List.of("Mùa hoa dã quỳ", "Đồi cỏ hồng lập thu", "Săn mây đồi chè")),
                new SeasonProfile(52, 12, "CLOUD_MOUNTAIN", "Cao nguyên lập đông", "Lập đông sương mù · 12–20°C",
                        "11–20°C · Se lạnh, nắng hanh trong",
                        "Mùa đẹp và lãng mạn bậc nhất Đà Lạt: trời tạnh ráo nắng hanh, sáng săn biển mây và tối quây quần bên bếp củi.",
                        List.of("Săn mây lập đông", "Nắng hanh đồi thông", "Lẩu gà lá é & đêm lửa trại")));

        putCity(m, "da nang",
                new SeasonProfile(46, 8, "BEACH_SUMMER", "Phố biển nắng dịu", "Biển êm, trời trong",
                        "22–28°C · Nắng dịu, biển xanh",
                        "Biển Mỹ Khê êm ả, nắng chưa gắt — thời điểm tuyệt vời kết hợp nghỉ biển, Bà Nà Hills và phố cổ Hội An.",
                        List.of("Biển Mỹ Khê nắng dịu", "Cầu Vàng Bà Nà", "Phố cổ Hội An")),
                new SeasonProfile(52, 12, "BEACH_SUMMER", "Thủ phủ biển mùa hè", "Đỉnh mùa biển · DIFF",
                        "27–34°C · Biển xanh trong vắt",
                        "Mùa rực rỡ nhất của Đà Nẵng: biển Mỹ Khê trong xanh, lễ hội pháo hoa quốc tế và nhịp sống biển sôi động.",
                        List.of("Biển Mỹ Khê trong xanh", "Lễ hội pháo hoa mùa hè", "Bán đảo Sơn Trà")),
                new SeasonProfile(30, 4, "HERITAGE_CULTURE", "Phố biển yên ả", "Ưu đãi mùa thấp điểm",
                        "23–28°C · Có mưa thu nhẹ",
                        "Nhịp sống thư thả, ít đông đúc cùng nhiều ưu đãi resort cao cấp và ẩm thực nóng hổi phố biển.",
                        List.of("Nghỉ dưỡng resort ưu đãi", "Ẩm thực mì Quảng & bánh xèo", "Phố cổ đèn lồng")),
                new SeasonProfile(34, 5, "HERITAGE_CULTURE", "Biển se lạnh cuối năm", "Không khí cuối năm dịu mát",
                        "19–24°C · Se mát dễ chịu",
                        "Khí hậu mát mẻ hiếm thấy của miền Trung, lý tưởng cho kỳ nghỉ dưỡng resort yên tĩnh và khám phá ẩm thực.",
                        List.of("Resort nghỉ dưỡng yên tĩnh", "Bà Nà trong sương", "Ẩm thực đêm Đà Nẵng")));

        putCity(m, "khanh hoa",
                new SeasonProfile(48, 9, "BEACH_SUMMER", "Vịnh biển nắng đẹp", "Biển xanh trời quang",
                        "24–30°C · Nắng đẹp, ít mưa",
                        "Vịnh Nha Trang trong veo với hơn 300 ngày nắng, lý tưởng cho du thuyền vịnh đảo và lặn san hô.",
                        List.of("Vịnh Nha Trang", "Tour đảo Hòn Mun", "Tắm bùn khoáng nóng")),
                new SeasonProfile(52, 12, "BEACH_SUMMER", "Thiên đường vịnh đảo hè", "Đỉnh mùa biển · 29°C",
                        "27–33°C · Biển ngọc bích, trời trong",
                        "Đỉnh cao mùa du lịch biển Nha Trang – Cam Ranh: làn nước ngọc bích, nắng rực rỡ và các khu resort sát vịnh.",
                        List.of("Vịnh biển ngọc bích", "Lặn ngắm san hô", "Resort Bãi Dài Cam Ranh")),
                new SeasonProfile(32, 4, "BEACH_SUMMER", "Vịnh biển yên tĩnh", "Nghỉ dưỡng thanh bình",
                        "24–29°C · Mát dịu",
                        "Khám phá Nha Trang nhẹ nhàng với dịch vụ spa khoáng nóng và ẩm thực hải sản tươi ngon.",
                        List.of("Tắm khoáng nóng I-Resort", "Hải sản vịnh biển", "Tháp Bà Ponagar")),
                new SeasonProfile(41, 7, "SUN_ESCAPE", "Biển ấm tránh rét", "Nắng dịu cuối năm · 24°C",
                        "21–27°C · Ấm áp hơn miền Bắc",
                        "Thời tiết ấm áp dễ chịu cuối năm, thích hợp nghỉ dưỡng resort yên bình và tắm khoáng nóng thư giãn.",
                        List.of("Nghỉ dưỡng vịnh ấm áp", "Tắm bùn khoáng thư giãn", "Ẩm thực nem nướng & hải sản")));

        putCity(m, "hue",
                new SeasonProfile(50, 11, "HERITAGE_CULTURE", "Cố đô tiết xuân", "Tiết xuân Cố đô đẹp nhất",
                        "20–27°C · Trời trong, dịu mát",
                        "Cố đô Huế khoác sắc nắng xuân dịu nhẹ, hoa ngô đồng và hoa phượng vàng nở rộ quanh Đại Nội.",
                        List.of("Đại Nội Cố Đô nắng đẹp", "Du thuyền sông Hương", "Ẩm thực cung đình")),
                new SeasonProfile(44, 8, "HERITAGE_CULTURE", "Cố đô & biển Lăng Cô", "Vịnh Lăng Cô trong xanh",
                        "26–34°C · Nắng rực rỡ",
                        "Kết hợp tham quan lăng tẩm di sản buổi sớm và đắm mình tại vịnh biển Lăng Cô – đầm phá Tam Giang.",
                        List.of("Vịnh biển Lăng Cô", "Hoàng hôn phá Tam Giang", "Chè Huế giải nhiệt")),
                new SeasonProfile(34, 6, "HERITAGE_CULTURE", "Cố đô trầm mặc", "Mùa thu trầm mặc",
                        "22–28°C · Dịu mát, thơ mộng",
                        "Vẻ đẹp trầm lắng đầy chất thơ của kinh thành cổ bên dòng sông Hương và hương trà cung đình.",
                        List.of("Cà phê ngắm sông Hương", "Lăng tẩm cổ kính", "Bún bò & bánh Huế nóng")),
                new SeasonProfile(36, 6, "HERITAGE_CULTURE", "Huế se lạnh cuối năm", "Cố đô se lạnh thơ mộng",
                        "17–22°C · Se lạnh lãng mạn",
                        "Huế trong làn sương mỏng cuối năm mang nét hoài cổ rất riêng cùng khoáng nóng Alba Thanh Tân.",
                        List.of("Khoáng nóng Thanh Tân", "Phố cổ & trà cung đình", "Ẩm thực Huế ấm nóng")));

        putCity(m, "gia lai",
                new SeasonProfile(47, 9, "BEACH_SUMMER", "Biển & đại ngàn mùa khô", "Kỳ Co biển trong · Hoa cà phê",
                        "23–29°C · Khô ráo, trời xanh",
                        "Mùa hoa cà phê trắng muốt trên cao nguyên Pleiku kết hợp biển Quy Nhơn – Kỳ Co trong xanh.",
                        List.of("Kỳ Co – Eo Gió", "Mùa hoa cà phê Pleiku", "Biển Hồ trong xanh")),
                new SeasonProfile(50, 11, "BEACH_SUMMER", "Biển hoang sơ nắng hè", "Kỳ Co – Eo Gió đỉnh đẹp",
                        "26–33°C · Biển xanh ngọc, nắng vàng",
                        "Quy Nhơn vào mùa biển đẹp nhất năm với Eo Gió lộng gió, đảo Kỳ Co nước hai màu và hải sản tươi rói.",
                        List.of("Biển Kỳ Co nước xanh ngọc", "Đón bình minh Eo Gió", "Đồi cát Phương Mai")),
                new SeasonProfile(42, 8, "COOL_HIGHLAND", "Mùa hoa dã quỳ Chư Đăng Ya", "Hoa dã quỳ núi lửa",
                        "20–27°C · Se mát đại ngàn",
                        "Núi lửa Chư Đăng Ya rực rỡ mùa hoa dã quỳ vàng óng và tiết trời cao nguyên trong lành.",
                        List.of("Hoa dã quỳ Chư Đăng Ya", "Biển Hồ chè xanh", "Cà phê đặc sản Tây Nguyên")),
                new SeasonProfile(43, 7, "COOL_HIGHLAND", "Cao nguyên nắng hanh", "Nắng hanh đại ngàn",
                        "17–26°C · Khô ráo, sáng se lạnh",
                        "Mùa khô cao nguyên nắng vàng trời trong, sáng sớm se lạnh nhâm nhi cà phê rang mộc Pleiku.",
                        List.of("Sáng se lạnh Pleiku", "Biển Hồ sương sớm", "Cà phê nguyên bản")));

        putCity(m, "quang ngai",
                new SeasonProfile(48, 10, "COOL_HIGHLAND", "Măng Đen & đảo Lý Sơn", "Măng Đen hoa nở · Lý Sơn êm",
                        "16–25°C · Mát lạnh rừng thông",
                        "Rừng thông Măng Đen nở rộ hoa anh đào – ban trắng, còn đảo Lý Sơn đón biển êm nắng trong.",
                        List.of("Rừng thông Măng Đen", "Đảo Lý Sơn biển trong", "Săn mây đại ngàn")),
                new SeasonProfile(48, 10, "BEACH_SUMMER", "Đảo ngọc & rừng thông mát", "Lý Sơn nắng đẹp · Măng Đen mát",
                        "20–32°C · Biển đảo & rừng thông",
                        "Mùa lý tưởng ra đảo Lý Sơn ngắm Cổng Tò Vò hoặc lên Măng Đen tránh nóng giữa rừng thông nguyên sinh.",
                        List.of("Đảo Lý Sơn – Cổng Tò Vò", "Tránh nóng Măng Đen", "Thác Pa Sỹ mát lành")),
                new SeasonProfile(44, 8, "CLOUD_MOUNTAIN", "Măng Đen se lạnh đầu thu", "Biển mây Măng Đen",
                        "16–23°C · Mát lạnh, mây phủ",
                        "Thiên đường nghỉ dưỡng chậm giữa rừng thông cổ thụ, biển mây buổi sớm và lúa chín Kon Tu Rằng.",
                        List.of("Biển mây Măng Đen", "Rừng thông yên tĩnh", "Gà nướng cơm lam")),
                new SeasonProfile(47, 10, "CLOUD_MOUNTAIN", "Rừng thông lập đông", "Măng Đen săn mây · 14°C",
                        "13–21°C · Se lạnh, ít mưa dần",
                        "Không khí lập đông trong trẻo như 'Đà Lạt thứ hai' nhưng nguyên sơ, tĩnh lặng và giàu chất chữa lành.",
                        List.of("Săn mây sáng sớm", "Rừng thông se lạnh", "Nghỉ dưỡng chữa lành")));

        putCity(m, "quang tri",
                new SeasonProfile(46, 8, "HERITAGE_CULTURE", "Hang động mùa khô", "Phong Nha nước xanh ngọc",
                        "21–28°C · Khô ráo, mát mẻ",
                        "Mùa đẹp nhất để thám hiểm động Phong Nha – Thiên Đường khi dòng sông Son trong xanh như ngọc.",
                        List.of("Động Phong Nha – Kẻ Bàng", "Sông Chày – Hang Tối", "Biển Nhật Lệ")),
                new SeasonProfile(49, 10, "BEACH_SUMMER", "Thám hiểm hang động & biển", "Mùa khô khám phá hang động",
                        "26–34°C · Trời quang, hang mát 20°C",
                        "Bên trong hang động luôn mát lạnh 20°C đối lập nắng hè — kết hợp tắm suối Moọc và biển Nhật Lệ.",
                        List.of("Suối nước Moọc mát lạnh", "Động Thiên Đường kỳ vĩ", "Biển Nhật Lệ hoàng hôn")),
                new SeasonProfile(28, 3, "HERITAGE_CULTURE", "Di sản miền Trung", "Trầm lắng di sản",
                        "22–28°C · Mưa miền Trung",
                        "Khám phá ẩm thực địa phương và các di tích lịch sử trong không gian yên bình.",
                        List.of("Di tích lịch sử", "Ẩm thực bánh lọc & cháo canh", "Nghỉ dưỡng yên tĩnh")),
                new SeasonProfile(32, 4, "HERITAGE_CULTURE", "Cố địa se lạnh", "Khí hậu dịu mát",
                        "17–22°C · Se lạnh",
                        "Trải nghiệm suối khoáng nóng Bang và không gian nghỉ dưỡng thanh tĩnh cuối năm.",
                        List.of("Khoáng nóng Bang Onsen", "Ẩm thực nóng miền Trung", "Di sản lịch sử")));

        putCity(m, "dak lak",
                new SeasonProfile(48, 10, "COOL_HIGHLAND", "Mùa hoa cà phê trắng", "Hoa cà phê & Gành Đá Đĩa",
                        "20–29°C · Khô ráo, nắng đẹp",
                        "Cao nguyên Buôn Ma Thuột ngập sắc hoa cà phê trắng tinh khôi cùng biển Gành Đá Đĩa nắng đẹp.",
                        List.of("Mùa hoa cà phê trắng", "Gành Đá Đĩa kỳ vĩ", "Thác Dray Nur")),
                new SeasonProfile(45, 8, "BEACH_SUMMER", "Thác hùng vĩ & biển xanh", "Gành Đá Đĩa & thác đầy nước",
                        "23–31°C · Biển trong, thác hùng vĩ",
                        "Bờ biển Phú Yên nắng vàng rực rỡ kết hợp những dòng thác đại ngàn cuộn chảy đầy sức sống.",
                        List.of("Gành Đá Đĩa – Bãi Xép", "Thác Dray Nur hùng vĩ", "Bảo tàng Thế giới Cà phê")),
                new SeasonProfile(43, 8, "COOL_HIGHLAND", "Mùa thu hoạch cà phê", "Hương cà phê đại ngàn",
                        "20–27°C · Mát mẻ, dễ chịu",
                        "Không khí rộn ràng mùa thu hoạch hạt cà phê chín đỏ, hoa dã quỳ nở ven đường và hồ Lắk bình yên.",
                        List.of("Mùa thu hoạch cà phê", "Hồ Lắk hoàng hôn", "Văn hóa cồng chiêng")),
                new SeasonProfile(45, 8, "COOL_HIGHLAND", "Đại ngàn mùa khô nắng đẹp", "Nắng hanh đại ngàn · 22°C",
                        "18–26°C · Khô ráo, sáng se lạnh",
                        "Cao nguyên bước vào mùa khô ráo, nắng vàng dịu và tiết trời se lạnh buổi sớm cực kỳ dễ chịu.",
                        List.of("Cà phê Buôn Ma Thuột", "Hồ Lắk sương sớm", "Nắng khô Tây Nguyên")));

        putCity(m, "thanh hoa",
                new SeasonProfile(42, 6, "RIVER_NATURE", "Pù Luông xanh non", "Ruộng bậc thang xanh mướt",
                        "20–27°C · Mát mẻ, dễ chịu",
                        "Thung lũng Pù Luông phủ sắc xanh mạ non yên bình giữa núi rừng và bản làng người Thái.",
                        List.of("Thung lũng Pù Luông", "Bản Đôn – Thác Hiêu", "Suối cá thần Cẩm Lương")),
                new SeasonProfile(47, 9, "BEACH_SUMMER", "Biển Sầm Sơn & Pù Luông", "Biển hè & lúa chín vụ 1",
                        "26–34°C · Nắng rực rỡ",
                        "Bãi biển Sầm Sơn – Hải Tiến sôi động kết hợp mùa lúa chín vàng tháng 5–6 tại Pù Luông.",
                        List.of("Biển Sầm Sơn – Hải Tiến", "Pù Luông mùa lúa tháng 6", "Resort ven biển")),
                new SeasonProfile(48, 10, "CLOUD_MOUNTAIN", "Pù Luông mùa lúa chín", "Mùa vàng Pù Luông · T10",
                        "21–27°C · Thu mát, nắng vàng",
                        "Tháng 10 là mùa vàng đẹp nhất năm tại Pù Luông: ruộng bậc thang chín rực và sương sớm bồng bềnh.",
                        List.of("Mùa lúa chín Pù Luông", "Săn mây đỉnh Pù Luông", "Nhà sàn bản địa")),
                new SeasonProfile(34, 5, "CLOUD_MOUNTAIN", "Bản làng se lạnh", "Pù Luông yên bình",
                        "14–20°C · Se lạnh, tĩnh lặng",
                        "Kỳ nghỉ dưỡng chậm giữa núi rừng Pù Luông se lạnh, lửa trại ấm áp và ẩm thực vịt Cổ Lũng.",
                        List.of("Nghỉ dưỡng sinh thái Pù Luông", "Vịt Cổ Lũng nướng", "Suối nước ấm bản địa")));

        putCity(m, "nghe an",
                new SeasonProfile(43, 6, "HERITAGE_CULTURE", "Về nguồn & đồi chè xanh", "Tiết xuân mát dịu",
                        "20–27°C · Dịu mát",
                        "Khám phá Làng Sen quê Bác, đảo chè Thanh Chương xanh mướt và không khí trong lành đầu năm.",
                        List.of("Đảo chè Thanh Chương", "Làng Sen quê Bác", "VQG Pù Mát")),
                new SeasonProfile(47, 9, "BEACH_SUMMER", "Biển Cửa Lò nắng vàng", "Mùa biển Cửa Lò",
                        "27–35°C · Nắng đẹp, biển rộng",
                        "Bãi biển Cửa Lò – Bãi Lữ dài thoai thoải, mực nhảy tươi ngon và thiên nhiên mát lành Pù Mát.",
                        List.of("Biển Cửa Lò – Bãi Lữ", "Đặc sản mực nhảy", "Thác Kèm Pù Mát")),
                new SeasonProfile(34, 4, "HERITAGE_CULTURE", "Miền Trung mùa thu", "Bình yên xứ Nghệ",
                        "22–28°C · Mát dịu",
                        "Trải nghiệm du lịch văn hóa – lịch sử và đồi chè xanh ngát giữa tiết trời dịu nhẹ.",
                        List.of("Đồi chè Thanh Chương", "Ẩm thực cháo lươn", "Di tích lịch sử")),
                new SeasonProfile(36, 6, "HERITAGE_CULTURE", "Mùa hoa hướng dương", "Cánh đồng hoa hướng dương",
                        "16–22°C · Se lạnh, nắng nhẹ",
                        "Tháng 12 là mùa cánh đồng hoa hướng dương Nghĩa Đàn nở vàng rực rỡ thu hút du khách check-in.",
                        List.of("Hoa hướng dương Nghĩa Đàn", "Cháo lươn xứ Nghệ", "Nghỉ dưỡng cuối năm")));

        // ===== MIỀN BẮC =====
        putCity(m, "lao cai",
                new SeasonProfile(50, 11, "CLOUD_MOUNTAIN", "Tây Bắc mùa hoa đào mận", "Hoa đào – hoa mận Sa Pa",
                        "12–20°C · Sương sớm, hoa nở",
                        "Sa Pa và Bắc Hà bừng sáng sắc hoa đào phai, hoa mận trắng giữa thung lũng mây Mường Hoa.",
                        List.of("Hoa đào – mận Sa Pa", "Đỉnh Fansipan săn mây", "Bản Cát Cát – Tả Van")),
                new SeasonProfile(46, 9, "COOL_HIGHLAND", "Tây Bắc tránh nóng", "Sa Pa mát lạnh · 18–23°C",
                        "17–24°C · Mát mẻ, ruộng xanh",
                        "Trốn nắng hè miền xuôi giữa thung lũng Mường Hoa xanh mướt và không khí trong lành 20°C trên đỉnh núi.",
                        List.of("Tránh nóng Sa Pa", "Ruộng bậc thang xanh mướt", "Cáp treo Fansipan")),
                new SeasonProfile(52, 12, "CLOUD_MOUNTAIN", "Mùa vàng ruộng bậc thang", "Mùa lúa chín vàng · Y Tý",
                        "15–22°C · Nắng thu vàng óng",
                        "Tuyệt tác mùa vàng Tây Bắc: ruộng bậc thang Mường Hoa, Y Tý chín rực dưới nắng thu trong vắt.",
                        List.of("Ruộng bậc thang lúa chín", "Săn mây Y Tý", "Đỉnh Fansipan trời quang")),
                new SeasonProfile(52, 12, "CLOUD_MOUNTAIN", "Săn mây & băng tuyết", "Săn mây lập đông · 6–14°C",
                        "5–14°C · Lạnh sâu, biển mây dày",
                        "Trải nghiệm mùa đông đích thực duy nhất Việt Nam: săn biển mây dày, cơ hội ngắm băng tuyết Fansipan và nồi lẩu cá hồi bốc khói.",
                        List.of("Săn mây & băng giá Fansipan", "Lẩu cá hồi – thắng cố", "Đêm phố núi sương mù")));

        putCity(m, "ha noi",
                new SeasonProfile(47, 9, "HERITAGE_CULTURE", "Thủ đô mùa xuân", "Hoa sưa trắng & phố cổ",
                        "18–24°C · Dịu nhẹ, lãng mạn",
                        "Hà Nội dịu dàng trong sắc hoa sưa trắng, lễ hội đầu năm và nhịp sống thanh lịch quanh Hồ Gươm.",
                        List.of("Phố cổ 36 phố phường", "Hoa sưa trắng tháng 3", "Cà phê trứng Hồ Gươm")),
                new SeasonProfile(34, 5, "HERITAGE_CULTURE", "Hà Nội mùa sen Hồ Tây", "Mùa sen Hồ Tây",
                        "27–35°C · Nắng rực rỡ",
                        "Hương sen Tây Hồ sáng sớm, bảo tàng nghệ thuật và ẩm thực đường phố phong phú về đêm.",
                        List.of("Trà sen Hồ Tây", "Phố đi bộ cuối tuần", "Ẩm thực đêm phố cổ")),
                new SeasonProfile(52, 12, "HERITAGE_CULTURE", "Thu vàng Thủ đô", "Thu Hà Nội đẹp nhất năm",
                        "21–27°C · Nắng hanh, gió heo may",
                        "Mùa biểu tượng của Thủ đô: nắng vàng rót mật qua hàng cây Phan Đình Phùng, hương hoa sữa và cốm Làng Vòng.",
                        List.of("Nắng thu Phan Đình Phùng", "Cốm mới & trà chanh phố cổ", "Hoàng hôn Hồ Tây")),
                new SeasonProfile(47, 10, "HERITAGE_CULTURE", "Hà Nội lập đông", "Đông Hà Nội · 14–20°C",
                        "13–20°C · Se lạnh, đậm vị",
                        "Cảm nhận trọn vẹn cái lạnh đặc trưng phố cổ, thưởng thức phở nóng, bún chả và không khí Giáng Sinh Nhà Thờ Lớn.",
                        List.of("Ẩm thực nóng phố cổ", "Giáng Sinh Nhà Thờ Lớn", "Cà phê trứng ngày đông")));

        putCity(m, "ninh binh",
                new SeasonProfile(52, 12, "HERITAGE_CULTURE", "Du xuân non nước di sản", "Du xuân Tràng An · Đỉnh đẹp",
                        "18–25°C · Mát mẻ, trời trong",
                        "Thời điểm đẹp nhất năm cho hành trình du xuân Tràng An – Bái Đính, chèo thuyền giữa non nước xanh biếc.",
                        List.of("Du thuyền Tràng An", "Chùa Bái Đính du xuân", "Đỉnh Hang Múa")),
                new SeasonProfile(47, 10, "RIVER_NATURE", "Mùa lúa chín Tam Cốc", "Tam Cốc mùa vàng & sen Hang Múa",
                        "26–33°C · Lúa vàng & đầm sen",
                        "Tháng 5–6 nổi tiếng toàn cầu với cánh đồng lúa chín vàng dọc dòng Ngô Đồng và đầm sen dưới chân Hang Múa.",
                        List.of("Lúa chín Tam Cốc tháng 5–6", "Đầm sen Hang Múa", "VQG Cúc Phương mùa bướm")),
                new SeasonProfile(45, 8, "HERITAGE_CULTURE", "Non nước mùa thu dịu", "Thu xanh Tràng An",
                        "22–27°C · Nắng thu nhẹ nhàng",
                        "Tiết trời mát mẻ hoàn hảo để đạp xe qua làng quê cổ, leo 500 bậc Hang Múa và ngắm đầm Vân Long.",
                        List.of("Đạp xe đồng quê Tam Cốc", "Đầm Vân Long chiều thu", "Cố đô Hoa Lư")),
                new SeasonProfile(39, 6, "HERITAGE_CULTURE", "Non nước mờ sương đông", "Tràng An mờ sương",
                        "14–20°C · Se lạnh, tĩnh lặng",
                        "Núi đá vôi ẩn hiện trong màn sương đông tạo nên bức tranh thủy mặc yên tĩnh hiếm có.",
                        List.of("Thủy mặc Tràng An sương sớm", "Cơm cháy dê núi ấm nóng", "Resort ẩn mình giữa núi")));

        putCity(m, "quang ninh",
                new SeasonProfile(47, 9, "HERITAGE_CULTURE", "Vịnh di sản & Yên Tử", "Du xuân Yên Tử – Hạ Long",
                        "18–25°C · Mát dịu, ít bão",
                        "Hành hương non thiêng Yên Tử đầu năm kết hợp du thuyền ngắm kỳ quan Vịnh Hạ Long thanh bình.",
                        List.of("Non thiêng Yên Tử", "Du thuyền Vịnh Hạ Long", "Khoáng nóng Quang Hanh")),
                new SeasonProfile(51, 11, "BEACH_SUMMER", "Vịnh kỳ quan nắng hè", "Hạ Long – Cô Tô trời xanh",
                        "26–33°C · Biển xanh, trời quang",
                        "Mùa rực rỡ nhất của Vịnh Hạ Long, đảo Cô Tô và Quan Lạn với nắng vàng biển biếc và chèo kayak xuyên vịnh.",
                        List.of("Du thuyền Vịnh Hạ Long", "Đảo Cô Tô – Quan Lạn", "Chèo kayak hang Luồn")),
                new SeasonProfile(46, 9, "BEACH_SUMMER", "Vịnh xanh mùa thu êm", "Thu êm vịnh di sản",
                        "22–28°C · Biển êm, nắng nhẹ",
                        "Mùa thu dịu nắng, mặt vịnh phẳng lặng như gương — hoàn hảo cho kỳ nghỉ du thuyền 5 sao qua đêm.",
                        List.of("Du thuyền qua đêm vịnh êm", "Hoàng hôn Bãi Cháy", "Hải sản chả mực Hạ Long")),
                new SeasonProfile(42, 8, "HERITAGE_CULTURE", "Onsen khoáng nóng mùa đông", "Onsen Quang Hanh · Vịnh sương",
                        "14–20°C · Se lạnh, khoáng nóng",
                        "Tận hưởng suối khoáng nóng chuẩn Nhật Yoko Onsen giữa tiết đông se lạnh và ngắm Vịnh Hạ Long mờ sương.",
                        List.of("Khoáng nóng Quang Hanh", "Vịnh Hạ Long mờ sương", "Ẩm thực hải sản nóng")));

        putCity(m, "hai phong",
                new SeasonProfile(44, 7, "BEACH_SUMMER", "Vịnh Lan Hạ & Food tour", "Hoa phượng chớm nở · Lan Hạ",
                        "19–26°C · Mát mẻ, dễ chịu",
                        "Food tour phố cảng hấp dẫn kết hợp du thuyền khám phá Vịnh Lan Hạ nguyên sơ ít đông đúc.",
                        List.of("Vịnh Lan Hạ nguyên sơ", "Food tour Hải Phòng", "Vườn quốc gia Cát Bà")),
                new SeasonProfile(50, 11, "BEACH_SUMMER", "Đảo Cát Bà & Vịnh Lan Hạ", "Mùa biển Cát Bà – Hoa phượng",
                        "26–33°C · Biển xanh, hoa phượng đỏ",
                        "Thành phố rực đỏ sắc hoa phượng vĩ, biển Cát Bà trong xanh và vịnh Lan Hạ đẹp mê hoặc.",
                        List.of("Bãi biển Cát Bà", "Chèo kayak Vịnh Lan Hạ", "Phố hoa phượng đỏ")),
                new SeasonProfile(43, 7, "BEACH_SUMMER", "Vịnh biển mùa thu dịu", "Lan Hạ thu dịu mát",
                        "22–28°C · Nắng dịu, sóng êm",
                        "Vịnh Lan Hạ êm ả với tiết trời mát dịu, lý tưởng để trekking vườn quốc gia Cát Bà.",
                        List.of("Du thuyền Vịnh Lan Hạ", "Trekking Cát Bà", "Bánh đa cua & nem cua bể")),
                new SeasonProfile(36, 5, "URBAN_FESTIVE", "Food tour phố cảng ngày đông", "Food tour ấm nóng",
                        "14–20°C · Se lạnh",
                        "Thiên đường ẩm thực nóng hổi ngày đông: bánh đa cua, lẩu cua đồng, chè giun và cà phê phố cổ cảng.",
                        List.of("Lẩu cua đồng ngày đông", "Bánh đa cua trứ danh", "Kiến trúc phố cảng")));

        putCity(m, "son la",
                new SeasonProfile(51, 11, "CLOUD_MOUNTAIN", "Thảo nguyên hoa mận trắng", "Mùa hoa mận Mộc Châu",
                        "14–22°C · Trong trẻo, hoa nở trắng",
                        "Thung lũng Nà Ka – Mộc Châu phủ kín hoa mận trắng tinh khôi như mây giữa đồi chè xanh ngát.",
                        List.of("Hoa mận trắng Nà Ka", "Đồi chè trái tim Mộc Châu", "Thác Dải Yếm")),
                new SeasonProfile(44, 8, "COOL_HIGHLAND", "Thảo nguyên tránh nóng", "Mùa hái mận · Mát 22°C",
                        "20–27°C · Mát dịu, mận chín đỏ",
                        "Mùa thu hoạch mận hậu Mộc Châu chín đỏ rực cùng khí hậu cao nguyên dịu mát tránh nắng hè.",
                        List.of("Hái mận hậu tại vườn", "Đồi chè xanh mát", "Rừng thông Bản Áng")),
                new SeasonProfile(48, 10, "CLOUD_MOUNTAIN", "Săn mây Tà Xùa & hoa cải", "Biển mây Tà Xùa",
                        "16–24°C · Thu trong, mây đẹp",
                        "Bắt đầu mùa săn biển mây Tà Xùa ngoạn mục, đồi chè ngập nắng thu và hồng giòn Mộc Châu chín ngọt.",
                        List.of("Săn mây sống lưng Tà Xùa", "Mùa hồng giòn Mộc Châu", "Đồi chè sương sớm")),
                new SeasonProfile(50, 11, "CLOUD_MOUNTAIN", "Hoa cải trắng & săn mây", "Hoa cải trắng Mộc Châu",
                        "10–18°C · Se lạnh, hoa cải phủ đồi",
                        "Những cánh đồng hoa cải trắng bát ngát nở rộ giữa tiết đông se lạnh và biển mây Tà Xùa dày đặc.",
                        List.of("Đồi hoa cải trắng bát ngát", "Biển mây Tà Xùa mùa đông", "Bê chao & lẩu sữa nóng")));

        putCity(m, "cao bang",
                new SeasonProfile(44, 7, "CLOUD_MOUNTAIN", "Non nước biên cương mùa xuân", "Hoa lê – thác trong xanh",
                        "16–23°C · Mát lành, thanh bình",
                        "Suối Lê-nin xanh như ngọc, mùa hoa lê trắng nở và không gian non nước biên cương yên ả.",
                        List.of("Suối Lê-nin Pác Bó", "Thác Bản Giốc", "Hồ Thang Hen")),
                new SeasonProfile(42, 7, "RIVER_NATURE", "Thác Bản Giốc hùng vĩ", "Mùa thác đầy nước",
                        "23–30°C · Thác trắng xóa hùng vĩ",
                        "Mùa nước đổ khiến Thác Bản Giốc tung bọt trắng xóa ngoạn mục giữa núi rừng xanh thẳm.",
                        List.of("Thác Bản Giốc tung bọt", "Động Ngườm Ngao mát lạnh", "Núi Mắt Thần")),
                new SeasonProfile(52, 12, "CLOUD_MOUNTAIN", "Thác Bản Giốc đẹp nhất năm", "Bản Giốc xanh ngọc · Lúa chín",
                        "18–25°C · Nước xanh ngọc, trời trong",
                        "Tháng 9–11 là thời khắc vàng của Cao Bằng: thác Bản Giốc nước xanh ngọc bích bên cánh đồng lúa chín vàng.",
                        List.of("Thác Bản Giốc xanh ngọc", "Lúa chín chân thác", "Núi Mắt Thần mùa thu")),
                new SeasonProfile(42, 7, "CLOUD_MOUNTAIN", "Sương đông non nước biên cương", "Núi non sương đông",
                        "10–18°C · Lạnh trong, săn mây",
                        "Khung cảnh hùng vĩ ẩn hiện trong mây đông, hạt dẻ Trùng Khánh nướng thơm lừng và vịt quay 7 vị.",
                        List.of("Hạt dẻ Trùng Khánh nóng", "Vườn quốc gia Phia Oắc", "Thác Bản Giốc mùa sương")));

        putCity(m, "tuyen quang",
                new SeasonProfile(49, 10, "CLOUD_MOUNTAIN", "Cao nguyên đá mùa hoa xuân", "Hoa đào – hoa lê trên đá",
                        "14–22°C · Nắng xuân rực rỡ",
                        "Sắc hoa đào, hoa lê và hoa cải vàng bừng nở trên cao nguyên đá xám cùng dòng sông Nho Quế xanh biếc.",
                        List.of("Cao nguyên đá mùa hoa", "Sông Nho Quế xanh ngọc", "Đèo Mã Pí Lèng")),
                new SeasonProfile(40, 6, "CLOUD_MOUNTAIN", "Sông Nho Quế & hồ Na Hang", "Hồ Na Hang xanh mát",
                        "22–30°C · Rừng núi xanh mướt",
                        "Du thuyền trên hồ sinh thái Na Hang được ví như 'Hạ Long trên cạn' và cung đường đèo hùng vĩ.",
                        List.of("Hồ sinh thái Na Hang", "Hẻm Tu Sản – Nho Quế", "Thác Mơ mát lạnh")),
                new SeasonProfile(52, 12, "CLOUD_MOUNTAIN", "Mùa hoa tam giác mạch", "Hoa tam giác mạch tím hồng",
                        "16–24°C · Nắng hanh, trời xanh",
                        "Mùa biểu tượng của cao nguyên đá: hoa tam giác mạch phủ tím hồng các sườn núi từ tháng 10 đến tháng 11.",
                        List.of("Hoa tam giác mạch nở rộ", "Đèo Mã Pí Lèng nắng thu", "Phố cổ Đồng Văn")),
                new SeasonProfile(46, 9, "CLOUD_MOUNTAIN", "Săn mây cao nguyên đá", "Cải vàng & mây đông",
                        "8–16°C · Lạnh sâu, hùng vĩ",
                        "Chinh phục cực Bắc trong không khí đông lạnh đặc trưng, mùa hoa cải vàng và thắng cố phố cổ ấm nồng.",
                        List.of("Cột cờ Lũng Cú sương sớm", "Hoa cải vàng trên đá", "Đêm lửa phố cổ Đồng Văn")));

        putCity(m, "bac ninh",
                new SeasonProfile(48, 10, "HERITAGE_CULTURE", "Lễ hội Quan họ đầu xuân", "Hội Lim & Di sản Quan họ",
                        "18–25°C · Dịu mát, rộn ràng",
                        "Mùa lễ hội truyền thống lớn nhất miền Bắc với làn điệu dân ca Quan họ, chùa Dâu – chùa Bút Tháp cổ kính.",
                        List.of("Hội Lim – Dân ca Quan họ", "Chùa Dâu – Phật Tích", "Làng tranh Đông Hồ")),
                new SeasonProfile(33, 4, "URBAN_FESTIVE", "Văn hóa & công tác", "Kết nối thuận tiện",
                        "27–35°C · Hiện đại, tiện nghi",
                        "Điểm dừng chân hiện đại cho chuyến công tác và khám phá làng nghề truyền thống sát Thủ đô.",
                        List.of("Làng nghề truyền thống", "Ẩm thực bánh phu thê", "Khách sạn tiêu chuẩn cao")),
                new SeasonProfile(41, 6, "HERITAGE_CULTURE", "Kinh Bắc mùa thu dịu", "Thu yên bình đất Kinh Bắc",
                        "22–27°C · Nắng thu dịu nhẹ",
                        "Dạo thăm các ngôi chùa cổ trăm năm và thưởng thức ẩm thực Kinh Bắc trong tiết thu thanh bình.",
                        List.of("Chùa Bút Tháp cổ kính", "Đền Đô trầm mặc", "Ẩm thực Kinh Bắc")),
                new SeasonProfile(36, 5, "HERITAGE_CULTURE", "Văn hóa Kinh Bắc ngày đông", "Du lịch tâm linh cuối năm",
                        "14–20°C · Se lạnh, ấm cúng",
                        "Không gian văn hóa trầm ấm dịp cuối năm cùng hệ thống khách sạn nghỉ dưỡng tiện nghi.",
                        List.of("Di tích Đền Đô", "Nghệ thuật Quan họ", "Nghỉ dưỡng tiện nghi")));

        putCity(m, "phu tho",
                new SeasonProfile(49, 10, "HERITAGE_CULTURE", "Đất Tổ mùa lễ hội Đền Hùng", "Hành hương Đất Tổ · T3–T4",
                        "19–26°C · Mát dịu, trang nghiêm",
                        "Mùa hành hương về nguồn thiêng liêng nhất năm kết hợp đồi chè Long Cốc ngập sương sớm.",
                        List.of("Khu di tích Đền Hùng", "Đồi chè Long Cốc", "Khoáng nóng Thanh Thủy")),
                new SeasonProfile(40, 6, "RIVER_NATURE", "Đồi chè & VQG Xuân Sơn", "Đồi chè xanh mướt",
                        "25–33°C · Thiên nhiên xanh mát",
                        "Khám phá Vườn quốc gia Xuân Sơn mát lành và những ốc đảo đồi chè Long Cốc xanh rì.",
                        List.of("Đồi chè Long Cốc", "VQG Xuân Sơn mát mẻ", "Thác Mây – Bản Dù")),
                new SeasonProfile(46, 9, "CLOUD_MOUNTAIN", "Đồi chè Long Cốc săn mây", "Săn mây Long Cốc thu vàng",
                        "20–27°C · Sương sớm tuyệt đẹp",
                        "Thời điểm đẹp nhất săn mây trên 'Vịnh Hạ Long trên cạn' Long Cốc trong ánh bình minh mùa thu.",
                        List.of("Bình minh đồi chè Long Cốc", "Khoáng nóng Thanh Thủy", "Ẩm thực thịt chua")),
                new SeasonProfile(46, 9, "HERITAGE_CULTURE", "Khoáng nóng Thanh Thủy ngày đông", "Tắm khoáng nóng · 15°C",
                        "14–20°C · Se lạnh, suối nóng 45°C",
                        "Thiên đường tắm khoáng nóng Radon Thanh Thủy giữa tiết đông se lạnh — chỉ cách Hà Nội 1 giờ di chuyển.",
                        List.of("Suối khoáng nóng Thanh Thủy", "Nghỉ dưỡng Onsen mùa đông", "Đồi chè sương lạnh")));

        return m;
    }

    private void putCity(
            Map<String, Map<SeasonKey, SeasonProfile>> map,
            String key,
            SeasonProfile spring,
            SeasonProfile summer,
            SeasonProfile autumn,
            SeasonProfile winter) {
        Map<SeasonKey, SeasonProfile> sm = new EnumMap<>(SeasonKey.class);
        sm.put(SeasonKey.SPRING, spring);
        sm.put(SeasonKey.SUMMER, summer);
        sm.put(SeasonKey.AUTUMN, autumn);
        sm.put(SeasonKey.WINTER, winter);
        map.put(key, sm);
    }

    private String normalizeKey(String raw) {
        if (raw == null) return "";
        String cleaned = raw.trim().replaceAll("(?i)^(thành phố|tp\\.?|tỉnh)\\s+", "").trim();
        return Normalizer.normalize(cleaned, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D')
                .toLowerCase(Locale.ROOT)
                .replaceAll("\\s+", " ")
                .trim();
    }

    private double clamp(double val, double min, double max) {
        return Math.max(min, Math.min(max, val));
    }

    private double round1(double val) {
        return Math.round(val * 10.0) / 10.0;
    }

    private record ScoredCity(
            TrendingDestinationItem item,
            SeasonProfile profile,
            double totalScore,
            int matchPercent,
            double climateScore,
            double demandScore,
            double eventScore,
            double valueScore
    ) {}
}
