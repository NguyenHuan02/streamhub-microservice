# HƯỚNG DẪN SỬ DỤNG & TÍNH NĂNG CHI TIẾT TỪNG MODULE — AGENT PORTAL (SMARTSTAY)

**Phiên bản:** 4.0 (Bản chuẩn Vận hành Doanh nghiệp — SOP cập nhật 31/12/2026)  
**Đối tượng sử dụng:** Chủ cơ sở lưu trú (`AGENT_ADMIN`), Quản lý cơ sở, Lễ tân, Nhân viên Buồng phòng / Kỹ thuật, Kế toán cơ sở  
**Đường dẫn truy cập:** `/smart-stay-enterprise/agent/:propertySlug/:tab` (hoặc `/agent`, `/smartstay/agent`)

### Bản đồ Sơ đồ Vận hành 14 Module Agent Portal & Tài chính Đối tác

```mermaid
flowchart TB
    classDef host fill:#eef2ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef ops fill:#f8fafc,stroke:#475569,color:#0f172a,stroke-width:1.2px
    classDef fin fill:#ecfdf5,stroke:#059669,color:#064e3b,stroke-width:1.5px

    H["Chủ cơ sở (HOST) & Nhân viên (STAFF theo RBAC)"]:::host

    subgraph G1["1. Thiết lập & Kinh doanh OTA"]
        M1["M1: Thống kê Kinh doanh"]:::ops
        M2["M2–M3: Hạng phòng (cờ VAT) & Phòng vật lý (Import Excel)"]:::ops
        M4["M4 & M11: Đăng bán OTA, Đẩy Top, Giá động & Voucher"]:::ops
    end

    subgraph G2["2. Vận hành Lễ tân & Lưu trú hằng ngày"]
        M5["M5: Lễ tân Check-in / Check-out (Online vs Offline)"]:::ops
        M6["M6–M7: CRM Khai báo Công an & Minibar/Dịch vụ"]:::ops
        M8["M8–M9: Buồng phòng/Bảo trì tách lịch sử & Hợp đồng 3 bước"]:::ops
    end

    subgraph G3["3. Trung tâm Tài chính Đối tác & Quản trị"]
        M10["M10: Ví SSW-H · Tự rút Ngân hàng tức thì · Sao kê & Biên lai"]:::fin
        M11["Gói Thuê bao KS (Free/Basic/Standard/Pro) + Auto-Renew"]:::fin
        M13["M12–M14: Đánh giá khách · Nhân sự RBAC · Tự động hóa cơ sở"]:::ops
    end

    H --> G1
    H --> G2
    H --> G3
```

> Xem thêm 12 sơ đồ chi tiết luồng Check-out Online/Offline, Ví điện tử và Gói thuê bao tại [`08_SO_DO_KIEN_TRUC_VA_LUONG_HE_THONG_TRUC_QUAN.md`](08_SO_DO_KIEN_TRUC_VA_LUONG_HE_THONG_TRUC_QUAN.md).

---

## 0. LÀM QUEN GIAO DIỆN CHUNG & THANH ĐIỀU HƯỚNG AGENT PORTAL

Trước khi thao tác chi tiết trên 14 module nghiệp vụ, người dùng cần nắm rõ 4 khu vực điều khiển dùng chung trên toàn bộ Agent Portal:

1. **Thanh Menu Trái (Left Sidebar — 14 Module):**
   - Hiển thị đúng danh sách các module mà vai trò tài khoản được cấp phép (ẩn hoàn toàn các module không có quyền).
   - Có nút thu gọn/mở rộng thanh menu ở cạnh phải Sidebar để tăng diện tích hiển thị bảng dữ liệu.
   - Các huy hiệu số lượng (Badge) cập nhật thời gian thực: số lượng phòng (`HOST_ROOMS`), số hạng phòng (`HOST_ROOM_TYPES`), số nhân viên (`HOST_STAFF_MANAGEMENT`), số tin đang bán trực tuyến (`Live` tại `HOST_MARKETPLACE`), số hợp đồng sắp hết hạn (`HOST_LEASES`) và số phiếu buồng phòng/bảo trì đang chờ xử lý (`HOST_HOUSEKEEPING`).
2. **Thanh Điều khiển Trên cùng (Top Control Bar):**
   - **Bộ chuyển đổi Cơ sở (Quick Property Switcher):** Nếu chủ sở hữu vận hành nhiều khách sạn/homestay, nhấn vào dropdown cạnh tên cơ sở để chuyển nhanh giữa các cơ sở hoặc bấm **`+ Thêm Cơ Sở Mới`**. Toàn bộ dữ liệu của 14 module tự động cô lập theo cơ sở đang chọn.
   - **Chuông Thông báo Realtime (SSE):** Nhận tức thì thông báo đơn đặt phòng mới, khách hủy, đánh giá mới, kết quả quyết toán Payout, cảnh báo phòng quá giờ check-out từ Auto-Job. Nhấn vào từng thông báo để nhảy thẳng tới module liên quan.
   - **Nút Làm mới (Refresh), Chuyển đổi Ngôn ngữ (i18n) & Chế độ Sáng/Tối (Light/Dark Mode).**
3. **Lưu ý Đăng nhập & Bảo mật Tài khoản:**
   - Mỗi tài khoản đều có **Mã định danh 10 chữ số bất biến (`userCode`)**.
   - Nếu tài khoản nhân viên bị Chủ sở hữu khóa (`valid_flag = 3`), hoặc Chủ sở hữu bị Admin sàn khóa, hệ thống sẽ chặn đăng nhập và hiển thị email liên hệ trực tiếp.

---

## MODULE 1: TỔNG QUAN & THỐNG KÊ VẬN HÀNH (`HOST_DASHBOARD_ANALYTICS`)

### 1.1. Thông tin & Mục đích
- **Tên hiển thị:** Tổng quan & Thống kê (`HOST_DASHBOARD_ANALYTICS`)
- **Đối tượng chính:** Chủ sở hữu, Quản lý cơ sở, Kế toán.
- **Mục đích:** Theo dõi nhanh toàn bộ sức khỏe tài chính, công suất khai thác phòng và hiệu quả từng kênh bán trong một màn hình duy nhất.

