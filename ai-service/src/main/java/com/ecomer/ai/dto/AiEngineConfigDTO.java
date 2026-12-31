package com.ecomer.ai.dto;

import lombok.*;

import java.util.List;

public class AiEngineConfigDTO {

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class StatusResponse {
        private boolean aiEnabled;
        private String activeProvider;
        private String ollamaUrl;
        private String ollamaModel;
        private String ollamaKeepAlive;
        private boolean ollamaReachable;
        private boolean ollamaBinaryAvailable;
        private List<String> ollamaInstalledModels;
        private List<String> ollamaRunningModels;
        private String geminiModel;
        private boolean geminiApiKeyConfigured;
        private String geminiApiKeyMasked;
        private boolean geminiKeyFromEnv;
        private List<String> geminiAvailableModels;
        private double temperature;
        private int maxTokens;
        private boolean fallbackEnabled;
        private String effectiveStatus;
        private String statusMessage;
        private String updatedBy;
        private String updatedAt;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class UpdateRequest {
        private Boolean aiEnabled;
        private String activeProvider;
        private String ollamaUrl;
        private String ollamaModel;
        private String ollamaKeepAlive;
        private String geminiApiKey;
        private Boolean clearGeminiApiKey;
        private String geminiModel;
        private Double temperature;
        private Integer maxTokens;
        private Boolean fallbackEnabled;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TestRequest {
        private String provider;
        private String prompt;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TestResult {
        private boolean success;
        private String provider;
        private String model;
        private long latencyMs;
        private String reply;
        private String error;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PublicStatus {
        private boolean aiEnabled;
        private String activeProvider;
        private String activeModel;
        private String effectiveStatus;
    }
}
