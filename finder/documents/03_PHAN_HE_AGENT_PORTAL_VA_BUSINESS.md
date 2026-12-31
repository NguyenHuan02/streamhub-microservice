# PHẦN 3: PHÂN HỆ AGENT (CHỦ SỞ HỮU & NHÂN VIÊN CƠ SỞ LƯU TRÚ) & CHI TIẾT NGHIỆP VỤ

**Phạm vi:** Toàn bộ Cổng Quản trị Doanh nghiệp Lưu trú Agent Portal (`/smart-stay-enterprise/agent/:propertySlug/:tab`, `/agent/**`, `/smartstay/agent`) gồm **14 Module vận hành PMS + OTA**, **Trung tâm Tài chính Đối tác dạng Hub-and-Spoke**, **Ví Điện tử Host (`SSW-H...`) tự rút ngân hàng**, **Gói thuê bao SaaS + Auto-Renew** và **Ma trận RBAC nội bộ**.

### Sơ đồ Use Case Phân hệ Agent / Host (`UC-A01` → `UC-A12`)

```mermaid
flowchart LR
    H["Chủ cơ sở (HOST / AGENT_ADMIN)"]
    S["Nhân viên cơ sở (AGENT_STAFF)"]

    subgraph SG_PMS["Vận hành PMS & OTA"]
        A1["UC-A01..A03: Hạng phòng (cờ VAT), Phòng vật lý, Đẩy Top OTA, Giá động"]
        A2["UC-A04..A05: Đặt phòng Walk-in & Check-in/Out (Online vs Offline)"]
        A3["UC-A06..A07: Minibar, Buồng phòng/Bảo trì lịch sử & Hợp đồng 3 bước"]
    end

    subgraph SG_FIN["Tài chính Đối tác & Gói SaaS"]
        A4["UC-A08..A09: Trung tâm Tài chính Hub, Sao kê Ví SSW-H & Liên kết Ngân hàng"]
        A5["UC-A10: Tự rút Ví Điện tử -> Ngân hàng tức thì (Không cần sàn duyệt)"]
        A6["UC-A11..A12: Gói Thuê bao KS (Auto-Renew) & Nhân sự RBAC nội bộ"]
    end

    H --> A1
    H --> A2
    H --> A3
    H --> A4
    H --> A5
    H --> A6
    S -.->|"Theo quyền RBAC được cấp"| A2
    S -.->|"Theo quyền RBAC được cấp"| A3
```

> Xem đặc tả đầy đủ luồng Check-out Online/Offline và rút Ví điện tử tại [`07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md`](07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md).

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
