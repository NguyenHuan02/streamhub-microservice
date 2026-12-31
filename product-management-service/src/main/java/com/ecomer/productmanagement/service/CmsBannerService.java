package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.CmsBanner;
import com.ecomer.productmanagement.repository.CmsBannerRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class CmsBannerService {

    private final CmsBannerRepository bannerRepo;

    @PostConstruct
    public void seedDefaultsIfEmpty() {
        try {
            if (bannerRepo.count() > 0) return;
            bannerRepo.saveAll(List.of(
                    CmsBanner.builder()
                            .code("BN-101")
                            .title("Chào Hè Rực Rỡ — Giảm Đến 35% Toàn Sàn")
                            .subtitle("Ưu đãi đặc biệt cho hàng trăm khách sạn, villa và homestay cao cấp tại Đà Nẵng, Nha Trang, Phú Quốc, Đà Lạt.")
                            .placement("HERO_HOME")
                            .targetUrl("/search")
                            .imageUrl("https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1000&auto=format&fit=crop&q=70")
                            .buttonText("Khám Phá Ngay")
                            .displayOrder(1)
                            .isActive(true)
                            .startDate("2026-01-01")
                            .endDate("2026-12-31")
                            .clicks(4320L)
                            .impressions(54100L)
                            .build(),
                    CmsBanner.builder()
                            .code("BN-102")
                            .title("Tuần Lễ Đối Tác Boutique — Hoàn Tiền 10%")
                            .subtitle("Áp dụng cho chuỗi Boutique Hotel & Homestay mới gia nhập SmartStay Enterprise.")
                            .placement("DEALS_SECTION")
                            .targetUrl("/search")
                            .imageUrl("https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1000&auto=format&fit=crop&q=70")
                            .buttonText("Xem Ưu Đãi")
                            .displayOrder(2)
                            .isActive(true)
                            .startDate("2026-01-01")
                            .endDate("2026-12-31")
                            .clicks(1850L)
                            .impressions(21200L)
                            .build(),
                    CmsBanner.builder()
                            .code("BN-103")
                            .title("SmartStay đảm bảo giá tốt nhất — Hỗ trợ 24/7 & Xác nhận đặt phòng tức thì")
                            .subtitle("Đặt phòng trực tiếp với Chủ cơ sở, không phí ẩn, tích điểm ưu đãi thành viên.")
                            .placement("ANNOUNCEMENT_BAR")
                            .targetUrl("/search")
                            .imageUrl("")
                            .buttonText("Tìm Phòng Ngay")
                            .displayOrder(1)
                            .isActive(true)
                            .startDate("2026-01-01")
                            .endDate("2026-12-31")
                            .clicks(310L)
                            .impressions(12500L)
                            .build()
            ));
            log.info("[CMS-BANNERS] Seeded default CMS banners into PostgreSQL.");
        } catch (Exception e) {
            log.warn("[CMS-BANNERS] Initial seed skipped: {}", e.getMessage());
        }
    }

    public List<CmsBanner> listPublicBanners(String placement) {
        List<CmsBanner> activeList = (placement != null && !placement.isBlank())
                ? bannerRepo.findByIsActiveTrueAndPlacementOrderByDisplayOrderAscIdDesc(placement.trim().toUpperCase())
                : bannerRepo.findByIsActiveTrueOrderByDisplayOrderAscIdDesc();
        LocalDate today = LocalDate.now();
        return activeList.stream()
                .filter(b -> isWithinSchedule(b, today))
                .collect(Collectors.toList());
    }

    private boolean isWithinSchedule(CmsBanner b, LocalDate today) {
        try {
            if (b.getStartDate() != null && !b.getStartDate().isBlank()) {
                LocalDate start = LocalDate.parse(b.getStartDate().trim().substring(0, 10));
                if (today.isBefore(start)) return false;
            }
            if (b.getEndDate() != null && !b.getEndDate().isBlank()) {
                LocalDate end = LocalDate.parse(b.getEndDate().trim().substring(0, 10));
                if (today.isAfter(end)) return false;
            }
        } catch (Exception ignored) {
            // If a legacy date format cannot be parsed, do not accidentally hide an active banner
        }
        return true;
    }

    public List<CmsBanner> listAllForAdmin() {
        return bannerRepo.findAllByOrderByDisplayOrderAscIdDesc();
    }

    @Transactional
    public CmsBanner createBanner(CmsBanner req) {
        if (req.getTitle() == null || req.getTitle().isBlank()) {
            throw new IllegalArgumentException("Tiêu đề banner không được để trống.");
        }
        if (req.getCode() == null || req.getCode().isBlank()) {
            req.setCode("BN-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        if (req.getPlacement() == null || req.getPlacement().isBlank()) {
            req.setPlacement("HERO_HOME");
        }
        if (req.getStartDate() == null || req.getStartDate().isBlank()) {
            req.setStartDate(LocalDate.now().toString());
        }
        if (req.getEndDate() == null || req.getEndDate().isBlank()) {
            req.setEndDate(LocalDate.now().plusMonths(6).toString());
        }
        req.setId(null);
        return bannerRepo.save(req);
    }

    @Transactional
    public CmsBanner updateBanner(Long id, CmsBanner req) {
        CmsBanner existing = bannerRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy banner #" + id));
        if (req.getTitle() != null && !req.getTitle().isBlank()) existing.setTitle(req.getTitle().trim());
        if (req.getSubtitle() != null) existing.setSubtitle(req.getSubtitle());
        if (req.getPlacement() != null && !req.getPlacement().isBlank()) existing.setPlacement(req.getPlacement().trim().toUpperCase());
        if (req.getTargetUrl() != null) existing.setTargetUrl(req.getTargetUrl());
        if (req.getImageUrl() != null) existing.setImageUrl(req.getImageUrl());
        if (req.getButtonText() != null) existing.setButtonText(req.getButtonText());
        if (req.getDisplayOrder() != null) existing.setDisplayOrder(req.getDisplayOrder());
        if (req.getIsActive() != null) existing.setIsActive(req.getIsActive());
        if (req.getStartDate() != null) existing.setStartDate(req.getStartDate());
        if (req.getEndDate() != null) existing.setEndDate(req.getEndDate());
        return bannerRepo.save(existing);
    }

    @Transactional
    public CmsBanner toggleBanner(Long id) {
        CmsBanner existing = bannerRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy banner #" + id));
        existing.setIsActive(!Boolean.TRUE.equals(existing.getIsActive()));
        return bannerRepo.save(existing);
    }

    @Transactional
    public CmsBanner recordClick(Long id) {
        CmsBanner existing = bannerRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy banner #" + id));
        existing.setClicks((existing.getClicks() != null ? existing.getClicks() : 0L) + 1L);
        return bannerRepo.save(existing);
    }

    @Transactional
    public int recordImpressions(Collection<Long> ids) {
        if (ids == null || ids.isEmpty()) return 0;
        List<CmsBanner> list = bannerRepo.findAllById(ids);
        for (CmsBanner b : list) {
            b.setImpressions((b.getImpressions() != null ? b.getImpressions() : 0L) + 1L);
        }
        bannerRepo.saveAll(list);
        return list.size();
    }

    @Transactional
    public CmsBanner updateDisplayOrder(Long id, Integer displayOrder) {
        CmsBanner existing = bannerRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy banner #" + id));
        existing.setDisplayOrder(Math.max(1, displayOrder != null ? displayOrder : 1));
        return bannerRepo.save(existing);
    }

    @Transactional
    public CmsBanner duplicateBanner(Long id) {
        CmsBanner src = bannerRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy banner #" + id));
        CmsBanner copy = CmsBanner.builder()
                .code("BN-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase())
                .title(src.getTitle() + " (Bản sao)")
                .subtitle(src.getSubtitle())
                .placement(src.getPlacement())
                .targetUrl(src.getTargetUrl())
                .imageUrl(src.getImageUrl())
                .buttonText(src.getButtonText())
                .displayOrder((src.getDisplayOrder() != null ? src.getDisplayOrder() : 1) + 1)
                .isActive(false)
                .startDate(src.getStartDate())
                .endDate(src.getEndDate())
                .clicks(0L)
                .impressions(0L)
                .build();
        return bannerRepo.save(copy);
    }

    @Transactional
    public void deleteBanner(Long id) {
        CmsBanner existing = bannerRepo.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy banner #" + id));
        existing.setIsActive(false);
        existing.setValidFlag(2);
        bannerRepo.save(existing);
    }
}
