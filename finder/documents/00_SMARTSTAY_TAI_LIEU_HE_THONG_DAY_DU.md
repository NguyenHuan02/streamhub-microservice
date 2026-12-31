# TÀI LIỆU ĐẶC TẢ HỆ THỐNG & NGHIỆP VỤ ĐẦY ĐỦ — SMARTSTAY OTA & PMS ENTERPRISE

**Phiên bản:** 4.0 (Bản chuẩn toàn hệ thống)  
**Ngày phát hành:** 31/12/2026  
**Phạm vi:** Tổng quan kiến trúc 10 Microservices & Đầy đủ nghiệp vụ 3 phân hệ **User (Khách hàng)** · **Agent (Chủ sở hữu & Nhân viên)** · **Admin (Quản trị Sàn)** · **12 Luồng End-to-End** · **43 Quy tắc Nghiệp vụ (BR-01 → BR-43)**.

---

## MỤC LỤC TỔNG QUAN

1. **Phần 1 — Tổng quan Hệ thống & Kiến trúc Kỹ thuật:** 10 Microservices, 45+ Thực thể DB, Định danh `userCode` 10 số, Soft-Delete/Lock `valid_flag`, Thông báo SSE 3 chiều, Chuẩn giao diện Calm Luxury.
2. **Phần 2 — Phân hệ User (Khách hàng / Storefront) & Business:** Trang chủ, CMS Banner 5 vị trí, Thuật toán SmartTrend v2.0 & SmartRank v3.0, Trang Tìm kiếm SearchBoost & Bảo toàn Filter/Sort, Đặt phòng & Thanh toán 100% Online, 9 Tab User Hub, Hệ thống VIP & Fast-Track Pass động, Ví Voucher, CSKH Realtime & Trợ lý AI Smart Navigation.
3. **Phần 3 — Phân hệ Agent (Chủ sở hữu & Nhân viên) & Business:** Đa cơ sở Multi-Property & 14 Module vận hành PMS/OTA (Thống kê, Hạng phòng, Phòng vật lý & Import Excel, Đăng bán & Đẩy Top OTA 2 hình thức, Lễ tân/Hóa đơn, CRM & Khai báo Công an, Minibar/Dịch vụ, Buồng phòng & Bảo trì tách lịch sử, Hợp đồng thuê dài hạn 3 bước ký điện tử, Sổ quỹ & Quyết toán, Giá động & Voucher, Đánh giá, Nhân sự & RBAC nội bộ, Tự động hóa cơ sở).
4. **Phần 4 — Phân hệ Admin (Quản trị Sàn) & Business:** Hệ thống phân quyền RBAC 7 Vai trò (2 cấp `VIEW` chỉ xem / `FULL` toàn quyền) & trọn bộ 18 Module Quản trị Sàn (Thống kê, Tài khoản, Đối tác Host, Duyệt hồ sơ đối tác, Kiểm duyệt khách sạn, Booking, Tài chính/Hoa hồng/Thuế Full-screen/Payout, Khuyến mãi & VIP động, CSKH Realtime & Hoàn tiền Online, CMS Banner 5 vị trí, Đánh giá, Địa danh, AI Engine Ollama/Gemini, Batch Job & Fleet Resource Governor, Ma trận RBAC, Audit Log phân trang, Cài đặt sàn, Admin Finder).
5. **Phần 5 — Các Luồng Nghiệp vụ Xuyên suốt (End-to-End) & 43 Quy tắc Hệ thống (BR-01 → BR-43).**
6. **Phần 7 — Đặc tả 38 Use Case chi tiết & Sơ đồ Hoạt động Thực tế ([`07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md`](07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md)):** Sơ đồ Use Case theo Tác nhân, Sequence Diagram Đặt phòng/VAT, Check-out Online/Offline, Rút Ví Host, Phê duyệt 2 cấp, Auto-Job 18:00 & Ăn chia No-Show sau VAT (0% HH), Dòng tiền & Máy trạng thái.
7. **Phần 8 — Bộ 12 Sơ đồ Kiến trúc & Luồng Hoạt động Trực quan ([`08_SO_DO_KIEN_TRUC_VA_LUONG_HE_THONG_TRUC_QUAN.md`](08_SO_DO_KIEN_TRUC_VA_LUONG_HE_THONG_TRUC_QUAN.md)):** Kiến trúc 3 tầng, ER Diagram Database, User Journey, Logic VAT, Check-out Online/Offline, Dòng tiền 3 Quỹ Sàn, Auto-Job 18:00, Thu nợ 2 ngày, Duyệt 2 cấp vs Tự rút Ví, Gói SaaS Auto-Renew, Fleet RAM Safe-Mode và RBAC/CSKH SSE.

### Sơ đồ Use Case Tổng thể Hệ thống SmartStay v4.0

```mermaid
flowchart LR
    U["Khách hàng (USER)"] --> UC_U["Storefront & User Hub\n(UC-U01..U09: Search Infinite Scroll, VAT, Online Pay, VIP, CSKH, AI)"]
    H["Chủ cơ sở (HOST)"] --> UC_A["Agent Portal & Partner Finance\n(UC-A01..A12: PMS, Check-out Online/Offline, Ví SSW-H tự rút, SaaS)"]
    S["Nhân viên (STAFF)"] -.->|"RBAC Host"| UC_A
    A["Admin Sàn (7 Roles)"] --> UC_AD["Admin Portal Hub\n(UC-AD01..AD12: Finance Hub, Sao kê Sàn, Duyệt 2 cấp, No-Show, Settings 9 Box, Jobs 5 Box)"]
    J["Job Service (:8085)"] --> UC_S["Auto-Job Engine\n(UC-SYS01..SYS05: Payout 18:00, No-Show sau VAT 0% HH, Thu nợ, Auto-Renew, Safe-Mode)"]
    UC_S -.-> UC_A
    UC_S -.-> UC_AD
```

---

# PHẦN 1: TỔNG QUAN HỆ THỐNG & KIẾN TRÚC KỸ THUẬT SMARTSTAY

**Phiên bản tài liệu:** 3.0 (Bản chuẩn đầy đủ toàn hệ thống)  
**Hệ thống:** SmartStay — Nền tảng Sàn Đặt phòng OTA & Hệ thống Quản trị Lưu trú Doanh nghiệp (PMS Enterprise)  
**Đối tượng sử dụng:** Ban quản trị dự án, Business Analyst (BA), Kỹ sư Backend/Frontend, QA/Tester, Đội ngũ Vận hành (Admin & Host)

---

## 1.1. Tổng quan Nền tảng SmartStay

**SmartStay** là hệ sinh thái công nghệ lưu trú toàn diện kết hợp hai mô hình cốt lõi trong cùng một kiến trúc Microservices hiện đại:

1. **Sàn Thương mại Điện tử Lưu trú (OTA Storefront — Phân hệ User):** Nơi du khách khám phá điểm đến thịnh hành, tìm kiếm khách sạn/homestay/căn hộ theo ngày trống thực tế, trò chuyện với Trợ lý AI tìm phòng & điều hướng thông minh, đặt phòng & thanh toán **100% trực tuyến**, tích lũy hội viên VIP, quản lý ví voucher và trao đổi CSKH/khiếu nại hoàn tiền realtime.
2. **Hệ thống Quản trị Cơ sở Lưu trú (PMS Enterprise — Phân hệ Agent/Host):** Không gian vận hành đa cơ sở cho Chủ sở hữu và nhân viên khách sạn, bao phủ trọn vẹn vòng đời kinh doanh: quản lý hạng phòng, sơ đồ buồng phòng vật lý, đăng bán & đẩy Top OTA, lễ tân check-in/check-out, minibar/dịch vụ, buồng phòng & bảo trì, hợp đồng thuê dài hạn ký điện tử, sổ quỹ thu chi, định giá động, quản trị nhân sự RBAC nội bộ và tác vụ tự động.
3. **Cổng Điều hành Sàn Trung tâm (Platform Governance — Phân hệ Admin):** Trung tâm kiểm soát toàn sàn với phân quyền động 7 vai trò Admin (2 cấp `VIEW` chỉ xem / `FULL` toàn quyền), phê duyệt đối tác, kiểm duyệt cơ sở & đánh giá, quản trị tài chính/hoa hồng/quyết toán/thuế, cấu hình VIP & chiến dịch khuyến mãi động, CMS Banner 5 vị trí, trung tâm CSKH realtime tích hợp hoàn tiền Online, quản trị AI Engine (Ollama/Gemini), điều hành Batch Job & giám sát tài nguyên toàn đội ngũ Microservices.

---

## 1.2. Kiến trúc 10 Microservices & Công nghệ Lõi

Hệ thống áp dụng kiến trúc **Microservices phân tán** (Java 17 / Spring Boot 3.2.x + Angular Standalone Signals + PostgreSQL 15 + Redis + Server-Sent Events Realtime):

| STT | Microservice / Thành phần | Cổng (Port) | Database / Lưu trữ | Vai trò & Trách nhiệm cốt lõi |
| :-: | :--- | :-: | :--- | :--- |
| 1 | **api-gateway** | `8080` | Cache RBAC in-memory | Cổng vào duy nhất (Single Entry Point), định tuyến `/api/v1/**`, xác thực JWT, kiểm tra quyền động (`api_endpoint_permissions`), chữ ký bảo mật Gateway, đồng bộ cache RBAC tức thì. |
| 2 | **user-management-service** | `8081` | PostgreSQL (`stay_users`) | Định danh & xác thực (JWT, Google OAuth, quên mật khẩu), mã định danh 10 số bất biến (`userCode`), quản trị tài khoản & Soft-Delete/Lock (`valid_flag = 1/2/3`), hồ sơ đăng ký Host, Ma trận RBAC Sàn (7 roles) & RBAC Agent, Hệ thống VIP Loyalty & Fast-Track Pass động, Follow đối tác, Nhật ký kiểm toán (`PlatformAuditLog`). |
| 3 | **product-management-service** | `8082` | PostgreSQL (`postgres`) | Lõi nghiệp vụ OTA & PMS: Cơ sở lưu trú, Hạng phòng, Phòng vật lý, Tiện ích, Tin đăng bán & Đẩy Top OTA, Tìm kiếm phòng trống thực tế, Thuật toán **SmartRank v3.0 / SmartTrend v2.0 / SearchBoost**, Đặt phòng, Khách hàng CRM, Dịch vụ/Minibar, Buồng phòng & Bảo trì, Hợp đồng dài hạn, Sổ quỹ, Giá động & Voucher, Đánh giá, CMS Banner 5 vị trí, Media, Tự động hóa cơ sở. |
| 4 | **notification-service** | `8083` | PostgreSQL (`stay_notifications`) | Quản lý thông báo đa chiều (User ↔ Agent ↔ Admin) và phát sự kiện **Thời gian thực qua SSE (Server-Sent Events)** cho đơn đặt phòng, duyệt đối tác, VIP, thanh toán, hoàn tiền, CSKH, cảnh báo quá hạn phòng. |
| 5 | **payment-service** | `8084` | PostgreSQL (`stay_payments`) | Thanh toán 100% Online, Sổ cái tài chính (`FinancialLedger`), Số dư ví Host (`HostAccountBalance`), Quy tắc Hoa hồng (`CommissionRule`), Quy tắc Thuế (`TaxRule`), Quyết toán & chi trả Payout (`Settlement`), Đối soát giao dịch (`ReconciliationRecord`), Hoàn tiền trực tuyến, Cài đặt tài chính sàn. |
| 6 | **job-service** | `8085` | PostgreSQL (`stay_jobs`) | Động cơ xử lý nền bất đồng bộ (Async Batch Job Engine), phân bổ khóa phân tán (`JobLock`), lịch trình động (`ScheduledJobConfig`), 6 chiến lược quét tự động (Import Excel, Checkout quá hạn, No-show, Unpaid, Boost hết hạn, Voucher hết hạn) và **Fleet Resource Governor** giám sát/điều tiết RAM & CPU toàn cụm. |
| 7 | **finder-service** | `8086` | File System (`finder/`) | Quản trị hệ thống tệp, thư mục tài liệu (`documents`), cấu hình (`configs`), sao lưu (`backups`), bản ghi tải lên (`uploads`) và trình xem log trực tuyến các microservice cho Super Admin / System Admin. |
| 8 | **location-service** | `8087` | PostgreSQL (`stay_locations`) | Danh mục địa giới hành chính Việt Nam 3 cấp (Tỉnh/Thành phố, Phường/Xã, Thôn/Ấp), tìm kiếm gợi ý nhanh và nhật ký đồng bộ (`LocationSyncLog`). |
| 9 | **ai-service** | `8088` | PostgreSQL (`stay_ai`) | Trợ lý AI **SmartStay Ask AI**: tư vấn tìm phòng theo ngôn ngữ tự nhiên, gợi ý phản hồi CSKH, **Smart Navigation Links** điều hướng SPA 16+ trang, hỗ trợ chuyển đổi nóng giữa **Ollama Local** và **Google Gemini Cloud** cùng cơ chế dự phòng NLU tốc độ cao. |
| 10 | **support-service** | `8089` | PostgreSQL (`stay_support`) | Dịch vụ **Chăm sóc Khách hàng & Khiếu nại Realtime** tách biệt: Ticket khiếu nại, Chat 2 chiều SSE + trạng thái đang nhập (Typing), đính kèm ảnh minh chứng, mẫu trả lời nhanh (Macros), chấm điểm CSAT 1–5 sao, quy trình xác minh & phê duyệt hoàn tiền 100% Online. |
| 11 | **stay-manager-ui** | `4200` | Angular 18+ Standalone | Giao diện hợp nhất cho cả 3 phân hệ (Storefront User, Agent Portal, Admin Portal, Admin Finder), áp dụng ngôn ngữ thiết kế **Calm Luxury (Slate/White + Indigo `#4f46e5`)**, đồng bộ Light/Dark Mode và đa ngôn ngữ (i18n). |