### 1.2. Các Tính năng & Thông tin Hiển thị
- **Bộ lọc khung thời gian nhanh:** `Hôm nay` · `7 ngày` · `30 ngày` · `Quý này` · `Tất cả`.
- **Thẻ KPI tổng hợp:** Tổng doanh thu, Doanh thu thực nhận, Công suất lấp đầy (Occupancy Rate %), Tổng số đơn đặt phòng, Tình trạng quỹ phòng hiện tại.
- **Biểu đồ & Phân tích chuyên sâu:**
  - *Biến động doanh thu theo thời gian* (so sánh doanh thu tiền phòng vs dịch vụ).
  - *Cơ cấu nguồn thu & Kênh bán* (Đặt trực tuyến qua Sàn SmartStay OTA vs Khách đặt trực tiếp/Walk-in).
  - *Hiệu Suất Khai Thác Theo Phòng* (xếp hạng phòng sinh lời tốt nhất, số đêm đã bán).
  - *Dịch Vụ & Minibar Bán Chạy* (top món/dịch vụ mang lại doanh thu phụ trợ cao nhất).

### 1.3. Cách sử dụng từng bước
1. Vào menu **Tổng quan & Thống kê** ở đầu thanh Sidebar.
2. Chọn cơ sở cần xem tại dropdown góc trên bên trái.
3. Nhấn chọn mốc thời gian (`Hôm nay`, `7 ngày`, `30 ngày`, `Quý này` hoặc `Tất cả`) để toàn bộ KPI và biểu đồ tự tính toán lại.
4. Cuộn xuống bảng **Hiệu Suất Khai Thác Theo Phòng** và **Dịch Vụ Bán Chạy** để đánh giá phòng nào nên điều chỉnh giá hoặc đẩy Top OTA.
5. Nếu có quyền xuất báo cáo (`ANALYTICS_EXPORT`), nhấn nút **Xuất báo cáo** để tải dữ liệu phục vụ họp/kế toán.

### 1.4. Quyền hạn RBAC
`ANALYTICS_VIEW` (xem thống kê) · `ANALYTICS_EXPORT` (xuất dữ liệu).

---

## MODULE 2: QUẢN LÝ HẠNG PHÒNG (`HOST_ROOM_TYPES`)

### 2.1. Thông tin & Mục đích
- **Tên hiển thị:** Hạng Phòng (`HOST_ROOM_TYPES`)
- **Đối tượng chính:** Chủ sở hữu, Quản lý cơ sở.
- **Mục đích:** Khai báo các dòng sản phẩm phòng chuẩn của cơ sở (VD: *Standard City Double*, *Deluxe King Hướng Biển*, *Suite Gia đình*). Đây là nền tảng để tạo phòng vật lý hàng loạt và đăng bán lên sàn SmartStay OTA.

### 2.2. Các Tính năng & Thông tin Hiển thị
- Danh sách toàn bộ hạng phòng kèm ảnh đại diện, giá cơ sở/đêm, diện tích (m²), sức chứa tối đa (khách), số lượng phòng vật lý đang thuộc hạng đó và tiện ích đi kèm.
- Ô tìm kiếm nhanh theo *Tên hạng phòng*.
- Popup **Tạo/Sửa Hạng phòng & Khởi tạo hàng loạt (`RoomTypeBatchModal`)** gồm: thông tin cơ bản, *Trang bị & Tiện ích trong phòng*, *Hình ảnh & Video Tour 360°* và công cụ sinh nhanh nhiều số phòng vật lý.

### 2.3. Cách sử dụng từng bước
1. Vào menu **Hạng Phòng**, nhấn nút **+ Thêm Hạng Phòng Mới**.
2. Nhập đầy đủ thông tin:
   - *Tên hạng phòng* (VD: `Deluxe King Hướng Biển`).
   - *Giá cơ sở/đêm* (VD: `850000`), *Diện tích (m²)* (VD: `35`), *Số khách tối đa* (VD: `2`).
   - *Mô tả không gian*: giới thiệu tầm nhìn, phong cách thiết kế để hiển thị hấp dẫn khi đăng bán.
3. Chọn các **Tiện ích trong phòng** và tải lên **Ảnh đại diện, Bộ sưu tập ảnh hoặc Video Tour**.
4. *(Tùy chọn tạo nhanh phòng)* Nhập dải số phòng vật lý muốn sinh tự động (VD: `201–205`) để hệ thống tạo đồng loạt phòng thuộc hạng này.
5. Nhấn **Lưu**. Để chỉnh sửa hoặc ngừng dùng, bấm biểu tượng **Sửa** / **Xóa mềm** trên từng hạng phòng.

### 2.4. Lưu ý Nghiệp vụ & Quyền hạn RBAC
- Nên tạo **Hạng Phòng trước**, sau đó mới tạo **Phòng Vật lý** và **Đăng bán lên Sàn** để giá, ảnh và tiện ích tự đồng bộ.
- Quyền RBAC: `ROOM_TYPE_VIEW`, `ROOM_TYPE_CREATE`, `ROOM_TYPE_EDIT`, `ROOM_TYPE_DELETE`.

---

## MODULE 3: SƠ ĐỒ & QUẢN LÝ PHÒNG VẬT LÝ (`HOST_ROOMS`)

### 3.1. Thông tin & Mục đích
- **Tên hiển thị:** Quản lý Phòng (`HOST_ROOMS`)
- **Đối tượng chính:** Lễ tân, Quản lý cơ sở, Buồng phòng.
- **Mục đích:** Theo dõi trạng thái thời gian thực của từng phòng cụ thể (`P101`, `P102`...), cập nhật tình trạng buồng phòng, import phòng hàng loạt từ Excel và mở thao tác nhanh (Check-in, Gọi minibar, Trả phòng).

### 3.2. Các Tính năng & Thông tin Hiển thị
- **Sơ đồ phòng trực quan (Room Grid / List)** phân màu rõ ràng theo trạng thái:
  - `AVAILABLE` (Phòng trống sẵn sàng) · `RESERVED` (Đã đặt giữ chỗ) · `OCCUPIED` (Đang có khách ở) · `CLEANING` (Đang chờ dọn) · `MAINTENANCE` (Đang bảo trì).
- Thanh tìm kiếm theo *số phòng, loại phòng, tiện ích* và bộ lọc theo trạng thái/tầng.
- Popup **Thêm/Cập nhật phòng nội bộ (`RoomFormModal`)**: số phòng (`VD: P101`), tầng (`1`), hạng phòng, đơn giá điện (`3500`), đơn giá nước (`20000`) phục vụ cả thuê ngày lẫn thuê dài hạn.
- **Import Excel hàng loạt:** Tải file mẫu và đẩy lên `job-service` xử lý nền.

