package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.entity.Booking;
import com.ecomer.productmanagement.entity.DestinationProfile;
import com.ecomer.productmanagement.entity.MarketplaceListing;
import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.repository.BookingRepository;
import com.ecomer.productmanagement.repository.DestinationProfileRepository;
import com.ecomer.productmanagement.repository.MarketplaceListingRepository;
import com.ecomer.productmanagement.repository.PropertyRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.text.Normalizer;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Manages Vietnam Province / Destination Showcase Profiles (Local Landmark Photo + Slogan + Region + Highlights).
 * Managed from Admin Portal -> Quan ly Dia danh and consumed live by Homepage & /destinations ("Kham Pha Dai Dat Hinh Chu S").
 */
@RestController
@RequestMapping("/stay-manager/destinations")
@RequiredArgsConstructor
@Slf4j
public class DestinationProfileController {

    private static final String MEDIA_DEST_BASE = "http://localhost:8080/api/v1/media/images/destinations/";

    private final DestinationProfileRepository destinationRepo;
    private final PropertyRepository propertyRepo;
    private final MarketplaceListingRepository listingRepo;
    private final BookingRepository bookingRepo;

    @PostConstruct
    public void seedDefaultProvinceProfilesIfMissing() {
        try {
            List<DestinationProfile> defaults = buildDefaultProfiles();
            int seeded = 0;
            for (DestinationProfile def : defaults) {
                Optional<DestinationProfile> existing = destinationRepo.findByCityKey(def.getCityKey());
                if (existing.isEmpty()) {
                    destinationRepo.save(def);
                    seeded++;
                }
            }
            if (seeded > 0) {
                log.info("[DESTINATIONS] Seeded {} default Vietnam province showcase profiles with local media URLs", seeded);
            }
        } catch (Exception e) {
            log.warn("[DESTINATIONS] Could not seed default destination profiles: {}", e.getMessage());
        }
    }