---

## 1.3. Tổng hợp Mô hình Dữ liệu (45+ Thực thể nghiệp vụ)

| Miền nghiệp vụ | Các thực thể (Database Entities) |
| :--- | :--- |
| **Định danh, Bảo mật & RBAC** | `User`, `AgentUpgradeRequest`, `PlatformRoleConfig`, `AgentRoleConfig`, `ApiEndpointPermission`, `PlatformAuditLog`, `UserFollow` |
| **Khách hàng thân thiết VIP** | `VipSystemConfig`, `VipPassOrder`, `VipPointTransaction` |
| **Lưu trú & Kinh doanh OTA** | `Property`, `RoomType`, `Room`, `Amenity`, `MarketplaceListing`, `OtaBoostOrder`, `PropertyReview`, `CmsBanner`, `DynamicPriceRule`, `PromotionVoucher` |
| **Vận hành PMS & Lễ tân** | `Booking`, `Customer`, `Invoice`, `ServiceItem`, `ServiceOrder`, `HousekeepingTask`, `MaintenanceTicket`, `LeaseContract`, `LedgerTransaction`, `RoomAuditLog`, `PropertyAutomationConfig` |
| **Tài chính, Thuế & Thanh toán** | `Payment`, `FinancialLedger`, `HostAccountBalance`, `CommissionRule`, `TaxRule`, `Settlement`, `ReconciliationRecord`, `PlatformSystemSettings` |
| **CSKH & Khiếu nại Realtime** | `SupportTicket`, `SupportMessage`, `SupportCannedResponse` |
| **Thông báo, AI, Địa danh & Job** | `Notification`, `AiEngineConfig`, `Province`, `Ward`, `Hamlet`, `LocationSyncLog`, `JobRecord`, `JobLock`, `ScheduledJobConfig`, `JobServiceRuntimeConfig`, `ServiceResourcePolicy`, `ResourceAuditLog` |

---

## 1.4. Các Cơ chế Nền tảng Xuyên suốt Toàn Hệ thống

### 1.4.1. Định danh Tài khoản 10 chữ số bất biến (`userCode`)
- Mọi tài khoản trong hệ thống (User, Agent chủ sở hữu, Nhân viên Agent, Admin sàn) khi tạo mới đều được tự động sinh một **mã định danh ngẫu nhiên gồm đúng 10 chữ số duy nhất** (ví dụ: `4829105637`).
- Trường `userCode` có ràng buộc `UNIQUE` và `updatable = false` ở tầng cơ sở dữ liệu lẫn nghiệp vụ: **không ai (kể cả Super Admin) có thể chỉnh sửa**, gắn liền vĩnh viễn với tài khoản trong suốt vòng đời đối soát, hỗ trợ CSKH, hợp đồng và kiểm toán.

### 1.4.2. Chính sách Bảo vệ Dữ liệu: Soft-Delete & Khóa Tài khoản (`valid_flag`)
Để đảm bảo tính toàn vẹn lịch sử tài chính, hợp đồng và kiểm toán trong hệ thống lớn, SmartStay **tuyệt đối không xóa vật lý (Hard Delete)** đối với dữ liệu lõi (tài khoản, cơ sở lưu trú, phòng, booking, hóa đơn, phiếu CSKH, sổ quỹ...):
- **`valid_flag = 1` (ACTIVE):** Bản ghi đang hoạt động bình thường; mọi truy vấn nghiệp vụ đều mặc định lọc `valid_flag = 1` (`@SQLRestriction`).
- **`valid_flag = 2` (SOFT_DELETED / XÓA VĨNH VIỄN):** Bản ghi bị ẩn khỏi giao diện vận hành nhưng lưu trữ nguyên vẹn trong DB phục vụ kiểm toán/đối soát. Nếu tài khoản ở trạng thái `2` cố gắng đăng nhập, hệ thống trả thông báo: *"Tài khoản của bạn đã bị xóa vĩnh viễn"*.
- **`valid_flag = 3` (LOCKED / BỊ KHÓA):** Tài khoản bị tạm khóa có phân biệt chính xác đối tượng quản lý khi đăng nhập:
  - **Nhân viên thuộc Chủ sở hữu bị khóa (hoặc Chủ sở hữu của nhân viên đó bị khóa):** Báo lỗi khóa tài khoản và hiển thị **email liên hệ trực tiếp của Chủ sở hữu**.
  - **Khách hàng (User) hoặc Chủ sở hữu (Host) bị Admin sàn khóa:** Báo lỗi khóa tài khoản và hướng dẫn **liên hệ Ban quản trị sàn (Admin)**.
- **Hiệu ứng dây chuyền khi Chủ sở hữu (Host) bị khóa (`SuspendedOwnerVisibilityService`):**
  1. Toàn bộ tài khoản **nhân viên con** (`parentAgentId = hostId`) lập tức không thể đăng nhập.
  2. Toàn bộ **cơ sở lưu trú và tin đăng bán phòng** của chủ sở hữu đó lập tức bị ẩn khỏi Trang chủ, Tìm kiếm, Gợi ý AI và Chi tiết phòng trên sàn.
  3. Khi Admin mở khóa lại Host (`valid_flag = 1`), toàn bộ tài khoản con và phòng đăng bán tự động hiển thị trở lại bình thường.

### 1.4.3. Hệ thống Thông báo Thời gian thực Đa chiều (SSE Notification Matrix)
Tất cả sự kiện quan trọng đều đồng thời lưu xuống `notification-service` và đẩy tức thì tới chuông thông báo trên Header (không gây spam popup che màn hình):
- **Gửi tới Admin:** User gửi đơn đăng ký Chủ sở hữu mới; Khách tạo đơn mua VIP Fast-Track Pass chờ duyệt; Khách tạo phiếu CSKH/Khiếu nại hoàn tiền; Đối tác gửi yêu cầu Quyết toán rút tiền; Cảnh báo hệ thống.
- **Gửi tới Agent (Chủ sở hữu & Nhân viên):** Có đơn đặt phòng mới; Khách hủy đơn; Đánh giá mới từ khách hàng; Admin duyệt/từ chối hồ sơ đối tác; Kết quả duyệt rút tiền/quyết toán; Cảnh báo Auto-Job (khách quá giờ check-out, no-show, gói đẩy Top sắp hết hạn).
- **Gửi tới User (Khách hàng):** Xác nhận đặt phòng & thanh toán Online thành công; Check-in / Check-out hoàn tất & cộng điểm VIP; Kết quả duyệt/từ chối đơn đăng ký Chủ sở hữu (kèm lý do); Kết quả duyệt gói VIP Fast-Track Pass; Tin nhắn phản hồi CSKH & Quyết định hoàn tiền Online.

### 1.4.4. Chuẩn Thiết kế Giao diện & Trải nghiệm (UI/UX System)
- **Hệ màu Calm Luxury:** Nền trung tính Slate/Trắng sạch sẽ, sử dụng duy nhất 1 màu nhấn chủ đạo **Indigo (`#4f46e5`)**, tiết chế màu sắc rực rỡ, đồng bộ **Dark Mode & Light Mode** trên toàn bộ Storefront, User Hub, Agent Portal, Admin Portal và các trang lỗi hệ thống (`403 Forbidden`, `404 Not Found`, `503 Service Unavailable`).
- **Đồng bộ Bảng dữ liệu & Popup:** Toàn bộ bảng quản trị đồng nhất một phong cách hiện đại gọn mắt; tất cả popup nhập liệu/xem chi tiết được bố trí khoa học theo nhóm thông tin, hạn chế cuộn dài, riêng chi tiết Quyết toán Thuế hiển thị toàn màn hình (Full-screen).


---

# PHẦN 2: PHÂN HỆ USER (KHÁCH HÀNG / STOREFRONT) & CHI TIẾT NGHIỆP VỤ

**Phạm vi:** Toàn bộ giao diện khách hàng trên sàn SmartStay (`/`, `/search`, `/hotels/:id`, `/listings/:id`, `/profile`, `/support`, `/auth/**`) cùng toàn bộ thuật toán xếp hạng, đặt phòng, thanh toán trực tuyến, hội viên VIP, ví mã ưu đãi, chăm sóc khách hàng realtime và Trợ lý AI.

---

## 2.1. Trang Chủ Sàn Lưu Trú (Storefront — `/`)

Trang chủ được thiết kế theo bố cục biên tập hiện đại, kết nối dữ liệu thời gian thực từ `GET /api/v1/stay-manager/home-feed` và `GET /api/v1/stay-manager/cms/banners/public`.

### 2.1.1. Hệ thống CMS Banner Sàn (5 Vị trí Hiển thị Thực tế)
Toàn bộ banner quảng bá trên trang chủ được Admin điều phối động, tự động kiểm tra lịch hiệu lực (`startDate <= now <= endDate`) và ghi nhận lượt hiển thị (Impression — chống trùng theo phiên) cùng lượt nhấp (Click) thực tế:
1. **`ANNOUNCEMENT_BAR`:** Thanh thông báo chiến dịch trên cùng trang chủ (click điều hướng trực tiếp tới trang đích).
2. **`HERO_HOME`:** Banner trình chiếu chính khu vực Hero.
3. **`DEALS_SECTION`:** Banner khuyến mãi xen kẽ khu vực Ưu đãi giá tốt.
4. **`POPULAR_DESTINATIONS`:** Banner điểm đến tuyển chọn từ Sàn nằm cạnh nhóm Địa điểm thịnh hành.
5. **`POPUP_MODAL`:** Popup sự kiện nổi bật hiển thị tối đa **1 lần mỗi phiên truy cập** (lưu dấu vết theo `sessionStorage`).

### 2.1.2. Thanh Tìm Kiếm Nhanh & Gợi ý Địa danh Hành chính
- Chọn Tỉnh/Thành phố từ `ProvinceDropdownComponent` (dữ liệu chuẩn từ `location-service`), ngày nhận phòng, ngày trả phòng (tự động ràng buộc `checkOut >= checkIn + 1 ngày`), số lượng khách.
- Tích hợp nút **Hỏi AI tìm phòng** mở thẳng Trợ lý SmartStay Ask AI.

### 2.1.3. Thuật toán "Địa Điểm Đang Thịnh Hành" (SmartTrend v2.0 — Top 4)
- **Mục tiêu nghiệp vụ:** Tự động đẩy 4 tỉnh/thành phố đang được khách đặt phòng thực tế nhiều nhất lên trang chủ, không sử dụng danh sách tĩnh cố định.
- **Nguồn dữ liệu:** Truy vấn trực tiếp bảng `bookings` (loại trừ `CANCELLED`, `REJECTED` và cơ sở của chủ sở hữu đang bị khóa), chuẩn hóa tên tỉnh/thành không dấu để gộp trùng (`Khánh Hoà` = `Khánh Hòa`), giữ nguyên cả những điểm đến đang cháy phòng.
- **Công thức chấm điểm SmartTrend:**
  $$\text{TrendScore} = (B_{7d} \times 35) + (B_{30d} \times 18) + (B_{\text{total}} \times 14) + (U_{\text{guests}} \times 9) + (\text{OccupancyRate} \times 20) + \text{TieBreaker}$$
  - $B_{7d}$: Số đơn đặt mới trong 7 ngày qua hoặc sắp nhận phòng trong 14 ngày tới.
  - $B_{30d}$: Số đơn trong 30 ngày gần nhất.
  - $B_{\text{total}}$: Tổng lượt đặt phòng thực tế hợp lệ.
  - $U_{\text{guests}}$: Số khách hàng riêng biệt (chống spam 1 tài khoản tự đặt lặp).
  - $\text{OccupancyRate}$: Tỉ lệ lấp đầy phòng vật lý thực tế hôm nay.
  - $\text{TieBreaker}$: Điểm phụ logarit từ wishlist, lượt xem, số cơ sở và điểm đánh giá trung bình.
- **Hiển thị tinh tế trên UI:** Sắp xếp giảm dần lấy đúng **4 điểm đến**, mỗi thẻ chỉ hiển thị **Tên địa điểm**, **Caption giàu cảm xúc riêng từng địa phương** (ví dụ Hà Nội, Huế, Đà Nẵng, Lâm Đồng, TP.HCM, Nha Trang, Hạ Long, Phú Quốc...) và **mức giá khởi điểm (`Từ ...đ/đêm`)** — sạch sẽ, tối giản, không hiển thị số lượt đặt hay nhãn xếp hạng phô trương.