### 3.3. Cách sử dụng từng bước
1. **Thêm phòng lẻ:** Nhấn **+ Thêm Phòng** → nhập *Số phòng*, *Tầng*, chọn *Hạng phòng*, giá phòng & đơn giá điện/nước → **Lưu**.
2. **Import nhiều phòng từ Excel:** Nhấn **Import Excel** → tải file mẫu → điền danh sách phòng → tải file lên để hệ thống chạy nền và thông báo kết quả từng dòng.
3. **Đổi trạng thái phòng nhanh:** Nhấn vào thẻ phòng → chọn trạng thái mới (`CLEANING`, `MAINTENANCE`, `AVAILABLE`...). Mọi thay đổi đều tự ghi vào **Nhật ký kiểm toán phòng (`RoomAuditLog`)**.
4. **Thao tác trực tiếp trên phòng đang có khách (`OCCUPIED`):**
   - Nhấn **Gọi dịch vụ / Minibar** để thêm đồ ăn/đồ uống vào phòng.
   - Nhấn **Phiếu tính tiền & Trả phòng** để mở Drawer quyết toán Check-out.
5. **Thao tác trên phòng trống (`AVAILABLE`):** Nhấn **Đặt phòng / Nhận phòng** để tạo đơn Walk-in (`DirectBookingModal`) ngay lập tức.

### 3.4. Quyền hạn RBAC
`ROOM_VIEW`, `ROOM_CREATE`, `ROOM_EDIT`, `ROOM_STATUS_CHANGE`, `ROOM_DELETE`, `ROOM_IMPORT_EXCEL`, `AMENITY_MANAGE`.

---

## MODULE 4: QUẢN LÝ PHÒNG TRÊN SÀN SMARTSTAY OTA (`HOST_MARKETPLACE`)

### 4.1. Thông tin & Mục đích
- **Tên hiển thị:** Quản Lý Phòng Trên Sàn (`HOST_MARKETPLACE`)
- **Đối tượng chính:** Chủ sở hữu, Quản lý kinh doanh / Marketing.
- **Mục đích:** Đưa các hạng phòng của cơ sở lên bán công khai trên sàn SmartStay Storefront, điều chỉnh giá OTA/giảm giá nhanh và kích hoạt **Gói Đẩy Top OTA** để tăng thứ hạng hiển thị trên Trang chủ & Trang Tìm kiếm.

### 4.2. Các Tính năng & Thông tin Hiển thị
- Danh sách toàn bộ tin đăng bán (`MarketplaceListing`) kèm trạng thái **Live (Đang mở bán)** / **Tạm ẩn**, giá niêm yết OTA, % giảm giá, giá bán cuối, lượt xem, lượt yêu thích, lượt đặt, điểm đánh giá và trạng thái gói Đẩy Top hiện hành.
- **Popup Đăng bán Hạng phòng lên Sàn (`MarketplaceModal`):** Thiết kế gọn gàng không cần cuộn dài — chọn hạng phòng, nhập tiêu đề nổi bật (`VD: Phòng King View Biển Ban Công Riêng`), giá OTA, % giảm giá, chính sách hủy (`FREE_24H`, `FLEXIBLE`, `STRICT`), bật/tắt Xác nhận tức thì.
- **Popup Chỉnh giá nhanh trên sàn:** Điều chỉnh giá bán trực tuyến chỉ trong 2 giây.
- **Popup Cấu hình Đẩy Top OTA (`OtaBoostModal`):** Chọn giữa 2 cơ chế:
  - *Gói Trả trước Kỳ hạn (`PREPAID_PACKAGE`):* `PKG_7D` (7 ngày — `199.000đ`), `PKG_15D` (15 ngày — `349.000đ`), `PKG_30D` (VIP 30 ngày — `599.000đ`).
  - *Đẩy Top Hoa hồng theo Đơn (`COMMISSION_BOOST`):* `COMM_3` (+3%), `COMM_5` (+5%), `COMM_8` (+8% siêu tốc).

### 4.3. Cách sử dụng từng bước
1. **Đăng bán hạng phòng mới lên sàn:**
   - Nhấn **+ Đăng bán lên sàn** → chọn *Hạng phòng* chưa đăng bán.
   - Nhập *Tiêu đề hấp dẫn*, *Giá niêm yết OTA*, *% Giảm giá* (nếu muốn chạy deal), chọn *Chính sách hủy* và bật *Xác nhận tức thì*.
   - Nhấn **Đăng bán** → tin lập tức hiển thị trên Storefront nếu cơ sở còn phòng vật lý trống.
2. **Bật / Tắt hiển thị nhanh:** Gạt công tắc **Online / Tạm ẩn** trên từng tin đăng khi muốn ngừng nhận khách OTA tạm thời.
3. **Kích hoạt Đẩy Top OTA (lên đầu Trang Tìm kiếm & Top Picks Trang chủ):**
   - Nhấn nút **Đẩy Top** trên tin đăng muốn quảng bá.
   - Chọn **Gói Trả trước** (thanh toán qua Ví Host hoặc VietQR — tự động ghi vào Sổ Quỹ mục chi phí Marketing) **HOẶC** chọn **Đẩy Top Hoa hồng** (không trả trước, cộng % hoa hồng khi có đơn thành công).
   - Xác nhận kích hoạt. Gói càng mạnh (`PKG_30D > COMM_8 > PKG_15D > COMM_5 > PKG_7D > COMM_3`) thì phòng càng đứng đầu tuần tự trên trang `/search`.
   - Muốn dừng sớm, mở lại **Đẩy Top** và nhấn **Dừng Đẩy Top**.

### 4.4. Quyền hạn RBAC
`MARKETPLACE_VIEW`, `ROOM_MARKETPLACE_POST`, `MARKETPLACE_EDIT`, `MARKETPLACE_DELETE`.

---

## MODULE 5: ĐƠN ĐẶT PHÒNG & HÓA ĐƠN (`HOST_BOOKINGS`)

### 5.1. Thông tin & Mục đích
- **Tên hiển thị:** Đơn Đặt Phòng & Hóa Đơn (`HOST_BOOKINGS`)
- **Đối tượng chính:** Lễ tân, Quản lý cơ sở, Kế toán.
- **Mục đích:** Quản lý trọn vòng đời mọi đơn đặt phòng (từ Sàn OTA Online và đặt trực tiếp Walk-in), thực hiện Check-in, đổi phòng, tính tiền Check-out và tra cứu Sổ Hóa Đơn Điện Tử đã xuất.

