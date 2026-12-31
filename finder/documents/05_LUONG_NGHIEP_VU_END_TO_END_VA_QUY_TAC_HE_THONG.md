# PHẦN 5: CÁC LUỒNG NGHIỆP VỤ XUYÊN SUỐT (END-TO-END) & QUY TẮC HỆ THỐNG

**Phạm vi:** Mô tả trọn vẹn **12 Luồng nghiệp vụ liên phân hệ (User ↔ Agent ↔ Admin)**, **Sơ đồ Dòng tiền & Trạng thái Thực tế** và **Bảng 43 Quy tắc Nghiệp vụ Chuẩn (BR-01 đến BR-43)** đóng vai trò nguồn tham chiếu duy nhất (Single Source of Truth) cho phát triển, kiểm thử và vận hành SmartStay (Phiên bản 4.0 — 31/12/2026).

### Sơ đồ Dòng tiền & Luồng Tự động hóa Thực tế (End-to-End Money Flow)

```mermaid
flowchart LR
    U["Khách hàng\n(Online Payment)"] -->|"+100% Hóa đơn"| PB["Quỹ Ngân hàng Sàn\nSSW-PLATFORM-1010"]
    PB -->|"Thu hộ Nhà nước"| VAT["Dự phòng Thuế VAT (8%)"]
    PB -->|"Check-in: Hoa hồng 5%\nNo-Show: 60% sau VAT (0% HH)\nGói SaaS / Đẩy Top / VIP"| REV["Doanh thu Thuần Sàn"]
    PB -->|"Auto-Job 18:00\nCheck-in: 100% sau VAT & HH\nNo-Show: 40% sau VAT (0% HH)"| HW["Ví Điện tử Host\nSSW-H..."]
    HW -->|"Host tự rút tức thì\n(Không cần sàn duyệt)"| HB["Ngân hàng của Host"]
    HW -->|"Auto-Job cuối tháng\nTrừ nợ Offline / Auto-Renew"| REV
```

> Xem đầy đủ 38 Use Case, Sequence Diagram và State Machine tại [`07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md`](07_USE_CASE_VA_BIEU_DO_HOAT_DONG_HE_THONG.md).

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

## 5.2. Bảng Tổng hợp 43 Quy tắc Nghiệp vụ Cốt lõi (Business Rules)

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
| **BR-36** | VAT & Định giá | Thuế VAT là khoản thu hộ nộp Nhà nước, không trừ vào hoa hồng sàn. Nếu Host bật *Giá phòng đã bao gồm VAT*, trang đặt phòng hiển thị *Đã gồm VAT*; nếu tắt, hệ thống tự tính cộng thêm VAT vào hóa đơn khách. |
| **BR-37** | Check-out Online/Offline | Đơn đặt Online đã thanh toán trước khi trả phòng chỉ thu thêm tiền dịch vụ/minibar phát sinh (nếu có). Đơn Offline tính tiền bình thường và tự động ghi nợ hoa hồng + VAT vào công nợ sàn của Host. |
| **BR-38** | Ví Điện tử Host | Mỗi Host có 1 mã ví điện tử duy nhất gắn liền với `hostId` (`SSW-H...`). Tiền sàn chi trả luôn cộng về Ví này; Host được **tự do rút tiền từ Ví về tài khoản ngân hàng đã liên kết mà không cần sàn duyệt**. |
| **BR-39** | Auto-Job 18:00 & Ăn chia No-Show | Auto-Job chạy `18:00` hàng ngày (cấu hình được trên Admin): đơn khách đã Check-in trả `100%` tiền sau thuế VAT & hoa hồng về Ví Host; đơn **No-Show / Hủy phòng** **không trừ hoa hồng sàn (`0%`)**, chỉ trừ thuế VAT trên số tiền thu từ khách (VD: `1,000đ` − VAT `8%` = `920đ`), rồi chia theo % cấu hình (mặc định Host `40%` = `368đ`, Sàn `60%` = `552đ`). |
| **BR-40** | Công nợ Cuối tháng | Cuối tháng Auto-Job tự động trừ công nợ tiền mặt (hoa hồng + VAT) từ Ví điện tử Host; nếu Ví không đủ số dư, hệ thống gửi thông báo cảnh báo tới Host và tự động khóa tài khoản Host nếu quá 2 ngày chưa thanh toán. |
| **BR-41** | Ma trận Phí & Thuế | Mọi nguồn thu và chi phí sàn đều được quản lý tập trung tại `finance_fee_tax_configs` với công tắc bật/tắt thuế (`0%–X%`), hoa hồng/phí cố định, đồng bộ 2 chiều với `PlatformSystemSettings` (2 trường Hoa hồng & VAT mặc định ở Cấu hình sàn ở chế độ Protected chỉ đọc). |
| **BR-42** | Gói Thuê bao SaaS | Hỗ trợ các gói `FREE` (20 phòng / 5 nhân sự), `BASIC` (50 phòng / 10 nhân sự), `STANDARD`, `PRO`. Khi tạo phòng/nhân sự vượt hạn mức sẽ hiển thị modal trung tâm màn hình gợi ý nâng cấp; Host có thể bật **Auto-Renew** để Auto-Job tự động trừ Ví gia hạn hàng tháng. |
| **BR-43** | Sao kê & Biên lai | Cả Sao kê Ngân hàng Sàn (`SSW-PLATFORM-1010`) và Sao kê Ví Host đều tính số dư lũy tiến (`Số dư trước → Sau`) trước khi áp bộ lọc ngày/tháng server-side; Biên lai giao dịch điện tử trình bày phong cách chứng từ giấy đen trắng tối giản chuẩn in ấn. |