### 2.1.4. Thuật toán Gợi ý Trang chủ SmartRank v3.0
- **Shelf 1 — Top Picks (Tuyển chọn Nổi bật):** Khóa cứng tỉ lệ **50/50 công bằng** (tối đa 2 vị trí Tài trợ `SPONSORED` + tối thiểu 2 vị trí Tự nhiên `ORGANIC`), chống spam tối đa 1 phòng/khách sạn.
  - Điểm Organic (`0–100`) = Điểm đánh giá Bayesian (`0–30`) + Tốc độ đặt/wishlist/lượt xem (`0–28`) + Mức giảm giá & độ cạnh tranh giá (`0–17`) + Độ hoàn thiện nội dung & chính sách hủy (`0–15`) + Tín hiệu khan hiếm phòng (`0–10`) + Cá nhân hóa khu vực khách vừa tìm (`0–10`).
  - Điểm Đấu giá Tài trợ (`AdRank`) = `OrganicScore × BidMultiplier × FairRotation(15 phút)`, bắt buộc vượt ngưỡng chất lượng tối thiểu (`BayesianRating >= 4.2`, `TrustScore >= 7.0`) để phòng kém chất lượng không thể mua Top.
- **Shelf 2 — Hot Deals (Ưu đãi hời):** Hoàn toàn tự nhiên (không bán vị trí), ưu tiên phòng giảm giá sâu `>= 10%` kết hợp chất lượng Bayesian cao.
- **Shelf 3 — Khám phá theo Loại hình:** Chia 3 tab `Khách sạn (HOTEL)`, `Homestay / Villa (HOMESTAY)`, `Căn hộ / Nhà cho thuê (RENTAL_HOUSE)` — mỗi tab tối đa 1 Tài trợ + 3 Tự nhiên.

---

## 2.2. Trang Tìm Kiếm & Bộ Lọc Chuyên Sâu (`/search`)

### 2.2.1. Kiểm tra Phòng trống Thực tế cấp Hạng Phòng
- API `GET /api/v1/stay-manager/availability/search` kiểm tra lịch đặt thực tế của từng phòng vật lý trong khoảng `[checkIn, checkOut)` và **chỉ trả về các Hạng phòng (`RoomType`) thực sự còn ít nhất 1 phòng trống**.
- **Nguyên tắc bảo mật vận hành:** Tuyệt đối chỉ hiển thị số lượng phòng còn trống (`availableRoomsCount`), không bao giờ tiết lộ số phòng vật lý (`P.101`, `P.202`...) cho khách trước khi đặt.

### 2.2.2. Thuật toán Xếp hạng Tìm kiếm (SearchBoost tuần tự)
Khi khách tìm kiếm ở chế độ mặc định (**"Nổi bật nhất"**):
1. **Nhóm đang Đẩy Top còn hiệu lực lên đầu tuần tự theo sức mạnh gói (`boostPowerScore`):**
   - `PKG_30D` (Gói VIP 30 ngày — 599.000đ): **100+ điểm**
   - `COMM_8` (Đẩy Top Hoa hồng +8%): **92+ điểm**
   - `PKG_15D` (Gói 15 ngày — 349.000đ): **80+ điểm**
   - `COMM_5` (Đẩy Top Hoa hồng +5%): **72 điểm**
   - `PKG_7D` (Gói 7 ngày — 199.000đ): **60+ điểm**
   - `COMM_3` (Đẩy Top Hoa hồng +3%): **52 điểm**
   - Boost nổi bật cơ bản (`LEGACY`): **40 điểm**
   - Các phòng có **cùng bậc Đẩy Top** được phân định tuần tự bằng **lượt đặt phòng thực tế từ bảng `bookings` + điểm đánh giá Bayesian + chất lượng phòng**.
2. **Nhóm thường (Organic — `boostPowerScore = 0`):** Xếp ngay sau toàn bộ nhóm Đẩy Top, sắp xếp giảm dần theo nhu cầu đặt phòng thực tế và độ uy tín.
3. **Đồng bộ Sidebar Khách sạn:** Danh sách **"Khách sạn còn phòng"** bên cột trái cũng tự động đưa các khách sạn đang đẩy Top mạnh nhất lên đầu.

### 2.2.3. Nguyên tắc Bảo toàn Bộ Lọc (Filter) & Sắp Xếp (Sort)
- **Bộ lọc đa chiều chạy trước thuật toán xếp hạng:** Điểm đến (Tỉnh/Thành), Khoảng ngày, Số khách, Chọn khách sạn cụ thể, Loại hình chỗ nghỉ, Mức giá định sẵn (`<500k`, `500k–1tr`, `1tr–2tr`, `>2tr`), Khoảng giá tự nhập (Min–Max), Từ khóa tên phòng/tiện nghi, Chọn nhiều tiện nghi (Wifi, Điều hòa, Smart TV, Bồn tắm, Ban công, Minibar, View đẹp), Chỉ có ưu đãi giảm giá, Có Video Tour 360°, Xác nhận tức thì.
- Trong tập kết quả khớp bộ lọc ở chế độ mặc định, thứ tự Đẩy Top mạnh nhất vẫn tự động đứng đầu tuần tự.
- Khi người dùng **chủ động đổi tiêu chí Sắp xếp** (`Giá: Thấp đến cao`, `Giá: Cao đến thấp`, `Đánh giá cao nhất`, `Nhiều phòng trống nhất`): hệ thống **tuân thủ 100% tiêu chí người dùng chọn**, không ép tin đẩy Top chen lên trên.

---

## 2.3. Trang Chi Tiết Khách Sạn (`/hotels/:id`) & Hạng Phòng (`/listings/:id`)

- **Trang Chi tiết Cơ sở (`/hotels/:id`):** Hiển thị thông tin tổng quan cơ sở lưu trú, địa chỉ, tiện ích chung, nút **Theo dõi đối tác (Follow)**, đánh giá tổng hợp và toàn bộ các hạng phòng đang còn trống của cơ sở đó.
- **Trang Chi tiết Hạng phòng (`/listings/:id`):**
  - Bộ sưu tập ảnh chất lượng cao (`PhotoGalleryModal`), trình phát Video Tour 360°, thông số diện tích, sức chứa tối đa, chính sách hủy phòng, danh sách tiện ích.
  - Kiểm tra phòng trống trực tiếp khi đổi ngày nhận/trả phòng (`GET /availability/check`).
  - **Đánh giá xác thực:** Hiển thị điểm trung bình, phân bổ sao, nhận xét thực tế từ khách đã lưu trú và phản hồi chính thức từ Chủ cơ sở.

---

## 2.4. Quy trình Đặt Phòng, Công thức Tính Giá & Thanh Toán 100% Online

### 2.4.1. Công thức Định giá & Chiết khấu Tự động
1. **Tiền phòng cơ sở:** `finalOnlinePrice × nightsCount` (đã bao gồm giảm giá niêm yết của cơ sở nếu có).
2. **Chiết khấu Hội viên VIP tự động:**
   - Hệ thống kiểm tra hạng VIP hiện hành của tài khoản (từ hạng tự nhiên hoặc gói Fast-Track Pass đang còn hiệu lực) và số lượt đã dùng ưu đãi VIP trong tháng (`GET /bookings/vip-monthly-usage`).
   - Nếu còn hạn mức tháng, tự động tính chiết khấu theo % của hạng VIP (không vượt quá trần tối đa mỗi đơn `maxDiscountPerBookingVnd`).
3. **Quy tắc Chống cộng dồn (Anti-Stacking) & Trần Giảm giá Sàn:**
   - Khi khách nhập thêm **Mã Voucher / Chiến dịch khuyến mãi**, hệ thống áp dụng nguyên tắc chuẩn OTA: **không cộng dồn chiết khấu VIP tràn lan** nếu đã dùng mã giảm giá chiến dịch (hoặc tự động áp dụng mức giảm tối ưu nhất có lợi cho khách), đồng thời luôn tuân thủ **trần giảm giá tối đa toàn sàn** (`globalMaxDiscountPercent`, mặc định `30%`, do Admin cấu hình động).
   - Chi tiết bóc tách giá (`pricingBreakdown`: giá gốc, giảm VIP, giảm Voucher, tổng thanh toán) được lưu bất biến cùng đơn đặt phòng để hiển thị minh bạch trên hóa đơn và phục vụ đối soát.

### 2.4.2. Thanh toán 100% Trực tuyến (Online-Only Checkout)
- Toàn bộ giao dịch đặt phòng trên sàn SmartStay áp dụng **Thanh toán 100% Online** (VietQR / Chuyển khoản định danh / Cổng thanh toán điện tử — loại bỏ hoàn toàn phương thức thanh toán tiền mặt/offline trên sàn để bảo vệ khách hàng và đảm bảo khả năng hoàn tiền minh bạch khi có khiếu nại).
- Khi đặt phòng (`POST /stay-manager/bookings/by-room-type`), hệ thống tự động chọn ngẫu nhiên 1 phòng vật lý trống phù hợp để giữ chỗ, tạo giao dịch thanh toán trên `payment-service`, ghi nhận bút toán tạm giữ vào sổ cái sàn và bắn thông báo SSE ngay lập tức tới cả Khách hàng và Chủ cơ sở.

---

## 2.5. Trung Tâm Cá Nhân User Hub (`/profile` — 9 Phân mục Đầy đủ)

| STT | Tab | Chức năng & Nghiệp vụ chi tiết |
| :-: | :--- | :--- |
| 1 | **Chuyến đi của tôi (`bookings`)** | Danh sách toàn bộ đơn đặt phòng, lọc theo trạng thái (`PENDING`, `CONFIRMED`, `CHECKED_IN`, `CHECKED_OUT`, `CANCELLED`), tìm kiếm theo mã/tên cơ sở; xem chi tiết bóc tách hóa đơn; **Tự hủy đơn** kèm lý do (nếu còn trong chính sách hủy); nút **Gửi khiếu nại / Hỗ trợ** mở thẳng hội thoại gắn sẵn mã đơn đó; **Gửi đánh giá 1–5 sao** sau khi hoàn tất `CHECKED_OUT`. |
| 2 | **Hội viên VIP (`vip`)** | Theo dõi tiến độ lên hạng tự nhiên, bảng quyền lợi 5 hạng, đăng ký **Gói VIP Kỳ hạn (Fast-Track Pass)** qua mã VietQR, quy đổi điểm VIP lấy mã ưu đãi cá nhân và theo dõi lịch sử cộng/trừ điểm. *(Chi tiết mục 2.6)* |
| 3 | **Ví Mã Ưu Đãi (`vouchers`)** | Quản lý tập trung toàn bộ mã giảm giá: **Mã đã lưu / Mã đổi điểm cá nhân**, **Ưu đãi toàn sàn**, **Mã độc quyền VIP**, **Lịch sử mã đã sử dụng** kèm tổng số tiền đã tiết kiệm; hỗ trợ nhập & kiểm tra mã giảm giá nhanh để lưu vào ví. |
| 4 | **Yêu thích (`wishlist`)** | Lưu trữ và truy cập nhanh các hạng phòng khách hàng quan tâm, đồng bộ trạng thái trái tim trên toàn sàn. |
| 5 | **Thông báo (`notifications`)** | Hộp thư thông báo realtime (lọc Tất cả / Chưa đọc, đánh dấu đã đọc từng tin hoặc toàn bộ), nhận tức thì trạng thái đơn phòng, duyệt Host, duyệt VIP, phản hồi CSKH & hoàn tiền. |
| 6 | **CSKH & Khiếu nại (`support`)** | Trung tâm trao đổi trực tuyến với nhân viên sàn (đồng bộ với trang riêng `/support`). *(Chi tiết mục 2.7)* |
| 7 | **Hồ sơ lưu trú (`profile`)** | Xem **Mã định danh 10 chữ số bất biến (`userCode`)**, cập nhật họ tên, số điện thoại, ngày sinh, giới tính, ảnh đại diện, chọn địa chỉ hành chính 3 cấp (`LocationPicker`). |
| 8 | **Bảo mật (`security`)** | Đổi mật khẩu tài khoản an toàn (xác thực mật khẩu cũ), quản lý phiên đăng nhập JWT / Google OAuth, quên & đặt lại mật khẩu qua Email. |
| 9 | **Trở thành Đối tác (`partner`)** | Theo dõi trạng thái hồ sơ đăng ký Chủ sở hữu (`PENDING`, `APPROVED`, `REJECTED` kèm lý do từ chối nếu có) và truy cập **Wizard đăng ký Đối tác 4 bước** (`/auth/register/host/step-1` → `step-4`: Thông tin đại diện → Thông tin cơ sở lưu trú & địa chỉ 3 cấp → Hình ảnh/Pháp lý/Giấy phép → Xác nhận & Gửi duyệt). |

---

## 2.6. Nghiệp vụ Hệ thống Hội viên VIP & Fast-Track Pass

### 2.6.1. Thang Hạng Tự Nhiên Nghiêm Ngặt (Organic Tier Ladder)
- **Nguyên tắc tích điểm:** Quy đổi **1 điểm VIP = 10.000đ** chi tiêu phòng thực tế, **CHỈ ghi nhận khi đơn đã hoàn tất trả phòng (`CHECKED_OUT`)** (đơn chờ thanh toán, đang ở hoặc hủy không được cộng điểm).
- **Điều kiện lên hạng kép (`&&`):** Bắt buộc đạt **đồng thời** cả số chuyến `CHECKED_OUT` **VÀ** tổng chi tiêu tối thiểu:

