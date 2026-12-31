package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.entity.CmsBanner;
import com.ecomer.productmanagement.service.CmsBannerService;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.TimeUnit;

@RestController
@RequestMapping("/stay-manager/cms/banners")
@RequiredArgsConstructor
public class CmsBannerController {

    private static final Path UPLOAD_DIR = Paths.get(System.getProperty("java.io.tmpdir"), "smartstay-cms-banners");

    private final CmsBannerService bannerService;

    @GetMapping("/public")
    public ResponseEntity<List<CmsBanner>> listPublicBanners(
            @RequestParam(required = false) String placement) {
        return ResponseEntity.ok(bannerService.listPublicBanners(placement));
    }

    @PostMapping("/{id}/click")
    public ResponseEntity<CmsBanner> recordClick(@PathVariable Long id) {
        return ResponseEntity.ok(bannerService.recordClick(id));
    }

    @PostMapping("/impressions")
    public ResponseEntity<Map<String, Object>> recordImpressions(@RequestBody Map<String, List<Number>> body) {
        List<Long> ids = (body != null && body.get("ids") != null)
                ? body.get("ids").stream().filter(java.util.Objects::nonNull).map(Number::longValue).toList()
                : List.of();
        int updated = bannerService.recordImpressions(ids);
        return ResponseEntity.ok(Map.of("recorded", updated));
    }

    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Map<String, Object>> uploadBannerImage(@RequestParam("file") MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("message", "Vui lòng chọn tệp ảnh hợp lệ."));
        }
        if (file.getSize() > 5L * 1024 * 1024) {
            return ResponseEntity.badRequest().body(Map.of("message", "Kích thước ảnh tối đa 5MB."));
        }
        String ct = file.getContentType() != null ? file.getContentType().toLowerCase() : "";
        if (!ct.startsWith("image/")) {
            return ResponseEntity.badRequest().body(Map.of("message", "Chỉ chấp nhận định dạng ảnh (JPG, PNG, WEBP, GIF)."));
        }
        Files.createDirectories(UPLOAD_DIR);
        String orig = file.getOriginalFilename() != null ? file.getOriginalFilename() : "banner.jpg";
        String ext = orig.contains(".") ? orig.substring(orig.lastIndexOf('.')).replaceAll("[^a-zA-Z0-9.]", "") : ".jpg";
        if (ext.isBlank() || ext.length() > 6) ext = ".jpg";
        String filename = "cms-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12) + ext.toLowerCase();
        Path target = UPLOAD_DIR.resolve(filename).normalize();
        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        String publicUrl = "/api/v1/stay-manager/cms/banners/media/" + filename;
        return ResponseEntity.ok(Map.of("filename", filename, "url", publicUrl));
    }

    @GetMapping("/media/{filename:.+}")
    public ResponseEntity<Resource> serveBannerImage(@PathVariable String filename) throws IOException {
        String safeName = Paths.get(filename).getFileName().toString();
        Path file = UPLOAD_DIR.resolve(safeName).normalize();
        if (!file.startsWith(UPLOAD_DIR) || !Files.exists(file)) {
            return ResponseEntity.notFound().build();
        }
        Resource resource = new UrlResource(file.toUri());
        String detected = Files.probeContentType(file);
        MediaType mediaType = detected != null ? MediaType.parseMediaType(detected) : MediaType.APPLICATION_OCTET_STREAM;
        return ResponseEntity.ok()
                .contentType(mediaType)
                .cacheControl(CacheControl.maxAge(24, TimeUnit.HOURS).cachePublic())
                .body(resource);
    }

    @GetMapping
    public ResponseEntity<List<CmsBanner>> listAllForAdmin() {
        return ResponseEntity.ok(bannerService.listAllForAdmin());
    }

    @PostMapping
    public ResponseEntity<CmsBanner> createBanner(@RequestBody CmsBanner banner) {
        return ResponseEntity.ok(bannerService.createBanner(banner));
    }

    @PutMapping("/{id}")
    public ResponseEntity<CmsBanner> updateBanner(@PathVariable Long id, @RequestBody CmsBanner banner) {
        return ResponseEntity.ok(bannerService.updateBanner(id, banner));
    }

    @PutMapping("/{id}/toggle")
    public ResponseEntity<CmsBanner> toggleBanner(@PathVariable Long id) {
        return ResponseEntity.ok(bannerService.toggleBanner(id));
    }

    @PutMapping("/{id}/order")
    public ResponseEntity<CmsBanner> updateOrder(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        Integer order = body != null ? body.get("displayOrder") : 1;
        return ResponseEntity.ok(bannerService.updateDisplayOrder(id, order));
    }

    @PostMapping("/{id}/duplicate")
    public ResponseEntity<CmsBanner> duplicateBanner(@PathVariable Long id) {
        return ResponseEntity.ok(bannerService.duplicateBanner(id));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, Object>> deleteBanner(@PathVariable Long id) {
        bannerService.deleteBanner(id);
        return ResponseEntity.ok(Map.of("deleted", true, "id", id));
    }
}
