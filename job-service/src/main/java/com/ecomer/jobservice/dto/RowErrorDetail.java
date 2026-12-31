package com.ecomer.jobservice.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RowErrorDetail {
    private Integer rowNumber;
    private String identifier;
    private String field;
    private String errorMessage;
    private String rawValue;
}