| Hạng VIP | Điều kiện Số chuyến | Điều kiện Chi tiêu tối thiểu | Điểm quy đổi | Giảm giá tự động | Trần giảm / đơn | Hạn mức / tháng | Đặc quyền bổ sung |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :--- |
| **Thành Viên (`MEMBER`)** | 0 | 0đ | 0 | 0% | — | — | Tích 1 điểm/10.000đ, hỗ trợ 24/7 |
| **VIP Bạc (`SILVER`)** | `>= 10` chuyến | `>= 20.000.000đ` | 2.000 | **3%** | 200.000đ | 3 đơn/tháng | Nhận phòng sớm 1h, mở khóa campaign VIP |
| **VIP Vàng (`GOLD`)** | `>= 20` chuyến | `>= 45.000.000đ` | 4.500 | **5%** | 400.000đ | 5 đơn/tháng | Early/Late 2h, nâng hạng phòng, tích điểm **x1.25** |
| **VIP Bạch Kim (`PLATINUM`)** | `>= 35` chuyến | `>= 95.000.000đ` | 9.500 | **8%** | 800.000đ | 10 đơn/tháng | Bữa sáng miễn phí, hủy miễn phí 24h, Hotline riêng |
| **VIP Kim Cương (`DIAMOND`)** | `>= 60` chuyến | `>= 200.000.000đ` | 20.000 | **12%** | 1.500.000đ | Không giới hạn | Đưa đón sân bay, trả phòng 15:00, tích điểm **x1.5** |

### 2.6.2. Gói VIP Kỳ hạn (Fast-Track Pass — Cấu hình Động từ Admin)
- Cho phép khách hàng hưởng đặc quyền của hạng VIP ngay trong thời hạn gói mà không cần tích lũy đủ số chuyến (mặc định gồm 3 gói `SILVER_3M` 299k / 3 tháng, `GOLD_6M` 699k / 6 tháng, `PLATINUM_12M` 1.499k / 12 tháng — và Admin có thể sửa giá/thời hạn/thêm gói mới bất kỳ lúc nào).
- **Chống lạm dụng điểm:** Mua gói Fast-Track Pass chỉ cấp quyền hưởng ưu đãi trong kỳ hạn hiệu lực và tặng một lượng điểm chào mừng nhỏ (`50` / `120` / `300` điểm), không cộng ồ ạt điểm lên hạng vĩnh viễn.
- **Quy trình thanh toán & kích hoạt:** Khách chọn gói → Hệ thống tạo đơn `VipPassOrder` (`PENDING_PAYMENT`) kèm mã **VietQR** nội dung chuyển khoản định danh → Khách chuyển khoản & gửi mã tham chiếu (`WAITING_APPROVAL`) → Bắn thông báo cho Admin → Admin duyệt → Kích hoạt ngay đặc quyền & thông báo cho User.

---

## 2.7. Trung Tâm CSKH & Khiếu Nại Hoàn Tiền Online Realtime (`/support`)

- **Thiết kế Chat-First linh hoạt:** Không bắt người dùng điền các biểu mẫu rườm rà (bỏ ô nhập tiêu đề cứng nhắc, bỏ bảng chọn lý do phức tạp). Nếu mở khiếu nại từ một đơn đặt phòng cụ thể, hệ thống tự động liên kết đơn đó và mở lại hội thoại đang hoạt động (nếu đã tồn tại); nếu nhắn tự do, khách chỉ cần nêu vấn đề trực tiếp và tùy chọn gắn thẻ ngữ cảnh (`Gắn đơn đặt phòng`, `Gắn chủ sở hữu / cơ sở`, `Kèm yêu cầu hoàn tiền Online`).
- **Tự động phân loại thông minh (`inferSmartTicketMetadata`):** Hệ thống tự phân tích nội dung khách nhắn để gán nhóm vấn đề (Khiếu nại phòng không đúng mô tả, Bị hủy phòng sau khi đã thanh toán, Yêu cầu hoàn tiền Online, Vấn đề với Chủ sở hữu, Hỗ trợ tài khoản...) và mức ưu tiên SLA.
- **Realtime 2 chiều (SSE):** Tin nhắn giữa Khách và Nhân viên CSKH cập nhật tức thì không cần F5, có chỉ báo **"Đang nhập..."**, khung chat cố định có thanh cuộn độc lập, hỗ trợ đính kèm ảnh minh chứng thực tế/biên lai Online.
- **Hoàn tiền 100% Online & Đánh giá CSAT:** Khi Admin CSKH xác minh và phê duyệt hoàn tiền, trạng thái hoàn tiền trực tuyến hiển thị minh bạch ngay trong hội thoại; sau khi hoàn tất phiếu, khách hàng chấm điểm hài lòng **CSAT 1–5 sao**.

---

## 2.8. Trợ Lý AI SmartStay Ask AI (`AiConciergeWidget`)

- **Tư vấn & Tìm phòng bằng Ngôn ngữ Tự nhiên:** Khách gõ tự do (VD: *"Tìm khách sạn Đà Nẵng view biển dưới 2 triệu cho 2 người cuối tuần"*), `ai-service` phân tích ý định, truy vấn dữ liệu phòng trống thực tế và gợi ý trực tiếp các thẻ phòng kèm giá & nút xem chi tiết.
- **Điều hướng Thông minh (Smart Navigation Links):** Khi khách nhắn muốn đi tới bất kỳ trang nào (VD: *"Đưa tôi tới trang lịch sử đặt phòng"*, *"Tôi muốn khiếu nại hoàn tiền"*, *"Đăng ký làm chủ khách sạn"*, *"Xem phòng homestay ở Đà Lạt"*...), AI trả về **Thẻ nút bấm điều hướng Indigo (`navigationActions`)** và link Markdown tương tác để click chuyển trang SPA tức thì trên 16+ tuyến đường toàn hệ thống.


---

# PHẦN 3: PHÂN HỆ AGENT (CHỦ SỞ HỮU & NHÂN VIÊN CƠ SỞ LƯU TRÚ) & CHI TIẾT NGHIỆP VỤ

**Phạm vi:** Toàn bộ Cổng Quản trị Doanh nghiệp Lưu trú Agent Portal (`/smart-stay-enterprise/agent/:propertySlug/:tab`, `/agent/**`, `/smartstay/agent`) gồm **14 Module vận hành PMS + OTA**, **11 Modal/Drawer chuyên dụng**, hệ thống phân quyền RBAC cấp cơ sở và cơ chế cô lập dữ liệu đa khách sạn (Multi-Property).

---

## 3.1. Kiến trúc Đa Cơ sở (Multi-Property) & Cô lập Dữ liệu

- Một Chủ sở hữu (`AGENT_ADMIN`) có thể vận hành **một hoặc nhiều cơ sở lưu trú** (Khách sạn, Homestay/Villa, Căn hộ/Nhà cho thuê) trên cùng một cổng quản trị, chuyển đổi linh hoạt giữa từng cơ sở hoặc chế độ tổng quan (`ALL`).
- **Cô lập dữ liệu nghiêm ngặt theo `propertyId` & `parentAgentId`:**
  - Mọi nghiệp vụ (phòng, hạng phòng, đơn đặt phòng, khách hàng, minibar, buồng phòng & bảo trì, sổ quỹ, hợp đồng thuê, nhân sự, tự động hóa) đều gắn chặt với `propertyId` của từng khách sạn — không bao giờ lẫn dữ liệu giữa các cơ sở khác nhau.
  - Tài khoản nhân viên con (`parentAgentId = hostId`) chỉ thấy và thao tác đúng các module/hành động được Chủ sở hữu cấp trong Ma trận RBAC nội bộ (`AgentRoleConfig`).
  - Khi Chủ sở hữu bị Admin khóa (`valid_flag = 3`), toàn bộ nhân viên con tự động bị chặn đăng nhập (kèm thông báo hiển thị email của Chủ sở hữu) và toàn bộ phòng đăng bán của chủ sở hữu đó tự động ẩn khỏi sàn OTA cho đến khi được kích hoạt lại.
- **Lắng nghe sự kiện Realtime SSE:** Portal tự động làm mới dữ liệu phòng/booking nền khi có đơn mới, cảnh báo quá hạn check-out, no-show hoặc hoàn tất quyết toán mà không cần tải lại trang.

---

## 3.2. Chi tiết Nghiệp vụ 14 Module Vận hành (Agent Portal)

### Module 1: Tổng quan & Thống kê Kinh doanh (`HOST_DASHBOARD_ANALYTICS`)
- **Mục đích:** Cung cấp bức tranh vận hành rõ ràng, tinh gọn (Calm Luxury, không màu mè) cho chủ khách sạn theo từng cơ sở hoặc toàn chuỗi.
- **Chỉ số cốt lõi:** Tổng doanh thu, Doanh thu thực nhận sau hoa hồng, Tổng đơn đặt phòng, Công suất lấp đầy phòng (Occupancy Rate), Số phòng trống/đang ở/đang dọn/bảo trì, Hiệu suất doanh thu theo ngày (`AgentDailyPerformance`) và hiệu suất từng hạng phòng (`AgentRoomPerformance`).
- **Quyền hạn:** `ANALYTICS_VIEW`, `ANALYTICS_EXPORT`.

### Module 2: Quản lý Hạng Phòng (`HOST_ROOM_TYPES`)
- **Mục đích:** Định nghĩa cấu trúc sản phẩm lưu trú cấp loại phòng (VD: *Deluxe Ocean View King*, *Suite Ban công*, *Phòng Gia đình*).
- **Nghiệp vụ:** Tạo/sửa/xóa mềm hạng phòng với giá cơ sở (`basePrice`), sức chứa tối đa (`maxOccupants`), diện tích (`areaSquareMeter`), mô tả, ảnh đại diện, bộ sưu tập ảnh, video tour 360° và tiện ích mặc định.
- **Khởi tạo Phòng Hàng loạt (`RoomTypeBatchModal`):** Cho phép tạo nhanh hàng chục phòng vật lý thuộc cùng một hạng phòng theo quy tắc đánh số tầng/phòng (VD: `101–110`, `201–210`) trong một thao tác.
- **Quyền hạn:** `ROOM_TYPE_VIEW`, `ROOM_TYPE_CREATE`, `ROOM_TYPE_EDIT`, `ROOM_TYPE_DELETE`.

### Module 3: Sơ đồ & Quản lý Phòng Vật lý (`HOST_ROOMS`)
- **Mục đích:** Quản lý trạng thái từng phòng cụ thể theo thời gian thực.
- **Vòng đời Trạng thái Phòng:**
  - `AVAILABLE` (Sẵn sàng đón khách) ↔ `RESERVED` (Đã giữ chỗ) → `OCCUPIED` (Đang có khách ở) → `CLEANING` (Chờ dọn vệ sinh sau check-out) → `AVAILABLE`.
  - `MAINTENANCE` (Đang sửa chữa thiết bị — tạm khóa không cho bán trên sàn).
- **Tính năng chuyên sâu:**
  - Cập nhật thông tin phòng nội bộ (`RoomFormModal`), quản lý danh mục tiện ích cơ sở (`Amenity` — `CrmAmenityModals`).
  - **Import Phòng từ Excel (`ROOM_IMPORT_EXCEL`):** Gửi file Excel sang `job-service` xử lý bất đồng bộ, báo lỗi chi tiết từng dòng (`RowErrorDetail`).
  - **Nhật ký Kiểm toán Phòng (`RoomAuditLog`):** Lưu vết mọi lần đổi trạng thái, sửa giá, check-in/out, bật/tắt đẩy Top.
- **Quyền hạn:** `ROOM_VIEW`, `ROOM_CREATE`, `ROOM_EDIT`, `ROOM_STATUS_CHANGE`, `ROOM_DELETE`, `ROOM_IMPORT_EXCEL`, `AMENITY_MANAGE`.

### Module 4: Đăng bán lên Sàn SmartStay OTA & Đẩy Top (`HOST_MARKETPLACE`)
- **Đăng bán Hạng phòng (`MarketplaceModal`):** Chọn hạng phòng nội bộ để niêm yết lên sàn OTA (`MarketplaceListing`) với tiêu đề tiếp thị, giá OTA (`otaPrice`), mức giảm giá (`discountPercent`), giá bán thực tế (`finalOnlinePrice`), chính sách hủy phòng (`FREE_24H`, `FLEXIBLE`, `STRICT`), bật/tắt Xác nhận tức thì (`instantBooking`), bật/tắt hiển thị Online (`isListedOnline`).
- **Nghiệp vụ Đẩy Top OTA 2 Hình thức (`OtaBoostModal`):**
  1. **Gói Trả trước Kỳ hạn (`PREPAID_PACKAGE`):**
     - `PKG_7D` (7 ngày — `199.000đ`) · `PKG_15D` (15 ngày — `349.000đ`) · `PKG_30D` (VIP 30 ngày — `599.000đ`).
     - Thanh toán qua Ví Host hoặc VietQR; hệ thống tự động tạo đơn `OtaBoostOrder`, cập nhật thời hạn `boostExpiresAt`, ghi bút toán chi phí `OTA_BOOST_MARKETING` vào Sổ Quỹ và lưu Audit Log.
  2. **Đẩy Top Hoa hồng theo Đơn (`COMMISSION_BOOST`):**
     - `COMM_3` (+3% hoa hồng) · `COMM_5` (+5% hoa hồng) · `COMM_8` (+8% hoa hồng siêu tốc).
     - Không mất phí trả trước; cộng thêm % hoa hồng trên các đơn đặt thành công trong thời gian bật.
- **Tác động trực tiếp lên Sàn:** Ảnh hưởng ngay tới đấu giá chất lượng **SmartRank v3.0** trên Trang chủ và thứ tự **SearchBoost tuần tự** trên Trang Tìm kiếm (gói mạnh hơn luôn xếp trên).
- **Quyền hạn:** `MARKETPLACE_VIEW`, `ROOM_MARKETPLACE_POST`, `MARKETPLACE_EDIT`, `MARKETPLACE_DELETE`.

