package com.ecomer.support.service;

import com.ecomer.support.entity.SupportMessage;
import com.ecomer.support.entity.SupportTicket;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;

/**
 * Intelligent Customer Support Triage & Reply Copilot Engine.
 * - Auto-classifies category, priority, sentiment, SLA deadline, and issue summary from Vietnamese/English text.
 * - Generates context-aware instant customer acknowledgements.
 * - Produces 3 tailored Admin CSKH reply drafts (Standard/Empathetic, Online Payment/Action, Escalation) on demand.
 */
@Slf4j
@Service
public class SmartSupportIntelligenceService {

    public record TriageResult(
            String category,
            String priority,
            String sentiment,
            LocalDateTime slaDueAt,
            String smartSummary,
            String ticketType,
            String disputeReason
    ) {}

    public TriageResult triage(
            String subject,
            String initialMessage,
            String requestedCategory,
            String requestedPriority,
            String requestedTicketType,
            String requestedDisputeReason,
            boolean refundRequested) {
        String combined = ((subject != null ? subject : "") + " " + (initialMessage != null ? initialMessage : ""))
                .toLowerCase(Locale.ROOT);

        // 0. Detect Ticket Type (GENERAL | COMPLAINT | REFUND_CLAIM) & Dispute Reason
        String disputeReason = normalizeUpper(requestedDisputeReason);
        if (disputeReason == null || "AUTO".equals(disputeReason)) {
            if (containsAny(combined, "hủy phòng", "huỷ phòng", "sàn hủy", "sàn huỷ", "chủ nhà hủy", "bị hủy đơn", "bị huỷ đơn")) {
                disputeReason = "CANCELLED_AFTER_PAYMENT";
            } else if (containsAny(combined, "trừ tiền 2 lần", "trừ tiền hai lần", "trừ trùng", "double")) {
                disputeReason = "DOUBLE_CHARGED";
            } else if (containsAny(combined, "không đúng ảnh", "không đúng mô tả", "bẩn", "hỏng", "xuống cấp", "kém chất lượng")) {
                disputeReason = "ROOM_NOT_AS_DESCRIBED";
            } else if (containsAny(combined, "không cho nhận phòng", "từ chối nhận phòng", "bị đuổi", "hết phòng", "không vào được phòng")) {
                disputeReason = "CHECKIN_DENIED";
            } else if (containsAny(combined, "thái độ", "lừa đảo", "thu thêm tiền", "chặt chém", "chủ nhà")) {
                disputeReason = "HOST_MISCONDUCT";
            } else {
                disputeReason = null;
            }
        }

        String ticketType = normalizeUpper(requestedTicketType);
        if (ticketType == null || "AUTO".equals(ticketType)) {
            if (refundRequested || "CANCELLED_AFTER_PAYMENT".equals(disputeReason) || "DOUBLE_CHARGED".equals(disputeReason)
                    || containsAny(combined, "hoàn tiền", "refund", "trả lại tiền", "đòi lại tiền")) {
                ticketType = "REFUND_CLAIM";
            } else if (disputeReason != null || containsAny(combined, "khiếu nại", "phản ánh", "tố cáo", "không hài lòng")) {
                ticketType = "COMPLAINT";
            } else {
                ticketType = "GENERAL";
            }
        }

        // 1. Auto-detect Category if blank or generic
        String category = normalizeCategory(requestedCategory);
        if (category == null || "AUTO".equals(category) || "OTHER".equals(category)) {
            if (refundRequested || "REFUND_CLAIM".equals(ticketType)
                    || containsAny(combined, "hoàn tiền", "refund", "vnpay", "momo", "vietqr", "chuyển khoản", "thanh toán", "trừ tiền", "hóa đơn", "vat", "cọc")) {
                category = "PAYMENT_REFUND";
            } else if ("COMPLAINT".equals(ticketType)
                    || containsAny(combined, "khách sạn", "chủ nhà", "host", "lừa đảo", "khiếu nại", "thái độ", "không đúng ảnh", "bẩn", "hỏng")) {
                category = "HOST_DISPUTE";
            } else if (containsAny(combined, "đặt phòng", "check-in", "check in", "nhận phòng", "trả phòng", "hủy phòng", "đổi ngày", "booking", "#bk")) {
                category = "BOOKING";
            } else if (containsAny(combined, "vip", "tài khoản", "khóa", "mật khẩu", "voucher", "mã giảm giá", "điểm thưởng")) {
                category = "ACCOUNT_VIP";
            } else if (containsAny(combined, "lỗi", "không vào được", "bug", "app", "web", "đăng nhập")) {
                category = "TECHNICAL";
            } else {
                category = category != null ? category : "BOOKING";
            }
        }

        // 2. Sentiment & Urgency Risk Analysis
        String sentiment = "NEUTRAL";
        if ("CANCELLED_AFTER_PAYMENT".equals(disputeReason) || "DOUBLE_CHARGED".equals(disputeReason) || "CHECKIN_DENIED".equals(disputeReason)
                || containsAny(combined, "lừa đảo", "mất tiền", "trừ tiền 2 lần", "khẩn cấp", "gấp lắm", "bị đuổi", "không vào được phòng", "tố cáo", "công an")) {
            sentiment = "URGENT_RISK";
        } else if ("COMPLAINT".equals(ticketType) || "REFUND_CLAIM".equals(ticketType)
                || containsAny(combined, "bực", "tệ", "thất vọng", "quá lâu", "chậm", "bức xúc", "không hài lòng", "kém", "sai", "khiếu nại")) {
            sentiment = "FRUSTRATED";
        } else if (containsAny(combined, "cảm ơn", "tuyệt", "hài lòng", "nhờ hỗ trợ", "vui lòng")) {
            sentiment = "POSITIVE";
        }

        // 3. Priority Auto-Escalation
        String priority = normalizePriority(requestedPriority);
        if (priority == null || "AUTO".equals(priority)) {
            if ("URGENT_RISK".equals(sentiment) || "CANCELLED_AFTER_PAYMENT".equals(disputeReason) || "CHECKIN_DENIED".equals(disputeReason)
                    || containsAny(combined, "khẩn", "gấp", "hôm nay check-in", "đang đứng ở sảnh", "trừ tiền")) {
                priority = "URGENT";
            } else if ("FRUSTRATED".equals(sentiment) || refundRequested || "REFUND_CLAIM".equals(ticketType)
                    || "PAYMENT_REFUND".equals(category) || "HOST_DISPUTE".equals(category)) {
                priority = "HIGH";
            } else if ("ACCOUNT_VIP".equals(category) || "BOOKING".equals(category)) {
                priority = "NORMAL";
            } else {
                priority = "LOW";
            }
        }

        // 4. SLA Deadline Calculation
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime slaDueAt = switch (priority) {
            case "URGENT" -> now.plusHours(1);
            case "HIGH" -> now.plusHours(4);
            case "NORMAL" -> now.plusHours(12);
            default -> now.plusHours(24);
        };

        // 5. Smart Concise Summary
        String summary = buildSmartSummary(category, priority, sentiment, ticketType, disputeReason, subject);
        return new TriageResult(category, priority, sentiment, slaDueAt, summary, ticketType, disputeReason);
    }