    @GetMapping
    public ResponseEntity<List<Map<String, Object>>> listDestinations() {
        List<DestinationProfile> profiles = destinationRepo.findAllByOrderByCityNameAsc();
        List<Property> allProps = propertyRepo.findAll();
        List<MarketplaceListing> allListings = listingRepo.findAll().stream()
                .filter(l -> !Boolean.FALSE.equals(l.getIsListedOnline()))
                .collect(Collectors.toList());
        List<Booking> allBookings = bookingRepo.findAll().stream()
                .filter(b -> b.getStatus() == null || !"CANCELLED".equalsIgnoreCase(b.getStatus()))
                .collect(Collectors.toList());

        Map<Long, String> propToSlug = new HashMap<>();
        Map<String, Integer> propCountBySlug = new HashMap<>();
        for (Property p : allProps) {
            if (p.getCity() == null || p.getCity().isBlank()) continue;
            String slug = toSlug(p.getCity());
            propToSlug.put(p.getId(), slug);
            propCountBySlug.merge(slug, 1, Integer::sum);
        }

        Map<String, Integer> listingsBySlug = new HashMap<>();
        for (MarketplaceListing ml : allListings) {
            String slug = ml.getPropertyId() != null ? propToSlug.get(ml.getPropertyId()) : null;
            if (slug != null) listingsBySlug.merge(slug, 1, Integer::sum);
        }

        Map<String, Integer> bookingsBySlug = new HashMap<>();
        for (Booking b : allBookings) {
            String slug = b.getPropertyId() != null ? propToSlug.get(b.getPropertyId()) : null;
            if (slug != null) bookingsBySlug.merge(slug, 1, Integer::sum);
        }

        List<Map<String, Object>> result = new ArrayList<>();
        for (DestinationProfile dp : profiles) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("id", dp.getId());
            row.put("cityKey", dp.getCityKey());
            row.put("cityName", dp.getCityName());
            row.put("code", dp.getCode());
            row.put("region", dp.getRegion());
            row.put("slogan", dp.getSlogan());
            row.put("imageUrl", dp.getImageUrl());
            row.put("seasonLabel", dp.getSeasonLabel());
            row.put("highlights", dp.getHighlights());
            row.put("isPopular", Boolean.TRUE.equals(dp.getIsPopular()));
            row.put("isActive", !Boolean.FALSE.equals(dp.getIsActive()));
            row.put("updatedAt", dp.getUpdatedAt());
            row.put("hotelCount", propCountBySlug.getOrDefault(dp.getCityKey(), 0));
            row.put("listingCount", listingsBySlug.getOrDefault(dp.getCityKey(), 0));
            row.put("bookingVolume", bookingsBySlug.getOrDefault(dp.getCityKey(), 0));
            result.add(row);
        }
        return ResponseEntity.ok(result);
    }

    @PostMapping
    public ResponseEntity<?> createDestination(@RequestBody Map<String, Object> body) {
        String cityName = str(body.get("cityName"));
        if (cityName.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("message", "Tên tỉnh / thành phố không được để trống"));
        }
        String slug = toSlug(str(body.get("cityKey")).isBlank() ? cityName : str(body.get("cityKey")));
        if (destinationRepo.findByCityKey(slug).isPresent()) {
            return ResponseEntity.badRequest().body(Map.of("message", "Địa danh \"" + cityName + "\" đã tồn tại trong hệ thống"));
        }

        String code = str(body.get("code")).toUpperCase(Locale.ROOT);
        if (code.isBlank()) {
            code = slug.replace("-", "").toUpperCase(Locale.ROOT);
            if (code.length() > 3) code = code.substring(0, 3);
        }

        DestinationProfile entity = DestinationProfile.builder()
                .cityKey(slug)
                .cityName(cityName)
                .code(code)
                .region(normalizeRegion(str(body.get("region"))))
                .slogan(str(body.get("slogan")))
                .imageUrl(str(body.get("imageUrl")).isBlank() ? (MEDIA_DEST_BASE + slug + ".jpg") : str(body.get("imageUrl")))
                .seasonLabel(str(body.get("seasonLabel")).isBlank() ? "Quanh năm" : str(body.get("seasonLabel")))
                .highlights(str(body.get("highlights")))
                .isPopular(Boolean.TRUE.equals(body.get("isPopular")))
                .isActive(!Boolean.FALSE.equals(body.get("isActive")))
                .build();

        return ResponseEntity.ok(destinationRepo.save(entity));
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateDestination(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        DestinationProfile dp = destinationRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy địa danh #" + id));

        if (body.containsKey("cityName") && !str(body.get("cityName")).isBlank()) {
            dp.setCityName(str(body.get("cityName")));
        }
        if (body.containsKey("code") && !str(body.get("code")).isBlank()) {
            dp.setCode(str(body.get("code")).toUpperCase(Locale.ROOT));
        }
        if (body.containsKey("region") && !str(body.get("region")).isBlank()) {
            dp.setRegion(normalizeRegion(str(body.get("region"))));
        }
        if (body.containsKey("slogan")) {
            dp.setSlogan(str(body.get("slogan")));
        }
        if (body.containsKey("imageUrl")) {
            dp.setImageUrl(str(body.get("imageUrl")));
        }
        if (body.containsKey("seasonLabel")) {
            dp.setSeasonLabel(str(body.get("seasonLabel")));
        }
        if (body.containsKey("highlights")) {
            dp.setHighlights(str(body.get("highlights")));
        }
        if (body.containsKey("isPopular") && body.get("isPopular") instanceof Boolean b) {
            dp.setIsPopular(b);
        }
        if (body.containsKey("isActive") && body.get("isActive") instanceof Boolean b) {
            dp.setIsActive(b);
        }

        return ResponseEntity.ok(destinationRepo.save(dp));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteDestination(@PathVariable Long id) {
        if (!destinationRepo.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        destinationRepo.deleteById(id);
        return ResponseEntity.ok(Map.of("message", "Đã xóa địa danh #" + id));
    }

    public static String toSlug(String raw) {
        if (raw == null) return "";
        String cleaned = raw.trim().replaceAll("(?i)^(thành phố|tp\\.?|tỉnh)\\s+", "").trim();
        String ascii = Normalizer.normalize(cleaned, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D')
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-+|-+$", "");
        return ascii;
    }

    private String normalizeRegion(String raw) {
        String up = raw.trim().toUpperCase(Locale.ROOT);
        if ("NORTH".equals(up) || "CENTRAL".equals(up) || "SOUTH".equals(up)) return up;
        return "SOUTH";
    }

    private String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }

    private List<DestinationProfile> buildDefaultProfiles() {
        return List.of(
                dp("an-giang",    "An Giang",    "AGG", "SOUTH",   "Đảo ngọc Phú Quốc & rừng tràm Trà Sư bình yên đất Chín Rồng", "T11 – T4", "Đảo ngọc Phú Quốc, Rừng tràm Trà Sư, Hoàng hôn biển Tây", true),
                dp("bac-ninh",    "Bắc Ninh",    "BNH", "NORTH",   "Miền quan họ trù phú & di sản chùa cổ Kinh Bắc", "T1 – T4", "Dân ca Quan họ, Chùa Bút Tháp – Chùa Dâu, Làng tranh Đông Hồ", false),
                dp("ca-mau",      "Cà Mau",      "CMU", "SOUTH",   "Đất Mũi cực Nam Tổ quốc & rừng ngập mặn U Minh nguyên sinh", "T12 – T4", "Mũi Cà Mau cực Nam, Rừng U Minh Hạ, Cua biển Năm Căn", false),
                dp("can-tho",     "Cần Thơ",     "VCA", "SOUTH",   "Chợ nổi Cái Răng bình minh & nét hiền hòa sông Hậu", "Quanh năm", "Chợ nổi Cái Răng, Bến Ninh Kiều, Vườn trái cây miệt vườn", true),
                dp("cao-bang",    "Cao Bằng",    "CBG", "NORTH",   "Thác Bản Giốc hùng vĩ & non nước biên cương xanh ngọc", "T9 – T12", "Thác Bản Giốc, Hồ Thang Hen, Suối Lê-nin Pác Bó", true),
                dp("da-nang",     "Đà Nẵng",     "DAD", "CENTRAL", "Thành phố biển năng động, cầu Rồng rực rỡ & di sản Hội An", "T3 – T8", "Biển Mỹ Khê, Cầu Rồng & Bà Nà, Phố cổ Hội An", true),
                dp("dak-lak",     "Đắk Lắk",     "BMV", "CENTRAL", "Hương cà phê đại ngàn, hồ Lắk & bờ biển Gành Đá Đĩa", "T1 – T8", "Hồ Lắk hoàng hôn, Cà phê Buôn Ma Thuột, Thác Dray Nur", false),
                dp("dong-nai",    "Đồng Nai",    "DNI", "SOUTH",   "Hồ Trị An bình yên & rừng nguyên sinh Cát Tiên gần Sài Gòn", "T11 – T4", "VQG Cát Tiên, Hồ Trị An chèo SUP, Glamping rừng xanh", false),
                dp("dong-thap",   "Đồng Tháp",   "DTP", "SOUTH",   "Làng hoa Sa Đéc rực rỡ & cánh đồng sen miệt vườn sông nước", "T12 – T3", "Làng hoa Sa Đéc, VQG Tràm Chim, Ẩm thực đồng sen", false),
                dp("gia-lai",     "Gia Lai",     "PXU", "CENTRAL", "Biển Hồ đại ngàn xanh biếc & cung đường biển Quy Nhơn – Eo Gió", "T3 – T9", "Kỳ Co – Eo Gió, Biển Quy Nhơn, Biển Hồ Pleiku", false),
                dp("ha-noi",      "Hà Nội",      "HAN", "NORTH",   "Nghìn năm văn hiến, Hồ Hoàn Kiếm & nét thanh lịch 36 phố cổ", "Thu – Đông (T9–T12)", "Hồ Hoàn Kiếm, Phố cổ 36 phố phường, Ẩm thực đường phố", true),
                dp("hai-phong",   "Hải Phòng",   "HPH", "NORTH",   "Thành phố hoa phượng đỏ, đảo Cát Bà & vịnh Lan Hạ xanh biếc", "T4 – T9", "Đảo Cát Bà, Vịnh Lan Hạ, Food tour Hải Phòng", true),
                dp("ho-chi-minh", "Hồ Chí Minh", "SGN", "SOUTH",   "Nhịp sống hiện đại rực rỡ giữa lòng đô thị phương Nam", "Quanh năm", "Phố đi bộ Nguyễn Huệ, Landmark 81 & sông Sài Gòn, Ẩm thực đêm", true),
                dp("hue",         "Huế",         "HUI", "CENTRAL", "Cố đô trầm mặc bên dòng Hương Giang thơ mộng & di sản cung đình", "T2 – T8", "Đại Nội Cố Đô, Sông Hương – Chùa Thiên Mụ, Ẩm thực cung đình", true),
                dp("khanh-hoa",   "Khánh Hoà",   "CXR", "CENTRAL", "Vịnh biển Nha Trang ngọc bích & nắng vàng rực rỡ quanh năm", "T2 – T9", "Vịnh Nha Trang, Lặn ngắm san hô, Tắm bùn khoáng", true),
                dp("lam-dong",    "Lâm Đồng",    "DLI", "CENTRAL", "Cao nguyên sương mù Đà Lạt, đồi thông lộng gió & ngàn hoa", "T11 – T4", "Hồ Xuân Hương Đà Lạt, Săn mây Cầu Đất, Đồi thông & cà phê", true),
                dp("lao-cai",     "Lào Cai",     "SAP", "NORTH",   "Thị trấn trong mây Sa Pa, đỉnh Fansipan & ruộng bậc thang Tây Bắc", "T9 – T4", "Đỉnh Fansipan, Ruộng bậc thang Mường Hoa, Bản Cát Cát", true),
                dp("nghe-an",     "Nghệ An",     "VII", "CENTRAL", "Biển Cửa Lò êm dịu, đảo chè Thanh Chương & quê hương đậm tình", "T4 – T8", "Biển Cửa Lò, Đảo chè Thanh Chương, VQG Pù Mát", false),
                dp("ninh-binh",   "Ninh Bình",   "NBH", "NORTH",   "Non nước hữu tình, di sản Tràng An & Tam Cốc mùa lúa vàng", "T2 – T6", "Di sản Tràng An, Tam Cốc mùa lúa, Đỉnh Hang Múa", true),
                dp("phu-tho",     "Phú Thọ",     "PTO", "NORTH",   "Đất Tổ Đền Hùng linh thiêng, đồi chè Long Cốc & khoáng nóng", "Quanh năm", "Đền Hùng đất Tổ, Đồi chè Long Cốc, Khoáng nóng Thanh Thủy", false),
                dp("quang-ngai",  "Quảng Ngãi",  "QNG", "CENTRAL", "Đảo ngọc Lý Sơn nguyên sơ & rừng thông Măng Đen se lạnh", "T11 – T5", "Đảo Lý Sơn – Cổng Tò Vò, Rừng thông Măng Đen, Săn mây đại ngàn", false),
                dp("quang-ninh",  "Quảng Ninh",  "VDO", "NORTH",   "Kỳ quan thiên nhiên Vịnh Hạ Long hùng vĩ & non thiêng Yên Tử", "T4 – T10", "Vịnh Hạ Long, Du thuyền qua đêm, Non thiêng Yên Tử", true),
                dp("quang-tri",   "Quảng Trị",   "VDH", "CENTRAL", "Vương quốc hang động Phong Nha – Kẻ Bàng & biển Nhật Lệ", "T3 – T8", "Động Phong Nha – Kẻ Bàng, Biển Nhật Lệ, Dòng sông Son", false),
                dp("son-la",      "Sơn La",      "SLA", "NORTH",   "Thảo nguyên Mộc Châu xanh ngát, đồi chè & biển mây Tà Xùa", "T10 – T3", "Đồi chè Mộc Châu, Săn mây Tà Xùa, Mùa hoa mận trắng", true),
                dp("tay-ninh",    "Tây Ninh",    "TNI", "SOUTH",   "Đỉnh núi Bà Đen săn mây, hồ Dầu Tiếng & hành trình an nhiên", "T12 – T4", "Đỉnh núi Bà Đen, Tòa Thánh Tây Ninh, Hồ Dầu Tiếng", false),
                dp("thanh-hoa",   "Thanh Hoá",   "THD", "CENTRAL", "Ruộng bậc thang Pù Luông thanh bình & bãi biển Sầm Sơn", "T5 – T10", "Ruộng bậc thang Pù Luông, Biển Sầm Sơn, Thành nhà Hồ", false),
                dp("tuyen-quang", "Tuyên Quang", "TQG", "NORTH",   "Cao nguyên đá hùng vĩ, sông Nho Quế xanh ngọc & hồ Na Hang", "T10 – T3", "Sông Nho Quế – Mã Pí Lèng, Cao nguyên đá, Hồ Na Hang", true)
        );
    }

    private DestinationProfile dp(String key, String name, String code, String region, String slogan, String season, String highlights, boolean popular) {
        return DestinationProfile.builder()
                .cityKey(key)
                .cityName(name)
                .code(code)
                .region(region)
                .slogan(slogan)
                .imageUrl(MEDIA_DEST_BASE + key + ".jpg")
                .seasonLabel(season)
                .highlights(highlights)
                .isPopular(popular)
                .isActive(true)
                .build();
    }
}
