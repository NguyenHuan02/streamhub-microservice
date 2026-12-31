# PHẦN 8: BỘ SƠ ĐỒ KIẾN TRÚC & LUỒNG HOẠT ĐỘNG TRỰC QUAN — SMARTSTAY ENTERPRISE v4.0

**Phiên bản:** 4.0 (31/12/2026)  
**Mục đích:** Cung cấp **12 sơ đồ trực quan chuẩn chuyên nghiệp** (Kiến trúc 3 tầng, ER Database, Hành trình Khách hàng, Tính thuế VAT, Check-out Online/Offline, Dòng tiền 3 Quỹ Sàn, Auto-Job 18:00 & Ăn chia No-Show, Thu nợ 2 ngày, Quyết toán 2 cấp vs Tự rút Ví, Gói Thuê bao SaaS, Fleet RAM Safe-Mode và RBAC/CSKH SSE) giúp BA, Dev, QA và Ban quản trị nắm trọn cách hệ thống đang hoạt động chỉ qua một cái nhìn.

---

## Sơ đồ 1: Kiến trúc Tổng thể 3 Tầng (10 Microservices)

```mermaid
flowchart TB
    classDef client fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef gateway fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e,stroke-width:1.5px
    classDef svc fill:#f8fafc,stroke:#475569,color:#0f172a,stroke-width:1.2px
    classDef core fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px
    classDef infra fill:#fffbeb,stroke:#d97706,color:#78350f,stroke-width:1.2px

    subgraph T1["TẦNG 1: GIAO DIỆN NGƯỜI DÙNG (Angular Standalone :4200)"]
        UI_U["User Storefront & User Hub\n(/, /search, /listings, /profile, /support)"]:::client
        UI_A["Agent Portal & Partner Finance\n(14 Module PMS + Ví SSW-H)"]:::client
        UI_AD["Admin Portal Governance\n(Finance Hub · Settings Hub · Jobs Hub)"]:::client
    end

    subgraph T2["TẦNG 2: CỔNG VÀO & BẢO MẬT DUY NHẤT"]
        GW["API Gateway (:8080)\nJWT Auth · Dynamic RBAC Cache · Gateway Signature"]:::gateway
    end

    subgraph T3["TẦNG 3: 10 MICROSERVICES CHUYÊN BIỆT"]
        USR["user-management (:8081)\nAuth · RBAC · VIP · Analytics"]:::svc
        PMS["product-management (:8082)\nOTA · PMS · Bookings · Blog · CMS"]:::core
        PAY["payment-service (:8084)\nTreasury · Wallet · Ledger · Tax · SaaS"]:::core
        JOB["job-service (:8085)\nAuto-Jobs · JobLock · Fleet RAM"]:::core
        NTF["notification-service (:8083)\nSSE Push 3 chiều"]:::svc
        SUP["support-service (:8089)\nCSKH Chat SSE & Refund"]:::svc
        AI["ai-service (:8088)\nOllama / Gemini Ask AI"]:::svc
        LOC["location-service (:8087)\nĐịa giới 3 cấp VN"]:::svc
        FND["finder-service (:8086)\nQuản lý File & Log"]:::svc
    end

    subgraph T4["TẦNG 4: LƯU TRỮ & HẠ TẦNG"]
        PG[("PostgreSQL 15\npostgres · stay_users · ...")]:::infra
        RD[("Redis Cache & Locks")]:::infra
        FS[("File System\nfinder/uploads & logs")]:::infra
    end

    UI_U --> GW
    UI_A --> GW
    UI_AD --> GW

    GW --> USR
    GW --> PMS
    GW --> PAY
    GW --> JOB
    GW --> NTF
    GW --> SUP
    GW --> AI
    GW --> LOC
    GW --> FND

    JOB -->|"Chạy Auto-Job Tài chính"| PAY
    JOB -->|"Quét Booking / Boost / Voucher"| PMS
    PMS -->|"Thanh toán & Ghi nợ Offline"| PAY
    PAY -->|"Thông báo Ví & Quyết toán"| NTF
    USR -->|"Làm mới RBAC tức thì"| GW

    USR --> PG
    PMS --> PG
    PAY --> PG
    JOB --> PG
    SUP --> PG
    NTF --> PG
    LOC --> PG
    JOB --> RD
    FND --> FS
```

---

## Sơ đồ 2: Mô hình Thực thể Quan hệ Cốt lõi (ER Diagram)

