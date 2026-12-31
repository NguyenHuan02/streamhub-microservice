package com.ecomer.support.config;

import com.ecomer.support.entity.SupportCannedResponse;
import com.ecomer.support.repository.SupportCannedResponseRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.List;

@Slf4j
@Component
@RequiredArgsConstructor
public class SupportDataInitializer implements CommandLineRunner {

    private final SupportCannedResponseRepository macroRepository;

    @Override
    public void run(String... args) {
        seedMacrosIfMissing();
    }

    private void seedMacrosIfMissing() {
        List<SupportCannedResponse> defaults = List.of(
                SupportCannedResponse.builder()
                        .code("ONLINE_PAYMENT_VERIFY")
                        .title("Xác nhận đối soát thanh toán trực tuyến")
                        .category("PAYMENT_REFUND")
                        .shortcut("/onlinepay")
                        .content("Chào bạn, bộ phận Tài chính Sàn SmartStay đã tiếp nhận thông tin giao dịch thanh toán trực tuyến (VNPAY / MoMo / VietQR / Thẻ). Chúng tôi đang đối soát với cổng thanh toán và sẽ cập nhật trạng thái đơn trong vòng 15 phút.")
                        .usageCount(12)
                        .build(),
                SupportCannedResponse.builder()
                        .code("ONLINE_REFUND_APPROVED")
                        .title("Xác nhận duyệt hoàn tiền trực tuyến")
                        .category("PAYMENT_REFUND")
                        .shortcut("/refund")
                        .content("Chào bạn, yêu cầu hoàn tiền của bạn đã được Ban Quản trị Sàn phê duyệt. Tiền hoàn sẽ được chuyển tự động về đúng tài khoản ngân hàng / ví điện tử đã thanh toán online trong 1–3 ngày làm việc.")
                        .usageCount(9)
                        .build(),
                SupportCannedResponse.builder()
                        .code("BOOKING_DATE_CHANGE")
                        .title("Hỗ trợ đổi ngày nhận/trả phòng")
                        .category("BOOKING")
                        .shortcut("/changedate")
                        .content("Chào bạn, CSKH SmartStay đã liên hệ cơ sở lưu trú để kiểm tra phòng trống cho ngày mới bạn yêu cầu. Vui lòng xác nhận lại chính xác ngày nhận phòng & ngày trả phòng mong muốn để chúng tôi cập nhật ngay trên hệ thống.")
                        .usageCount(15)
                        .build(),
                SupportCannedResponse.builder()
                        .code("HOST_QUALITY_PROTECT")
                        .title("Cam kết bảo vệ khách hàng khiếu nại cơ sở")
                        .category("HOST_DISPUTE")
                        .shortcut("/protect")
                        .content("SmartStay thành thật xin lỗi về trải nghiệm chưa đạt chuẩn của bạn. Chúng tôi đã mở hồ sơ làm việc trực tiếp với đối tác lưu trú và ưu tiên hỗ trợ chuyển phòng tương đương hoặc hoàn tiền online 100% theo chính sách bảo vệ khách hàng.")
                        .usageCount(6)
                        .build(),
                SupportCannedResponse.builder()
                        .code("VIP_BENEFIT_GUIDE")
                        .title("Hướng dẫn quyền lợi & tích điểm VIP Club")
                        .category("ACCOUNT_VIP")
                        .shortcut("/vip")
                        .content("Chào bạn, ưu đãi giảm giá VIP Club được áp dụng tự động tại bước thanh toán trực tuyến cho các đơn đủ điều kiện. Điểm thưởng sẽ tự động cộng sau khi đơn đặt phòng hoàn tất trả phòng (CHECKED_OUT).")
                        .usageCount(7)
                        .build(),
                SupportCannedResponse.builder()
                        .code("CANCELLED_AFTER_PAY_REFUND")
                        .title("Giải trình sàn hủy phòng & Hoàn tiền 100% Online")
                        .category("PAYMENT_REFUND")
                        .shortcut("/cancelrefund")
                        .content("SmartStay thành thật xin lỗi vì đơn phòng của bạn bị hủy sau khi đã thanh toán trực tuyến. Qua kiểm tra nhật ký hệ thống, lỗi xuất phát từ phía cập nhật tồn phòng đột xuất của cơ sở lưu trú. Ban Quản trị Sàn đã duyệt hoàn tiền 100% trực tuyến về tài khoản/ví gốc của bạn và gửi kèm mã tham chiếu giao dịch hoàn ngay trong khung chat này.")
                        .usageCount(14)
                        .build(),
                SupportCannedResponse.builder()
                        .code("CLOSE_INVITE_CSAT")
                        .title("Đóng phiếu & Mời khách đánh giá 5 sao")
                        .category("OTHER")
                        .shortcut("/done")
                        .content("Yêu cầu của bạn đã được xử lý hoàn tất. Nếu cần hỗ trợ thêm bất kỳ vấn đề nào trong chuyến đi, bạn cứ mở yêu cầu mới bất cứ lúc nào. Rất mong nhận được đánh giá trải nghiệm CSKH (1–5 sao) từ bạn!")
                        .usageCount(18)
                        .build()
        );

        int created = 0;
        for (SupportCannedResponse m : defaults) {
            if (macroRepository.findByCode(m.getCode()).isEmpty()) {
                macroRepository.save(m);
                created++;
            }
        }
        if (created > 0) {
            log.info("[SUPPORT-INIT] Seeded {} default CSKH quick reply macros.", created);
        }
    }
}
