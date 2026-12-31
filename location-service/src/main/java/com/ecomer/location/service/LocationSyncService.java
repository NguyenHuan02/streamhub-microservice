package com.ecomer.location.service;

import com.ecomer.location.entity.Hamlet;
import com.ecomer.location.entity.LocationSyncLog;
import com.ecomer.location.entity.Province;
import com.ecomer.location.entity.Ward;
import com.ecomer.location.repository.HamletRepository;
import com.ecomer.location.repository.LocationSyncLogRepository;
import com.ecomer.location.repository.ProvinceRepository;
import com.ecomer.location.repository.WardRepository;
import com.ecomer.location.util.TextNormalizerUtil;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.io.InputStream;
import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class LocationSyncService implements ApplicationRunner {

    private final ProvinceRepository provinceRepository;
    private final WardRepository wardRepository;
    private final HamletRepository hamletRepository;
    private final LocationSyncLogRepository syncLogRepository;
    private final ObjectMapper objectMapper;
    private final RestTemplate restTemplate;

    @Value("${location.remote-dataset-url}")
    private String remoteDatasetUrl;

    @Value("${location.remote-metadata-url}")
    private String remoteMetadataUrl;

    @Value("${location.auto-seed-on-startup:true}")
    private boolean autoSeedOnStartup;

    @Override
    public void run(ApplicationArguments args) {
        if (!autoSeedOnStartup) return;

        long existingProvinces = provinceRepository.count();
        long existingWards = wardRepository.count();
        if (existingProvinces == 0 || existingWards == 0) {
            log.info("[LOCATION-SERVICE] Database empty. Auto-seeding official Vietnam 2-tier dataset (34 provinces + 3,321 wards + postcodes)...");
            syncFromLocalBundle();
        } else {
            log.info("[LOCATION-SERVICE] Ready: {} provinces, {} wards, {} hamlets.",
                    existingProvinces, existingWards, hamletRepository.count());
        }
    }

    @Transactional
    public LocationSyncLog syncFromLocalBundle() {
        try {
            ClassPathResource dataRes = new ClassPathResource("data/vn_units_full.json");
            ClassPathResource metaRes = new ClassPathResource("data/vn_units_metadata.json");
            JsonNode root;
            JsonNode meta = null;
            try (InputStream is = dataRes.getInputStream()) {
                root = objectMapper.readTree(is);
            }
            if (metaRes.exists()) {
                try (InputStream is = metaRes.getInputStream()) {
                    meta = objectMapper.readTree(is);
                }
            }
            return importDataset(root, meta, "LOCAL_BUNDLE");
        } catch (Exception e) {
            log.error("[LOCATION-SERVICE] Local seed failed", e);
            return syncLogRepository.save(LocationSyncLog.builder()
                    .countryCode("VN")
                    .source("LOCAL_BUNDLE")
                    .status("FAILED")
                    .message("Local import failed: " + e.getMessage())
                    .syncedAt(LocalDateTime.now())
                    .build());
        }
    }

    @Transactional
    public LocationSyncLog syncFromGitHub() {
        try {
            log.info("[LOCATION-SERVICE] Syncing latest dataset from {}", remoteDatasetUrl);
            String jsonBody = restTemplate.getForObject(remoteDatasetUrl, String.class);
            if (jsonBody == null || jsonBody.isBlank()) {
                throw new IllegalStateException("Remote dataset response is empty");
            }
            JsonNode root = objectMapper.readTree(jsonBody);
            JsonNode meta = null;
            try {
                String metaBody = restTemplate.getForObject(remoteMetadataUrl, String.class);
                if (metaBody != null && !metaBody.isBlank()) {
                    meta = objectMapper.readTree(metaBody);
                }
            } catch (Exception ex) {
                log.warn("[LOCATION-SERVICE] Metadata fetch skipped: {}", ex.getMessage());
            }
            return importDataset(root, meta, "GITHUB_ONLINE");
        } catch (Exception e) {
            log.error("[LOCATION-SERVICE] GitHub sync failed", e);
            return syncLogRepository.save(LocationSyncLog.builder()
                    .countryCode("VN")
                    .source("GITHUB_ONLINE")
                    .status("FAILED")
                    .message("Online sync failed: " + e.getMessage())
                    .syncedAt(LocalDateTime.now())
                    .build());
        }
    }

    private LocationSyncLog importDataset(JsonNode root, JsonNode meta, String source) {
        if (root == null || !root.isArray()) {
            throw new IllegalArgumentException("Dataset JSON must be an array");
        }

        String datasetVersion = meta != null ? text(meta, "DatasetVersion") : "v5.2.0";
        String latestDecree = meta != null ? text(meta, "LatestDecree") : "388/NQ-UBTVQH16";

        List<Province> provincesToSave = new ArrayList<>();
        List<Ward> wardsToSave = new ArrayList<>();
        LocalDateTime now = LocalDateTime.now();

        for (JsonNode pNode : root) {
            String pCode = text(pNode, "Code");
            if (pCode == null || pCode.isBlank()) continue;

            String pName = text(pNode, "Name");
            String pNameEn = text(pNode, "NameEn");
            String pFullName = text(pNode, "FullName");
            String pFullNameEn = text(pNode, "FullNameEn");
            String pCodeName = text(pNode, "CodeName");
            String pAdminUnit = text(pNode, "AdministrativeUnitShortName");
            String pPostcodePrefix = text(pNode, "PostalCodePrefix");

            JsonNode wardsArray = pNode.has("Wards") ? pNode.get("Wards") : pNode.get("wards");
            String firstWardPostcode = null;

            if (wardsArray != null && wardsArray.isArray()) {
                for (JsonNode wNode : wardsArray) {
                    String wCode = text(wNode, "Code");
                    if (wCode == null || wCode.isBlank()) continue;

                    String wName = text(wNode, "Name");
                    String wNameEn = text(wNode, "NameEn");
                    String wFullName = text(wNode, "FullName");
                    String wFullNameEn = text(wNode, "FullNameEn");
                    String wCodeName = text(wNode, "CodeName");
                    String wAdminUnit = text(wNode, "AdministrativeUnitShortName");
                    String wPostcode = text(wNode, "PostalCode");

                    if (firstWardPostcode == null && wPostcode != null && !wPostcode.isBlank()) {
                        firstWardPostcode = wPostcode;
                    }

                    wardsToSave.add(Ward.builder()
                            .code(wCode)
                            .countryCode("VN")
                            .provinceCode(pCode)
                            .name(wName != null ? wName : wFullName)
                            .nameEn(wNameEn)
                            .fullName(wFullName != null ? wFullName : wName)
                            .fullNameEn(wFullNameEn)
                            .codeName(wCodeName)
                            .administrativeUnit(wAdminUnit)
                            .postcode(wPostcode)
                            .searchText(TextNormalizerUtil.joinSearch(wFullName, wName, wNameEn, pName, wPostcode))
                            .isActive(true)
                            .createdAt(now)
                            .updatedAt(now)
                            .build());
                }
            }

            if (firstWardPostcode == null && pPostcodePrefix != null && !pPostcodePrefix.isBlank()) {
                String prefix2 = pPostcodePrefix.split(",")[0].trim();
                if (prefix2.length() == 2) firstWardPostcode = prefix2 + "000";
            }

            provincesToSave.add(Province.builder()
                    .code(pCode)
                    .countryCode("VN")
                    .name(pName != null ? pName : pFullName)
                    .nameEn(pNameEn)
                    .fullName(pFullName != null ? pFullName : pName)
                    .fullNameEn(pFullNameEn)
                    .codeName(pCodeName)
                    .administrativeUnit(pAdminUnit)
                    .postcodePrefix(pPostcodePrefix)
                    .defaultPostcode(firstWardPostcode)
                    .searchText(TextNormalizerUtil.joinSearch(pFullName, pName, pNameEn, pCodeName, pPostcodePrefix))
                    .isActive(true)
                    .createdAt(now)
                    .updatedAt(now)
                    .build());
        }

        provinceRepository.saveAll(provincesToSave);
        wardRepository.saveAll(wardsToSave);

        if (hamletRepository.count() == 0) {
            seedSampleHamlets(wardsToSave);
        }

        long totalHamlets = hamletRepository.count();
        log.info("[LOCATION-SERVICE] Imported {} provinces, {} wards, {} hamlets (version={}, decree={})",
                provincesToSave.size(), wardsToSave.size(), totalHamlets, datasetVersion, latestDecree);

        return syncLogRepository.save(LocationSyncLog.builder()
                .countryCode("VN")
                .source(source)
                .datasetVersion(datasetVersion)
                .latestDecree(latestDecree)
                .provincesCount(provincesToSave.size())
                .wardsCount(wardsToSave.size())
                .hamletsCount((int) totalHamlets)
                .status("SUCCESS")
                .message("Đồng bộ thành công " + provincesToSave.size() + " Tỉnh/TP và " + wardsToSave.size() + " Xã/Phường/Đặc khu kèm mã bưu chính.")
                .syncedAt(LocalDateTime.now())
                .build());
    }

    private void seedSampleHamlets(List<Ward> wards) {
        Map<String, Ward> targets = new LinkedHashMap<>();
        for (Ward w : wards) {
            String norm = TextNormalizerUtil.normalizeSearch(w.getFullName());
            if (("01".equals(w.getProvinceCode()) && (norm.contains("ba dinh") || norm.contains("hoan kiem")))
                    || ("46".equals(w.getProvinceCode()) && (norm.contains("phu xuan") || norm.contains("thuan hoa") || norm.contains("huong thuy")))
                    || ("48".equals(w.getProvinceCode()) && (norm.contains("hai chau") || norm.contains("son tra")))
                    || ("79".equals(w.getProvinceCode()) && (norm.contains("sai gon") || norm.contains("ben thanh")))) {
                targets.putIfAbsent(w.getCode(), w);
            }
        }

        List<Hamlet> toSave = new ArrayList<>();
        LocalDateTime now = LocalDateTime.now();
        for (Ward w : targets.values()) {
            boolean isRural = w.getAdministrativeUnit() != null && w.getAdministrativeUnit().toLowerCase().contains("xã");
            String type = isRural ? "THÔN" : "TỔ DÂN PHỐ";
            String prefix = isRural ? "Thôn " : "Tổ dân phố ";
            for (int i = 1; i <= 3; i++) {
                String fullName = prefix + i;
                toSave.add(Hamlet.builder()
                        .countryCode("VN")
                        .code("H-" + w.getCode() + "-" + String.format("%03d", i))
                        .wardCode(w.getCode())
                        .provinceCode(w.getProvinceCode())
                        .name(String.valueOf(i))
                        .hamletType(type)
                        .fullName(fullName)
                        .postcode(w.getPostcode())
                        .searchText(TextNormalizerUtil.joinSearch(fullName, w.getFullName(), w.getPostcode()))
                        .isActive(true)
                        .createdAt(now)
                        .updatedAt(now)
                        .build());
            }
        }
        if (!toSave.isEmpty()) {
            hamletRepository.saveAll(toSave);
        }
    }

    private String text(JsonNode node, String field) {
        if (node == null || !node.has(field) || node.get(field).isNull()) return null;
        return node.get(field).asText();
    }
}
