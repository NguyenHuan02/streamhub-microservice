# SmartStay Enterprise — Microservices Backend

**Phiên bản:** 4.0 (31/12/2026)  
**Kiến trúc:** Java 17 · Spring Boot 3.2 (WebFlux / MVC) · PostgreSQL 15 · Redis · SSE Realtime · API Gateway RBAC

SmartStay Enterprise là nền tảng kết hợp **Sàn Đặt phòng OTA (Storefront)**, **Hệ thống Quản trị Lưu trú Đa cơ sở (PMS Enterprise — Agent Portal)** và **Cổng Điều hành Sàn Trung tâm (Admin Portal)**.

---

## 1. Kiến trúc 10 Microservices

| STT | Service | Port | Chức năng chính |
| :-: | :--- | :-: | :--- |
| 1 | `api-gateway` | `8080` | Cổng định tuyến duy nhất (`/api/v1/**`), xác thực JWT, kiểm soát phân quyền động RBAC (`api_endpoint_permissions`). |
| 2 | `user-management-service` | `8081` | Định danh, JWT/OAuth, `userCode` 10 số bất biến, Soft-Delete/Lock (`valid_flag = 1/2/3`), Ma trận RBAC 7 vai trò Admin & Agent, VIP Loyalty & Fast-Track Pass, thống kê đăng ký hàng ngày & lượt truy cập, `PlatformAuditLog`. |
| 3 | `product-management-service` | `8082` | Lõi OTA & PMS: Khách sạn, Hạng phòng, Phòng vật lý, Tin đăng bán & Đẩy Top OTA, `SmartRank v3.0 / SmartTrend v2.0 / SearchBoost`, Đặt phòng Online & Offline, lọc khoảng ngày/tháng server-side, CRM, Minibar, Buồng phòng/Bảo trì, Hợp đồng 3 bước, Giá động, Voucher, Đánh giá, CMS Banner 5 vị trí, Blog cẩm nang từng tỉnh thành. |
| 4 | `notification-service` | `8083` | Thông báo đa chiều User ↔ Agent ↔ Admin thời gian thực qua Server-Sent Events (SSE). |
| 5 | `payment-service` | `8084` | Kiến trúc Tài chính Sàn & Đối tác: Sổ cái kế toán kép (`accounting_journals`), Sao kê Ngân hàng Sàn (`SSW-PLATFORM-1010`) & Biên lai điện tử, Ví điện tử Host định danh (`SSW-H...`), Rút Ví → Ngân hàng tức thì, Phê duyệt giải ngân 2 cấp, Ăn chia No-Show / Hủy phòng (trên tiền sau thuế VAT, không trừ hoa hồng), Công nợ tiền mặt cuối tháng & khóa 2 ngày, Ma trận Nguồn thu / Chi phí / Thuế ON-OFF (`finance_fee_tax_configs`), Gói thuê bao Khách sạn (`FREE / BASIC / STANDARD / PRO`) + Auto-Renew, Đối soát 3 chiều, Cấu hình sàn có Versioning (`platform_system_settings`). |
| 6 | `job-service` | `8085` | Động cơ Auto-Job nền có khóa phân tán (`JobLock`), tự động quét & gọi `payment-service` (chi trả Ví Host 18:00, ăn chia No-Show, thu nợ cuối tháng, tự động gia hạn gói thuê bao, hết hạn Boost/Voucher/Booking), Fleet Resource Governor giám sát & điều tiết RAM/CPU toàn cụm + Auto Safe-Mode. |
| 7 | `finder-service` | `8086` | Quản lý cây thư mục hệ thống (`finder/`) và xem log trực tuyến cho Super Admin. |
| 8 | `location-service` | `8087` | Địa giới hành chính Việt Nam 3 cấp (Tỉnh/Thành, Phường/Xã, Thôn/Ấp) & nhật ký đồng bộ. |
| 9 | `ai-service` | `8088` | Trợ lý AI SmartStay Ask AI (Ollama Local / Google Gemini Cloud) + Smart Navigation. |
| 10 | `support-service` | `8089` | CSKH & Khiếu nại Realtime 2 chiều (SSE, Typing, Ảnh minh chứng, AI Suggest, Macros, CSAT, Hoàn tiền Online). |

