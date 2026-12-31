package com.ecomer.ai.service;

import com.ecomer.ai.dto.AiEngineConfigDTO;
import com.ecomer.ai.entity.AiEngineConfig;
import com.ecomer.ai.repository.AiEngineConfigRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.io.File;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
public class AiEngineConfigService {

    private final AiEngineConfigRepository repository;

    @Value("${app.ai.gemini-api-key:}")
    private String envGeminiApiKey;

    @Value("${app.ai.gemini-model:gemini-3.5-flash-lite}")
    private String defaultGeminiModel;

    @Value("${app.ai.ollama-url:http://127.0.0.1:11434}")
    private String defaultOllamaUrl;

    @Value("${app.ai.ollama-model:qwen3:8b}")
    private String defaultOllamaModel;

    private final RestTemplate probeRestTemplate = createRestTemplate(900, 1500);
    private final RestTemplate testRestTemplate = createRestTemplate(3000, 35000);

    private static RestTemplate createRestTemplate(int connectMs, int readMs) {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(connectMs);
        factory.setReadTimeout(readMs);
        return new RestTemplate(factory);
    }

    @Transactional
    public AiEngineConfig getOrInitConfig() {
        return repository.findById(AiEngineConfig.SINGLETON_ID).orElseGet(() -> {
            boolean hasEnvGemini = envGeminiApiKey != null && !envGeminiApiKey.isBlank();
            AiEngineConfig initial = AiEngineConfig.builder()
                    .id(AiEngineConfig.SINGLETON_ID)
                    .aiEnabled(true)
                    .activeProvider(hasEnvGemini ? AiEngineConfig.PROVIDER_GEMINI : AiEngineConfig.PROVIDER_OLLAMA)
                    .ollamaUrl(defaultOllamaUrl)
                    .ollamaModel(defaultOllamaModel)
                    .ollamaKeepAlive("5m")
                    .geminiApiKey(null)
                    .geminiModel(defaultGeminiModel)
                    .temperature(0.65)
                    .maxTokens(420)
                    .fallbackEnabled(true)
                    .updatedBy("system")
                    .updatedAt(LocalDateTime.now())
                    .build();
            return repository.save(initial);
        });
    }

    public String resolveEffectiveGeminiKey(AiEngineConfig cfg) {
        if (cfg != null && cfg.getGeminiApiKey() != null && !cfg.getGeminiApiKey().isBlank()) {
            return cfg.getGeminiApiKey().trim();
        }
        if (envGeminiApiKey != null && !envGeminiApiKey.isBlank()) {
            return envGeminiApiKey.trim();
        }
        return "";
    }

    @Transactional
    public AiEngineConfigDTO.StatusResponse getAdminStatus() {
        return buildStatusResponse(getOrInitConfig());
    }

    @Transactional
    public AiEngineConfigDTO.PublicStatus getPublicStatus() {
        AiEngineConfig cfg = getOrInitConfig();
        boolean enabled = Boolean.TRUE.equals(cfg.getAiEnabled());
        String provider = normalizeProvider(cfg.getActiveProvider());
        String model = AiEngineConfig.PROVIDER_GEMINI.equals(provider) ? cfg.getGeminiModel() : cfg.getOllamaModel();
        String effective;
        if (!enabled) {
            effective = "DISABLED";
        } else if (AiEngineConfig.PROVIDER_GEMINI.equals(provider)) {
            effective = resolveEffectiveGeminiKey(cfg).isBlank() ? "NEEDS_API_KEY" : "READY";
        } else {
            effective = isOllamaReachable(cfg.getOllamaUrl()) ? "READY" : "OLLAMA_OFFLINE";
        }
        return AiEngineConfigDTO.PublicStatus.builder()
                .aiEnabled(enabled)
                .activeProvider(provider)
                .activeModel(model)
                .effectiveStatus(effective)
                .build();
    }

