package com.ecomer.ai.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Platform-wide AI Engine configuration persisted in stay_ai database.
 * Managed exclusively by Platform Admin / Super Admin.
 */
@Entity
@Table(name = "ai_engine_configs")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiEngineConfig {

    public static final Long SINGLETON_ID = 1L;
    public static final String PROVIDER_OLLAMA = "OLLAMA";
    public static final String PROVIDER_GEMINI = "GEMINI";

    @Id
    private Long id;

    @Builder.Default
    @Column(name = "ai_enabled", nullable = false)
    private Boolean aiEnabled = true;

    @Builder.Default
    @Column(name = "active_provider", nullable = false, length = 32)
    private String activeProvider = PROVIDER_GEMINI;

    @Builder.Default
    @Column(name = "ollama_url", nullable = false, length = 255)
    private String ollamaUrl = "http://127.0.0.1:11434";

    @Builder.Default
    @Column(name = "ollama_model", nullable = false, length = 100)
    private String ollamaModel = "qwen3:8b";

    @Builder.Default
    @Column(name = "ollama_keep_alive", nullable = false, length = 24)
    private String ollamaKeepAlive = "5m";

    @Column(name = "gemini_api_key", length = 512)
    private String geminiApiKey;

    @Builder.Default
    @Column(name = "gemini_model", nullable = false, length = 100)
    private String geminiModel = "gemini-3.5-flash-lite";

    @Builder.Default
    @Column(name = "temperature", nullable = false)
    private Double temperature = 0.65;

    @Builder.Default
    @Column(name = "max_tokens", nullable = false)
    private Integer maxTokens = 420;

    @Builder.Default
    @Column(name = "fallback_enabled", nullable = false)
    private Boolean fallbackEnabled = true;

    @Column(name = "updated_by", length = 100)
    private String updatedBy;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
