# PHẦN 7: ĐẶC TẢ USE CASE CHI TIẾT & SƠ ĐỒ HOẠT ĐỘNG THỰC TẾ HỆ THỐNG SMARTSTAY

**Phiên bản:** 4.0 (Phản ánh chính xác 100% luồng chạy thực tế trên hệ thống ngày 31/12/2026)  
**Phạm vi:** Tổng hợp đầy đủ **Tác nhân (Actors)**, **38 Use Case chi tiết** (`UC-U01..09`, `UC-A01..12`, `UC-AD01..12`, `UC-SYS01..05`), **Sơ đồ Use Case**, **Sơ đồ Tuần tự (Sequence Diagram)**, **Sơ đồ Dòng tiền (Money Flow)** và **Máy trạng thái (State Machine)** theo đúng mã nguồn & API đang vận hành.

---

## 7.1. Tổng quan Tác nhân (Actors) & Bản đồ Use Case Toàn Hệ thống

### 7.1.1. Danh sách 6 Tác nhân Hệ thống
| STT | Tác nhân (Actor) | Vai trò / Quyền truy cập | Cổng giao tiếp chính |
| :-: | :--- | :--- | :--- |
| 1 | **Khách vãng lai / Khách hàng (`USER`)** | Tìm kiếm, đặt phòng Online, tích điểm VIP, quản lý ví voucher, đánh giá, chat CSKH, đăng ký làm Host. | Storefront (`/`, `/search`, `/listings/:id`, `/profile`, `/support`) |
| 2 | **Chủ cơ sở lưu trú (`AGENT_ADMIN` / Host)** | Quản lý đa cơ sở, hạng phòng, phòng vật lý, giá/voucher, lễ tân, hợp đồng, Ví điện tử Host (`SSW-H...`), rút ngân hàng tự do, gói thuê bao SaaS, nhân sự & RBAC nội bộ. | Agent Portal (`/agent/**`, `/smart-stay-enterprise/agent/**`) |
| 3 | **Nhân viên cơ sở (`AGENT_STAFF`)** | Thao tác đúng các module & hành động được Host cấp trong Ma trận RBAC cơ sở (Lễ tân, Buồng phòng, Kế toán...). | Agent Portal (theo `parentAgentId` & `propertyId`) |
| 4 | **Quản trị Sàn (`ADMIN` — 7 vai trò RBAC)** | `SUPER_ADMIN`, `SYSTEM_ADMIN`, `CONTENT_ADMIN`, `FINANCE_ADMIN`, `BOOKING_ADMIN`, `REPORT_ADMIN`, `SUPPORT_ADMIN` với 2 cấp `VIEW` (chỉ xem) / `FULL` (toàn quyền). | Admin Portal (`/admin/**`, `/admin/finder`) |
| 5 | **Hệ thống Tự động (`job-service :8085`)** | Chạy các Auto-Job định kỳ có khóa phân tán `JobLock`: chi trả 18:00, ăn chia No-Show, thu nợ cuối tháng, gia hạn gói thuê bao, quét hết hạn phòng/boost/voucher, Safe-Mode RAM/CPU. | `job-service` → `payment-service` / `product-management-service` / `notification-service` |
| 6 | **Dịch vụ Cổng TT / AI / SSE** | VNPay, MoMo, ZaloPay, Stripe; Ollama / Google Gemini (`ai-service :8088`); thông báo thời gian thực SSE (`notification-service :8083`, `support-service :8089`). | API Gateway `:8080` & nội bộ giữa các microservice |

### 7.1.2. Sơ đồ Use Case Tổng thể Hệ thống SmartStay v4.0