    @Transactional
    public AiEngineConfigDTO.StatusResponse updateConfig(AiEngineConfigDTO.UpdateRequest req, String actorUsername) {
        AiEngineConfig cfg = getOrInitConfig();
        if (req.getAiEnabled() != null) cfg.setAiEnabled(req.getAiEnabled());
        if (req.getActiveProvider() != null && !req.getActiveProvider().isBlank()) cfg.setActiveProvider(normalizeProvider(req.getActiveProvider()));
        if (req.getOllamaUrl() != null && !req.getOllamaUrl().isBlank()) cfg.setOllamaUrl(req.getOllamaUrl().trim().replaceAll("/+$", ""));
        if (req.getOllamaModel() != null && !req.getOllamaModel().isBlank()) cfg.setOllamaModel(req.getOllamaModel().trim());
        if (req.getOllamaKeepAlive() != null && !req.getOllamaKeepAlive().isBlank()) cfg.setOllamaKeepAlive(req.getOllamaKeepAlive().trim());
        if (Boolean.TRUE.equals(req.getClearGeminiApiKey())) {
            cfg.setGeminiApiKey(null);
            invalidateGeminiModelCache();
        } else if (req.getGeminiApiKey() != null && !req.getGeminiApiKey().isBlank()) {
            cfg.setGeminiApiKey(req.getGeminiApiKey().trim());
            invalidateGeminiModelCache();
        }
        if (req.getGeminiModel() != null && !req.getGeminiModel().isBlank()) cfg.setGeminiModel(req.getGeminiModel().trim());
        if (req.getTemperature() != null) cfg.setTemperature(Math.max(0.0, Math.min(1.5, req.getTemperature())));
        if (req.getMaxTokens() != null) cfg.setMaxTokens(Math.max(120, Math.min(2000, req.getMaxTokens())));
        if (req.getFallbackEnabled() != null) cfg.setFallbackEnabled(req.getFallbackEnabled());

        cfg.setUpdatedBy(actorUsername != null && !actorUsername.isBlank() ? actorUsername : "admin");
        cfg.setUpdatedAt(LocalDateTime.now());
        repository.save(cfg);

        log.info("[AI-SERVICE] Config updated by {} -> enabled={}, provider={}, ollamaModel={}, geminiModel={}",
                cfg.getUpdatedBy(), cfg.getAiEnabled(), cfg.getActiveProvider(), cfg.getOllamaModel(), cfg.getGeminiModel());
        return buildStatusResponse(cfg);
    }

    @Transactional
    public AiEngineConfigDTO.StatusResponse startLocalOllama(String actorUsername) {
        AiEngineConfig cfg = getOrInitConfig();
        if (!isOllamaReachable(cfg.getOllamaUrl())) {
            String binary = resolveOllamaBinary();
            if (binary == null) {
                throw new IllegalStateException("Không tìm thấy lệnh ollama trên máy chủ này. Vui lòng cài đặt Ollama hoặc chọn Google Gemini Cloud.");
            }
            try {
                ProcessBuilder pb = new ProcessBuilder(binary, "serve");
                Map<String, String> env = pb.environment();
                env.put("OLLAMA_MAX_LOADED_MODELS", "1");
                env.put("OLLAMA_KEEP_ALIVE", cfg.getOllamaKeepAlive() != null ? cfg.getOllamaKeepAlive() : "5m");
                env.remove("OLLAMA_FLASH_ATTENTION");
                pb.redirectErrorStream(true);
                pb.redirectOutput(ProcessBuilder.Redirect.DISCARD);
                pb.start();
                log.info("[AI-SERVICE] Started local Ollama server by {}", actorUsername);

                for (int i = 0; i < 14; i++) {
                    Thread.sleep(250);
                    if (isOllamaReachable(cfg.getOllamaUrl())) break;
                }
            } catch (Exception e) {
                log.error("[AI-SERVICE] Failed to start Ollama: {}", e.getMessage());
                throw new IllegalStateException("Không thể khởi chạy Ollama Server: " + e.getMessage());
            }
        }
        return buildStatusResponse(cfg);
    }

    @Transactional
    public AiEngineConfigDTO.StatusResponse stopLocalOllama(String actorUsername) {
        AiEngineConfig cfg = getOrInitConfig();
        try {
            new ProcessBuilder("pkill", "-9", "-f", "ollama").start().waitFor();
            Thread.sleep(400);
            log.info("[AI-SERVICE] Stopped local Ollama server by {}", actorUsername);
        } catch (Exception e) {
            log.warn("[AI-SERVICE] Stop Ollama warning: {}", e.getMessage());
        }
        return buildStatusResponse(cfg);
    }

