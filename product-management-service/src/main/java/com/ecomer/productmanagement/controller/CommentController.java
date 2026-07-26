package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.dto.CommentRequest;
import com.ecomer.productmanagement.dto.CommentResponse;
import com.ecomer.productmanagement.service.CommentService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/videos")
@RequiredArgsConstructor
public class CommentController {

    private final CommentService commentService;

    @GetMapping("/{videoId}/comments")
    public ResponseEntity<List<CommentResponse>> getCommentsByVideoId(@PathVariable Long videoId) {
        return ResponseEntity.ok(commentService.getCommentsByVideoId(videoId));
    }

    @PostMapping("/{videoId}/comments")
    public ResponseEntity<CommentResponse> addComment(
            @PathVariable Long videoId,
            @Valid @RequestBody CommentRequest request,
            Principal principal) {
        String username = principal != null ? principal.getName() : "Guest User";
        CommentResponse response = commentService.addComment(videoId, request, username);
        return new ResponseEntity<>(response, HttpStatus.CREATED);
    }

    @DeleteMapping("/comments/{commentId}")
    public ResponseEntity<Void> deleteComment(@PathVariable Long commentId) {
        commentService.deleteComment(commentId);
        return ResponseEntity.noContent().build();
    }
}
