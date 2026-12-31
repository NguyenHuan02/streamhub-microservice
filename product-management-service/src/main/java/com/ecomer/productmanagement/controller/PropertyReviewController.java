package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.entity.PropertyReview;
import com.ecomer.productmanagement.service.PropertyReviewService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/stay-manager/reviews")
@RequiredArgsConstructor
public class PropertyReviewController {

    private final PropertyReviewService reviewService;

    @GetMapping("/public")
    public ResponseEntity<Map<String, Object>> getPublicReviews(
            @RequestParam(required = false) Long propertyId) {
        return ResponseEntity.ok(reviewService.getPublicReviews(propertyId));
    }

    @GetMapping("/my")
    public ResponseEntity<List<PropertyReview>> getMyReviews(
            @RequestHeader(value = "X-Username", required = false) String username) {
        return ResponseEntity.ok(reviewService.getMyReviews(username));
    }

    @GetMapping("/property/{propertyId}")
    public ResponseEntity<List<PropertyReview>> getPropertyReviewsForHost(@PathVariable Long propertyId) {
        return ResponseEntity.ok(reviewService.getReviewsByProperty(propertyId));
    }

    @PostMapping
    public ResponseEntity<PropertyReview> createReview(
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        return ResponseEntity.ok(reviewService.createReview(body, username));
    }

    @GetMapping("/admin")
    public ResponseEntity<List<PropertyReview>> listAllForAdmin() {
        return ResponseEntity.ok(reviewService.getAllReviewsForAdmin());
    }

    @PutMapping("/{id}/status")
    public ResponseEntity<PropertyReview> updateStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> body) {
        return ResponseEntity.ok(reviewService.updateStatus(id, body.get("status")));
    }

    @PutMapping("/{id}/reply")
    public ResponseEntity<PropertyReview> replyToReview(
            @PathVariable Long id,
            @RequestBody Map<String, String> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        return ResponseEntity.ok(reviewService.replyToReview(id, body.get("hostReply"), username));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, Object>> deleteReview(@PathVariable Long id) {
        reviewService.deleteReview(id);
        return ResponseEntity.ok(Map.of("deleted", true, "id", id));
    }
}