### 5.2. Các Tính năng & Thông tin Hiển thị
- **Bảng Danh Sách Đơn Đặt Phòng:** Tìm kiếm theo *mã đơn, tên khách, SĐT, số phòng*; lọc theo trạng thái (`PENDING`, `CONFIRMED`, `CHECKED_IN`, `CHECKED_OUT`, `CANCELLED`).
- **Popup Chi tiết Đơn Đặt Phòng:** Thiết kế hiện đại tối giản, hiển thị đầy đủ thông tin khách, phòng, thời gian lưu trú, bóc tách giá (giá gốc, giảm VIP, mã Voucher, cọc/đã thanh toán Online) và các nút chuyển trạng thái.
- **Popup Đặt phòng & Bàn giao Nhận phòng (`DirectBookingModal`):** Tạo đơn trực tiếp cho khách walk-in (Họ tên, CCCD, SĐT, Email, Quê quán, Biển số xe, Phòng, Ngày nhận/trả, Áp dụng Voucher, Tiền cọc) hoặc thực hiện đổi phòng cùng hạng kèm lý do.
- **Ngăn kéo Phiếu Tính Tiền & Trả Phòng (`HostBillingDrawer`) & Hóa đơn (`GuestInvoiceModal`):** Tự động gom tiền phòng + toàn bộ dịch vụ/minibar + phụ phí - tiền cọc/đã thanh toán Online → Xác nhận trả phòng & xuất **Hóa đơn Bán hàng & Dịch vụ Lưu trú**.
- **Tab Sổ Hóa Đơn Điện Tử Đã Xuất:** Tìm theo *mã hóa đơn, số phòng, tên khách* và xem/in lại bất kỳ lúc nào.

### 5.3. Cách sử dụng từng bước
1. **Tiếp nhận đơn đặt từ Sàn OTA:**
   - Khi có thông báo đơn mới, mở **Đơn Đặt Phòng & Hóa Đơn** → nhấn xem chi tiết đơn → kiểm tra trạng thái thanh toán Online và bấm **Xác nhận (`CONFIRMED`)** (nếu chưa tự xác nhận).
2. **Tạo đơn cho khách đến trực tiếp (Walk-in):**
   - Nhấn **+ Đặt phòng & Nhận phòng** → chọn phòng trống, ngày nhận/trả → điền thông tin khách (Họ tên, CCCD, SĐT, Biển số xe...) → nhập mã giảm giá (nếu có) và bấm **Áp dụng** → nhấn **Xác nhận bàn giao phòng**.
3. **Bàn giao Nhận phòng (Check-in):**
   - Tìm đơn ở trạng thái `CONFIRMED` → bấm **Nhận phòng (Check-in)** → hệ thống tự chuyển trạng thái phòng vật lý sang `OCCUPIED`.
4. **Đổi phòng khi phát sinh sự cố:**
   - Mở Phiếu tính tiền hoặc Chi tiết đơn → chọn **Đổi phòng** → chọn phòng trống mới cùng hạng và nhập lý do (VD: *Phòng hỏng máy lạnh*) → xác nhận.
5. **Trả phòng & Xuất Hóa Đơn (Check-out):**
   - Bấm **Tính tiền / Trả phòng** trên đơn đang `CHECKED_IN` → mở **Phiếu Tính Tiền & Trả Phòng**.
   - Kiểm tra lại chi tiết tiền phòng, toàn bộ danh sách Minibar/Dịch vụ khách đã dùng, phụ phí (nếu có) và số tiền đã cọc/thanh toán Online.
   - Nhấn **Xác nhận Trả phòng & Xuất Hóa Đơn**. Hệ thống lập tức:
     - Đổi đơn sang `CHECKED_OUT` và lưu vào **Sổ Hóa Đơn Điện Tử**.
     - Tự động chuyển phòng sang `CLEANING` và tạo phiếu dọn phòng ở Module Buồng phòng.
     - Kích hoạt cộng điểm VIP & tính chuyến cho khách hàng trên sàn.

### 5.4. Quyền hạn RBAC
`BOOKING_VIEW`, `BOOKING_CREATE`, `BOOKING_EDIT`, `BOOKING_CHECKIN`, `BOOKING_CHECKOUT`, `BOOKING_CANCEL`.

---

## MODULE 6: DỊCH VỤ, MINIBAR & TIỆN ÍCH CƠ SỞ (`HOST_SERVICES`)

### 6.1. Thông tin & Mục đích
- **Tên hiển thị:** Dịch vụ & Minibar (`HOST_SERVICES`)
- **Đối tượng chính:** Lễ tân, Nhân viên Phục vụ/Nhà hàng, Quản lý cơ sở.
- **Mục đích:** Quản lý danh mục đồ ăn/đồ uống/giặt ủi/xe cộ bán tại cơ sở, ghi nhận order vào phòng đang ở để tự cộng vào hóa đơn trả phòng, và cấu hình **Trang bị & Tiện ích chung của Cơ sở lưu trú**.

### 6.2. Các Tính năng & Thông tin Hiển thị
- **Quản lý Menu Dịch vụ & Minibar:** Phân nhóm trực quan (`🥤 Đồ uống`, `🍲 Đồ ăn`, `🧺 Giặt ủi`, `🛵 Xe cộ`), thêm/sửa/xóa mềm món với đơn vị tính (`Lon / Chai / Kg / Ngày`), đơn giá và ghi chú quy cách.
- **Popup Gọi Dịch vụ / Minibar vào Phòng (`ServiceItemModal`):** Chọn phòng đang có khách (`OCCUPIED`), chọn nhiều món và số lượng trong một lần gửi (`batch order`).
- **Bảng Lịch Sử Gọi Món & Dịch Vụ:** Hiển thị toàn bộ lịch sử order theo phòng, thời gian, số lượng, thành tiền và trạng thái phục vụ.
- **Quản lý Trang bị & Tiện ích Cơ sở Lưu trú:** Chọn nhanh bộ tiện ích chuẩn (Wifi, Hồ bơi, Bãi đỗ xe, Thang máy...) hoặc thêm tiện ích tùy chỉnh (VD: *Bồn tắm sục Jacuzzi, Ban công view biển*) để hiển thị công khai trên Storefront.

### 6.3. Cách sử dụng từng bước
1. **Thêm món/dịch vụ mới vào menu:** Nhấn **+ Thêm Món / Dịch vụ** → chọn nhóm → nhập tên (VD: *Bia Tiger lon 330ml*), đơn vị (*Lon*), giá bán (*25000*) → **Lưu**.
2. **Ghi nhận khách gọi Minibar/Dịch vụ:** Nhấn **Gọi dịch vụ vào phòng** → chọn phòng đang có khách → tích chọn các món & tăng giảm số lượng → nhấn **Xác nhận gọi món**. Khoản tiền tự động gắn vào đơn đang ở để hiển thị trên Phiếu tính tiền lúc Check-out.
3. **Cập nhật Tiện ích cơ sở:** Vào khu vực **Trang Bị & Tiện Ích Cơ Sở Lưu Trú** → bấm **Quản Lý Tiện Ích** → tích chọn (hoặc dùng `Chọn tất cả` / thêm tiện ích tùy chỉnh) → **Lưu**.

