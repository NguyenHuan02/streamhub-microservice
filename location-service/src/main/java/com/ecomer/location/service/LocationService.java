package com.ecomer.location.service;

import com.ecomer.location.dto.LocationDtos.*;
import com.ecomer.location.entity.Hamlet;
import com.ecomer.location.entity.LocationSyncLog;
import com.ecomer.location.entity.Province;
import com.ecomer.location.entity.Ward;
import com.ecomer.location.repository.HamletRepository;
import com.ecomer.location.repository.LocationSyncLogRepository;
import com.ecomer.location.repository.ProvinceRepository;
import com.ecomer.location.repository.WardRepository;
import com.ecomer.location.util.TextNormalizerUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class LocationService {

    private final ProvinceRepository provinceRepository;
    private final WardRepository wardRepository;
    private final HamletRepository hamletRepository;
    private final LocationSyncLogRepository syncLogRepository;

    public StatsResponse getStats() {
        Optional<LocationSyncLog> lastSync = syncLogRepository.findTopByOrderBySyncedAtDesc();
        return StatsResponse.builder()
                .service("location-service")
                .countryCode("VN")
                .provincesCount(provinceRepository.count())
                .wardsCount(wardRepository.count())
                .hamletsCount(hamletRepository.count())
                .datasetVersion(lastSync.map(LocationSyncLog::getDatasetVersion).orElse("v5.2.0"))
                .latestDecree(lastSync.map(LocationSyncLog::getLatestDecree).orElse("388/NQ-UBTVQH16"))
                .lastSyncedAt(lastSync.map(LocationSyncLog::getSyncedAt).orElse(null))
                .lastSyncSource(lastSync.map(LocationSyncLog::getSource).orElse("LOCAL_BUNDLE"))
                .structure("2-tier Administrative Hierarchy (Province/City -> Ward/Commune -> Hamlet/Neighborhood + 5-digit National Postcodes)")
                .build();
    }

    public List<ProvinceDTO> listProvinces(String q) {
        List<Province> list = (q != null && !q.isBlank())
                ? provinceRepository.searchByQuery(TextNormalizerUtil.normalizeSearch(q), PageRequest.of(0, 50))
                : provinceRepository.findByIsActiveTrueOrderByNameAsc();
        return list.stream().map(this::toProvinceDTO).toList();
    }

    public ProvinceDTO getProvince(String code) {
        Province p = provinceRepository.findById(code)
                .orElseThrow(() -> new IllegalArgumentException("Province not found: " + code));
        return toProvinceDTO(p);
    }

    public List<WardDTO> listWardsByProvince(String provinceCode, String q) {
        Province province = provinceRepository.findById(provinceCode)
                .orElseThrow(() -> new IllegalArgumentException("Province not found: " + provinceCode));

        List<Ward> wards = (q != null && !q.isBlank())
                ? wardRepository.searchInProvince(provinceCode, TextNormalizerUtil.normalizeSearch(q))
                : wardRepository.findByProvinceCodeAndIsActiveTrueOrderByNameAsc(provinceCode);

        return wards.stream().map(w -> toWardDTO(w, province)).toList();
    }

    public WardDTO getWard(String wardCode) {
        Ward ward = wardRepository.findById(wardCode)
                .orElseThrow(() -> new IllegalArgumentException("Ward not found: " + wardCode));
        Province province = provinceRepository.findById(ward.getProvinceCode()).orElse(null);
        return toWardDTO(ward, province);
    }

    public List<HamletDTO> listHamletsByWard(String wardCode, String q) {
        Ward ward = wardRepository.findById(wardCode)
                .orElseThrow(() -> new IllegalArgumentException("Ward not found: " + wardCode));
        Province province = provinceRepository.findById(ward.getProvinceCode()).orElse(null);

        List<Hamlet> hamlets = (q != null && !q.isBlank())
                ? hamletRepository.searchInWard(wardCode, TextNormalizerUtil.normalizeSearch(q))
                : hamletRepository.findByWardCodeAndIsActiveTrueOrderByFullNameAsc(wardCode);

        return hamlets.stream().map(h -> toHamletDTO(h, ward, province)).toList();
    }

    @Transactional
    public HamletDTO createHamlet(CreateHamletRequest req) {
        if (req.getWardCode() == null || req.getWardCode().isBlank()) {
            throw new IllegalArgumentException("wardCode is required");
        }
        if (req.getName() == null || req.getName().isBlank()) {
            throw new IllegalArgumentException("name is required");
        }

        Ward ward = wardRepository.findById(req.getWardCode().trim())
                .orElseThrow(() -> new IllegalArgumentException("Ward not found: " + req.getWardCode()));
        Province province = provinceRepository.findById(ward.getProvinceCode()).orElse(null);

        String type = normalizeHamletType(req.getHamletType());
        String rawName = req.getName().trim();
        String fullName = buildHamletFullName(type, rawName);

        Optional<Hamlet> existing = hamletRepository.findByWardCodeAndFullNameIgnoreCase(ward.getCode(), fullName);
        if (existing.isPresent()) {
            Hamlet h = existing.get();
            if (!Boolean.TRUE.equals(h.getIsActive())) {
                h.setIsActive(true);
                hamletRepository.save(h);
            }
            return toHamletDTO(h, ward, province);
        }

        String postcode = (req.getPostcode() != null && !req.getPostcode().isBlank())
                ? req.getPostcode().trim()
                : ward.getPostcode();

        Hamlet entity = Hamlet.builder()
                .countryCode(ward.getCountryCode())
                .code("H-" + ward.getCode() + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase())
                .wardCode(ward.getCode())
                .provinceCode(ward.getProvinceCode())
                .name(rawName)
                .hamletType(type)
                .fullName(fullName)
                .postcode(postcode)
                .searchText(TextNormalizerUtil.joinSearch(fullName, rawName, ward.getFullName(),
                        province != null ? province.getName() : "", postcode))
                .isActive(true)
                .build();

        return toHamletDTO(hamletRepository.save(entity), ward, province);
    }

    @Transactional
    public List<HamletDTO> createHamletsBatch(List<CreateHamletRequest> requests) {
        if (requests == null || requests.isEmpty()) return List.of();
        List<HamletDTO> result = new ArrayList<>();
        for (CreateHamletRequest req : requests) {
            result.add(createHamlet(req));
        }
        return result;
    }

    @Transactional
    public HamletDTO updateHamlet(Long id, CreateHamletRequest req) {
        Hamlet entity = hamletRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Hamlet not found: " + id));
        Ward ward = wardRepository.findById(
                (req.getWardCode() != null && !req.getWardCode().isBlank()) ? req.getWardCode().trim() : entity.getWardCode()
        ).orElseThrow(() -> new IllegalArgumentException("Ward not found"));
        Province province = provinceRepository.findById(ward.getProvinceCode()).orElse(null);

        String type = req.getHamletType() != null && !req.getHamletType().isBlank()
                ? normalizeHamletType(req.getHamletType())
                : entity.getHamletType();
        String rawName = req.getName() != null && !req.getName().isBlank()
                ? req.getName().trim()
                : entity.getName();
        String fullName = buildHamletFullName(type, rawName);

        entity.setWardCode(ward.getCode());
        entity.setProvinceCode(ward.getProvinceCode());
        entity.setHamletType(type);
        entity.setName(rawName);
        entity.setFullName(fullName);
        if (req.getPostcode() != null && !req.getPostcode().isBlank()) {
            entity.setPostcode(req.getPostcode().trim());
        } else if (entity.getPostcode() == null || entity.getPostcode().isBlank()) {
            entity.setPostcode(ward.getPostcode());
        }
        entity.setSearchText(TextNormalizerUtil.joinSearch(fullName, rawName, ward.getFullName(),
                province != null ? province.getName() : "", entity.getPostcode()));

        return toHamletDTO(hamletRepository.save(entity), ward, province);
    }

    @Transactional
    public void deleteHamlet(Long id) {
        Hamlet entity = hamletRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Hamlet not found: " + id));
        hamletRepository.delete(entity);
    }

    public UnifiedSearchResponse searchAll(String q, int limit) {
        int safeLimit = Math.max(1, Math.min(limit, 50));
        String norm = TextNormalizerUtil.normalizeSearch(q);
        if (norm.isBlank()) {
            return UnifiedSearchResponse.builder().query(q).provinces(List.of()).wards(List.of()).hamlets(List.of()).build();
        }

        Map<String, Province> provinceMap = provinceRepository.findAll().stream()
                .collect(Collectors.toMap(Province::getCode, Function.identity(), (a, b) -> a));

        List<ProvinceDTO> provinces = provinceRepository.searchByQuery(norm, PageRequest.of(0, safeLimit))
                .stream().map(this::toProvinceDTO).toList();

        List<WardDTO> wards = wardRepository.searchGlobal(norm, PageRequest.of(0, safeLimit))
                .stream().map(w -> toWardDTO(w, provinceMap.get(w.getProvinceCode()))).toList();

        List<Hamlet> foundHamlets = hamletRepository.searchGlobal(norm, PageRequest.of(0, safeLimit));
        Set<String> wardCodes = foundHamlets.stream().map(Hamlet::getWardCode).collect(Collectors.toSet());
        Map<String, Ward> wardMap = wardRepository.findAllById(wardCodes).stream()
                .collect(Collectors.toMap(Ward::getCode, Function.identity(), (a, b) -> a));

        List<HamletDTO> hamlets = foundHamlets.stream()
                .map(h -> toHamletDTO(h, wardMap.get(h.getWardCode()), provinceMap.get(h.getProvinceCode())))
                .toList();

        return UnifiedSearchResponse.builder()
                .query(q)
                .provinces(provinces)
                .wards(wards)
                .hamlets(hamlets)
                .build();
    }

    public PostcodeLookupResponse lookupByPostcode(String postcode) {
        String clean = postcode == null ? "" : postcode.replaceAll("[^0-9]", "");
        if (clean.length() < 2) {
            throw new IllegalArgumentException("Postal code must contain at least 2 digits (e.g. 10000, 11120, 49000)");
        }
        String prefix2 = clean.substring(0, 2);

        Map<String, Province> provinceMap = provinceRepository.findAll().stream()
                .collect(Collectors.toMap(Province::getCode, Function.identity(), (a, b) -> a));

        List<ProvinceDTO> provinces = provinceRepository.findByPostcodeOrPrefix(clean, prefix2)
                .stream().map(this::toProvinceDTO).toList();

        List<WardDTO> wards = wardRepository.findByPostcodeStartingWithAndIsActiveTrueOrderByNameAsc(clean, PageRequest.of(0, 100))
                .stream().map(w -> toWardDTO(w, provinceMap.get(w.getProvinceCode()))).toList();

        List<Hamlet> foundHamlets = hamletRepository.findByPostcodeStartingWithAndIsActiveTrueOrderByFullNameAsc(clean, PageRequest.of(0, 100));
        Set<String> wardCodes = foundHamlets.stream().map(Hamlet::getWardCode).collect(Collectors.toSet());
        Map<String, Ward> wardMap = wardRepository.findAllById(wardCodes).stream()
                .collect(Collectors.toMap(Ward::getCode, Function.identity(), (a, b) -> a));

        List<HamletDTO> hamlets = foundHamlets.stream()
                .map(h -> toHamletDTO(h, wardMap.get(h.getWardCode()), provinceMap.get(h.getProvinceCode())))
                .toList();

        return PostcodeLookupResponse.builder()
                .postcode(clean)
                .provinces(provinces)
                .wards(wards)
                .hamlets(hamlets)
                .build();
    }

    public FormattedAddressResponse formatAddress(FormatAddressRequest req) {
        Hamlet hamlet = req.getHamletId() != null ? hamletRepository.findById(req.getHamletId()).orElse(null) : null;
        String resolvedWardCode = hamlet != null ? hamlet.getWardCode() : req.getWardCode();
        Ward ward = (resolvedWardCode != null && !resolvedWardCode.isBlank())
                ? wardRepository.findById(resolvedWardCode).orElse(null) : null;
        String resolvedProvinceCode = ward != null ? ward.getProvinceCode() : req.getProvinceCode();
        Province province = (resolvedProvinceCode != null && !resolvedProvinceCode.isBlank())
                ? provinceRepository.findById(resolvedProvinceCode).orElse(null) : null;

        String hamletLabel = hamlet != null
                ? hamlet.getFullName()
                : (req.getHamletName() != null && !req.getHamletName().isBlank() ? req.getHamletName().trim() : null);
        String wardLabel = ward != null ? ward.getFullName() : null;
        String provinceLabel = province != null ? province.getFullName() : null;

        String postcode = hamlet != null && hamlet.getPostcode() != null
                ? hamlet.getPostcode()
                : (ward != null && ward.getPostcode() != null
                ? ward.getPostcode()
                : (province != null ? province.getDefaultPostcode() : null));

        List<String> parts = new ArrayList<>();
        if (req.getStreetDetail() != null && !req.getStreetDetail().isBlank()) parts.add(req.getStreetDetail().trim());
        if (hamletLabel != null) parts.add(hamletLabel);
        if (wardLabel != null) parts.add(wardLabel);
        if (provinceLabel != null) parts.add(provinceLabel);

        String fullAddress = String.join(", ", parts);
        if (req.isIncludePostcode() && postcode != null && !postcode.isBlank() && !fullAddress.isBlank()) {
            fullAddress = fullAddress + " (" + postcode + ")";
        }

        return FormattedAddressResponse.builder()
                .fullAddress(fullAddress)
                .streetDetail(req.getStreetDetail())
                .hamlet(hamletLabel)
                .ward(wardLabel)
                .province(provinceLabel)
                .postcode(postcode)
                .wardCode(ward != null ? ward.getCode() : null)
                .provinceCode(province != null ? province.getCode() : null)
                .countryCode(province != null ? province.getCountryCode() : "VN")
                .build();
    }

    public List<LocationSyncLog> getSyncLogs() {
        return syncLogRepository.findTop20ByOrderBySyncedAtDesc();
    }

    private String normalizeHamletType(String raw) {
        if (raw == null || raw.isBlank()) return "THÔN";
        return raw.trim().toUpperCase(Locale.ROOT);
    }

    private String buildHamletFullName(String type, String name) {
        String lower = name.toLowerCase(Locale.ROOT);
        if (lower.startsWith("thôn ") || lower.startsWith("tổ ") || lower.startsWith("xóm ")
                || lower.startsWith("ấp ") || lower.startsWith("bản ") || lower.startsWith("khu phố ")
                || lower.startsWith("khối ") || lower.startsWith("buôn ")) {
            return name;
        }
        String prefix = switch (type) {
            case "TỔ DÂN PHỐ", "TO DAN PHO", "TDP" -> "Tổ dân phố ";
            case "XÓM", "XOM" -> "Xóm ";
            case "ẤP", "AP" -> "Ấp ";
            case "BẢN", "BAN" -> "Bản ";
            case "KHU PHỐ", "KHU PHO" -> "Khu phố ";
            case "KHỐI", "KHOI" -> "Khối ";
            case "BUÔN", "BUON" -> "Buôn ";
            default -> "Thôn ";
        };
        return prefix + name;
    }

    private ProvinceDTO toProvinceDTO(Province p) {
        return ProvinceDTO.builder()
                .code(p.getCode())
                .countryCode(p.getCountryCode())
                .name(p.getName())
                .nameEn(p.getNameEn())
                .fullName(p.getFullName())
                .fullNameEn(p.getFullNameEn())
                .codeName(p.getCodeName())
                .administrativeUnit(p.getAdministrativeUnit())
                .postcodePrefix(p.getPostcodePrefix())
                .defaultPostcode(p.getDefaultPostcode())
                .build();
    }

    private WardDTO toWardDTO(Ward w, Province p) {
        return WardDTO.builder()
                .code(w.getCode())
                .countryCode(w.getCountryCode())
                .provinceCode(w.getProvinceCode())
                .provinceName(p != null ? p.getName() : null)
                .provinceFullName(p != null ? p.getFullName() : null)
                .name(w.getName())
                .nameEn(w.getNameEn())
                .fullName(w.getFullName())
                .fullNameEn(w.getFullNameEn())
                .codeName(w.getCodeName())
                .administrativeUnit(w.getAdministrativeUnit())
                .postcode(w.getPostcode())
                .build();
    }

    private HamletDTO toHamletDTO(Hamlet h, Ward w, Province p) {
        return HamletDTO.builder()
                .id(h.getId())
                .code(h.getCode())
                .countryCode(h.getCountryCode())
                .wardCode(h.getWardCode())
                .wardFullName(w != null ? w.getFullName() : null)
                .provinceCode(h.getProvinceCode())
                .provinceFullName(p != null ? p.getFullName() : null)
                .name(h.getName())
                .hamletType(h.getHamletType())
                .fullName(h.getFullName())
                .postcode(h.getPostcode() != null ? h.getPostcode() : (w != null ? w.getPostcode() : null))
                .build();
    }
}
