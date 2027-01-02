package com.ecomer.jobservice.core;

import com.ecomer.jobservice.dto.RowErrorDetail;
import com.ecomer.jobservice.enums.JobType;
import lombok.Builder;
import lombok.Data;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.function.Consumer;

@Data
@Builder
public class JobContext {
    private String jobCode;
    private JobType jobType;
    private String agentUsername;
    private Long propertyId;
    private String fileName;
    private String reportRelativePath;
    @Builder.Default
    private String language = "vi";
    private byte[] fileBytes;
    private InputStream fileStream;
    private boolean rollbackOnError;

    @Builder.Default
    private int totalRecords = 0;
    @Builder.Default
    private int processedRecords = 0;
    @Builder.Default
    private int successCount = 0;
    @Builder.Default
    private int failedCount = 0;

    @Builder.Default
    private List<RowErrorDetail> errors = Collections.synchronizedList(new ArrayList<>());

    private Consumer<Integer> progressListener;

    public void addError(Integer rowNumber, String identifier, String field, String errorMessage, String rawValue) {
        errors.add(RowErrorDetail.builder()
                .rowNumber(rowNumber)
                .identifier(identifier)
                .field(field)
                .errorMessage(errorMessage)
                .rawValue(rawValue)
                .build());
        failedCount++;
    }

    public void updateProgress(int processed, int total) {
        this.processedRecords = processed;
        this.totalRecords = total;
        if (total > 0 && progressListener != null) {
            int percent = (int) (((double) processed / total) * 100);
            progressListener.accept(Math.min(percent, 99));
        }
    }
}