    @SuppressWarnings("unchecked")
    public AiEngineConfigDTO.TestResult testConnection(AiEngineConfigDTO.TestRequest req) {
        AiEngineConfig cfg = getOrInitConfig();
        String provider = (req != null && req.getProvider() != null && !req.getProvider().isBlank())
                ? normalizeProvider(req.getProvider())
                : normalizeProvider(cfg.getActiveProvider());
        String prompt = (req != null && req.getPrompt() != null && !req.getPrompt().isBlank())
                ? req.getPrompt().trim()
                : "Chào bạn! Hãy trả lời đúng 1 câu tiếng Việt ngắn gọn để xác nhận kết nối thành công.";

        long t0 = System.currentTimeMillis();
        if (AiEngineConfig.PROVIDER_GEMINI.equals(provider)) {
            String key = resolveEffectiveGeminiKey(cfg);
            String model = cfg.getGeminiModel();
            if (key.isBlank()) {
                return AiEngineConfigDTO.TestResult.builder()
                        .success(false).provider("GEMINI").model(model).latencyMs(0)
                        .error("Chưa nhập Google Gemini API Key. Vui lòng nhập API Key và lưu trước khi kiểm tra.")
                        .build();
            }
            try {
                String url = "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent?key=" + key;
                Map<String, Object> body = Map.of(
                        "contents", List.of(Map.of("role", "user", "parts", List.of(Map.of("text", prompt)))),
                        "generationConfig", Map.of("temperature", 0.3, "maxOutputTokens", 300)
                );
                HttpHeaders headers = new HttpHeaders();
                headers.setContentType(MediaType.APPLICATION_JSON);
                ResponseEntity<Map> resp = testRestTemplate.postForEntity(url, new HttpEntity<>(body, headers), Map.class);
                long latency = System.currentTimeMillis() - t0;

                String text = extractGeminiText(resp.getBody());
                if (text != null && !text.isBlank()) {
                    return AiEngineConfigDTO.TestResult.builder()
                            .success(true).provider("GEMINI").model(model).latencyMs(latency).reply(text).build();
                }
                return AiEngineConfigDTO.TestResult.builder()
                        .success(false).provider("GEMINI").model(model).latencyMs(latency)
                        .error("Gemini không trả về nội dung hợp lệ.").build();
            } catch (Exception e) {
                return AiEngineConfigDTO.TestResult.builder()
                        .success(false).provider("GEMINI").model(model)
                        .latencyMs(System.currentTimeMillis() - t0)
                        .error("Lỗi kết nối Google Gemini: " + sanitizeError(e.getMessage())).build();
            }
        } else {
            String model = cfg.getOllamaModel();
            if (!isOllamaReachable(cfg.getOllamaUrl())) {
                return AiEngineConfigDTO.TestResult.builder()
                        .success(false).provider("OLLAMA").model(model).latencyMs(0)
                        .error("Ollama Server đang TẮT hoặc không kết nối được tại " + cfg.getOllamaUrl() + ". Hãy bấm nút Bật Ollama Server trước.").build();
            }
            try {
                String endpoint = cfg.getOllamaUrl().replaceAll("/+$", "") + "/api/chat";
                Map<String, Object> payload = new LinkedHashMap<>();
                payload.put("model", model);
                payload.put("stream", false);
                payload.put("think", false);
                payload.put("keep_alive", cfg.getOllamaKeepAlive());
                payload.put("options", Map.of("temperature", 0.3, "num_predict", 90, "num_ctx", 1024));
                payload.put("messages", List.of(Map.of("role", "user", "content", prompt)));

                HttpHeaders headers = new HttpHeaders();
                headers.setContentType(MediaType.APPLICATION_JSON);
                ResponseEntity<Map> resp = testRestTemplate.postForEntity(endpoint, new HttpEntity<>(payload, headers), Map.class);
                long latency = System.currentTimeMillis() - t0;
                if (resp.getBody() != null && resp.getBody().get("message") instanceof Map<?, ?> msg && msg.get("content") != null) {
                    return AiEngineConfigDTO.TestResult.builder()
                            .success(true).provider("OLLAMA").model(model).latencyMs(latency)
                            .reply(String.valueOf(msg.get("content")).trim()).build();
                }
                return AiEngineConfigDTO.TestResult.builder()
                        .success(false).provider("OLLAMA").model(model).latencyMs(latency)
                        .error("Ollama không trả về nội dung hợp lệ.").build();
            } catch (Exception e) {
                return AiEngineConfigDTO.TestResult.builder()
                        .success(false).provider("OLLAMA").model(model)
                        .latencyMs(System.currentTimeMillis() - t0)
                        .error("Lỗi gọi Ollama (" + model + "): " + sanitizeError(e.getMessage())).build();
            }
        }
    }

