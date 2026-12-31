package com.ecomer.jobservice.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Simple distributed lease lock table preventing concurrent duplicate runs of the same scheduled job.
 */
@Entity
@Table(name = "job_locks")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class JobLock {

    @Id
    @Column(name = "lock_name", length = 100)
    private String lockName;

    @Column(name = "locked_by", length = 120)
    private String lockedBy;

    @Column(name = "locked_until", nullable = false)
    private LocalDateTime lockedUntil;
}
