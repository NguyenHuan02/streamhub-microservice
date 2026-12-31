package com.ecomer.jobservice.entity;

import com.ecomer.jobservice.enums.JobType;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * DB-driven configuration for recurring background automation jobs.
 * Enables toggling jobs ON/OFF and adjusting intervals at runtime with zero restarts.
 */
@Entity
@Table(name = "scheduled_job_configs")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ScheduledJobConfig {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Enumerated(EnumType.STRING)
    @Column(name = "job_type", nullable = false, unique = true, length = 64)
    private JobType jobType;

    @Column(name = "display_name", nullable = false, length = 150)
    private String displayName;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Builder.Default
    @Column(name = "enabled", nullable = false)
    private Boolean enabled = true;

    @Builder.Default
    @Column(name = "interval_seconds", nullable = false)
    private Integer intervalSeconds = 180; // Default every 3 minutes

    @Column(name = "last_run_at")
    private LocalDateTime lastRunAt;

    @Column(name = "last_status", length = 32)
    private String lastStatus; // SUCCESS, FAILED, RUNNING

    @Builder.Default
    @Column(name = "last_scanned_count")
    private Integer lastScannedCount = 0;

    @Builder.Default
    @Column(name = "last_affected_count")
    private Integer lastAffectedCount = 0;

    @Builder.Default
    @Column(name = "last_duration_ms")
    private Long lastDurationMs = 0L;

    @Column(name = "last_message", columnDefinition = "TEXT")
    private String lastMessage;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @PrePersist
    @PreUpdate
    public void touch() {
        updatedAt = LocalDateTime.now();
        if (enabled == null) enabled = true;
        if (intervalSeconds == null || intervalSeconds < 30) intervalSeconds = 60;
    }
}