```mermaid
flowchart LR
    U["Khách hàng (USER)"]
    H["Chủ cơ sở (HOST / AGENT)"]
    S["Nhân viên cơ sở (STAFF)"]
    A["Quản trị Sàn (7 ADMIN ROLES)"]
    J["Auto-Job Engine (job-service :8085)"]

    subgraph SG_USER["Phân hệ User Storefront"]
        UC_U1["UC-U01..U03: Khám phá, Tìm kiếm Infinite Scroll, Xem phòng & Blog tỉnh thành"]
        UC_U2["UC-U04..U05: Đặt phòng Online + VAT tự động & Thanh toán"]
        UC_U3["UC-U06..U09: User Hub 9 Tab, VIP/Voucher, Đánh giá, AI & CSKH Hoàn tiền"]
    end

    subgraph SG_AGENT["Phân hệ Agent Portal (PMS & Partner Finance)"]
        UC_A1["UC-A01..A04: Quản lý Hạng phòng, Phòng, Đăng bán & Đẩy Top OTA"]
        UC_A2["UC-A05..A08: Lễ tân Check-in/Out Online & Offline, Minibar, Buồng phòng, Hợp đồng"]
        UC_A3["UC-A09..A12: Ví điện tử SSW-H, Rút NH tự do, Gói SaaS Auto-Renew, Nhân sự RBAC"]
    end

    subgraph SG_ADMIN["Phân hệ Admin Portal (Platform Governance)"]
        UC_AD1["UC-AD01..AD04: Analytics & Truy cập, Tài khoản/Host, Duyệt đối tác, Đơn đặt phòng"]
        UC_AD2["UC-AD05..AD08: Tài chính Hub, Sao kê Sàn, Duyệt 2 cấp, Ăn chia No-Show, Ma trận Phí/Thuế"]
        UC_AD3["UC-AD09..AD12: Gói SaaS, Cấu hình Sàn 9 Box, Job & Fleet RAM, RBAC/CSKH/CMS/AI"]
    end

    subgraph SG_SYS["Luồng Tự động hóa Nền (Scheduled Auto-Jobs)"]
        UC_S1["UC-SYS01..SYS02: Auto-Job 18:00 trả Ví Host & Ăn chia No-Show sau VAT (0% HH)"]
        UC_S2["UC-SYS03..SYS05: Thu nợ cuối tháng & khóa 2 ngày, Auto-Renew SaaS, Safe-Mode RAM/CPU"]
    end

    U --> UC_U1
    U --> UC_U2
    U --> UC_U3

    H --> UC_A1
    H --> UC_A2
    H --> UC_A3
    S -.->|"Theo quyền RBAC Host cấp"| UC_A2

    A --> UC_AD1
    A --> UC_AD2
    A --> UC_AD3

    J --> UC_S1
    J --> UC_S2
    UC_S1 -.->|"Cộng Ví SSW-H & Sổ cái"| UC_A3
    UC_S1 -.->|"Ghi nhận doanh thu Sàn"| UC_AD2
    UC_S2 -.->|"Trừ Ví / Khóa Host nợ"| UC_AD2
```

---

## 7.2. Use Case Chi tiết Phân hệ User (Khách hàng / Storefront)

### 7.2.1. Danh mục Use Case (`UC-U01` → `UC-U09`)

| Mã UC | Tên Use Case | Tác nhân | API / Endpoint thực tế | Kết quả đầu ra (Postcondition) |
| :--- | :--- | :--- | :--- | :--- |
| **UC-U01** | Khám phá Trang chủ & Cẩm nang Tỉnh thành | Guest / User | `GET /stay-manager/home-feed`, `GET /cms/banners/public`, `GET /blogs` | Hiển thị Top 4 SmartTrend v2.0, SmartRank v3.0 (50/50 Sponsored/Organic), 5 vị trí CMS Banner, bài cẩm nang riêng từng tỉnh thành. |
| **UC-U02** | Tìm kiếm Phòng trống & Infinite Scroll 20 phòng/lượt | Guest / User | `GET /stay-manager/availability/search` | Cột bộ lọc giữ cố định (Sticky), lọc ngân sách & tiện nghi checkbox, tự động nạp thêm 20 phòng khi cuộn xuống; **bảo toàn nguyên vẹn danh sách & vị trí tìm kiếm** khi bấm xem phòng rồi quay lại (`SearchStateService`). |
| **UC-U03** | Xem Chi tiết Khách sạn / Hạng phòng & Đánh giá | Guest / User | `GET /stay-manager/listings/{id}`, `GET /availability/check` | Kiểm tra số phòng còn trống theo ngày (không lộ số phòng vật lý), xem đúng khách sạn/hạng phòng, xem ảnh/video 360° & đánh giá xác thực. |
| **UC-U04** | Đặt phòng Online & Tính VAT Minh bạch | User | `POST /stay-manager/bookings/by-room-type` | Kiểm tra cờ `vatIncluded` của hạng phòng: nếu Host đã tính VAT vào giá → báo **"Đã bao gồm VAT"**; nếu chưa → tự tính cộng thêm VAT (`vatTaxRate%`) vào hóa đơn. Áp dụng VIP/Voucher chống cộng dồn & trần giảm giá sàn. |
| **UC-U05** | Thanh toán Trực tuyến & Ghi nhận Quỹ Sàn | User | `POST /finance/payments`, `GET /finance/platform-settings` | Tạo giao dịch thanh toán Online (VNPay / MoMo / ZaloPay / Stripe), ghi có vào Tài khoản Quỹ Ngân hàng Sàn (`SSW-PLATFORM-1010`), gán 1 phòng vật lý trống và phát SSE tới User + Host. |
| **UC-U06** | Quản lý Chuyến đi, Hủy đơn & Gửi Đánh giá | User | `GET /stay-manager/bookings/my`, `POST /bookings/{id}/cancel`, `POST /reviews` | Xem lịch sử chuyến đi, tự hủy đơn (nếu hợp lệ), gửi đánh giá 1–5 sao sau khi `CHECKED_OUT`. |
| **UC-U07** | Tích điểm VIP, Fast-Track Pass & Ví Voucher | User | `GET /vip/**`, `POST /vip/pass-orders` | Tự động cộng điểm `1 điểm / 10.000đ` khi `CHECKED_OUT`, mua gói VIP kỳ hạn qua VietQR, quản lý mã ưu đãi tại Ví Voucher riêng. |
| **UC-U08** | Chat CSKH Realtime & Yêu cầu Hoàn tiền Online | User | `POST /support/tickets`, SSE `/support/stream` | Mở hội thoại Chat-First gắn mã đơn, gửi ảnh minh chứng, nhận phản hồi realtime (Typing indicator), nhận hoàn tiền 100% Online & chấm điểm CSAT 1–5 sao. |
| **UC-U09** | Đăng ký Trở thành Đối tác Host (Wizard 4 bước) & Hỏi AI | User | `POST /users/agent-upgrade-request`, `POST /ai/chat` | Gửi hồ sơ 4 bước kèm địa chỉ 3 cấp & giấy phép (`PENDING_AGENT` + bắn SSE cho Admin); hỏi AI tìm phòng & bấm thẻ điều hướng SPA. |

