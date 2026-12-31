package com.ecomer.location.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "provinces")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Province {

    @Id
    @Column(name = "code", length = 10)
    private String code;

    @Builder.Default
    @Column(name = "country_code", nullable = false, length = 5)
    private String countryCode = "VN";

    @Column(name = "name", nullable = false, length = 150)
    private String name;

    @Column(name = "name_en", length = 150)
    private String nameEn;

    @Column(name = "full_name", nullable = false, length = 200)
    private String fullName;

    @Column(name = "full_name_en", length = 200)
    private String fullNameEn;

    @Column(name = "code_name", length = 150)
    private String codeName;

    @Column(name = "administrative_unit", length = 100)
    private String administrativeUnit;

    @Column(name = "postcode_prefix", length = 100)
    private String postcodePrefix;

    @Column(name = "default_postcode", length = 10)
    private String defaultPostcode;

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
    }

    @PreUpdate
    public void preUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