    @Transactional
    public AiEngineConfigDTO.StatusResponse syncGeminiModels(String actorUsername) {
        AiEngineConfig cfg = getOrInitConfig();
        String key = resolveEffectiveGeminiKey(cfg);
        if (key.isBlank()) {
            throw new IllegalStateException("Chưa có Google Gemini API Key. Vui lòng nhập và lưu API Key trước khi đồng bộ danh sách model.");
        }
        invalidateGeminiModelCache();
        List<String> fresh = fetchGeminiChatModels(key, true);
        if (!fresh.isEmpty() && (!fresh.contains(cfg.getGeminiModel()) || isDeprecatedGeminiModel(cfg.getGeminiModel()))) {
            cfg.setGeminiModel(fresh.get(0));
            cfg.setUpdatedBy(actorUsername != null && !actorUsername.isBlank() ? actorUsername : "admin");
            cfg.setUpdatedAt(LocalDateTime.now());
            repository.save(cfg);
            log.info("[AI-SERVICE] Auto-updated Gemini model to {} after live sync ({} models found)", fresh.get(0), fresh.size());
        }
        return buildStatusResponse(cfg);
    }

    private void invalidateGeminiModelCache() {
        cachedGeminiModels = List.of();
        cachedGeminiModelsAtMs = 0L;
        cachedGeminiKeyHash = "";
    }

    private boolean isDeprecatedGeminiModel(String model) {
        if (model == null || model.isBlank()) return true;
        String m = model.toLowerCase(Locale.ROOT);
        return m.startsWith("gemini-1.") || m.startsWith("gemini-2.0") || m.equals("gemini-2.5-flash") || m.equals("gemini-2.5-pro");
    }

