package com.ecomer.location.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "location_sync_logs")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LocationSyncLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Builder.Default
    @Column(name = "country_code", nullable = false, length = 5)
    private String countryCode = "VN";

    @Column(name = "source", nullable = false, length = 255)
    private String source;

    @Column(name = "dataset_version", length = 50)
    private String datasetVersion;

    @Column(name = "latest_decree", length = 120)
    private String latestDecree;

    @Column(name = "provinces_count")
    private Integer provincesCount;

    @Column(name = "wards_count")
    private Integer wardsCount;

    @Column(name = "hamlets_count")
    private Integer hamletsCount;

    @Column(name = "status", nullable = false, length = 30)
    private String status;

    @Column(name = "message", columnDefinition = "TEXT")
    private String message;

    @Column(name = "synced_at", nullable = false)
    private LocalDateTime syncedAt;

    @PrePersist
    public void prePersist() {
        if (syncedAt == null) syncedAt = LocalDateTime.now();
        if (countryCode == null || countryCode.isBlank()) countryCode = "VN";
    }
}
