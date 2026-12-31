package com.ecomer.blog.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "blog_pricing_configs")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BlogPricingConfig {

    @Id
    private Long id; // Singleton = 1L

    @Column(name = "standard_post_fee_vnd", precision = 15, scale = 2, nullable = false)
    @Builder.Default
    private BigDecimal standardPostFeeVnd = BigDecimal.valueOf(99_000);

    @Column(name = "featured_post_fee_vnd", precision = 15, scale = 2, nullable = false)
    @Builder.Default
    private BigDecimal featuredPostFeeVnd = BigDecimal.valueOf(249_000);

    /** Dynamic posting packages JSON: [{code, name, priceVnd, featured, description, badge}] */
    @Column(name = "packages_json", columnDefinition = "TEXT")
    private String packagesJson;

    /** Dynamic categories JSON: [{code, label, description}] */
    @Column(name = "categories_json", columnDefinition = "TEXT")
    private String categoriesJson;

    @Column(name = "bank_id", length = 32)
    @Builder.Default
    private String bankId = "MB";

    @Column(name = "bank_name", length = 120)
    @Builder.Default
    private String bankName = "MB Bank (Quân Đội)";

    @Column(name = "bank_account", length = 64)
    @Builder.Default
    private String bankAccount = "0988686888";

    @Column(name = "bank_holder", length = 160)
    @Builder.Default
    private String bankHolder = "CONG TY SMARTSTAY OTA";

    @Column(name = "require_agent_payment", nullable = false)
    @Builder.Default
    private Boolean requireAgentPayment = true;

    @Column(name = "require_admin_approval", nullable = false)
    @Builder.Default
    private Boolean requireAdminApproval = true;

    @Column(name = "updated_by", length = 100)
    private String updatedBy;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
