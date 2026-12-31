package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.dto.MediaUploadResponse;
import com.ecomer.productmanagement.service.MediaStorageService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.core.io.support.ResourceRegion;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpRange;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.MediaTypeFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.net.MalformedURLException;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Controller xu ly toan bo media phan cap theo Co so (property-{id}) -> Hang phong (room-type-{id}) / Phong / Avatar.
 * Ho tro:
 * - Cache-Control immutable + ETag + 304 Not Modified de doc anh/avatar cuc nhanh.
 * - HTTP 206 Partial Content (ResourceRegion 2MB chunk) de phat va tua video tuc thi.
 * - Tuong thich nguoc hoan toan voi URL phang cu (/thumbnails/{file}).
 */
@RestController
@RequestMapping({"/media", "/videos"})
@Slf4j
public class MediaController {

    private final MediaStorageService storageService;
    private final AtomicInteger fileCounter = new AtomicInteger(1);

    private static final List<String> ALLOWED_IMAGE_EXTENSIONS = List.of(".jpg", ".jpeg", ".png", ".webp", ".gif");
    private static final List<String> ALLOWED_VIDEO_EXTENSIONS = List.of(".mp4", ".webm", ".mov", ".mkv", ".ogg");
    private static final long MAX_IMAGE_SIZE = 15L * 1024 * 1024;    // 15MB
    private static final long MAX_AVATAR_SIZE = 5L * 1024 * 1024;    // 5MB
    private static final long MAX_VIDEO_SIZE = 500L * 1024 * 1024;   // 500MB
    private static final long VIDEO_CHUNK_SIZE = 2L * 1024 * 1024;   // 2MB/chunk cho HTTP Range Streaming

    public MediaController(MediaStorageService storageService) {
        this.storageService = storageService;
    }

    private String generateFormattedFilename(String originalFilename, List<String> allowedExtensions) {
        String cleanName = originalFilename != null ? Paths.get(originalFilename).getFileName().toString() : "";
        String extension = "";
        if (cleanName.contains(".")) {
            extension = cleanName.substring(cleanName.lastIndexOf(".")).toLowerCase();
        }
        if (!allowedExtensions.contains(extension)) {
            throw new IllegalArgumentException("Định dạng file không được hỗ trợ: " + extension + ". Hợp lệ: " + allowedExtensions);
        }
        String dateStr = LocalDate.now().format(DateTimeFormatter.ofPattern("MMddyyyy"));
        int count = fileCounter.getAndIncrement();
        String uuidShort = UUID.randomUUID().toString().substring(0, 8);
        return dateStr + "_" + count + "_" + uuidShort + extension;
    }