    public TriageResult triage(String subject, String initialMessage, String requestedCategory, String requestedPriority) {
        return triage(subject, initialMessage, requestedCategory, requestedPriority, null, null, false);
    }

    public String buildAutoAcknowledgement(SupportTicket ticket) {
        String slaText = switch (ticket.getPriority()) {
            case "URGENT" -> "trong vòng 15–60 phút (Ưu tiên Khẩn cấp)";
            case "HIGH" -> "trong vòng 1–4 giờ (Ưu tiên Cao)";
            case "NORMAL" -> "trong vòng 12 giờ làm việc";
            default -> "trong vòng 24 giờ làm việc";
        };

        String categoryAdvice = switch (ticket.getCategory()) {
            case "PAYMENT_REFUND" -> "Với các yêu cầu đối soát thanh toán trực tuyến (VNPAY / MoMo / VietQR / Thẻ), quý khách vui lòng cung cấp thêm mã giao dịch hoặc ảnh biên lai chuyển khoản online để bộ phận Tài chính Sàn kiểm tra ngay.";
            case "BOOKING" -> "Đội ngũ điều phối đặt phòng SmartStay đang kiểm tra tình trạng phòng và liên hệ trực tiếp với cơ sở lưu trú để hỗ trợ quý khách nhanh nhất.";
            case "HOST_DISPUTE" -> "Sàn SmartStay cam kết bảo vệ quyền lợi khách hàng minh bạch. Chúng tôi đã gắn cờ ưu tiên để rà soát hồ sơ đối tác lưu trú liên quan.";
            case "ACCOUNT_VIP" -> "Bộ phận Quản lý Thành viên & VIP Club đã tiếp nhận thông tin tài khoản của quý khách để kiểm tra quyền lợi.";
            default -> "Chuyên viên Chăm sóc Khách hàng của sàn SmartStay đã tiếp nhận yêu cầu và sẽ phản hồi trực tiếp ngay tại khung hội thoại này.";
        };

        return String.format(
                "Xin chào %s, yêu cầu hỗ trợ [%s] của bạn đã được hệ thống CSKH thông minh SmartStay tiếp nhận.\n• Phân loại: %s · Mức ưu tiên: %s\n• Cam kết phản hồi: %s\n\n%s",
                ticket.getUserFullName() != null && !ticket.getUserFullName().isBlank() ? ticket.getUserFullName() : ticket.getUsername(),
                ticket.getTicketCode(),
                getCategoryLabel(ticket.getCategory()),
                getPriorityLabel(ticket.getPriority()),
                slaText,
                categoryAdvice
        );
    }