    private AiEngineConfigDTO.StatusResponse buildStatusResponse(AiEngineConfig cfg) {
        String provider = normalizeProvider(cfg.getActiveProvider());
        List<String> installedModels = fetchOllamaInstalledModels(cfg.getOllamaUrl());
        boolean ollamaUp = installedModels != null;
        List<String> runningModels = ollamaUp ? fetchOllamaRunningModels(cfg.getOllamaUrl()) : List.of();
        String effectiveKey = resolveEffectiveGeminiKey(cfg);
        boolean keyFromDb = cfg.getGeminiApiKey() != null && !cfg.getGeminiApiKey().isBlank();
        boolean keyFromEnv = !keyFromDb && envGeminiApiKey != null && !envGeminiApiKey.isBlank();

        String effectiveStatus;
        String statusMessage;
        if (!Boolean.TRUE.equals(cfg.getAiEnabled())) {
            effectiveStatus = "DISABLED";
            statusMessage = "Trợ lý Ask AI đang tạm tắt toàn hệ thống.";
        } else if (AiEngineConfig.PROVIDER_GEMINI.equals(provider)) {
            if (effectiveKey.isBlank()) {
                effectiveStatus = "NEEDS_API_KEY";
                statusMessage = "Đang chọn Google Gemini Cloud nhưng chưa có API Key. Vui lòng dán Gemini API Key để kích hoạt.";
            } else {
                effectiveStatus = "READY";
                statusMessage = "Sẵn sàng chạy trên Google Gemini Cloud (" + cfg.getGeminiModel() + ") — 0% RAM máy chủ.";
            }
        } else {
            if (!ollamaUp) {
                effectiveStatus = "OLLAMA_OFFLINE";
                statusMessage = "Đang chọn Ollama Local Server nhưng Ollama hiện đang TẮT. Bấm 'Bật Ollama Server' để sử dụng.";
            } else {
                effectiveStatus = "READY";
                statusMessage = "Sẵn sàng chạy trên Ollama Local Server (" + cfg.getOllamaModel() + ").";
            }
        }

        return AiEngineConfigDTO.StatusResponse.builder()
                .aiEnabled(Boolean.TRUE.equals(cfg.getAiEnabled()))
                .activeProvider(provider)
                .ollamaUrl(cfg.getOllamaUrl())
                .ollamaModel(cfg.getOllamaModel())
                .ollamaKeepAlive(cfg.getOllamaKeepAlive())
                .ollamaReachable(ollamaUp)
                .ollamaBinaryAvailable(resolveOllamaBinary() != null)
                .ollamaInstalledModels(installedModels != null ? installedModels : List.of())
                .ollamaRunningModels(runningModels)
                .geminiModel(cfg.getGeminiModel())
                .geminiApiKeyConfigured(!effectiveKey.isBlank())
                .geminiApiKeyMasked(maskKey(effectiveKey))
                .geminiKeyFromEnv(keyFromEnv)
                .geminiAvailableModels(fetchGeminiChatModels(effectiveKey, false))
                .temperature(cfg.getTemperature() != null ? cfg.getTemperature() : 0.65)
                .maxTokens(cfg.getMaxTokens() != null ? cfg.getMaxTokens() : 420)
                .fallbackEnabled(Boolean.TRUE.equals(cfg.getFallbackEnabled()))
                .effectiveStatus(effectiveStatus)
                .statusMessage(statusMessage)
                .updatedBy(cfg.getUpdatedBy())
                .updatedAt(cfg.getUpdatedAt() != null ? cfg.getUpdatedAt().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")) : null)
                .build();
    }

    public boolean isOllamaReachable(String baseUrl) {
        return fetchOllamaInstalledModels(baseUrl) != null;
    }

    @SuppressWarnings("unchecked")
    private List<String> fetchOllamaInstalledModels(String baseUrl) {
        try {
            String url = (baseUrl != null ? baseUrl : defaultOllamaUrl).replaceAll("/+$", "") + "/api/tags";
            ResponseEntity<Map> resp = probeRestTemplate.getForEntity(url, Map.class);
            if (!resp.getStatusCode().is2xxSuccessful() || resp.getBody() == null) return null;
            List<String> names = new ArrayList<>();
            Object models = resp.getBody().get("models");
            if (models instanceof List<?> list) {
                for (Object item : list) {
                    if (item instanceof Map<?, ?> m && m.get("name") != null) {
                        names.add(String.valueOf(m.get("name")));
                    }
                }
            }
            return names;
        } catch (Exception e) {
            return null;
        }
    }

    @SuppressWarnings("unchecked")
    private List<String> fetchOllamaRunningModels(String baseUrl) {
        try {
            String url = (baseUrl != null ? baseUrl : defaultOllamaUrl).replaceAll("/+$", "") + "/api/ps";
            ResponseEntity<Map> resp = probeRestTemplate.getForEntity(url, Map.class);
            if (!resp.getStatusCode().is2xxSuccessful() || resp.getBody() == null) return List.of();
            List<String> names = new ArrayList<>();
            Object models = resp.getBody().get("models");
            if (models instanceof List<?> list) {
                for (Object item : list) {
                    if (item instanceof Map<?, ?> m && m.get("name") != null) {
                        names.add(String.valueOf(m.get("name")));
                    }
                }
            }
            return names;
        } catch (Exception e) {
            return List.of();
        }
    }

    private volatile List<String> cachedGeminiModels = List.of();
    private volatile long cachedGeminiModelsAtMs = 0L;
    private volatile String cachedGeminiKeyHash = "";

    @SuppressWarnings("unchecked")
    private List<String> fetchGeminiChatModels(String apiKey, boolean forceRefresh) {
        List<String> defaults = List.of(
                "gemini-3.5-flash-lite",
                "gemini-3.5-flash",
                "gemini-3.1-flash-lite",
                "gemini-flash-lite-latest",
                "gemini-flash-latest",
                "gemini-pro-latest"
        );
        if (apiKey == null || apiKey.isBlank()) return defaults;

        String keyHash = Integer.toHexString(apiKey.hashCode());
        long now = System.currentTimeMillis();
        if (!forceRefresh && !cachedGeminiModels.isEmpty() && keyHash.equals(cachedGeminiKeyHash) && (now - cachedGeminiModelsAtMs) < 600_000L) {
            return cachedGeminiModels;
        }
        try {
            String url = "https://generativelanguage.googleapis.com/v1beta/models?key=" + apiKey.trim();
            ResponseEntity<Map> resp = testRestTemplate.getForEntity(url, Map.class);
            if (resp.getStatusCode().is2xxSuccessful() && resp.getBody() != null
                    && resp.getBody().get("models") instanceof List<?> list) {
                List<String> discovered = new ArrayList<>();
                for (Object item : list) {
                    if (!(item instanceof Map<?, ?> m)) continue;
                    String rawName = m.get("name") != null ? String.valueOf(m.get("name")) : "";
                    String id = rawName.replaceFirst("^models/", "");
                    Object methodsObj = m.get("supportedGenerationMethods");
                    boolean supportsChat = methodsObj instanceof List<?> ml && ml.contains("generateContent");
                    String lower = id.toLowerCase(Locale.ROOT);
                    if (supportsChat && lower.startsWith("gemini-")
                            && !isDeprecatedGeminiModel(lower)
                            && !lower.contains("tts") && !lower.contains("image")
                            && !lower.contains("banana") && !lower.contains("embedding")
                            && !lower.contains("customtools")) {
                        discovered.add(id);
                    }
                }
                if (!discovered.isEmpty()) {
                    LinkedHashSet<String> ordered = new LinkedHashSet<>();
                    for (String pref : defaults) {
                        if (discovered.contains(pref)) ordered.add(pref);
                    }
                    ordered.addAll(discovered);
                    cachedGeminiModels = new ArrayList<>(ordered);
                    cachedGeminiKeyHash = keyHash;
                    cachedGeminiModelsAtMs = now;
                    return cachedGeminiModels;
                }
            }
        } catch (Exception e) {
            log.warn("[AI-SERVICE] Could not fetch live Gemini models: {}", sanitizeError(e.getMessage()));
        }
        return defaults;
    }

    private String resolveOllamaBinary() {
        for (String path : List.of("/opt/homebrew/bin/ollama", "/usr/local/bin/ollama", "/usr/bin/ollama")) {
            File f = new File(path);
            if (f.exists() && f.canExecute()) return path;
        }
        return null;
    }

    private String extractGeminiText(Map<?, ?> body) {
        if (body == null) return null;
        Object cands = body.get("candidates");
        if (cands instanceof List<?> list && !list.isEmpty() && list.get(0) instanceof Map<?, ?> m) {
            Object content = m.get("content");
            if (content instanceof Map<?, ?> cm && cm.get("parts") instanceof List<?> parts && !parts.isEmpty()
                    && parts.get(0) instanceof Map<?, ?> pm && pm.get("text") != null) {
                return String.valueOf(pm.get("text")).trim();
            }
        }
        return null;
    }

    private String maskKey(String key) {
        if (key == null || key.isBlank()) return "";
        if (key.length() <= 10) return "****" + key.substring(Math.max(0, key.length() - 3));
        return key.substring(0, 6) + "••••••••••••" + key.substring(key.length() - 4);
    }

    private String normalizeProvider(String raw) {
        if (raw == null) return AiEngineConfig.PROVIDER_OLLAMA;
        String up = raw.trim().toUpperCase(Locale.ROOT);
        return AiEngineConfig.PROVIDER_GEMINI.equals(up) ? AiEngineConfig.PROVIDER_GEMINI : AiEngineConfig.PROVIDER_OLLAMA;
    }

    private String sanitizeError(String msg) {
        if (msg == null) return "Unknown error";
        return msg.replaceAll("key=[^&\\s\"']+", "key=***");
    }
}