```mermaid
erDiagram
    USERS ||--o{ PROPERTIES : "owns (hostId)"
    USERS ||--o| HOST_ACCOUNT_BALANCES : "has unique walletCode"
    USERS ||--o| PARTNER_TAX_PROFILES : "has tax & bank profile"
    USERS ||--o| HOTEL_SUBSCRIPTIONS : "subscribes SaaS plan"

    SUBSCRIPTION_PLANS ||--o{ HOTEL_SUBSCRIPTIONS : "defines limits"
    HOTEL_SUBSCRIPTIONS ||--o{ SUBSCRIPTION_INVOICES : "generates monthly"

    PROPERTIES ||--o{ ROOM_TYPES : "contains"
    ROOM_TYPES ||--o{ ROOMS : "has physical rooms"
    ROOM_TYPES ||--o{ MARKETPLACE_LISTINGS : "listed on OTA"
    ROOMS ||--o{ BOOKINGS : "assigned to"

    BOOKINGS ||--o{ PAYMENTS : "paid online"
    BOOKINGS ||--o{ FINANCIAL_LEDGER : "records entries"
    HOST_ACCOUNT_BALANCES ||--o{ SETTLEMENTS : "payout & withdrawal"
    SETTLEMENTS ||--o{ ACCOUNTING_JOURNALS : "double-entry"
    ACCOUNTING_JOURNALS ||--|{ JOURNAL_LINES : "debit = credit"

    FINANCE_FEE_TAX_CONFIGS ||--o| PLATFORM_SYSTEM_SETTINGS : "2-way core sync"
    COMMISSION_RULES ||--o| PLATFORM_SYSTEM_SETTINGS : "sync default rate"
    TAX_RULES ||--o| PLATFORM_SYSTEM_SETTINGS : "sync default VAT"
```

---

## Sơ đồ 3: Hành trình Khách hàng trên Storefront (User Journey)

```mermaid
flowchart LR
    classDef step fill:#f8fafc,stroke:#64748b,color:#0f172a,stroke-width:1.2px
    classDef key fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.6px
    classDef ok fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px

    S1["1. Trang chủ (/)\nSmartTrend Top 4\nSmartRank 50/50\nCMS Banner 5 vị trí"]:::step
    S2["2. Tìm kiếm (/search)\nBộ lọc Sticky cố định\nInfinite Scroll 20/lượt\nGiữ nguyên list khi quay lại"]:::key
    S3["3. Chi tiết phòng\nKiểm tra trống theo ngày\nHiển thị VAT rõ ràng\nXem đánh giá xác thực"]:::step
    S4["4. Thanh toán Online\nÁp dụng VIP / Voucher\nVNPay · MoMo · Stripe\nTiền vào Quỹ Sàn 1010"]:::key
    S5["5. Lưu trú & Trả phòng\nNhận phòng (CHECKED_IN)\nTrả phòng (CHECKED_OUT)\nChỉ trả thêm DV phát sinh"]:::step
    S6["6. Sau lưu trú\nCộng điểm VIP (1đ/10k)\nMở quyền Đánh giá\nHỗ trợ CSKH SSE 24/7"]:::ok

    S1 --> S2 --> S3 --> S4 --> S5 --> S6
```

---

## Sơ đồ 4: Logic Tính Thuế VAT & Chiết khấu Khi Khách Đặt Phòng

```mermaid
flowchart TD
    classDef q fill:#fffbeb,stroke:#d97706,color:#78350f,stroke-width:1.5px
    classDef ok fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.4px
    classDef accent fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px

    A["Khách chọn Hạng phòng & Số đêm\nTính tiền phòng = Giá niêm yết x Số đêm"] --> B["Áp dụng VIP / Voucher\n(Chống cộng dồn & <= Trần giảm giá sàn)"]
    B --> C{"Host đã bật cờ\n'Giá phòng đã bao gồm VAT'?"}:::q

    C -->|"BẬT (vatIncluded = true)"| D["Không cộng thêm VAT lên tổng khách trả\nHiển thị nhãn: 'Đã bao gồm thuế VAT'"]:::ok
    C -->|"TẮT (vatIncluded = false)"| E["Tính cộng thêm VAT theo cấu hình sàn (8%)\nTổng thanh toán = Sau giảm giá + VAT"]:::accent

    D --> F["Khách thanh toán 100% Online\nThuế VAT ghi nhận vào Quỹ Dự phòng nộp Nhà nước\n(KHÔNG trừ VAT vào hoa hồng sàn)"]
    E --> F
```

---

## Sơ đồ 5: Phân nhánh Trả phòng (Check-out) — Đơn Online vs Đơn Offline

