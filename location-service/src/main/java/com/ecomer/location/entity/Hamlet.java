package com.ecomer.location.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "hamlets")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Hamlet {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Builder.Default
    @Column(name = "country_code", nullable = false, length = 5)
    private String countryCode = "VN";

    @Column(name = "code", unique = true, length = 40)
    private String code;

    @Column(name = "ward_code", nullable = false, length = 15)
    private String wardCode;

    @Column(name = "province_code", nullable = false, length = 10)
    private String provinceCode;

    @Column(name = "name", nullable = false, length = 180)
    private String name;

    @Builder.Default
    @Column(name = "hamlet_type", nullable = false, length = 50)
    private String hamletType = "THÔN";

    @Column(name = "full_name", nullable = false, length = 220)
    private String fullName;

    @Column(name = "postcode", length = 10)
    private String postcode;

    @Column(name = "search_text", length = 500)
    private String searchText;

    @Builder.Default
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @PrePersist
    public void prePersist() {
        LocalDateTime now = LocalDateTime.now();
        if (createdAt == null) createdAt = now;
        updatedAt = now;
        if (isActive == null) isActive = true;
        if (countryCode == null || countryCode.isBlank()) countryCode = "VN";
        if (hamletType == null || hamletType.isBlank()) hamletType = "THÔN";
    }

    @PreUpdate
    public void preUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
