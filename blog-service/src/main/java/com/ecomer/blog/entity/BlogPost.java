package com.ecomer.blog.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLRestriction;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "blog_posts", indexes = {
        @Index(name = "idx_blog_slug", columnList = "slug", unique = true),
        @Index(name = "idx_blog_status", columnList = "status"),
        @Index(name = "idx_blog_author", columnList = "author_username"),
        @Index(name = "idx_blog_category", columnList = "category")
})
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BlogPost {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 240)
    private String slug;

    @Column(nullable = false, length = 300)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String summary;

    @Column(name = "cover_image_url", columnDefinition = "TEXT")
    private String coverImageUrl;

    /** NEWS | TRAVEL_GUIDE | DESTINATION | PROMOTION | PARTNER_SPOTLIGHT | custom */
    @Column(nullable = false, length = 64)
    @Builder.Default
    private String category = "NEWS";

    @Column(length = 500)
    private String tags;

    /** Dynamic Block Editor JSON array (heading, paragraph, image with layout/position, quote, callout, divider, cta) */
    @Column(name = "blocks_json", columnDefinition = "TEXT")
    private String blocksJson;

    /** Global article typography & layout theme JSON (fontFamily, baseFontSize, maxWidth, accentColor, coverHeight) */
    @Column(name = "theme_config_json", columnDefinition = "TEXT")
    private String themeConfigJson;

    // Author & Optional Linked Property (for Agent editorial posts)
    @Column(name = "author_username", nullable = false, length = 100)
    private String authorUsername;

    @Column(name = "author_name", length = 160)
    private String authorName;

    /** ADMIN | AGENT */
    @Column(name = "author_role", nullable = false, length = 32)
    @Builder.Default
    private String authorRole = "ADMIN";

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "property_name", length = 200)
    private String propertyName;

    @Column(length = 120)
    private String city;

    // Moderation & Publication Workflow
    /** DRAFT | PENDING_PAYMENT | PENDING_REVIEW | PUBLISHED | REJECTED | HIDDEN */
    @Column(nullable = false, length = 32)
    @Builder.Default
    private String status = "DRAFT";

    @Column(name = "is_featured")
    @Builder.Default
    private Boolean isFeatured = false;

    @Column(name = "rejection_reason", columnDefinition = "TEXT")
    private String rejectionReason;

    @Column(name = "reviewed_by", length = 100)
    private String reviewedBy;

    @Column(name = "reviewed_at")
    private LocalDateTime reviewedAt;

    @Column(name = "published_at")
    private LocalDateTime publishedAt;

    // Paid Post Billing for Agent Submissions (100% Online VietQR / Transfer)
    @Column(name = "is_paid_post")
    @Builder.Default
    private Boolean isPaidPost = false;

    @Column(name = "package_code", length = 48)
    private String packageCode;

    @Column(name = "package_name", length = 160)
    private String packageName;

    @Column(name = "fee_amount", precision = 15, scale = 2)
    @Builder.Default
    private BigDecimal feeAmount = BigDecimal.ZERO;

    /** FREE_ADMIN | UNPAID | WAITING_VERIFY | PAID | REFUNDED */
    @Column(name = "payment_status", length = 32)
    @Builder.Default
    private String paymentStatus = "FREE_ADMIN";

    @Column(name = "payment_order_code", length = 64)
    private String paymentOrderCode;

    @Column(name = "payment_reference", length = 160)
    private String paymentReference;

    @Column(name = "payment_qr_url", columnDefinition = "TEXT")
    private String paymentQrUrl;

    @Column(name = "paid_at")
    private LocalDateTime paidAt;

    // Metrics
    @Column(name = "view_count")
    @Builder.Default
    private Long viewCount = 0L;

    @Column(name = "read_time_minutes")
    @Builder.Default
    private Integer readTimeMinutes = 3;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED

    @PrePersist
    public void prePersist() {
        LocalDateTime now = LocalDateTime.now();
        if (this.createdAt == null) this.createdAt = now;
        if (this.updatedAt == null) this.updatedAt = now;
        if (this.validFlag == null) this.validFlag = 1;
        if (this.viewCount == null) this.viewCount = 0L;
        if (this.readTimeMinutes == null) this.readTimeMinutes = 3;
        if (this.feeAmount == null) this.feeAmount = BigDecimal.ZERO;
        if (this.isFeatured == null) this.isFeatured = false;
        if (this.isPaidPost == null) this.isPaidPost = false;
    }

    @PreUpdate
    public void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