```mermaid
flowchart TD
    classDef q fill:#fffbeb,stroke:#d97706,color:#78350f,stroke-width:1.5px
    classDef ok fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px
    classDef warn fill:#fef2f2,stroke:#dc2626,color:#7f1d1d,stroke-width:1.4px

    START["Lễ tân thực hiện Check-out đơn lưu trú"] --> Q1{"Đơn đặt Online\nđã thanh toán trước?"}:::q

    Q1 -->|"CÓ (Online Prepaid)"| Q2{"Khách có gọi thêm\nMinibar / Dịch vụ?"}:::q
    Q2 -->|"Không"| ON0["Tiền cần thu thêm tại quầy = 0đ\nHoàn tất Check-out ngay"]:::ok
    Q2 -->|"Có"| ON1["Chỉ tính & thu tiền dịch vụ phát sinh\n(Không thu lại tiền phòng)"]:::ok

    Q1 -->|"KHÔNG (Offline / Walk-in)"| OFF1["Tính đủ Tiền phòng + Dịch vụ - Cọc\nThu tiền mặt / chuyển khoản tại quầy"]
    OFF1 --> OFF2["Tự động ghi nợ Hoa hồng + Thuế VAT\nvào mục Công nợ Tiền mặt Host (Sàn thu cuối tháng)"]:::warn

    ON0 --> END_FLOW["Phòng -> CLEANING · Tạo phiếu dọn phòng\nCộng điểm VIP · Mở quyền đánh giá"]
    ON1 --> END_FLOW
    OFF2 --> END_FLOW
```

---

## Sơ đồ 6: Kiến trúc Dòng tiền 3 Quỹ Ngân hàng Sàn & Ví Điện tử Host

```mermaid
flowchart LR
    classDef bank fill:#0f172a,stroke:#0f172a,color:#ffffff,stroke-width:1.5px
    classDef rev fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px
    classDef wal fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef tax fill:#fffbeb,stroke:#d97706,color:#78350f,stroke-width:1.5px

    GUEST["Khách hàng\n(VNPay / MoMo / ZaloPay / Stripe)"] -->|"+100% Tiền đặt phòng Online"| TREASURY["Quỹ Ngân hàng Sàn\nSSW-PLATFORM-1010 (TK 1010)"]:::bank

    TREASURY -->|"Quỹ 1: Thu hộ nộp Nhà nước"| B_VAT["Dự phòng Thuế VAT\n(8% hóa đơn)"]:::tax
    TREASURY -->|"Quỹ 2: Nguồn thu thuộc Sàn"| B_OWN["Doanh thu Thuần Sàn\n- Hoa hồng 5% (đơn Check-in)\n- 60% sau VAT (đơn No-Show, 0% HH)\n- Gói thuê bao SaaS / Đẩy Top / VIP"]:::rev
    TREASURY -->|"Quỹ 3: Auto-Job 18:00 trả về Ví"| B_WAL["Ví Điện tử Host\nSSW-H... (TK 2040)\n- Check-in: 100% sau VAT & HH\n- No-Show: 40% sau VAT (0% HH)"]:::wal

    B_WAL -->|"Host tự rút tự do (Tức thì)\nKhông cần sàn duyệt"| HBANK["Tài khoản Ngân hàng\ncủa Host"]
    B_WAL -->|"Auto-Job cuối tháng tự trừ\n(Công nợ Offline / Auto-Renew SaaS)"| B_OWN
```

---

## Sơ đồ 7: Auto-Job 18:00 Chi trả Ví Host & Ăn chia No-Show (Sau VAT, Miễn Hoa hồng)

