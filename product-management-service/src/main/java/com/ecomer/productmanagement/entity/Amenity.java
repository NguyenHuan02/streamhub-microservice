package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "amenities")
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Amenity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long propertyId;

    @Column(nullable = false)
    private String name;

    private String icon;

    private String category;

    @Builder.Default
    private Boolean isCustom = true;

    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void initValidFlag() {
        if (this.validFlag == null) { this.validFlag = 1; }
    }
}
