package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "destination_profiles")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DestinationProfile {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "city_key", nullable = false, unique = true, length = 100)
    private String cityKey;

    @Column(name = "city_name", nullable = false, length = 150)
    private String cityName;

    @Column(name = "code", length = 20)
    private String code;

    @Column(name = "region", length = 20)
    private String region; // NORTH | CENTRAL | SOUTH

    @Column(name = "slogan", length = 500)
    private String slogan;

    @Column(name = "image_url", length = 1000)
    private String imageUrl;

    @Column(name = "season_label", length = 120)
    private String seasonLabel;

    @Column(name = "highlights", length = 500)
    private String highlights;

    @Column(name = "is_popular")
    @Builder.Default
    private Boolean isPopular = false;

    @Column(name = "is_active")
    @Builder.Default
    private Boolean isActive = true;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    @PreUpdate
    public void touch() {
        this.updatedAt = LocalDateTime.now();
    }
}
