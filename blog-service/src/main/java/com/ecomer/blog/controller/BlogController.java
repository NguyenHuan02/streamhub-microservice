package com.ecomer.blog.controller;

import com.ecomer.blog.entity.BlogPost;
import com.ecomer.blog.entity.BlogPricingConfig;
import com.ecomer.blog.service.BlogService;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

@RestController
@RequestMapping("/blog")
@RequiredArgsConstructor
public class BlogController {

    private final BlogService blogService;

    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        return ResponseEntity.ok(Map.of("service", "blog-service", "status", "UP", "port", 8090));
    }

    // =========================================================================
    // PUBLIC STOREFRONT ENDPOINTS
    // =========================================================================

    @GetMapping("/public/posts")
    public ResponseEntity<List<BlogPost>> getPublicPosts(
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Boolean featuredOnly,
            @RequestParam(required = false) Integer limit) {
        return ResponseEntity.ok(blogService.listPublicPosts(category, keyword, featuredOnly, limit));
    }

    @GetMapping("/public/posts/{slug}")
    public ResponseEntity<?> getPublicPostBySlug(@PathVariable String slug) {
        try {
            return ResponseEntity.ok(blogService.getPublicPostBySlug(slug));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @GetMapping("/config")
    public ResponseEntity<BlogPricingConfig> getConfig() {
        return ResponseEntity.ok(blogService.getOrCreateConfig());
    }

    // =========================================================================
    // MEDIA UPLOAD & SERVING
    // =========================================================================

    @PostMapping(value = "/media/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadImage(@RequestParam("file") MultipartFile file) {
        try {
            return ResponseEntity.ok(blogService.uploadImage(file));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Không thể tải ảnh lên: " + e.getMessage()));
        }
    }

    @GetMapping("/media/{filename:.+}")
    public ResponseEntity<Resource> serveMedia(@PathVariable String filename) {
        try {
            Path path = blogService.resolveMediaPath(filename);
            if (!Files.exists(path)) {
                return ResponseEntity.notFound().build();
            }
            Resource resource = new UrlResource(path.toUri());
            String contentType = Files.probeContentType(path);
            if (contentType == null) contentType = MediaType.IMAGE_JPEG_VALUE;
            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(contentType))
                    .header(HttpHeaders.CACHE_CONTROL, "public, max-age=86400")
                    .body(resource);
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }

    // =========================================================================
    // ADMIN PORTAL ENDPOINTS (EDITORIAL, MODERATION & DYNAMIC PRICING CONFIG)
    // =========================================================================

    @GetMapping("/admin/posts")
    public ResponseEntity<List<BlogPost>> listAdminPosts(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String authorRole,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String keyword) {
        return ResponseEntity.ok(blogService.listAdminPosts(status, authorRole, category, keyword));
    }

    @GetMapping("/admin/analytics")
    public ResponseEntity<Map<String, Object>> getAdminAnalytics() {
        return ResponseEntity.ok(blogService.getAnalytics());
    }

    @PutMapping("/admin/config")
    public ResponseEntity<?> updateAdminConfig(
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        try {
            return ResponseEntity.ok(blogService.updateConfig(body, username));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/admin/posts")
    public ResponseEntity<?> createAdminPost(
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        try {
            String displayName = body.get("authorName") != null ? String.valueOf(body.get("authorName")) : username;
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(blogService.createAdminPost(body, username != null ? username : "admin", displayName));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/admin/posts/{id}")
    public ResponseEntity<?> updateAdminPost(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        try {
            return ResponseEntity.ok(blogService.updateAdminPost(id, body, username != null ? username : "admin"));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/admin/posts/{id}/approve")
    public ResponseEntity<?> approvePost(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        try {
            return ResponseEntity.ok(blogService.approveAgentPost(id, body, username != null ? username : "admin"));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/admin/posts/{id}/reject")
    public ResponseEntity<?> rejectPost(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String username) {
        try {
            String reason = body != null && body.get("reason") != null ? String.valueOf(body.get("reason")) : null;
            return ResponseEntity.ok(blogService.rejectAgentPost(id, reason, username != null ? username : "admin"));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/admin/posts/{id}/toggle-featured")
    public ResponseEntity<?> toggleFeatured(@PathVariable Long id) {
        try {
            return ResponseEntity.ok(blogService.toggleFeatured(id));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/admin/posts/{id}/toggle-visibility")
    public ResponseEntity<?> toggleVisibility(@PathVariable Long id) {
        try {
            return ResponseEntity.ok(blogService.toggleVisibility(id));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @DeleteMapping("/admin/posts/{id}")
    public ResponseEntity<?> deleteAdminPost(
            @PathVariable Long id,
            @RequestHeader(value = "X-Username", required = false) String username) {
        try {
            blogService.softDeletePost(id, username != null ? username : "admin", true);
            return ResponseEntity.ok(Map.of("deleted", true, "id", id));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    // =========================================================================
    // AGENT PORTAL ENDPOINTS (DRAFT, PAID VIETQR SUBMISSION & MY ARTICLES)
    // =========================================================================

    @GetMapping("/agent/posts/my")
    public ResponseEntity<List<BlogPost>> listAgentPosts(
            @RequestHeader(value = "X-Username", required = false) String headerUsername,
            @RequestParam(required = false) String username) {
        String effectiveUser = (headerUsername != null && !headerUsername.isBlank()) ? headerUsername : username;
        return ResponseEntity.ok(blogService.listAgentPosts(effectiveUser));
    }

    @PostMapping("/agent/posts")
    public ResponseEntity<?> createAgentPost(
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String headerUsername) {
        try {
            String effectiveUser = (headerUsername != null && !headerUsername.isBlank())
                    ? headerUsername
                    : (body.get("authorUsername") != null ? String.valueOf(body.get("authorUsername")) : "");
            if (effectiveUser.isBlank()) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập tài khoản Đối tác"));
            }
            String displayName = body.get("authorName") != null ? String.valueOf(body.get("authorName")) : effectiveUser;
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(blogService.createAgentDraft(body, effectiveUser, displayName));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PutMapping("/agent/posts/{id}")
    public ResponseEntity<?> updateAgentPost(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String headerUsername) {
        try {
            String effectiveUser = (headerUsername != null && !headerUsername.isBlank())
                    ? headerUsername
                    : String.valueOf(body.getOrDefault("authorUsername", ""));
            return ResponseEntity.ok(blogService.updateAgentPost(id, body, effectiveUser));
        } catch (SecurityException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", e.getMessage()));
        } catch (IllegalStateException | IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/agent/posts/{id}/initiate-payment")
    public ResponseEntity<?> initiateAgentPayment(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String headerUsername) {
        try {
            String pkg = body != null && body.get("packageCode") != null ? String.valueOf(body.get("packageCode")) : null;
            String effectiveUser = (headerUsername != null && !headerUsername.isBlank())
                    ? headerUsername
                    : (body != null && body.get("authorUsername") != null ? String.valueOf(body.get("authorUsername")) : "");
            return ResponseEntity.ok(blogService.initiateAgentPayment(id, pkg, effectiveUser));
        } catch (SecurityException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", e.getMessage()));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/agent/posts/{id}/submit-review")
    public ResponseEntity<?> submitAgentReview(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> body,
            @RequestHeader(value = "X-Username", required = false) String headerUsername) {
        try {
            String ref = body != null && body.get("paymentReference") != null ? String.valueOf(body.get("paymentReference")) : null;
            String effectiveUser = (headerUsername != null && !headerUsername.isBlank())
                    ? headerUsername
                    : (body != null && body.get("authorUsername") != null ? String.valueOf(body.get("authorUsername")) : "");
            return ResponseEntity.ok(blogService.submitAgentPaymentForReview(id, ref, effectiveUser));
        } catch (SecurityException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", e.getMessage()));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }

    @DeleteMapping("/agent/posts/{id}")
    public ResponseEntity<?> deleteAgentPost(
            @PathVariable Long id,
            @RequestHeader(value = "X-Username", required = false) String headerUsername,
            @RequestParam(required = false) String username) {
        try {
            String effectiveUser = (headerUsername != null && !headerUsername.isBlank()) ? headerUsername : username;
            blogService.softDeletePost(id, effectiveUser, false);
            return ResponseEntity.ok(Map.of("deleted", true, "id", id));
        } catch (SecurityException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", e.getMessage()));
        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", e.getMessage()));
        }
    }
}