### Module 5: Quản lý Đơn Đặt Phòng, Lễ tân & Hóa đơn (`HOST_BOOKINGS`)
- **Đặt phòng Trực tiếp / Walk-in (`DirectBookingModal`):** Lễ tân tạo đơn cho khách đến trực tiếp, chọn phòng vật lý, ngày giờ, tiền cọc và bàn giao nhận phòng ngay.
- **Chi tiết Đơn Đặt phòng & Vòng đời Booking:**
  - `PENDING` (Chờ xác nhận/thanh toán) → `CONFIRMED` (Đã xác nhận) → `CHECKED_IN` (Đã nhận phòng — phòng chuyển `OCCUPIED`) → `CHECKED_OUT` (Đã trả phòng — phòng tự chuyển `CLEANING`, sinh lệnh dọn phòng và kích hoạt cộng điểm VIP cho khách) hoặc `CANCELLED` (Đã hủy).
- **Phiếu Tính Tiền & Trả Phòng (`HostBillingDrawer` & `GuestInvoiceModal`):**
  - Tự động tổng hợp: Tiền phòng (kèm bóc tách VIP/Voucher nếu có) + Toàn bộ hóa đơn dịch vụ/minibar đã gọi vào phòng + Phụ phí/Khấu trừ cọc → Ra số tiền quyết toán cuối cùng.
  - Xuất **Hóa đơn lưu trú (`Invoice`)** thiết kế hiện đại, tối giản, chuẩn in ấn/đối soát.
- **Quyền hạn:** `BOOKING_VIEW`, `BOOKING_CREATE`, `BOOKING_EDIT`, `BOOKING_CHECKIN`, `BOOKING_CHECKOUT`, `BOOKING_CANCEL`.

### Module 6: Hồ sơ Khách hàng & Khai báo Tạm trú (`HOST_CUSTOMERS`)
- **CRM Khách lưu trú (`Customer`):** Lưu họ tên, SĐT, Email, số CCCD/Hộ chiếu, quốc tịch, ghi chú đặc biệt, lịch sử số lần lưu trú.
- **Khai báo Tạm trú Công an (`toggle-police`):** Đánh dấu trạng thái đã hoàn tất khai báo tạm trú theo quy định pháp luật cho từng khách nhận phòng.
- **Quyền hạn:** `CUSTOMER_VIEW`, `CUSTOMER_CREATE`, `CUSTOMER_EDIT`, `CUSTOMER_POLICE`, `CUSTOMER_DELETE`.

### Module 7: Dịch vụ & Minibar tại Phòng (`HOST_SERVICES`)
- **Quản lý Danh mục Dịch vụ (`ServiceItem` — `ServiceItemModal`):** Thêm/sửa/xóa mềm đồ uống minibar, ăn uống, giặt ủi, thuê xe, spa... với đơn giá và đơn vị tính.
- **Gọi Dịch vụ / Minibar vào Phòng (`ServiceOrder` — `OperationsModals`):** Ghi nhận nhanh món/dịch vụ cho từng phòng đang `OCCUPIED` (hỗ trợ gọi đơn lẻ hoặc nhiều món cùng lúc `batch`), quản lý trạng thái giao món và tự động đồng bộ vào Phiếu Tính Tiền khi khách trả phòng.
- **Lịch sử Gọi món & Dịch vụ:** Bảng dữ liệu chuẩn đồng bộ làm mẫu thiết kế cho toàn bộ các bảng dữ liệu trong hệ thống.
- **Quyền hạn:** `SERVICE_VIEW`, `SERVICE_ORDER_CREATE`, `SERVICE_ITEM_CREATE`, `SERVICE_ITEM_EDIT`, `SERVICE_ITEM_DELETE`.

### Module 8: Buồng Phòng & Bảo trì Thiết bị (`HOST_HOUSEKEEPING`)
- **Hoạt động cô lập theo từng Khách sạn (`propertyId`)** — đảm bảo badge số lượng trên menu chỉ đếm chính xác phiếu **đang chờ xử lý** của cơ sở hiện tại (khi xử lý xong toàn bộ thì badge về `0`).
- **Tách biệt Hàng đợi Đang xử lý vs Lịch sử Đã hoàn tất:**
  - *Màn hình chính:* Chỉ hiển thị các phiếu dọn phòng (`HousekeepingTask`) và phiếu sửa chữa thiết bị (`MaintenanceTicket`) đang mở (`PENDING` / `IN_PROGRESS`) để tránh rối mắt khi dữ liệu lên hàng trăm phiếu.
  - *Hyperlink Lịch sử Dọn dẹp & Lịch sử Bảo trì:* Click mở Popup chuyên biệt chứa toàn bộ phiếu đã hoàn tất (`DONE` / `RESOLVED`), có **bộ lọc theo khoảng ngày** và **dropdown lọc theo đúng danh sách nhân viên đã từng xử lý**, đồng thời cho phép **bấm "Yêu cầu dọn lại" (Re-clean)** nếu kiểm tra chưa đạt.
- **Liên thông Trạng thái Phòng:** Báo hỏng thiết bị có thể chuyển phòng sang `MAINTENANCE`; bấm "Báo sạch sẽ" / "Hoàn tất sửa chữa" tự động đưa phòng trở lại `AVAILABLE` và lưu tên nhân viên hoàn thành.
- **Quyền hạn:** `HOUSEKEEPING_VIEW`, `HOUSEKEEPING_DONE`, `HOUSEKEEPING_HISTORY_VIEW`, `HOUSEKEEPING_RECLEAN`, `MAINTENANCE_CREATE`, `MAINTENANCE_RESOLVE`.

### Module 9: Hợp đồng Thuê Dài hạn & Ký Điện tử (`HOST_LEASES`)
- Phục vụ mô hình Căn hộ dịch vụ / Nhà cho thuê / Khách sạn cho thuê tháng (`LeaseContract`).
- **Quy trình Tạo Hợp đồng 3 bước chuẩn pháp lý:**
  - **Bước 1 — Nhập thông tin hợp đồng:** Chọn phòng, khách thuê, CCCD, thời hạn thuê (ngày bắt đầu/kết thúc), giá thuê hàng tháng, tiền đặt cọc, chỉ số điện/nước ban đầu & đơn giá.
  - **Bước 2 — Đọc & Xác nhận Bộ Điều khoản Đầy đủ:** Hiển thị đầy đủ các điều khoản pháp lý (mục đích sử dụng, trách nhiệm bảo quản tài sản, kỳ hạn thanh toán, quy định trả phòng trước hạn & xử lý tiền cọc, nội quy lưu trú, giải quyết tranh chấp) — bắt buộc tick xác nhận đã đọc & đồng ý mới được đi tiếp.
  - **Bước 3 — Ký Điện tử (`LEASE_SIGN_ELECTRONIC`):** Xác nhận chữ ký số 2 bên và kích hoạt hiệu lực hợp đồng.
- **Quyền hạn:** `LEASE_VIEW`, `LEASE_CREATE`, `LEASE_SIGN_ELECTRONIC`, `LEASE_DELETE`.

### Module 10: Sổ Quỹ Thu Chi, Ví Đối tác & Quyết toán (`HOST_LEDGER`)
- **Ghi Sổ Quỹ Thu Chi nội bộ (`LedgerTransaction`):** Ghi phiếu Thu (tiền phòng, dịch vụ, thu khác) và phiếu Chi (điện nước, lương, bảo trì, chi phí đẩy Top OTA `OTA_BOOST_MARKETING`).
- **Đối soát Tài chính Sàn (`payment-service`):** Xem số dư khả dụng, số dư đang tạm giữ chờ hoàn tất lưu trú (`HostAccountBalance`), bảng công nợ hoa hồng sàn và chi tiết quyết toán thuế.
- **Gửi Yêu cầu Rút tiền / Quyết toán (`FINANCE_PAYOUT_REQUEST`):** Chủ cơ sở tạo yêu cầu rút tiền về tài khoản ngân hàng đã xác minh, gửi thông báo tới Finance Admin duyệt chi.
- **Quyền hạn:** `FINANCE_VIEW`, `FINANCE_RECEIPT_CREATE`, `FINANCE_PAYMENT_CREATE`, `FINANCE_PAYOUT_REQUEST`, `FINANCE_DELETE`.

### Module 11: Giá Động & Mã Voucher Khuyến mãi (`HOST_PRICING`)
- **Quy tắc Giá Động (`DynamicPriceRule`):** Thiết lập tự động tăng/giảm giá theo % hoặc số tiền cố định vào cuối tuần, mùa cao điểm, ngày lễ tết theo từng hạng phòng.
- **Tạo Mã Voucher Khuyến mãi (`PromotionVoucher`):** Tạo mã ưu đãi riêng cho khách sạn (giảm % hoặc số tiền, trần giảm tối đa, giá trị đơn tối thiểu, số lượt sử dụng, ngày hiệu lực), đồng bộ trực tiếp vào hệ thống kiểm tra mã lúc khách đặt phòng.
- **Quyền hạn:** `PRICING_VIEW`, `PRICING_VOUCHER_CREATE`, `PRICING_RULE_UPDATE`, `PRICING_VOUCHER_DELETE`.

### Module 12: Đánh giá & Phản hồi Khách hàng (`HOST_REVIEWS`)
- Xem danh sách đánh giá xác thực từ khách đã lưu trú tại từng cơ sở, điểm trung bình, lọc theo số sao và gửi **Phản hồi chính thức từ Chủ cơ sở** hiển thị công khai trên Storefront.
- **Quyền hạn:** `REVIEW_VIEW`, `REVIEW_REPLY`.

### Module 13: Danh bạ Nhân sự & Ma trận Phân quyền RBAC Nội bộ (`HOST_STAFF_MANAGEMENT`)
- **Quản lý Tài khoản Nhân viên (`HostStaffModals`):**
  - Thêm mới tài khoản nhân viên (tự động sinh `userCode` 10 số bất biến, gán vai trò con như Lễ tân, Buồng phòng, Kế toán, Quản lý cơ sở...).
  - **Chỉnh sửa thông tin nhân viên** trực tiếp qua popup icon Edit trong bảng danh bạ (thiết kế bảng đồng bộ chuẩn).
  - **Khóa tài khoản (`valid_flag = 3`)** và **Xóa mềm (`valid_flag = 2`)** — tuyệt đối không xóa cứng dữ liệu; khi nhân viên bị khóa cố đăng nhập sẽ nhận thông báo liên hệ email của Chủ sở hữu.
- **Ma trận Phân quyền Động cấp Cơ sở (`AgentRoleConfig`):** Chủ sở hữu cấu hình chi tiết quyền trên **14 module & 55+ hành động** cho từng chức danh nhân viên; áp dụng quy tắc kế thừa cha-con (tắt module cha thì mọi quyền con bên trong tự động vô hiệu), đồng bộ tức thì lên Gateway.
- **Quyền hạn:** `STAFF_VIEW`, `STAFF_CREATE`, `STAFF_EDIT`, `STAFF_LOCK`, `STAFF_DELETE`.

### Module 14: Tự động hóa Vận hành Cơ sở (`HOST_AUTOMATION`)
- Cấu hình quy tắc tự động cho từng khách sạn (`PropertyAutomationConfig`):
  - Tự động xử lý phòng quá giờ Check-out (`CheckoutExpiredSweep`).
  - Tự động hủy đơn No-show (khách không đến sau giờ quy định).
  - Tự động hủy đơn chưa thanh toán quá hạn.
- Cho phép kích hoạt quét kiểm tra thủ công theo quyền và theo dõi lịch sử vận hành tự động.
- **Quyền hạn:** `AUTO_JOB_VIEW`, `AUTO_JOB_RUN`.


---

# PHẦN 4: PHÂN HỆ ADMIN (QUẢN TRỊ SÀN SMARTSTAY) & CHI TIẾT NGHIỆP VỤ

**Phạm vi:** Toàn bộ Cổng Điều hành Sàn SmartStay (`/admin/**`, `/admin/finder`) gồm **Hệ thống Phân quyền RBAC 7 Vai trò (2 cấp VIEW/FULL)** và **18 Module Quản trị Toàn Sàn** bao phủ từ người dùng, đối tác, khách sạn, booking, tài chính/thuế, VIP/campaign, CSKH realtime, CMS banner, AI Engine, Batch Job đến quản trị file/log hạ tầng.

---

## 4.1. Hệ thống Phân quyền RBAC Sàn (7 Vai trò) & Quy tắc VIEW / FULL

### 4.1.1. Danh mục 7 Vai trò Quản trị Sàn (`PlatformRoleConfig`)

