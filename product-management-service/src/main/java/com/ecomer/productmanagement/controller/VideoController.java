package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.dto.VideoRequest;
import com.ecomer.productmanagement.dto.VideoResponse;
import com.ecomer.productmanagement.service.VideoService;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.net.MalformedURLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

@RestController
@RequestMapping("/videos")
@Slf4j
public class VideoController {

    private final VideoService videoService;
    private final Path thumbnailDir;
    private final Path videoDir;
    private final AtomicInteger fileCounter = new AtomicInteger(1);

    public VideoController(VideoService videoService,
                           @org.springframework.beans.factory.annotation.Value("${app.upload-dir}") String uploadDirStr) {
        this.videoService = videoService;
        Path baseDir = Paths.get(uploadDirStr).toAbsolutePath().normalize();
        this.thumbnailDir = baseDir.resolve("thumbnails");
        this.videoDir = baseDir.resolve("videos");

        try {
            Files.createDirectories(this.thumbnailDir);
            Files.createDirectories(this.videoDir);
            log.info("Thumbnails directory initialized at: {}", this.thumbnailDir);
            log.info("Videos directory initialized at: {}", this.videoDir);
        } catch (IOException e) {
            log.error("Could not create upload directories: {}", e.getMessage());
        }
    }

    private String generateFormattedFilename(String originalFilename) {
        String dateStr = LocalDate.now().format(DateTimeFormatter.ofPattern("MMddyyyy"));
        int count = fileCounter.getAndIncrement();
        String extension = "";
        if (originalFilename != null && originalFilename.contains(".")) {
            extension = originalFilename.substring(originalFilename.lastIndexOf("."));
        }
        String uuidShort = UUID.randomUUID().toString().substring(0, 8);
        return dateStr + "_" + count + "_" + uuidShort + extension;
    }

    @PostMapping("/thumbnails/upload")
    public ResponseEntity<List<String>> uploadThumbnails(@RequestParam("files") MultipartFile[] files) {
        List<String> imageUrls = new ArrayList<>();
        try {
            if (!Files.exists(thumbnailDir)) {
                Files.createDirectories(thumbnailDir);
            }

            for (MultipartFile file : files) {
                if (file.isEmpty()) {
                    continue;
                }
                String newFilename = generateFormattedFilename(file.getOriginalFilename());
                Path targetPath = thumbnailDir.resolve(newFilename);
                Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

                String publicUrl = "http://localhost:8080/api/v1/videos/thumbnails/" + newFilename;
                imageUrls.add(publicUrl);
                log.info("Uploaded thumbnail: {} -> {}", file.getOriginalFilename(), publicUrl);
            }
        } catch (IOException e) {
            log.error("Failed to upload thumbnail: {}", e.getMessage(), e);
            throw new RuntimeException("Could not store thumbnail files: " + e.getMessage(), e);
        }
        return ResponseEntity.ok(imageUrls);
    }

    @PostMapping("/upload")
    public ResponseEntity<String> uploadVideoFile(@RequestParam("file") MultipartFile file) {
        try {
            if (!Files.exists(videoDir)) {
                Files.createDirectories(videoDir);
            }

            if (file.isEmpty()) {
                return ResponseEntity.badRequest().body("Uploaded video file is empty");
            }

            String newFilename = generateFormattedFilename(file.getOriginalFilename());
            Path targetPath = videoDir.resolve(newFilename);
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

            String publicUrl = "http://localhost:8080/api/v1/videos/stream/" + newFilename;
            log.info("Uploaded video file: {} -> {}", file.getOriginalFilename(), publicUrl);
            return ResponseEntity.ok(publicUrl);
        } catch (IOException e) {
            log.error("Failed to upload video file: {}", e.getMessage(), e);
            throw new RuntimeException("Could not store video file: " + e.getMessage(), e);
        }
    }

