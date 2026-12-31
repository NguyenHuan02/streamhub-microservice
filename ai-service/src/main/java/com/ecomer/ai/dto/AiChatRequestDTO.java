package com.ecomer.ai.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;
import java.util.Map;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class AiChatRequestDTO {
    private String message;
    private String checkIn;
    private String checkOut;
    private Integer guests;
    private List<ChatTurn> history;
    private Map<String, Object> previousFilters;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ChatTurn {
        private String role; // "user" | "assistant"
        private String text;
    }
}