| STT | Mã vai trò (`roleCode`) | Tên hiển thị | Phạm vi nghiệp vụ được phân công |
| :-: | :--- | :--- | :--- |
| 1 | **`SUPER_ADMIN`** | Super Admin (Chủ Sàn) | Toàn quyền tối cao (`*`) trên mọi module, phân quyền RBAC, tài chính, hệ thống & hạ tầng. |
| 2 | **`SYSTEM_ADMIN`** | System Admin (Quản Trị Kỹ Thuật) | Quản trị tài khoản, đối tác, phân quyền RBAC, cấu hình hệ thống, AI Engine, Finder Logs, Audit Log và giám sát vận hành. |
| 3 | **`CONTENT_ADMIN`** | Content Admin (Quản Trị Nội Dung Sàn) | Kiểm duyệt cơ sở lưu trú, tin đăng bán OTA, đánh giá, CMS Banner 5 vị trí, chiến dịch khuyến mãi & quản lý địa danh hành chính. |
| 4 | **`FINANCE_ADMIN`** | Finance Admin (Quản Trị Tài Chính Sàn) | Quản lý doanh thu sàn, hoa hồng, quyết toán Payout đối tác, quy tắc thuế, đối soát hoàn tiền Online, phê duyệt gói VIP Pass và báo cáo tài chính. |
| 5 | **`BOOKING_ADMIN`** | Booking Admin (Quản Trị Đặt Phòng Sàn) | Điều phối đơn đặt phòng trên toàn sàn, hỗ trợ check-in/out/hủy đơn và phối hợp xử lý sự cố phòng. |
| 6 | **`REPORT_ADMIN`** | Report Admin (Chuyên Viên Phân Tích) | Xem và xuất báo cáo thống kê toàn sàn, doanh thu, hiệu suất đối tác và dữ liệu tổng hợp (không can thiệp chỉnh sửa dữ liệu vận hành). |
| 7 | **`SUPPORT_ADMIN`** | Support Admin (CSKH & Khiếu Nại) | Trực chat CSKH realtime, xác minh khiếu nại phòng, phê duyệt hoàn tiền 100% Online, xử lý đánh giá vi phạm và hỗ trợ tài khoản khách hàng. |

### 4.1.2. Cơ chế Thực thi 2 Cấp Quyền: `VIEW` (Chỉ xem) vs `FULL` (Toàn quyền)
- **Lưu trữ bền vững & Đồng bộ tức thì:** Mọi thay đổi trên Ma trận RBAC lưu trực tiếp xuống PostgreSQL (`platform_role_configs` & `api_endpoint_permissions`) dưới dạng mảng quyền JSON và lập tức phát tín hiệu làm mới cache về `api-gateway` (`RbacCacheSyncPublisher`) — tải lại trang (F5) giữ nguyên 100% cấu hình đã lưu.
- **Quyền `VIEW` (Read-Only):**
  - Hiển thị module tương ứng trên Sidebar và cho phép mở xem **đầy đủ toàn bộ dữ liệu, chi tiết popup, bộ lọc tìm kiếm** bên trong module đó.
  - Hiển thị thanh thông báo **"Chế độ Chỉ xem (Read-Only)"**, đồng thời **ẩn toàn bộ nút tác động ghi/sửa/xóa/duyệt vào cơ sở dữ liệu** và khóa các ô cấu hình trên tất cả các module có dữ liệu ghi (`admin-rbac`, `admin-accounts`, `admin-hosts`, `admin-requests`, `admin-hotels`, `admin-bookings`, `admin-reviews`, `admin-finance`, `admin-promotions`, `admin-support`, `admin-content`, `admin-locations`, `admin-settings`, `admin-ai-engine`, `admin-job-service`).
- **Quyền `FULL` (Read + Write):** Mở đầy đủ toàn bộ nút tạo mới, chỉnh sửa, phê duyệt, từ chối, khóa/mở khóa và xóa mềm, đồng thời được kiểm tra chặt ở cả tầng Frontend lẫn tầng Backend API Gateway.

---

## 4.2. Chi tiết Nghiệp vụ 18 Module Quản trị Sàn (Admin Portal)

### Module 1: Tổng quan & Thống kê Toàn Sàn (`ADMIN_ANALYTICS`)
- Tổng hợp đầy đủ mọi chỉ số sống của toàn hệ thống (thiết kế sạch, chuyên nghiệp, không màu mè):
  - Tổng giá trị giao dịch (GMV), Doanh thu hoa hồng sàn, Tỉ lệ tăng trưởng.
  - Tổng số Người dùng, Đối tác Chủ sở hữu, Hồ sơ chờ duyệt, Cơ sở lưu trú & Hạng phòng đang bán.
  - Tổng đơn đặt phòng theo trạng thái, tỉ lệ hoàn tất / tỉ lệ hủy.
  - Thống kê Hội viên VIP & doanh thu Fast-Track Pass, CSKH (SLA & CSAT), Top địa điểm thịnh hành thực tế.

### Module 2: Quản lý Tài khoản Người dùng & Admin (`ADMIN_ACCOUNTS`)
- Lọc chính xác theo vai trò chính (`USER`, `AGENT`, `ADMIN`), vai trò chi tiết (`subRole` — đủ 7 role Admin), trạng thái (`ACTIVE`, `LOCKED`, `DELETED`) và tìm kiếm theo tên/email/SĐT/`userCode` 10 số.
- Tạo mới & phân vai trò cho tài khoản quản trị viên sàn.
- **Khóa tài khoản (`valid_flag = 3`) / Mở khóa (`valid_flag = 1`) / Xóa mềm vĩnh viễn (`valid_flag = 2`)** — kèm kiểm soát phản hồi đăng nhập chuẩn xác theo đối tượng.

### Module 3: Quản lý Đối tác Chủ sở hữu (`ADMIN_HOSTS`)
- Quản trị toàn bộ Host đang hoạt động trên sàn, số lượng cơ sở & nhân viên trực thuộc.
- **Khóa / Kích hoạt lại Chủ sở hữu:** Khóa Host lập tức chặn đăng nhập toàn bộ nhân viên con và ẩn toàn bộ phòng của Host trên sàn; mở khóa sẽ tự động khôi phục lại toàn bộ.

### Module 4: Duyệt Hồ sơ Đăng ký Đối tác lên Sàn (`ADMIN_REQUESTS`)
- Tiếp nhận đơn đăng ký từ Wizard 4 bước của User (kèm thông báo realtime SSE ngay khi có đơn mới).
- **Popup xem chi tiết hồ sơ tối ưu:** Bố cục lưới gọn gàng giúp kiểm duyệt toàn bộ thông tin pháp lý, ảnh cơ sở, địa chỉ 3 cấp mà không phải cuộn trang dài.
- **Phê duyệt (`APPROVE`):** Tự động nâng cấp tài khoản lên `AGENT` / `AGENT_ADMIN`, khởi tạo cơ sở lưu trú ban đầu và gửi thông báo realtime cho người dùng.
- **Từ chối (`REJECT`):** Nhập lý do từ chối cụ thể và gửi thông báo ngay tới người dùng để bổ sung hồ sơ.

### Module 5: Kiểm duyệt Cơ sở Lưu trú & Tin đăng OTA (`ADMIN_HOTELS`)
- Giám sát toàn bộ khách sạn, homestay, căn hộ và các hạng phòng đang đăng bán trên sàn SmartStay OTA.
- Xem chi tiết tin đăng, trạng thái gói Đẩy Top OTA (`PREPAID_PACKAGE` / `COMMISSION_BOOST`), tạm ẩn hoặc gỡ tin đăng vi phạm chính sách.

### Module 6: Quản lý Đơn Đặt Phòng Toàn Sàn (`ADMIN_BOOKINGS`)
- Tra cứu mọi đơn đặt phòng xuyên suốt các cơ sở trên sàn, xem chi tiết bóc tách giá (giá gốc, giảm VIP, mã Voucher, hoa hồng sàn), theo dõi trạng thái thanh toán Online và hỗ trợ can thiệp xử lý khi có tranh chấp.

### Module 7: Tài chính, Hoa hồng, Quyết toán & Thuế (`ADMIN_FINANCE`)
- Kết nối trực tiếp `payment-service :8084`:
  - **Dashboard Tài chính:** Tổng dòng tiền thu hộ, số dư ví các Host, tổng hoa hồng thực thu, công nợ chờ quyết toán.
  - **Quy tắc Hoa hồng (`CommissionRule`):** Cấu hình tỉ lệ hoa hồng chuẩn theo loại hình cơ sở (Hotel / Homestay / Rental House) hoặc theo đối tác.
  - **Quy tắc Thuế & Quyết toán Thuế (`TaxRule`):** Quản lý VAT, thuế thu nhập/nhà thầu; bấm biểu tượng xem chi tiết mở **Popup Toàn màn hình (Full-screen)** hiển thị đầy đủ bảng kê thuế & bút toán đối soát rõ ràng.
  - **Duyệt Quyết toán / Chi trả Đối tác (`Settlement`):** Xác nhận lệnh Payout cho Host, tự động cập nhật `HostAccountBalance`, ghi `FinancialLedger` và bắn thông báo cho Host.
  - **Đối soát Giao dịch (`ReconciliationRecord`)** & theo dõi các giao dịch hoàn tiền Online.

### Module 8: Khuyến mãi, Campaign & Quản lý VIP Động (`ADMIN_PROMOTIONS`)
- **Quản lý Chiến dịch & Voucher Toàn Sàn:** Tạo/sửa/ẩn mã ưu đãi sàn, mã sự kiện, mã độc quyền VIP (`VIP_LOYALTY`).
- **Quản trị Hệ thống VIP & Gói Kỳ hạn (Fast-Track Pass) Động (`VipSystemConfig`):**
  - Chỉnh sửa thủ công **Trần giảm giá tối đa toàn sàn** (`globalMaxDiscountPercent`, mặc định `30%`).
  - Cấu hình động ngưỡng lên hạng và quyền lợi của 5 hạng VIP (`MEMBER`, `SILVER`, `GOLD`, `PLATINUM`, `DIAMOND`).
  - **Quản lý động các Gói VIP Kỳ hạn:** Trình bày dạng **lưới các thẻ vuông trực quan (3 gói mặc định + nút Thêm gói mới hoàn toàn động)** — click trực tiếp vào từng thẻ để mở Popup chỉnh sửa tên gói, hạng mục tiêu, số tháng, giá bán, điểm thưởng chào mừng, danh sách quyền lợi hoặc thêm/xóa gói mà không cần can thiệp code.
  - **Phê duyệt Đơn mua VIP Fast-Track Pass (`VipPassOrder`):** Kiểm tra mã chuyển khoản VietQR, bấm duyệt để kích hoạt ngay hạng VIP có thời hạn và bắn thông báo cho khách hàng.

### Module 9: Trung tâm CSKH & Khiếu nại Hoàn tiền Online Realtime (`ADMIN_SUPPORT`)
- Kết nối trực tiếp microservice độc lập `support-service :8089`:
  - **Hàng đợi Phiếu Hỗ trợ thông minh:** Lọc theo trạng thái (`OPEN`, `IN_PROGRESS`, `WAITING_CUSTOMER`, `RESOLVED`, `CLOSED`), mức độ ưu tiên (`URGENT`, `HIGH`, `MEDIUM`, `LOW`), nhóm khiếu nại và người phụ trách.
  - **Khung Chat Realtime tối ưu:** Phần nội dung hội thoại có thanh cuộn độc lập trong khung cố định thoải mái (thông tin đơn đặt phòng & điều phối bố trí gọn bên cột phải), cập nhật tức thì qua SSE + chỉ báo *Đang nhập (Typing)* + xem phóng to ảnh minh chứng.
  - **Trợ lý AI Gợi ý Phản hồi (`POST /support/tickets/:id/ai-suggest`)** & **Thư viện Mẫu trả lời nhanh (`SupportCannedResponse` / Macros)**.
  - **Quy trình Xác minh & Phê duyệt Hoàn tiền 100% Online (`POST /support/tickets/:id/refund-decision`):** Nhân viên CSKH/Finance kiểm tra lý do (phòng sai mô tả, sàn/chủ hủy phòng sau thanh toán...), chọn Phê duyệt toàn phần/một phần hoặc Từ chối kèm ghi chú → Tự động ghi nhận hoàn tiền trực tuyến và bắn thông báo thời gian thực cho khách hàng.
  - **Thống kê CSKH:** Tỉ lệ đạt SLA, điểm hài lòng khách hàng trung bình (CSAT 1–5 sao).

### Module 10: CMS Banner Sàn (`ADMIN_CONTENT`)
- Quản trị trọn gói **5 vị trí hiển thị trực tiếp trên Storefront** (`ANNOUNCEMENT_BAR`, `HERO_HOME`, `DEALS_SECTION`, `POPULAR_DESTINATIONS`, `POPUP_MODAL`).
- Tính năng đầy đủ:
  - Lọc theo vị trí và trạng thái lịch chạy (Đang chạy, Sắp chạy, Đã hết hạn, Tạm ẩn).
  - **Upload ảnh banner trực tiếp** (`POST /cms/banners/upload`) hoặc dùng URL ảnh + **Xem trước trực tiếp (Live Preview)** như hiển thị thật trên Storefront.
  - Thiết lập Tiêu đề, Phụ đề, Nhãn nút (`buttonText`), Liên kết đích (`targetUrl` có bộ gợi ý nhanh các trang trong hệ thống), **Lịch tự động bật/tắt theo `startDate` & `endDate`**.
  - Sắp xếp thứ tự hiển thị (`▲ / ▼` — `PUT /{id}/order`), **Nhân bản nhanh (Duplicate)**, theo dõi chỉ số thực tế **Lượt hiển thị (Impressions), Lượt click (Clicks) và Tỉ lệ nhấp (CTR %)**.

### Module 11: Kiểm duyệt Đánh giá (`ADMIN_REVIEWS`)
- Xem toàn bộ đánh giá của khách hàng trên toàn sàn, lọc theo số sao/cơ sở, ẩn hoặc xử lý các đánh giá vi phạm tiêu chuẩn cộng đồng.