### 7.2.2. Đặc tả Luồng Chi tiết: `UC-U04 & UC-U05` — Đặt phòng Online, Tính VAT & Thanh toán

- **Điều kiện tiên quyết (Precondition):** Người dùng đã đăng nhập (`valid_flag = 1`), chọn khoảng ngày `[checkIn, checkOut)` có `availableRoomsCount >= 1`, chủ cơ sở không bị khóa (`valid_flag = 1`).
- **Luồng chính (Main Flow):**
  1. User chọn ngày nhận/trả phòng và số khách trên trang chi tiết hạng phòng (`/listings/:id`).
  2. Hệ thống tính tiền phòng cơ sở = `finalOnlinePrice × nightsCount`.
  3. Hệ thống kiểm tra trạng thái **VAT của hạng phòng**:
     - Nếu Host bật `Giá phòng đã bao gồm VAT` → Hiển thị nhãn *"Giá đã bao gồm thuế VAT"* (không cộng thêm VAT lên tổng khách trả).
     - Nếu Host tắt → Lấy mức VAT đang hiệu lực từ `payment-service` (mặc định `8%`) và cộng thêm `vatAmount` vào tổng hóa đơn khách thanh toán.
  4. Hệ thống tự động áp dụng chiết khấu VIP (nếu còn lượt/tháng) hoặc mã Voucher (áp dụng quy tắc chống cộng dồn & không vượt trần giảm giá sàn).
  5. User chọn cổng thanh toán đang bật (VNPay / MoMo / ZaloPay / Stripe) và thanh toán Online.
  6. Backend tự động gán ngẫu nhiên 1 phòng vật lý trống thuộc hạng phòng đó, lưu `Booking` (`paymentStatus = PAID`, `depositPaid = totalPaid`), ghi nhận tiền vào **Quỹ Ngân hàng Sàn (`SSW-PLATFORM-1010`)** và ghi bút toán kế toán kép.
  7. `notification-service` phát thông báo SSE tức thì cho cả User và Host.
- **Luồng ngoại lệ (Exception Flow):**
  - `E1`: Phòng vừa hết ngay trước lúc thanh toán → Báo lỗi phòng trống đã thay đổi, yêu cầu chọn ngày/hạng phòng khác.
  - `E2`: Mã Voucher hết hạn / không đủ điều kiện → Báo lý do cụ thể và giữ nguyên mức giảm VIP (nếu có).

```mermaid
sequenceDiagram
    actor User as Khách hàng (User)
    participant UI as Storefront UI (:4200)
    participant GW as API Gateway (:8080)
    participant PMS as product-management (:8082)
    participant PAY as payment-service (:8084)
    participant NTF as notification-service (:8083)

    User->>UI: Chọn hạng phòng, ngày, Voucher & bấm Đặt phòng
    UI->>GW: GET /stay-manager/availability/check
    GW->>PMS: Kiểm tra phòng trống & cờ VAT của hạng phòng
    PMS-->>UI: availableRoomsCount >= 1 + vatIncluded (true/false)
    UI->>User: Hiển thị hóa đơn (Đã gồm VAT hoặc +VAT%) + giảm VIP/Voucher
    User->>UI: Xác nhận thanh toán Online (VNPay/MoMo/Stripe)
    UI->>GW: POST /stay-manager/bookings/by-room-type
    GW->>PMS: Khóa & gán 1 phòng vật lý trống, tạo Booking
    PMS->>PAY: Ghi nhận thanh toán Online vào Quỹ Sàn (SSW-PLATFORM-1010) & Sổ cái kép
    PAY-->>PMS: Payment CAPTURED
    PMS->>NTF: Phát sự kiện BOOKING_CREATED
    NTF-->>User: Thông báo SSE xác nhận đặt phòng
    NTF-->>UI: Thông báo SSE gửi tới Host
```

---

## 7.3. Use Case Chi tiết Phân hệ Agent (Chủ sở hữu & Nhân viên)

### 7.3.1. Danh mục Use Case (`UC-A01` → `UC-A12`)

