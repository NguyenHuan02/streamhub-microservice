package com.ecomer.jobservice.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Per-microservice Min/Max RAM (-Xms / -Xmx) and resource quota policy.
 * Managed centrally by SUPER_ADMIN and hardware-calibrated for the host machine.
 */
@Entity
@Table(name = "service_resource_policies")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ServiceResourcePolicy {

    @Id
    @Column(name = "service_key", length = 64)
    private String serviceKey;

    @Column(name = "display_name", nullable = false, length = 120)
    private String displayName;

    @Column(name = "port", nullable = false)
    private Integer port;

    @Column(name = "context_path", length = 32)
    private String contextPath;

    @Column(name = "run_config_name", length = 120)
    private String runConfigName;

    @Column(name = "tier", length = 32)
    private String tier; // GATEWAY, CORE, FINANCE, BATCH, SUPPORT

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder;

    /** Relative allocation weight used by hardware auto-tuner. */
    @Column(name = "weight", nullable = false)
    private Integer weight;

    /** Minimum viable floor in MB so auto-tuner never starves this service. */
    @Column(name = "min_viable_max_ram_mb", nullable = false)
    private Integer minViableMaxRamMb;

    /** JVM -Xms in MB (32..2048). */
    @Column(name = "min_ram_mb", nullable = false)
    private Integer minRamMb;

    /** JVM -Xmx in MB (64..4096). */
    @Column(name = "max_ram_mb", nullable = false)
    private Integer maxRamMb;

    /** JVM -XX:MaxMetaspaceSize in MB (64..512). */
    @Column(name = "max_metaspace_mb", nullable = false)
    private Integer maxMetaspaceMb;

    /** Recommended HTTP worker/Netty thread ceiling. */
    @Column(name = "max_threads", nullable = false)
    private Integer maxThreads;

    /** Recommended DB connection pool ceiling (0 if stateless). */
    @Column(name = "max_db_pool", nullable = false)
    private Integer maxDbPool;

    @Column(name = "updated_by", length = 100)
    private String updatedBy;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    public String buildVmOptions() {
        return String.format(
                "-Xms%dm -Xmx%dm -XX:MaxMetaspaceSize=%dm -XX:+UseG1GC -XX:MaxGCPauseMillis=100 -XX:SoftRefLRUPolicyMSPerMB=0",
                minRamMb, maxRamMb, maxMetaspaceMb
        );
    }

    @PrePersist
    @PreUpdate
    public void touch() {
        updatedAt = LocalDateTime.now();
    }
}
