package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.dto.CommentRequest;
import com.ecomer.productmanagement.dto.CommentResponse;

import java.util.List;

public interface CommentService {
    List<CommentResponse> getCommentsByVideoId(Long videoId);
    CommentResponse addComment(Long videoId, CommentRequest request, String username);
    void deleteComment(Long commentId);
}
