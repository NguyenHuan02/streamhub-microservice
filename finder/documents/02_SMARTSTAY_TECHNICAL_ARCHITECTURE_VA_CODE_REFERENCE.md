# SMARTSTAY — TÀI LIỆU KIẾN TRÚC KỸ THUẬT & THAM CHIẾU MÃ NGUỒN (TECHNICAL SPECIFICATION & CODE REFERENCE)

> **Mã tài liệu:** `SS-TECH-2026-V2.0`  
> **Phiên bản hệ thống:** SmartStay Platform 2.0 (Java 17 / Spring Boot 3.2 / Angular 17 Standalone / PostgreSQL 16)  
> **Đối chiếu 1-1 với tài liệu nghiệp vụ:** `01_SMARTSTAY_BUSINESS_VA_HUONG_DAN_SU_DUNG_HE_THONG.docx` (`T1..T8 ↔ B1..B8`)  
> **Phạm vi:** Toàn bộ 11 Microservices Backend (`:8080–:8090`), Frontend Angular (`:4200`), 7 PostgreSQL Databases (`48+` bảng), luồng RBAC & HMAC-SHA256 Zero-Trust, Động cơ Tài chính WebFlux R2DBC, Job Service & Hệ sinh thái mở rộng.

---

## MỤC LỤC

