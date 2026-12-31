# PHẦN 4: PHÂN HỆ ADMIN (QUẢN TRỊ SÀN SMARTSTAY) & CHI TIẾT NGHIỆP VỤ

**Phạm vi:** Toàn bộ Cổng Điều hành Sàn SmartStay (`/admin/**`, `/admin/finder`) gồm **Hệ thống Phân quyền RBAC 7 Vai trò (2 cấp VIEW/FULL)** và **18 Module Quản trị Toàn Sàn** (trong đó **Tài chính**, **Job Service** và **Cấu hình Sàn** đều áp dụng kiến trúc **Hub-and-Spoke Box Grid** đồng nhất).

### Sơ đồ Use Case Phân hệ Admin (`UC-AD01` → `UC-AD12`)

```mermaid
flowchart LR
    ADM["Quản trị Sàn (7 RBAC Roles: VIEW / FULL)"]

    subgraph SG_OPS["Vận hành & Thị trường"]
        AD1["UC-AD01..AD03: Analytics Đăng ký/Truy cập, Tài khoản/Host, Duyệt Đối tác, Đơn đặt phòng"]
        AD2["UC-AD12: CSKH Hoàn tiền Online, CMS Banner 5 vị trí, Blog, VIP động, RBAC & Audit Log"]
    end

    subgraph SG_TREASURY["Tài chính & Kế toán Sàn (Hub)"]
        AD3["UC-AD04: Sao kê Ngân hàng Sàn SSW-PLATFORM-1010 & Biên lai tối giản"]
        AD4["UC-AD05: Quyết toán hàng loạt (Multi-Host Picker) & Phê duyệt 2 cấp"]
        AD5["UC-AD06..AD07: Ăn chia No-Show sau VAT (0% HH), Ví từng Host & Thu nợ tiền mặt"]
        AD6["UC-AD08..AD09: Ma trận Phí/Thuế ON-OFF, Gói SaaS KS, Kế toán kép & Đối soát 3 chiều"]
    end

    subgraph SG_INFRA["Cấu hình & Hạ tầng (Hub)"]
        AD7["UC-AD10: Trung tâm Cấu hình Sàn & Phí Nền tảng (9 Box tập trung)"]
        AD8["UC-AD11: Job Service & Điều tiết RAM Cụm 8 Microservices (5 Box)"]
    end

    ADM --> AD1
    ADM --> AD2
    ADM --> AD3
    ADM --> AD4
    ADM --> AD5
    ADM --> AD6
    ADM --> AD7
    ADM --> AD8
```

> Xem đặc tả chi tiết từng Use Case & sơ đồ tuần tự tại [`07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md`](07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md).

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
  - **Biểu đồ Tài khoản Đăng ký Mới hàng ngày** & **Thống kê Lượt truy cập hệ thống**.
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
- Tra cứu mọi đơn đặt phòng xuyên suốt các cơ sở trên sàn (mặc định sắp xếp giảm dần theo mã/ngày mới nhất), hỗ trợ **lọc theo khoảng ngày / khoảng tháng trực tiếp từ backend (`?dateFrom=&dateTo=`)**, xem chi tiết bóc tách giá (giá gốc, giảm VIP, mã Voucher, VAT theo cờ phòng, hoa hồng sàn), theo dõi trạng thái thanh toán Online/Offline và hỗ trợ can thiệp xử lý khi có tranh chấp.

