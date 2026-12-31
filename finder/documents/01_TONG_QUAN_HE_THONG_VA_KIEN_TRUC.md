# PHẦN 1: TỔNG QUAN HỆ THỐNG & KIẾN TRÚC KỸ THUẬT SMARTSTAY

**Phiên bản tài liệu:** 4.0 (Bản chuẩn cập nhật 31/12/2026)  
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
| 5 | **payment-service** | `8084` | PostgreSQL (`postgres`) | Thanh toán Online, Sổ cái kế toán kép (`AccountingJournal`, `JournalLine`), Sao kê Ngân hàng Sàn (`SSW-PLATFORM-1010`), Ví điện tử Host định danh (`SSW-H...`), Ma trận Nguồn thu/Chi phí/Thuế ON-OFF (`FeeTaxConfig`), Quy tắc Hoa hồng (`CommissionRule`), Quy tắc Thuế (`TaxRule`), Quyết toán 2 cấp (`Settlement`), Ăn chia No-Show sau VAT (0% HH), Công nợ tiền mặt & khóa 2 ngày, Gói thuê bao KS (`SubscriptionPlan`, `HotelSubscription`) + Auto-Renew, Đối soát 3 chiều, Cấu hình sàn có Versioning (`PlatformSystemSettings`). |
| 6 | **job-service** | `8085` | PostgreSQL (`postgres`) | Động cơ xử lý nền bất đồng bộ (Async Batch Job Engine), khóa phân tán (`JobLock`), lịch trình động (`ScheduledJobConfig`), các luồng Auto-Job vận hành & tài chính (Chi trả Ví Host 18:00 & Ăn chia No-Show, Thu nợ tiền mặt cuối tháng, Tự động gia hạn gói thuê bao, Import Excel, Checkout quá hạn, No-show, Unpaid, Boost/Voucher hết hạn) và **Fleet Resource Governor** giám sát/điều tiết RAM & CPU toàn cụm + Auto Safe-Mode. |
| 7 | **finder-service** | `8086` | File System (`finder/`) | Quản trị hệ thống tệp, thư mục tài liệu (`documents`), cấu hình (`configs`), sao lưu (`backups`), bản ghi tải lên (`uploads`) và trình xem log trực tuyến các microservice cho Super Admin / System Admin. |
| 8 | **location-service** | `8087` | PostgreSQL (`stay_locations`) | Danh mục địa giới hành chính Việt Nam 3 cấp (Tỉnh/Thành phố, Phường/Xã, Thôn/Ấp), tìm kiếm gợi ý nhanh và nhật ký đồng bộ (`LocationSyncLog`). |
| 9 | **ai-service** | `8088` | PostgreSQL (`stay_ai`) | Trợ lý AI **SmartStay Ask AI**: tư vấn tìm phòng theo ngôn ngữ tự nhiên, gợi ý phản hồi CSKH, **Smart Navigation Links** điều hướng SPA 16+ trang, hỗ trợ chuyển đổi nóng giữa **Ollama Local** và **Google Gemini Cloud** cùng cơ chế dự phòng NLU tốc độ cao. |
| 10 | **support-service** | `8089` | PostgreSQL (`stay_support`) | Dịch vụ **Chăm sóc Khách hàng & Khiếu nại Realtime** tách biệt: Ticket khiếu nại, Chat 2 chiều SSE + trạng thái đang nhập (Typing), đính kèm ảnh minh chứng, mẫu trả lời nhanh (Macros), chấm điểm CSAT 1–5 sao, quy trình xác minh & phê duyệt hoàn tiền 100% Online. |
| 11 | **stay-manager-ui** | `4200` | Angular 18+ Standalone | Giao diện hợp nhất cho cả 3 phân hệ (Storefront User, Agent Portal, Admin Portal, Admin Finder), áp dụng ngôn ngữ thiết kế **Calm Luxury (Slate/White + Indigo `#4f46e5`)**, đồng bộ Light/Dark Mode và đa ngôn ngữ (i18n). |

### 1.2.1. Sơ đồ Kiến trúc & Luồng Giao tiếp Thực tế Giữa các Microservices

```mermaid
flowchart LR
    CLIENT["Trình duyệt (User / Host / Admin)\nAngular UI (:4200)"] --> GW["API Gateway (:8080)\nJWT + RBAC Cache"]

    GW --> USR["user-management (:8081)\nAuth / RBAC / VIP / Analytics"]
    GW --> PMS["product-management (:8082)\nOTA / PMS / Bookings / Blog"]
    GW --> PAY["payment-service (:8084)\nTreasury / Wallet / Ledger / Tax"]
    GW --> JOB["job-service (:8085)\nAuto-Jobs & Fleet RAM Governor"]
    GW --> NTF["notification-service (:8083)\nSSE Realtime Push"]
    GW --> SUP["support-service (:8089)\nCSKH Chat SSE & Refund"]
    GW --> AI["ai-service (:8088)\nOllama / Gemini Ask AI"]
    GW --> LOC["location-service (:8087)\nĐịa giới 3 cấp VN"]
    GW --> FND["finder-service (:8086)\nLogs & Files"]

    JOB -->|"Auto-Job 18:00 / No-Show / Debt / SaaS"| PAY
    JOB -->|"Quét Booking / Boost / Voucher"| PMS
    PMS -->|"Ghi nhận thanh toán / Công nợ Offline"| PAY
    PAY -->|"Sự kiện biến động Ví & Quyết toán"| NTF
    PMS -->|"Sự kiện Booking & Đánh giá"| NTF
    USR -->|"Sync Cache RBAC"| GW
```

---

## 1.3. Tổng hợp Mô hình Dữ liệu (45+ Thực thể nghiệp vụ)

| Miền nghiệp vụ | Các thực thể (Database Entities) |
| :--- | :--- |
| **Định danh, Bảo mật & RBAC** | `User`, `AgentUpgradeRequest`, `PlatformRoleConfig`, `AgentRoleConfig`, `ApiEndpointPermission`, `PlatformAuditLog` |
| **Khách hàng thân thiết VIP** | `VipSystemConfig`, `VipPassOrder`, `VipPointTransaction` |
| **Lưu trú & Kinh doanh OTA** | `Property`, `RoomType`, `Room`, `Amenity`, `MarketplaceListing`, `OtaBoostOrder`, `PropertyReview`, `CmsBanner`, `BlogArticle`, `DynamicPriceRule`, `PromotionVoucher` |
| **Vận hành PMS & Lễ tân** | `Booking`, `Customer`, `Invoice`, `ServiceItem`, `ServiceOrder`, `HousekeepingTask`, `MaintenanceTicket`, `LeaseContract`, `LedgerTransaction`, `RoomAuditLog`, `PropertyAutomationConfig` |
| **Tài chính, Kế toán, Thuế & SaaS** | `Payment`, `RefundRecord`, `FinancialLedger`, `AccountingJournal`, `JournalLine`, `HostAccountBalance` (`walletCode`), `PartnerTaxProfile`, `FeeTaxConfig`, `CommissionRule`, `TaxRule`, `Settlement`, `ReconciliationRecord`, `SubscriptionPlan`, `HotelSubscription`, `SubscriptionInvoice`, `PlatformSystemSettings` |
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