    /**
     * Generates 3 contextual, ready-to-send Vietnamese Admin CSKH draft responses.
     */
    public List<Map<String, String>> generateSmartDraftReplies(SupportTicket ticket, List<SupportMessage> messages) {
        String customerName = (ticket.getUserFullName() != null && !ticket.getUserFullName().isBlank())
                ? ticket.getUserFullName()
                : ticket.getUsername();
        String refText = (ticket.getBookingRef() != null && !ticket.getBookingRef().isBlank())
                ? " (Mã tham chiếu: " + ticket.getBookingRef() + ")"
                : "";
        String lastCustomerText = messages.stream()
                .filter(m -> "CUSTOMER".equalsIgnoreCase(m.getSenderRole()))
                .reduce((first, second) -> second)
                .map(SupportMessage::getContent)
                .orElse(ticket.getSubject());

        List<Map<String, String>> drafts = new ArrayList<>();

        String draft1;
        if ("CANCELLED_AFTER_PAYMENT".equalsIgnoreCase(ticket.getDisputeReason())) {
            draft1 = "Chào " + customerName + ",\n\n" +
                    "SmartStay thành thật xin lỗi vì sự cố đơn đặt phòng" + refText + " bị hủy sau khi bạn đã hoàn tất thanh toán trực tuyến.\n" +
                    "Bộ phận Xác minh & Tài chính Sàn đã rà soát nhật ký đơn hàng và xác nhận lỗi phát sinh không xuất phát từ phía khách hàng. " +
                    "Chúng tôi đang tiến hành phê duyệt hoàn tiền trực tuyến 100% về đúng tài khoản / ví thanh toán gốc của bạn ngay trên phiếu [" + ticket.getTicketCode() + "].\n\n" +
                    "Nếu bạn cần hỗ trợ tìm phòng tương đương thay thế ngay lập tức, bạn cứ nhắn tại khung chat này nhé!";
        } else {
            draft1 = switch (ticket.getCategory()) {
                case "PAYMENT_REFUND" ->
                        "Chào " + customerName + ",\n\nCảm ơn bạn đã liên hệ CSKH sàn SmartStay về giao dịch thanh toán trực tuyến" + refText + ". " +
                        "Bộ phận Tài chính Sàn đã kiểm tra đối soát cổng thanh toán (VNPAY / MoMo / VietQR) và xác nhận yêu cầu của bạn.\n" +
                        "Khoản hoàn tiền / điều chỉnh sẽ được xử lý trực tuyến về đúng tài khoản/ví thanh toán ban đầu trong vòng 1–3 ngày làm việc.\n\n" +
                        "Nếu cần hỗ trợ thêm hóa đơn VAT hoặc chứng từ giao dịch, bạn cứ nhắn ngay tại đây nhé!";
                case "BOOKING" ->
                        "Chào " + customerName + ",\n\nCSKH sàn SmartStay đã tiếp nhận yêu cầu liên quan đến đơn đặt phòng" + refText + " của bạn. " +
                        "Chúng tôi đã làm việc trực tiếp với bộ phận lễ tân cơ sở lưu trú để xác nhận phòng và điều chỉnh lịch trình đúng như bạn mong muốn.\n" +
                        "Bạn có thể kiểm tra trạng thái mới nhất ngay trong mục \"Chuyến đi & Đặt phòng\" trên Hồ sơ cá nhân. Chúc bạn có kỳ nghỉ trọn vẹn!";
                case "HOST_DISPUTE" ->
                        "Chào " + customerName + ",\n\nSmartStay thành thật xin lỗi vì trải nghiệm chưa trọn vẹn bạn gặp phải" + refText + ". " +
                        "Ban Quản trị Sàn đã ghi nhận đầy đủ phản ánh, yêu cầu đối tác lưu trú giải trình ngay lập tức và áp dụng chính sách bảo vệ khách hàng SmartStay.\n" +
                        "Chúng tôi sẽ ưu tiên đề xuất phương án đổi phòng tương đương hoặc hoàn tiền trực tuyến 100% nếu cơ sở không đáp ứng đúng cam kết niêm yết.";
                case "ACCOUNT_VIP" ->
                        "Chào " + customerName + ",\n\nBộ phận CSKH & Hội viên SmartStay VIP Club đã kiểm tra tài khoản của bạn. " +
                        "Điểm thưởng, quyền lợi giảm giá tự động và trạng thái tài khoản đã được rà soát đồng bộ trên hệ thống.\n" +
                        "Bạn vui lòng tải lại trang Hồ sơ cá nhân để kiểm tra cập nhật mới nhất nhé!";
                default ->
                        "Chào " + customerName + ",\n\nCảm ơn bạn đã liên hệ đội ngũ Chăm sóc Khách hàng SmartStay về nội dung \"" + ticket.getSubject() + "\". " +
                        "Chúng tôi đã tiếp nhận chi tiết yêu cầu của bạn và đang tiến hành kiểm tra xử lý ngay.\n" +
                        "Kết quả sẽ được cập nhật trực tiếp tại phiếu hỗ trợ [" + ticket.getTicketCode() + "] trong thời gian sớm nhất.";
            };
        }

        drafts.add(Map.of(
                "style", "STANDARD",
                "label", "Phản hồi chuẩn & Giải quyết trực tiếp",
                "content", draft1
        ));

        // Draft 2: Request Verification / Follow-up Info
        String draft2 = "Chào " + customerName + ",\n\n" +
                "Để đội ngũ CSKH sàn SmartStay xử lý nhanh và chính xác nhất yêu cầu [" + ticket.getTicketCode() + "]" + refText + ", " +
                "bạn vui lòng cung cấp thêm giúp chúng tôi:\n" +
                "1. Mã đơn đặt phòng (VD: #BK-...) hoặc mã giao dịch thanh toán online.\n" +
                "2. Thời gian phát sinh sự cố hoặc ảnh chụp màn hình liên quan (nếu có).\n\n" +
                "Ngay khi nhận được thông tin, chuyên viên sẽ ưu tiên xử lý và phản hồi lại bạn ngay lập tức!";

        drafts.add(Map.of(
                "style", "VERIFY",
                "label", "Yêu cầu bổ sung mã đơn / xác minh",
                "content", draft2
        ));

        // Draft 3: Resolution Confirmation & CSAT Invite
        String draft3 = "Chào " + customerName + ",\n\n" +
                "Yêu cầu hỗ trợ [" + ticket.getTicketCode() + "] của bạn" + refText + " đã được đội ngũ CSKH sàn SmartStay xử lý hoàn tất.\n" +
                "Tóm tắt nội dung vừa trao đổi: \"" + truncate(lastCustomerText, 120) + "\".\n\n" +
                "Nếu mọi thứ đã ổn thỏa, bạn vui lòng dành 5 giây đánh giá chất lượng phục vụ (1–5 sao) ngay bên dưới để SmartStay ngày càng hoàn thiện hơn nhé. Trân trọng cảm ơn!";

        drafts.add(Map.of(
                "style", "RESOLVE",
                "label", "Thông báo hoàn tất & Mời đánh giá CSAT",
                "content", draft3
        ));

        return drafts;
    }

