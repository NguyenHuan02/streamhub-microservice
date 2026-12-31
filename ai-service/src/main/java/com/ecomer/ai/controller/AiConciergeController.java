package com.ecomer.ai.controller;

import com.ecomer.ai.dto.AiChatRequestDTO;
import com.ecomer.ai.dto.AiChatResponseDTO;
import com.ecomer.ai.dto.AiEngineConfigDTO;
import com.ecomer.ai.service.AiConciergeService;
import com.ecomer.ai.service.AiEngineConfigService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * Dedicated AI Microservice REST Controller (ai-service :8088).
 * Exposes both /stay-manager/ai-concierge/** (backward-compatible with Gateway & RBAC)
 * and /ai/** for clean microservice access.
 */
@RestController
@RequestMapping({"/stay-manager/ai-concierge", "/ai"})
@RequiredArgsConstructor
public class AiConciergeController {

    private final AiConciergeService aiConciergeService;
    private final AiEngineConfigService aiEngineConfigService;

    @PostMapping("/chat")
    public ResponseEntity<AiChatResponseDTO> chat(@RequestBody(required = false) AiChatRequestDTO request) {
        return ResponseEntity.ok(aiConciergeService.chat(request));
    }

    @GetMapping("/status")
    public ResponseEntity<AiEngineConfigDTO.PublicStatus> getPublicStatus() {
        return ResponseEntity.ok(aiEngineConfigService.getPublicStatus());
    }

    @GetMapping("/admin/config")
    public ResponseEntity<AiEngineConfigDTO.StatusResponse> getAdminConfig() {
        return ResponseEntity.ok(aiEngineConfigService.getAdminStatus());
    }

    @PutMapping("/admin/config")
    public ResponseEntity<AiEngineConfigDTO.StatusResponse> updateAdminConfig(
            @RequestBody AiEngineConfigDTO.UpdateRequest body,
            HttpServletRequest request) {
        return ResponseEntity.ok(aiEngineConfigService.updateConfig(body, resolveActor(request)));
    }

    @PostMapping("/admin/test")
    public ResponseEntity<AiEngineConfigDTO.TestResult> testConnection(
            @RequestBody(required = false) AiEngineConfigDTO.TestRequest body) {
        return ResponseEntity.ok(aiEngineConfigService.testConnection(body));
    }

    @PostMapping("/admin/ollama/start")
    public ResponseEntity<?> startOllama(HttpServletRequest request) {
        try {
            return ResponseEntity.ok(aiEngineConfigService.startLocalOllama(resolveActor(request)));
        } catch (IllegalStateException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    @PostMapping("/admin/ollama/stop")
    public ResponseEntity<AiEngineConfigDTO.StatusResponse> stopOllama(HttpServletRequest request) {
        return ResponseEntity.ok(aiEngineConfigService.stopLocalOllama(resolveActor(request)));
    }

    @PostMapping("/admin/gemini/sync-models")
    public ResponseEntity<?> syncGeminiModels(HttpServletRequest request) {
        try {
            return ResponseEntity.ok(aiEngineConfigService.syncGeminiModels(resolveActor(request)));
        } catch (IllegalStateException ex) {
            return ResponseEntity.badRequest().body(Map.of("message", ex.getMessage()));
        }
    }

    private String resolveActor(HttpServletRequest request) {
        String user = request.getHeader("X-User-Name");
        if (StringUtils.hasText(user)) return user.trim();
        user = request.getHeader("X-Username");
        if (StringUtils.hasText(user)) return user.trim();
        return "admin";
    }
}
