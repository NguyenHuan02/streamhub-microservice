package com.ecomer.jobservice.dto;

import lombok.Data;

@Data
public class ServiceResourcePolicyRequest {
    private Integer minRamMb;
    private Integer maxRamMb;
    private Integer maxMetaspaceMb;
    private Integer maxThreads;
    private Integer maxDbPool;
}