    /**
     * Tai len danh sach hinh anh, tu dong xep vao thu muc:
     * images/property-{propertyId}/room-type-{roomTypeId}/{filename} (hoac draft/room/general).
     */
    @PostMapping({"/images/upload", "/thumbnails/upload"})
    public ResponseEntity<?> uploadImages(
            @RequestParam("files") MultipartFile[] files,
            @RequestParam(value = "propertyId", required = false) Long propertyId,
            @RequestParam(value = "roomTypeId", required = false) Long roomTypeId,
            @RequestParam(value = "roomId", required = false) Long roomId,
            @RequestParam(value = "category", required = false) String category
    ) {
        List<String> imageUrls = new ArrayList<>();
        List<Path> savedFiles = new ArrayList<>();

        String subPath = storageService.resolveEntitySubPath(propertyId, roomTypeId, roomId, category);
        Path targetDir = storageService.getImagesRoot().resolve(subPath).normalize();

        if (!targetDir.startsWith(storageService.getImagesRoot())) {
            return ResponseEntity.badRequest().body(Map.of("error", "Đường dẫn thư mục không hợp lệ"));
        }

        try {
            Files.createDirectories(targetDir);

            for (MultipartFile file : files) {
                if (file.isEmpty()) continue;
                if (file.getSize() > MAX_IMAGE_SIZE) {
                    rollbackSavedFiles(savedFiles);
                    return ResponseEntity.badRequest().body(Map.of("error", "File " + file.getOriginalFilename() + " vượt quá dung lượng tối đa 15MB"));
                }

                String newFilename = generateFormattedFilename(file.getOriginalFilename(), ALLOWED_IMAGE_EXTENSIONS);
                Path targetPath = targetDir.resolve(newFilename).normalize();
                if (!targetPath.startsWith(storageService.getImagesRoot())) {
                    rollbackSavedFiles(savedFiles);
                    return ResponseEntity.badRequest().body(Map.of("error", "Tên file không hợp lệ"));
                }

                Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);
                savedFiles.add(targetPath);

                String publicUrl = "http://localhost:8080/api/v1/media/images/" + subPath + "/" + newFilename;
                imageUrls.add(publicUrl);
                log.info("Uploaded image [{}] -> {}", subPath, publicUrl);
            }
        } catch (IllegalArgumentException e) {
            rollbackSavedFiles(savedFiles);
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        } catch (IOException e) {
            rollbackSavedFiles(savedFiles);
            log.error("Failed to upload image: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Could not store image files: " + e.getMessage()));
        }

        return ResponseEntity.ok(imageUrls);
    }

    /**
     * Tai len video tour phong, tu dong xep vao thu muc:
     * videos/property-{propertyId}/room-type-{roomTypeId}/{filename} (hoac draft/general).
     */
    @PostMapping({"/videos/upload", "/upload"})
    public ResponseEntity<?> uploadVideoFile(
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "propertyId", required = false) Long propertyId,
            @RequestParam(value = "roomTypeId", required = false) Long roomTypeId,
            @RequestParam(value = "roomId", required = false) Long roomId,
            @RequestParam(value = "category", required = false) String category
    ) {
        Path savedVideoPath = null;
        try {
            if (file.isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "Uploaded video file is empty"));
            }
            if (file.getSize() > MAX_VIDEO_SIZE) {
                return ResponseEntity.badRequest().body(Map.of("error", "Video vượt quá dung lượng tối đa cho phép (500MB)"));
            }

            String subPath = storageService.resolveEntitySubPath(propertyId, roomTypeId, roomId, category);
            Path targetDir = storageService.getVideosRoot().resolve(subPath).normalize();
            if (!targetDir.startsWith(storageService.getVideosRoot())) {
                return ResponseEntity.badRequest().body(Map.of("error", "Đường dẫn thư mục không hợp lệ"));
            }
            Files.createDirectories(targetDir);

            String newFilename = generateFormattedFilename(file.getOriginalFilename(), ALLOWED_VIDEO_EXTENSIONS);
            Path targetPath = targetDir.resolve(newFilename).normalize();
            if (!targetPath.startsWith(storageService.getVideosRoot())) {
                return ResponseEntity.badRequest().body(Map.of("error", "Tên file không hợp lệ"));
            }

            savedVideoPath = targetPath;
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

            String publicUrl = "http://localhost:8080/api/v1/media/stream/" + subPath + "/" + newFilename;
            log.info("Uploaded video [{}] -> {}", subPath, publicUrl);

            return ResponseEntity.ok(MediaUploadResponse.builder()
                    .url(publicUrl)
                    .originalFilename(file.getOriginalFilename())
                    .savedFilename(subPath + "/" + newFilename)
                    .mediaType(file.getContentType())
                    .size(file.getSize())
                    .build());

        } catch (IllegalArgumentException e) {
            if (savedVideoPath != null) rollbackSavedFiles(List.of(savedVideoPath));
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        } catch (IOException e) {
            if (savedVideoPath != null) rollbackSavedFiles(List.of(savedVideoPath));
            log.error("Failed to upload video file: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Could not store video file: " + e.getMessage()));
        }
    }

    /**
     * Tai len anh dai dien (Avatar) phan cap theo user-{userId}.
     */
    @PostMapping("/avatars/upload")
    public ResponseEntity<?> uploadAvatar(
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "userId", required = false) Long userId
    ) {
        try {
            if (file == null || file.isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "Vui lòng chọn ảnh đại diện hợp lệ"));
            }
            if (file.getSize() > MAX_AVATAR_SIZE) {
                return ResponseEntity.badRequest().body(Map.of("error", "Ảnh đại diện tối đa 5MB"));
            }

            String subPath = storageService.resolveAvatarSubPath(userId);
            Path targetDir = storageService.getAvatarsRoot().resolve(subPath).normalize();
            if (!targetDir.startsWith(storageService.getAvatarsRoot())) {
                return ResponseEntity.badRequest().body(Map.of("error", "Đường dẫn không hợp lệ"));
            }
            Files.createDirectories(targetDir);

            String newFilename = generateFormattedFilename(file.getOriginalFilename(), ALLOWED_IMAGE_EXTENSIONS);
            Path targetPath = targetDir.resolve(newFilename).normalize();
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

            String publicUrl = "http://localhost:8080/api/v1/media/avatars/" + subPath + "/" + newFilename;
            log.info("Uploaded avatar [{}] -> {}", subPath, publicUrl);

            return ResponseEntity.ok(MediaUploadResponse.builder()
                    .url(publicUrl)
                    .originalFilename(file.getOriginalFilename())
                    .savedFilename(subPath + "/" + newFilename)
                    .mediaType(file.getContentType())
                    .size(file.getSize())
                    .build());
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        } catch (IOException e) {
            log.error("Failed to upload avatar: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Could not store avatar"));
        }
    }

    /**
     * Doc anh phan cap (/media/images/property-1/room-type-6/file.jpg) & tuong thich URL phang cu.
     * Ho tro ETag + Cache-Control immutable + 304 Not Modified.
     */
    @GetMapping({"/images/**", "/thumbnails/**"})
    public ResponseEntity<Resource> getImage(HttpServletRequest request) {
        String relPath = extractSubPath(request, "/images/", "/thumbnails/");
        if (relPath == null || relPath.isBlank()) {
            return ResponseEntity.notFound().build();
        }

        // 1. Tra cuu truc tiep O(1) trong uploads/images/{relPath}
        Path filePath = resolveSafely(storageService.getImagesRoot(), relPath);
        if (filePath == null || !Files.isRegularFile(filePath)) {
            // 2. Fallback tuong thich nguoc cho file cu trong uploads/thumbnails/{relPath}
            filePath = resolveSafely(storageService.getLegacyThumbnailsRoot(), relPath);
        }
        if (filePath == null || !Files.isRegularFile(filePath)) {
            log.warn("Image not found: {}", relPath);
            return ResponseEntity.notFound().build();
        }

        return serveCachedImage(filePath, request);
    }

    /**
     * Doc Avatar nguoi dung (/media/avatars/user-2/file.jpg).
     */
    @GetMapping("/avatars/**")
    public ResponseEntity<Resource> getAvatar(HttpServletRequest request) {
        String relPath = extractSubPath(request, "/avatars/");
        if (relPath == null || relPath.isBlank()) {
            return ResponseEntity.notFound().build();
        }
        Path filePath = resolveSafely(storageService.getAvatarsRoot(), relPath);
        if (filePath == null || !Files.isRegularFile(filePath)) {
            return ResponseEntity.notFound().build();
        }
        return serveCachedImage(filePath, request);
    }

    /**
     * Phat stream video phan cap (/media/stream/property-1/room-type-6/file.mp4) voi HTTP 206 Partial Content.
     * Giam thoi gian bat dau phat tu nhieu giay xuong tuc thi & ho tro tua video muot ma.
     */
    @GetMapping({"/videos/**", "/stream/**"})
    public ResponseEntity<ResourceRegion> streamVideo(
            HttpServletRequest request,
            @RequestHeader HttpHeaders headers
    ) {
        String relPath = extractSubPath(request, "/stream/", "/videos/");
        if (relPath == null || relPath.isBlank()) {
            return ResponseEntity.notFound().build();
        }

        Path filePath = resolveSafely(storageService.getVideosRoot(), relPath);
        if (filePath == null || !Files.isRegularFile(filePath)) {
            log.warn("Video not found: {}", relPath);
            return ResponseEntity.notFound().build();
        }

        try {
            UrlResource video = new UrlResource(filePath.toUri());
            long contentLength = video.contentLength();
            ResourceRegion region = buildResourceRegion(video, contentLength, headers);
            MediaType mediaType = resolveVideoMediaType(filePath);
            String etag = buildWeakEtag(filePath, contentLength);

            return ResponseEntity.status(HttpStatus.PARTIAL_CONTENT)
                    .contentType(mediaType)
                    .cacheControl(CacheControl.maxAge(365, TimeUnit.DAYS).cachePublic().immutable())
                    .eTag(etag)
                    .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                    .body(region);
        } catch (IOException e) {
            log.error("Failed to stream video {}: {}", relPath, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    private ResponseEntity<Resource> serveCachedImage(Path filePath, HttpServletRequest request) {
        try {
            long size = Files.size(filePath);
            long lastModified = Files.getLastModifiedTime(filePath).toMillis();
            String etag = buildWeakEtag(filePath, size);

            String ifNoneMatch = request.getHeader(HttpHeaders.IF_NONE_MATCH);
            if (etag.equals(ifNoneMatch)) {
                return ResponseEntity.status(HttpStatus.NOT_MODIFIED)
                        .cacheControl(CacheControl.maxAge(365, TimeUnit.DAYS).cachePublic().immutable())
                        .eTag(etag)
                        .lastModified(lastModified)
                        .build();
            }

            Resource resource = new UrlResource(filePath.toUri());
            if (!resource.exists() || !resource.isReadable()) {
                return ResponseEntity.notFound().build();
            }

            return ResponseEntity.ok()
                    .contentType(resolveImageMediaType(filePath))
                    .contentLength(size)
                    .cacheControl(CacheControl.maxAge(365, TimeUnit.DAYS).cachePublic().immutable())
                    .eTag(etag)
                    .lastModified(lastModified)
                    .body(resource);
        } catch (MalformedURLException e) {
            return ResponseEntity.notFound().build();
        } catch (IOException e) {
            log.error("Error reading media {}: {}", filePath, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    private ResourceRegion buildResourceRegion(UrlResource video, long contentLength, HttpHeaders headers) {
        List<HttpRange> ranges = headers.getRange();
        if (ranges != null && !ranges.isEmpty()) {
            HttpRange range = ranges.get(0);
            long start = range.getRangeStart(contentLength);
            long end = range.getRangeEnd(contentLength);
            long rangeLength = Math.min(VIDEO_CHUNK_SIZE, end - start + 1);
            return new ResourceRegion(video, start, rangeLength);
        } else {
            long rangeLength = Math.min(VIDEO_CHUNK_SIZE, contentLength);
            return new ResourceRegion(video, 0, rangeLength);
        }
    }

    private String extractSubPath(HttpServletRequest request, String... markers) {
        String uri = request.getRequestURI();
        if (uri == null) return null;
        for (String marker : markers) {
            int idx = uri.indexOf(marker);
            if (idx >= 0) {
                String raw = uri.substring(idx + marker.length());
                String decoded = URLDecoder.decode(raw, StandardCharsets.UTF_8);
                while (decoded.startsWith("/")) {
                    decoded = decoded.substring(1);
                }
                return decoded;
            }
        }
        return null;
    }

    private Path resolveSafely(Path root, String relativePath) {
        if (relativePath == null || relativePath.contains("..")) {
            return null;
        }
        Path resolved = root.resolve(relativePath).normalize();
        if (!resolved.startsWith(root)) {
            log.warn("Blocked path traversal attempt: {}", relativePath);
            return null;
        }
        return resolved;
    }

    private String buildWeakEtag(Path filePath, long size) throws IOException {
        long mtime = Files.getLastModifiedTime(filePath).toMillis();
        return "W/\"" + size + "-" + mtime + "\"";
    }

    private MediaType resolveImageMediaType(Path filePath) {
        String fn = filePath.getFileName().toString().toLowerCase();
        if (fn.endsWith(".png")) return MediaType.IMAGE_PNG;
        if (fn.endsWith(".gif")) return MediaType.IMAGE_GIF;
        if (fn.endsWith(".webp")) return MediaType.parseMediaType("image/webp");
        return MediaType.IMAGE_JPEG;
    }

    private MediaType resolveVideoMediaType(Path filePath) {
        String fn = filePath.getFileName().toString().toLowerCase();
        if (fn.endsWith(".webm")) return MediaType.parseMediaType("video/webm");
        if (fn.endsWith(".ogg") || fn.endsWith(".ogv")) return MediaType.parseMediaType("video/ogg");
        if (fn.endsWith(".mov")) return MediaType.parseMediaType("video/quicktime");
        if (fn.endsWith(".mkv")) return MediaType.parseMediaType("video/x-matroska");
        return MediaTypeFactory.getMediaType(filePath.getFileName().toString())
                .orElse(MediaType.parseMediaType("video/mp4"));
    }

    private void rollbackSavedFiles(List<Path> savedFiles) {
        for (Path path : savedFiles) {
            try {
                Files.deleteIfExists(path);
            } catch (IOException ex) {
                log.warn("Could not delete rolled back file {}: {}", path, ex.getMessage());
            }
        }
    }
}
