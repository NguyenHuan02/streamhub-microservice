package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.CommentRequest;
import com.ecomer.productmanagement.dto.CommentResponse;
import com.ecomer.productmanagement.entity.Comment;
import com.ecomer.productmanagement.entity.Video;
import com.ecomer.productmanagement.exception.ResourceNotFoundException;
import com.ecomer.productmanagement.repository.CommentRepository;
import com.ecomer.productmanagement.repository.VideoRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class CommentServiceImpl implements CommentService {

    private final CommentRepository commentRepository;
    private final VideoRepository videoRepository;
    private final RabbitTemplate rabbitTemplate;

    @Override
    @Transactional(readOnly = true)
    public List<CommentResponse> getCommentsByVideoId(Long videoId) {
        log.info("Fetching comments for video id: {}", videoId);
        List<Comment> topLevelComments = commentRepository.findByVideoIdAndParentIdIsNullOrderByCreatedAtDesc(videoId);
        return topLevelComments.stream()
                .map(this::mapToResponseWithReplies)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public CommentResponse addComment(Long videoId, CommentRequest request, String username) {
        log.info("Adding comment to video id: {} by user: {}", videoId, username);

        if (!videoRepository.existsById(videoId)) {
            throw new ResourceNotFoundException("Video not found with id: " + videoId);
        }

        Comment comment = Comment.builder()
                .videoId(videoId)
                .userId(request.getUserId())
                .username(username != null ? username : "User")
                .userFullName(request.getUserFullName() != null ? request.getUserFullName() : (username != null ? username : "User"))
                .content(request.getContent())
                .parentId(request.getParentId())
                .build();

        Comment saved = commentRepository.save(comment);

        // Publish RabbitMQ Notification Events
        try {
            Video video = videoRepository.findById(videoId).orElse(null);
            String uploaderUser = (video != null && video.getUploaderUsername() != null) ? video.getUploaderUsername() : "agent";
            String videoTitle = video != null ? video.getTitle() : "Video";

            if (request.getParentId() != null) {
                // REPLY TO COMMENT EVENT
                Comment parentComment = commentRepository.findById(request.getParentId()).orElse(null);
                String parentCommenter = parentComment != null ? parentComment.getUsername() : uploaderUser;

                java.util.Map<String, Object> replyEvent = java.util.Map.of(
                    "eventType", "COMMENT_REPLIED",
                    "replyerUsername", saved.getUsername(),
                    "parentCommenterUsername", parentCommenter,
                    "content", saved.getContent(),
                    "videoId", videoId,
                    "timestamp", System.currentTimeMillis()
                );
                rabbitTemplate.convertAndSend(com.ecomer.productmanagement.config.RabbitMQConfig.PRODUCT_EXCHANGE, "comment.replied", replyEvent);
                log.info("Published COMMENT_REPLIED event for parent commenter {}", parentCommenter);
            } else {
                // NEW COMMENT ON VIDEO EVENT
                java.util.Map<String, Object> commentEvent = java.util.Map.of(
                    "eventType", "VIDEO_COMMENTED",
                    "commenterUsername", saved.getUsername(),
                    "uploaderUsername", uploaderUser,
                    "videoTitle", videoTitle,
                    "content", saved.getContent(),
                    "videoId", videoId,
                    "timestamp", System.currentTimeMillis()
                );
                rabbitTemplate.convertAndSend(com.ecomer.productmanagement.config.RabbitMQConfig.PRODUCT_EXCHANGE, "video.commented", commentEvent);
                log.info("Published VIDEO_COMMENTED event for uploader {}", uploaderUser);
            }
        } catch (Exception e) {
            log.warn("Could not publish comment event: {}", e.getMessage());
        }

        return mapToResponse(saved);
    }

    @Override
    @Transactional
    public void deleteComment(Long commentId) {
        log.info("Deleting comment with id: {}", commentId);
        Comment comment = commentRepository.findById(commentId)
                .orElseThrow(() -> new ResourceNotFoundException("Comment not found with id: " + commentId));

        List<Comment> replies = commentRepository.findByParentIdOrderByCreatedAtAsc(commentId);
        if (replies != null && !replies.isEmpty()) {
            comment.setContent("[Bình luận này đã bị xóa]");
            commentRepository.save(comment);
            log.info("Soft-deleted parent comment id: {} because it has {} replies", commentId, replies.size());
        } else {
            commentRepository.delete(comment);
            log.info("Hard-deleted comment id: {}", commentId);
        }
    }

    private CommentResponse mapToResponseWithReplies(Comment comment) {
        CommentResponse response = mapToResponse(comment);
        List<Comment> replies = commentRepository.findByParentIdOrderByCreatedAtAsc(comment.getId());
        response.setReplies(replies.stream().map(this::mapToResponseWithReplies).collect(Collectors.toList()));
        return response;
    }

    private CommentResponse mapToResponse(Comment comment) {
        return CommentResponse.builder()
                .id(comment.getId())
                .videoId(comment.getVideoId())
                .userId(comment.getUserId())
                .username(comment.getUsername())
                .userFullName(comment.getUserFullName())
                .content(comment.getContent())
                .parentId(comment.getParentId())
                .createdAt(comment.getCreatedAt())
                .replies(new ArrayList<>())
                .build();
    }
}