### Module 12: Quản trị Địa danh Hành chính (`ADMIN_LOCATIONS`)
- Kết nối `location-service :8087`: quản lý dữ liệu Tỉnh/Thành phố (`Province`), Phường/Xã (`Ward`), Thôn/Ấp (`Hamlet`), kích hoạt đồng bộ và xem nhật ký đồng bộ (`LocationSyncLog`).

### Module 13: Quản trị AI Engine (`ADMIN_AI_ENGINE`)
- Kết nối `ai-service :8088`:
  - Chuyển đổi trực tiếp giữa **Ollama Local** (chạy model nội bộ tiết kiệm chi phí) và **Google Gemini Cloud** (API Key bảo mật).
  - **Đồng bộ danh sách model trực tiếp từ Google Gemini API**, bật/tắt tiến trình Ollama server ngay trên giao diện để giải phóng RAM khi không sử dụng, kiểm tra kết nối (Test Ping) và cấu hình tham số sinh phản hồi.

### Module 14: Trung tâm Batch Job & Fleet Resource Governor (`ADMIN_JOB_SERVICE`)
- Kết nối `job-service :8085`:
  - **Công tắc vận hành chủ động:** Admin có thể bật/tắt dịch vụ Batch Job ngay trên giao diện, xem trạng thái khóa phân tán (`JobLock`) tránh chạy trùng.
  - **6 Chiến lược Batch Job tự động (quét xuyên suốt toàn bộ Host):**
    1. `RoomExcelImportStrategy`: Import danh sách phòng hàng loạt từ Excel.
    2. `CheckoutExpiredStrategy`: Quét toàn bộ cơ sở phát hiện đơn quá giờ Check-out, tự động cập nhật trạng thái phòng & cảnh báo chủ cơ sở.
    3. `NoShowAutoCancelStrategy`: Tự động hủy các đơn khách không đến nhận phòng (No-show) để giải phóng phòng trống.
    4. `UnpaidBookingExpireStrategy`: Hủy đơn giữ chỗ quá hạn thanh toán Online.
    5. `OtaBoostSweepStrategy`: Tự động quét và kết thúc các gói Đẩy Top trả trước đã hết hạn `boostExpiresAt`.
    6. `VoucherExpireSweepStrategy`: Tự động vô hiệu hóa các mã Voucher quá hạn sử dụng.
  - **Lịch sử Chạy Job có Phân trang đầy đủ** (xem trạng thái, thời gian xử lý, số bản ghi thành công/lỗi).
  - **Fleet Resource Governor:** Giám sát tài nguyên RAM/CPU của từng Microservice (`ServiceResourcePolicy`, `ResourceAuditLog`) và thiết lập chính sách giới hạn tài nguyên an toàn.

### Module 15: Ma trận Phân quyền RBAC & Data Scope (`ADMIN_RBAC`)
- Giao diện thiết kế lại hiện đại, trực quan theo từng nhóm module: gán nhanh quyền `VIEW` (Chỉ xem) hoặc `FULL` (Toàn quyền) cho từng vai trò trong 7 vai trò Admin; quản lý danh mục quy tắc bảo vệ endpoint (`api_endpoint_permissions`).

### Module 16: Nhật ký Kiểm toán Hệ thống (`ADMIN_AUDIT_LOG`)
- Ghi nhận bất biến mọi hành động trọng yếu của hệ thống (`PlatformAuditLog`: người thao tác, vai trò, hành động, đối tượng, thời gian, chi tiết thay đổi) với **phân trang đầy đủ** và bộ lọc tìm kiếm nhanh.

### Module 17: Cài đặt Hệ thống Sàn (`ADMIN_SETTINGS`)
- Cấu hình thông số vận hành toàn sàn (`PlatformSystemSettings`): thông tin pháp nhân, tài khoản ngân hàng nhận VietQR của sàn, tỉ lệ phí mặc định, cấu hình bảo trì và các chính sách chung.

### Module 18: Trình quản lý Tệp & Log Hệ thống (`ADMIN_FINDER` — `/admin/finder`)
- Kết nối `finder-service :8086` (mở cửa sổ riêng chuyên dụng cho Super Admin / System Admin): duyệt cây thư mục `finder/` (`documents`, `logs`, `configs`, `backups`, `uploads`, `scripts`), xem nội dung log trực tiếp của từng microservice theo thời gian thực để chẩn đoán lỗi nhanh.


---

# PHẦN 5: CÁC LUỒNG NGHIỆP VỤ XUYÊN SUỐT (END-TO-END) & QUY TẮC HỆ THỐNG

**Phạm vi:** Mô tả trọn vẹn **12 Luồng nghiệp vụ liên phân hệ (User ↔ Agent ↔ Admin)** và **Bảng 35 Quy tắc Nghiệp vụ Chuẩn (BR-01 đến BR-35)** đóng vai trò nguồn tham chiếu duy nhất (Single Source of Truth) cho phát triển, kiểm thử và vận hành SmartStay.

---

## 5.1. 12 Luồng Nghiệp vụ Xuyên suốt (End-to-End Business Flows)

### Luồng 1: Khám phá → Tìm kiếm → Đặt phòng → Thanh toán 100% Online → Check-in/Out → Quyết toán
1. **User** truy cập Trang chủ (`/`) → Hệ thống gọi `home-feed` chạy **SmartTrend v2.0** (Top 4 điểm đến thực tế kèm caption riêng) & **SmartRank v3.0** (Top Picks 50/50 Sponsored/Organic, Hot Deals, Category Highlights) + hiển thị **CMS Banner 5 vị trí**.
2. **User** nhập điểm đến/ngày/khách sang `/search` → Backend kiểm tra phòng trống thực tế cấp `RoomType`, chạy lọc theo tiêu chí, sau đó chạy **SearchBoost** (khách sạn đẩy Top mạnh nhất lên đầu tuần tự, tiếp theo là Organic theo lượt đặt thực tế). User áp dụng Filter → bảo toàn 100% điều kiện lọc; đổi Sort → tuân thủ 100% tiêu chí Sort.
3. **User** vào `/listings/:id`, chọn ngày, áp dụng VIP tự động (hoặc mã Voucher theo quy tắc chống cộng dồn & trần giảm giá `<= 30%`) và thực hiện **Thanh toán 100% Online**.
4. **Hệ thống** tự động gán 1 phòng vật lý trống cho đơn, ghi nhận thanh toán tạm giữ trên `payment-service`, bắn thông báo SSE cho cả User và Agent.
5. **Agent (Lễ tân)** tiếp nhận đơn trên `HOST_BOOKINGS` → Xác nhận → Bàn giao nhận phòng (`CHECKED_IN`, phòng chuyển `OCCUPIED`) → Ghi nhận Minibar/Dịch vụ phát sinh (`HOST_SERVICES`) → Làm thủ tục trả phòng qua Phiếu Tính Tiền (`CHECKED_OUT`).
6. **Hệ thống tự động hóa sau Check-out:**
   - Phòng chuyển sang `CLEANING` và tự động sinh lệnh dọn phòng trên `HOST_HOUSEKEEPING`.
   - Kích hoạt cộng điểm VIP (`1 điểm / 10.000đ` chi tiêu thực tế) và xét thăng hạng tự nhiên cho User.
   - Chuyển doanh thu ròng (sau khấu trừ hoa hồng sàn & thuế) sang số dư khả dụng trên `HostAccountBalance`.
   - Mở quyền viết **Đánh giá xác thực** cho User.
7. **Agent** gửi yêu cầu rút tiền (`FINANCE_PAYOUT_REQUEST`) → **Finance Admin** kiểm tra quyết toán & thuế (popup full-screen) → Duyệt chi `Settlement` → Bắn thông báo hoàn tất cho Agent.

### Luồng 2: Tích điểm VIP Tự nhiên & Đăng ký Gói VIP Kỳ hạn (Fast-Track Pass)
1. **Tự nhiên:** Chỉ đơn `CHECKED_OUT` mới tích điểm và tính số chuyến. Đạt đồng thời cả 2 điều kiện (Số chuyến `&&` Tổng chi tiêu) sẽ tự động nâng hạng `SILVER` → `GOLD` → `PLATINUM` → `DIAMOND`.
2. **Fast-Track Pass:** **Admin** cấu hình động các gói trên `ADMIN_PROMOTIONS` → **User** chọn gói tại `/profile?tab=vip` → Nhận mã VietQR định danh (`PENDING_PAYMENT`) → Chuyển khoản & gửi mã tham chiếu (`WAITING_APPROVAL`) → Thông báo tới **Admin** → Admin duyệt → Kích hoạt quyền lợi theo kỳ hạn + tặng điểm chào mừng nhỏ (không lạm dụng) → Tự động giảm giá trên hóa đơn đặt phòng (trong giới hạn lượt/tháng).

### Luồng 3: Đăng ký Chủ sở hữu (4 Bước) & Duyệt Đối tác
1. **User** thực hiện Wizard 4 bước (`/auth/register/host/step-1..4`) và gửi hồ sơ → Tài khoản gắn trạng thái `PENDING_AGENT` → **Thông báo SSE gửi ngay tới Admin**.
2. **Admin** mở `ADMIN_REQUESTS`, xem chi tiết hồ sơ (popup gọn không phải cuộn dài):
   - Nếu **Phê duyệt**: Nâng quyền `AGENT`, tự động khởi tạo cơ sở lưu trú `Property`, bắn **Thông báo SSE báo thành công cho User**.
   - Nếu **Từ chối**: Ghi rõ lý do từ chối và bắn **Thông báo SSE kèm lý do cho User**.

### Luồng 4: Đăng bán Phòng OTA & Mua Gói Đẩy Top (Monetization Loop)
1. **Agent** đăng bán hạng phòng (`HOST_MARKETPLACE`) và chọn kích hoạt Đẩy Top (`OtaBoostModal`):
   - `PREPAID_PACKAGE` (`PKG_7D` / `PKG_15D` / `PKG_30D`): thanh toán ngay, tự động ghi chi phí `OTA_BOOST_MARKETING` vào Sổ Quỹ Host.
   - `COMMISSION_BOOST` (`COMM_3` / `COMM_5` / `COMM_8`): cộng thêm % hoa hồng trên đơn đặt thành công.
2. Tin đăng lập tức nhận `boostPowerScore` tương ứng (`52..100+`), tự động tăng hạng lên đầu tuần tự trên `/search` và tham gia đấu giá chất lượng `SmartRank v3.0` trên Trang chủ.
3. Định kỳ, `OtaBoostSweepStrategy` trên `job-service` tự động quét và dừng các gói trả trước đã quá `boostExpiresAt`.

### Luồng 5: Khiếu nại Phòng & CSKH Realtime Hoàn tiền 100% Online
1. **User** mở khiếu nại trực tiếp từ đơn đặt phòng (hoặc trang `/support`) theo giao diện Chat-First linh hoạt (không bắt điền form rườm rà), có thể đính kèm ảnh minh chứng và bật cờ yêu cầu hoàn tiền Online.
2. `support-service` tự động phân loại vấn đề & mức SLA, phát sự kiện **Realtime SSE** tới `ADMIN_SUPPORT` và chuông thông báo Admin.
3. **Support Admin** nhận phiếu, trao đổi 2 chiều realtime (có *Typing indicator*, gợi ý AI `ai-suggest` và Macros), xác minh sự cố (phòng sai mô tả, chủ/sàn hủy sau thanh toán...).
4. **Admin** ra quyết định hoàn tiền (`refund-decision`) → Ghi nhận hoàn tiền 100% Online → Cập nhật ngay trong hội thoại & gửi thông báo cho User → User chấm điểm hài lòng **CSAT 1–5 sao**.

### Luồng 6: Khóa Tài khoản Dây chuyền, Soft-Delete (`valid_flag`) & Mã Định danh 10 số
1. Mọi tài khoản được sinh mã `userCode` 10 số ngẫu nhiên bất biến khi khởi tạo.
2. Thao tác xóa trên các thực thể lõi chỉ cập nhật `valid_flag = 2` (Soft-Delete); mọi truy vấn mặc định chỉ lấy `valid_flag = 1`.
3. Khóa tài khoản đặt `valid_flag = 3`:
   - Khóa User / Host bởi Admin → Báo khóa & hướng dẫn liên hệ Admin.
   - Khóa Nhân viên bởi Host (hoặc Host bị Admin khóa) → Chặn đăng nhập nhân viên & hiển thị email liên hệ của Host; đồng thời ẩn toàn bộ phòng của Host khỏi sàn cho tới khi Host được mở khóa lại.

### Luồng 7: Quản lý Buồng phòng & Bảo trì Tách lịch sử theo Từng Khách sạn
1. Mọi phiếu dọn phòng và phiếu sửa chữa gắn chặt với `propertyId` của khách sạn đó.
2. Phiếu đang mở nằm ở màn hình vận hành chính (badge sidebar đếm đúng số phiếu mở); khi hoàn tất (`DONE`/`RESOLVED`) lập tức chuyển vào **Popup Lịch sử** có lọc theo ngày & theo nhân viên xử lý, hỗ trợ bấm **Yêu cầu dọn lại** nếu cần.

### Luồng 8: Hợp đồng Thuê Dài hạn 3 Bước & Ký Điện tử
- Nhập thông tin thuê & chỉ số điện/nước → Đọc & xác nhận bộ điều khoản pháp lý đầy đủ → Ký điện tử (`LEASE_SIGN_ELECTRONIC`) → Lưu hợp đồng có hiệu lực & gắn trạng thái phòng thuê dài hạn.

