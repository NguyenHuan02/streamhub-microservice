package com.ecomer.finderservice.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FinderItemDTO {
    private String id;
    private String name;
    private String path;
    private String parentPath;
    private String type; // folder, file, log, config, archive, json
    private long sizeBytes;
    private int lineCount;
    private int maxLinesThreshold;
    private Boolean isThresholdReached;
    private String lastModified;
    private String extension;
    private Boolean isSystem;
    private String serviceKey;
    private String logDate;
    private Integer chunkIndex;
    private String cutTimestamp; // e.g. "11:00:02"
}
