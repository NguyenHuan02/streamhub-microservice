package com.ecomer.usermanagement.config;

import com.ecomer.usermanagement.entity.ApiEndpointPermission;
import com.ecomer.usermanagement.entity.PlatformRoleConfig;
import com.ecomer.usermanagement.repository.ApiEndpointPermissionRepository;
import com.ecomer.usermanagement.repository.PlatformRoleConfigRepository;
import com.ecomer.usermanagement.service.RbacCacheSyncPublisher;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * Idempotent DB initializer for 100% dynamic RBAC.
 * - Seeds missing platform_role_configs (including USER & PENDING_AGENT) without overwriting admin edits.
 * - Seeds missing api_endpoint_permissions across ALL microservices using exact AntPathMatcher patterns.
 * - Triggers Gateway/downstream RBAC cache refresh on startup.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class RbacDataInitializer implements CommandLineRunner {

    private final ApiEndpointPermissionRepository endpointRepository;
    private final PlatformRoleConfigRepository platformRoleRepository;
    private final RbacCacheSyncPublisher syncPublisher;

    @Override
    @Transactional(rollbackFor = Throwable.class)
    public void run(String... args) {
        int seededPlatformRoles = seedPlatformRolesIfMissing();
        int seededEndpoints = seedEndpointPermissionsIfMissing();
        log.info("[RBAC-INIT] Startup check complete: +{} platform roles, +{} endpoint rules (total endpoints={})",
                seededPlatformRoles, seededEndpoints, endpointRepository.count());
        syncPublisher.bumpVersionAndNotify("startup-init");
    }

    private int seedPlatformRolesIfMissing() {
        List<PlatformRoleConfig> defaults = List.of(
                PlatformRoleConfig.builder()
                        .roleCode("SUPER_ADMIN")
                        .roleName("Super Admin (Chủ Sàn)")
                        .category("PLATFORM").scope("ALL")
                        .description("Toàn quyền tối cao trên toàn bộ platform")
                        .color("#fbbf24").icon("fa-crown")
                        .permissions("*")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("SYSTEM_ADMIN")
                        .roleName("System Admin (Quản Trị Kỹ Thuật)")
                        .category("PLATFORM").scope("ALL")
                        .description("Quản trị hạ tầng, tài khoản, phân quyền RBAC, AI Engine, Finder Logs và Audit Log")
                        .color("#818cf8").icon("fa-server")
                        .permissions("USER_FULL,AGENT_FULL,PROPERTY_VIEW,ROOM_VIEW,BOOKING_VIEW,REPORT_VIEW,AUDIT_LOG_FULL,SYSTEM_CONFIG_FULL,AI_ENGINE_FULL,SYSTEM_FINDER_FULL,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_DELETE")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("CONTENT_ADMIN")
                        .roleName("Content Admin (Quản Trị Nội Dung Sàn)")
                        .category("PLATFORM").scope("ALL")
                        .description("Kiểm duyệt phòng, đánh giá, khuyến mãi VIP/Campaign, banner CMS và quản lý địa danh")
                        .color("#38bdf8").icon("fa-photo-film")
                        .permissions("USER_VIEW,AGENT_VIEW,PROPERTY_FULL,ROOM_FULL,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_DELETE,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,MARKETPLACE_VIEW,ROOM_MARKETPLACE_POST,MARKETPLACE_EDIT,MARKETPLACE_DELETE,AMENITY_MANAGE,CMS_FULL,BLOG_FULL,REVIEW_FULL,PROMOTION_FULL,VIP_LOYALTY_VIEW,LOCATION_FULL,REPORT_VIEW")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("FINANCE_ADMIN")
                        .roleName("Finance Admin (Quản Trị Tài Chính Sàn)")
                        .category("PLATFORM").scope("ALL")
                        .description("Quản lý doanh thu sàn, quyết toán Payout, đối soát hoàn tiền Online, duyệt gói VIP và hoa hồng")
                        .color("#34d399").icon("fa-wallet")
                        .permissions("USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,FINANCE_VIEW,PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,VIP_LOYALTY_FULL,SUPPORT_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("BOOKING_ADMIN")
                        .roleName("Booking Admin (Quản Trị Đặt Phòng Sàn)")
                        .category("PLATFORM").scope("ALL")
                        .description("Điều phối đơn đặt phòng trên toàn sàn, hỗ trợ hoàn hủy và xử lý khiếu nại phòng")
                        .color("#f472b6").icon("fa-calendar-check")
                        .permissions("USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,ROOM_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,CUSTOMER_VIEW,PAYMENT_VIEW,SUPPORT_VIEW,REPORT_VIEW")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("REPORT_ADMIN")
                        .roleName("Report Admin (Chuyên Viên Phân Tích Dữ Liệu)")
                        .category("PLATFORM").scope("ALL")
                        .description("Xem và xuất báo cáo thống kê toàn sàn, doanh thu và hiệu suất đối tác")
                        .color("#a78bfa").icon("fa-chart-pie")
                        .permissions("USER_VIEW,AGENT_VIEW,PROPERTY_VIEW,BOOKING_VIEW,COMMISSION_VIEW,SETTLEMENT_VIEW,VIP_LOYALTY_VIEW,REPORT_FULL,ANALYTICS_VIEW,ANALYTICS_EXPORT")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("SUPPORT_ADMIN")
                        .roleName("Support Admin (Chăm Sóc Khách Hàng & Khiếu Nại)")
                        .category("PLATFORM").scope("ALL")
                        .description("Trực chat CSKH realtime, xác minh khiếu nại phòng, phê duyệt hoàn tiền 100% Online và hỗ trợ tài khoản")
                        .color("#2dd4bf").icon("fa-headset")
                        .permissions("USER_FULL,AGENT_VIEW,PROPERTY_VIEW,BOOKING_FULL,BOOKING_VIEW,BOOKING_EDIT,CUSTOMER_VIEW,CUSTOMER_EDIT,SUPPORT_FULL,REVIEW_FULL,VIP_LOYALTY_VIEW,REPORT_VIEW")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("USER")
                        .roleName("Khách Hàng (Storefront User)")
                        .category("CUSTOMER").scope("PERSONAL")
                        .description("Khách đặt phòng trên sàn SmartStay: xem phòng, tạo thông tin đặt phòng và thanh toán")
                        .color("#94a3b8").icon("fa-user")
                        .permissions("ROOM_VIEW,BOOKING_CREATE,BOOKING_VIEW,CUSTOMER_CREATE")
                        .build(),
                PlatformRoleConfig.builder()
                        .roleCode("PENDING_AGENT")
                        .roleName("Chủ Cơ Sở Chờ Duyệt")
                        .category("CUSTOMER").scope("PERSONAL")
                        .description("Người dùng đang đăng ký trở thành Chủ Cơ Sở (Host)")
                        .color("#f59e0b").icon("fa-hourglass-half")
                        .permissions("ROOM_VIEW,BOOKING_CREATE,BOOKING_VIEW,CUSTOMER_CREATE,PROPERTY_CREATE,AMENITY_MANAGE")
                        .build()
        );

        int inserted = 0;
        for (PlatformRoleConfig cfg : defaults) {
            if (platformRoleRepository.findByRoleCodeIgnoreCase(cfg.getRoleCode()).isEmpty()) {
                platformRoleRepository.save(cfg);
                inserted++;
            }
        }
        return inserted;
    }

    private int seedEndpointPermissionsIfMissing() {
        List<ApiEndpointPermission> rules = List.of(
                // ============================================================
                // PRODUCT SERVICE — PUBLIC STOREFRONT
                // ============================================================
                ep("GET",    "/stay-manager/properties",                         "PUBLIC", null, "product-service", "Danh sách cơ sở lưu trú công khai", true),
                ep("GET",    "/stay-manager/properties/*",                       "PUBLIC", null, "product-service", "Chi tiết cơ sở lưu trú công khai", true),
                ep("GET",    "/stay-manager/properties/*/showcase",              "PUBLIC", null, "product-service", "Trang chi tiết khách sạn & tất cả hạng phòng đang đăng bán", true),
                ep("GET",    "/stay-manager/marketplace-listings",               "PUBLIC", null, "product-service", "Danh sách phòng đăng bán công khai", true),
                ep("GET",    "/stay-manager/marketplace-listings/*",             "PUBLIC", null, "product-service", "Chi tiết tin đăng bán công khai", true),
                ep("GET",    "/marketplace-listings",                            "PUBLIC", null, "product-service", "Danh sách đăng bán công khai (legacy path)", true),
                ep("GET",    "/marketplace-listings/*",                          "PUBLIC", null, "product-service", "Chi tiết đăng bán công khai (legacy path)", true),
                ep("GET",    "/stay-manager/amenities",                          "PUBLIC", null, "product-service", "Danh sách tiện ích công khai", true),
                ep("GET",    "/stay-manager/amenities/*",                        "PUBLIC", null, "product-service", "Chi tiết tiện ích công khai", true),
                ep("GET",    "/stay-manager/home-feed",                          "PUBLIC", null, "product-service", "SmartRank v2.0 Curated Homepage Feed", true),
                ep("POST",   "/stay-manager/ai-concierge/chat",                  "PUBLIC", null, "product-service", "SmartStay Ask AI — Chat tìm phòng theo mô tả tự nhiên", true),
                ep("GET",    "/stay-manager/ai-concierge/status",                "PUBLIC", null, "product-service", "SmartStay Ask AI — Trạng thái AI Engine công khai", true),
                ep("GET",    "/stay-manager/ai-concierge/admin/config",          "SYSTEM_CONFIG_FULL", null, "product-service", "Admin xem cấu hình AI Engine (Ollama / Gemini)", false),
                ep("PUT",    "/stay-manager/ai-concierge/admin/config",          "SYSTEM_CONFIG_FULL", null, "product-service", "Admin chuyển đổi & cấu hình AI Engine (Ollama / Gemini)", false),
                ep("POST",   "/stay-manager/ai-concierge/admin/test",            "SYSTEM_CONFIG_FULL", null, "product-service", "Admin kiểm tra kết nối AI Engine (Ollama / Gemini)", false),
                ep("POST",   "/stay-manager/ai-concierge/admin/ollama/start",    "SYSTEM_CONFIG_FULL", null, "product-service", "Admin bật Ollama Local Server", false),
                ep("POST",   "/stay-manager/ai-concierge/admin/ollama/stop",     "SYSTEM_CONFIG_FULL", null, "ai-service", "Admin tắt Ollama Local Server giải phóng RAM", false),
                ep("POST",   "/stay-manager/ai-concierge/admin/gemini/sync-models", "SYSTEM_CONFIG_FULL", null, "ai-service", "Admin đồng bộ danh sách model trực tiếp từ Google Gemini API", false),

                // ============================================================
                // BLOG & EDITORIAL NEWS SERVICE (DEDICATED MICROSERVICE :8090)
                // ============================================================
                ep("GET",    "/blog/health",                                     "PUBLIC", null, "blog-service", "Trạng thái Blog & Editorial Service", true),
                ep("GET",    "/blog/public/posts",                               "PUBLIC", null, "blog-service", "Danh sách tin tức & bài báo công khai trên sàn", true),
                ep("GET",    "/blog/public/posts/*",                             "PUBLIC", null, "blog-service", "Đọc chi tiết bài báo công khai theo slug", true),
                ep("GET",    "/blog/config",                                     "PUBLIC", null, "blog-service", "Cấu hình gói phí đăng bài & danh mục động", true),
                ep("GET",    "/blog/media/*",                                    "PUBLIC", null, "blog-service", "Xem hình ảnh đính kèm trong bài báo", true),
                ep("POST",   "/blog/media/upload",                               "AUTHENTICATED", null, "blog-service", "Tải ảnh bài báo lên máy chủ", false),
                ep("GET",    "/blog/admin/posts",                                "BLOG_VIEW,BLOG_FULL,CMS_VIEW,CMS_FULL", null, "blog-service", "Admin xem toàn bộ danh sách bài báo & hàng chờ duyệt", false),
                ep("GET",    "/blog/admin/analytics",                            "BLOG_VIEW,BLOG_FULL,CMS_VIEW,CMS_FULL", null, "blog-service", "Admin xem thống kê lượt đọc & doanh thu phí đăng bài", false),
                ep("PUT",    "/blog/admin/config",                               "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin cấu hình động phí đăng bài & gói tin tức", false),
                ep("POST",   "/blog/admin/posts",                                "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin tạo & xuất bản bài báo mới", false),
                ep("PUT",    "/blog/admin/posts/*",                              "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin chỉnh sửa bài báo", false),
                ep("PUT",    "/blog/admin/posts/*/approve",                      "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin phê duyệt bài báo trả phí của Agent", false),
                ep("PUT",    "/blog/admin/posts/*/reject",                       "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin từ chối bài báo của Agent kèm lý do", false),
                ep("PUT",    "/blog/admin/posts/*/toggle-featured",              "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin ghim/bỏ ghim bài viết nổi bật", false),
                ep("PUT",    "/blog/admin/posts/*/toggle-visibility",            "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin ẩn/hiện bài viết trên sàn", false),
                ep("DELETE", "/blog/admin/posts/*",                              "BLOG_FULL,CMS_FULL", null, "blog-service", "Admin xóa mềm bài báo (valid_flag=2)", false),
                ep("GET",    "/blog/agent/posts/my",                             "AUTHENTICATED", null, "blog-service", "Agent xem danh sách bài báo của mình", false),
                ep("POST",   "/blog/agent/posts",                                "AUTHENTICATED", null, "blog-service", "Agent soạn thảo bài báo mới", false),
                ep("PUT",    "/blog/agent/posts/*",                              "AUTHENTICATED", null, "blog-service", "Agent chỉnh sửa bài báo chưa xuất bản", false),
                ep("POST",   "/blog/agent/posts/*/initiate-payment",             "AUTHENTICATED", null, "blog-service", "Agent khởi tạo thanh toán Online VietQR phí đăng bài", false),
                ep("POST",   "/blog/agent/posts/*/submit-review",                "AUTHENTICATED", null, "blog-service", "Agent xác nhận chuyển khoản & gửi bài cho Admin duyệt", false),
                ep("DELETE", "/blog/agent/posts/*",                              "AUTHENTICATED", null, "blog-service", "Agent xóa mềm bài báo của mình", false),

                // ============================================================
                // SUPPORT SERVICE (DEDICATED CSKH MICROSERVICE :8089)
                // ============================================================
                ep("GET",    "/support/health",                                  "PUBLIC", null, "support-service", "Trạng thái dịch vụ CSKH thông minh", true),
                ep("GET",    "/support/stream",                                  "PUBLIC", null, "support-service", "Luồng cập nhật CSKH thời gian thực SSE", true),
                ep("POST",   "/support/tickets",                                 "AUTHENTICATED", null, "support-service", "Khách hàng / Đối tác tạo phiếu CSKH mới", false),
                ep("GET",    "/support/tickets/my",                              "AUTHENTICATED", null, "support-service", "Xem danh sách phiếu CSKH của tôi", false),
                ep("GET",    "/support/tickets",                                 "AUTHENTICATED", null, "support-service", "Admin CSKH xem toàn bộ hàng đợi hỗ trợ", false),
                ep("GET",    "/support/tickets/*",                               "AUTHENTICATED", null, "support-service", "Xem chi tiết hội thoại phiếu CSKH", false),
                ep("POST",   "/support/tickets/*/messages",                      "AUTHENTICATED", null, "support-service", "Gửi tin nhắn trao đổi CSKH", false),
                ep("POST",   "/support/tickets/*/typing",                        "AUTHENTICATED", null, "support-service", "Phát tín hiệu đang nhập tin nhắn CSKH thời gian thực", false),
                ep("POST",   "/support/tickets/*/rate",                          "AUTHENTICATED", null, "support-service", "Khách hàng đánh giá mức độ hài lòng CSAT (1-5 sao)", false),
                ep("PUT",    "/support/tickets/*/assign",                        "AUTHENTICATED", null, "support-service", "Admin nhận xử lý / phân công phiếu CSKH", false),
                ep("PUT",    "/support/tickets/*/status",                        "AUTHENTICATED", null, "support-service", "Admin cập nhật trạng thái / mức ưu tiên phiếu CSKH", false),
                ep("POST",   "/support/tickets/*/ai-suggest",                    "AUTHENTICATED", null, "support-service", "Admin dùng trợ lý gợi ý phản hồi CSKH thông minh", false),
                ep("POST",   "/support/tickets/*/refund-decision",               "AUTHENTICATED", null, "support-service", "Admin CSKH xác minh khiếu nại & phê duyệt hoàn tiền trực tuyến", false),
                ep("POST",   "/support/attachments",                             "AUTHENTICATED", null, "support-service", "Tải ảnh minh chứng khiếu nại / biên lai thanh toán online", false),
                ep("GET",    "/support/attachments/*",                           "PUBLIC", null, "support-service", "Xem ảnh minh chứng đính kèm trong hội thoại CSKH", true),
                ep("DELETE", "/support/tickets/*",                               "AUTHENTICATED", null, "support-service", "Admin ẩn / lưu trữ phiếu CSKH (soft-delete)", false),
                ep("GET",    "/support/analytics",                               "AUTHENTICATED", null, "support-service", "Admin xem thống kê SLA & CSAT chăm sóc khách hàng", false),
                ep("GET",    "/support/macros",                                  "AUTHENTICATED", null, "support-service", "Danh sách mẫu phản hồi nhanh CSKH", false),
                ep("POST",   "/support/macros",                                  "AUTHENTICATED", null, "support-service", "Admin tạo mẫu phản hồi nhanh CSKH", false),
                ep("DELETE", "/support/macros/*",                                "AUTHENTICATED", null, "support-service", "Admin ẩn mẫu phản hồi nhanh CSKH", false),
                ep("GET",    "/stay-manager/availability/search",                "PUBLIC", null, "product-service", "Tìm kiếm khách sạn & loại phòng trống theo ngày", true),
                ep("GET",    "/stay-manager/availability/check",                 "PUBLIC", null, "product-service", "Kiểm tra số phòng trống theo loại phòng & ngày", true),
                ep("GET",    "/stay-manager/public/seasonal-spotlight",          "PUBLIC", null, "product-service", "Gợi ý điểm đến theo mùa thực tế SmartSeason v1.0", true),
                ep("GET",    "/media/images/**",                                 "PUBLIC", null, "product-service", "Xem ảnh công khai", true),
                ep("GET",    "/media/thumbnails/**",                             "PUBLIC", null, "product-service", "Xem ảnh thumbnail công khai", true),
                ep("GET",    "/media/stream/**",                                 "PUBLIC", null, "product-service", "Stream video công khai", true),
                ep("GET",    "/media/videos/**",                                 "PUBLIC", null, "product-service", "Xem video công khai", true),
                ep("GET",    "/media/avatars/**",                                "PUBLIC", null, "product-service", "Xem ảnh đại diện (Avatar) công khai", true),
                ep("POST",   "/media/avatars/upload",                            "AUTHENTICATED", null, "product-service", "Tải ảnh đại diện (Avatar) tài khoản", false),

                // ============================================================
                // PRODUCT SERVICE — PORTAL SHELL & PROPERTIES
                // ============================================================
                ep("GET",    "/stay-manager/portal-bundle",                      "AUTHENTICATED", null, "product-service", "Tải bundle khởi tạo Portal (lọc theo quyền thực tế)", false),
                ep("POST",   "/stay-manager/properties",                         "PROPERTY_CREATE,ROOM_CREATE", null, "product-service", "Tạo cơ sở lưu trú mới", false),
                ep("PUT",    "/stay-manager/properties/*",                       "PROPERTY_EDIT,ROOM_EDIT", null, "product-service", "Cập nhật thông tin cơ sở lưu trú", false),

                // ============================================================
                // PRODUCT SERVICE — ROOM TYPES (HOST_ROOM_TYPES)
                // ============================================================
                ep("GET",    "/stay-manager/room-types",                         "ROOM_TYPE_VIEW",   "HOST_ROOM_TYPES", "product-service", "Xem danh sách loại phòng", false),
                ep("POST",   "/stay-manager/room-types",                         "ROOM_TYPE_CREATE", "HOST_ROOM_TYPES", "product-service", "Tạo loại phòng mới", false),
                ep("PUT",    "/stay-manager/room-types/*",                       "ROOM_TYPE_EDIT",   "HOST_ROOM_TYPES", "product-service", "Cập nhật loại phòng", false),
                ep("DELETE", "/stay-manager/room-types/*",                       "ROOM_TYPE_DELETE", "HOST_ROOM_TYPES", "product-service", "Xóa loại phòng", false),

                // ============================================================
                // PRODUCT SERVICE — ROOMS (HOST_ROOMS)
                // ============================================================
                ep("GET",    "/stay-manager/rooms",                              "ROOM_VIEW",          "HOST_ROOMS", "product-service", "Xem danh sách phòng", false),
                ep("GET",    "/stay-manager/rooms/*",                            "ROOM_VIEW",          "HOST_ROOMS", "product-service", "Xem chi tiết phòng", false),
                ep("POST",   "/stay-manager/rooms",                              "ROOM_CREATE",        "HOST_ROOMS", "product-service", "Tạo phòng mới", false),
                ep("PUT",    "/stay-manager/rooms/*",                            "ROOM_EDIT",          "HOST_ROOMS", "product-service", "Cập nhật thông tin phòng", false),
                ep("PUT",    "/stay-manager/rooms/*/status",                     "ROOM_STATUS_CHANGE", "HOST_ROOMS", "product-service", "Đổi trạng thái buồng phòng", false),
                ep("PATCH",  "/stay-manager/rooms/**",                           "ROOM_STATUS_CHANGE", "HOST_ROOMS", "product-service", "Đổi trạng thái buồng phòng (PATCH)", false),
                ep("DELETE", "/stay-manager/rooms/*",                            "ROOM_DELETE",        "HOST_ROOMS", "product-service", "Xóa phòng", false),

                // ============================================================
                // PRODUCT SERVICE — AMENITIES (HOST_ROOMS)
                // ============================================================
                ep("POST",   "/stay-manager/amenities",                          "AMENITY_MANAGE", "HOST_ROOMS", "product-service", "Thêm tiện ích cơ sở", false),
                ep("POST",   "/stay-manager/amenities/batch",                    "AMENITY_MANAGE", null,         "product-service", "Lưu danh sách tiện ích hàng loạt", false),
                ep("DELETE", "/stay-manager/amenities/*",                        "AMENITY_MANAGE", "HOST_ROOMS", "product-service", "Xóa tiện ích cơ sở", false),

                // ============================================================
                // PRODUCT SERVICE — CUSTOMERS (HOST_CUSTOMERS)
                // ============================================================
                ep("GET",    "/stay-manager/customers",                          "CUSTOMER_VIEW",   "HOST_CUSTOMERS", "product-service", "Xem danh sách khách hàng", false),
                ep("GET",    "/stay-manager/customers/*",                        "CUSTOMER_VIEW",   "HOST_CUSTOMERS", "product-service", "Xem chi tiết khách hàng", false),
                ep("POST",   "/stay-manager/customers",                          "CUSTOMER_CREATE", "HOST_CUSTOMERS", "product-service", "Thêm hồ sơ khách hàng", false),
                ep("PUT",    "/stay-manager/customers/*",                        "CUSTOMER_EDIT",   "HOST_CUSTOMERS", "product-service", "Cập nhật hồ sơ khách hàng", false),
                ep("PUT",    "/stay-manager/customers/*/toggle-police",          "CUSTOMER_POLICE", "HOST_CUSTOMERS", "product-service", "Khai báo tạm trú công an", false),
                ep("DELETE", "/stay-manager/customers/*",                        "CUSTOMER_DELETE", "HOST_CUSTOMERS", "product-service", "Xóa hồ sơ khách hàng", false),

                // ============================================================
                // PRODUCT SERVICE — BOOKINGS (HOST_BOOKINGS)
                // ============================================================
                ep("GET",    "/stay-manager/bookings/my",                        "AUTHENTICATED", null, "product-service", "Khách hàng xem đơn đặt phòng của bản thân", false),
                ep("GET",    "/stay-manager/bookings/vip-monthly-usage",         "AUTHENTICATED", null, "product-service", "Xem số lượt đã dùng ưu đãi VIP trong tháng hiện tại", false),
                ep("POST",   "/stay-manager/bookings/by-room-type",              "AUTHENTICATED", null, "product-service", "Khách hàng đặt phòng theo loại phòng & ngày (tự động gán phòng trống)", false),
                ep("PUT",    "/stay-manager/bookings/*/cancel-my",               "AUTHENTICATED", null, "product-service", "Khách hàng tự hủy đơn đặt phòng của bản thân", false),
                ep("GET",    "/stay-manager/bookings",                           "BOOKING_VIEW", "HOST_BOOKINGS", "product-service", "Xem danh sách đơn đặt phòng", false),
                ep("GET",    "/stay-manager/bookings/*",                         "BOOKING_VIEW", "HOST_BOOKINGS", "product-service", "Xem chi tiết đơn đặt phòng", false),
                ep("POST",   "/stay-manager/bookings",                           "BOOKING_CREATE", "HOST_BOOKINGS", "product-service", "Tạo đơn đặt phòng", false),
                ep("PUT",    "/stay-manager/bookings/*",                         "BOOKING_EDIT,BOOKING_CREATE", "HOST_BOOKINGS", "product-service", "Cập nhật đơn đặt phòng", false),
                ep("PUT",    "/stay-manager/bookings/*/status",                  "BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CREATE,BOOKING_CANCEL", "HOST_BOOKINGS", "product-service", "Đổi trạng thái đơn (check-in/out/hủy)", false),
                ep("PUT",    "/stay-manager/bookings/*/checkin",                 "BOOKING_CHECKIN", "HOST_BOOKINGS", "product-service", "Check-in nhận phòng", false),
                ep("PATCH",  "/stay-manager/bookings/**",                        "BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CREATE", "HOST_BOOKINGS", "product-service", "Cập nhật trạng thái đơn (PATCH)", false),
                ep("DELETE", "/stay-manager/bookings/*",                         "BOOKING_CANCEL", "HOST_BOOKINGS", "product-service", "Hủy / xóa đơn đặt phòng", false),

                // ============================================================
                // PRODUCT SERVICE — SERVICES & MINIBAR (HOST_SERVICES)
                // ============================================================
                ep("GET",    "/stay-manager/services",                           "SERVICE_VIEW",         "HOST_SERVICES", "product-service", "Xem catalog dịch vụ minibar", false),
                ep("GET",    "/stay-manager/services/*",                         "SERVICE_VIEW",         "HOST_SERVICES", "product-service", "Xem chi tiết dịch vụ minibar", false),
                ep("POST",   "/stay-manager/services",                           "SERVICE_ITEM_CREATE",  "HOST_SERVICES", "product-service", "Thêm món vào menu dịch vụ", false),
                ep("PUT",    "/stay-manager/services/*",                         "SERVICE_ITEM_EDIT",    "HOST_SERVICES", "product-service", "Sửa thông tin/giá dịch vụ", false),
                ep("DELETE", "/stay-manager/services/*",                         "SERVICE_ITEM_DELETE",  "HOST_SERVICES", "product-service", "Xóa món khỏi menu dịch vụ", false),
                ep("GET",    "/stay-manager/service-orders",                     "SERVICE_VIEW",         "HOST_SERVICES", "product-service", "Xem lịch sử gọi món dịch vụ", false),
                ep("POST",   "/stay-manager/service-orders",                     "SERVICE_ORDER_CREATE", "HOST_SERVICES", "product-service", "Tạo đơn gọi dịch vụ tại phòng", false),
                ep("POST",   "/stay-manager/service-orders/batch",               "SERVICE_ORDER_CREATE", "HOST_SERVICES", "product-service", "Tạo hàng loạt đơn gọi dịch vụ", false),
                ep("PUT",    "/stay-manager/service-orders/*/status",            "SERVICE_ORDER_CREATE,SERVICE_ITEM_EDIT", "HOST_SERVICES", "product-service", "Cập nhật trạng thái order dịch vụ", false),

                // ============================================================
                // PRODUCT SERVICE — MARKETPLACE LISTINGS (HOST_MARKETPLACE)
                // ============================================================
                ep("POST",   "/stay-manager/marketplace-listings",               "ROOM_MARKETPLACE_POST", "HOST_MARKETPLACE", "product-service", "Đăng phòng lên sàn SmartStay", false),
                ep("PUT",    "/stay-manager/marketplace-listings/*",             "MARKETPLACE_EDIT",      "HOST_MARKETPLACE", "product-service", "Sửa tin đăng bán trên sàn", false),
                ep("PUT",    "/stay-manager/marketplace-listings/*/toggle-online","MARKETPLACE_EDIT",     "HOST_MARKETPLACE", "product-service", "Bật/tắt hiển thị tin đăng sàn", false),
                ep("PUT",    "/stay-manager/marketplace-listings/*/boost",       "MARKETPLACE_EDIT",      "HOST_MARKETPLACE", "product-service", "Đẩy top tin đăng sàn", false),
                ep("DELETE", "/stay-manager/marketplace-listings/*",             "MARKETPLACE_DELETE",    "HOST_MARKETPLACE", "product-service", "Gỡ/xóa tin đăng trên sàn", false),
                ep("POST",   "/marketplace-listings",                            "ROOM_MARKETPLACE_POST", "HOST_MARKETPLACE", "product-service", "Đăng phòng lên sàn (legacy path)", false),
                ep("PUT",    "/marketplace-listings/*",                          "MARKETPLACE_EDIT",      "HOST_MARKETPLACE", "product-service", "Sửa tin đăng sàn (legacy path)", false),
                ep("DELETE", "/marketplace-listings/*",                          "MARKETPLACE_DELETE",    "HOST_MARKETPLACE", "product-service", "Xóa tin đăng sàn (legacy path)", false),

                // ============================================================
                // PRODUCT SERVICE — PRICING & VOUCHERS (HOST_PRICING)
                // ============================================================
                ep("GET",    "/stay-manager/vouchers",                           "PRICING_VIEW",           "HOST_PRICING", "product-service", "Xem danh sách mã giảm giá", false),
                ep("POST",   "/stay-manager/vouchers",                           "PRICING_VOUCHER_CREATE,PROMO_FULL", "HOST_PRICING", "product-service", "Tạo mã giảm giá mới", false),
                ep("PUT",    "/stay-manager/vouchers/*",                         "PROMO_FULL,PRICING_VOUCHER_CREATE,PRICING_EDIT,SYSTEM_CONFIG_FULL", null, "product-service", "Cập nhật chiến dịch khuyến mãi & phạm vi địa lý", false),
                ep("DELETE", "/stay-manager/vouchers/*",                         "PRICING_VOUCHER_DELETE,PROMO_FULL", "HOST_PRICING", "product-service", "Xóa mã giảm giá", false),
                ep("GET",    "/stay-manager/pricing-rules",                      "PRICING_VIEW",           "HOST_PRICING", "product-service", "Xem quy tắc giá linh hoạt", false),
                ep("PUT",    "/stay-manager/pricing-rules/*",                    "PRICING_RULE_UPDATE",    "HOST_PRICING", "product-service", "Cập nhật quy tắc giá linh hoạt", false),

                // ============================================================
                // PRODUCT SERVICE — FINANCIAL LEDGER (HOST_LEDGER)
                // ============================================================
                ep("GET",    "/stay-manager/transactions",                       "FINANCE_VIEW",                                 "HOST_LEDGER", "product-service", "Xem sổ quỹ thu/chi", false),
                ep("POST",   "/stay-manager/transactions",                       "FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE","HOST_LEDGER", "product-service", "Tạo phiếu thu / phiếu chi", false),
                ep("DELETE", "/stay-manager/transactions/*",                     "FINANCE_DELETE",                               "HOST_LEDGER", "product-service", "Xóa giao dịch sổ quỹ", false),

                // ============================================================
                // PRODUCT SERVICE — LEASES (HOST_LEASES)
                // ============================================================
                ep("GET",    "/stay-manager/leases",                             "LEASE_VIEW",                "HOST_LEASES", "product-service", "Xem danh sách hợp đồng thuê", false),
                ep("POST",   "/stay-manager/leases",                             "LEASE_CREATE",              "HOST_LEASES", "product-service", "Tạo hợp đồng thuê mới", false),
                ep("PUT",    "/stay-manager/leases/*",                           "LEASE_CREATE,LEASE_DELETE", "HOST_LEASES", "product-service", "Cập nhật hợp đồng thuê", false),
                ep("PUT",    "/stay-manager/leases/*/status",                    "LEASE_CREATE,LEASE_DELETE", "HOST_LEASES", "product-service", "Thanh lý / đổi trạng thái hợp đồng thuê", false),
                ep("DELETE", "/stay-manager/leases/*",                           "LEASE_DELETE",              "HOST_LEASES", "product-service", "Xóa hợp đồng thuê", false),

                // ============================================================
                // PRODUCT SERVICE — MAINTENANCE & HOUSEKEEPING (HOST_HOUSEKEEPING)
                // ============================================================
                ep("GET",    "/stay-manager/housekeeping",                       "HOUSEKEEPING_VIEW",                     "HOST_HOUSEKEEPING", "product-service", "Xem danh sách nhiệm vụ dọn phòng", false),
                ep("POST",   "/stay-manager/housekeeping",                       "HOUSEKEEPING_DONE,MAINTENANCE_CREATE",  "HOST_HOUSEKEEPING", "product-service", "Tạo lệnh dọn phòng mới", false),
                ep("PUT",    "/stay-manager/housekeeping/*/status",              "HOUSEKEEPING_DONE",                     "HOST_HOUSEKEEPING", "product-service", "Cập nhật trạng thái dọn phòng", false),
                ep("PUT",    "/stay-manager/housekeeping/*",                     "HOUSEKEEPING_DONE",                     "HOST_HOUSEKEEPING", "product-service", "Cập nhật chi tiết nhiệm vụ buồng phòng", false),
                ep("DELETE", "/stay-manager/housekeeping/*",                     "HOUSEKEEPING_DONE",                     "HOST_HOUSEKEEPING", "product-service", "Xóa nhiệm vụ dọn phòng", false),
                ep("GET",    "/stay-manager/maintenance-tickets",                "HOUSEKEEPING_VIEW",                     "HOST_HOUSEKEEPING", "product-service", "Xem phiếu bảo trì / buồng phòng", false),
                ep("POST",   "/stay-manager/maintenance-tickets",                "MAINTENANCE_CREATE",                    "HOST_HOUSEKEEPING", "product-service", "Tạo phiếu báo hỏng / bảo trì", false),
                ep("PUT",    "/stay-manager/maintenance-tickets/*/status",       "MAINTENANCE_RESOLVE,HOUSEKEEPING_DONE", "HOST_HOUSEKEEPING", "product-service", "Cập nhật trạng thái phiếu bảo trì", false),
                ep("PUT",    "/stay-manager/maintenance-tickets/*",              "MAINTENANCE_RESOLVE",                   "HOST_HOUSEKEEPING", "product-service", "Cập nhật phiếu bảo trì", false),
                ep("DELETE", "/stay-manager/maintenance-tickets/*",              "MAINTENANCE_RESOLVE,HOUSEKEEPING_DONE", "HOST_HOUSEKEEPING", "product-service", "Xóa phiếu bảo trì", false),
                ep("PATCH",  "/stay-manager/maintenance-tickets/**",             "HOUSEKEEPING_DONE",                     "HOST_HOUSEKEEPING", "product-service", "Hoàn tất dọn phòng (PATCH)", false),

                // ============================================================
                // PRODUCT SERVICE — INVOICES & ANALYTICS
                // ============================================================
                ep("GET",    "/stay-manager/invoices",                           "BOOKING_VIEW,FINANCE_VIEW",               null, "product-service", "Xem danh sách hóa đơn", false),
                ep("POST",   "/stay-manager/invoices",                           "BOOKING_CHECKOUT,FINANCE_RECEIPT_CREATE", null, "product-service", "Xuất hóa đơn / checkout", false),
                ep("GET",    "/stay-manager/analytics",                          "ANALYTICS_VIEW",                          "HOST_DASHBOARD_ANALYTICS", "product-service", "Xem báo cáo thống kê", false),
                ep("GET",    "/stay-manager/analytics/export",                   "ANALYTICS_EXPORT",                        "HOST_DASHBOARD_ANALYTICS", "product-service", "Xuất file báo cáo thống kê", false),

                // ============================================================
                // PRODUCT SERVICE — MEDIA UPLOAD
                // ============================================================
                ep("POST",   "/media/images/upload",                             "ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL", null, "product-service", "Tải ảnh phòng / cơ sở lên server", false),
                ep("POST",   "/media/thumbnails/upload",                         "ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,PROPERTY_CREATE,CMS_FULL", null, "product-service", "Tải ảnh thumbnail lên server", false),
                ep("POST",   "/media/videos/upload",                             "ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,CMS_FULL", null, "product-service", "Tải video tour phòng lên server", false),
                ep("POST",   "/media/upload",                                    "ROOM_MARKETPLACE_POST,ROOM_CREATE,ROOM_EDIT,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,MARKETPLACE_EDIT,CMS_FULL", null, "product-service", "Tải file media lên server", false),

                // ============================================================
                // PRODUCT SERVICE — AUTOMATION CONFIG & AUDIT LOGS
                // ============================================================
                ep("GET",    "/stay-manager/properties/*/automation-config",     "PUBLIC", null, "product-service", "Xem khung giờ Check-in/Check-out của cơ sở", true),
                ep("GET",    "/stay-manager/destinations",                       "PUBLIC", null, "product-service", "Danh sách ảnh & slogan các tỉnh/thành trên toàn quốc", true),
                ep("POST",   "/stay-manager/destinations",                       "LOCATION_FULL,CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Admin thêm địa danh tỉnh/thành mới", false),
                ep("PUT",    "/stay-manager/destinations/*",                     "LOCATION_FULL,CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Admin cập nhật ảnh đại diện & slogan tỉnh/thành", false),
                ep("DELETE", "/stay-manager/destinations/*",                     "LOCATION_FULL,CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Admin xóa cấu hình địa danh", false),
                ep("PUT",    "/stay-manager/properties/*/automation-config",     "AUTHENTICATED", null, "product-service", "Cập nhật cấu hình Auto-Job & giờ Check-in/Check-out", false),
                ep("GET",    "/stay-manager/properties/*/automation-history",    "AUTHENTICATED", null, "product-service", "Xem lịch sử xử lý Auto-Job", false),
                ep("GET",    "/stay-manager/properties/*/room-audit-logs",       "AUTHENTICATED", null, "product-service", "Xem nhật ký bất biến phòng & booking", false),

                // ============================================================
                // PRODUCT SERVICE — REVIEWS, VOUCHERS, ANALYTICS & CMS BANNERS
                // ============================================================
                ep("GET",    "/stay-manager/vouchers/public",                    "PUBLIC", null, "product-service", "Xem danh sách mã voucher đang hoạt động trên Storefront", true),
                ep("POST",   "/stay-manager/vouchers/validate",                  "PUBLIC", null, "product-service", "Kiểm tra & tính số tiền giảm của mã voucher", true),
                ep("POST",   "/stay-manager/vouchers/vip-redeem",                "AUTHENTICATED", null, "product-service", "Phát hành voucher VIP cá nhân khi đổi điểm thưởng", false),
                ep("PUT",    "/stay-manager/vouchers/*/status",                  "PROMO_FULL,PRICING_EDIT,SYSTEM_CONFIG_FULL", null, "product-service", "Bật / tạm dừng mã khuyến mãi", false),
                ep("GET",    "/stay-manager/reports/platform-summary",           "REPORT_FULL,ANALYTICS_VIEW,SYSTEM_CONFIG_FULL", null, "product-service", "Báo cáo tổng hợp GMV, doanh thu & điểm đến toàn sàn", false),
                ep("GET",    "/stay-manager/reviews/public",                     "PUBLIC", null, "product-service", "Xem đánh giá công khai của cơ sở lưu trú", true),
                ep("GET",    "/stay-manager/public/tax-policy",                  "PUBLIC", null, "product-service", "Đọc thuế suất VAT cố định do Quản trị sàn cấu hình", true),
                ep("GET",    "/stay-manager/reviews/property/*",                 "AUTHENTICATED", null, "product-service", "Chủ cơ sở xem toàn bộ đánh giá của khách sạn mình", false),
                ep("GET",    "/stay-manager/reviews/my",                         "AUTHENTICATED", null, "product-service", "Xem các đánh giá bản thân đã gửi", false),
                ep("POST",   "/stay-manager/reviews",                            "AUTHENTICATED", null, "product-service", "Khách hàng gửi đánh giá phòng/chuyến đi", false),
                ep("GET",    "/stay-manager/reviews/admin",                      "CMS_FULL,REVIEW_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Quản lý & kiểm duyệt toàn bộ đánh giá sàn", false),
                ep("PUT",    "/stay-manager/reviews/*/status",                   "CMS_FULL,REVIEW_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Duyệt / ẩn / xử lý đánh giá vi phạm", false),
                ep("PUT",    "/stay-manager/reviews/*/reply",                    "AUTHENTICATED", null, "product-service", "Chủ cơ sở / Admin phản hồi đánh giá khách hàng", false),
                ep("DELETE", "/stay-manager/reviews/*",                          "CMS_FULL,REVIEW_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Xóa đánh giá vi phạm", false),
                ep("GET",    "/stay-manager/cms/banners/public",                 "PUBLIC", null, "product-service", "Tải banner & thanh thông báo CMS hiển thị Storefront", true),
                ep("POST",   "/stay-manager/cms/banners/*/click",                "PUBLIC", null, "product-service", "Ghi nhận lượt click banner CMS trên Storefront", true),
                ep("POST",   "/stay-manager/cms/banners/impressions",            "PUBLIC", null, "product-service", "Ghi nhận lượt hiển thị (impressions) banner CMS trên Storefront", true),
                ep("GET",    "/stay-manager/cms/banners/media/*",                "PUBLIC", null, "product-service", "Tải ảnh banner CMS đã upload", true),
                ep("GET",    "/stay-manager/cms/banners",                        "CMS_VIEW,CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Xem danh sách banner CMS toàn sàn", false),
                ep("POST",   "/stay-manager/cms/banners",                        "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Tạo banner CMS mới", false),
                ep("POST",   "/stay-manager/cms/banners/upload",                 "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Upload ảnh banner CMS", false),
                ep("POST",   "/stay-manager/cms/banners/*/duplicate",            "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Nhân bản banner CMS", false),
                ep("PUT",    "/stay-manager/cms/banners/*",                      "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Cập nhật banner CMS", false),
                ep("PUT",    "/stay-manager/cms/banners/*/toggle",               "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Bật / tắt hiển thị banner CMS", false),
                ep("PUT",    "/stay-manager/cms/banners/*/order",                "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Đổi thứ tự hiển thị banner CMS", false),
                ep("DELETE", "/stay-manager/cms/banners/*",                      "CMS_FULL,SYSTEM_CONFIG_FULL", null, "product-service", "Xóa banner CMS", false),

                // ============================================================
                // JOB SERVICE
                // ============================================================
                ep("GET",    "/jobs/system/status",                              "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Xem trạng thái & tài nguyên Job Service (Chỉ SUPER_ADMIN)", false),
                ep("GET",    "/jobs/system/metrics-history",                     "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Xem chuỗi biểu đồ RAM/CPU realtime (Chỉ SUPER_ADMIN)", false),
                ep("GET",    "/jobs/system/audit-logs",                          "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Xem nhật ký Audit thay đổi tài nguyên (Chỉ SUPER_ADMIN)", false),
                ep("GET",    "/jobs/system/history",                             "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Xem toàn bộ lịch sử Auto-Job & Excel Batch (Chỉ SUPER_ADMIN)", false),
                ep("DELETE", "/jobs/system/history/cleanup",                     "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Dọn dẹp lịch sử job & audit cũ (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/start",                               "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Bật Job Service Engine (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/stop",                                "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Tắt Job Service Engine (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/toggle",                              "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Bật/Tắt Job Service Engine (Chỉ SUPER_ADMIN)", false),
                ep("PUT",    "/jobs/system/config",                              "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Cấu hình giới hạn RAM/CPU/Thread Job Service (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/gc",                                  "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Giải phóng bộ nhớ JVM của Job Service (Chỉ SUPER_ADMIN)", false),
                ep("GET",    "/jobs/system/fleet",                               "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Xem phần cứng & tài nguyên RAM Min/Max toàn bộ 8 microservices (Chỉ SUPER_ADMIN)", false),
                ep("PUT",    "/jobs/system/fleet/*",                             "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Cập nhật Min/Max RAM cho từng microservice (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/fleet/*/action",                      "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Start/Stop/Restart từng microservice trực tiếp (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/fleet/auto-tune",                     "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Tự tính toán phân bổ RAM Min/Max toàn hệ thống theo phần cứng (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/system/fleet/sync-configs",                  "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Đồng bộ VM Options (-Xms/-Xmx) vào Maven, IntelliJ & Docker (Chỉ SUPER_ADMIN)", false),
                ep("GET",    "/jobs/scheduled",                                  "AUTHENTICATED",                null,         "job-service", "Xem danh sách luồng Auto-Job chạy ngầm", false),
                ep("GET",    "/jobs/scheduled/history",                          "AUTHENTICATED",                null,         "job-service", "Xem lịch sử chạy Auto-Job", false),
                ep("PUT",    "/jobs/scheduled/*",                                "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Cập nhật chu kỳ / bật tắt luồng Auto-Job (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/scheduled/*/run-now",                        "JOB_ENGINE_SUPER_ADMIN",       null,         "job-service", "Kích hoạt quét ngay luồng Auto-Job (Chỉ SUPER_ADMIN)", false),
                ep("POST",   "/jobs/import/rooms",                               "ROOM_IMPORT_EXCEL",            "HOST_ROOMS", "job-service", "Nhập danh sách phòng từ file Excel", false),
                ep("POST",   "/jobs/submit",                                     "ROOM_IMPORT_EXCEL",            "HOST_ROOMS", "job-service", "Gửi batch job bất đồng bộ", false),
                ep("GET",    "/jobs/template/rooms",                             "ROOM_VIEW,ROOM_IMPORT_EXCEL",  "HOST_ROOMS", "job-service", "Tải file mẫu Excel nhập phòng", false),
                ep("GET",    "/jobs/history",                                    "ROOM_VIEW,ROOM_IMPORT_EXCEL",  "HOST_ROOMS", "job-service", "Xem lịch sử batch job", false),
                ep("GET",    "/jobs/*",                                          "ROOM_VIEW,ROOM_IMPORT_EXCEL",  "HOST_ROOMS", "job-service", "Theo dõi tiến độ batch job", false),

                // ============================================================
                // PAYMENT & FINANCE SERVICE
                // ============================================================
                ep("POST",   "/payments",                                        "AUTHENTICATED", null, "payment-service", "Khởi tạo giao dịch thanh toán", false),
                ep("GET",    "/payments/*",                                      "AUTHENTICATED", null, "payment-service", "Tra cứu trạng thái thanh toán", false),
                ep("GET",    "/finance/platform-settings",                       "AUTHENTICATED", null, "payment-service", "Đọc cấu hình hoa hồng / thuế sàn", false),
                ep("POST",   "/finance/platform-settings",                       "SYSTEM_CONFIG_FULL,COMMISSION_FULL", null, "payment-service", "Cập nhật cấu hình hoa hồng & phí sàn (Platform Admin)", false),
                ep("GET",    "/finance/platform-settings/history",               "SYSTEM_CONFIG_FULL,COMMISSION_FULL,PAYMENT_FULL", null, "payment-service", "Lịch sử cấu hình phí sàn", false),
                ep("GET",    "/finance/admin/**",                                "PAYMENT_FULL,COMMISSION_FULL,SETTLEMENT_FULL,REPORT_FULL", null, "payment-service", "Dashboard & công nợ tài chính toàn sàn (Platform Admin)", false),
                ep("POST",   "/finance/admin/**",                                "PAYMENT_FULL,SETTLEMENT_FULL", null, "payment-service", "Xác nhận thu công nợ tài chính (Platform Admin)", false),
                ep("GET",    "/finance/host-balances",                           "PAYMENT_FULL,SETTLEMENT_FULL,REPORT_FULL", null, "payment-service", "Xem bảng tổng hợp ví & công nợ các Host", false),
                ep("GET",    "/finance/host/*/dashboard",                        "FINANCE_VIEW,ANALYTICS_VIEW,PAYMENT_FULL", null, "payment-service", "Dashboard tài chính của Host", false),
                ep("GET",    "/finance/host/*/amount-due",                       "FINANCE_VIEW,PAYMENT_FULL", null, "payment-service", "Danh sách công nợ hoa hồng của Host", false),
                ep("PUT",    "/finance/host/*/bank-account",                     "FINANCE_VIEW,FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,SETTLEMENT_FULL", null, "payment-service", "Cấu hình tài khoản ngân hàng nhận Payout của Host", false),
                ep("POST",   "/finance/host/pay-commission",                     "FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,SETTLEMENT_FULL", null, "payment-service", "Host thanh toán quyết toán hoa hồng", false),
                ep("POST",   "/finance/calculate-commission",                    "AUTHENTICATED", null, "payment-service", "Tính toán hoa hồng & thuế", false),
                ep("GET",    "/finance/commission-rules",                        "COMMISSION_VIEW,COMMISSION_FULL,FINANCE_VIEW", null, "payment-service", "Xem quy tắc hoa hồng", false),
                ep("POST",   "/finance/commission-rules",                        "COMMISSION_FULL", null, "payment-service", "Tạo/sửa quy tắc hoa hồng (Platform Admin)", false),
                ep("DELETE", "/finance/commission-rules/*",                      "COMMISSION_FULL", null, "payment-service", "Xóa quy tắc hoa hồng (Platform Admin)", false),
                ep("GET",    "/finance/tax-rules",                               "COMMISSION_VIEW,COMMISSION_FULL,FINANCE_VIEW", null, "payment-service", "Xem quy tắc thuế", false),
                ep("POST",   "/finance/tax-rules",                               "COMMISSION_FULL,SYSTEM_CONFIG_FULL", null, "payment-service", "Tạo/sửa quy tắc thuế (Platform Admin)", false),
                ep("DELETE", "/finance/tax-rules/*",                             "COMMISSION_FULL,SYSTEM_CONFIG_FULL", null, "payment-service", "Xóa quy tắc thuế (Platform Admin)", false),
                ep("GET",    "/finance/ledger",                                  "FINANCE_VIEW,PAYMENT_FULL,SETTLEMENT_FULL", null, "payment-service", "Xem sổ cái tài chính", false),
                ep("POST",   "/finance/ledger/manual-entry",                     "PAYMENT_FULL,SETTLEMENT_FULL", null, "payment-service", "Ghi bút toán điều chỉnh sổ cái (Platform Admin)", false),
                ep("GET",    "/finance/settlements",                             "FINANCE_VIEW,SETTLEMENT_FULL,PAYMENT_FULL", null, "payment-service", "Xem danh sách đối soát / payout", false),
                ep("POST",   "/finance/settlements",                             "FINANCE_PAYMENT_CREATE,FINANCE_RECEIPT_CREATE,FINANCE_VIEW,SETTLEMENT_FULL", null, "payment-service", "Tạo yêu cầu rút tiền Payout / kỳ quyết toán", false),
                ep("PUT",    "/finance/settlements/*/approve",                   "SETTLEMENT_FULL", null, "payment-service", "Duyệt giải ngân payout (Platform Admin)", false),
                ep("PUT",    "/finance/settlements/*/reject",                    "SETTLEMENT_FULL", null, "payment-service", "Từ chối giải ngân payout (Platform Admin)", false),
                ep("GET",    "/finance/reconciliations",                         "PAYMENT_FULL,SETTLEMENT_FULL,REPORT_FULL", null, "payment-service", "Xem đối soát thanh toán", false),
                ep("POST",   "/finance/reconciliations/run",                     "PAYMENT_FULL,SETTLEMENT_FULL", null, "payment-service", "Chạy đối soát sổ cái tự động (Platform Admin)", false),
                ep("PUT",    "/finance/reconciliations/*/resolve",               "PAYMENT_FULL,SETTLEMENT_FULL", null, "payment-service", "Đánh dấu xử lý chênh lệch đối soát (Platform Admin)", false),

                // ============================================================
                // USER MANAGEMENT & RBAC SERVICE
                // ============================================================
                ep("GET",    "/agent-rbac",                                      "AUTHENTICATED", null, "user-service", "Đọc ma trận phân quyền của cơ sở", false),
                ep("GET",    "/agent-rbac/check",                                "AUTHENTICATED", null, "user-service", "Kiểm tra quyền action từ DB", false),
                ep("POST",   "/agent-rbac",                                      "STAFF_EDIT,SYSTEM_CONFIG_FULL", "HOST_STAFF_MANAGEMENT", "user-service", "Lưu / cập nhật cấu hình vai trò cơ sở", false),
                ep("DELETE", "/agent-rbac/*",                                    "STAFF_DELETE,SYSTEM_CONFIG_FULL", "HOST_STAFF_MANAGEMENT", "user-service", "Xóa vai trò tùy chỉnh cơ sở", false),
                ep("POST",   "/agent-rbac/reset",                                "STAFF_EDIT,SYSTEM_CONFIG_FULL", "HOST_STAFF_MANAGEMENT", "user-service", "Khôi phục ma trận phân quyền mặc định", false),

                ep("GET",    "/platform-rbac",                                   "AUTHENTICATED", null, "user-service", "Xem danh sách vai trò cấp sàn", false),
                ep("POST",   "/platform-rbac",                                   "SYSTEM_CONFIG_FULL", null, "user-service", "Tạo/sửa vai trò cấp sàn (Platform Admin)", false),
                ep("DELETE", "/platform-rbac/*",                                 "SYSTEM_CONFIG_FULL", null, "user-service", "Xóa vai trò cấp sàn (Platform Admin)", false),

                ep("GET",    "/permissions/endpoint-map",                        "SYSTEM_CONFIG_FULL", null, "user-service", "Tải endpoint-map (chỉ nội bộ/Admin)", false),
                ep("GET",    "/permissions/rbac-snapshot",                       "SYSTEM_CONFIG_FULL", null, "user-service", "Tải snapshot RBAC toàn hệ thống (chỉ nội bộ/Admin)", false),
                ep("PUT",    "/auth/google/config",                              "SYSTEM_CONFIG_FULL", null, "user-service", "Cập nhật Google OAuth Client ID (Chỉ Admin)", false),
                ep("GET",    "/permissions/endpoints",                           "SYSTEM_CONFIG_FULL,STAFF_VIEW", null, "user-service", "Xem bảng cấu hình API endpoint permissions", false),
                ep("POST",   "/permissions/endpoints",                           "SYSTEM_CONFIG_FULL", null, "user-service", "Thêm/cập nhật rule API endpoint permission", false),
                ep("PUT",    "/permissions/endpoints/*",                         "SYSTEM_CONFIG_FULL", null, "user-service", "Cập nhật rule API endpoint permission theo ID", false),
                ep("DELETE", "/permissions/endpoints/*",                         "SYSTEM_CONFIG_FULL", null, "user-service", "Xóa rule API endpoint permission", false),
                ep("POST",   "/permissions/sync",                                "SYSTEM_CONFIG_FULL", null, "user-service", "Đồng bộ nóng cache RBAC trên Gateway", false),

                ep("GET",    "/users/public/**",                                 "PUBLIC", null, "user-service", "Hồ sơ công khai người dùng", true),
                ep("GET",    "/users/vip/tiers",                                 "PUBLIC", null, "user-service", "Danh sách hạng thành viên & đặc quyền VIP", true),
                ep("GET",    "/users/vip/me",                                    "AUTHENTICATED", null, "user-service", "Xem hồ sơ VIP & điểm thưởng cá nhân", false),
                ep("POST",   "/users/vip/sync-bookings",                         "AUTHENTICATED", null, "user-service", "Đồng bộ điểm VIP từ lịch sử đặt phòng", false),
                ep("POST",   "/users/vip/upgrade-pass",                          "AUTHENTICATED", null, "user-service", "Tạo đơn mua gói VIP Fast-Track Pass", false),
                ep("POST",   "/users/vip/pass-orders",                           "AUTHENTICATED", null, "user-service", "Tạo đơn mua gói VIP Pass (chờ thanh toán)", false),
                ep("POST",   "/users/vip/pass-orders/*/confirm-payment",         "AUTHENTICATED", null, "user-service", "Xác nhận đã chuyển khoản đơn mua gói VIP", false),
                ep("POST",   "/users/vip/pass-orders/*/cancel",                  "AUTHENTICATED", null, "user-service", "Hủy đơn mua gói VIP đang chờ", false),
                ep("POST",   "/users/vip/redeem-points",                         "AUTHENTICATED", null, "user-service", "Đổi điểm thưởng VIP lấy voucher", false),
                ep("GET",    "/users/vip/admin/overview",                        "USER_VIEW,USER_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Thống kê hội viên VIP toàn sàn", false),
                ep("GET",    "/users/vip/admin/config",                          "USER_VIEW,USER_FULL,PROMOTION_VIEW,PROMOTION_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Xem cấu hình hạng & gói VIP", false),
                ep("PUT",    "/users/vip/admin/config",                          "USER_FULL,PROMOTION_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Admin chỉnh sửa cấu hình hạng & gói VIP", false),
                ep("POST",   "/users/vip/admin/config/reset",                    "USER_FULL,PROMOTION_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Khôi phục cấu hình hạng & gói VIP mặc định", false),
                ep("GET",    "/users/vip/admin/pass-orders",                     "USER_VIEW,USER_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Xem danh sách đơn mua gói VIP Pass", false),
                ep("POST",   "/users/vip/admin/pass-orders/*/approve",           "USER_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Admin phê duyệt đơn mua gói VIP Pass", false),
                ep("POST",   "/users/vip/admin/pass-orders/*/reject",            "USER_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Admin từ chối đơn mua gói VIP Pass", false),
                ep("PUT",    "/users/vip/admin/*",                               "USER_FULL,SYSTEM_CONFIG_FULL", null, "user-service", "Admin cấp/điều chỉnh hạng VIP & điểm thưởng", false),

                ep("POST",   "/users/upgrade-requests",                          "PUBLIC", null, "user-service", "Gửi yêu cầu nâng cấp thành Chủ Cơ Sở", true),
                ep("GET",    "/users/upgrade-requests/my-status",                "AUTHENTICATED", null, "user-service", "Xem trạng thái yêu cầu nâng cấp của bản thân", false),
                ep("GET",    "/users/upgrade-requests",                          "AGENT_VIEW,AGENT_FULL,USER_VIEW,USER_FULL", null, "user-service", "Xem danh sách yêu cầu nâng cấp Host", false),
                ep("PUT",    "/users/upgrade-requests/*/approve",                "AGENT_FULL", null, "user-service", "Phê duyệt yêu cầu nâng cấp Host", false),
                ep("PUT",    "/users/upgrade-requests/*/reject",                 "AGENT_FULL", null, "user-service", "Từ chối yêu cầu nâng cấp Host", false),

                ep("GET",    "/users/agents/hierarchy",                          "AGENT_VIEW,AGENT_FULL,STAFF_VIEW", null, "user-service", "Xem cấu trúc cây đại lý & nhân viên", false),
                ep("GET",    "/users/agents/*/staff",                            "STAFF_VIEW,AGENT_VIEW,AGENT_FULL", null, "user-service", "Xem danh sách nhân viên của cơ sở", false),
                ep("POST",   "/users/agents/*/staff",                            "STAFF_CREATE,AGENT_FULL", null, "user-service", "Tạo tài khoản nhân viên mới cho cơ sở", false),

                ep("GET",    "/users/audit-logs",                                "AUDIT_LOG_FULL,SYSTEM_CONFIG_FULL,USER_FULL", null, "user-service", "Xem nhật ký Audit bảo mật toàn sàn", false),
                ep("POST",   "/users/audit-logs",                                "AUTHENTICATED", null, "user-service", "Ghi nhận nhật ký Audit bảo mật", false),
                ep("GET",    "/users/search",                                    "USER_VIEW,USER_FULL,STAFF_VIEW", null, "user-service", "Tìm kiếm tài khoản người dùng", false),
                ep("GET",    "/users",                                           "USER_VIEW,USER_FULL", null, "user-service", "Xem toàn bộ danh sách tài khoản", false),
                ep("GET",    "/users/username/*",                                "AUTHENTICATED", null, "user-service", "Xem thông tin user theo username", false),
                ep("POST",   "/users/change-password",                           "AUTHENTICATED", null, "user-service", "Người dùng tự đổi mật khẩu tài khoản", false),
                ep("GET",    "/users/*",                                         "AUTHENTICATED", null, "user-service", "Xem thông tin user theo ID", false),
                ep("PUT",    "/users/*",                                         "AUTHENTICATED", null, "user-service", "Cập nhật thông tin tài khoản", false),
                ep("PUT",    "/users/*/activate",                                "USER_FULL,STAFF_EDIT", null, "user-service", "Kích hoạt tài khoản", false),
                ep("PUT",    "/users/*/deactivate",                              "USER_FULL,STAFF_DELETE", null, "user-service", "Khóa tài khoản", false),
                ep("PUT",    "/users/*/permissions",                             "USER_FULL,STAFF_EDIT", null, "user-service", "Cập nhật quyền riêng tài khoản", false),
                ep("DELETE", "/users/*",                                         "USER_FULL,STAFF_DELETE", null, "user-service", "Xóa tài khoản", false),

                // ============================================================
                // NOTIFICATION SERVICE
                // ============================================================
                ep("GET",    "/notifications/stream/*",                          "PUBLIC", null, "notification-service", "SSE stream thông báo thời gian thực (EventSource)", true),
                ep("GET",    "/notifications/**",                                "AUTHENTICATED", null, "notification-service", "Xem & nhận stream thông báo", false),
                ep("PUT",    "/notifications/**",                                "AUTHENTICATED", null, "notification-service", "Đánh dấu đã đọc thông báo", false),
                ep("POST",   "/notifications",                                   "AUTHENTICATED", null, "notification-service", "Gửi thông báo", false),
                ep("DELETE", "/notifications/*",                                 "AUTHENTICATED", null, "notification-service", "Xóa thông báo", false),

                // ============================================================
                // FINDER SERVICE (ADMIN ONLY)
                // ============================================================
                ep("GET",    "/finder/**",                                       "SYSTEM_CONFIG_FULL,AUDIT_LOG_FULL", null, "finder-service", "Xem file log & cấu hình hệ thống (Finder)", false),
                ep("POST",   "/finder/**",                                       "SYSTEM_CONFIG_FULL", null, "finder-service", "Tạo thư mục / ghi log hệ thống (Finder)", false),
                ep("PUT",    "/finder/**",                                       "SYSTEM_CONFIG_FULL", null, "finder-service", "Đổi tên file/thư mục (Finder)", false),
                ep("DELETE", "/finder/**",                                       "SYSTEM_CONFIG_FULL", null, "finder-service", "Xóa file/thư mục (Finder)", false)
        );

        int inserted = 0;
        for (ApiEndpointPermission rule : rules) {
            if (endpointRepository.findByHttpMethodIgnoreCaseAndUrlPattern(rule.getHttpMethod(), rule.getUrlPattern()).isEmpty()) {
                endpointRepository.save(rule);
                inserted++;
            }
        }
        return inserted;
    }

    private static ApiEndpointPermission ep(
            String method, String pattern, String action, String module,
            String serviceName, String desc, boolean isPublic) {
        return ApiEndpointPermission.builder()
                .httpMethod(method)
                .urlPattern(pattern)
                .requiredAction(action)
                .requiredModule(module)
                .serviceName(serviceName)
                .description(desc)
                .isPublic(isPublic)
                .build();
    }
}