    private String buildSmartSummary(String category, String priority, String sentiment, String ticketType, String disputeReason, String subject) {
        String toneTag = switch (sentiment) {
            case "URGENT_RISK" -> "Cảnh báo rủi ro cao";
            case "FRUSTRATED" -> "Khách đang không hài lòng";
            case "POSITIVE" -> "Trao đổi thiện chí";
            default -> "Yêu cầu tiêu chuẩn";
        };
        String reasonPart = (disputeReason != null && !disputeReason.isBlank())
                ? " · " + getDisputeReasonLabel(disputeReason)
                : "";
        return getTicketTypeLabel(ticketType) + reasonPart + " · " + toneTag + " · " + truncate(subject, 80);
    }

    public String getTicketTypeLabel(String type) {
        if (type == null) return "Hỗ trợ chung";
        return switch (type.toUpperCase(Locale.ROOT)) {
            case "REFUND_CLAIM" -> "Khiếu nại & Hoàn tiền Online";
            case "COMPLAINT" -> "Khiếu nại Phòng / Cơ sở";
            default -> "Hỗ trợ CSKH";
        };
    }

    public String getDisputeReasonLabel(String reason) {
        if (reason == null || reason.isBlank()) return "";
        return switch (reason.toUpperCase(Locale.ROOT)) {
            case "CANCELLED_AFTER_PAYMENT" -> "Đã thanh toán nhưng bị hủy phòng";
            case "ROOM_NOT_AS_DESCRIBED" -> "Phòng thực tế không đúng mô tả";
            case "DOUBLE_CHARGED" -> "Bị trừ tiền Online nhiều lần";
            case "CHECKIN_DENIED" -> "Bị từ chối nhận phòng tại cơ sở";
            case "HOST_MISCONDUCT" -> "Thái độ / Phụ phí sai quy định từ Host";
            case "SERVICE_QUALITY" -> "Chất lượng vệ sinh / thiết bị kém";
            default -> "Lý do khiếu nại khác";
        };
    }