| Mã UC | Tên Use Case | Tác nhân | API / Endpoint thực tế | Kết quả đầu ra (Postcondition) |
| :--- | :--- | :--- | :--- | :--- |
| **UC-A01** | Quản lý Đa cơ sở, Hạng phòng & Phòng vật lý | Host / Staff | `/stay-manager/properties`, `/room-types`, `/rooms` | Tạo/sửa hạng phòng (kèm cờ VAT), sinh phòng hàng loạt, import Excel qua `job-service`. Nếu chạm hạn mức gói SaaS → hiện **Modal giữa màn hình** gợi ý nâng cấp gói. |
| **UC-A02** | Đăng bán OTA & Mua Gói Đẩy Top | Host | `/stay-manager/marketplace`, `POST /ota-boost` | Niêm yết hạng phòng, mua gói trả trước (`PKG_7D/15D/30D`) hoặc gói hoa hồng (`COMM_3/5/8`), tự ghi chi phí Marketing vào Sổ quỹ Host. |
| **UC-A03** | Giá động & Mã Voucher Khuyến mãi | Host | `/stay-manager/pricing-rules`, `/vouchers` | Thiết lập tăng/giảm giá theo mùa/cuối tuần và mã giảm giá riêng của khách sạn. |
| **UC-A04** | Đặt phòng Trực tiếp (Walk-in / Offline) | Host / Staff | `POST /stay-manager/bookings` | Lễ tân tạo đơn đặt trực tiếp tại quầy (chưa thanh toán Online), gán phòng vật lý & bàn giao nhận phòng. |
| **UC-A05** | Check-in & Check-out Phân biệt Online vs Offline | Host / Staff | `POST /bookings/{id}/check-in`, `POST /bookings/{id}/check-out` | **Online đã trả trước**: check-out chỉ thu thêm tiền dịch vụ/minibar phát sinh (`0đ` nếu không dùng thêm). **Offline**: thu đầy đủ tiền phòng + dịch vụ và **tự động ghi nợ Hoa hồng + VAT vào Công nợ sàn**. |
| **UC-A06** | Minibar/Dịch vụ, Buồng phòng & Bảo trì tách lịch sử | Host / Staff | `/service-orders`, `/housekeeping`, `/maintenance` | Gọi món tự cộng vào hóa đơn trả phòng; phiếu dọn/sửa hoàn tất chuyển sang Popup Lịch sử có lọc ngày & nhân viên + nút *Dọn lại*. |
| **UC-A07** | Tạo Hợp đồng Thuê dài hạn 3 bước & Ký điện tử | Host | `POST /stay-manager/leases` | Hoàn tất 3 bước (Thông tin → Xác nhận điều khoản → Ký điện tử), khóa phòng sang trạng thái thuê dài hạn. |
| **UC-A08** | Xem Trung tâm Tài chính Host (Hub Box Grid) & Sao kê Ví | Host | `GET /finance/host/{hostId}/dashboard?transferDateFrom=&transferDateTo=` | Xem mã Ví điện tử duy nhất (`SSW-H...`), số dư khả dụng, bảng sao kê chuyển/nhận tiền có `Số dư trước → Sau`, lọc ngày/tháng server-side & mở **Biên lai điện tử đen trắng chuẩn in ấn**. |
| **UC-A09** | Liên kết Tài khoản Ngân hàng & Hồ sơ Thuế Pháp nhân | Host | `PUT /finance/host/{hostId}/tax-profile` | Chọn trực tiếp ngân hàng từ danh mục ngân hàng, nhập số tài khoản/chủ tài khoản, cập nhật loại pháp nhân (`COMPANY / HOUSEHOLD / INDIVIDUAL`) & MST. |
| **UC-A10** | Rút tiền từ Ví Điện tử Host → Ngân hàng Tự do | Host | `POST /finance/host/{hostId}/payout-request` | Host tự rút tiền khả dụng từ Ví `SSW-H...` về ngân hàng đã liên kết **ngay lập tức không cần sàn duyệt**; tự trừ Ví Host, trừ Quỹ Ngân hàng Sàn, ghi bút toán kế toán kép & xuất biên lai. |
| **UC-A11** | Quản lý Gói Thuê bao Khách sạn & Bật Auto-Renew | Host | `GET /finance/host/{hostId}/subscription`, `POST /subscriptions/{id}/action` | Xem hạn mức phòng/nhân sự hiện tại (`FREE/BASIC/STANDARD/PRO`), nâng cấp gói, bật/tắt **Tự động gia hạn hàng tháng** trừ trực tiếp từ Ví Host. |
| **UC-A12** | Quản lý Nhân sự & Ma trận RBAC Nội bộ | Host | `/users/staff`, `/rbac/agent-roles` | Thêm nhân viên (có kiểm tra hạn mức gói SaaS + hiện modal nâng cấp nếu vượt), cấp quyền 14 module, khóa/xóa mềm nhân viên (`valid_flag = 3/2`). |

