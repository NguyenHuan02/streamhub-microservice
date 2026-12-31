package com.ecomer.productmanagement.util;

import com.ecomer.productmanagement.entity.PromotionVoucher;

import java.text.Normalizer;
import java.util.*;

/**
 * Normalizes and matches Vietnamese provinces (supporting BOTH the 34 merged
 * administrative units under 388/NQ-UBTVQH16 AND legacy 63-province & city names)
 * as well as the 3 Vietnam macro-regions (NORTH, CENTRAL, SOUTH).
 */
public final class VietnamGeoRegionMatcher {

    private VietnamGeoRegionMatcher() {}

    // Normalized name/alias -> Macro Region (NORTH, CENTRAL, SOUTH)
    private static final Map<String, String> CITY_TO_REGION = new HashMap<>();
    // Legacy 63-province / tourist city alias -> Canonical merged province name (normalized)
    private static final Map<String, String> LEGACY_TO_CANONICAL = new HashMap<>();

    static {
        // MIỀN BẮC (NORTH)
        registerProvince("NORTH", "ha noi", "01", "hanoi", "hn");
        registerProvince("NORTH", "hai phong", "31", "hai duong", "cat ba", "do son");
        registerProvince("NORTH", "quang ninh", "22", "ha long", "halong", "mong cai", "cam pha", "uong bi");
        registerProvince("NORTH", "bac ninh", "24", "bac giang");
        registerProvince("NORTH", "hung yen", "33", "thai binh");
        registerProvince("NORTH", "ninh binh", "37", "ha nam", "nam dinh", "tam coc", "trang an");
        registerProvince("NORTH", "phu tho", "25", "vinh phuc", "hoa binh", "tam dao", "mai chau");
        registerProvince("NORTH", "thai nguyen", "19", "bac kan");
        registerProvince("NORTH", "tuyen quang", "08", "ha giang", "dong van");
        registerProvince("NORTH", "lao cai", "15", "yen bai", "sa pa", "sapa", "mu cang chai");
        registerProvince("NORTH", "cao bang", "04", "ban gioc");
        registerProvince("NORTH", "lang son", "20");
        registerProvince("NORTH", "son la", "14", "moc chau");
        registerProvince("NORTH", "dien bien", "11", "dien bien phu");
        registerProvince("NORTH", "lai chau", "12");

        // MIỀN TRUNG & TÂY NGUYÊN (CENTRAL)
        registerProvince("CENTRAL", "thanh hoa", "38", "sam son");
        registerProvince("CENTRAL", "nghe an", "40", "vinh", "cua lo");
        registerProvince("CENTRAL", "ha tinh", "42");
        registerProvince("CENTRAL", "quang tri", "44", "quang binh", "dong hoi", "phong nha");
        registerProvince("CENTRAL", "hue", "46", "thua thien hue", "thua thien - hue");
        registerProvince("CENTRAL", "da nang", "48", "danang", "quang nam", "hoi an", "tam ky");
        registerProvince("CENTRAL", "quang ngai", "51", "kon tum", "ly son", "mang den");
        registerProvince("CENTRAL", "gia lai", "52", "binh dinh", "quy nhon", "pleiku");
        registerProvince("CENTRAL", "dak lak", "66", "phu yen", "buon ma thuot", "tuy hoa");
        registerProvince("CENTRAL", "khanh hoa", "56", "ninh thuan", "nha trang", "cam ranh", "phan rang");
        registerProvince("CENTRAL", "lam dong", "68", "dak nong", "binh thuan", "da lat", "dalat", "phan thiet", "mui ne", "bao loc");

        // MIỀN NAM (SOUTH)
        registerProvince("SOUTH", "ho chi minh", "79", "tp hcm", "tphcm", "hcm", "sai gon", "saigon",
                "binh duong", "ba ria vung tau", "ba ria - vung tau", "vung tau", "con dao", "thu dau mot");
        registerProvince("SOUTH", "dong nai", "75", "binh phuoc", "bien hoa");
        registerProvince("SOUTH", "tay ninh", "80", "long an", "tan an");
        registerProvince("SOUTH", "can tho", "92", "soc trang", "hau giang");
        registerProvince("SOUTH", "dong thap", "82", "tien giang", "my tho", "cao lanh", "sa dec");
        registerProvince("SOUTH", "vinh long", "86", "ben tre", "tra vinh");
        registerProvince("SOUTH", "an giang", "91", "kien giang", "phu quoc", "rach gia", "long xuyen", "chau doc", "ha tien");
        registerProvince("SOUTH", "ca mau", "96", "bac lieu");
    }

