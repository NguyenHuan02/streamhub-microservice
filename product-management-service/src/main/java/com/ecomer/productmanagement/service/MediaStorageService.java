package com.ecomer.productmanagement.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Quan ly cau truc thu muc media phan cap theo Co so (property-{id}) -> Hang phong (room-type-{id}) / Phong / Avatar.
 * Ho tro tu dong di chuyen file nhap (draft) sang dung thu muc room-type-{id} ngay sau khi tao hang phong moi.
 */
@Service
@Slf4j
public class MediaStorageService {

    private final Path baseDir;
    private final Path imagesRoot;
    private final Path legacyThumbnailsRoot;
    private final Path videosRoot;
    private final Path avatarsRoot;

    // Khop URL dang /api/v1/media/(images|stream|videos)/property-{propId}/draft/{filename}
    private static final Pattern DRAFT_MEDIA_URL_PATTERN = Pattern.compile(
            "(/api/v1/media/(images|stream|videos)/property-(\\d+)/draft/)([A-Za-z0-9._-]+)"
    );

    public MediaStorageService(@Value("${app.upload-dir}") String uploadDirStr) {
        this.baseDir = Paths.get(uploadDirStr).toAbsolutePath().normalize();
        this.imagesRoot = this.baseDir.resolve("images");
        this.legacyThumbnailsRoot = this.baseDir.resolve("thumbnails");
        this.videosRoot = this.baseDir.resolve("videos");
        this.avatarsRoot = this.baseDir.resolve("avatars");

        try {
            Files.createDirectories(this.imagesRoot);
            Files.createDirectories(this.videosRoot);
            Files.createDirectories(this.avatarsRoot);
            log.info("[MEDIA-STORAGE] Initialized hierarchical media roots under {}", this.baseDir);
        } catch (IOException e) {
            log.error("[MEDIA-STORAGE] Failed to create media directories: {}", e.getMessage());
        }
    }

    public Path getImagesRoot() { return imagesRoot; }
    public Path getLegacyThumbnailsRoot() { return legacyThumbnailsRoot; }
    public Path getVideosRoot() { return videosRoot; }
    public Path getAvatarsRoot() { return avatarsRoot; }

    /**
     * Tinh duong dan tuong doi phan cap cho anh/video:
     * - Co propertyId + roomTypeId -> property-{propertyId}/room-type-{roomTypeId}
     * - Co propertyId + roomId     -> property-{propertyId}/room-{roomId}
     * - Co propertyId + draft=true -> property-{propertyId}/draft
     * - Chi co propertyId          -> property-{propertyId}/general
     * - Khong co propertyId        -> general
     */
    public String resolveEntitySubPath(Long propertyId, Long roomTypeId, Long roomId, String category) {
        if (propertyId != null && propertyId > 0) {
            String propSeg = "property-" + propertyId;
            if (roomTypeId != null && roomTypeId > 0) {
                return propSeg + "/room-type-" + roomTypeId;
            }
            if (roomId != null && roomId > 0) {
                return propSeg + "/room-" + roomId;
            }
            if (category != null && !category.isBlank()) {
                String safeCat = category.trim().toLowerCase().replaceAll("[^a-z0-9_-]", "");
                if (!safeCat.isEmpty()) {
                    return propSeg + "/" + safeCat;
                }
            }
            return propSeg + "/general";
        }
        if (category != null && !category.isBlank()) {
            String[] rawSegments = category.trim().toLowerCase().split("/");
            StringBuilder cleanPath = new StringBuilder();
            for (String seg : rawSegments) {
                String safe = seg.trim().replaceAll("[^a-z0-9_-]", "");
                if (!safe.isEmpty()) {
                    if (cleanPath.length() > 0) cleanPath.append("/");
                    cleanPath.append(safe);
                }
            }
            if (cleanPath.length() > 0) {
                return cleanPath.toString();
            }
        }
        return "general";
    }

    public String resolveAvatarSubPath(Long userId) {
        if (userId != null && userId > 0) {
            return "user-" + userId;
        }
        return "general";
    }

    /**
     * Di chuyen moi file dang nam trong /property-{id}/draft/ sang /property-{id}/room-type-{roomTypeId}/
     * va tra ve chuoi URL (hoac JSON gallery) da duoc cap nhat.
     */
    public String promoteDraftUrlsForRoomType(Long propertyId, Long roomTypeId, String rawValue) {
        if (rawValue == null || rawValue.isBlank() || propertyId == null || roomTypeId == null) {
            return rawValue;
        }
        if (!rawValue.contains("/draft/")) {
            return rawValue;
        }

        Matcher matcher = DRAFT_MEDIA_URL_PATTERN.matcher(rawValue);
        StringBuffer sb = new StringBuffer();
        boolean changed = false;

        while (matcher.find()) {
            String segmentType = matcher.group(2); // images | stream | videos
            String matchedPropId = matcher.group(3);
            String filename = matcher.group(4);

            Path root = "images".equals(segmentType) ? imagesRoot : videosRoot;
            Path source = root.resolve("property-" + matchedPropId).resolve("draft").resolve(filename).normalize();
            Path destDir = root.resolve("property-" + propertyId).resolve("room-type-" + roomTypeId).normalize();
            Path dest = destDir.resolve(filename).normalize();

            if (source.startsWith(root) && dest.startsWith(root)) {
                try {
                    Files.createDirectories(destDir);
                    if (Files.exists(source)) {
                        Files.move(source, dest, StandardCopyOption.REPLACE_EXISTING);
                        log.info("[MEDIA-STORAGE] Promoted draft media {} -> {}", source, dest);
                        cleanupDirIfEmpty(source.getParent());
                    }
                    String replacement = "/api/v1/media/" + segmentType + "/property-" + propertyId + "/room-type-" + roomTypeId + "/" + filename;
                    matcher.appendReplacement(sb, Matcher.quoteReplacement(replacement));
                    changed = true;
                } catch (IOException e) {
                    log.warn("[MEDIA-STORAGE] Could not promote draft file {}: {}", source, e.getMessage());
                    matcher.appendReplacement(sb, Matcher.quoteReplacement(matcher.group(0)));
                }
            } else {
                matcher.appendReplacement(sb, Matcher.quoteReplacement(matcher.group(0)));
            }
        }
        matcher.appendTail(sb);
        return changed ? sb.toString() : rawValue;
    }

    private void cleanupDirIfEmpty(Path dir) {
        if (dir == null || !Files.isDirectory(dir)) return;
        try (var stream = Files.list(dir)) {
            if (stream.findAny().isEmpty()) {
                Files.deleteIfExists(dir);
            }
        } catch (IOException ignored) {
        }
    }
}