### 7.3.2. Sơ đồ Hoạt động: `UC-A05` — Check-out Đơn Online vs Đơn Offline

```mermaid
flowchart TD
    START(["Lễ tân bấm Trả phòng (Check-out)"]) --> CHK{"Đơn đặt Online đã thanh toán trước?"}
    CHK -->|"Có (Online Paid)"| SVC_ON{"Có sử dụng Minibar / Dịch vụ phát sinh?"}
    SVC_ON -->|"Không"| ZERO["Tổng cần thu tại quầy = 0đ\nHoàn tất Check-out ngay"]
    SVC_ON -->|"Có"| PAY_SVC["Chỉ thu đúng tổng tiền dịch vụ phát sinh\nHoàn tất Check-out"]
    ZERO --> POST_CO["Phòng -> CLEANING + Sinh phiếu dọn phòng\nCộng điểm VIP cho User + Mở đánh giá"]
    PAY_SVC --> POST_CO

    CHK -->|"Không (Offline / Trả tại quầy)"| CALC_OFF["Tính đủ Tiền phòng + Dịch vụ phát sinh - Cọc\nThu tiền tại quầy & Hoàn tất Check-out"]
    CALC_OFF --> DEBT["Tự động ghi nợ Hoa hồng + Thuế VAT\nvào Công nợ Tiền mặt Host (payment-service)"]
    DEBT --> POST_CO
```

### 7.3.3. Sơ đồ Tuần tự: `UC-A10` — Host Tự rút Ví Điện tử → Tài khoản Ngân hàng (Tức thì)

```mermaid
sequenceDiagram
    actor Host as Chủ cơ sở (Host)
    participant UI as Agent Portal (:4200)
    participant PAY as payment-service (:8084)
    participant DB as PostgreSQL (postgres)

    Host->>UI: Mở Ví điện tử -> Rút về Ngân hàng -> Nhập số tiền
    UI->>PAY: POST /api/v1/finance/host/{hostId}/payout-request
    PAY->>DB: Kiểm tra số dư Ví khả dụng (available_payout_balance >= amount) & TK NH đã liên kết
    alt Số dư hợp lệ
        PAY->>DB: Trừ available_payout_balance của Host
        PAY->>DB: Tạo Settlement (PLATFORM_PAYOUT, status = SETTLED tức thì)
        PAY->>DB: Ghi FinancialLedger + AccountingJournal kép (Nợ 2040 Ví Host / Có 1010 Ngân hàng Sàn)
        PAY-->>UI: Trả về kết quả SETTLED + Biên lai giao dịch điện tử
        UI-->>Host: Cập nhật số dư Ví mới & hiển thị Biên lai tối giản có thể in
    else Số dư không đủ
        PAY-->>UI: HTTP 400 - Số dư Ví điện tử không đủ
    end
```

---

## 7.4. Use Case Chi tiết Phân hệ Admin (Quản trị Sàn)

### 7.4.1. Danh mục Use Case (`UC-AD01` → `UC-AD12`)