    @GetMapping("/stream/{filename:.+}")
    public ResponseEntity<Resource> streamVideo(@PathVariable String filename) {
        try {
            Path filePath = videoDir.resolve(filename).normalize();
            Resource resource = new UrlResource(filePath.toUri());

            if (resource.exists() && resource.isReadable()) {
                String mediaType = "video/mp4";
                String fnLower = filename.toLowerCase();
                if (fnLower.endsWith(".webm")) {
                    mediaType = "video/webm";
                } else if (fnLower.endsWith(".ogg") || fnLower.endsWith(".ogv")) {
                    mediaType = "video/ogg";
                } else if (fnLower.endsWith(".mov")) {
                    mediaType = "video/quicktime";
                } else if (fnLower.endsWith(".mkv")) {
                    mediaType = "video/x-matroska";
                }

                return ResponseEntity.ok()
                        .contentType(MediaType.parseMediaType(mediaType))
                        .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                        .body(resource);
            } else {
                log.warn("Video file not found or readable in videos dir: {}", filename);
                return ResponseEntity.notFound().build();
            }
        } catch (MalformedURLException e) {
            log.error("Malformed URL for video: {}", filename, e);
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/thumbnails/{filename:.+}")
    public ResponseEntity<Resource> getThumbnail(@PathVariable String filename) {
        try {
            Path filePath = thumbnailDir.resolve(filename).normalize();
            Resource resource = new UrlResource(filePath.toUri());

            if (resource.exists() && resource.isReadable()) {
                String contentType = "image/jpeg";
                String fnLower = filename.toLowerCase();
                if (fnLower.endsWith(".png")) {
                    contentType = "image/png";
                } else if (fnLower.endsWith(".gif")) {
                    contentType = "image/gif";
                } else if (fnLower.endsWith(".webp")) {
                    contentType = "image/webp";
                } else if (fnLower.endsWith(".svg")) {
                    contentType = "image/svg+xml";
                }

                return ResponseEntity.ok()
                        .header(HttpHeaders.CONTENT_TYPE, contentType)
                        .body(resource);
            } else {
                log.warn("Thumbnail not found or readable in thumbnails dir: {}", filename);
                return ResponseEntity.notFound().build();
            }
        } catch (MalformedURLException e) {
            log.error("Malformed URL for thumbnail: {}", filename, e);
            return ResponseEntity.notFound().build();
        }
    }

    @PostMapping
    public ResponseEntity<VideoResponse> createVideo(@Valid @RequestBody VideoRequest request, java.security.Principal principal) {
        if (principal != null && (request.getUploaderUsername() == null || request.getUploaderUsername().isEmpty())) {
            request.setUploaderUsername(principal.getName());
        }
        VideoResponse response = videoService.createVideo(request);
        return new ResponseEntity<>(response, HttpStatus.CREATED);
    }

    @GetMapping("/{id}")
    public ResponseEntity<VideoResponse> getVideoById(@PathVariable Long id) {
        return ResponseEntity.ok(videoService.getVideoById(id));
    }

    @GetMapping("/slug/{slug}")
    public ResponseEntity<VideoResponse> getVideoBySlug(@PathVariable String slug) {
        return ResponseEntity.ok(videoService.getVideoBySlug(slug));
    }

    @GetMapping
    public ResponseEntity<Page<VideoResponse>> getAllVideos(
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "10") int size,
            @RequestParam(value = "sortBy", defaultValue = "id") String sortBy,
            @RequestParam(value = "sortDir", defaultValue = "asc") String sortDir,
            @RequestParam(value = "activeOnly", defaultValue = "false") boolean activeOnly,
            @RequestParam(value = "search", required = false) String search) {

        Sort sort = sortDir.equalsIgnoreCase(Sort.Direction.DESC.name())
                ? Sort.by(sortBy).descending()
                : Sort.by(sortBy).ascending();

        Pageable pageable = PageRequest.of(page, size, sort);
        return ResponseEntity.ok(videoService.getAllVideos(pageable, activeOnly, search));
    }

    @GetMapping("/category/{categoryId}")
    public ResponseEntity<Page<VideoResponse>> getVideosByCategory(
            @PathVariable Long categoryId,
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "10") int size,
            @RequestParam(value = "sortBy", defaultValue = "id") String sortBy,
            @RequestParam(value = "sortDir", defaultValue = "asc") String sortDir,
            @RequestParam(value = "activeOnly", defaultValue = "false") boolean activeOnly) {

        Sort sort = sortDir.equalsIgnoreCase(Sort.Direction.DESC.name())
                ? Sort.by(sortBy).descending()
                : Sort.by(sortBy).ascending();

        Pageable pageable = PageRequest.of(page, size, sort);
        return ResponseEntity.ok(videoService.getVideosByCategory(categoryId, pageable, activeOnly));
    }

    @GetMapping("/uploader/{username}")
    public ResponseEntity<Page<VideoResponse>> getVideosByUploader(
            @PathVariable String username,
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "20") int size,
            @RequestParam(value = "sortBy", defaultValue = "id") String sortBy,
            @RequestParam(value = "sortDir", defaultValue = "desc") String sortDir) {

        try {
            Sort sort = sortDir.equalsIgnoreCase(Sort.Direction.DESC.name())
                    ? Sort.by(sortBy).descending()
                    : Sort.by(sortBy).ascending();

            Pageable pageable = PageRequest.of(page, size, sort);
            return ResponseEntity.ok(videoService.getVideosByUploader(username, pageable));
        } catch (Exception e) {
            log.error("Error fetching videos for uploader {}: {}", username, e.getMessage(), e);
            return ResponseEntity.ok(Page.empty());
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<VideoResponse> updateVideo(
            @PathVariable Long id,
            @Valid @RequestBody VideoRequest request) {
        return ResponseEntity.ok(videoService.updateVideo(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteVideo(@PathVariable Long id) {
        videoService.deleteVideo(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/views")
    public ResponseEntity<VideoResponse> incrementViews(@PathVariable Long id) {
        return ResponseEntity.ok(videoService.incrementViews(id));
    }

    @PostMapping("/{id}/like")
    public ResponseEntity<VideoResponse> likeVideo(
            @PathVariable Long id,
            @RequestParam(value = "likerUsername", required = false) String likerUsernameParam,
            java.security.Principal principal) {
        String username = (principal != null && principal.getName() != null) ? principal.getName() : likerUsernameParam;
        if (username == null || username.trim().isEmpty()) {
            username = "user_guest";
        }
        return ResponseEntity.ok(videoService.likeVideo(id, username));
    }
}