---

## 2. Những điểm nổi bật ở Phiên bản 4.0

- **Kiến trúc Tài chính & Kế toán Kép chuẩn Ngân hàng (`payment-service`)**:
  - **Sao kê Ngân hàng Sàn (`SSW-PLATFORM-1010`)** & **Sao kê Ví điện tử Host (`SSW-H...`)**: đầy đủ số dư hiện tại, biến động `Số dư trước → Phát sinh → Số dư sau` (tính trước khi lọc ngày) và **Biên lai giao dịch điện tử** phong cách chứng từ giấy tối giản chuẩn in ấn.
  - **Ma trận Nguồn thu, Chi phí & Thuế ON/OFF (`finance_fee_tax_configs`)**: cấu hình bật/tắt thuế (`0%` – `X%`), hoa hồng/phí cố định cho 12+ danh mục nguồn thu & chi phí sàn, đồng bộ 2 chiều với `platform_system_settings`, `commission_rules`, `tax_rules` và công cụ mô phỏng trực tiếp.
  - **Chi trả Tự động 18:00 & Ăn chia No-Show / Hủy phòng**:
    - Đơn **Check-in (`CHECKED_IN / CHECKED_OUT`)**: trả 100% tiền sau thuế VAT & hoa hồng vào Ví Host lúc `18:00` hàng ngày.
    - Đơn **No-Show / Hủy phòng**: **không trừ hoa hồng sàn (`0%`)**, chỉ trừ thuế VAT trên số tiền thu từ khách (VD: thu `1,000đ`, VAT `8% = 80đ` → sau thuế `920đ` → Host nhận `40% = 368đ`, Sàn giữ `60% = 552đ`).
  - **Đặt phòng Online vs Offline & Thu nợ cuối tháng**: đơn Online đã thanh toán trước khi check-out chỉ thu dịch vụ phát sinh; đơn Offline tự ghi nợ hoa hồng + VAT vào sổ công nợ sàn, Auto-Job cuối tháng tự trừ Ví Host hoặc gửi cảnh báo 2 ngày trước khi khóa tài khoản.
  - **Rút Ví → Ngân hàng tự do cho Host** & **Duyệt 2 cấp (Cấp 1 + Cấp cao)** cho phiếu chi quỹ sàn từ ngưỡng cấu hình; hỗ trợ chọn nhiều Host tạo phiếu quyết toán hàng loạt (mỗi Host 1 phiếu riêng).
  - **Gói Thuê bao Khách sạn (`FREE / BASIC / STANDARD / PRO`)**: giới hạn phòng & nhân sự (Free: 20 phòng / 5 nhân sự; Basic: 50 phòng / 10 nhân sự...), đồng bộ Host và công tắc **Auto-Renew** tự động trừ Ví Host hàng tháng.
- **Lọc khoảng ngày/tháng Server-Side (`?dateFrom=&dateTo=`)** trên toàn bộ bảng Tài chính (Admin & Agent) và Quản lý Đơn đặt phòng, mặc định sắp xếp giảm dần theo mã/thời gian mới nhất.
- **Chuẩn hóa Database**: dọn dẹp dữ liệu rác/trùng lặp, loại bỏ các cột/bảng không dùng (`user_follows`, các cột thừa ở `commission_rules`, `tax_rules`, `dynamic_price_rules`), chạy `VACUUM ANALYZE`.

---

## 3. Tài liệu Đặc tả Chi tiết

Toàn bộ tài liệu phân tích nghiệp vụ v4.0 nằm trong thư mục [`finder/documents/`](finder/documents/):