```mermaid
sequenceDiagram
    participant JOB as job-service (:8085)
    participant PAY as payment-service (:8084)
    participant DB as PostgreSQL
    participant HOST as Ví Host (SSW-H...)

    Note over JOB: Chạy định kỳ mỗi 5 phút từ giờ cấu hình (mặc định 18:00)
    JOB->>PAY: POST /api/v1/finance/admin/payouts/run-checkin-job
    PAY->>DB: Đọc PlatformSystemSettings (VAT 8% · HH 5% · Host No-Show 40%)
    PAY->>DB: Quét các đơn Online đến ngày check-in chưa chi trả (PENDING)

    rect rgb(236, 253, 245)
        Note over PAY,HOST: Nhánh A — Khách đã nhận phòng (CHECKED_IN / CHECKED_OUT)
        PAY->>PAY: Trừ VAT (8%) và Hoa hồng sàn (5%)
        PAY->>HOST: Cộng 100% tiền thực nhận vào Ví điện tử Host
        PAY->>DB: Cập nhật PAID_CHECKIN + Ghi Sổ cái kép
    end

    rect rgb(238, 242, 255)
        Note over PAY,HOST: Nhánh B — Khách No-Show / Hủy phòng (KHÔNG TRỪ HOA HỒNG = 0%)
        PAY->>PAY: Ví dụ thu 1,000đ -> Trừ VAT 8% (80đ) = 920đ sau thuế (HH = 0đ)
        PAY->>HOST: Cộng 40% sau thuế (= 368đ) vào Ví điện tử Host
        PAY->>DB: Ghi 60% sau thuế (= 552đ) vào Doanh thu Sàn (NOSHOW_PLATFORM_SHARE)
        PAY->>DB: Tự chuyển trạng thái đơn -> NO_SHOW & PAID_NOSHOW_CANCEL
    end

    PAY-->>JOB: Trả báo cáo tổng đơn đã xử lý, tổng trả Ví & tổng Sàn hưởng
```

---

## Sơ đồ 8: Auto-Job Thu Công nợ Tiền mặt Cuối tháng & Cơ chế Khóa Host 2 Ngày

```mermaid
flowchart TD
    classDef job fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef q fill:#fffbeb,stroke:#d97706,color:#78350f,stroke-width:1.5px
    classDef ok fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px
    classDef danger fill:#fef2f2,stroke:#dc2626,color:#7f1d1d,stroke-width:1.5px

    S["Cuối tháng: Auto-Job quét toàn bộ Host có công nợ Offline (HH + VAT)"]:::job --> C1{"Số dư Ví Host (SSW-H...)\n>= Tổng nợ sàn?"}:::q

    C1 -->|"ĐỦ TIỀN"| OK1["Tự động trừ thẳng từ Ví điện tử Host\nĐánh dấu công nợ SETTLED + Ghi sổ cái kép"]:::ok
    C1 -->|"KHÔNG ĐỦ TIỀN"| W1["Gửi Thông báo SSE cảnh báo thanh toán\nĐặt debt_lock_status = WARNING_2D (hạn 48 giờ)"]

    W1 --> C2{"Sau 2 ngày Host đã thanh toán\nhoặc nạp đủ tiền chưa?"}:::q
    C2 -->|"Đã thanh toán"| OK2["Xóa cảnh báo -> Trạng thái CLEAR"]:::ok
    C2 -->|"Vẫn chưa thanh toán"| LOCK["Tự động KHÓA tài khoản Host (valid_flag = 3)\n1. Chặn đăng nhập toàn bộ nhân viên con\n2. Ẩn toàn bộ phòng của Host khỏi sàn OTA"]:::danger
```

---

## Sơ đồ 9: So sánh 2 Luồng Giải ngân — Host Tự rút Ví vs Phiếu Quyết toán 2 Cấp

```mermaid
flowchart LR
    classDef instant fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px
    classDef tier2 fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef done fill:#0f172a,stroke:#0f172a,color:#ffffff,stroke-width:1.5px

    subgraph P1["LUỒNG 1: HOST TỰ RÚT VÍ -> NGÂN HÀNG (Tự do tức thì)"]
        H1["Host chọn số tiền rút\ntừ Ví SSW-H..."] --> H2["Kiểm tra số dư Ví &\nTK Ngân hàng đã liên kết"]
        H2 --> H3["Giải ngân TỨC THÌ (SETTLED)\nKhông cần Admin duyệt"]:::instant
    end

    subgraph P2["LUỒNG 2: ADMIN TẠO PHIẾU QUYẾT TOÁN CHI QUỸ SÀN (Duyệt 2 cấp)"]
        A1["Admin mở Hộp chọn nhiều Host\n(Checkbox -> 1 phiếu / 1 Host)"] --> A2{"Giá trị phiếu\n>= Ngưỡng Cấp cao?"}
        A2 -->|"Dưới ngưỡng"| A3["Finance Admin (Cấp 1)\nduyệt chi ngay"]
        A2 -->|"Từ ngưỡng trở lên"| A4["Chờ Cấp cao (CFO / Super Admin)\nký duyệt (AWAITING_SENIOR_APPROVAL)"]:::tier2
    end

    H3 --> FIN["Ghi Sổ cái kép · Cập nhật Sao kê Sàn & Ví Host\nXuất Biên lai giao dịch điện tử đen trắng chuẩn in ấn"]:::done
    A3 --> FIN
    A4 --> FIN
```

---