- [BẢNG ĐỐI CHIẾU 1-1 BUSINESS ↔ TECHNICAL](#bảng-đối-chiếu-1-1-business--technical)
- [T1. KIẾN TRÚC TỔNG THỂ MICROSERVICES, HẠ TẦNG & CSDL](#t1-kiến-trúc-tổng-thể-microservices-hạ-tầng--csdl)
  - [T1.1 Sơ đồ Kiến trúc Hệ thống (System Architecture)](#t11-sơ-đồ-kiến-trúc-hệ-thống-system-architecture)
  - [T1.2 Danh mục 11 Microservices & Tech Stack](#t12-danh-mục-11-microservices--tech-stack)
  - [T1.3 Sơ đồ Thực thể Quan hệ Cốt lõi (Core ER Diagram)](#t13-sơ-đồ-thực-thể-quan-hệ-cốt-lõi-core-er-diagram)
- [T2. MÔ HÌNH TÌM KIẾM OTA, GIÁ ĐỘNG, VAT & ĐẶT PHÒNG (ONLINE / OFFLINE)](#t2-mô-hình-tìm-kiếm-ota-giá-động-vat--đặt-phòng-online--offline)
  - [T2.1 Luồng Tìm kiếm, Trạng thái Bộ lọc & Liên kết Phòng–Khách sạn](#t21-luồng-tìm-kiếm-trạng-thái-bộ-lọc--liên-kết-phòngkhách-sạn)
  - [T2.2 Quy tắc Tính VAT (Included vs. Excluded) & Công thức Tổng hóa đơn](#t22-quy-tắc-tính-vat-included-vs-excluded--công-thức-tổng-hóa-đơn)
  - [T2.3 Xử lý Đặt phòng Online vs. Offline Walk-in & Thanh toán Trả phòng](#t23-xử-lý-đặt-phòng-online-vs-offline-walk-in--thanh-toán-trả-phòng)
- [T3. PHÂN HỆ QUẢN TRỊ KHÁCH SẠN (PMS) & GÓI THUÊ BAO (SUBSCRIPTION QUOTA)](#t3-phân-hệ-quản-trị-khách-sạn-pms--gói-thuê-bao-subscription-quota)
  - [T3.1 Kiến trúc PMS, Sơ đồ Phòng & Agent Dashboard](#t31-kiến-trúc-pms-sơ-đồ-phòng--agent-dashboard)
  - [T3.2 Ràng buộc Quota Gói Thuê bao & Tự động Gia hạn (Auto-Renew)](#t32-ràng-buộc-quota-gói-thuê-bao--tự-động-gia-hạn-auto-renew)
- [T4. ĐỘNG CƠ TÀI CHÍNH WEBFLUX R2DBC, VÍ ĐIỆN TỬ & KẾ TOÁN KÉP](#t4-động-cơ-tài-chính-webflux-r2dbc-ví-điện-tử--kế-toán-kép)
  - [T4.1 Luồng Tiền Escrow, Chi trả 18:00, Ăn chia No-Show & Công nợ Offline](#t41-luồng-tiền-escrow-chi-trả-1800-ăn-chia-no-show--công-nợ-offline)
  - [T4.2 Công thức Tài chính Bắt buộc & Cấu hình Thuế/Phí Đa nguồn thu](#t42-công-thức-tài-chính-bắt-buộc--cấu-hình-thuếphí-đa-nguồn-thu)
  - [T4.3 Ví Điện tử Host (`SSW-<hostId>-<hash>`), Rút tiền Tự do & Quỹ Sàn](#t43-ví-điện-tử-host-ssw-hostid-hash-rút-tiền-tự-do--quỹ-sàn)
  - [T4.4 Lưu ý Kỹ thuật Quan trọng với Spring WebFlux R2DBC](#t44-lưu-ý-kỹ-thuật-quan-trọng-với-spring-webflux-r2dbc)
- [T5. JOB SERVICE, ĐIỀU TIẾT TÀI NGUYÊN CỤM & HỆ THỐNG BÁO CÁO CSV i18n](#t5-job-service-điều-tiết-tài-nguyên-cụm--hệ-thống-báo-cáo-csv-i18n)
  - [T5.1 Danh mục 10 Auto-Jobs & Bảo vệ SuperAdminAccessGuard](#t51-danh-mục-10-auto-jobs--bảo-vệ-superadminaccessguard)
  - [T5.2 Fleet RAM Monitor, Safe-Mode & Khóa Phân tán `job_locks`](#t52-fleet-ram-monitor-safe-mode--khóa-phân-tán-job_locks)
  - [T5.3 Pipeline Xuất Báo cáo Tự động & Thủ công (`finder/reports/`)](#t53-pipeline-xuất-báo-cáo-tự-động--thủ-công-finderreports)
- [T6. HỆ THỐNG THÔNG BÁO REALTIME SSE, BADGE ĐẾM NGƯỢC & KIỂM TOÁN (AUDIT LOG)](#t6-hệ-thống-thông-báo-realtime-sse-badge-đếm-ngược--kiểm-toán-audit-log)
  - [T6.1 Kiến trúc SSE & Quản lý Badge Thông báo Chưa đọc](#t61-kiến-trúc-sse--quản-lý-badge-thông-báo-chưa-đọc)
  - [T6.2 Nhật ký Kiểm toán Hệ thống (`platform_audit_logs`) & Lưu trữ CSV 23:55](#t62-nhật-ký-kiểm-toán-hệ-thống-platform_audit_logs--lưu-trữ-csv-2355)
- [T7. BẢO MẬT ZERO-TRUST, PHÂN QUYỀN ĐỘNG RBAC & XÁC THỰC HMAC-SHA256 (DEEP-DIVE)](#t7-bảo-mật-zero-trust-phân-quyền-động-rbac--xác-thực-hmac-sha256-deep-dive)
  - [T7.1 Mô hình Phân quyền 3 Tầng & Các Bảng CSDL RBAC](#t71-mô-hình-phân-quyền-3-tầng--các-bảng-csdl-rbac)
  - [T7.2 Sơ đồ Tuần tự Đăng nhập & Nạp Quyền (Login & JWT Minting)](#t72-sơ-đồ-tuần-tự-đăng-nhập--nạp-quyền-login--jwt-minting)
  - [T7.3 Sơ đồ Luồng Xác thực tại API Gateway & Chống Giả mạo Header](#t73-sơ-đồ-luồng-xác-thực-tại-api-gateway--chống-giả-mạo-header)
  - [T7.4 Sơ đồ Đồng bộ Cache Tức thì (Push Sync + Polling Fallback)](#t74-sơ-đồ-đồng-bộ-cache-tức-thì-push-sync--polling-fallback)
  - [T7.5 Tham chiếu Mã nguồn Chi tiết (File, Class, Method & Line Range)](#t75-tham-chiếu-mã-nguồn-chi-tiết-file-class-method--line-range)
  - [T7.6 Phòng thủ Chiều sâu (Defense-in-Depth) & Angular Route Guards](#t76-phòng-thủ-chiều-sâu-defense-in-depth--angular-route-guards)
- [T8. HỆ SINH THÁI DỊCH VỤ MỞ RỘNG (AI, LOCATION, BLOG, SUPPORT, FINDER, ANALYTICS)](#t8-hệ-sinh-thái-dịch-vụ-mở-rộng-ai-location-blog-support-finder-analytics)
- [PHỤ LỤC A — DANH MỤC ĐẦY ĐỦ 30 CONTROLLERS & ENDPOINT API CỐT LÕI](#phụ-lục-a--danh-mục-đầy-đủ-30-controllers--endpoint-api-cốt-lõi)
- [PHỤ LỤC B — CHỈ MỤC SCHEMA 7 POSTGRESQL DATABASES & 48+ BẢNG](#phụ-lục-b--chỉ-mục-schema-7-postgresql-databases--48-bảng)
- [PHỤ LỤC C — MA TRẬN CỔNG MẠNG, BIẾN MÔI TRƯỜNG & CẤU HÌNH JVM HEAP](#phụ-lục-c--ma-trận-cổng-mạng-biến-môi-trường--cấu-hình-jvm-heap)
- [PHỤ LỤC D — SỔ TAY VẬN HÀNH (BUILD, RUN, BACKUP, RESTORE & TROUBLESHOOTING)](#phụ-lục-d--sổ-tay-vận-hành-build-run-backup-restore--troubleshooting)
- [PHỤ LỤC E — CHECKLIST PHÁT TRIỂN KHI THÊM API, QUYỀN RBAC HOẶC BATCH REPORT](#phụ-lục-e--checklist-phát-triển-khi-thêm-api-quyền-rbac-hoặc-batch-report)

---

## BẢNG ĐỐI CHIẾU 1-1 BUSINESS ↔ TECHNICAL

| Mã Nghiệp vụ (`.docx`) | Tên Phân hệ Nghiệp vụ | Mã Kỹ thuật (`.md`) | Microservices & Thành phần Mã nguồn Chủ chốt |
| :--- | :--- | :---: | :--- |
| **B1** | Tổng quan Nền tảng, 3 Vai trò & Mô hình Kinh doanh | **T1** | `api-gateway (:8080)`, 11 Backend Services, `stay-manager-ui (:4200)`, 7 PostgreSQL DBs |
| **B2** | Tìm kiếm OTA, Tính giá động, VAT & Đặt phòng Online/Offline | **T2** | `product-management-service (:8082)`, `Booking.java`, `StayManagerController`, `search-results.component.ts` |
| **B3** | Quản trị Khách sạn (PMS), Nhân sự & Gói Thuê bao Quota | **T3** | `product-management-service (:8082)`, `SubscriptionController`, `host-analytics.component.ts`, `agent-portal.component.ts` |
| **B4** | Tài chính Sàn, Ví điện tử Host, Quyết toán, No-Show & Công nợ | **T4** | `payment-service (:8084)` (WebFlux R2DBC), `FinanceService.java`, `FinanceController.java`, `admin-finance`, `host-finance` |
| **B5** | Tự động hóa Ngầm (Auto-Job), Giám sát Cụm & Xuất Báo cáo | **T5** | `job-service (:8085)`, `AutomationJobController`, `JobReportGeneratorService`, `SuperAdminAccessGuard` |
| **B6** | Thông báo Realtime, Badge Chưa đọc & Nhật ký Kiểm toán | **T6** | `notification-service (:8083)`, `user-management-service (:8081)`, `PlatformAuditLogService`, `admin-audit-log.component.ts` |
| **B7** | An toàn Dữ liệu, Phân quyền Động RBAC & Quản trị Cấu hình | **T7** | `user-management-service (:8081)`, `api-gateway (:8080)`, `AgentRbacService`, `JwtAuthenticationGlobalFilter`, `RbacPolicyService` |
| **B8** | Hệ sinh thái AI Concierge, Địa điểm, Blog, Hỗ trợ & Finder | **T8** | `ai-service (:8088)`, `location-service (:8087)`, `blog-service (:8090)`, `support-service (:8089)`, `finder-service (:8086)` |

---

## T1. KIẾN TRÚC TỔNG THỂ MICROSERVICES, HẠ TẦNG & CSDL

### T1.1 Sơ đồ Kiến trúc Hệ thống (System Architecture)

```mermaid
flowchart TB
    subgraph CLIENT["Client Layer (Browser)"]
        UI["Angular 17 Standalone SPA<br/>stay-manager-ui (:4200)<br/>Public OTA | Agent Portal | Admin Portal"]
    end

    subgraph EDGE["Edge & Zero-Trust Security Layer"]
        GW["API Gateway (:8080)<br/>Spring Cloud Gateway WebFlux<br/>JwtAuthenticationGlobalFilter (order=-100)<br/>RbacPolicyService (Live Cache + HMAC-SHA256)"]
    end

    subgraph CORE["Core Business Microservices"]
        UMS["user-management-service (:8081)<br/>Auth, JWT HS512, Dynamic RBAC,<br/>Platform Audit Log, Traffic & Visitors"]
        PMS["product-management-service (:8082)<br/>OTA Search, Properties, Rooms, Bookings,<br/>PMS Ops, Subscriptions, Vouchers, Reviews"]
        PAY["payment-service (:8084)<br/>Spring WebFlux + R2DBC<br/>Double-Entry Ledger, Escrow, Host Wallets,<br/>Settlements, No-Show Split, Debt, Tax Rules"]
        JOB["job-service (:8085)<br/>10 Scheduled Auto-Jobs, Job Locks,<br/>Fleet RAM Monitor, Safe-Mode,<br/>i18n CSV Batch Reports"]
    end

    subgraph SUPPORT["Supporting & Ecosystem Microservices"]
        NOTI["notification-service (:8083)<br/>SSE Push & Unread Alerts"]
        FIND["finder-service (:8086)<br/>Document & Report Explorer"]
        LOC["location-service (:8087)<br/>VN Geo Hierarchy & Landmarks"]
        AI["ai-service (:8088)<br/>Gemini AI Concierge & RAG"]
        SUP["support-service (:8089)<br/>Complaints & Live Chat"]
        BLOG["blog-service (:8090)<br/>Travel Editorial & SEO"]
    end

    subgraph DATA["Persistence & File Storage"]
        DB_MAIN[("PostgreSQL: postgres<br/>(PMS, Finance, Jobs, Settings)")]
        DB_USERS[("PostgreSQL: stay_users<br/>(Users, RBAC, Audit Logs)")]
        DB_EXT[("PostgreSQL: 5 Domain DBs<br/>location_db | stay_blog | stay_ai<br/>stay_notifications | stay_support")]
        FS[("Local Filesystem: finder/<br/>documents/ | reports/ | backups/ | logs/")]
    end

    UI -->|"HTTP/HTTPS + JWT + SSE"| GW
    GW -->|"Signed X-Gateway-Signature"| UMS
    GW -->|"Signed X-Gateway-Signature"| PMS
    GW -->|"Signed X-Gateway-Signature"| PAY
    GW -->|"Signed X-Gateway-Signature"| JOB
    GW --> NOTI & FIND & LOC & AI & SUP & BLOG

    UMS -.->|"Push RBAC Refresh (X-Internal-Secret)"| GW
    UMS -.->|"Push RBAC Refresh"| PMS
    JOB -->|"Internal Batch HTTP Calls"| PAY
    JOB -->|"Internal Batch HTTP Calls"| PMS
    JOB -->|"Write CSV Reports"| FS
    UMS -->|"Archive Audit CSV 23:55"| FS
    FIND -->|"Read/List/Preview"| FS

    UMS --> DB_USERS
    PMS & PAY & JOB --> DB_MAIN
    NOTI & LOC & AI & SUP & BLOG --> DB_EXT
```

### T1.2 Danh mục 11 Microservices & Tech Stack

| STT | Service Name | Port | Database | Framework / Runtime | Trách nhiệm Chính |
| :-: | :--- | :-: | :--- | :--- | :--- |
| 1 | `api-gateway` | `8080` | *(In-memory RBAC Cache)* | Spring Cloud Gateway (WebFlux) | Định tuyến tập trung, xác thực JWT, kiểm tra RBAC thời gian thực, ký HMAC-SHA256. |
| 2 | `user-management-service` | `8081` | `stay_users` | Spring Boot MVC + JPA | Đăng nhập/đăng ký, nguồn chân lý RBAC (Platform & Agent), Push-sync cache, Audit Log, VIP, Traffic. |
| 3 | `product-management-service` | `8082` | `postgres` | Spring Boot MVC + JPA | Tài sản, hạng phòng, phòng vật lý, giá động, đặt phòng Online/Offline, PMS, Housekeeping, Gói thuê bao, Review, Voucher. |
| 4 | `notification-service` | `8083` | `stay_notifications` | Spring Boot MVC + JPA + SSE | Thông báo đẩy thời gian thực (SSE), trạng thái đã đọc/chưa đọc, lịch sử thông báo đa vai trò. |
| 5 | `payment-service` | `8084` | `postgres` | **Spring WebFlux + R2DBC** | Kế toán kép, Ví điện tử Host (`SSW-...`), Escrow, Quyết toán Payout, Ăn chia No-Show, Công nợ Offline, Quỹ sàn, Cấu hình thuế/phí. |
| 6 | `job-service` | `8085` | `postgres` | Spring Boot MVC + JPA + Scheduling | 10 tác vụ định kỳ, khóa phân tán `job_locks`, Fleet RAM monitor, Safe-Mode, xuất báo cáo CSV i18n. |
| 7 | `finder-service` | `8086` | *(Filesystem `finder/`)* | Spring Boot MVC | Quản lý, duyệt cây thư mục, tải xuống & xem trước tài liệu/báo cáo trong `finder/`. |
| 8 | `location-service` | `8087` | `location_db` | Spring Boot MVC + JPA | Danh mục Tỉnh/Thành, Quận/Huyện, Phường/Xã và điểm du lịch nổi bật. |
| 9 | `ai-service` | `8088` | `stay_ai` | Spring Boot MVC + Gemini API | Trợ lý AI tư vấn du lịch, tìm phòng theo ngữ cảnh và tóm tắt đánh giá. |
| 10 | `support-service` | `8089` | `stay_support` | Spring Boot MVC + JPA | Khiếu nại đặt phòng, hội thoại trực tiếp User–Agent–Admin, đếm tin chưa đọc. |
| 11 | `blog-service` | `8090` | `stay_blog` | Spring Boot MVC + JPA | Cẩm nang du lịch, bài viết SEO, chuyên mục & quản lý nội dung biên tập. |
| 12 | `stay-manager-ui` | `4200` | — | Angular 17 Standalone + TailwindCSS | SPA tích hợp 3 cổng: Public OTA, Agent Portal, Admin Portal; hỗ trợ 3 ngôn ngữ (`vi`/`en`/`ja`). |

### T1.3 Sơ đồ Thực thể Quan hệ Cốt lõi (Core ER Diagram)

```mermaid
erDiagram
    USERS ||--o{ AGENT_ROLE_CONFIGS : "owner_agent_username"
    USERS ||--o{ PROPERTIES : "host_id"
    USERS ||--o| HOST_ACCOUNT_BALANCES : "host_id (wallet_code)"
    USERS ||--o| PARTNER_TAX_PROFILES : "host_id"
    USERS ||--o{ HOTEL_SUBSCRIPTIONS : "host_id"

    SUBSCRIPTION_PLANS ||--o{ HOTEL_SUBSCRIPTIONS : "plan_id"
    PROPERTIES ||--o{ ROOM_TYPES : "property_id"
    ROOM_TYPES ||--o{ ROOMS : "room_type_id"
    PROPERTIES ||--o{ ROOMS : "property_id"
    PROPERTIES ||--o{ BOOKINGS : "property_id"
    ROOMS ||--o{ BOOKINGS : "room_id"
    CUSTOMERS ||--o{ BOOKINGS : "customer_id"

    BOOKINGS ||--o{ SERVICE_ORDERS : "booking_id"
    BOOKINGS ||--o{ INVOICES : "booking_id"
    BOOKINGS ||--o{ PAYMENTS : "booking_id"
    BOOKINGS ||--o{ FINANCIAL_LEDGER : "booking_id"
    BOOKINGS ||--o{ RECONCILIATION_RECORDS : "booking_id"

    HOST_ACCOUNT_BALANCES ||--o{ SETTLEMENTS : "host_id"
    HOST_ACCOUNT_BALANCES ||--o{ LEDGER_TRANSACTIONS : "host_id"
    FINANCE_ACCOUNTS ||--o{ FINANCE_JOURNAL_LINES : "account_id"
    FINANCE_JOURNAL_ENTRIES ||--o{ FINANCE_JOURNAL_LINES : "entry_id"

    SCHEDULED_JOB_CONFIGS ||--o{ JOB_RECORDS : "job_type"
    SCHEDULED_JOB_CONFIGS ||--o| JOB_LOCKS : "job_name"
```

---

## T2. MÔ HÌNH TÌM KIẾM OTA, GIÁ ĐỘNG, VAT & ĐẶT PHÒNG (ONLINE / OFFLINE)

### T2.1 Luồng Tìm kiếm, Trạng thái Bộ lọc & Liên kết Phòng–Khách sạn

- **Khớp chính xác Hạng phòng ↔ Khách sạn:**
  - Mỗi bản ghi `room_types` luôn gắn chặt với `property_id` của khách sạn sở hữu. Endpoint tìm kiếm công khai (`GET /api/v1/public/properties/search` và `/api/v1/public/room-types`) trả về cặp định danh `(propertyId, roomTypeId)` đồng bộ để tránh lỗi định tuyến nhầm sang khách sạn khác khi nhấp vào thẻ hạng phòng.
  - Ở phía Angular (`search-results.component.ts`), điều hướng chi tiết phòng luôn truyền cả `propertyId` và `roomTypeId` đồng thời **lưu ngữ cảnh bộ lọc tìm kiếm** (từ khóa, ngày nhận/trả, số khách, giá, danh sách kết quả gần nhất) vào query params & session state, giúp người dùng nhấn **Quay lại (Back)** không bị mất danh sách tìm kiếm vừa lọc.
- **Công cụ Giá động (`dynamic_price_rules`):**
  - Tính giá phòng theo ngày cuối tuần, mùa cao điểm, ngày lễ hoặc ưu đãi đặt sớm, kết hợp voucher (`promotion_vouchers`) và quyền lợi VIP (`user-management-service`).

### T2.2 Quy tắc Tính VAT (Included vs. Excluded) & Công thức Tổng hóa đơn

Mỗi khách sạn hoặc hạng phòng có cờ cấu hình thuế VAT (`vatIncluded: boolean`, cấu hình tại cấp Host/Property kết hợp thuế suất chuẩn từ `platform_system_settings` / `finance_fee_tax_configs`, mặc định `8%` hoặc `10%`):

| Chế độ Cấu hình của Host | Công thức Tổng tiền Khách thanh toán (`GrandTotal`) | Tách Giá trước thuế (`NetBase`) & Thuế VAT (`VatAmount`) | Hiển thị UI cho Khách hàng |
| :--- | :--- | :--- | :--- |
| **Đã bật "Giá đã bao gồm VAT" (`vatIncluded = true`)** | `GrandTotal = RoomPrice` (không cộng thêm VAT) | `NetBase = round(GrandTotal / (1 + vatRate))`<br>`VatAmount = GrandTotal - NetBase` | Nhãn minh bạch: *"Đã bao gồm thuế VAT"* |
| **Tắt "Giá chưa bao gồm VAT" (`vatIncluded = false`)** | `VatAmount = round(RoomPrice * vatRate)`<br>`GrandTotal = RoomPrice + VatAmount` | `NetBase = RoomPrice`<br>`VatAmount = GrandTotal - RoomPrice` | Tách dòng rõ trên hóa đơn: *Giá phòng + Thuế VAT (X%) = Tổng thanh toán* |

> **Nguyên tắc Kế toán Bất biến:** Thuế VAT là nghĩa vụ thu hộ nộp Ngân sách Nhà nước — **KHÔNG BAO GIỜ bị trừ vào Hoa hồng sàn (Commission)** và hoa hồng chỉ tính trên doanh thu ròng/giá phòng theo đúng cấu hình thuế/phí.

### T2.3 Xử lý Đặt phòng Online vs. Offline Walk-in & Thanh toán Trả phòng

- **Thực thể `Booking.java` (`product-management-service`):**
  - Trường `booking_type` (`NOT NULL`) chuẩn hóa qua `@PrePersist` (mặc định `ONLINE` hoặc `DIRECT_WALKIN` / `OFFLINE` khi lễ tân tạo đơn trực tiếp, bảo vệ tuyệt đối lỗi HTTP 500 `not-null constraint`).
  - Phân biệt rõ 2 luồng tại thời điểm **Check-out (Trả phòng)**:
    1. **Đơn Online đã thanh toán trước (`paymentStatus = PAID`):**
       - Tiền phòng đã được sàn thu hộ (Escrow). Khi khách trả phòng, nếu **không** phát sinh dịch vụ bổ sung → lễ tân bấm **Hoàn tất Trả phòng** ngay với `amountDueAtCheckout = 0 VNĐ`.
       - Nếu khách dùng thêm Minibar/Giặt ủi/Spa (`service_orders`) → hóa đơn trả phòng **chỉ thu đúng phần phụ thu dịch vụ phát sinh**.
    2. **Đơn Offline / Walk-in hoặc Online trả tại khách sạn (`paymentStatus != PAID`):**
       - Tính toàn bộ tiền phòng + phụ thu dịch vụ + VAT theo quy trình chuẩn.
       - Ngay khi khách thanh toán tiền mặt/POS tại quầy và trả phòng, hệ thống tự động gọi `payment-service` **ghi nhận Công nợ Sàn (Host Offline Debt)** gồm: *Hoa hồng sàn + Thuế VAT nghĩa vụ nộp hộ* (nếu áp dụng) vào bảng công nợ để cuối tháng Auto-Job đối trừ từ Ví Host.

---

## T3. PHÂN HỆ QUẢN TRỊ KHÁCH SẠN (PMS) & GÓI THUÊ BAO (SUBSCRIPTION QUOTA)

### T3.1 Kiến trúc PMS, Sơ đồ Phòng & Agent Dashboard

- **Agent Executive Dashboard (`host-analytics.component.ts`):**
  - Dải 4 thẻ KPI trọng tâm: *Doanh thu & ADR*, *Công suất phòng & RevPAR*, *Ví điện tử Host / Tiền chờ chi trả / Công nợ*, *Dòng tiền ròng*.
  - **Trung tâm Điều hành Lễ tân 4 tab** (Sắp đến hôm nay, Đang lưu trú, Sắp trả phòng, Chờ xác nhận), ma trận 5 trạng thái phòng (`AVAILABLE`, `OCCUPIED`, `DIRTY`, `MAINTENANCE`, `RESERVED`), biểu đồ doanh thu theo kênh và bảng dịch vụ/dòng tiền chuyển đổi linh hoạt.
- **Sắp xếp & Lọc Dữ liệu:** Toàn bộ bảng quản lý đơn đặt phòng, hoàn hủy, hóa đơn, công nợ đều `ORDER BY id DESC` (mới nhất lên đầu) và hỗ trợ lọc dải ngày/tháng (`fromDate`, `toDate`) **trực tiếp bằng SQL ở Backend** (không lọc giả trên bộ nhớ UI).

### T3.2 Ràng buộc Quota Gói Thuê bao & Tự động Gia hạn (Auto-Renew)

| Gói Thuê bao (`subscription_plans`) | Hạn mức Phòng tối đa | Hạn mức Nhân sự tối đa | Tính năng Quản trị Khác |
| :--- | :-: | :-: | :--- |
| **FREE** | `20` phòng | `5` nhân viên | Đầy đủ vận hành PMS cốt lõi |
| **BASIC** | `50` phòng | `10` nhân viên | Mở rộng quản lý chi nhánh & báo cáo |
| **PRO / ENTERPRISE** | Tăng theo bậc cấu hình | Tăng theo bậc cấu hình | Không giới hạn / ưu tiên hiển thị OTA |

- **Kiểm soát vượt Quota:** Khi Host tạo thêm phòng hoặc thêm tài khoản nhân sự vượt quá hạn mức gói hiện tại trong `hotel_subscriptions`, Backend trả mã lỗi quota có cấu trúc; Frontend hiển thị **Modal trung tâm màn hình** (không dùng Toast góc phải) kèm thông tin số lượng hiện tại/hạn mức và nút hành động trực tiếp **Nâng cấp gói ngay**.
- **Tự động Gia hạn hàng tháng (`autoRenew`):**
  - Host sử dụng gói trả phí có nút gạt **Tự động gia hạn (Auto-Renew)** trên màn hình Gói thuê bao.
  - Khi `autoRenew = true`: Auto-Job `SUBSCRIPTION_AUTO_RENEW` tự động kiểm tra ngày hết hạn và trích trừ trực tiếp từ **Ví điện tử Host** (`host_account_balances`), phát hành `subscription_invoices` và gia hạn chu kỳ mới.
  - Khi `autoRenew = false`: hệ thống chỉ gửi thông báo nhắc gia hạn để Host tự quyết định.

---

## T4. ĐỘNG CƠ TÀI CHÍNH WEBFLUX R2DBC, VÍ ĐIỆN TỬ & KẾ TOÁN KÉP

### T4.1 Luồng Tiền Escrow, Chi trả 18:00, Ăn chia No-Show & Công nợ Offline

```mermaid
flowchart LR
    U["Khách hàng (User)<br/>Thanh toán Online 100%"] -->|"Thu hộ vào Quỹ Sàn"| ESC["Escrow Sàn SmartStay<br/>(Platform Bank Fund)"]

    ESC -->|"1. Khách ĐÃ Check-in<br/>Auto-Job 18:00 hàng ngày"| PAYOUT["Chi trả vào Ví Host<br/>NetPayout = Gross - VAT - Commission"]
    ESC -->|"2. Khách No-Show / Hủy muộn<br/>Auto-Job quét No-Show"| SPLIT["Ăn chia No-Show<br/>Sau thuế = Gross - VAT<br/>Host = 40% × Sau thuế (0% Commission)<br/>Sàn giữ = 60% × Sau thuế"]

    OFF["Đơn Offline / Walk-in<br/>Khách trả tiền mặt tại quầy"] -->|"Check-out hoàn tất"| DEBT["Ghi Công nợ Phí Sàn<br/>(Commission + VAT)"]
    DEBT -->|"Auto-Job cuối tháng"| DEDUCT{"Số dư Ví Host<br/>có đủ trừ nợ?"}
    DEDUCT -->|"Đủ tiền"| AUTO_OK["Trừ thẳng Ví Host<br/>& Quyết toán Công nợ"]
    DEDUCT -->|"Thiếu tiền"| WARN["Gửi cảnh báo thanh toán<br/>Quá hạn 2 ngày → Tự động KHÓA tài khoản Host"]

    PAYOUT --> WALLET["Ví điện tử Host<br/>SSW-hostId-hash"]
    SPLIT --> WALLET
    WALLET -->|"Host rút tự do (không cần duyệt)"| BANK["Tài khoản Ngân hàng Host<br/>(Đã liên kết)"]
```

### T4.2 Công thức Tài chính Bắt buộc & Cấu hình Thuế/Phí Đa nguồn thu

1. **Chi trả Check-in hàng ngày (18:00 — cấu hình động trong Admin):**
   - `Gross = Tổng tiền khách đã trả`
   - `VAT = Gross - round(Gross / (1 + vatRate))` *(nếu giá gồm VAT)* hoặc `VAT` đã tách sẵn.
   - `NetRevenue = Gross - VAT`
   - `PlatformCommission = round(NetRevenue * commissionRate)` *(mặc định 5% hoặc theo `commission_rules`)*
   - `HostPayout = NetRevenue - PlatformCommission` → cộng vào Ví Host (`host_account_balances.available_balance`) và trừ tương ứng Quỹ Tiền mặt Ngân hàng Sàn (`finance_accounts`).
2. **Ăn chia No-Show / Khách không đến nhận phòng (Không tính Hoa hồng 5%):**
   - Ví dụ chuẩn nghiệp vụ: Khách đã trả `1,000` (đã gồm thuế VAT `8%`).
   - Bước 1 — Loại thuế VAT nộp Nhà nước: `AfterTax = 1,000 - 80 = 920` (hoặc theo cấu hình tỷ lệ thuế của loại nguồn thu `NOSHOW_SPLIT`).
   - Bước 2 — Chia tỷ lệ theo cấu hình Admin (`noshow_host_share_percent`, mặc định `40%`):
     - `HostShare = 920 × 40% = 368` (chuyển thẳng vào Ví Host, **tuyệt đối không trừ thêm 5% hoa hồng**).
     - `PlatformShare = 920 - 368 = 552` (doanh thu nền tảng giữ lại).
3. **Cấu hình Thuế & Phí Đa nguồn thu (`finance_fee_tax_configs`):**
   - Admin có thể tùy biến tỷ lệ thuế (`0%` → `N%`) và phí nền tảng riêng cho từng nguồn thu của sàn: Đặt phòng OTA, Ăn chia No-Show, Gói thuê bao khách sạn, OTA Boost quảng bá, Phí rút tiền, Dịch vụ cộng thêm.

### T4.3 Ví Điện tử Host (`SSW-<hostId>-<hash>`), Rút tiền Tự do & Quỹ Sàn

- **Định danh Ví duy nhất:** Mỗi Host có đúng 1 bản ghi `host_account_balances` gắn `wallet_code` điện tử duy nhất theo chuẩn `SSW-<hostId>-<uniqueHash>` đi kèm `host_id`.
- **Rút tiền Tự do (Self-Service Withdrawal) & Chống Double-Spend (Atomic SQL):** Host liên kết nhiều tài khoản ngân hàng (chọn từ danh sách ngân hàng chuẩn Việt Nam) trong trang *Ngân hàng nhận tiền & Hồ sơ Thuế*, và được phép **tạo lệnh rút từ Ví về Ngân hàng ngay lập tức mà không cần Sàn phê duyệt**. Để chặn tuyệt đối Race Condition rút vượt số dư khi gửi nhiều yêu cầu đồng thời trên WebFlux, `FinanceService.createSettlement()` thực thi lệnh SQL nguyên tử khóa mức dòng PostgreSQL: `UPDATE host_account_balances SET available_payout_balance = available_payout_balance - :amount WHERE host_id = :hostId AND COALESCE(available_payout_balance, 0) >= :amount` (từ chối ngay nếu `rowsUpdated == 0`).
- **Cô lập Dữ liệu Chéo Host (Anti-IDOR) & Duyệt Cấp cao Fail-Closed:** `ReactiveJwtAuthFilter` nạp danh tính đã xác thực HMAC/JWT (`userId`, `parentAgentId`, `roles`, `subRole`, `actions`) vào `ServerWebExchange`; mọi API `/host/{hostId}/**`, `/ledger`, `/settlements` bắt buộc kiểm tra `canAccessHost()` (non-Admin bị chặn gọi `PLATFORM_WALLET_PAYOUT`), và `seniorApproveSettlement` áp dụng nghiêm ngặt cơ chế **Fail-Closed** (từ chối `403` nếu thiếu thuộc tính xác thực cấp cao).
- **Sao kê chuẩn Ngân hàng & Biên lai Điện tử:**
  - Mọi giao dịch nhận tiền từ Sàn, ăn chia No-Show, trừ công nợ, gia hạn gói, rút ngân hàng đều ghi bút toán vào `ledger_transactions` + `finance_journal_entries`/`finance_journal_lines` kèm **Số dư trước giao dịch (`balance_before`)**, **Biến động (`amount`)**, **Số dư sau giao dịch (`balance_after`)**, **Mã đơn tham chiếu (`BK-xxx`)** và xuất được **Biên lai giao dịch điện tử** chuẩn hóa đơn.
- **Tạo Phiếu Quyết toán Hàng loạt (Batch Settlement):** Trên Admin Finance, ô chọn Đối tác Host mở modal danh sách có tìm kiếm + checkbox chọn nhiều Host cùng lúc; khi xác nhận, Backend sinh **riêng 01 phiếu quyết toán (`settlements`) cho từng Host**.

### T4.4 Lưu ý Kỹ thuật Quan trọng với Spring WebFlux R2DBC

- `payment-service` chạy hoàn toàn **Reactive (WebFlux + R2DBC PostgreSQL)** (`ConnectionFactory` non-blocking).
- **Quy tắc Bắt buộc đối với `@Transactional`:** Tuyệt đối **KHÔNG đặt `@Transactional(readOnly = true)` ở cấp Class** cho các Service chứa hàm `@Scheduled void` (như `FinanceService.java`), vì `R2dbcTransactionManager` chỉ bọc được phương thức trả về `Publisher` (`Mono`/`Flux`); nếu đặt ở cấp class sẽ gây `IllegalStateException` khi gọi method `void`. Thay vào đó, chỉ đặt `@Transactional` trực tiếp trên từng method trả về `Mono<?>` / `Flux<?>`.
- Mọi query SQL JOIN trong `payment-service` sử dụng `DatabaseClient` phải kiểm tra khớp chính xác tên cột bảng `bookings` (ví dụ `b.guest_name` / `b.customer_name` tùy schema thực tế).

---

## T5. JOB SERVICE, ĐIỀU TIẾT TÀI NGUYÊN CỤM & HỆ THỐNG BÁO CÁO CSV i18n

### T5.1 Danh mục 10 Auto-Jobs & Bảo vệ SuperAdminAccessGuard

`job-service (:8085)` quản trị toàn bộ tác vụ chạy ngầm định kỳ (`scheduled_job_configs`), đồng thời tách bạch 2 cơ chế: **Chạy ngầm tự động** và **Phê duyệt thủ công cấp cao** (đối với phiếu chi/quyết toán cần duyệt).

| STT | `job_type` | Lịch mặc định / Cron | Chức năng Nghiệp vụ | Xuất Báo cáo CSV Tự động |
| :-: | :--- | :--- | :--- | :-: |
| 1 | `HOST_DAILY_CHECKIN_PAYOUT` | Hàng ngày `18:00` (cấu hình được) | Quét các đơn Online đã Check-in → gọi `payment-service` chi trả tiền sau thuế & hoa hồng vào Ví Host. | **Có** (`finder/reports/HOST_DAILY_CHECKIN_PAYOUT/...`) |
| 2 | `MONTHLY_DEBT_COLLECTION` | Cuối tháng / Định kỳ | Thu công nợ phí sàn đơn Offline từ Ví Host; thiếu tiền gửi cảnh báo; quá hạn **2 ngày** → khóa tài khoản Host. | **Có** (`finder/reports/MONTHLY_DEBT_COLLECTION/...`) |
| 3 | `NOSHOW_REVENUE_SPLIT` | Hàng ngày sau giờ nhận phòng | Quét đơn quá giờ Check-in khách không tới → chuyển No-Show & chia `40%` sau thuế cho Host (0% Commission). | Nhật ký `job_records` |
| 4 | `SUBSCRIPTION_AUTO_RENEW` | Hàng ngày `00:30` | Tự động trừ Ví Host để gia hạn các gói thuê bao bật `autoRenew = true`. | Nhật ký `job_records` |
| 5 | `BOOKING_AUTO_EXPIRE` | Mỗi 10–15 phút | Hủy tự động các đơn Online quá hạn thanh toán để giải phóng quỹ phòng trống. | Nhật ký `job_records` |
| 6 | `HOUSEKEEPING_AUTO_ASSIGN` | Định kỳ | Sinh công việc dọn phòng tự động khi phòng chuyển trạng thái `DIRTY` sau Check-out. | Nhật ký `job_records` |
| 7 | `DYNAMIC_PRICING_SYNC` | Hàng đêm | Đồng bộ bảng giá động theo mùa/cuối tuần và ngày lễ. | Nhật ký `job_records` |
| 8 | `FLEET_MEMORY_GUARD` | Mỗi 30–60 giây | Giám sát RAM cụm 11 services, kích hoạt Safe-Mode nếu vượt ngưỡng cấu hình. | `resource_audit_logs` |
| 9 | `AUDIT_LOG_DAILY_ARCHIVE` | Hàng ngày `23:55` *(chạy ở `user-management-service`)* | Tự động kết xuất Nhật ký Kiểm toán trong ngày ra file CSV lưu kho. | **Có** (`finder/reports/SYSTEM_AUDIT_LOG/...`) |
| 10 | `REVIEW_TRUST_SCORE_RECALC` | Hàng đêm | Tổng hợp điểm đánh giá trung bình, tỷ lệ phản hồi và hạng uy tín khách sạn. | Nhật ký `job_records` |

- **Khóa chặt Quyền Thực thi (Chỉ SuperAdmin):**
  - Endpoint `POST /api/v1/jobs/scheduled/{jobType}/run-now` trong `AutomationJobController` bắt buộc đi qua `SuperAdminAccessGuard.requireSuperAdmin(request)` + quyền RBAC `JOB_ENGINE_SUPER_ADMIN`.
  - Agent/Host **không có quyền** chạy job (trả về `HTTP 403 Forbidden`), quyền `AUTO_JOB_RUN` đã bị loại bỏ khỏi toàn bộ `agent_role_configs` và phần giám sát tác vụ chạy ngầm đã được ẩn hoàn toàn trên giao diện Agent.

### T5.2 Fleet RAM Monitor, Safe-Mode & Khóa Phân tán `job_locks`

- **Khóa phân tán (`job_locks`):** Trước khi một Auto-Job khởi chạy, `job-service` thực hiện atomic lock trên bảng `job_locks` (kèm `locked_until` TTL) để ngăn chặn chạy trùng lặp nếu có nhiều instance hoặc bấm chạy tay trùng giờ Cron.
- **Anti-Hang Polling trên UI (`/admin/jobs`):** Khi `job-service (:8085)` tạm dừng hoặc không phản hồi, UI tự động chuyển sang chế độ chờ thông minh (tạm dừng vòng lặp 5s, chỉ kiểm tra lại mỗi 30s hoặc khi bấm *Thử kết nối lại*) để tránh treo trình duyệt.

### T5.3 Pipeline Xuất Báo cáo Tự động & Thủ công (`finder/reports/`)

- **Cấu trúc Thư mục Lưu trữ Chuẩn:**
  ```text
  finder/reports/
  ├── HOST_DAILY_CHECKIN_PAYOUT/<YYYY>/<MM>/<DD>/payout_<YYYYMMDD>_<HHmmss>.csv
  ├── MONTHLY_DEBT_COLLECTION/<YYYY>/<MM>/<DD>/debt_collection_<YYYYMMDD>_<HHmmss>.csv
  └── SYSTEM_AUDIT_LOG/<YYYY>/<MM>/<DD>/audit_log_<YYYYMMDD>.csv
  ```
- **Thiết kế Nội dung Báo cáo (`JobReportGeneratorService`):**
  - Tên file ngắn gọn, dễ tra cứu qua Finder (`/admin/finder`).
  - Các cột bắt buộc đảm bảo **khả năng truy vết đơn đặt phòng**: `bookingCode (BK-xx)`, `customerName`, `propertyName`, `roomNumber`, `checkInDate`, `settlementCode`, số tiền gốc/thuế/hoa hồng/thực nhận và trạng thái.
- **Xuất CSV Thủ công trên UI (`/admin/jobs` & `/admin/audit-logs`):**
  - Bộ lọc kết hợp 2 chiều: **Loại Job (`jobType`) + Khoảng ngày (`fromDate`, `toDate`)** (xử lý query dưới Backend).
  - **Ràng buộc Xuất CSV Lịch sử Job:** Chỉ cho phép xuất CSV khi Admin đã chọn **một loại Job cụ thể** (chặn xuất khi đang chọn `ALL`) để đảm bảo schema cột chuẩn xác tuyệt đối theo từng loại nghiệp vụ.
  - **Đa ngôn ngữ (i18n):** Tiêu đề cột (CSV Header) tự động dịch theo ngôn ngữ giao diện người dùng đang chọn (`vi`, `en`, `ja`) kèm UTF-8 BOM (`\uFEFF`) để mở trực tiếp trên Excel không lỗi font tiếng Việt/Nhật.

---

## T6. HỆ THỐNG THÔNG BÁO REALTIME SSE, BADGE ĐẾM NGƯỢC & KIỂM TOÁN (AUDIT LOG)

### T6.1 Kiến trúc SSE & Quản lý Badge Thông báo Chưa đọc

- **Kênh Đẩy Realtime:** `notification-service (:8083)` mở kết nối Server-Sent Events (`GET /api/v1/notifications/stream`) qua API Gateway để đẩy thông báo tức thì xuống trình duyệt User, Agent và Admin.
- **Hệ thống Badge Đỏ Đếm Ngược Theo Trạng thái Chưa xử lý / Chưa đọc:**
  - **Đơn đặt phòng & Hoàn hủy:** Đếm số đơn mới ở trạng thái chờ xác nhận / yêu cầu hủy chưa xử lý; tự động giảm ngay khi lễ tân/Admin duyệt.
  - **Khiếu nại & Hỗ trợ (`support-service`):** Chỉ tăng badge khi có **tin nhắn mới từ User mà nhân sự chưa đọc**; ngay khi mở hội thoại đọc tin, hệ thống gọi API đánh dấu đã đọc và **trừ trực tiếp số badge**.
  - **Đánh giá & Kiểm duyệt (`property_reviews`):** Đếm số đánh giá mới chưa phản hồi / chờ kiểm duyệt và trừ ngay khi hoàn tất duyệt hoặc phản hồi.
  - **Thiết kế Giao diện Thông báo:** Tinh giản, độ tương phản rõ ràng, phân tách tab chưa đọc / tất cả, loại bỏ hiệu ứng màu mè gây nhiễu mắt.

### T6.2 Nhật ký Kiểm toán Hệ thống (`platform_audit_logs`) & Lưu trữ CSV 23:55

- **Nguồn lưu trữ:** `user-management-service (:8081)` ghi toàn bộ hành động nhạy cảm (đăng nhập, thay đổi quyền RBAC, sửa cấu hình hệ thống, khóa tài khoản, duyệt tài chính, chạy Auto-Job thủ công) vào `stay_users.platform_audit_logs`.
- **Truy vấn & Xuất Báo cáo (`PlatformAuditLogController`, `PlatformAuditLogService`):**
  - Lọc kết hợp đa điều kiện ở Backend: `action`, `module`, `actor`, `fromDate`, `toDate`.
  - Hỗ trợ xuất CSV theo bộ lọc đang chọn với header đa ngôn ngữ `vi`/`en`/`ja`.
  - Tích hợp Cron job lưu trữ tự động lúc **23:55 hàng ngày** (và nút lưu kho thủ công) xuất vào `finder/reports/SYSTEM_AUDIT_LOG/<YYYY>/<MM>/<DD>/audit_log_<YYYYMMDD>.csv`.

---

## T7. BẢO MẬT ZERO-TRUST, PHÂN QUYỀN ĐỘNG RBAC & XÁC THỰC HMAC-SHA256 (DEEP-DIVE)

### T7.1 Mô hình Phân quyền 3 Tầng & Các Bảng CSDL RBAC

Hệ thống sử dụng mô hình **Dynamic RBAC 3 tầng** quản lý tập trung tại `stay_users` (`user-management-service`) và cưỡng chế thời gian thực tại `api-gateway`:

| Bảng CSDL (`stay_users`) | Vai trò trong Chuỗi Phân quyền | Trường Cốt lõi |
| :--- | :--- | :--- |
| `users` | Danh tính người dùng & ngữ cảnh chủ sở hữu | `id`, `username`, `role` (`ADMIN`/`AGENT`/`USER`), `sub_role`, `parent_agent_id`, `property_id`, `valid_flag` (`1=ACTIVE`, `2=DELETED`, `3=LOCKED`) |
| `platform_role_configs` | Định nghĩa quyền cho nhân sự nội bộ Sàn (`ADMIN` với `sub_role` không phải `SUPER_ADMIN`) | `role_code`, `allowed_actions` (JSON/CSV), `allowed_modules` |
| `agent_role_configs` | Định nghĩa quyền động do từng Chủ khách sạn (Host) cấu hình riêng cho nhân viên của mình | `owner_agent_username`, `role_code`, `allowed_actions`, `allowed_modules` |
| `api_endpoint_permissions` | Bảng ánh xạ động `HTTP Method + Ant Path Pattern → Required Permission Code` | `http_method`, `path_pattern`, `required_permission`, `active` |

- **Quy tắc Bất biến (BR-05 & SuperAdmin Isolation):**
  - Quyền wildcard `*` **CHỈ được cấp** cho tài khoản có `role = ADMIN` VÀ `sub_role ∈ {SUPER_ADMIN, ADMIN}`.
  - Mọi tài khoản Host (`AGENT`) và Nhân viên Host (`sub_role` thuộc `owner_agent_username`) đều bị lọc nghiêm ngặt qua `AgentRbacService.resolveEffectiveActions()` và **không bao giờ** kế thừa các quyền hệ thống nhạy cảm như `JOB_ENGINE_SUPER_ADMIN`.

### T7.2 Sơ đồ Tuần tự Đăng nhập & Nạp Quyền (Login & JWT Minting)

```mermaid
sequenceDiagram
    autonumber
    participant Client as Angular UI (:4200)
    participant GW as API Gateway (:8080)
    participant Auth as AuthenticationService (:8081)
    participant UDS as CustomUserDetailsService
    participant RBAC as AgentRbacService
    participant JWT as JwtTokenProvider
    participant DB as PostgreSQL (stay_users)

    Client->>GW: POST /api/v1/auth/login (username, password)
    GW->>Auth: Forward (Public Auth Whitelist)
    Auth->>DB: Query raw valid_flag (2=DELETED, 3=LOCKED)
    alt Tài khoản bị khóa hoặc đã xóa
        Auth-->>Client: 403 / 401 (Thông báo rõ lý do khóa/xóa)
    else Tài khoản hợp lệ (valid_flag=1)
        Auth->>UDS: authenticationManager.authenticate()
        UDS->>DB: Load User entity
        UDS->>RBAC: enrichDynamicRbac(user)
        alt ADMIN + (SUPER_ADMIN / ADMIN)
            UDS->>UDS: Gán effectiveActions=["*"], effectiveModules=["*"]
        else Platform Staff / Agent / Agent Staff
            RBAC->>DB: Đọc platform_role_configs / agent_role_configs
            RBAC-->>UDS: Trả về effectiveActions & effectiveModules đã lọc BR-05
        end
        Auth->>JWT: generateToken(userDetails) [HS512, 9 claims]
        JWT-->>Auth: Signed JWT Access Token
        Auth-->>Client: 200 OK { token, user, allowedActions, allowedModules }
    end
```

### T7.3 Sơ đồ Luồng Xác thực tại API Gateway & Chống Giả mạo Header

```mermaid
flowchart TD
    REQ["HTTP Request từ Client<br/>(Bearer JWT)"] --> STRIP["Bước 1: Strip 15 Spoofable Headers<br/>(X-Username, X-User-Id, X-User-Role, X-User-Roles,<br/>X-Sub-Role, X-Owner-Agent, X-Parent-Agent-Id, X-Internal-Secret, X-Gateway-Signature...)"]
    STRIP --> PUB{"Bước 2: Route thuộc<br/>Public Whitelist theo Method?<br/>(Chỉ GET /actuator/health, POST /auth/login...)"}
    PUB -->|"Có"| FWD_PUB["Forward trực tiếp xuống Service"]
    PUB -->|"Không"| VERIFY{"Bước 3: Verify JWT HS512<br/>chữ ký & hạn sử dụng?"}
    VERIFY -->|"Sai / Hết hạn"| R401["Trả về HTTP 401 Unauthorized"]
    VERIFY -->|"Hợp lệ"| LIVE["Bước 4: RbacPolicyService.resolveLivePolicy()<br/>Tra cứu quyền LIVE trong volatile RbacSnapshot<br/>(Không tin mù quáng vào claims cũ trong JWT!)"]
    LIVE --> MATCH["Bước 5: AntPathMatcher so khớp chính xác<br/>Method + Path Specificity (exact > prefix > wildcard)"]
    MATCH --> EVAL{"Bước 6: evaluateAccess()<br/>liveActions có chứa requiredPermission?"}
    EVAL -->|"Không đủ quyền"| R403["Trả về HTTP 403 Forbidden"]
    EVAL -->|"Được phép"| SIGN["Bước 7: GatewaySignatureUtil.sign()<br/>HMAC-SHA256(timestamp|username|subRole|ownerAgent|liveActions|liveModules)<br/>Đính kèm X-Gateway-Timestamp & X-Gateway-Signature"]
    SIGN --> FWD["Forward sang Downstream Microservice"]
```

### T7.4 Sơ đồ Đồng bộ Cache Tức thì (Push Sync + Polling Fallback)

```mermaid
sequenceDiagram
    autonumber
    participant Admin as Admin / Host UI
    participant UMS as user-management-service (:8081)
    participant PUB as RbacCacheSyncPublisher
    participant GW as api-gateway (:8080)
    participant PMS as product-management-service (:8082)

    Admin->>UMS: Lưu thay đổi Role / Endpoint Permission
    UMS->>UMS: Persist vào DB stay_users + bump RBAC version
    UMS->>PUB: bumpVersionAndNotify() (Async)

    par Push Đồng bộ Tức thì (< 50ms)
        PUB->>GW: POST /api/v1/internal/rbac/refresh (Header: X-Internal-Secret)
        GW->>GW: constantTimeEquals(secret) → Tải lại RbacSnapshot (volatile)
    and
        PUB->>PMS: POST /api/v1/internal/rbac/refresh (Header: X-Internal-Secret)
        PMS->>PMS: Tải lại ProductRbacPolicyCache
    end

    Note over GW,UMS: Fallback An toàn: GW có retryWhileEmpty (mỗi 5s lúc khởi động)<br/>và scheduledRefresh (mỗi 30s) gọi GET /api/v1/permissions/rbac-snapshot
```

### T7.5 Tham chiếu Mã nguồn Chi tiết (File, Class, Method & Line Range)

| Thành phần | Đường dẫn Mã nguồn | Class / Method & Dòng lệnh Trọng yếu | Cơ chế Kỹ thuật |
| :--- | :--- | :--- | :--- |
| **Đăng nhập & Tiền kiểm `valid_flag`** | `user-management-service/.../service/AuthenticationService.java` | `authenticate()` (`L39–L74`) | Kiểm tra trực tiếp `valid_flag` (`2=DELETED`, `3=LOCKED`) trước Spring Security để trả đúng mã lỗi khóa nợ/xóa tài khoản. |
| **Nạp Quyền Động vào UserDetails** | `user-management-service/.../security/CustomUserDetailsService.java` | `loadUserByUsername()`, `enrichDynamicRbac()` (`L26–L65`) | Giải mã `ownerAgentUsername`, chỉ cấp `*` cho `ADMIN + (SUPER_ADMIN/ADMIN)`, điền `@Transient effectiveActions` & `effectiveModules`. |
| **Engine Quyền Host & BR-05** | `user-management-service/.../service/AgentRbacService.java` | `ACTION_MODULE_MAP` (`L22–L118`), `resolveEffectiveActions()` / `extractEffectiveActions()` (`L167–L246`), `saveOrUpdateRole()` (`L268–L295`) | Tự động ánh xạ Action → Module, chặn quyền nội bộ sàn rò rỉ sang Agent, kích hoạt `syncPublisher.bumpVersionAndNotify()` sau mỗi lần lưu. |
| **Ký JWT HS512 (9 Claims)** | `user-management-service/.../security/JwtTokenProvider.java` | `generateToken()` (`L38–L95`) | Ký HS512 chứa 9 claims: `userId`, `roles`, `subRole`, `ownerAgent`, `parentAgentId`, `propertyId`, `propertyName`, `allowedActions`, `allowedModules`. |
| **Snapshot RBAC & Push Sync** | `user-management-service/.../controller/ApiEndpointPermissionController.java`<br>`.../service/RbacCacheSyncPublisher.java` | `getRbacSnapshot()` (`L59–L86`), CRUD (`L94–L168`)<br>`bumpVersionAndNotify()` (`L26–L77`) | Cung cấp toàn cảnh snapshot JSON (roles + endpoint permissions + version) và đẩy HTTP POST bất đồng bộ kèm `X-Internal-Secret`. |
| **Gateway Zero-Trust Filter** | `api-gateway/.../security/JwtAuthenticationGlobalFilter.java` | `filter()` (`order = -100`), Strip 15 headers (`L87–L103`), Whitelist tách rõ `POST`/`GET` | Xóa trắng 15 header tin cậy (`X-User-Role`, `X-Internal-Secret`, `X-Parent-Agent-Id`, `X-Gateway-*`...), đóng public `/permissions/rbac-snapshot`, `/actuator/**`, `PUT /auth/google/config`; truyền `X-Parent-Agent-Id` đã xác thực xuống downstream. |
| **Chống IDOR, Mass Assignment & Bảo vệ OTP** | `user-management-service/.../controller/UserController.java`<br>`.../service/PasswordResetService.java`<br>`.../controller/AuthController.java` | `updateUser()`, `getPublicUserProfile()`, `requireAdminOrOwnStaff()`<br>`requestPasswordReset()` (`exposeDevOtp=false`)<br>`updateGoogleAuthConfig()` (`ROLE_ADMIN`) | Chặn IDOR & Mass Assignment (`role`, `subRole`, `parentAgentId`, `isActive`, `password`) trên `PUT /users/{id}`; ẩn PII ở `/users/public/{username}`; chặn reset OTP công khai cho `ADMIN` & tắt trả `devOtpCode`; ẩn JWT `[REDACTED]` khỏi log. |
| **Cô lập Tài chính Chéo Host & Atomic Rút Ví** | `payment-service/.../security/ReactiveJwtAuthFilter.java`<br>`.../controller/FinanceController.java`<br>`.../service/FinanceService.java` | `populateVerifiedAttributes()`, `canAccessHost()`, `seniorApproveSettlement()` (Fail-Closed), `createSettlement()` (Atomic SQL) | Chống IDOR chéo `hostId` trên `/host/{hostId}/**`, `/ledger`, `/settlements`; chặn non-Admin tạo `PLATFORM_WALLET_PAYOUT`; khóa dòng PostgreSQL chống Double-Spend khi rút Ví. |
| **Bảo vệ Kho Tài liệu Finder** | `finder-service/.../config/FinderGatewayAuthFilter.java`<br>`.../service/FinderServiceImpl.java` | `doFilterInternal()` (HMAC + Admin), `resolveSafePath()` (`toRealPath()`) | Yêu cầu chữ ký HMAC Gateway + quyền `ADMIN` (`SYSTEM_CONFIG_FULL`/`AUDIT_LOG_FULL`) hoặc `X-Internal-Secret`; bỏ `@CrossOrigin("*")`; chống thoát thư mục qua Symlink. |
| **JWT Revocation & Rate Limit** | `api-gateway/.../security/TokenBlacklistService.java`<br>`.../security/GatewayRateLimitFilter.java`<br>`user-management-service/.../service/TokenRevocationPublisher.java` | `isRevoked()`, `allowRequest()` (`@Order(-150)`), `revokeAllUserSessions()` | Thu hồi JWT tức thì khi Đăng xuất, Đổi/Đặt lại mật khẩu hoặc Khóa/Xóa tài khoản; chống brute-force Auth (`20/phút`), chống đốt hạn mức AI (`30/phút`), bảo vệ Finance (`60/phút`). |
| **Cô lập Multi-Tenant PMS & iCal Sync** | `product-management-service/.../security/PropertyOwnershipGuard.java`<br>`.../controller/IcalSyncController.java` | `requirePropertyOwnership()`, `requireBookingAccess()`, `exportRoomIcal()`, `importExternalIcal()` | Chống Host A thao tác chéo property/room-type/room/booking/portal-bundle của Host B; xuất/nhập lịch chuẩn RFC 5545 `.ics` đồng bộ Booking.com/Agoda/Airbnb chống overbooking. |
| **Email SMTP, QR Check-in & 2FA OTP Ví** | `notification-service/.../service/EmailNotificationService.java`<br>`payment-service/.../service/HostSecurityOtpService.java` | `sendBookingConfirmationWithQr()`, `sendOtpEmail()`, `sendHostDebtWarningEmail()`, `requestOtp()`, `verifyAndConsume()` | Gửi Email HTML thật qua SMTP (hoặc lưu kho xem trước `finder/reports/EMAIL_OUTBOX/` ở dev) kèm QR Check-in SVG nhúng trực tiếp; bảo vệ 2FA OTP cho đổi ngân hàng & rút ví giá trị cao (5 phút, khóa sau 5 lần sai). |
| **Gateway Live Policy Cache** | `api-gateway/.../service/RbacPolicyService.java` | `AntPathMatcher` specificity (`L123–L158`), `evaluateAccess()` (`L168–L218`), `resolveLivePolicy()` (`L220–L281`) | Giữ `volatile RbacSnapshot` lock-free; tự động phục hồi với `retryWhileEmpty` (5s) và làm mới định kỳ `scheduledRefresh` (30s). |
| **Ký & Kiểm tra HMAC-SHA256** | `api-gateway/.../security/GatewaySignatureUtil.java`<br>`api-gateway/.../controller/InternalRbacController.java` | `sign()` (`L18–L36`)<br>`refresh()` (`constantTimeEquals`) | Ký payload `timestamp\|username\|subRole\|ownerAgent\|liveActions\|liveModules` chống sửa đổi header và tấn công replay; so sánh secret hằng số thời gian chống timing attack. |

### T7.6 Phòng thủ Chiều sâu (Defense-in-Depth) & Angular Route Guards

1. **`product-management-service` (Lớp bảo vệ thứ 2 khi bị gọi trực tiếp không qua Gateway):**
   - `JwtAuthenticationFilter.java` (`L38–L86`): Xác minh chữ ký `X-Gateway-Signature` hợp lệ → gắn cờ `GATEWAY_VERIFIED`; nếu gọi trực tiếp bằng JWT, tự giải mã JWT.
   - `RbacAuthorizationFilter.java` (`L35–L105`): Nếu thiếu `GATEWAY_VERIFIED`, tự đánh giá quyền trên `ProductRbacPolicyCache` cục bộ.
2. **`job-service` (Khóa tuyệt đối SuperAdmin):**
   - `SuperAdminAccessGuard.java` (`L27–L88`): Chặn mọi yêu cầu không đi qua Gateway hợp lệ hoặc không có `subRole = SUPER_ADMIN`.
3. **`payment-service` & `finder-service` (Zero-Trust Downstream Guards):**
   - `ReactiveJwtAuthFilter` + `FinanceController`: Xác minh HMAC Gateway / JWT, gắn thuộc tính tin cậy lên `ServerWebExchange`, cưỡng chế cô lập Tenant theo `hostId`/`parentAgentId` và duyệt cấp cao **Fail-Closed**.
   - `FinderGatewayAuthFilter` + `FinderServiceImpl`: Chặn hoàn toàn truy cập trực tiếp `:8086` không có chữ ký Gateway + quyền `ADMIN`, kết hợp `toRealPath()` chống symlink escape.
4. **Frontend Angular (`stay-manager-ui`) — Route Guards, Production Obfuscation & Anti-Debug Runtime:**
   - `auth.guard.ts` (`authGuard`, `roleGuard`): Chặn truy cập route UI ngay từ trình duyệt dựa trên vai trò, `allowedModules` và `allowedActions`, tự động điều hướng về trang phù hợp khi phiên hết hạn hoặc bị thu hồi quyền.
   - **Làm rối Mã nguồn Production (`npm run build:secure`):** `angular.json` cấu hình tường minh `optimization: true`, `sourceMap: false`, `namedChunks: false`, `extractLicenses: true`; sau bước build, `obfuscate.js` thực hiện làm rối 2 tầng (**DEEP** cho chunk ≤ 300 KB: control-flow flattening + hex identifiers + Base64 rotated string array + split strings + disable console; **FAST-LARGE** cho chunk > 300 KB: hex identifiers + Base64 string array + xóa mọi file `.map`, tránh phình AST/treo trình duyệt).
   - **Anti-Debug Runtime (`AntiDebugService` ↔ `api-gateway`):** Bật/tắt nóng từ `api-gateway/application.yml` (`app.security.anti-debug.enabled`, `block-shortcuts`, `disable-console`, `freeze-debugger`, `debugger-interval-ms`) qua `GET /api/v1/system/client-config` mà không cần build lại UI.

---

## T8. HỆ SINH THÁI DỊCH VỤ MỞ RỘNG (AI, LOCATION, BLOG, SUPPORT, FINDER, ANALYTICS)

| Phân hệ | Service & Port | Kiến trúc & Điểm nổi bật Kỹ thuật |
| :--- | :--- | :--- |
| **AI Concierge** | `ai-service (:8088)` | Tích hợp Google Gemini API (khóa cấu hình qua `GEMINI_API_KEY` — không hardcode vào git dump), lưu lịch sử hội thoại trên `stay_ai`, hỗ trợ gợi ý khách sạn và giải đáp chính sách tự nhiên. |
| **Địa điểm & Bản đồ** | `location-service (:8087)` | Dữ liệu địa giới hành chính Việt Nam 3 cấp + điểm đến nổi bật (`destination_profiles`), tối ưu cache cho thanh tìm kiếm OTA. |
| **Cẩm nang Du lịch** | `blog-service (:8090)` | CMS bài viết du lịch (`stay_blog`), hỗ trợ slug SEO, gắn thẻ địa điểm và kiểm duyệt xuất bản trên Admin Portal. |
| **Khiếu nại & Hỗ trợ** | `support-service (:8089)` | Quản lý ticket tranh chấp & chat trực tiếp User–Host–Admin (`stay_support`), tích hợp trạng thái `unread_count` đồng bộ badge trên menu. |
| **Kho Tài liệu & Báo cáo** | `finder-service (:8086)` | Trình duyệt tệp nội bộ ánh xạ trực tiếp thư mục `finder/` (`documents/`, `reports/`, `backups/`, `logs/`), có kiểm tra chống Path Traversal (`normalize()` + `startsWith(rootDir)`). |
| **Thống kê Đăng ký & Traffic** | `user-management-service (:8081)` + `product-management-service (:8082)` | Ghi nhận lượt truy cập hàng ngày (`platform_daily_visitors`, `platform_page_traffic`, `platform_traffic_daily`) và chuỗi thời gian đăng ký tài khoản mới theo ngày hiển thị biểu đồ trên Admin Dashboard. |

---

## PHỤ LỤC A — DANH MỤC ĐẦY ĐỦ 30 CONTROLLERS & ENDPOINT API CỐT LÕI

### A.1 `user-management-service (:8081)` — 9 Controllers

| Controller | Prefix Đường dẫn | Chức năng Chính |
| :--- | :--- | :--- |
| `AuthController` | `/api/v1/auth` | Đăng nhập, đăng ký, làm mới thông tin phiên, đổi mật khẩu |
| `UserController` | `/api/v1/users` | Quản lý tài khoản User/Host/Staff, khóa/mở khóa, thống kê đăng ký hàng ngày |
| `AgentRoleController` | `/api/v1/agent-rbac` | CRUD vai trò nhân sự Host & danh mục quyền cho phép của Host |
| `PlatformRoleController` | `/api/v1/platform-rbac` | CRUD vai trò nhân sự nội bộ Sàn |
| `ApiEndpointPermissionController` | `/api/v1/permissions` | Quản lý luật ánh xạ Endpoint → Permission & xuất `/rbac-snapshot` |
| `PlatformAuditLogController` | `/api/v1/audit-logs` | Tra cứu lọc kết hợp, xuất CSV i18n, lưu kho thủ công Nhật ký Kiểm toán |
| `AgentUpgradeController` | `/api/v1/agent-upgrades` | Yêu cầu nâng cấp tài khoản User → Đối tác Host & phê duyệt Admin |
| `VipTierController` | `/api/v1/vip` | Cấu hình hạng thành viên VIP, tích điểm & ưu đãi giảm giá |
| `InternalUserController` | `/api/v1/internal/users` | API nội bộ (khóa tài khoản Host quá hạn nợ 2 ngày từ `job-service`) |

### A.2 `product-management-service (:8082)` — 11 Controllers

| Controller | Prefix Đường dẫn | Chức năng Chính |
| :--- | :--- | :--- |
| `PublicPropertyController` | `/api/v1/public/properties` | Tìm kiếm khách sạn/phòng OTA, chi tiết phòng, điểm đến nổi bật |
| `PropertyController` | `/api/v1/stay-manager/properties` | Quản lý cơ sở lưu trú, bật/tắt cấu hình VAT Included, duyệt hiển thị |
| `RoomTypeController` | `/api/v1/stay-manager/room-types` | Quản lý hạng phòng, giá niêm yết, sức chứa, tiện nghi |
| `RoomController` | `/api/v1/stay-manager/rooms` | Quản lý phòng vật lý, sơ đồ phòng, kiểm tra quota gói thuê bao |
| `BookingController` | `/api/v1/stay-manager/bookings` | Đặt phòng Online/Walk-in, Check-in, Check-out, hoàn hủy, lọc ngày/tháng DESC |
| `HousekeepingController` | `/api/v1/stay-manager/housekeeping` | Giao việc dọn phòng, bảo trì (`maintenance_tickets`), cập nhật trạng thái |
| `ServiceOrderController` | `/api/v1/stay-manager/services` | Danh mục dịch vụ phụ thu (Minibar, Spa...) & ghi đơn dịch vụ vào Booking |
| `SubscriptionController` | `/api/v1/subscriptions` | Gói thuê bao FREE/BASIC/PRO, nâng cấp gói, bật/tắt `autoRenew` |
| `PromotionVoucherController` | `/api/v1/vouchers` | Quản lý mã giảm giá, quy tắc giá động (`dynamic_price_rules`) |
| `ReviewController` | `/api/v1/reviews` | Gửi đánh giá, phản hồi Host, kiểm duyệt Admin & đếm badge chưa xử lý |
| `PlatformAnalyticsController` | `/api/v1/analytics` | Thống kê lượt truy cập (traffic/visitors), biểu đồ doanh thu, cài đặt hệ thống |

### A.3 `payment-service (:8084)` — 3 Controllers (WebFlux Reactive)

| Controller | Prefix Đường dẫn | Chức năng Chính |
| :--- | :--- | :--- |
| `FinanceController` | `/api/v1/finance` | KPIs Tài chính, Phiếu Quyết toán (tạo đơn/hàng loạt), Ăn chia No-Show, Công nợ Offline, Ví Host & Rút tiền tự do, Sao kê Quỹ Sàn, Biên lai điện tử |
| `FinanceConfigController` | `/api/v1/finance/configs` | Cấu hình Thuế VAT/Hoa hồng đa nguồn thu (`finance_fee_tax_configs`), giờ chi trả 18:00, tỷ lệ No-Show 40% |
| `PaymentController` | `/api/v1/payments` | Khởi tạo thanh toán Online, callback xác nhận thanh toán, hoàn tiền (`finance_refunds`) |

### A.4 `job-service (:8085)` & 6 Services Hệ sinh thái — 7 Controllers

| Service | Controller | Prefix Đường dẫn | Chức năng Chính |
| :--- | :--- | :--- | :--- |
| `job-service` | `AutomationJobController` | `/api/v1/jobs` | Cấu hình 10 Auto-Jobs, chạy tay (chỉ SuperAdmin), lọc lịch sử Job, xuất CSV i18n theo loại Job |
| `job-service` | `ClusterResourceController` | `/api/v1/jobs/resources` | Giám sát Fleet RAM 11 services, điều tiết Safe-Mode, `resource_audit_logs` |
| `notification-service` | `NotificationController` | `/api/v1/notifications` | Stream SSE realtime, đánh dấu đã đọc, tổng hợp số badge chưa đọc |
| `finder-service` | `FinderController` | `/api/v1/finder` | Duyệt cây thư mục `finder/`, tải file, xem trước Markdown/CSV/Log |
| `location-service` | `LocationController` | `/api/v1/locations` | Cây hành chính Tỉnh/Quận/Phường & tọa độ địa điểm |
| `ai-service` | `AiChatController` | `/api/v1/ai` | Chat AI Concierge, gợi ý lịch trình & tóm tắt đánh giá |
| `support-service` + `blog-service` | `SupportTicketController`, `BlogPostController` | `/api/v1/support`, `/api/v1/blogs` | Ticket khiếu nại + đếm tin chưa đọc; Quản trị bài viết Cẩm nang du lịch |

---

## PHỤ LỤC B — CHỈ MỤC SCHEMA 7 POSTGRESQL DATABASES & 48+ BẢNG

### B.1 Database Chính `postgres` (48 Bảng — PMS, Tài chính, Job & Hệ thống)

| Nhóm Nghiệp vụ | Danh sách Bảng Thực tế |
| :--- | :--- |
| **Lưu trú & Tài sản (8)** | `properties`, `room_types`, `rooms`, `amenities`, `room_audit_logs`, `destination_profiles`, `cms_banners`, `marketplace_listings` |
| **Đặt phòng & Vận hành PMS (8)** | `bookings`, `customers`, `invoices`, `service_items`, `service_orders`, `housekeeping_tasks`, `maintenance_tickets`, `lease_contracts` |
| **Giá, Khuyến mãi & Đánh giá (4)** | `dynamic_price_rules`, `promotion_vouchers`, `property_reviews`, `ota_boost_orders` |
| **Gói Thuê bao Khách sạn (3)** | `subscription_plans`, `hotel_subscriptions`, `subscription_invoices` |
| **Tài chính, Ví & Kế toán kép (15)** | `payments`, `host_account_balances`, `partner_tax_profiles`, `settlements`, `financial_ledger`, `ledger_transactions`, `finance_accounts`, `finance_journal_entries`, `finance_journal_lines`, `finance_refunds`, `reconciliation_records`, `commission_rules`, `tax_rules`, `finance_fee_tax_configs`, `platform_system_settings` |
| **Job Service & Điều tiết Cụm (6)** | `scheduled_job_configs`, `job_records`, `job_locks`, `job_service_runtime_config`, `service_resource_policies`, `resource_audit_logs` |
| **Tự động hóa & Traffic (4)** | `property_automation_configs`, `platform_daily_visitors`, `platform_page_traffic`, `platform_traffic_daily` |

### B.2 6 Databases Phân tách Theo Domain

| Database | Service Sở hữu | Các Bảng Chính |
| :--- | :--- | :--- |
| `stay_users` | `user-management-service` | `users`, `platform_role_configs`, `agent_role_configs`, `api_endpoint_permissions`, `platform_audit_logs`, `agent_upgrade_requests`, `vip_tiers`, `user_vip_profiles` |
| `stay_notifications` | `notification-service` | `notifications`, `notification_preferences` |
| `location_db` | `location-service` | `provinces`, `districts`, `wards`, `landmarks` |
| `stay_ai` | `ai-service` | `ai_chat_sessions`, `ai_chat_messages`, `ai_prompt_configs` |
| `stay_support` | `support-service` | `support_tickets`, `support_messages` |
| `stay_blog` | `blog-service` | `blog_posts`, `blog_categories`, `blog_tags` |

---

## PHỤ LỤC C — MA TRẬN CỔNG MẠNG, BIẾN MÔI TRƯỜNG & CẤU HÌNH JVM HEAP

| Service | Port | JVM Heap Khuyến nghị (Local / Dev) | Biến Môi trường / Cấu hình Trọng yếu |
| :--- | :-: | :--- | :--- |
| `api-gateway` | `8080` | `-Xms64m -Xmx256m` | `JWT_SECRET`, `INTERNAL_RBAC_SECRET`, `GATEWAY_HMAC_SECRET` |
| `user-management-service` | `8081` | `-Xms64m -Xmx256m` | `SPRING_DATASOURCE_URL` (`stay_users`), `JWT_SECRET`, `INTERNAL_RBAC_SECRET`, `FINDER_ROOT_DIR` |
| `product-management-service` | `8082` | `-Xms128m -Xmx512m` | `SPRING_DATASOURCE_URL` (`postgres`), `GATEWAY_HMAC_SECRET`, `PAYMENT_SERVICE_URL` |
| `notification-service` | `8083` | `-Xms64m -Xmx192m` | `SPRING_DATASOURCE_URL` (`stay_notifications`) |
| `payment-service` | `8084` | `-Xms64m -Xmx256m` | `SPRING_R2DBC_URL` (`r2dbc:postgresql://localhost:5432/postgres`), `GATEWAY_HMAC_SECRET` |
| `job-service` | `8085` | `-Xms64m -Xmx256m` | `SPRING_DATASOURCE_URL` (`postgres`), `PAYMENT_SERVICE_URL`, `FINDER_ROOT_DIR`, `GATEWAY_HMAC_SECRET` |
| `finder-service` | `8086` | `-Xms64m -Xmx192m` | `FINDER_ROOT_DIR=/Users/.../stay-manager-microservice/finder` |
| `location-service` | `8087` | `-Xms64m -Xmx192m` | `SPRING_DATASOURCE_URL` (`location_db`) |
| `ai-service` | `8088` | `-Xms64m -Xmx256m` | `SPRING_DATASOURCE_URL` (`stay_ai`), `GEMINI_API_KEY` *(không commit lên Git)* |
| `support-service` | `8089` | `-Xms64m -Xmx192m` | `SPRING_DATASOURCE_URL` (`stay_support`) |
| `blog-service` | `8090` | `-Xms64m -Xmx192m` | `SPRING_DATASOURCE_URL` (`stay_blog`) |
| `stay-manager-ui` | `4200` | Node 20+ | `environment.ts` (`apiUrl: http://localhost:8080/api/v1`) |

> **Cờ GC tối ưu RAM trên máy Local (đã kiểm chứng trên 11 services chạy đồng thời):**  
> `-XX:MaxMetaspaceSize=128m -XX:+UseG1GC -XX:MaxGCPauseMillis=100 -XX:SoftRefLRUPolicyMSPerMB=0`

---

## PHỤ LỤC D — SỔ TAY VẬN HÀNH (BUILD, RUN, BACKUP, RESTORE & TROUBLESHOOTING)

### D.1 Biên dịch & Khởi chạy Nhanh
```bash
# 1. Build 1 microservice cụ thể (bỏ qua test khi hotfix)
mvn -f user-management-service/pom.xml clean compile -DskipTests

# 2. Chạy Backend Service (ví dụ payment-service)
mvn -f payment-service/pom.xml spring-boot:run \
  -Dstart-class=com.streamhub.payment.PaymentServiceApplication \
  -Dspring-boot.run.jvmArguments="-Xms64m -Xmx256m -XX:MaxMetaspaceSize=128m -XX:+UseG1GC"

# 3. Chạy Frontend Angular UI (Dev local)
npm --prefix ../stay-manager-ui run start -- --port 4200 --host 0.0.0.0

# 4. Đóng gói Frontend Production đã làm rối JS (không sinh .map, obfuscate 2 tầng)
npm --prefix ../stay-manager-ui run build:secure
# Phục vụ thư mục tĩnh dist/streamhub-ui/browser qua Nginx hoặc static server (VD: npx serve -s dist/streamhub-ui/browser -l 4200)

# 5. Triển khai Production Full-Stack bằng Docker Compose + Nginx Reverse Proxy (chỉ mở 80/443)
cp .env.production.example .env.production   # Điền các bí mật thật (JWT_SECRET, DB, SMTP, GEMINI_API_KEY)
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build

# 6. Chạy bộ Unit Test tự động (RBAC, JWT Blacklist, Rate Limit, Finance/No-Show/OTP) & GitHub Actions CI (.github/workflows/ci.yml)
mvn -f api-gateway/pom.xml test && mvn -f payment-service/pom.xml test
```

### D.2 Sao lưu & Khôi phục Toàn bộ 7 Databases trong 1 Lệnh
Toàn bộ bản dump 7 CSDL cùng script khôi phục đã được lưu trữ đồng bộ tại `finder/backups/`:
```bash
# Khôi phục toàn bộ 7 databases (postgres, stay_users, location_db, stay_blog, stay_notifications, stay_support, stay_ai)
bash finder/backups/restore-all.sh

# Lưu ý sau khi restore: cập nhật lại khóa Gemini thật trong DB stay_ai nếu dùng tính năng AI
# (file dump trong Git đã chủ động ẩn GEMINI_API_KEY thành YOUR_GEMINI_API_KEY để tuân thủ GitHub Secret Scanning)
```

### D.3 Xử lý Sự cố Thường gặp (Troubleshooting)

| Triệu chứng | Nguyên nhân Gốc rễ | Cách Khắc phục Nhanh |
| :--- | :--- | :--- |
| Lỗi biên dịch `duplicate class` hoặc `target/classes` bị hỏng trên macOS | Thư mục `Documents/` đồng bộ iCloud sinh file bản sao (`* 2.class`) | Xóa sạch `target/` trước khi build (`rm -rf <service>/target && mvn compile`). |
| `403 Forbidden` ngay sau khi thêm API mới | Chưa đăng ký `api_endpoint_permissions` hoặc quyền chưa gán cho Role | Thêm bản ghi vào `api_endpoint_permissions` + gán quyền cho Role trong DB/UI (Gateway tự Push-sync trong < 50ms). |
| `payment-service` lỗi `IllegalStateException` trên `@Scheduled` | Đặt `@Transactional` ở cấp Class chứa hàm `void` trong WebFlux R2DBC | Chỉ đặt `@Transactional` ở cấp method trả về `Mono` / `Flux`. |
| Trang `/admin/jobs` báo mất kết nối `:8085` | `job-service` chưa khởi động hoặc port `8085` bị chiếm | Kiểm tra `lsof -i :8085`, xem log tại `finder/logs/job-service.log` và khởi động lại `job-service`. |
| Không xuất được CSV ở Lịch sử Job | Đang chọn bộ lọc `Tất cả (ALL)` | Chọn **1 loại Job cụ thể** (ví dụ `HOST_DAILY_CHECKIN_PAYOUT`) để nút Xuất CSV kích hoạt với đúng bộ cột. |

---

## PHỤ LỤC E — CHECKLIST PHÁT TRIỂN KHI THÊM API, QUYỀN RBAC HOẶC BATCH REPORT

### E.1 Khi thêm một Endpoint API mới cần bảo vệ
- [ ] Xác định rõ vai trò sở hữu (`ADMIN` SuperAdmin, Platform Staff, `AGENT` Host/Staff, hay `USER`).
- [ ] Đặt mã quyền chuẩn theo quy ước `<DOMAIN>_<ACTION>` (ví dụ `FINANCE_SETTLEMENT_APPROVE`).
- [ ] Thêm ánh xạ vào `stay_users.api_endpoint_permissions` (`http_method`, `path_pattern`, `required_permission`, `active = true`).
- [ ] Nếu cấp cho nhân sự Host: cập nhật `AgentRbacService.ACTION_MODULE_MAP` (kiểm tra tuyệt đối **không** vi phạm BR-05 rò rỉ quyền Sàn).
- [ ] Nếu Endpoint nhạy cảm tối cao (Job Engine / Cấu hình lõi): bổ sung `SuperAdminAccessGuard` tại downstream service.
- [ ] Ghi nhật ký vào `platform_audit_logs` cho mọi thao tác Ghi/Xóa/Duyệt quan trọng.
- [ ] Kiểm thử bằng cả 3 token: `SUPER_ADMIN` (`200`), `AGENT` (`200` hoặc `403` đúng thiết kế), và `USER` (`403`).

### E.2 Khi thêm một Auto-Job hoặc Báo cáo CSV mới
- [ ] Đăng ký bản ghi cấu hình trong `scheduled_job_configs` và dùng `job_locks` chống chạy chồng chéo.
- [ ] Nếu là Job tài chính định kỳ có xuất file: tích hợp `JobReportGeneratorService` ghi vào `finder/reports/<JOB_TYPE>/<YYYY>/<MM>/<DD>/<short_name>.csv`.
- [ ] Đảm bảo mọi dòng báo cáo có cột truy vết (`bookingCode`, `settlementCode` hoặc `actor`).
- [ ] Khai báo đầy đủ bản dịch tiêu đề cột CSV cho cả 3 ngôn ngữ (`vi`, `en`, `ja`) và xuất kèm UTF-8 BOM.
