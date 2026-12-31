package com.ecomer.support.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;

import java.time.LocalDateTime;

@Entity
@Table(name = "support_canned_responses")
@SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SupportCannedResponse {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false, length = 48)
    private String code;

    @Column(nullable = false, length = 160)
    private String title;

    @Column(nullable = false, length = 40)
    @Builder.Default
    private String category = "BOOKING";

    @Column(length = 40)
    private String shortcut;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String content;

    @Column(name = "usage_count")
    @Builder.Default
    private Integer usageCount = 0;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1;

    @PrePersist
    protected void onCreate() {
        if (this.createdAt == null) this.createdAt = LocalDateTime.now();
        if (this.usageCount == null) this.usageCount = 0;
        if (this.validFlag == null) this.validFlag = 1;
    }
}
