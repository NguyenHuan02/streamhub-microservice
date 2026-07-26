package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.VideoRequest;
import com.ecomer.productmanagement.dto.VideoResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface VideoService {
    VideoResponse createVideo(VideoRequest request);
    VideoResponse getVideoById(Long id);
    VideoResponse getVideoBySlug(String slug);
    Page<VideoResponse> getAllVideos(Pageable pageable, Boolean activeOnly, String search);
    Page<VideoResponse> getVideosByCategory(Long categoryId, Pageable pageable, Boolean activeOnly);
    Page<VideoResponse> getVideosByUploader(String uploaderUsername, Pageable pageable);
    VideoResponse updateVideo(Long id, VideoRequest request);
    void deleteVideo(Long id);
    VideoResponse incrementViews(Long id);
    VideoResponse likeVideo(Long id, String likerUsername);
}