## Sơ đồ 10: Vòng đời Gói Thuê bao Khách sạn (SaaS) & Tự động Gia hạn (Auto-Renew)

```mermaid
flowchart TD
    classDef plan fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef modal fill:#fffbeb,stroke:#d97706,color:#78350f,stroke-width:1.5px
    classDef ok fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px

    P["Các gói SaaS chuẩn:\nFREE (20 phòng · 5 NV) | BASIC (50 · 10) | STANDARD | PRO"]:::plan
    P --> ACT["Host thao tác Tạo Phòng mới hoặc Thêm Nhân sự"]
    ACT --> CHK{"Đã đạt giới hạn\ngói hiện tại?"}
    CHK -->|"Chưa chạm trần"| ALLOW["Cho phép tạo mới bình thường"]:::ok
    CHK -->|"Vượt hạn mức"| MOD["Hiển thị Modal trung tâm màn hình\nThông báo hạn mức + Nút 'Xem & Nâng cấp gói ngay'"]:::modal

    MOD --> UP["Host nâng cấp lên gói trả phí theo tháng\n& tùy chọn bật công tắc 'Tự động gia hạn (Auto-Renew)'"]
    UP --> RENEW{"Đến kỳ gia hạn:\nAuto-Renew đang BẬT?"}
    RENEW -->|"BẬT & Ví đủ tiền"| AUTO_OK["Auto-Job tự trừ Ví Host + xuất hóa đơn VAT\nTự động gia hạn thêm 1 tháng"]:::ok
    RENEW -->|"TẮT hoặc Ví thiếu tiền"| MANUAL["Gửi thông báo nhắc Host tự gia hạn thủ công"]
```

---

## Sơ đồ 11: Điều tiết Tài nguyên Cụm (Job Service :8085) & Auto Safe-Mode

```mermaid
flowchart LR
    classDef ui fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.4px
    classDef safe fill:#fef2f2,stroke:#dc2626,color:#7f1d1d,stroke-width:1.5px
    classDef ok fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.4px

    ADM_UI["Admin Jobs Hub (/admin/jobs)\nProbe trạng thái mỗi 5s"]:::ui --> PING{"job-service :8085\nđang Online?"}

    PING -->|"Offline"| BACKOFF["Hiển thị Banner Mất kết nối\nTự giãn nhịp kiểm tra lên 30s\n(Tránh treo trang / spam API)"]
    PING -->|"Online"| MON["Giám sát live 8 Microservices\nRAM Heap · CPU · Auto-Jobs"]:::ok

    MON --> OVER{"Job Engine quá tải\nRAM/CPU liên tiếp >= N lần?"}
    OVER -->|"An toàn"| RUN["Duy trì chạy Auto-Jobs\nChỉnh -Xms/-Xmx & Auto-Tune"]:::ok
    OVER -->|"Quá tải liên tiếp"| SAFE["Kích hoạt AUTO SAFE-MODE\nTự tắt Job Engine -> 0% CPU nền\nGhi CRITICAL vào ResourceAuditLog"]:::safe
```

---

## Sơ đồ 12: Đồng bộ Phân quyền Động RBAC (`VIEW` / `FULL`) & CSKH Realtime SSE

```mermaid
sequenceDiagram
    actor SA as Super Admin
    participant USR as user-management (:8081)
    participant GW as API Gateway (:8080)
    participant UI as Admin / Agent UI

    Note over SA,UI: 1. Đồng bộ Ma trận Phân quyền RBAC tức thì
    SA->>USR: Lưu thay đổi quyền VIEW / FULL cho vai trò Admin hoặc Staff
    USR->>USR: Lưu JSON quyền vào PostgreSQL
    USR->>GW: Gửi sự kiện RbacCacheSyncPublisher làm mới cache
    GW-->>UI: Áp dụng ngay chế độ Read-Only (ẩn nút ghi) hoặc Full quyền (bền vững khi F5)

    Note over SA,UI: 2. CSKH Khiếu nại & Hoàn tiền Online 2 chiều (support-service :8089)
    actor User as Khách hàng
    participant SUP as support-service (:8089)
    User->>SUP: Nhắn khiếu nại gắn mã đơn + ảnh minh chứng + cờ Hoàn tiền
    SUP-->>UI: Đẩy SSE realtime + Typing indicator sang CSKH Admin
    SA->>SUP: Xác minh & bấm Phê duyệt hoàn tiền Online (Full / Partial)
    SUP-->>User: Cập nhật trạng thái hoàn tiền tức thì & mở đánh giá CSAT 1–5 sao
```