- [`00_SMARTSTAY_TAI_LIEU_HE_THONG_DAY_DU.md`](finder/documents/00_SMARTSTAY_TAI_LIEU_HE_THONG_DAY_DU.md) — Tài liệu tổng hợp đầy đủ toàn hệ thống (v4.0)
- [`01_TONG_QUAN_HE_THONG_VA_KIEN_TRUC.md`](finder/documents/01_TONG_QUAN_HE_THONG_VA_KIEN_TRUC.md) — Tổng quan kiến trúc 10 Microservices & dữ liệu
- [`02_PHAN_HE_USER_STOREFRONT_VA_BUSINESS.md`](finder/documents/02_PHAN_HE_USER_STOREFRONT_VA_BUSINESS.md) — Nghiệp vụ User Storefront
- [`03_PHAN_HE_AGENT_PORTAL_VA_BUSINESS.md`](finder/documents/03_PHAN_HE_AGENT_PORTAL_VA_BUSINESS.md) — Nghiệp vụ Agent Portal (PMS & Partner Finance)
- [`04_PHAN_HE_ADMIN_PORTAL_VA_BUSINESS.md`](finder/documents/04_PHAN_HE_ADMIN_PORTAL_VA_BUSINESS.md) — Nghiệp vụ Admin Portal (18 Modules)
- [`05_LUONG_NGHIEP_VU_END_TO_END_VA_QUY_TAC_HE_THONG.md`](finder/documents/05_LUONG_NGHIEP_VU_END_TO_END_VA_QUY_TAC_HE_THONG.md) — Luồng End-to-End & 43 Quy tắc Nghiệp vụ (BR-01 → BR-43)
- [`06_HUONG_DAN_SU_DUNG_AGENT_PORTAL_CHI_TIET.md`](finder/documents/06_HUONG_DAN_SU_DUNG_AGENT_PORTAL_CHI_TIET.md) — Hướng dẫn sử dụng Agent Portal
- [`07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md`](finder/documents/07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md) — **38 Use Case chi tiết, Sơ đồ Use Case, Sequence Diagram, Dòng tiền & State Machine thực tế**
- [`08_SO_DO_KIEN_TRUC_VA_LUONG_HE_THONG_TRUC_QUAN.md`](finder/documents/08_SO_DO_KIEN_TRUC_VA_LUONG_HE_THONG_TRUC_QUAN.md) — **Bộ 12 Sơ đồ Kiến trúc 3 tầng, ER Database, Dòng tiền & Quy trình Trực quan chuyên nghiệp**

### Sơ đồ Use Case & Dòng tiền Hoạt động Thực tế

```mermaid
flowchart LR
    U["Khách hàng (USER)"] -->|"Đặt phòng Online + VAT"| PAY["Quỹ Ngân hàng Sàn\nSSW-PLATFORM-1010"]
    JOB["job-service (:8085)\nAuto-Job 18:00"] -->|"Check-in: 100% sau VAT & HH\nNo-Show: 40% sau VAT (0% HH)"| WALLET["Ví Điện tử Host\nSSW-H..."]
    PAY -->|"Dự phòng thuế"| VAT["Thuế VAT (8%)"]
    PAY -->|"Hoa hồng / 60% No-Show / SaaS"| REV["Doanh thu Sàn"]
    WALLET -->|"Host tự rút tự do (tức thì)"| BANK["Ngân hàng Host"]
    ADM["Admin (7 RBAC Roles)"] -->|"Finance Hub / Settings Hub / Jobs Hub"| PAY
```

---

## 4. Khởi chạy Nhanh (Local Development)

```bash
# Biên dịch toàn bộ dự án
mvn compile -DskipTests

# Khởi chạy từng microservice (ví dụ payment-service)
mvn -f payment-service/pom.xml spring-boot:run \
  -Dspring-boot.run.mainClass=com.streamhub.payment.PaymentServiceApplication
```