| Mã UC | Tên Use Case | Vai trò Admin | API / Endpoint thực tế | Kết quả đầu ra (Postcondition) |
| :--- | :--- | :--- | :--- | :--- |
| **UC-AD01** | Xem Dashboard Thống kê, Đăng ký mới hàng ngày & Lượt truy cập | Super / Report | `GET /users/admin/analytics`, `GET /stay-manager/admin/analytics` | Hiển thị GMV, hoa hồng, biểu đồ người dùng đăng ký mới theo ngày, tổng lượt truy cập, đơn đặt phòng & Top địa điểm. |
| **UC-AD02** | Quản lý Tài khoản, Host, Duyệt Đối tác & Khóa Dây chuyền | Super / System | `/users/admin/**`, `/admin/hosts` | Khóa Host (`valid_flag = 3`) lập tức chặn đăng nhập nhân viên con & ẩn toàn bộ phòng của Host trên sàn; duyệt/từ chối hồ sơ đối tác 4 bước kèm SSE. |
| **UC-AD03** | Quản lý Đơn Đặt Phòng & Lọc khoảng ngày/tháng Server-Side | Super / Booking | `GET /stay-manager/bookings?dateFrom=&dateTo=` | Lọc đơn trực tiếp dưới backend theo ngày/tháng, sắp xếp giảm dần mới nhất trước. |
| **UC-AD04** | Xem Sao kê Quỹ Ngân hàng Sàn (`SSW-PLATFORM-1010`) & Biên lai | Super / Finance | `GET /finance/admin/bank-statement?dateFrom=&dateTo=&direction=&category=` | Hiển thị số dư thực tế Quỹ Ngân hàng Sàn, cơ cấu 3 nhóm quỹ (Doanh thu sàn / Giữ hộ Host / Dự phòng VAT), sao kê `Số dư trước → Sau` (tính trước khi lọc ngày) & Biên lai điện tử đen trắng chuẩn in ấn. |
| **UC-AD05** | Tạo Phiếu Quyết toán Hàng loạt (Multi-Host Picker) & Duyệt 2 cấp | Super / Finance | `POST /finance/settlements`, `PUT /settlements/{id}/approve`, `PUT /settlements/{id}/senior-approve` | Mở hộp chọn nhiều Host bằng checkbox (tìm kiếm, lọc *Có số dư Ví / Đang nợ sàn*), tạo **1 phiếu riêng cho từng Host**. Phiếu chi quỹ sàn `>= ngưỡng` tự chuyển `AWAITING_SENIOR_APPROVAL` chờ Bộ phận Cấp cao ký duyệt. |
| **UC-AD06** | Quản lý & Chốt Ăn chia No-Show / Hủy phòng (Sau VAT, 0% HH) | Super / Finance | `GET /finance/admin/noshow-splits`, `POST /noshow-splits/{bookingId}/settle`, `POST /payouts/run-checkin-job` | Cấu hình giờ chạy (`18:00`) và tỷ lệ chia Host/Sàn (`40% / 60%`), xem chi tiết từng đơn Online (trừ VAT, **miễn hoa hồng 0đ**), chốt chia từng đơn hoặc kích hoạt chạy Job ngay. |
| **UC-AD07** | Giám sát Ví Điện tử từng Host & Công nợ Tiền mặt | Super / Finance | `GET /finance/host-balances`, `GET /finance/host/{hostId}/dashboard`, `POST /debt-collection/run-monthly` | Click vào từng dòng Ví Host mở trang lịch sử chuyển/nhận tiền chi tiết của Host đó; chi trả trực tiếp vào Ví; chạy thu nợ cuối tháng (trừ Ví hoặc cảnh báo khóa 2 ngày). |
| **UC-AD08** | Cấu hình Ma trận Nguồn thu, Chi phí, Thuế ON/OFF & Hoa hồng | Super / Finance | `/finance/fee-tax-configs`, `PUT /fee-tax-configs/{id}/toggle-tax`, `/commission-rules`, `/tax-rules` | Bật/tắt thuế (`0%–X%`), thêm/sửa nguồn thu & chi phí sàn, đồng bộ 2 chiều sang `platform_system_settings` (Protected) + mô phỏng tính phí trực tiếp. |
| **UC-AD09** | Quản lý Gói Thuê bao Khách sạn & Kế toán Kép / Đối soát 3 chiều | Super / Finance | `/finance/admin/subscriptions/**`, `/admin/accounting/**`, `/reconciliations` | Sửa/thêm gói SaaS (`FREE / BASIC / STANDARD / PRO`), đồng bộ Host, chạy Auto-Renew thủ công, xem Sổ cái kép / Bảng cân đối thử / P&L / Đảo bút toán & Đối soát 3 chiều. |
| **UC-AD10** | Quản trị Trung tâm Cấu hình Sàn & Phí Nền tảng (Hub 9 Box) | Super / System | `/admin/settings` → `/finance/platform-settings/**` + embedded AI & Job | Quản lý tập trung toàn bộ 9 nhóm cấu hình tại 1 Hub (Chi trả/No-Show/Duyệt 2 cấp, Cổng TT, Hoàn hủy/CSKH, Lịch sử phiên bản DB, Ma trận Phí/Thuế, Hoa hồng/Thuế Pháp nhân, Gói SaaS, AI Engine, Job Service). |
| **UC-AD11** | Điều hành Job Service & Điều tiết RAM/CPU Cụm (Hub 5 Box) | Super / System | `/admin/jobs` → `job-service :8085` | Quản lý 8 Microservices (Min/Max Heap, Metaspace, Auto-Tune, Đồng bộ file cấu hình, Start/Stop/Restart), bật/tắt & chạy ngay từng Auto-Job, xem biểu đồ Realtime & Safe-Mode, Lịch sử Job & Audit Log. |
| **UC-AD12** | Quản trị CSKH Hoàn tiền, CMS Banner, Blog, VIP, RBAC & Audit Log | Theo 7 Roles | `/support/**`, `/cms/**`, `/blogs/**`, `/vip/**`, `/rbac/**`, `/audit-logs` | Xử lý chat CSKH + duyệt hoàn tiền Online, quản lý CMS 5 vị trí, Blog có phân trang, VIP động, Ma trận RBAC `VIEW/FULL` đồng bộ cache Gateway. |

### 7.4.2. Sơ đồ Tuần tự: `UC-AD05` — Tạo Phiếu Quyết toán Hàng loạt & Phê duyệt 2 cấp