### Luồng 9: Quản trị Phân quyền Động RBAC 2 Cấp (`VIEW` / `FULL`)
- Super Admin / System Admin bật `VIEW` hoặc `FULL` cho 7 vai trò Admin (hoặc Host chỉnh Ma trận 14 module cho nhân viên) → Lưu DB → Đẩy tín hiệu làm mới cache sang `api-gateway` → UI tự động áp dụng chế độ Read-Only (ẩn nút ghi/sửa/xóa) hoặc Full quyền ngay lập tức và giữ nguyên sau khi F5.

### Luồng 10: Vận hành Batch Job Toàn hệ thống & Điều tiết Tài nguyên
- Admin bật `job-service` trên UI → Các job theo lịch trình (có khóa phân tán `JobLock`) quét xuyên suốt toàn bộ Host (trả phòng quá hạn, hủy no-show, hủy chưa thanh toán, tắt boost/voucher hết hạn) → Ghi lịch sử phân trang & bắn thông báo SSE cho từng Host bị ảnh hưởng.

### Luồng 11: Quản trị & Đo lường CMS Banner Sàn 5 Vị trí
- Content Admin tạo/upload ảnh/lên lịch banner cho 5 vị trí → Storefront chỉ hiển thị banner đang nằm trong khung giờ hiệu lực → Tự động gửi Impression (1 lần/phiên) và Click → Admin theo dõi hiệu quả CTR % trực tiếp.

### Luồng 12: Trợ lý AI Concierge & Điều hướng Thông minh
- Khách hàng hỏi phòng hoặc yêu cầu đi tới bất kỳ chức năng nào → `ai-service` (Ollama hoặc Gemini + bộ giải mã NLU dự phòng) trả về tư vấn + danh sách phòng phù hợp + **Thẻ nút điều hướng SPA (`navigationActions`)** chuyển trang tức thì.

---

## 5.2. Bảng Tổng hợp 35 Quy tắc Nghiệp vụ Cốt lõi (Business Rules)

| Mã BR | Phân hệ | Nội dung Quy tắc Nghiệp vụ Bắt buộc |
| :--- | :--- | :--- |
| **BR-01** | Toàn hệ thống | Mọi tài khoản đều có `userCode` gồm 10 chữ số ngẫu nhiên duy nhất, tuyệt đối không thể chỉnh sửa sau khi tạo. |
| **BR-02** | Toàn hệ thống | Dữ liệu chính áp dụng Soft-Delete (`valid_flag = 2`), khóa tài khoản dùng `valid_flag = 3`; mọi truy vấn vận hành chỉ lấy `valid_flag = 1`. |
| **BR-03** | Bảo mật | Khi tài khoản Host bị khóa (`valid_flag = 3`), toàn bộ nhân viên con không đăng nhập được và toàn bộ tin đăng phòng của Host tự động ẩn khỏi sàn. |
| **BR-04** | Bảo mật | Thông báo lỗi đăng nhập phân tách rõ: xóa vĩnh viễn (`valid_flag = 2`), khóa bởi Host (hiện email Host), khóa bởi Admin (hướng dẫn liên hệ Admin). |
| **BR-05** | RBAC | Quyền con trong phân hệ Agent chỉ có hiệu lực khi module cha đang được bật. |
| **BR-06** | RBAC Admin | Quyền `VIEW` cho phép xem đầy đủ dữ liệu module nhưng ẩn mọi nút ghi/sửa/xóa/duyệt và khóa input cấu hình; quyền `FULL` cho toàn quyền thao tác. |
| **BR-07** | RBAC | Thay đổi ma trận RBAC phải lưu bền vững xuống PostgreSQL và đồng bộ tức thì cache về `api-gateway`. |
| **BR-08** | Storefront | Thuật toán Địa điểm Thịnh hành (`SmartTrend v2.0`) chỉ dựa trên dữ liệu booking thực tế hợp lệ (loại `CANCELLED`/`REJECTED`/Host bị khóa) và trả đúng Top 4. |
| **BR-09** | Storefront | Thẻ Địa điểm Thịnh hành hiển thị tinh gọn: Tên địa điểm, Caption riêng địa phương và Giá khởi điểm (không hiển thị nhãn Top 1–4 hay số lượt đặt). |
| **BR-10** | Storefront | Kệ Top Picks Trang chủ (`SmartRank v3.0`) khóa cứng tối đa 2 Tài trợ / tối thiểu 2 Tự nhiên (50/50), tối đa 1 phòng/khách sạn, vượt ngưỡng chất lượng `Bayesian >= 4.2`. |
| **BR-11** | Search | Tìm kiếm phòng trống chỉ kiểm tra và hiển thị ở cấp Hạng phòng (`RoomType`), tuyệt đối không lộ số phòng vật lý trước khi đặt. |
| **BR-12** | Search | Ở chế độ mặc định (`DEFAULT`), tất cả phòng đang Đẩy Top còn hiệu lực xếp lên đầu tuần tự theo sức mạnh gói (`PKG_30D > COMM_8 > PKG_15D > COMM_5 > PKG_7D > COMM_3 > Legacy`), sau đó đến Organic theo lượt đặt thực tế. |
| **BR-13** | Search | Mọi bộ lọc (Filter) phải thực thi đầy đủ trước khi xếp hạng; mọi tiêu chí Sắp xếp chủ động (Sort theo giá/đánh giá/phòng trống) phải được tuân thủ 100%. |
| **BR-14** | Thanh toán | Thanh toán đặt phòng trên sàn và hoàn tiền khiếu nại thực hiện **100% Online** (không dùng luồng offline trên sàn). |
| **BR-15** | VIP Loyalty | 1 điểm VIP = 10.000đ chi tiêu phòng thực tế; chỉ cộng điểm và tính chuyến khi đơn đạt trạng thái `CHECKED_OUT`. |
| **BR-16** | VIP Loyalty | Thăng hạng VIP tự nhiên bắt buộc thỏa mãn đồng thời (`&&`) cả Số chuyến tối thiểu và Tổng chi tiêu tối thiểu (Bạc: 10 chuyến & 20tr; Vàng: 20 & 45tr; Bạch Kim: 35 & 95tr; Kim Cương: 60 & 200tr). |
| **BR-17** | VIP Loyalty | Gói VIP Kỳ hạn (Fast-Track Pass) cấp đặc quyền trong thời hạn gói + điểm chào mừng nhỏ không lạm dụng; Admin cấu hình động hoàn toàn (sửa/thêm gói mới). |
| **BR-18** | Định giá | Chiết khấu VIP tự động áp dụng theo hạn mức tháng & trần tối đa/đơn; không cộng dồn tràn lan khi áp dụng thêm mã Voucher/Campaign và không vượt trần giảm giá toàn sàn (`globalMaxDiscountPercent`). |
| **BR-19** | Ví Voucher | Người dùng có menu Ví Mã Ưu Đãi riêng trong `/profile` để quản lý mã sàn, mã VIP, mã cá nhân đổi điểm và lịch sử tiết kiệm; không để lẫn lộn vào màn hình hạng VIP. |
| **BR-20** | CSKH | Dịch vụ CSKH chạy độc lập (`support-service :8089`), hỗ trợ chat 2 chiều thời gian thực SSE + Typing + ảnh minh chứng; giao diện User theo mô hình Chat-First linh hoạt không ép form rườm rà. |
| **BR-21** | CSKH | Khung chat ở cả User và Admin giữ cố định chiều cao có thanh cuộn nội bộ độc lập để thao tác thoải mái. |
| **BR-22** | CSKH | Nhân viên CSKH có quy trình xác minh khiếu nại và phê duyệt hoàn tiền trực tuyến tích hợp ngay trong phiếu hỗ trợ. |
| **BR-23** | CMS Banner | Banner chỉ hiển thị công khai trên Storefront khi đang bật và nằm trong khoảng `startDate <= now <= endDate`; `POPUP_MODAL` hiển thị tối đa 1 lần/phiên; ghi nhận Impression (chống trùng phiên) & Click thực. |
| **BR-24** | AI Concierge | Trợ lý AI hỗ trợ cả tư vấn tìm phòng lẫn điều hướng SPA (`navigationActions`) bằng link/nút bấm tương tác; hỗ trợ chuyển đổi nóng Ollama ↔ Gemini. |
| **BR-25** | Thông báo | Mọi sự kiện trọng yếu (Đăng ký Host, Duyệt/Từ chối Host, Booking, VIP, Hoàn tiền, Payout, CSKH, Auto-Job) phải gửi thông báo đúng vai trò đích (User / Agent / Admin) qua SSE. |
| **BR-26** | Agent PMS | Mọi dữ liệu vận hành cơ sở (phòng, đơn, minibar, dọn phòng, bảo trì, hợp đồng, sổ quỹ) cô lập chặt chẽ theo `propertyId` của từng khách sạn. |
| **BR-27** | Housekeeping | Phiếu dọn phòng/bảo trì hoàn tất được đẩy vào Popup Lịch sử (có lọc theo ngày và nhân viên xử lý + nút dọn lại); badge đếm menu chỉ phản ánh đúng số phiếu đang mở của cơ sở hiện tại. |
| **BR-28** | Hợp đồng | Tạo hợp đồng thuê dài hạn bắt buộc đi qua đủ 3 bước: Nhập thông tin → Đọc & xác nhận bộ điều khoản đầy đủ → Ký điện tử. |
| **BR-29** | Hóa đơn | Phiếu tính tiền khi Check-out tự động hợp nhất tiền phòng, minibar/dịch vụ phát sinh, chiết khấu và tiền cọc. |
| **BR-30** | Đẩy Top OTA | Mua gói Đẩy Top trả trước tự động ghi nhận chi phí Marketing vào Sổ Quỹ Host và tạo bản ghi `OtaBoostOrder` có ngày hết hạn rõ ràng. |
| **BR-31** | Tài chính | Mọi lệnh quyết toán Payout đối tác phải đối soát qua `HostAccountBalance` và ghi bút toán sổ cái `FinancialLedger`; chi tiết Quyết toán Thuế hiển thị popup toàn màn hình. |
| **BR-32** | Batch Job | Batch Job quét tự động (`CheckoutExpired`, `NoShow`, `Unpaid`, `OtaBoost`, `Voucher`) phải quét toàn bộ các Host đủ điều kiện, sử dụng `JobLock` chống chạy trùng và lưu lịch sử có phân trang. |
| **BR-33** | Audit Log | Lịch sử chạy Job và Nhật ký Kiểm toán Admin (`PlatformAuditLog`) bắt buộc hỗ trợ phân trang đầy đủ. |
| **BR-34** | Bảo trì RBAC | Quy ước vận hành dự án: mỗi khi phát triển thêm tính năng mới cho Admin Portal hoặc Agent Portal bắt buộc đăng ký quyền tương ứng vào Ma trận RBAC. |
| **BR-35** | UI/UX | Toàn bộ giao diện tuân thủ ngôn ngữ Calm Luxury (Slate/White + 1 màu nhấn Indigo), đồng bộ bảng biểu/popup, hỗ trợ đầy đủ Light & Dark Mode kể cả các trang lỗi 403/404. |
| **BR-36** | VAT & Định giá | Thuế VAT là khoản thu hộ nộp Nhà nước, không trừ vào hoa hồng sàn. Hỗ trợ cờ *Đã bao gồm VAT* theo hạng phòng khi đặt phòng. |
| **BR-37** | Check-out Online/Offline | Đơn Online đã thanh toán trước khi trả phòng chỉ thu dịch vụ phát sinh; đơn Offline tự ghi nợ hoa hồng + VAT vào sổ công nợ sàn. |
| **BR-38** | Ví Điện tử Host | Mỗi Host có mã ví điện tử duy nhất (`SSW-H...`), nhận chi trả từ sàn và tự do rút về tài khoản ngân hàng liên kết không cần sàn duyệt. |
| **BR-39** | Auto-Job 18:00 & Ăn chia No-Show | Auto-Job `18:00` hàng ngày trả `100%` sau VAT & hoa hồng cho đơn Check-in; đơn **No-Show / Hủy phòng không trừ hoa hồng (`0%`)**, chỉ trừ VAT rồi chia Host `40%` / Sàn `60%`. |
| **BR-40** | Công nợ Cuối tháng | Auto-Job cuối tháng tự trừ Ví Host cho công nợ tiền mặt; nếu thiếu gửi cảnh báo 2 ngày và tự khóa tài khoản Host nếu quá hạn. |
| **BR-41** | Ma trận Phí & Thuế | Quản lý tập trung nguồn thu/chi phí/thuế ON-OFF (`finance_fee_tax_configs`), đồng bộ 2 chiều với Cấu hình sàn (`Protected` Hoa hồng & VAT) và Trung tâm Cấu hình Hub-and-Spoke (`/admin/settings`). |
| **BR-42** | Gói Thuê bao SaaS | Gói `FREE` (20 phòng / 5 nhân sự), `BASIC` (50 phòng / 10 nhân sự), `STANDARD`, `PRO` kèm modal cảnh báo giữa màn hình khi vượt hạn mức và Auto-Renew tự trừ Ví hàng tháng. |
| **BR-43** | Sao kê & Biên lai | Sao kê Ngân hàng Sàn (`SSW-PLATFORM-1010`) & Ví Host có `Số dư trước → Sau`, lọc ngày/tháng server-side và Biên lai giao dịch điện tử đen trắng tối giản chuẩn in ấn. |


---