    private static void registerProvince(String region, String canonical, String code, String... aliases) {
        CITY_TO_REGION.put(canonical, region);
        CITY_TO_REGION.put(code, region);
        LEGACY_TO_CANONICAL.put(canonical, canonical);
        LEGACY_TO_CANONICAL.put(code, canonical);
        for (String a : aliases) {
            CITY_TO_REGION.put(a, region);
            LEGACY_TO_CANONICAL.put(a, canonical);
        }
    }

    public static String normalize(String raw) {
        if (raw == null) return "";
        String s = raw.trim().toLowerCase(Locale.ROOT)
                .replace('đ', 'd')
                .replace('Đ', 'd');
        s = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{InCombiningDiacriticalMarks}+", "");
        s = s.replaceAll("^(thanh pho|tp\\.?|tinh|province|city)\\s+", "");
        s = s.replaceAll("[^a-z0-9\\s-]", " ").replaceAll("\\s+", " ").trim();
        return s;
    }

    public static String resolveCanonicalProvince(String cityOrCode) {
        String norm = normalize(cityOrCode);
        if (norm.isEmpty()) return "";
        if (LEGACY_TO_CANONICAL.containsKey(norm)) return LEGACY_TO_CANONICAL.get(norm);
        for (Map.Entry<String, String> e : LEGACY_TO_CANONICAL.entrySet()) {
            if (e.getKey().length() >= 3 && (norm.contains(e.getKey()) || e.getKey().contains(norm))) {
                return e.getValue();
            }
        }
        return norm;
    }

    public static String resolveRegion(String cityOrCode) {
        String norm = normalize(cityOrCode);
        if (norm.isEmpty()) return null;
        if (CITY_TO_REGION.containsKey(norm)) return CITY_TO_REGION.get(norm);
        for (Map.Entry<String, String> e : CITY_TO_REGION.entrySet()) {
            if (e.getKey().length() >= 3 && (norm.contains(e.getKey()) || e.getKey().contains(norm))) {
                return e.getValue();
            }
        }
        return null;
    }

    public static boolean matchesProperty(PromotionVoucher v, Long propertyId) {
        String geo = v.getGeoScopeType();
        if ("BY_PROPERTY".equalsIgnoreCase(geo) || (v.getTargetPropertyIds() != null && !v.getTargetPropertyIds().isBlank())) {
            String rawIds = v.getTargetPropertyIds();
            if (rawIds == null || rawIds.isBlank()) {
                return v.getPropertyId() == null || propertyId == null || Objects.equals(v.getPropertyId(), propertyId);
            }
            if (propertyId == null) return false;
            String targetStr = String.valueOf(propertyId);
            return Arrays.stream(rawIds.split(","))
                    .map(String::trim)
                    .anyMatch(id -> id.equals(targetStr));
        }
        return v.getPropertyId() == null || propertyId == null || Objects.equals(v.getPropertyId(), propertyId);
    }

    public static boolean matchesGeography(PromotionVoucher v, String cityOrProvince) {
        return matchesGeography(v, cityOrProvince, null);
    }

    public static boolean matchesGeography(PromotionVoucher v, String cityOrProvince, String fullAddress) {
        String geo = v.getGeoScopeType();
        if (geo == null || geo.isBlank() || "ALL_VIETNAM".equalsIgnoreCase(geo) || "BY_PROPERTY".equalsIgnoreCase(geo)) {
            return true;
        }
        if (cityOrProvince == null || cityOrProvince.isBlank()) {
            return true; // No city context supplied
        }

        if ("BY_REGION".equalsIgnoreCase(geo)) {
            String regions = v.getTargetRegions();
            if (regions == null || regions.isBlank()) return true;
            String propRegion = resolveRegion(cityOrProvince);
            if (propRegion == null) return false;
            return Arrays.stream(regions.split(","))
                    .map(String::trim)
                    .anyMatch(r -> r.equalsIgnoreCase(propRegion));
        }

        if ("BY_PROVINCE".equalsIgnoreCase(geo)) {
            String propCanonical = resolveCanonicalProvince(cityOrProvince);
            String propNorm = normalize(cityOrProvince);

            Set<String> allowedCanonicals = new HashSet<>();
            if (v.getTargetProvinceCodes() != null && !v.getTargetProvinceCodes().isBlank()) {
                for (String c : v.getTargetProvinceCodes().split(",")) {
                    String canon = resolveCanonicalProvince(c);
                    if (!canon.isEmpty()) allowedCanonicals.add(canon);
                }
            }
            if (v.getTargetProvinceNames() != null && !v.getTargetProvinceNames().isBlank()) {
                for (String n : v.getTargetProvinceNames().split(",")) {
                    String norm = normalize(n);
                    if (!norm.isEmpty()) {
                        allowedCanonicals.add(norm);
                        allowedCanonicals.add(resolveCanonicalProvince(norm));
                    }
                }
            }
            if (!allowedCanonicals.isEmpty() && !allowedCanonicals.contains(propCanonical) && !allowedCanonicals.contains(propNorm)) {
                return false;
            }
            // Optional ward-level restriction check against Property.address
            if (v.getTargetWardNames() != null && !v.getTargetWardNames().isBlank() && fullAddress != null && !fullAddress.isBlank()) {
                String normAddr = normalize(fullAddress);
                boolean wardMatch = Arrays.stream(v.getTargetWardNames().split(","))
                        .map(VietnamGeoRegionMatcher::normalize)
                        .filter(s -> !s.isEmpty())
                        .anyMatch(w -> normAddr.contains(w.replaceAll("^(phuong|xa|thi tran|dac khu)\\s+", "")));
                return wardMatch;
            }
            return true;
        }

        return true;
    }

