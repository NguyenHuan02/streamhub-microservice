package com.ecomer.productmanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AutomationSweepResultDTO {
    private String jobType;
    private LocalDateTime executedAt;
    private int scannedCount;
    private int affectedCount;
    @Builder.Default
    private List<Long> affectedIds = new ArrayList<>();
    @Builder.Default
    private List<String> summaries = new ArrayList<>();
    private String message;
}