    public String getRefundStatusLabel(String status) {
        if (status == null || status.isBlank() || "NONE".equalsIgnoreCase(status)) return "Không yêu cầu hoàn tiền";
        return switch (status.toUpperCase(Locale.ROOT)) {
            case "PENDING_REVIEW" -> "Chờ CSKH xác minh";
            case "INVESTIGATING" -> "Đang điều tra nguyên nhân";
            case "APPROVED" -> "Đã duyệt hoàn tiền Online";
            case "REFUNDED" -> "Đã hoàn tiền Online thành công";
            case "REJECTED" -> "Từ chối hoàn tiền";
            default -> status;
        };
    }

    private String normalizeUpper(String raw) {
        if (raw == null || raw.isBlank()) return null;
        return raw.trim().toUpperCase(Locale.ROOT);
    }

    public String getCategoryLabel(String cat) {
        if (cat == null) return "Khác";
        return switch (cat.toUpperCase(Locale.ROOT)) {
            case "BOOKING" -> "Đặt phòng & Lịch lưu trú";
            case "PAYMENT_REFUND" -> "Thanh toán Online & Hoàn tiền";
            case "ACCOUNT_VIP" -> "Tài khoản & Hội viên VIP";
            case "HOST_DISPUTE" -> "Khiếu nại Cơ sở lưu trú";
            case "TECHNICAL" -> "Kỹ thuật & Hệ thống";
            default -> "Hỗ trợ chung";
        };
    }

    public String getPriorityLabel(String pri) {
        if (pri == null) return "Bình thường";
        return switch (pri.toUpperCase(Locale.ROOT)) {
            case "URGENT" -> "Khẩn cấp";
            case "HIGH" -> "Cao";
            case "LOW" -> "Thấp";
            default -> "Bình thường";
        };
    }

    private String normalizeCategory(String raw) {
        if (raw == null || raw.isBlank()) return null;
        return raw.trim().toUpperCase(Locale.ROOT);
    }

    private String normalizePriority(String raw) {
        if (raw == null || raw.isBlank()) return null;
        return raw.trim().toUpperCase(Locale.ROOT);
    }

    private boolean containsAny(String haystack, String... needles) {
        for (String n : needles) {
            if (haystack.contains(n)) return true;
        }
        return false;
    }

    private String truncate(String s, int max) {
        if (s == null) return "";
        String clean = s.trim().replaceAll("\\s+", " ");
        return clean.length() <= max ? clean : clean.substring(0, max - 1) + "…";
    }
}