```mermaid
sequenceDiagram
    actor Acc as Finance Admin (Cấp 1)
    actor CFO as Super Admin / CFO (Cấp cao)
    participant UI as Admin Finance (:4200)
    participant PAY as payment-service (:8084)
    participant DB as PostgreSQL

    Acc->>UI: Bấm "Tạo phiếu quyết toán mới" -> Mở Hộp chọn nhiều Host (Checkbox)
    Acc->>UI: Tick chọn N Host + Nhập giá trị & ghi chú -> Xác nhận
    loop Với mỗi Host được chọn
        UI->>PAY: POST /api/v1/finance/settlements
        PAY->>DB: Kiểm tra loại phiếu & seniorApprovalThreshold (VD: 5,000,000đ)
        alt Phiếu chi quỹ sàn >= Ngưỡng Cấp cao
            PAY->>DB: Lưu Settlement (status = AWAITING_SENIOR_APPROVAL)
        else Dưới ngưỡng
            PAY->>DB: Lưu Settlement (status = PENDING)
        end
    end
    PAY-->>UI: Trả về N phiếu quyết toán độc lập (1 phiếu / 1 Host)

    CFO->>UI: Mở danh sách phiếu chờ Cấp cao -> Bấm "Cấp cao ký duyệt"
    UI->>PAY: PUT /api/v1/finance/settlements/{id}/senior-approve
    PAY->>DB: Cập nhật status = SETTLED + Ghi sổ cái kép (AccountingJournal) + Cộng Ví Host
    PAY-->>UI: Hoàn tất giải ngân & cập nhật Sao kê Ngân hàng Sàn
```

---

## 7.5. Use Case Tự động hóa Nền (`UC-SYS01` → `UC-SYS05`) & Máy Trạng thái

### 7.5.1. Danh mục Use Case Hệ thống Tự động (`job-service :8085`)

| Mã UC | Tên Use Case Tự động | Lịch chạy / Kích hoạt | Luồng xử lý thực tế |
| :--- | :--- | :--- | :--- |
| **UC-SYS01** | Auto-Job Chi trả Tiền phòng Check-in vào Ví Host | Mỗi 5 phút (từ `hostPayoutTime`, mặc định `18:00`) | `job-service` gọi `POST /finance/admin/payouts/run-checkin-job` → quét đơn Online trạng thái `CHECKED_IN / CHECKED_OUT` chưa trả (`host_payout_status = PENDING`) → tính `collectedOnline - VAT - Commission` → cộng `100%` vào Ví Host `SSW-H...` & ghi sổ cái kép. |
| **UC-SYS02** | Auto-Job Chốt No-Show & Ăn chia Host ↔ Sàn (Sau VAT, 0% HH) | Mỗi 5 phút (từ `hostPayoutTime`, mặc định `18:00`) | Quét đơn Online quá ngày check-in chưa nhận phòng (`CONFIRMED` → tự chuyển `NO_SHOW`) hoặc `CANCELLED` → **không trừ hoa hồng (`0%`)**, trừ `VAT = collectedOnline × vatRate / 100` → chia Host `noShowCancelHostPayoutPercent%` (mặc định `40%`) cộng Ví Host & Sàn giữ `60%` ghi `NOSHOW_PLATFORM_SHARE`. |
| **UC-SYS03** | Auto-Job Thu công nợ Tiền mặt Cuối tháng & Khóa 2 ngày | Cuối tháng / Chạy định kỳ | Quét Host có công nợ tiền mặt chưa trả → nếu Ví Host đủ tiền thì tự động trừ Ví tất toán công nợ; nếu thiếu thì gửi thông báo cảnh báo 2 ngày (`WARNING_2D`) → quá hạn 2 ngày tự động khóa tài khoản Host (`LOCKED`, `valid_flag = 3`). |
| **UC-SYS04** | Auto-Job Tự động Gia hạn Gói Thuê bao Khách sạn (Auto-Renew) | Định kỳ hàng ngày | Quét các `hotel_subscriptions` đến hạn có `autoRenew = true` → nếu Ví Host đủ tiền sẽ tự trừ Ví + phát hành hóa đơn VAT (theo cấu hình `SUBSCRIPTION` trong `finance_fee_tax_configs`) & gia hạn thêm 1 tháng; nếu thiếu gửi thông báo nạp tiền. |
| **UC-SYS05** | Giám sát Tài nguyên Cụm & Auto Safe-Mode | Mỗi 5 giây (giãn 30s khi offline) | Lấy thông số RAM/CPU 8 microservices; nếu Job Engine vượt ngưỡng `% RAM` hoặc `% CPU` liên tiếp `safeModeTriggerStrikes` lần → tự ngắt sang `SAFE_MODE` để bảo vệ máy chủ & ghi `ResourceAuditLog`. |

### 7.5.2. Sơ đồ Tuần tự: `UC-SYS01 & UC-SYS02` — Auto-Job 18:00 & Công thức Ăn chia No-Show Thực tế