### 6.4. Quyền hạn RBAC
`SERVICE_VIEW`, `SERVICE_ORDER_CREATE`, `SERVICE_ITEM_CREATE`, `SERVICE_ITEM_EDIT`, `SERVICE_ITEM_DELETE`, `AMENITY_MANAGE`.

---

## MODULE 7: BUỒNG PHÒNG & BẢO TRÌ THIẾT BỊ (`HOST_HOUSEKEEPING`)

### 7.1. Thông tin & Mục đích
- **Tên hiển thị:** Buồng phòng & Bảo trì (`HOST_HOUSEKEEPING`)
- **Đối tượng chính:** Nhân viên Buồng phòng, Kỹ thuật viên bảo trì, Lễ tân, Giám sát tầng.
- **Mục đích:** Điều phối dọn dẹp phòng sau Check-out, báo hỏng & sửa chữa thiết bị kỹ thuật **cô lập hoàn toàn theo từng khách sạn (`propertyId`)** và lưu trữ gọn gàng toàn bộ lịch sử đã xử lý.

### 7.2. Các Tính năng & Thông tin Hiển thị
- **2 Khu vực Hàng đợi Đang xử lý (Active Queue):**
  - *Điều phối dọn dẹp buồng phòng:* Chỉ hiển thị các phiếu dọn đang chờ/đang làm (không bị rối khi có hàng trăm đơn cũ). Badge số đếm ở Sidebar chỉ đếm đúng số phiếu đang mở của khách sạn hiện tại.
  - *Sửa chữa & Bảo trì thiết bị:* Chỉ hiển thị các sự cố kỹ thuật đang mở, mức độ ưu tiên và mô tả lỗi.
- **2 Hyperlink Mở Popup Lịch Sử Đã Hoàn Tất:**
  - *Lịch sử dọn dẹp buồng phòng:* Toàn bộ phiếu đã báo sạch sẽ, tích hợp **bộ lọc theo khoảng ngày**, **dropdown lọc theo chính xác nhân viên đã xử lý** và nút **Yêu cầu dọn lại (Re-clean)**.
  - *Lịch sử sửa chữa & bảo trì thiết bị:* Toàn bộ sự cố đã khắc phục, lọc theo ngày, nhân viên kỹ thuật và tìm theo số phòng/mô tả lỗi.

### 7.3. Cách sử dụng từng bước
1. **Tạo lệnh dọn phòng thủ công:** Nhấn **+ Tạo lệnh dọn phòng** → chọn số phòng và nhập ghi chú (VD: *Bổ sung thêm 2 bộ bàn chải, khử mùi điều hòa*) → **Tạo lệnh**. *(Lưu ý: hệ thống cũng tự tạo lệnh khi khách Check-out).*
2. **Xác nhận dọn phòng xong:** Nhân viên buồng phòng bấm **Báo sạch sẽ / Hoàn tất** trên phiếu đang chờ → Phiếu lập tức rời hàng đợi sang **Popup Lịch sử dọn dẹp** (ghi nhận tên nhân viên & thời gian hoàn tất) và phòng tự động chuyển trạng thái về **`AVAILABLE`** sẵn sàng đón khách mới.
3. **Yêu cầu dọn lại nếu kiểm tra chưa đạt:** Bấm hyperlink **Lịch sử dọn dẹp buồng phòng** → tìm phiếu (lọc theo ngày/nhân viên) → nhấn **Yêu cầu dọn lại** để đẩy phòng quay lại hàng đợi xử lý.
4. **Báo cáo hỏng thiết bị & Nghiệm thu sửa chữa:**
   - Nhấn **+ Báo cáo sửa chữa thiết bị** → chọn phòng, mô tả sự cố, mức độ ưu tiên → **Gửi báo cáo** (có thể tạm khóa phòng sang `MAINTENANCE`).
   - Kỹ thuật viên sửa xong nhấn **Hoàn tất sửa chữa** → phiếu chuyển vào **Popup Lịch sử sửa chữa** và mở lại phòng.

### 7.4. Quyền hạn RBAC
`HOUSEKEEPING_VIEW`, `HOUSEKEEPING_DONE`, `HOUSEKEEPING_HISTORY_VIEW`, `HOUSEKEEPING_RECLEAN`, `MAINTENANCE_CREATE`, `MAINTENANCE_RESOLVE`.

---

## MODULE 8: HỢP ĐỒNG THUÊ DÀI HẠN (`HOST_LEASES`)

### 8.1. Thông tin & Mục đích
- **Tên hiển thị:** Hợp đồng Thuê dài hạn (`HOST_LEASES`)
- **Đối tượng chính:** Chủ sở hữu căn hộ dịch vụ / nhà cho thuê / khách sạn cho thuê tháng, Quản lý cơ sở.
- **Mục đích:** Khởi tạo, quản lý hiệu lực, cảnh báo sắp hết hạn và ký điện tử các hợp đồng thuê phòng dài hạn chuẩn pháp lý.

### 8.2. Các Tính năng & Thông tin Hiển thị
- Bảng danh sách hợp đồng (`LeaseContract`), tìm kiếm theo *mã HĐ, số phòng, tên / SĐT khách*; badge đỏ ở Sidebar cảnh báo số hợp đồng sắp hết hạn.
- **Quy trình Tạo Hợp đồng 3 bước chuẩn pháp lý:**
  - **Bước 1 — Nhập thông tin hợp đồng:** Mã HĐ (`VD: HD-2026-001`), chọn phòng, kỳ hạn nhanh (`3 tháng`, `6 tháng`, `12 tháng`), thông tin Bên thuê (Họ tên, SĐT, CCCD, Địa chỉ thường trú), thông tin Bên cho thuê, giá thuê tháng, tiền cọc, đơn giá điện/nước.
  - **Bước 2 — Xem & Xác nhận Bộ Điều khoản Đầy đủ (6 Điều khoản):**
    - *Điều 1:* Đối tượng & Thời hạn thuê
    - *Điều 2:* Giá thuê, Tiền cọc & Biểu phí dịch vụ
    - *Điều 3:* Quy định tiền đặt cọc & hoàn trả
    - *Điều 4:* Tài sản & nội thất bàn giao
    - *Điều 5:* Nội quy lưu trú
    - *Điều 6:* Điều khoản chung & cam kết
  - **Bước 3 — Ký tên Xác nhận Điện tử (`LEASE_SIGN_ELECTRONIC`):** Vẽ/xác nhận chữ ký điện tử để hoàn tất và kích hoạt hiệu lực hợp đồng.

