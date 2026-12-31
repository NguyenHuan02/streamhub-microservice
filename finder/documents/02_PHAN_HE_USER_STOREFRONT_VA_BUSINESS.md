# PHẦN 2: PHÂN HỆ USER (KHÁCH HÀNG / STOREFRONT) & CHI TIẾT NGHIỆP VỤ

**Phạm vi:** Toàn bộ giao diện khách hàng trên sàn SmartStay (`/`, `/search`, `/hotels/:id`, `/listings/:id`, `/blog`, `/profile`, `/support`, `/auth/**`) cùng toàn bộ thuật toán xếp hạng, đặt phòng, thanh toán trực tuyến, tính thuế VAT minh bạch, hội viên VIP, ví mã ưu đãi, chăm sóc khách hàng realtime và Trợ lý AI.

### Sơ đồ Use Case Phân hệ User (`UC-U01` → `UC-U09`)

```mermaid
flowchart LR
    U["Khách hàng / Khách vãng lai (USER)"]
    subgraph SG_U["User Storefront & User Hub"]
        U1["UC-U01: Xem Trang chủ, CMS Banner & Cẩm nang Tỉnh thành"]
        U2["UC-U02: Tìm kiếm Phòng trống (Sticky Filter + Infinite Scroll 20/lượt)"]
        U3["UC-U03: Xem Chi tiết Khách sạn / Hạng phòng & Đánh giá"]
        U4["UC-U04: Đặt phòng Online & Kiểm tra cờ VAT tự động"]
        U5["UC-U05: Thanh toán Online (VNPay / MoMo / ZaloPay / Stripe)"]
        U6["UC-U06: Quản lý Chuyến đi, Hủy đơn & Viết Đánh giá"]
        U7["UC-U07: Hội viên VIP, Fast-Track Pass & Ví Voucher"]
        U8["UC-U08: Chat CSKH Realtime & Yêu cầu Hoàn tiền Online"]
        U9["UC-U09: Đăng ký Host 4 bước & Hỏi Trợ lý AI"]
    end
    U --> U1
    U --> U2
    U --> U3
    U --> U4
    U4 --> U5
    U --> U6
    U --> U7
    U --> U8
    U --> U9
```

> Xem đặc tả chi tiết từng Use Case & sơ đồ tuần tự tại [`07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md`](07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md).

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
