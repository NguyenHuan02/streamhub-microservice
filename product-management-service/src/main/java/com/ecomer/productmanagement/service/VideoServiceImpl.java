package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.CategoryResponse;
import com.ecomer.productmanagement.dto.VideoRequest;
import com.ecomer.productmanagement.dto.VideoResponse;
import com.ecomer.productmanagement.entity.Category;
import com.ecomer.productmanagement.entity.Video;
import com.ecomer.productmanagement.exception.ResourceNotFoundException;
import com.ecomer.productmanagement.repository.CategoryRepository;
import com.ecomer.productmanagement.repository.CommentRepository;
import com.ecomer.productmanagement.repository.VideoRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.Normalizer;
import java.util.regex.Pattern;

@Service
@RequiredArgsConstructor
@Slf4j
public class VideoServiceImpl implements VideoService {

    private final VideoRepository videoRepository;
    private final CategoryRepository categoryRepository;
    private final CommentRepository commentRepository;
    private final org.springframework.amqp.rabbit.core.RabbitTemplate rabbitTemplate;

    @Value("${app.upload-dir}")
    private String uploadDirStr;

    @Override
    @Transactional
    public VideoResponse createVideo(VideoRequest request) {
        log.info("Creating new video with title: {}", request.getTitle());

        Category category = categoryRepository.findById(request.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found with id: " + request.getCategoryId()));

        String slug = generateSlug(request.getTitle());
        if (videoRepository.existsBySlug(slug)) {
            slug = slug + "-" + System.currentTimeMillis() % 1000;
        }

        String uploaderUser = request.getUploaderUsername() != null && !request.getUploaderUsername().isEmpty() ? 
            request.getUploaderUsername() : "admin";
        String uploaderFull = formatUploaderFullName(uploaderUser, request.getUploaderFullName());

        Video video = Video.builder()
                .title(request.getTitle())
                .slug(slug)
                .description(request.getDescription())
                .thumbnailUrl(request.getThumbnailUrl())
                .videoUrl(request.getVideoUrl())
                .category(category)
                .userId(request.getUserId() != null ? request.getUserId() : 1L)
                .uploaderUsername(uploaderUser)
                .uploaderFullName(uploaderFull)
                .duration(request.getDuration() != null ? request.getDuration() : 0)
                .status(request.getStatus() != null ? request.getStatus() : "PUBLISHED")
                .isActive(request.getIsActive() != null ? request.getIsActive() : true)
                .videoType(request.getVideoType() != null ? request.getVideoType() : "LONG")
                .views(0L)
                .build();

        Video savedVideo = videoRepository.save(video);

        try {
            java.util.Map<String, Object> eventMap = java.util.Map.of(
                "eventType", "VIDEO_UPLOADED",
                "videoId", savedVideo.getId(),
                "title", savedVideo.getTitle(),
                "uploaderUsername", savedVideo.getUploaderUsername(),
                "uploaderFullName", savedVideo.getUploaderFullName(),
                "timestamp", System.currentTimeMillis()
            );
            rabbitTemplate.convertAndSend(com.ecomer.productmanagement.config.RabbitMQConfig.PRODUCT_EXCHANGE, "video.uploaded", eventMap);
        } catch (Exception e) {
            log.warn("Could not publish video.uploaded event: {}", e.getMessage());
        }

        return mapToResponse(savedVideo);
    }

    @Override
    @Transactional
    public VideoResponse likeVideo(Long id, String likerUsername) {
        log.info("User {} liking video id: {}", likerUsername, id);
        Video video = videoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Video not found with id: " + id));

        try {
            java.util.Map<String, Object> eventMap = java.util.Map.of(
                "eventType", "VIDEO_LIKED",
                "videoId", video.getId(),
                "videoTitle", video.getTitle(),
                "likerUsername", likerUsername != null ? likerUsername : "Guest User",
                "uploaderUsername", video.getUploaderUsername() != null ? video.getUploaderUsername() : "admin",
                "timestamp", System.currentTimeMillis()
            );
            rabbitTemplate.convertAndSend(com.ecomer.productmanagement.config.RabbitMQConfig.PRODUCT_EXCHANGE, "video.liked", eventMap);
            log.info("Published VIDEO_LIKED event for video id {} to uploader {}", video.getId(), video.getUploaderUsername());
        } catch (Exception e) {
            log.warn("Could not publish video.liked event: {}", e.getMessage());
        }

        return mapToResponse(video);
    }

    @Override
    @Transactional(readOnly = true)
    public VideoResponse getVideoById(Long id) {
        log.info("Fetching video with id: {}", id);
        Video video = videoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Video not found with id: " + id));
        return mapToResponse(video);
    }

    @Override
    @Transactional(readOnly = true)
    public VideoResponse getVideoBySlug(String slug) {
        log.info("Fetching video with slug: {}", slug);
        Video video = videoRepository.findBySlug(slug)
                .orElseThrow(() -> new ResourceNotFoundException("Video not found with slug: " + slug));
        return mapToResponse(video);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<VideoResponse> getAllVideos(Pageable pageable, Boolean activeOnly, String search) {
        log.info("Fetching videos pageable: {}, activeOnly: {}, search: {}", pageable, activeOnly, search);
        Page<Video> videosPage;

        if (search != null && !search.trim().isEmpty()) {
            if (activeOnly != null && activeOnly) {
                videosPage = videoRepository.findByTitleContainingIgnoreCaseAndIsActiveTrue(search, pageable);
            } else {
                videosPage = videoRepository.findByTitleContainingIgnoreCase(search, pageable);
            }
        } else if (activeOnly != null && activeOnly) {
            videosPage = videoRepository.findByIsActiveTrue(pageable);
        } else {
            videosPage = videoRepository.findAll(pageable);
        }

        return videosPage.map(this::mapToResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<VideoResponse> getVideosByCategory(Long categoryId, Pageable pageable, Boolean activeOnly) {
        log.info("Fetching videos by category id: {}, activeOnly: {}", categoryId, activeOnly);

        if (!categoryRepository.existsById(categoryId)) {
            throw new ResourceNotFoundException("Category not found with id: " + categoryId);
        }

        Page<Video> videosPage;
        if (activeOnly != null && activeOnly) {
            videosPage = videoRepository.findByCategoryIdAndIsActiveTrue(categoryId, pageable);
        } else {
            videosPage = videoRepository.findByCategoryId(categoryId, pageable);
        }

        return videosPage.map(this::mapToResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<VideoResponse> getVideosByUploader(String uploaderUsername, Pageable pageable) {
        log.info("Fetching videos by uploader username: {}", uploaderUsername);
        Page<Video> videosPage = videoRepository.findByUploaderUsernameIgnoreCase(uploaderUsername, pageable);
        return videosPage.map(this::mapToResponse);
    }

    @Override
    @Transactional
    public VideoResponse updateVideo(Long id, VideoRequest request) {
        log.info("Updating video with id: {}", id);
        Video video = videoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Video not found with id: " + id));

        Category category = categoryRepository.findById(request.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found with id: " + request.getCategoryId()));

        // If thumbnail or video URL changed, clean up old file
        if (request.getThumbnailUrl() != null && !request.getThumbnailUrl().equals(video.getThumbnailUrl())) {
            deletePhysicalFile(video.getThumbnailUrl(), "thumbnails");
        }
        if (request.getVideoUrl() != null && !request.getVideoUrl().equals(video.getVideoUrl())) {
            deletePhysicalFile(video.getVideoUrl(), "videos");
        }

        video.setTitle(request.getTitle());
        video.setDescription(request.getDescription());
        video.setThumbnailUrl(request.getThumbnailUrl());
        video.setVideoUrl(request.getVideoUrl());
        video.setCategory(category);
        if (request.getDuration() != null) video.setDuration(request.getDuration());
        if (request.getStatus() != null) video.setStatus(request.getStatus());
        if (request.getIsActive() != null) video.setIsActive(request.getIsActive());
        if (request.getVideoType() != null) video.setVideoType(request.getVideoType());

        String slug = generateSlug(request.getTitle());
        if (!video.getSlug().equals(slug) && videoRepository.existsBySlug(slug)) {
            slug = slug + "-" + System.currentTimeMillis() % 1000;
        }
        video.setSlug(slug);

        Video updatedVideo = videoRepository.save(video);
        return mapToResponse(updatedVideo);
    }

    @Override
    @Transactional
    public void deleteVideo(Long id) {
        log.info("Deleting video with id: {}", id);
        Video video = videoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Video not found with id: " + id));

        // Delete physical thumbnail file
        deletePhysicalFile(video.getThumbnailUrl(), "thumbnails");

        // Delete physical video stream file
        deletePhysicalFile(video.getVideoUrl(), "videos");
        deletePhysicalFile(video.getVideoUrl(), "stream");

        // Delete associated comments from database
        commentRepository.deleteByVideoId(id);

        videoRepository.delete(video);
    }

    private void deletePhysicalFile(String fileUrl, String folderName) {
        if (fileUrl == null || fileUrl.trim().isEmpty()) {
            return;
        }
        try {
            String marker = "/" + folderName + "/";
            int idx = fileUrl.indexOf(marker);
            if (idx != -1) {
                String filename = fileUrl.substring(idx + marker.length());
                String targetSubfolder = folderName.equals("stream") ? "videos" : folderName;
                Path baseDir = Paths.get(uploadDirStr).toAbsolutePath().normalize();
                Path filePath = baseDir.resolve(targetSubfolder).resolve(filename);
                if (Files.exists(filePath)) {
                    Files.delete(filePath);
                    log.info("Deleted physical file from disk: {}", filePath);
                }
            }
        } catch (Exception e) {
            log.error("Failed to delete physical file for URL {}: {}", fileUrl, e.getMessage());
        }
    }

    @Override
    @Transactional
    public VideoResponse incrementViews(Long id) {
        log.info("Incrementing view count for video id: {}", id);
        Video video = videoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Video not found with id: " + id));

        video.setViews(video.getViews() + 1);
        Video updatedVideo = videoRepository.save(video);
        return mapToResponse(updatedVideo);
    }

    private VideoResponse mapToResponse(Video video) {
        CategoryResponse categoryResponse = CategoryResponse.builder()
                .id(video.getCategory().getId())
                .name(video.getCategory().getName())
                .slug(video.getCategory().getSlug())
                .description(video.getCategory().getDescription())
                .createdAt(video.getCategory().getCreatedAt())
                .updatedAt(video.getCategory().getUpdatedAt())
                .build();

        String uploaderUser = video.getUploaderUsername() != null ? video.getUploaderUsername() : "admin";
        String uploaderFull = formatUploaderFullName(uploaderUser, video.getUploaderFullName());

        return VideoResponse.builder()
                .id(video.getId())
                .title(video.getTitle())
                .slug(video.getSlug())
                .description(video.getDescription())
                .thumbnailUrl(video.getThumbnailUrl())
                .videoUrl(video.getVideoUrl())
                .category(categoryResponse)
                .userId(video.getUserId() != null ? video.getUserId() : 1L)
                .uploaderUsername(uploaderUser)
                .uploaderFullName(uploaderFull)
                .duration(video.getDuration())
                .views(video.getViews())
                .status(video.getStatus())
                .isActive(video.getIsActive())
                .videoType(video.getVideoType() != null ? video.getVideoType() : "LONG")
                .createdAt(video.getCreatedAt())
                .updatedAt(video.getUpdatedAt())
                .build();
    }

    private String formatUploaderFullName(String username, String fullName) {
        if (fullName != null && !fullName.trim().isEmpty() && !fullName.equalsIgnoreCase("StreamHub Admin")) {
            return fullName.trim();
        }
        if (username == null || username.trim().isEmpty()) {
            return "Nguyen Agent";
        }
        String u = username.trim();
        if (u.equalsIgnoreCase("admin") || u.equalsIgnoreCase("agent") || u.equalsIgnoreCase("nguyen_agent")) {
            return "Nguyen Agent";
        }
        if (u.contains("_") || u.contains(".")) {
            String[] parts = u.split("[_.]");
            StringBuilder sb = new StringBuilder();
            for (String p : parts) {
                if (!p.isEmpty()) {
                    sb.append(Character.toUpperCase(p.charAt(0))).append(p.substring(1).toLowerCase()).append(" ");
                }
            }
            return sb.toString().trim();
        }
        return Character.toUpperCase(u.charAt(0)) + u.substring(1).toLowerCase();
    }

    private String generateSlug(String input) {
        if (input == null || input.isEmpty()) {
            return "";
        }
        String temp = Normalizer.normalize(input, Normalizer.Form.NFD);
        Pattern pattern = Pattern.compile("\\p{InCombiningDiacriticalMarks}+");
        String normalized = pattern.matcher(temp).replaceAll("")
                .toLowerCase()
                .replaceAll("đ", "d")
                .replaceAll("[^a-z0-9\\s-]", "")
                .replaceAll("\\s+", "-")
                .replaceAll("-+", "-");

        if (normalized.startsWith("-")) {
            normalized = normalized.substring(1);
        }
        if (normalized.endsWith("-")) {
            normalized = normalized.substring(0, normalized.length() - 1);
        }
        return normalized;
    }
}