### 8.3. Cách sử dụng từng bước
1. Nhấn **+ Tạo hợp đồng thuê dài hạn**.
2. Tại **Bước 1 (Thông tin)**, điền đầy đủ thông tin phòng, kỳ hạn, giá thuê, tiền cọc và thông tin hai bên → nhấn **Tiếp tục xem Điều khoản**.
3. Tại **Bước 2 (Điều khoản)**, kiểm tra kỹ toàn bộ 6 điều khoản pháp lý hiển thị đầy đủ → tích chọn **Xác nhận đã đọc và đồng ý với toàn bộ điều khoản hợp đồng** → nhấn **Chuyển sang trang Ký**.
4. Tại **Bước 3 (Ký điện tử)**, thực hiện ký xác nhận điện tử và bấm **Hoàn tất & Lưu hợp đồng**.
5. Khi cần tra cứu hoặc in biên bản, nhấn biểu tượng **Xem hợp đồng** trên dòng tương ứng trong bảng.

### 8.4. Quyền hạn RBAC
`LEASE_VIEW`, `LEASE_CREATE`, `LEASE_SIGN_ELECTRONIC`, `LEASE_DELETE`.

---

## MODULE 9: SỔ QUỸ THU CHI & CÔNG NỢ SÀN (`HOST_LEDGER`)

### 9.1. Thông tin & Mục đích
- **Tên hiển thị:** Sổ Quỹ & Công Nợ Sàn (`HOST_LEDGER`)
- **Đối tượng chính:** Chủ sở hữu, Kế toán cơ sở.
- **Mục đích:** Quản trị đồng thời dòng tiền nội bộ tại khách sạn (Thu/Chi hằng ngày) và đối soát dòng tiền doanh thu Online, hoa hồng, thuế & lệnh rút tiền (Payout) với sàn SmartStay.

### 9.2. Các Tính năng & Thông tin Hiển thị
- **Khu vực Ví Đối tác & Công nợ Sàn (`payment-service`):**
  - Số dư khả dụng (có thể rút), Số dư đang tạm giữ (đơn chưa Check-out), Tổng hoa hồng sàn & Thuế khấu trừ.
  - Danh sách lịch sử yêu cầu rút tiền / quyết toán (`Settlement`) kèm trạng thái duyệt chi từ Finance Admin.
- **Khu vực Sổ Quỹ Thu Chi Nội Bộ (`LedgerTransaction`):**
  - Bảng ghi chép Thu/Chi tìm kiếm theo *hạng mục, nội dung, phương thức thanh toán*.
  - Tự động đồng bộ các khoản chi phí mua gói Đẩy Top OTA (`OTA_BOOST_MARKETING`).
- **Popup Ghi Sổ Quỹ Thu Chi** & **Popup Gửi Yêu cầu Rút tiền (Payout)**.

### 9.3. Cách sử dụng từng bước
1. **Ghi phiếu Thu / Chi nội bộ:**
   - Nhấn **+ Ghi Sổ Quỹ Thu Chi** → chọn loại (`THU` hoặc `CHI`) → chọn hạng mục (Tiền phòng, Dịch vụ, Điện nước, Lương nhân viên, Sửa chữa...) → nhập số tiền, ngày, phương thức thanh toán và diễn giải → **Lưu**.
2. **Gửi Yêu cầu Rút tiền / Quyết toán từ Sàn về Ngân hàng:**
   - Kiểm tra *Số dư khả dụng* tại khu vực Ví Đối tác → nhấn **Yêu cầu Rút tiền (Payout)**.
   - Nhập số tiền muốn rút, *Tên ngân hàng* (VD: `Vietcombank`, `MB Bank`), *Số tài khoản*, *Chủ tài khoản (IN HOA)* và nội dung rút tiền → nhấn **Gửi yêu cầu**.
   - Yêu cầu được gửi ngay tới Finance Admin; khi được duyệt chi, trạng thái cập nhật hoàn tất kèm mã giao dịch ngân hàng và bắn thông báo SSE về cho Chủ cơ sở.

### 9.4. Quyền hạn RBAC
`FINANCE_VIEW`, `FINANCE_RECEIPT_CREATE`, `FINANCE_PAYMENT_CREATE`, `FINANCE_PAYOUT_REQUEST`, `FINANCE_DELETE`.

---

## MODULE 10: HỒ SƠ KHÁCH HÀNG & KHAI BÁO TẠM TRÚ (`HOST_CUSTOMERS`)

### 10.1. Thông tin & Mục đích
- **Tên hiển thị:** Khách hàng & Lưu trú (`HOST_CUSTOMERS`)
- **Đối tượng chính:** Lễ tân, Quản lý cơ sở.
- **Mục đích:** Lưu trữ tập trung hồ sơ CRM toàn bộ khách từng lưu trú tại cơ sở và theo dõi tuân thủ nghĩa vụ **Khai báo tạm trú Công an**.

### 10.2. Các Tính năng & Thông tin Hiển thị
- Bộ lọc nhanh theo thời gian lưu trú: `Hôm nay` · `Hôm qua` · `7 ngày qua` · `Tháng này`.
- Tìm kiếm nhanh theo *tên khách, số CCCD/Hộ chiếu, SĐT, biển số xe, số phòng*.
- Popup **Thêm / Sửa Khách hàng vào CRM (`CrmAmenityModals`)**: Họ tên, CCCD 12 số, SĐT, Email, Địa chỉ/Quê quán, Ghi chú khách VIP/thói quen lưu trú.
- Nút chuyển đổi nhanh **Trạng thái Khai báo Tạm trú Công an** ngay trên từng dòng khách.

### 10.3. Cách sử dụng từng bước
1. **Thêm mới khách vào CRM:** Nhấn **+ Thêm khách hàng** → nhập Họ tên, CCCD, SĐT, Quê quán → **Lưu**. *(Khách đặt phòng Online hoặc Walk-in cũng tự động được lưu hồ sơ vào đây).*
2. **Tra cứu khách đang lưu trú để khai báo Công an:** Chọn lọc `Hôm nay` → kiểm tra danh sách khách mới nhận phòng kèm số CCCD & biển số xe.
3. **Đánh dấu đã khai báo tạm trú:** Sau khi khai báo xong trên cổng dịch vụ công, nhấn nút **Khai báo tạm trú (`toggle-police`)** trên dòng khách đó để chuyển sang trạng thái **Đã khai báo** phục vụ kiểm tra định kỳ.

