package com.ecomer.blog.service;

import com.ecomer.blog.entity.BlogPost;
import com.ecomer.blog.entity.BlogPricingConfig;
import com.ecomer.blog.repository.BlogPostRepository;
import com.ecomer.blog.repository.BlogPricingConfigRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.text.Normalizer;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class BlogService {

    private final BlogPostRepository postRepository;
    private final BlogPricingConfigRepository configRepository;
    private final ObjectMapper objectMapper;

    @Value("${app.notification-service-url:http://localhost:8083/api/v1/notifications}")
    private String notificationServiceUrl;

    @Value("${app.upload-dir:/Users/huannguyen/Documents/stay-manager-microservice/blog-service/uploads}")
    private String uploadDir;

    public static final String DEFAULT_PACKAGES_JSON = """
            [
              {
                "code": "STANDARD_POST",
                "name": "Gói Đăng Bài Tiêu Chuẩn",
                "priceVnd": 99000,
                "featured": false,
                "badge": "Tiêu chuẩn",
                "description": "Hiển thị vĩnh viễn trên chuyên mục Tin tức & Cẩm nang SmartStay sau khi Admin phê duyệt."
              },
              {
                "code": "FEATURED_POST",
                "name": "Gói Bài Báo Nổi Bật (Ghim Top)",
                "priceVnd": 249000,
                "featured": true,
                "badge": "Ghim Nổi Bật",
                "description": "Ghim vị trí ưu tiên đầu trang Tin tức, gắn huy hiệu Bài viết Nổi bật và tăng gấp 3x lượt tiếp cận du khách."
              },
              {
                "code": "SPOTLIGHT_PR",
                "name": "Gói PR Thương Hiệu Khách Sạn",
                "priceVnd": 499000,
                "featured": true,
                "badge": "PR Độc Quyền",
                "description": "Bài PR chuyên sâu gắn nút Đặt phòng trực tiếp tới cơ sở lưu trú, ưu tiên hiển thị trên toàn sàn."
              }
            ]
            """;

    public static final String DEFAULT_CATEGORIES_JSON = """
            [
              {"code": "NEWS", "label": "Tin tức Sàn", "description": "Thông báo, cập nhật tính năng và sự kiện mới từ SmartStay"},
              {"code": "TRAVEL_GUIDE", "label": "Cẩm nang Du lịch", "description": "Kinh nghiệm đặt phòng, lịch trình và mẹo du lịch thông minh"},
              {"code": "DESTINATION", "label": "Khám phá Điểm đến", "description": "Review điểm đến thịnh hành, ẩm thực và trải nghiệm địa phương"},
              {"code": "PROMOTION", "label": "Ưu đãi & Sự kiện", "description": "Chương trình khuyến mãi, lễ hội và săn deal lưu trú"},
              {"code": "PARTNER_SPOTLIGHT", "label": "Câu chuyện Đối tác", "description": "Bài giới thiệu khách sạn, homestay, villa nổi bật từ chủ cơ sở"}
            ]
            """;

    // =========================================================================
    // 1. DYNAMIC CONFIG (FEES, PACKAGES, CATEGORIES)
    // =========================================================================

    @Transactional
    public BlogPricingConfig getOrCreateConfig() {
        return configRepository.findById(1L).orElseGet(() -> {
            BlogPricingConfig cfg = BlogPricingConfig.builder()
                    .id(1L)
                    .standardPostFeeVnd(BigDecimal.valueOf(99_000))
                    .featuredPostFeeVnd(BigDecimal.valueOf(249_000))
                    .packagesJson(DEFAULT_PACKAGES_JSON.trim())
                    .categoriesJson(DEFAULT_CATEGORIES_JSON.trim())
                    .bankId("MB")
                    .bankName("MB Bank (Quân Đội)")
                    .bankAccount("0988686888")
                    .bankHolder("CONG TY SMARTSTAY OTA")
                    .requireAgentPayment(true)
                    .requireAdminApproval(true)
                    .updatedBy("SYSTEM")
                    .updatedAt(LocalDateTime.now())
                    .build();
            return configRepository.save(cfg);
        });
    }

    @Transactional
    public BlogPricingConfig updateConfig(Map<String, Object> body, String adminUsername) {
        BlogPricingConfig cfg = getOrCreateConfig();
        if (body.get("standardPostFeeVnd") != null) {
            cfg.setStandardPostFeeVnd(new BigDecimal(String.valueOf(body.get("standardPostFeeVnd"))));
        }
        if (body.get("featuredPostFeeVnd") != null) {
            cfg.setFeaturedPostFeeVnd(new BigDecimal(String.valueOf(body.get("featuredPostFeeVnd"))));
        }
        if (body.get("packagesJson") != null) {
            cfg.setPackagesJson(String.valueOf(body.get("packagesJson")));
        } else if (body.get("packages") != null) {
            try {
                cfg.setPackagesJson(objectMapper.writeValueAsString(body.get("packages")));
            } catch (Exception e) {
                throw new IllegalArgumentException("Định dạng danh sách gói đăng bài không hợp lệ");
            }
        }
        if (body.get("categoriesJson") != null) {
            cfg.setCategoriesJson(String.valueOf(body.get("categoriesJson")));
        } else if (body.get("categories") != null) {
            try {
                cfg.setCategoriesJson(objectMapper.writeValueAsString(body.get("categories")));
            } catch (Exception e) {
                throw new IllegalArgumentException("Định dạng danh mục không hợp lệ");
            }
        }
        if (body.get("bankId") != null) cfg.setBankId(String.valueOf(body.get("bankId")).trim());
        if (body.get("bankName") != null) cfg.setBankName(String.valueOf(body.get("bankName")).trim());
        if (body.get("bankAccount") != null) cfg.setBankAccount(String.valueOf(body.get("bankAccount")).trim());
        if (body.get("bankHolder") != null) cfg.setBankHolder(String.valueOf(body.get("bankHolder")).trim());
        if (body.get("requireAgentPayment") != null) cfg.setRequireAgentPayment(Boolean.parseBoolean(String.valueOf(body.get("requireAgentPayment"))));
        if (body.get("requireAdminApproval") != null) cfg.setRequireAdminApproval(Boolean.parseBoolean(String.valueOf(body.get("requireAdminApproval"))));
        cfg.setUpdatedBy(adminUsername != null ? adminUsername : "admin");
        cfg.setUpdatedAt(LocalDateTime.now());
        return configRepository.save(cfg);
    }

    // =========================================================================
    // 2. PUBLIC STOREFRONT FEED & ARTICLE READER
    // =========================================================================

    @Transactional(readOnly = true)
    public List<BlogPost> listPublicPosts(String category, String keyword, Boolean featuredOnly, Integer limit) {
        List<BlogPost> published = postRepository.findByStatusOrderByIsFeaturedDescPublishedAtDescCreatedAtDesc("PUBLISHED");
        String cat = category != null ? category.trim().toUpperCase(Locale.ROOT) : "";
        String kw = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";

        return published.stream()
                .filter(p -> cat.isEmpty() || "ALL".equals(cat) || cat.equalsIgnoreCase(p.getCategory()))
                .filter(p -> !Boolean.TRUE.equals(featuredOnly) || Boolean.TRUE.equals(p.getIsFeatured()))
                .filter(p -> {
                    if (kw.isEmpty()) return true;
                    String hay = (safeStr(p.getTitle()) + " " + safeStr(p.getSummary()) + " "
                            + safeStr(p.getTags()) + " " + safeStr(p.getPropertyName()) + " " + safeStr(p.getCity())).toLowerCase(Locale.ROOT);
                    return hay.contains(kw);
                })
                .limit(limit != null && limit > 0 ? limit : 100)
                .collect(Collectors.toList());
    }

    @Transactional
    public BlogPost getPublicPostBySlug(String slug) {
        BlogPost post = postRepository.findBySlug(slug)
                .filter(p -> "PUBLISHED".equalsIgnoreCase(p.getStatus()))
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết hoặc bài viết chưa xuất bản"));
        post.setViewCount((post.getViewCount() != null ? post.getViewCount() : 0L) + 1L);
        return postRepository.save(post);
    }

    // =========================================================================
    // 3. ADMIN PORTAL: FULL CRUD, MODERATION & ANALYTICS
    // =========================================================================

    @Transactional(readOnly = true)
    public List<BlogPost> listAdminPosts(String status, String authorRole, String category, String keyword) {
        List<BlogPost> all = postRepository.findAllByOrderByCreatedAtDesc();
        String st = status != null ? status.trim().toUpperCase(Locale.ROOT) : "";
        String ar = authorRole != null ? authorRole.trim().toUpperCase(Locale.ROOT) : "";
        String cat = category != null ? category.trim().toUpperCase(Locale.ROOT) : "";
        String kw = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";

        return all.stream()
                .filter(p -> st.isEmpty() || "ALL".equals(st) || st.equalsIgnoreCase(p.getStatus()))
                .filter(p -> ar.isEmpty() || "ALL".equals(ar) || ar.equalsIgnoreCase(p.getAuthorRole()))
                .filter(p -> cat.isEmpty() || "ALL".equals(cat) || cat.equalsIgnoreCase(p.getCategory()))
                .filter(p -> {
                    if (kw.isEmpty()) return true;
                    String hay = (safeStr(p.getTitle()) + " " + safeStr(p.getAuthorUsername()) + " "
                            + safeStr(p.getAuthorName()) + " " + safeStr(p.getPropertyName()) + " "
                            + safeStr(p.getPaymentOrderCode())).toLowerCase(Locale.ROOT);
                    return hay.contains(kw);
                })
                .collect(Collectors.toList());
    }

    @Transactional
    public BlogPost createAdminPost(Map<String, Object> body, String adminUsername, String adminDisplayName) {
        String title = requireNonBlank(body.get("title"), "Tiêu đề bài viết không được để trống");
        String requestedStatus = body.get("status") != null
                ? String.valueOf(body.get("status")).trim().toUpperCase(Locale.ROOT)
                : "PUBLISHED";
        if (!Set.of("DRAFT", "PUBLISHED", "HIDDEN").contains(requestedStatus)) {
            requestedStatus = "PUBLISHED";
        }

        String blocksJson = extractJsonField(body, "blocksJson", "blocks", "[]");
        String themeConfigJson = extractJsonField(body, "themeConfigJson", "themeConfig", "{}");

        BlogPost post = BlogPost.builder()
                .slug(generateUniqueSlug(title, null))
                .title(title)
                .summary(safeStr(body.get("summary")))
                .coverImageUrl(safeStr(body.get("coverImageUrl")))
                .category(defaultIfBlank(body.get("category"), "NEWS").toUpperCase(Locale.ROOT))
                .tags(safeStr(body.get("tags")))
                .blocksJson(blocksJson)
                .themeConfigJson(themeConfigJson)
                .authorUsername(defaultIfBlank(adminUsername, "admin"))
                .authorName(defaultIfBlank(body.get("authorName"), defaultIfBlank(adminDisplayName, "Ban Biên Tập SmartStay")))
                .authorRole("ADMIN")
                .city(safeStr(body.get("city")))
                .status(requestedStatus)
                .isFeatured(Boolean.TRUE.equals(body.get("isFeatured")) || "true".equalsIgnoreCase(String.valueOf(body.get("isFeatured"))))
                .publishedAt("PUBLISHED".equals(requestedStatus) ? LocalDateTime.now() : null)
                .reviewedBy(adminUsername)
                .reviewedAt("PUBLISHED".equals(requestedStatus) ? LocalDateTime.now() : null)
                .isPaidPost(false)
                .feeAmount(BigDecimal.ZERO)
                .paymentStatus("FREE_ADMIN")
                .readTimeMinutes(estimateReadTime(title, safeStr(body.get("summary")), blocksJson))
                .validFlag(1)
                .build();
        return postRepository.save(post);
    }

    @Transactional
    public BlogPost updateAdminPost(Long id, Map<String, Object> body, String adminUsername) {
        BlogPost existing = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        applyEditableFields(existing, body);
        if (body.get("isFeatured") != null) {
            existing.setIsFeatured(Boolean.parseBoolean(String.valueOf(body.get("isFeatured"))));
        }
        if (body.get("status") != null) {
            String nextStatus = String.valueOf(body.get("status")).trim().toUpperCase(Locale.ROOT);
            if (Set.of("DRAFT", "PUBLISHED", "HIDDEN", "PENDING_REVIEW", "REJECTED").contains(nextStatus)) {
                existing.setStatus(nextStatus);
                if ("PUBLISHED".equals(nextStatus) && existing.getPublishedAt() == null) {
                    existing.setPublishedAt(LocalDateTime.now());
                    existing.setReviewedBy(adminUsername);
                    existing.setReviewedAt(LocalDateTime.now());
                }
            }
        }
        existing.setReadTimeMinutes(estimateReadTime(existing.getTitle(), existing.getSummary(), existing.getBlocksJson()));
        return postRepository.save(existing);
    }

    @Transactional
    public BlogPost approveAgentPost(Long id, Map<String, Object> body, String adminUsername) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        post.setStatus("PUBLISHED");
        post.setRejectionReason(null);
        post.setReviewedBy(defaultIfBlank(adminUsername, "admin"));
        post.setReviewedAt(LocalDateTime.now());
        if (post.getPublishedAt() == null) {
            post.setPublishedAt(LocalDateTime.now());
        }
        if (Boolean.TRUE.equals(post.getIsPaidPost())) {
            post.setPaymentStatus("PAID");
            if (post.getPaidAt() == null) post.setPaidAt(LocalDateTime.now());
        }
        if (body != null && body.get("isFeatured") != null) {
            post.setIsFeatured(Boolean.parseBoolean(String.valueOf(body.get("isFeatured"))));
        }
        BlogPost saved = postRepository.save(post);

        notifyTarget(
                saved.getAuthorUsername(),
                "BLOG_APPROVED",
                "Bài viết đã được duyệt xuất bản!",
                "Bài báo \"" + saved.getTitle() + "\" đã được Admin phê duyệt và hiển thị công khai trên Tin tức SmartStay.",
                "/blog/" + saved.getSlug()
        );
        return saved;
    }

    @Transactional
    public BlogPost rejectAgentPost(Long id, String reason, String adminUsername) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        String cleanReason = (reason != null && !reason.isBlank())
                ? reason.trim()
                : "Nội dung bài viết chưa đáp ứng tiêu chuẩn biên tập của SmartStay. Vui lòng chỉnh sửa và gửi duyệt lại.";
        post.setStatus("REJECTED");
        post.setRejectionReason(cleanReason);
        post.setReviewedBy(defaultIfBlank(adminUsername, "admin"));
        post.setReviewedAt(LocalDateTime.now());
        BlogPost saved = postRepository.save(post);

        notifyTarget(
                saved.getAuthorUsername(),
                "BLOG_REJECTED",
                "Bài viết chưa được phê duyệt",
                "Bài viết \"" + saved.getTitle() + "\" bị từ chối. Lý do: " + cleanReason,
                "/smartstay/agent?module=blog"
        );
        return saved;
    }

    @Transactional
    public BlogPost toggleFeatured(Long id) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        post.setIsFeatured(!Boolean.TRUE.equals(post.getIsFeatured()));
        return postRepository.save(post);
    }

    @Transactional
    public BlogPost toggleVisibility(Long id) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        if ("PUBLISHED".equalsIgnoreCase(post.getStatus())) {
            post.setStatus("HIDDEN");
        } else if ("HIDDEN".equalsIgnoreCase(post.getStatus()) || "DRAFT".equalsIgnoreCase(post.getStatus())) {
            post.setStatus("PUBLISHED");
            if (post.getPublishedAt() == null) post.setPublishedAt(LocalDateTime.now());
        }
        return postRepository.save(post);
    }

    @Transactional
    public void softDeletePost(Long id, String requesterUsername, boolean isAdmin) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        if (!isAdmin && !post.getAuthorUsername().equalsIgnoreCase(requesterUsername)) {
            throw new SecurityException("Bạn không có quyền xóa bài viết của người khác");
        }
        post.setValidFlag(2);
        postRepository.save(post);
    }

    @Transactional(readOnly = true)
    public Map<String, Object> getAnalytics() {
        List<BlogPost> all = postRepository.findAll();
        long published = all.stream().filter(p -> "PUBLISHED".equalsIgnoreCase(p.getStatus())).count();
        long pendingReview = all.stream().filter(p -> "PENDING_REVIEW".equalsIgnoreCase(p.getStatus())).count();
        long pendingPayment = all.stream().filter(p -> "PENDING_PAYMENT".equalsIgnoreCase(p.getStatus())).count();
        long drafts = all.stream().filter(p -> "DRAFT".equalsIgnoreCase(p.getStatus())).count();
        long rejected = all.stream().filter(p -> "REJECTED".equalsIgnoreCase(p.getStatus())).count();
        long agentPosts = all.stream().filter(p -> "AGENT".equalsIgnoreCase(p.getAuthorRole())).count();
        long totalViews = all.stream().mapToLong(p -> p.getViewCount() != null ? p.getViewCount() : 0L).sum();
        BigDecimal paidRevenue = all.stream()
                .filter(p -> "PAID".equalsIgnoreCase(p.getPaymentStatus()))
                .map(p -> p.getFeeAmount() != null ? p.getFeeAmount() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalPosts", all.size());
        stats.put("publishedCount", published);
        stats.put("pendingReviewCount", pendingReview);
        stats.put("pendingPaymentCount", pendingPayment);
        stats.put("draftCount", drafts);
        stats.put("rejectedCount", rejected);
        stats.put("agentPostsCount", agentPosts);
        stats.put("totalViews", totalViews);
        stats.put("paidRevenueVnd", paidRevenue);
        return stats;
    }

    // =========================================================================
    // 4. AGENT PORTAL: DRAFT, PAID SUBMISSION (VIETQR), REVIEW WORKFLOW
    // =========================================================================

    @Transactional(readOnly = true)
    public List<BlogPost> listAgentPosts(String username) {
        if (username == null || username.isBlank()) return Collections.emptyList();
        return postRepository.findByAuthorUsernameOrderByCreatedAtDesc(username.trim());
    }

    @Transactional
    public BlogPost createAgentDraft(Map<String, Object> body, String agentUsername, String agentDisplayName) {
        String title = requireNonBlank(body.get("title"), "Tiêu đề bài viết không được để trống");
        BlogPricingConfig cfg = getOrCreateConfig();

        String pkgCode = defaultIfBlank(body.get("packageCode"), "STANDARD_POST").toUpperCase(Locale.ROOT);
        Map<String, Object> pkg = resolvePackage(cfg, pkgCode);
        BigDecimal fee = new BigDecimal(String.valueOf(pkg.getOrDefault("priceVnd", cfg.getStandardPostFeeVnd())));
        boolean featured = Boolean.parseBoolean(String.valueOf(pkg.getOrDefault("featured", false)));

        String blocksJson = extractJsonField(body, "blocksJson", "blocks", "[]");
        String themeConfigJson = extractJsonField(body, "themeConfigJson", "themeConfig", "{}");

        BlogPost post = BlogPost.builder()
                .slug(generateUniqueSlug(title, null))
                .title(title)
                .summary(safeStr(body.get("summary")))
                .coverImageUrl(safeStr(body.get("coverImageUrl")))
                .category(defaultIfBlank(body.get("category"), "PARTNER_SPOTLIGHT").toUpperCase(Locale.ROOT))
                .tags(safeStr(body.get("tags")))
                .blocksJson(blocksJson)
                .themeConfigJson(themeConfigJson)
                .authorUsername(agentUsername)
                .authorName(defaultIfBlank(body.get("authorName"), defaultIfBlank(agentDisplayName, agentUsername)))
                .authorRole("AGENT")
                .propertyId(body.get("propertyId") != null && !String.valueOf(body.get("propertyId")).isBlank()
                        ? Long.valueOf(String.valueOf(body.get("propertyId"))) : null)
                .propertyName(safeStr(body.get("propertyName")))
                .city(safeStr(body.get("city")))
                .status("DRAFT")
                .isFeatured(featured)
                .isPaidPost(Boolean.TRUE.equals(cfg.getRequireAgentPayment()))
                .packageCode(String.valueOf(pkg.getOrDefault("code", pkgCode)))
                .packageName(String.valueOf(pkg.getOrDefault("name", "Gói Đăng Bài Tiêu Chuẩn")))
                .feeAmount(Boolean.TRUE.equals(cfg.getRequireAgentPayment()) ? fee : BigDecimal.ZERO)
                .paymentStatus(Boolean.TRUE.equals(cfg.getRequireAgentPayment()) ? "UNPAID" : "FREE_ADMIN")
                .readTimeMinutes(estimateReadTime(title, safeStr(body.get("summary")), blocksJson))
                .validFlag(1)
                .build();
        return postRepository.save(post);
    }

    @Transactional
    public BlogPost updateAgentPost(Long id, Map<String, Object> body, String agentUsername) {
        BlogPost existing = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        if (!existing.getAuthorUsername().equalsIgnoreCase(agentUsername)) {
            throw new SecurityException("Bạn chỉ được chỉnh sửa bài viết do chính bạn tạo");
        }
        if ("PUBLISHED".equalsIgnoreCase(existing.getStatus())) {
            throw new IllegalStateException("Bài viết đã xuất bản không thể tự chỉnh sửa trực tiếp. Vui lòng liên hệ Admin.");
        }
        applyEditableFields(existing, body);
        if (body.get("packageCode") != null && !"PAID".equalsIgnoreCase(existing.getPaymentStatus())) {
            BlogPricingConfig cfg = getOrCreateConfig();
            String pkgCode = String.valueOf(body.get("packageCode")).trim().toUpperCase(Locale.ROOT);
            Map<String, Object> pkg = resolvePackage(cfg, pkgCode);
            existing.setPackageCode(String.valueOf(pkg.getOrDefault("code", pkgCode)));
            existing.setPackageName(String.valueOf(pkg.getOrDefault("name", "Gói Đăng Bài")));
            existing.setFeeAmount(new BigDecimal(String.valueOf(pkg.getOrDefault("priceVnd", cfg.getStandardPostFeeVnd()))));
            existing.setIsFeatured(Boolean.parseBoolean(String.valueOf(pkg.getOrDefault("featured", false))));
        }
        existing.setReadTimeMinutes(estimateReadTime(existing.getTitle(), existing.getSummary(), existing.getBlocksJson()));
        return postRepository.save(existing);
    }

    /**
     * Step 1 for Agent: Lock chosen package, calculate fee from dynamic config, generate VietQR order for Online Payment.
     */
    @Transactional
    public BlogPost initiateAgentPayment(Long id, String packageCode, String agentUsername) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        if (!post.getAuthorUsername().equalsIgnoreCase(agentUsername)) {
            throw new SecurityException("Bạn không có quyền thanh toán cho bài viết này");
        }

        BlogPricingConfig cfg = getOrCreateConfig();
        String chosenCode = (packageCode != null && !packageCode.isBlank())
                ? packageCode.trim().toUpperCase(Locale.ROOT)
                : defaultIfBlank(post.getPackageCode(), "STANDARD_POST");

        Map<String, Object> pkg = resolvePackage(cfg, chosenCode);
        BigDecimal fee = new BigDecimal(String.valueOf(pkg.getOrDefault("priceVnd", cfg.getStandardPostFeeVnd())));
        boolean featured = Boolean.parseBoolean(String.valueOf(pkg.getOrDefault("featured", false)));

        post.setPackageCode(String.valueOf(pkg.getOrDefault("code", chosenCode)));
        post.setPackageName(String.valueOf(pkg.getOrDefault("name", "Gói Đăng Bài Tiêu Chuẩn")));
        post.setIsFeatured(featured);
        post.setFeeAmount(fee);
        post.setIsPaidPost(Boolean.TRUE.equals(cfg.getRequireAgentPayment()) && fee.compareTo(BigDecimal.ZERO) > 0);

        // If already paid (e.g., rejected & resubmitting after edit), go straight to PENDING_REVIEW
        if ("PAID".equalsIgnoreCase(post.getPaymentStatus()) || !Boolean.TRUE.equals(post.getIsPaidPost())) {
            post.setStatus("PENDING_REVIEW");
            post.setRejectionReason(null);
            BlogPost saved = postRepository.save(post);
            notifyAdminsNewSubmission(saved);
            return saved;
        }

        String orderCode = "BLOG" + post.getId() + "T" + (System.currentTimeMillis() % 1_000_000);
        String qrUrl = buildVietQrUrl(cfg, fee.longValue(), orderCode);

        post.setPaymentOrderCode(orderCode);
        post.setPaymentQrUrl(qrUrl);
        post.setPaymentStatus("UNPAID");
        post.setStatus("PENDING_PAYMENT");
        post.setRejectionReason(null);
        return postRepository.save(post);
    }

    /**
     * Step 2 for Agent: Submit Online transfer reference -> Moves to PENDING_REVIEW & notifies Admin realtime!
     */
    @Transactional
    public BlogPost submitAgentPaymentForReview(Long id, String paymentReference, String agentUsername) {
        BlogPost post = postRepository.findById(id)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy bài viết #" + id));
        if (!post.getAuthorUsername().equalsIgnoreCase(agentUsername)) {
            throw new SecurityException("Bạn không có quyền gửi duyệt bài viết này");
        }
        String ref = (paymentReference != null && !paymentReference.isBlank())
                ? paymentReference.trim()
                : defaultIfBlank(post.getPaymentOrderCode(), "ONLINE-" + post.getId());

        post.setPaymentReference(ref);
        post.setPaymentStatus("WAITING_VERIFY");
        post.setPaidAt(LocalDateTime.now());
        post.setStatus("PENDING_REVIEW");
        post.setRejectionReason(null);
        BlogPost saved = postRepository.save(post);

        notifyAdminsNewSubmission(saved);
        return saved;
    }

    // =========================================================================
    // 5. MEDIA UPLOAD & SERVE (IMAGES FOR COVER & DYNAMIC BLOCKS)
    // =========================================================================

    public Map<String, Object> uploadImage(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn tệp ảnh để tải lên");
        }
        String contentType = file.getContentType() != null ? file.getContentType().toLowerCase(Locale.ROOT) : "";
        if (!contentType.startsWith("image/")) {
            throw new IllegalArgumentException("Chỉ hỗ trợ tệp hình ảnh (JPG, PNG, WEBP, GIF)");
        }
        Path root = Paths.get(uploadDir);
        Files.createDirectories(root);

        String orig = file.getOriginalFilename() != null ? file.getOriginalFilename() : "image.jpg";
        String ext = ".jpg";
        int dot = orig.lastIndexOf('.');
        if (dot >= 0 && dot < orig.length() - 1) {
            String candidate = orig.substring(dot).toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9.]", "");
            if (candidate.length() >= 2 && candidate.length() <= 6) ext = candidate;
        }
        String filename = "blog-" + System.currentTimeMillis() + "-" + UUID.randomUUID().toString().substring(0, 8) + ext;
        Path dest = root.resolve(filename).normalize();
        Files.copy(file.getInputStream(), dest, StandardCopyOption.REPLACE_EXISTING);

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("filename", filename);
        res.put("url", "/api/v1/blog/media/" + filename);
        res.put("size", file.getSize());
        res.put("contentType", contentType);
        return res;
    }

    public Path resolveMediaPath(String filename) {
        String safe = Paths.get(filename).getFileName().toString();
        return Paths.get(uploadDir).resolve(safe).normalize();
    }

    // =========================================================================
    // HELPERS
    // =========================================================================

    private void applyEditableFields(BlogPost existing, Map<String, Object> body) {
        if (body.get("title") != null && !String.valueOf(body.get("title")).isBlank()) {
            String newTitle = String.valueOf(body.get("title")).trim();
            if (!newTitle.equals(existing.getTitle()) && !"PUBLISHED".equalsIgnoreCase(existing.getStatus())) {
                existing.setSlug(generateUniqueSlug(newTitle, existing.getId()));
            }
            existing.setTitle(newTitle);
        }
        if (body.containsKey("summary")) existing.setSummary(safeStr(body.get("summary")));
        if (body.containsKey("coverImageUrl")) existing.setCoverImageUrl(safeStr(body.get("coverImageUrl")));
        if (body.get("category") != null && !String.valueOf(body.get("category")).isBlank()) {
            existing.setCategory(String.valueOf(body.get("category")).trim().toUpperCase(Locale.ROOT));
        }
        if (body.containsKey("tags")) existing.setTags(safeStr(body.get("tags")));
        if (body.containsKey("city")) existing.setCity(safeStr(body.get("city")));
        if (body.containsKey("authorName") && body.get("authorName") != null && !String.valueOf(body.get("authorName")).isBlank()) {
            existing.setAuthorName(String.valueOf(body.get("authorName")).trim());
        }
        if (body.containsKey("propertyId")) {
            Object pid = body.get("propertyId");
            existing.setPropertyId(pid != null && !String.valueOf(pid).isBlank() ? Long.valueOf(String.valueOf(pid)) : null);
        }
        if (body.containsKey("propertyName")) existing.setPropertyName(safeStr(body.get("propertyName")));
        if (body.containsKey("blocksJson") || body.containsKey("blocks")) {
            existing.setBlocksJson(extractJsonField(body, "blocksJson", "blocks", existing.getBlocksJson()));
        }
        if (body.containsKey("themeConfigJson") || body.containsKey("themeConfig")) {
            existing.setThemeConfigJson(extractJsonField(body, "themeConfigJson", "themeConfig", existing.getThemeConfigJson()));
        }
    }

    private Map<String, Object> resolvePackage(BlogPricingConfig cfg, String code) {
        try {
            List<Map<String, Object>> pkgs = objectMapper.readValue(
                    cfg.getPackagesJson() != null ? cfg.getPackagesJson() : DEFAULT_PACKAGES_JSON,
                    new TypeReference<>() {}
            );
            for (Map<String, Object> p : pkgs) {
                if (code.equalsIgnoreCase(String.valueOf(p.get("code")))) {
                    return p;
                }
            }
            if (!pkgs.isEmpty()) return pkgs.get(0);
        } catch (Exception ignored) {
        }
        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("code", "STANDARD_POST");
        fallback.put("name", "Gói Đăng Bài Tiêu Chuẩn");
        fallback.put("priceVnd", cfg.getStandardPostFeeVnd());
        fallback.put("featured", false);
        return fallback;
    }

    private String buildVietQrUrl(BlogPricingConfig cfg, long amountVnd, String addInfo) {
        try {
            String bankId = defaultIfBlank(cfg.getBankId(), "MB");
            String acc = defaultIfBlank(cfg.getBankAccount(), "0988686888");
            String holder = URLEncoder.encode(defaultIfBlank(cfg.getBankHolder(), "CONG TY SMARTSTAY OTA"), StandardCharsets.UTF_8);
            String info = URLEncoder.encode(addInfo, StandardCharsets.UTF_8);
            return "https://img.vietqr.io/image/" + bankId + "-" + acc + "-compact2.png?amount=" + amountVnd
                    + "&addInfo=" + info + "&accountName=" + holder;
        } catch (Exception e) {
            return "";
        }
    }

    private void notifyAdminsNewSubmission(BlogPost post) {
        String msg = "Đối tác @" + post.getAuthorUsername()
                + " vừa thanh toán phí (" + (post.getFeeAmount() != null ? post.getFeeAmount().longValue() : 0) + "đ · Mã GD: "
                + safeStr(post.getPaymentReference()) + ") và gửi duyệt bài viết: \"" + post.getTitle() + "\".";
        notifyTarget("admin", "BLOG_PENDING_REVIEW", "Bài viết mới từ Đối tác chờ duyệt", msg, "/admin/blog");
    }

    private void notifyTarget(String username, String type, String title, String message, String targetUrl) {
        if (username == null || username.isBlank()) return;
        try {
            SimpleClientHttpRequestFactory rf = new SimpleClientHttpRequestFactory();
            rf.setConnectTimeout(1500);
            rf.setReadTimeout(2000);
            RestTemplate rt = new RestTemplate(rf);
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);

            Map<String, Object> payload = new LinkedHashMap<>();
            payload.put("username", username);
            payload.put("type", type);
            payload.put("title", title);
            payload.put("message", message);
            payload.put("targetUrl", targetUrl);

            rt.postForEntity(notificationServiceUrl, new HttpEntity<>(payload, headers), String.class);
        } catch (Exception ex) {
            log.debug("[BLOG-NOTIF] Non-blocking notification failure for {}: {}", username, ex.getMessage());
        }
    }

    private String generateUniqueSlug(String title, Long ignoreId) {
        String base = Normalizer.normalize(title, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D')
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-+|-+$", "");
        if (base.isBlank()) base = "tin-tuc-smartstay";
        if (base.length() > 160) base = base.substring(0, 160);

        String candidate = base;
        int suffix = 1;
        while (postRepository.existsBySlug(candidate)) {
            Optional<BlogPost> existing = postRepository.findBySlug(candidate);
            if (existing.isPresent() && ignoreId != null && ignoreId.equals(existing.get().getId())) {
                break;
            }
            candidate = base + "-" + (++suffix);
        }
        return candidate;
    }

    private String extractJsonField(Map<String, Object> body, String strKey, String objKey, String fallback) {
        if (body.get(strKey) != null) return String.valueOf(body.get(strKey));
        if (body.get(objKey) != null) {
            try {
                return objectMapper.writeValueAsString(body.get(objKey));
            } catch (Exception ignored) {
            }
        }
        return fallback != null ? fallback : "[]";
    }

    private int estimateReadTime(String title, String summary, String blocksJson) {
        String combined = safeStr(title) + " " + safeStr(summary) + " " + safeStr(blocksJson).replaceAll("<[^>]+>", " ");
        int words = combined.trim().isEmpty() ? 0 : combined.trim().split("\\s+").length;
        return Math.max(1, Math.min(30, (int) Math.ceil(words / 220.0)));
    }

    private String requireNonBlank(Object val, String err) {
        String s = val != null ? String.valueOf(val).trim() : "";
        if (s.isEmpty()) throw new IllegalArgumentException(err);
        return s;
    }

    private String defaultIfBlank(Object val, String fallback) {
        String s = val != null ? String.valueOf(val).trim() : "";
        return s.isEmpty() ? fallback : s;
    }

    private String safeStr(Object val) {
        return val != null ? String.valueOf(val).trim() : "";
    }
}