### Module 7: Trung tâm Tài chính, Quyết toán, Hoa hồng & Thuế (`ADMIN_FINANCE`)
- Thiết kế kiến trúc **Hub-and-Spoke Box Grid** sạch sẽ kết nối trực tiếp `payment-service :8084` (tất cả 10 bảng đều hỗ trợ lọc khoảng ngày/tháng server-side & sắp xếp giảm dần):
  - **Sao kê Ngân hàng Sàn (`SSW-PLATFORM-1010`):** Theo dõi số dư quỹ sàn hiện tại, 3 nhóm quỹ (Doanh thu sàn / Giữ hộ Ví Host / Dự phòng VAT), lịch sử tiền vào/ra kèm biến động `Số dư trước → Sau` chuẩn sao kê ngân hàng và **Biên lai giao dịch điện tử** đen trắng tối giản chuẩn in ấn.
  - **Quyết toán & Phê duyệt Giải ngân 2 cấp:** Phiếu chi quỹ sàn từ ngưỡng cấu hình cần Bộ phận Cấp cao phê duyệt; hỗ trợ **Tạo phiếu quyết toán hàng loạt qua Multi-Host Checkbox Picker Box** (chọn nhiều Host cùng lúc, tự sinh 1 phiếu riêng cho từng Host). Lệnh Host tự rút Ví → Ngân hàng giải ngân tự do tức thì không cần chờ duyệt.
  - **Ăn chia No-Show / Hủy phòng (Host ↔ Sàn):** Auto-Job `18:00` hàng ngày tự chốt đơn khách không tới nhận phòng và ăn chia **trên tiền sau thuế VAT (không trừ hoa hồng sàn `0%`)** — mặc định Host `40%` / Sàn `60%`.
  - **Công nợ Tiền mặt Host:** Tự động ghi nợ hoa hồng + VAT đối với đơn thanh toán Offline; Auto-Job cuối tháng tự trừ Ví Host hoặc gửi cảnh báo 2 ngày trước khi khóa tài khoản Host.
  - **Ví Điện tử & Tài khoản Ngân hàng Host (`SSW-H...`):** Click vào từng ví mở trang lịch sử chuyển/nhận tiền riêng của Host (sao kê `Số dư trước → Sau` + Biên lai điện tử + Lịch chi trả dự kiến).
  - **Ma trận Nguồn thu, Chi phí & Thuế ON/OFF (`FeeTaxConfig`):** Bật/tắt thuế (`0%–X%`), hoa hồng/phí cố định cho 12+ loại nguồn thu & chi phí sàn, đồng bộ 2 chiều với `CommissionRule`, `TaxRule`, `PlatformSystemSettings` kèm **Mô phỏng tính phí/thuế trực tiếp**.
  - **Gói Thuê bao Khách sạn (SaaS):** Quản lý gói `FREE` (20 phòng / 5 nhân sự), `BASIC` (50 phòng / 10 nhân sự), `STANDARD`, `PRO`, đồng bộ Host và cơ chế **Auto-Renew** tự động trừ Ví Host hàng tháng.
  - **Kế toán Kép (`AccountingJournal`), Báo cáo P&L / Cân đối thử & Đối soát 3 chiều (`ReconciliationRecord`).**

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

### Module 14: Trung tâm Job Service & Điều tiết Tài nguyên Cụm (`ADMIN_JOB_SERVICE`)
- Thiết kế kiến trúc **Hub-and-Spoke Box Grid** đồng bộ với Admin Finance, kết nối `job-service :8085` (có cơ chế phát hiện offline tự động giãn nhịp probe 30s tránh treo trang):
  - **5 Phân hệ chuyên biệt:**
    1. **Microservices & Phân bổ RAM Cụm:** Giám sát live RAM/CPU 8 microservices, tùy chỉnh `-Xms / -Xmx / Metaspace`, preset Auto-Tune (`14% / 20% / 32%`), `Đồng bộ cấu hình` và `Start / Stop / Restart`.
    2. **Luồng Auto-Job Định kỳ:** Bật/tắt từng luồng chạy ngầm (bao gồm gọi `payment-service` chạy chi trả Ví Host 18:00, ăn chia No-Show, thu nợ cuối tháng, tự động gia hạn gói thuê bao, quét Checkout quá hạn, No-show, Unpaid, Boost/Voucher hết hạn), chỉnh chu kỳ giây và kích hoạt `Chạy ngay`.
    3. **Biểu đồ Realtime & Safe-Mode:** Biểu đồ SVG trực tiếp RAM Heap / Process CPU / System CPU, preset `ECO / BALANCED / HIGH` và cơ chế tự ngắt Auto Safe-Mode khi quá tải liên tiếp.
    4. **Lịch sử Thực thi Job & Batch:** Lọc theo trạng thái, tìm kiếm, mở rộng chi tiết từng dòng lỗi Import Excel, dọn rác lịch sử quá hạn và phân trang.
    5. **Nhật ký Audit Tài nguyên:** Tra cứu lịch sử bật/tắt dịch vụ & điều chỉnh RAM theo mức độ (`INFO / WARNING / CRITICAL`) có phân trang.