### 10.4. Quyền hạn RBAC
`CUSTOMER_VIEW`, `CUSTOMER_CREATE`, `CUSTOMER_EDIT`, `CUSTOMER_POLICE`, `CUSTOMER_DELETE`.

---

## MODULE 11: GIÁ ĐỘNG & MÃ VOUCHER KHUYẾN MÃI (`HOST_PRICING`)

### 11.1. Thông tin & Mục đích
- **Tên hiển thị:** Giá động & Khuyến mãi (`HOST_PRICING`)
- **Đối tượng chính:** Chủ sở hữu, Quản lý kinh doanh / Doanh thu (Revenue Manager).
- **Mục đích:** Tối ưu hóa doanh thu theo mùa vụ bằng quy tắc điều chỉnh giá tự động và tạo mã Voucher ưu đãi riêng cho cơ sở để thu hút khách đặt phòng.

### 11.2. Các Tính năng & Thông tin Hiển thị
- **Bảng Quy tắc Giá Động (`DynamicPriceRule`):** Thiết lập mức tăng/giảm giá theo % hoặc số tiền cố định áp dụng cho các ngày cuối tuần (T6–CN), lễ tết hoặc mùa cao điểm/thấp điểm.
- **Quản lý Mã Voucher Khuyến mãi (`PromotionVoucher`):** Popup tạo mã gọn đẹp, chọn nhanh thời hạn hiệu lực (`7 ngày`, `15 ngày`, `30 ngày`, `90 ngày`), mức giảm % hoặc tiền mặt, trần giảm tối đa, đơn tối thiểu và giới hạn lượt sử dụng.

### 11.3. Cách sử dụng từng bước
1. **Thiết lập Quy tắc Giá Động:** Nhấn **+ Thêm Quy tắc Giá** → chọn hạng phòng áp dụng, khoảng ngày/thứ trong tuần, mức tăng hoặc giảm (VD: `+15%` dịp cuối tuần) → bật hoạt động và **Lưu**.
2. **Tạo Mã Voucher Khuyến mãi cho cơ sở:**
   - Nhấn **+ Tạo Mã Voucher Khuyến Mãi** → nhập mã code (VD: `HE2026`), tên chương trình, mức giảm %, số tiền giảm tối đa, giá trị đơn tối thiểu, tổng số lượt dùng và chọn thời hạn (`7 / 15 / 30 / 90 ngày`).
   - Nhấn **Tạo mã**. Mã lập tức có hiệu lực để khách áp dụng khi đặt phòng tại cơ sở (tuân thủ trần giảm giá toàn sàn & luật chống cộng dồn VIP).
   - Khi hết hạn, `VoucherExpireSweepStrategy` sẽ tự động đóng mã.

### 11.4. Quyền hạn RBAC
`PRICING_VIEW`, `PRICING_VOUCHER_CREATE`, `PRICING_RULE_UPDATE`, `PRICING_VOUCHER_DELETE`.

---

## MODULE 12: ĐÁNH GIÁ & PHẢN HỒI KHÁCH HÀNG (`HOST_REVIEWS`)

### 12.1. Thông tin & Mục đích
- **Tên hiển thị:** Đánh Giá Khách Hàng (`HOST_REVIEWS`)
- **Đối tượng chính:** Chủ sở hữu, Quản lý chăm sóc khách hàng cơ sở.
- **Mục đích:** Theo dõi chất lượng dịch vụ thực tế qua nhận xét của khách đã `CHECKED_OUT` và tương tác phản hồi chuyên nghiệp để nâng cao uy tín (tác động trực tiếp đến điểm Bayesian Rating trên SmartRank v3.0 & SearchBoost).

### 12.2. Các Tính năng & Thông tin Hiển thị
- Thống kê điểm đánh giá trung bình, phân bổ 1–5 sao, tỉ lệ đánh giá đã phản hồi.
- Tìm kiếm theo *tên khách, tên hạng phòng, số phòng* và lọc theo số sao / trạng thái chưa trả lời.
- Khung nhập **Phản hồi chính thức từ Chủ cơ sở** hiển thị ngay dưới đánh giá trên trang chi tiết khách sạn.

### 12.3. Cách sử dụng từng bước
1. Mở **Đánh Giá Khách Hàng**, lọc nhóm **Chưa phản hồi** hoặc đánh giá sao thấp để ưu tiên xử lý.
2. Nhấn nút **Phản hồi** trên nhận xét của khách → nhập lời cảm ơn hoặc giải đáp chân thành → bấm **Gửi phản hồi**.
3. Phản hồi lập tức hiển thị công khai trên Storefront và giúp cải thiện niềm tin của khách đặt phòng tiếp theo.

### 12.4. Quyền hạn RBAC
`REVIEW_VIEW`, `REVIEW_REPLY`.

---

## MODULE 13: DANH BẠ NHÂN SỰ & PHÂN QUYỀN RBAC NỘI BỘ (`HOST_STAFF_MANAGEMENT`)

### 13.1. Thông tin & Mục đích
- **Tên hiển thị:** Nhân sự & Phân quyền (`HOST_STAFF_MANAGEMENT` — dành riêng cho Chủ sở hữu `AGENT_ADMIN`)
- **Mục đích:** Tạo và quản lý toàn bộ tài khoản nhân viên làm việc tại cơ sở, thiết lập phạm vi dữ liệu và phân quyền chi tiết đến từng hành động trên 14 module.

### 13.2. Các Tính năng & Thông tin Hiển thị
- **Tab 1 — Danh bạ Nhân sự:**
  - Thiết kế bảng chuẩn đồng bộ toàn hệ thống hiển thị: Mã định danh 10 số (`userCode`), Họ tên, Tên đăng nhập, Vai trò, SĐT, Email, Trạng thái (`Hoạt động` / `Đang khóa`) và cụm thao tác: **Chỉnh sửa (icon Edit)**, **Khóa/Mở khóa (`valid_flag = 3/1`)**, **Xóa mềm (`valid_flag = 2`)**.
  - Popup **Thêm / Chỉnh sửa Tài khoản Nhân viên (`HostStaffModals`)**: Họ tên, SĐT, CCCD 12 số, Email, Địa chỉ, Tên đăng nhập, Mật khẩu, Vai trò (Lễ tân, Buồng phòng, Kế toán, Quản lý...).
- **Tab 2 — Ma trận Phân quyền Vai trò (RBAC Nội bộ — `AgentRoleConfig`):**
  - Chọn vai trò cần thiết lập, chọn **Phạm vi dữ liệu (`Toàn chuỗi` · `Cơ sở phân công` · `Cá nhân tạo`)**.
  - Bật/tắt quyền cho từng **Module cha** và **55+ hành động chi tiết bên trong** (lưu bền vững DB và đồng bộ tức thì lên API Gateway).

