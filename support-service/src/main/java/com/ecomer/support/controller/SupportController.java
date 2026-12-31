package com.ecomer.support.controller;

import com.ecomer.support.entity.SupportCannedResponse;
import com.ecomer.support.service.SupportDeskService;
import com.ecomer.support.service.SupportRealtimeService;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.*;

@Slf4j
@RestController
@RequestMapping("/support")
@RequiredArgsConstructor
public class SupportController {

    private final SupportDeskService supportDeskService;
    private final SupportRealtimeService realtimeService;
    private final ObjectMapper objectMapper;

    private record Actor(String username, Long userId, String role, String subRole, boolean isAdmin) {}

    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        return ResponseEntity.ok(Map.of(
                "status", "UP",
                "service", "support-service",
                "port", 8089,
                "features", List.of("AUTO_TRIAGE", "SLA_ENGINE", "SENTIMENT_ANALYSIS", "SMART_REPLY_COPILOT", "REALTIME_SSE", "CSAT")
        ));
    }

    @GetMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter streamEvents(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-cache, no-transform");
        response.setHeader("X-Accel-Buffering", "no");
        response.setHeader("Connection", "keep-alive");
        return realtimeService.registerEmitter();
    }

    @PostMapping("/tickets")
    public ResponseEntity<?> createTicket(@RequestBody Map<String, Object> payload, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập để gửi yêu cầu chăm sóc khách hàng."));
        }
        try {
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(supportDeskService.createTicket(actor.username(), actor.userId(), actor.role(), payload));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @GetMapping("/tickets/my")
    public ResponseEntity<?> listMyTickets(HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        return ResponseEntity.ok(supportDeskService.listMyTickets(actor.username()));
    }

    @GetMapping("/tickets")
    public ResponseEntity<?> listAllTickets(
            @RequestParam(required = false, defaultValue = "ALL") String status,
            @RequestParam(required = false, defaultValue = "ALL") String priority,
            @RequestParam(required = false, defaultValue = "ALL") String category,
            @RequestParam(required = false, defaultValue = "ALL") String ticketType,
            @RequestParam(required = false, defaultValue = "ALL") String refundStatus,
            @RequestParam(required = false, defaultValue = "") String keyword,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Quản trị viên CSKH sàn mới có quyền xem toàn bộ hàng đợi hỗ trợ."));
        }
        return ResponseEntity.ok(supportDeskService.listAdminTickets(status, priority, category, ticketType, refundStatus, keyword));
    }

    @GetMapping("/tickets/{id}")
    public ResponseEntity<?> getTicketDetail(@PathVariable Long id, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            return ResponseEntity.ok(supportDeskService.getTicketDetail(id, actor.username(), actor.isAdmin()));
        } catch (SecurityException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", ex.getMessage()));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/tickets/{id}/messages")
    public ResponseEntity<?> postMessage(
            @PathVariable Long id,
            @RequestBody Map<String, Object> payload,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        String senderName = payload.get("senderName") != null ? String.valueOf(payload.get("senderName")).trim() : "";
        try {
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(supportDeskService.postMessage(id, actor.username(), senderName, actor.isAdmin(), payload));
        } catch (SecurityException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", ex.getMessage()));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/tickets/{id}/typing")
    public ResponseEntity<?> sendTypingIndicator(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> payload,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        boolean typing = payload == null || !Boolean.FALSE.equals(payload.get("typing"));
        String senderName = (payload != null && payload.get("senderName") != null && !String.valueOf(payload.get("senderName")).isBlank())
                ? String.valueOf(payload.get("senderName")).trim()
                : (actor.isAdmin() ? "Chuyên viên CSKH SmartStay" : actor.username());
        realtimeService.broadcastTyping(id, actor.username(), senderName, actor.isAdmin() ? "ADMIN" : "CUSTOMER", typing);
        return ResponseEntity.ok(Map.of("ok", true));
    }

    @PutMapping("/tickets/{id}/assign")
    public ResponseEntity<?> assignTicket(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Object> payload,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới được phân công phiếu hỗ trợ."));
        }
        String targetAdmin = (payload != null && payload.get("assignedAdmin") != null && !String.valueOf(payload.get("assignedAdmin")).isBlank())
                ? String.valueOf(payload.get("assignedAdmin")).trim()
                : actor.username();
        return ResponseEntity.ok(supportDeskService.assignTicket(id, targetAdmin));
    }

    @PutMapping("/tickets/{id}/status")
    public ResponseEntity<?> updateTicketStatus(
            @PathVariable Long id,
            @RequestBody Map<String, Object> payload,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới được cập nhật trạng thái phiếu."));
        }
        return ResponseEntity.ok(supportDeskService.updateTicketMeta(id, actor.username(), payload));
    }

    @PostMapping("/tickets/{id}/rate")
    public ResponseEntity<?> rateTicket(
            @PathVariable Long id,
            @RequestBody Map<String, Object> payload,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập."));
        }
        try {
            return ResponseEntity.ok(supportDeskService.submitCsatRating(id, actor.username(), payload));
        } catch (SecurityException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", ex.getMessage()));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/tickets/{id}/ai-suggest")
    public ResponseEntity<?> suggestReplies(@PathVariable Long id, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới sử dụng được trợ lý gợi ý phản hồi."));
        }
        return ResponseEntity.ok(supportDeskService.suggestSmartReplies(id));
    }

    @PostMapping("/tickets/{id}/refund-decision")
    public ResponseEntity<?> processRefundDecision(
            @PathVariable Long id,
            @RequestBody Map<String, Object> payload,
            HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ nhân viên CSKH / Quản trị viên sàn mới được phê duyệt hoàn tiền và xử lý khiếu nại."));
        }
        try {
            return ResponseEntity.ok(supportDeskService.processRefundDecision(id, actor.username(), payload));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping(value = "/attachments", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadAttachment(@RequestParam("file") MultipartFile file, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (actor.username() == null || actor.username().isBlank()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "Vui lòng đăng nhập để tải ảnh minh chứng."));
        }
        if (file == null || file.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("message", "File đính kèm trống."));
        }
        if (file.getSize() > 5 * 1024 * 1024) {
            return ResponseEntity.badRequest().body(Map.of("message", "Dung lượng ảnh minh chứng tối đa 5MB."));
        }
        String contentType = file.getContentType() != null ? file.getContentType().toLowerCase(Locale.ROOT) : "";
        if (!contentType.startsWith("image/")) {
            return ResponseEntity.badRequest().body(Map.of("message", "Chỉ hỗ trợ tải lên tệp hình ảnh (JPG, PNG, WEBP)."));
        }
        try {
            String ext = contentType.contains("png") ? ".png" : (contentType.contains("webp") ? ".webp" : ".jpg");
            String filename = "evidence_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;
            Path uploadDir = Paths.get("uploads", "support-attachments").toAbsolutePath().normalize();
            Files.createDirectories(uploadDir);
            Path dest = uploadDir.resolve(filename).normalize();
            Files.copy(file.getInputStream(), dest, StandardCopyOption.REPLACE_EXISTING);
            return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
                    "filename", filename,
                    "url", "/api/v1/support/attachments/" + filename
            ));
        } catch (Exception ex) {
            log.error("[SUPPORT] Failed to store attachment: {}", ex.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("message", "Không thể lưu ảnh minh chứng."));
        }
    }

    @GetMapping("/attachments/{filename:.+}")
    public ResponseEntity<Resource> getAttachment(@PathVariable String filename) {
        try {
            String safeName = Paths.get(filename).getFileName().toString();
            Path uploadDir = Paths.get("uploads", "support-attachments").toAbsolutePath().normalize();
            Path filePath = uploadDir.resolve(safeName).normalize();
            if (!filePath.startsWith(uploadDir) || !Files.exists(filePath)) {
                return ResponseEntity.notFound().build();
            }
            Resource resource = new UrlResource(filePath.toUri());
            String mime = Files.probeContentType(filePath);
            if (mime == null || mime.isBlank()) mime = MediaType.IMAGE_JPEG_VALUE;
            return ResponseEntity.ok()
                    .header(HttpHeaders.CACHE_CONTROL, "public, max-age=86400")
                    .contentType(MediaType.parseMediaType(mime))
                    .body(resource);
        } catch (Exception ex) {
            return ResponseEntity.notFound().build();
        }
    }

    @DeleteMapping("/tickets/{id}")
    public ResponseEntity<?> deleteTicket(@PathVariable Long id, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới được xóa mềm phiếu hỗ trợ."));
        }
        supportDeskService.softDeleteTicket(id);
        return ResponseEntity.ok(Map.of("message", "Đã lưu trữ / ẩn phiếu hỗ trợ (valid_flag = 2)."));
    }

    @GetMapping("/analytics")
    public ResponseEntity<?> getAnalytics(HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới xem được thống kê CSKH."));
        }
        return ResponseEntity.ok(supportDeskService.getAnalytics());
    }

    @GetMapping("/macros")
    public ResponseEntity<List<SupportCannedResponse>> listMacros() {
        return ResponseEntity.ok(supportDeskService.listMacros());
    }

    @PostMapping("/macros")
    public ResponseEntity<?> createMacro(@RequestBody Map<String, Object> payload, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới được tạo mẫu phản hồi nhanh."));
        }
        try {
            return ResponseEntity.status(HttpStatus.CREATED).body(supportDeskService.createMacro(payload));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @DeleteMapping("/macros/{id}")
    public ResponseEntity<?> deleteMacro(@PathVariable Long id, HttpServletRequest request) {
        Actor actor = resolveActor(request);
        if (!actor.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("message", "Chỉ Admin CSKH mới được xóa mẫu phản hồi nhanh."));
        }
        supportDeskService.deleteMacro(id);
        return ResponseEntity.ok(Map.of("message", "Đã ẩn mẫu phản hồi nhanh (valid_flag = 2)."));
    }

    /**
     * Resolves authenticated actor from API Gateway injected headers (X-Username, X-User-Id, X-User-Roles, X-User-Sub-Role)
     * with clean JWT payload fallback for direct calls.
     */
    @SuppressWarnings("unchecked")
    private Actor resolveActor(HttpServletRequest req) {
        String username = firstNonBlank(req.getHeader("X-Username"), req.getHeader("X-Auth-Username"));
        String userIdStr = firstNonBlank(req.getHeader("X-User-Id"), req.getHeader("X-Auth-User-Id"));
        String rolesHeader = firstNonBlank(req.getHeader("X-User-Roles"), req.getHeader("X-Auth-Roles"));
        String subRole = firstNonBlank(req.getHeader("X-User-Sub-Role"), req.getHeader("X-Auth-Sub-Role"));

        Long userId = parseLong(userIdStr);

        if ((username == null || username.isBlank()) || (rolesHeader == null || rolesHeader.isBlank())) {
            String auth = req.getHeader("Authorization");
            if (auth != null && auth.startsWith("Bearer ")) {
                try {
                    String[] parts = auth.substring(7).split("\\.");
                    if (parts.length == 3) {
                        byte[] decoded = Base64.getUrlDecoder().decode(parts[1]);
                        Map<String, Object> claims = objectMapper.readValue(new String(decoded, StandardCharsets.UTF_8), Map.class);
                        if (username == null || username.isBlank()) {
                            username = firstNonBlank(str(claims.get("sub")), str(claims.get("username")));
                        }
                        if (userId == null && claims.get("userId") != null) {
                            userId = parseLong(String.valueOf(claims.get("userId")));
                        }
                        if (subRole == null || subRole.isBlank()) {
                            subRole = str(claims.get("subRole"));
                        }
                        if (rolesHeader == null || rolesHeader.isBlank()) {
                            Object r = claims.get("roles") != null ? claims.get("roles") : claims.get("role");
                            rolesHeader = r != null ? String.valueOf(r) : "";
                        }
                    }
                } catch (Exception ignored) {}
            }
        }

        String rolesUpper = (rolesHeader != null ? rolesHeader : "").toUpperCase(Locale.ROOT);
        String subUpper = (subRole != null ? subRole : "").toUpperCase(Locale.ROOT);
        boolean isAdmin = rolesUpper.contains("ADMIN")
                || subUpper.equals("SUPER_ADMIN")
                || subUpper.equals("SUPPORT_ADMIN")
                || (subUpper.endsWith("_ADMIN") && !subUpper.startsWith("AGENT_"))
                || "admin".equalsIgnoreCase(username);
        String primaryRole = isAdmin ? "ADMIN" : (rolesUpper.contains("MODERATOR") || rolesUpper.contains("AGENT") ? "AGENT" : "USER");
        return new Actor(username, userId, primaryRole, subRole, isAdmin);
    }

    private String firstNonBlank(String a, String b) {
        if (a != null && !a.isBlank()) return a.trim();
        if (b != null && !b.isBlank()) return b.trim();
        return "";
    }

    private Long parseLong(String s) {
        if (s == null || s.isBlank()) return null;
        try { return Long.parseLong(s.trim()); } catch (Exception e) { return null; }
    }

    private String str(Object o) {
        return o != null ? String.valueOf(o).trim() : "";
    }
}