```mermaid
sequenceDiagram
    participant JOB as job-service (:8085)
    participant PAY as payment-service (:8084)
    participant DB as PostgreSQL
    participant NTF as notification-service (:8083)

    JOB->>PAY: POST /api/v1/finance/admin/payouts/run-checkin-job (X-Internal-Secret)
    PAY->>DB: Đọc platform_system_settings (hostPayoutTime=18:00, vatRate=8%, commRate=5%, noShowHostPct=40%)
    PAY->>DB: Truy vấn đơn Online có host_payout_status = PENDING đến ngày check-in

    loop Từng đơn Booking đủ điều kiện
        alt Đơn CHECKED_IN / CHECKED_OUT (Khách đã nhận phòng)
            Note over PAY: Trừ VAT & Hoa hồng sàn (5%)\nHost nhận 100% tiền sau thuế & hoa hồng
            PAY->>DB: UPDATE bookings (PAID_CHECKIN) + Cộng Ví Host (SSW-H...) + Sổ cái kép
        else Đơn CANCELLED / NO_SHOW / Quá hạn chưa check-in
            Note over PAY: KHÔNG trừ hoa hồng (0%)\nVD: Thu 1,000đ - VAT 8% (80đ) = 920đ\nHost 40% = 368đ | Sàn 60% = 552đ
            PAY->>DB: UPDATE bookings (status=NO_SHOW, PAID_NOSHOW_CANCEL)
            PAY->>DB: Cộng 40% vào Ví Host (SSW-H...)
            PAY->>DB: Ghi 60% vào FinancialLedger (NOSHOW_PLATFORM_SHARE)
        end
    end

    PAY->>NTF: Thông báo SSE biến động Ví cho Host
    PAY-->>JOB: Báo cáo tổng số đơn đã xử lý, tổng trả Ví Host & tổng Sàn hưởng
```

### 7.5.3. Sơ đồ Dòng tiền Toàn Sàn (Platform Money Flow)

```mermaid
flowchart LR
    GUEST["Khách hàng\n(VNPay / MoMo / ZaloPay / Stripe)"] -->|"+100% Tiền đơn Online"| BANK["Quỹ Ngân hàng Sàn\nSSW-PLATFORM-1010"]

    BANK -->|"Dự phòng nộp Nhà nước"| VAT["Quỹ Thuế VAT\n(8% thu hộ)"]
    BANK -->|"Đơn Check-in: Hoa hồng 5%\nĐơn No-Show: 60% sau VAT (0% HH)\nGói SaaS / Đẩy Top / VIP"| OWN["Doanh thu Thuần Sàn\n(TK 4000..4090)"]
    BANK -->|"Auto-Job 18:00\nCheck-in: 100% sau VAT & HH\nNo-Show: 40% sau VAT (0% HH)"| WALLET["Ví Điện tử Host\nSSW-H... (TK 2040)"]

    WALLET -->|"Host tự rút tự do (tức thì)\nKhông cần sàn duyệt"| HOSTBANK["Tài khoản Ngân hàng\ncủa Host"]
    WALLET -->|"Cuối tháng tự trừ\n(Công nợ Offline / Auto-Renew SaaS)"| OWN
```

### 7.5.4. Máy Trạng thái Vòng đời Đơn Đặt phòng & Phiếu Quyết toán

```mermaid
stateDiagram-v2
    [*] --> PENDING : Khách tạo đơn
    PENDING --> CONFIRMED : Thanh toán Online thành công / Lễ tân xác nhận
    PENDING --> CANCELLED : Quá hạn thanh toán (Auto-Job) / Khách hủy
    CONFIRMED --> CHECKED_IN : Lễ tân bàn giao phòng (OCCUPIED)
    CONFIRMED --> CANCELLED : Khách hủy sau thanh toán
    CONFIRMED --> NO_SHOW : Quá ngày check-in chưa đến (Auto-Job 18:00)
    CHECKED_IN --> CHECKED_OUT : Trả phòng (Online chỉ thu DV phát sinh / Offline ghi nợ HH+VAT)
    CHECKED_OUT --> [*] : Phòng -> CLEANING + Cộng VIP + Mở Đánh giá
    NO_SHOW --> [*] : Ăn chia sau VAT (0% HH): Host 40% / Sàn 60%
    CANCELLED --> [*] : Hoàn tiền hoặc Ăn chia sau VAT (0% HH)
```

```mermaid
stateDiagram-v2
    [*] --> PENDING : Tạo phiếu quyết toán (< ngưỡng)
    [*] --> AWAITING_SENIOR_APPROVAL : Phiếu chi quỹ sàn >= ngưỡng Cấp cao
    [*] --> SETTLED : Host tự rút Ví -> Ngân hàng (Tức thì)
    PENDING --> ON_HOLD : Tạm giữ kiểm tra
    ON_HOLD --> PENDING : Gỡ tạm giữ
    PENDING --> SETTLED : Finance Admin duyệt chi
    PENDING --> REJECTED : Từ chối kèm lý do
    AWAITING_SENIOR_APPROVAL --> SETTLED : Cấp cao (CFO / Super Admin) ký duyệt
    AWAITING_SENIOR_APPROVAL --> REJECTED : Cấp cao từ chối
    SETTLED --> [*] : Đã ghi sổ cái kép & xuất Biên lai điện tử
```
