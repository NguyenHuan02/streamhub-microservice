package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "cms_banners", indexes = {
    @Index(name = "idx_cms_banner_placement", columnList = "placement"),
    @Index(name = "idx_cms_banner_active", columnList = "is_active")
})
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CmsBanner {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "code", nullable = false, unique = true, length = 40)
    private String code;

    @Column(name = "title", nullable = false, length = 250)
    private String title;

    @Column(name = "subtitle", columnDefinition = "TEXT")
    private String subtitle;

    /** HERO_HOME, DEALS_SECTION, POPULAR_DESTINATIONS, ANNOUNCEMENT_BAR, POPUP_MODAL */
    @Column(name = "placement", nullable = false, length = 40)
    private String placement;

    @Column(name = "target_url", length = 300)
    private String targetUrl;

    @Column(name = "image_url", length = 600)
    private String imageUrl;

    @Column(name = "button_text", length = 80)
    private String buttonText;

    @Builder.Default
    @Column(name = "display_order", nullable = false)
    private Integer displayOrder = 1;

    @Builder.Default
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Column(name = "start_date", length = 20)
    private String startDate;

    @Column(name = "end_date", length = 20)
    private String endDate;

    @Builder.Default
    @Column(name = "clicks", nullable = false)
    private Long clicks = 0L;

    @Builder.Default
    @Column(name = "impressions", nullable = false)
    private Long impressions = 0L;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    public void onCreate() {
        if (this.validFlag == null) { this.validFlag = 1; }
        LocalDateTime now = LocalDateTime.now();
        if (createdAt == null) createdAt = now;
        updatedAt = now;
        if (displayOrder == null) displayOrder = 1;
        if (isActive == null) isActive = true;
        if (clicks == null) clicks = 0L;
        if (impressions == null) impressions = 0L;
    }

    @PreUpdate
    public void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