    public static boolean matchesFeature(PromotionVoucher v, String featureType) {
        String target = v.getTargetFeature();
        if (target == null || target.isBlank() || "ALL_FEATURES".equalsIgnoreCase(target)) {
            return true;
        }
        if (featureType == null || featureType.isBlank()) {
            return true;
        }
        // FLASH_DEAL, FIRST_BOOKING, VIP_LOYALTY apply during ROOM_BOOKING checkout as well
        if ("ROOM_BOOKING".equalsIgnoreCase(featureType) &&
                Set.of("ROOM_BOOKING", "FLASH_DEAL", "FIRST_BOOKING", "VIP_LOYALTY").contains(target.toUpperCase())) {
            return true;
        }
        return target.equalsIgnoreCase(featureType);
    }

    public static boolean matchesPropertyType(PromotionVoucher v, String propertyType) {
        String types = v.getTargetPropertyTypes();
        if (types == null || types.isBlank() || "ALL".equalsIgnoreCase(types.trim())) {
            return true;
        }
        if (propertyType == null || propertyType.isBlank()) return true;
        return Arrays.stream(types.split(","))
                .map(String::trim)
                .anyMatch(t -> "ALL".equalsIgnoreCase(t) || t.equalsIgnoreCase(propertyType.trim()));
    }

    public static String buildHumanScopeLabel(PromotionVoucher v) {
        String geo = v.getGeoScopeType() != null ? v.getGeoScopeType().toUpperCase() : "ALL_VIETNAM";
        String geoLabel;
        if ("BY_REGION".equals(geo) && v.getTargetRegions() != null && !v.getTargetRegions().isBlank()) {
            List<String> names = new ArrayList<>();
            for (String r : v.getTargetRegions().split(",")) {
                switch (r.trim().toUpperCase()) {
                    case "NORTH" -> names.add("Miền Bắc");
                    case "CENTRAL" -> names.add("Miền Trung & Tây Nguyên");
                    case "SOUTH" -> names.add("Miền Nam");
                }
            }
            geoLabel = names.isEmpty() ? "Toàn quốc" : String.join(", ", names);
        } else if ("BY_PROVINCE".equals(geo) && v.getTargetProvinceNames() != null && !v.getTargetProvinceNames().isBlank()) {
            List<String> list = Arrays.stream(v.getTargetProvinceNames().split(","))
                    .map(String::trim).filter(s -> !s.isEmpty()).toList();
            if (list.size() <= 3) geoLabel = String.join(", ", list);
            else geoLabel = list.get(0) + ", " + list.get(1) + " +" + (list.size() - 2) + " tỉnh";
        } else if ("BY_PROPERTY".equals(geo) && v.getTargetPropertyNames() != null && !v.getTargetPropertyNames().isBlank()) {
            List<String> list = Arrays.stream(v.getTargetPropertyNames().split(","))
                    .map(String::trim).filter(s -> !s.isEmpty()).toList();
            if (list.size() <= 2) geoLabel = String.join(", ", list);
            else geoLabel = list.get(0) + ", " + list.get(1) + " +" + (list.size() - 2) + " cơ sở";
        } else {
            geoLabel = "Toàn quốc (Apply All)";
        }

        String featLabel = getFeatureLabel(v.getTargetFeature());
        return featLabel + " · " + geoLabel;
    }

    public static String getFeatureLabel(String targetFeature) {
        if (targetFeature == null || targetFeature.isBlank() || "ALL_FEATURES".equalsIgnoreCase(targetFeature)) {
            return "Toàn bộ tính năng";
        }
        return switch (targetFeature.toUpperCase()) {
            case "ROOM_BOOKING" -> "Đặt phòng lưu trú";
            case "LONG_TERM_LEASE" -> "Thuê dài hạn";
            case "SERVICE_ADDON" -> "Dịch vụ phụ trợ";
            case "FLASH_DEAL" -> "Flash Sale";
            case "FIRST_BOOKING" -> "Khách đặt lần đầu";
            case "VIP_LOYALTY" -> "Khách hàng VIP";
            default -> targetFeature;
        };
    }
}