### Module 15: Ma trận Phân quyền RBAC & Data Scope (`ADMIN_RBAC`)
- Giao diện thiết kế lại hiện đại, trực quan theo từng nhóm module: gán nhanh quyền `VIEW` (Chỉ xem) hoặc `FULL` (Toàn quyền) cho từng vai trò trong 7 vai trò Admin; quản lý danh mục quy tắc bảo vệ endpoint (`api_endpoint_permissions`).

### Module 16: Nhật ký Kiểm toán Hệ thống (`ADMIN_AUDIT_LOG`)
- Ghi nhận bất biến mọi hành động trọng yếu của hệ thống (`PlatformAuditLog`: người thao tác, vai trò, hành động, đối tượng, thời gian, chi tiết thay đổi) với **phân trang đầy đủ** và bộ lọc tìm kiếm nhanh.

### Module 17: Trung tâm Cấu hình Hệ thống Sàn & Phí Nền tảng (`ADMIN_SETTINGS`)
- Thiết kế kiến trúc **Hub-and-Spoke Box Grid** gom tập trung **toàn bộ 9 phân hệ cấu hình sàn** (vẫn giữ nguyên các trang cũ ở Finance, AI Engine, Job Service):
  1. **Chính sách Chi trả Host, No-Show & Duyệt 2 cấp** (giờ Auto-Job, tỷ lệ ăn chia No-Show sau VAT, ngày giữ payout, tiền tệ, ngưỡng Cấp cao duyệt, hiển thị Protected Hoa hồng & VAT).
  2. **Cổng Thanh toán Trực tuyến** (VNPay, MoMo, ZaloPay, Stripe).
  3. **Quy chuẩn Đặt phòng, Hoàn hủy & CSKH** (hủy miễn phí, phạt hủy muộn, tự động duyệt khách sạn mới, trần voucher, Hotline/Email CSKH).
  4. **Lịch sử Phiên bản Cấu hình Sàn** (`platform_system_settings` Database Table Versioning `ACTIVE (1)` / `INVALIDATED (2)`).
  5. **Ma trận Nguồn thu, Chi phí & Thuế ON/OFF** (đồng bộ 2 chiều với Finance + Mô phỏng phí trực tiếp).
  6. **Hoa hồng theo Host & Quy tắc Thuế Pháp nhân** (đồng bộ 2 chiều với Finance).
  7. **Cấu hình Gói Thuê bao Khách sạn (SaaS)** + Đồng bộ Host với gói.
  8. **Cấu hình AI Bot & LLM Engine** (nhúng trực tiếp `<app-admin-ai-engine>`).
  9. **Cấu hình Job Service, RAM Cụm & Auto-Job** (nhúng trực tiếp `<app-admin-job-service>`).

### Module 18: Trình quản lý Tệp & Log Hệ thống (`ADMIN_FINDER` — `/admin/finder`)
- Kết nối `finder-service :8086` (mở cửa sổ riêng chuyên dụng cho Super Admin / System Admin): duyệt cây thư mục `finder/` (`documents`, `logs`, `configs`, `backups`, `uploads`, `scripts`), xem nội dung log trực tiếp của từng microservice theo thời gian thực để chẩn đoán lỗi nhanh.