### 13.3. Cách sử dụng từng bước
1. **Thêm tài khoản nhân viên mới:**
   - Nhấn **+ Thêm Tài Khoản Nhân Viên** → điền Họ tên, SĐT, CCCD, Email, Tên đăng nhập (VD: `letan_an`), Mật khẩu và chọn Vai trò → **Tạo tài khoản**. Hệ thống tự sinh mã `userCode` 10 số bất biến cho nhân viên.
2. **Sửa thông tin nhân viên:** Nhấn biểu tượng **Edit (Cây bút)** ở cột Thao tác trên dòng nhân viên → cập nhật thông tin hoặc đổi vai trò → **Lưu thay đổi**.
3. **Khóa / Xóa mềm nhân viên nghỉ việc:**
   - Nhấn **Khóa (`valid_flag = 3`)** để tạm ngưng truy cập (khi nhân viên đó cố đăng nhập, hệ thống sẽ báo tài khoản đã bị khóa kèm email liên hệ của Chủ sở hữu).
   - Nhấn **Xóa (`valid_flag = 2`)** để ngưng vĩnh viễn tài khoản mà vẫn giữ toàn vẹn lịch sử hóa đơn/dọn phòng nhân viên đó từng xử lý.
4. **Tùy chỉnh Ma trận Phân quyền cho từng Vai trò:**
   - Chuyển sang khu vực **Thiết lập Phân quyền Vai trò** → chọn vai trò (VD: `RECEPTIONIST` / `HOUSEKEEPING` / `ACCOUNTANT`).
   - Chọn phạm vi dữ liệu phù hợp (`Cơ sở phân công` hoặc `Toàn chuỗi`), bật/tắt các module và từng hành động con (lưu ý: tắt module cha sẽ tự vô hiệu toàn bộ quyền con bên trong).
   - Nhấn **Lưu Ma trận Quyền** → thay đổi có hiệu lực ngay lập tức.

### 13.4. Quyền hạn RBAC
`STAFF_VIEW`, `STAFF_CREATE`, `STAFF_EDIT`, `STAFF_LOCK`, `STAFF_DELETE`.

---

## MODULE 14: AUTO-JOB & TỰ ĐỘNG HÓA VẬN HÀNH (`HOST_AUTOMATION`)

### 14.1. Thông tin & Mục đích
- **Tên hiển thị:** Auto-Job & Lịch Sử (`HOST_AUTOMATION`)
- **Đối tượng chính:** Chủ sở hữu, Quản lý vận hành cơ sở.
- **Mục đích:** Thiết lập các quy tắc tự động hóa thông minh cho từng cơ sở (`PropertyAutomationConfig`) giúp giảm sai sót lễ tân và giải phóng phòng trống kịp thời, đồng thời xem lịch sử các lần hệ thống tự động quét xử lý.

### 14.2. Các Tính năng & Thông tin Hiển thị
- **Bảng Cấu hình Tự động hóa theo Cơ sở:**
  - Tự động phát hiện & xử lý đơn quá giờ Check-out (`CheckoutExpiredSweep`).
  - Tự động hủy đơn khách không đến nhận phòng sau thời gian chờ quy định (`NoShowAutoCancel`).
  - Tự động hủy đơn giữ chỗ quá hạn thanh toán Online (`UnpaidBookingExpire`).
  - Tự động tắt tin đẩy Top/Voucher hết hạn.
- **Nút Chạy Quét Thủ Công (Run Now):** Cho phép chủ cơ sở kích hoạt kiểm tra tức thì nếu cần đối chiếu ngay.
- **Lịch sử Quét Tự động:** Hiển thị thời điểm chạy, số lượng phòng/đơn được xử lý và trạng thái thành công/cảnh báo.

### 14.3. Cách sử dụng từng bước
1. Vào **Auto-Job & Lịch Sử**, chọn cơ sở muốn cấu hình ở thanh trên cùng.
2. Bật/tắt từng quy tắc tự động phù hợp với chính sách khách sạn (VD: giờ check-out chuẩn 12:00, thời gian chờ No-show, số phút giữ chỗ chờ thanh toán) → nhấn **Lưu cấu hình**.
3. Khi cần kiểm tra ngay lập tức (thay vì chờ lịch quét định kỳ từ `job-service`), nhấn **Chạy quét ngay** (yêu cầu quyền `AUTO_JOB_RUN`).
4. Theo dõi kết quả và các cảnh báo quá hạn phòng trực tiếp tại bảng **Lịch sử tự động hóa** và **Chuông thông báo Realtime**.

### 14.4. Quyền hạn RBAC
`AUTO_JOB_VIEW` (xem cấu hình & lịch sử) · `AUTO_JOB_RUN` (chỉnh cấu hình & chạy quét thủ công).

---

## TÓM TẮT QUY TRÌNH KHỞI TẠO CƠ SỞ MỚI CHO CHỦ SỞ HỮU (QUICK-START CHECKLIST)

Để một khách sạn/homestay mới duyệt có thể bắt đầu đón khách và có doanh thu ngay trên sàn SmartStay, Chủ sở hữu chỉ cần thực hiện đúng **6 bước theo thứ tự**:

| Bước | Module thực hiện | Thao tác cần làm |
| :-: | :--- | :--- |
| **1** | **Hạng Phòng (`HOST_ROOM_TYPES`)** | Tạo các hạng phòng chuẩn kèm giá, ảnh đẹp, tiện ích và sinh nhanh phòng vật lý. |
| **2** | **Dịch vụ & Tiện ích (`HOST_SERVICES`)** | Bật bộ tiện ích chung của cơ sở và khai báo bảng giá Minibar/Dịch vụ. |
| **3** | **Phòng trên Sàn (`HOST_MARKETPLACE`)** | Đăng bán các hạng phòng lên sàn SmartStay OTA, thiết lập giá/chính sách hủy và bật **Đẩy Top** nếu muốn lên đầu trang Tìm kiếm. |
| **4** | **Giá động & Voucher (`HOST_PRICING`)** | Thiết lập giá cuối tuần/lễ tết và tạo 1–2 mã Voucher khai trương. |
| **5** | **Nhân sự (`HOST_STAFF_MANAGEMENT`)** | Tạo tài khoản cho Lễ tân, Buồng phòng, Kế toán và cấp đúng quyền theo Ma trận RBAC. |
| **6** | **Auto-Job (`HOST_AUTOMATION`)** | Bật các quy tắc tự động xử lý quá giờ check-out và no-show để vận hành trơn tru 24/7. |
