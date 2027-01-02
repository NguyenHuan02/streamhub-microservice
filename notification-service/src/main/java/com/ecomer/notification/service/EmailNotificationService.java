package com.ecomer.notification.service;

import jakarta.mail.internet.MimeMessage;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.MessageDigest;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Transactional HTML Email & QR Check-In Service for SmartStay.
 * - When app.mail.enabled=true and SMTP credentials are provided: dispatches real SMTP MIME HTML emails.
 * - When app.mail.enabled=false (local dev): archives full rendered HTML email into finder/reports/EMAIL_OUTBOX/
 *   so developers & QA can inspect every email (including QR Check-in card, OTP, Debt Warning) via Finder.
 */
@Slf4j
@Service
public class EmailNotificationService {

    private final JavaMailSender mailSender;

    @Value("${app.mail.enabled:false}")
    private boolean mailEnabled;

    @Value("${app.mail.from:no-reply@smartstay.vn}")
    private String mailFrom;

    @Value("${app.mail.outbox-dir:/Users/huannguyen/Documents/stay-manager-microservice/finder/reports/EMAIL_OUTBOX}")
    private String outboxDir;

    public EmailNotificationService(ObjectProvider<JavaMailSender> mailSenderProvider) {
        this.mailSender = mailSenderProvider.getIfAvailable();
    }

    public Map<String, Object> sendBookingConfirmationWithQr(
            String toEmail, String guestName, String bookingCode, String propertyName,
            String roomName, String checkInDate, String checkOutDate, String totalAmount, String vatNote) {
        String qrPayload = "SMARTSTAY|BOOKING|" + safe(bookingCode) + "|" + safe(checkInDate) + "|" + safe(propertyName);
        String qrSvg = buildDeterministicQrSvg(qrPayload);
        String subject = "[SmartStay] Xác nhận đặt phòng " + safe(bookingCode) + " — " + safe(propertyName);
        String html = """
                <!DOCTYPE html><html lang="vi"><body style="font-family:Arial,sans-serif;background:#f4f6fa;padding:24px;color:#1e293b;">
                <div style="max-width:620px;margin:0 auto;background:#fff;border-radius:12px;overflow:hidden;border:1px solid #e2e8f0;">
                  <div style="background:#0f172a;color:#fff;padding:20px 24px;">
                    <h2 style="margin:0;font-size:20px;">SmartStay — Xác Nhận Đặt Phòng &amp; Mã QR Check-in</h2>
                    <p style="margin:6px 0 0;color:#cbd5e1;font-size:13px;">Mã đơn đặt phòng: <strong>%s</strong></p>
                  </div>
                  <div style="padding:24px;">
                    <p>Xin chào <strong>%s</strong>,</p>
                    <p>Đơn đặt phòng của bạn đã được xác nhận. Vui lòng xuất trình mã QR bên dưới tại quầy lễ tân để làm thủ tục nhận phòng nhanh:</p>
                    <table style="width:100%%;border-collapse:collapse;margin:16px 0;font-size:14px;">
                      <tr><td style="padding:8px;border-bottom:1px solid #e2e8f0;color:#64748b;">Cơ sở lưu trú</td><td style="padding:8px;border-bottom:1px solid #e2e8f0;font-weight:bold;">%s</td></tr>
                      <tr><td style="padding:8px;border-bottom:1px solid #e2e8f0;color:#64748b;">Hạng phòng</td><td style="padding:8px;border-bottom:1px solid #e2e8f0;">%s</td></tr>
                      <tr><td style="padding:8px;border-bottom:1px solid #e2e8f0;color:#64748b;">Nhận phòng / Trả phòng</td><td style="padding:8px;border-bottom:1px solid #e2e8f0;">%s &rarr; %s</td></tr>
                      <tr><td style="padding:8px;border-bottom:1px solid #e2e8f0;color:#64748b;">Tổng thanh toán</td><td style="padding:8px;border-bottom:1px solid #e2e8f0;font-weight:bold;color:#0f766e;">%s (%s)</td></tr>
                    </table>
                    <div style="text-align:center;margin:20px 0;padding:16px;background:#f8fafc;border-radius:10px;border:1px dashed #94a3b8;">
                      %s
                      <div style="margin-top:8px;font-family:monospace;font-size:12px;color:#475569;">%s</div>
                    </div>
                    <p style="font-size:12px;color:#64748b;margin-top:20px;">Email tự động từ SmartStay Platform. Không phản hồi trực tiếp email này.</p>
                  </div>
                </div></body></html>
                """.formatted(
                esc(bookingCode), esc(guestName), esc(propertyName), esc(roomName),
                esc(checkInDate), esc(checkOutDate), esc(totalAmount), esc(vatNote),
                qrSvg, esc(qrPayload));
        return dispatch(toEmail, subject, html, "booking_qr_" + sanitizeFilename(bookingCode));
    }

    public Map<String, Object> sendOtpEmail(String toEmail, String username, String purpose, String otpCode, int ttlMinutes) {
        String subject = "[SmartStay Security] Mã xác thực OTP (" + safe(purpose) + ")";
        String html = """
                <!DOCTYPE html><html lang="vi"><body style="font-family:Arial,sans-serif;background:#f4f6fa;padding:24px;color:#1e293b;">
                <div style="max-width:520px;margin:0 auto;background:#fff;border-radius:12px;border:1px solid #e2e8f0;overflow:hidden;">
                  <div style="background:#1e3a8a;color:#fff;padding:18px 24px;">
                    <h2 style="margin:0;font-size:18px;">SmartStay — Xác Thực Bảo Mật OTP</h2>
                  </div>
                  <div style="padding:24px;">
                    <p>Xin chào <strong>%s</strong>,</p>
                    <p>Bạn vừa yêu cầu mã OTP cho thao tác: <strong>%s</strong>.</p>
                    <div style="text-align:center;margin:20px 0;padding:16px;background:#eff6ff;border-radius:10px;">
                      <span style="font-size:30px;font-weight:bold;letter-spacing:8px;color:#1d4ed8;">%s</span>
                    </div>
                    <p style="font-size:13px;color:#475569;">Mã có hiệu lực trong <strong>%d phút</strong>. Tuyệt đối không chia sẻ mã này cho bất kỳ ai kể cả nhân viên SmartStay.</p>
                  </div>
                </div></body></html>
                """.formatted(esc(username), esc(purpose), esc(otpCode), ttlMinutes);
        return dispatch(toEmail, subject, html, "otp_" + sanitizeFilename(username));
    }

    public Map<String, Object> sendHostDebtWarningEmail(
            String toEmail, String hostName, String walletCode, String debtAmount, String lockDeadline) {
        String subject = "[SmartStay KHẨN] Cảnh báo công nợ phí sàn — Hạn thanh toán 48 giờ";
        String html = """
                <!DOCTYPE html><html lang="vi"><body style="font-family:Arial,sans-serif;background:#fef2f2;padding:24px;color:#1e293b;">
                <div style="max-width:580px;margin:0 auto;background:#fff;border-radius:12px;border:1px solid #fecaca;overflow:hidden;">
                  <div style="background:#b91c1c;color:#fff;padding:18px 24px;">
                    <h2 style="margin:0;font-size:18px;">Cảnh Báo Công Nợ Phí Sàn Cuối Tháng</h2>
                  </div>
                  <div style="padding:24px;">
                    <p>Kính gửi Đối tác <strong>%s</strong> (Ví điện tử: <strong>%s</strong>),</p>
                    <p>Hệ thống đối soát cuối tháng ghi nhận số dư Ví hiện không đủ để tự động thu khoản công nợ hoa hồng &amp; thuế VAT từ các đơn Offline:</p>
                    <p style="font-size:18px;font-weight:bold;color:#b91c1c;">Số tiền cần tất toán: %s</p>
                    <p>Vui lòng nạp ví hoặc thanh toán trước <strong>%s</strong>. Sau thời hạn 2 ngày (48 giờ), tài khoản chủ Host sẽ tự động tạm khóa theo chính sách sàn.</p>
                  </div>
                </div></body></html>
                """.formatted(esc(hostName), esc(walletCode), esc(debtAmount), esc(lockDeadline));
        return dispatch(toEmail, subject, html, "debt_warning_" + sanitizeFilename(walletCode));
    }

    public Map<String, Object> sendWalletWithdrawalReceiptEmail(
            String toEmail, String hostName, String walletCode, String settlementCode,
            String amount, String bankInfo) {
        String subject = "[SmartStay] Biên lai rút tiền từ Ví " + safe(walletCode) + " (" + safe(settlementCode) + ")";
        String html = """
                <!DOCTYPE html><html lang="vi"><body style="font-family:Arial,sans-serif;background:#f4f6fa;padding:24px;color:#1e293b;">
                <div style="max-width:580px;margin:0 auto;background:#fff;border-radius:12px;border:1px solid #e2e8f0;overflow:hidden;">
                  <div style="background:#0f766e;color:#fff;padding:18px 24px;">
                    <h2 style="margin:0;font-size:18px;">Biên Lai Giao Dịch Rút Ví Điện Tử</h2>
                  </div>
                  <div style="padding:24px;">
                    <p>Kính gửi Đối tác <strong>%s</strong>,</p>
                    <p>Lệnh rút tiền tự động từ Ví <strong>%s</strong> đã được ghi nhận thành công:</p>
                    <ul>
                      <li>Mã biên lai: <strong>%s</strong></li>
                      <li>Số tiền rút: <strong>%s</strong></li>
                      <li>Tài khoản thụ hưởng: <strong>%s</strong></li>
                    </ul>
                  </div>
                </div></body></html>
                """.formatted(esc(hostName), esc(walletCode), esc(settlementCode), esc(amount), esc(bankInfo));
        return dispatch(toEmail, subject, html, "withdrawal_" + sanitizeFilename(settlementCode));
    }

    private Map<String, Object> dispatch(String toEmail, String subject, String html, String filePrefix) {
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("recipient", toEmail);
        res.put("subject", subject);
        res.put("smtpEnabled", mailEnabled);

        String archivedPath = archiveHtmlCopy(filePrefix, html);
        if (archivedPath != null) {
            res.put("outboxFile", archivedPath);
        }

        if (mailEnabled && mailSender != null && StringUtils.hasText(toEmail)) {
            try {
                MimeMessage message = mailSender.createMimeMessage();
                MimeMessageHelper helper = new MimeMessageHelper(message, true, StandardCharsets.UTF_8.name());
                helper.setFrom(mailFrom);
                helper.setTo(toEmail.trim());
                helper.setSubject(subject);
                helper.setText(html, true);
                mailSender.send(message);
                res.put("deliveryStatus", "SENT_SMTP");
                log.info("[EMAIL] Sent SMTP email to={} subject={}", toEmail, subject);
                return res;
            } catch (Exception ex) {
                log.error("[EMAIL] SMTP send failed for to={}: {}", toEmail, ex.getMessage());
                res.put("deliveryStatus", "SMTP_FAILED_ARCHIVED");
                res.put("error", ex.getMessage());
                return res;
            }
        }

        res.put("deliveryStatus", "ARCHIVED_LOCAL_OUTBOX");
        log.info("[EMAIL] SMTP disabled (dev mode) — archived HTML email to={} file={}", toEmail, archivedPath);
        return res;
    }

    private String archiveHtmlCopy(String filePrefix, String html) {
        try {
            LocalDate today = LocalDate.now();
            Path dir = Paths.get(outboxDir,
                    String.valueOf(today.getYear()),
                    String.format("%02d", today.getMonthValue()),
                    String.format("%02d", today.getDayOfMonth()));
            Files.createDirectories(dir);
            String stamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("HHmmss"));
            Path out = dir.resolve(filePrefix + "_" + stamp + ".html");
            Files.writeString(out, html, StandardCharsets.UTF_8);
            return out.toString();
        } catch (Exception ex) {
            log.warn("[EMAIL] Could not archive HTML outbox copy: {}", ex.getMessage());
            return null;
        }
    }

    /**
     * Generates a clean, crisp 21x21 inline SVG QR-style verification matrix embedded directly in HTML email
     * (zero external CDN dependency — renders offline in every email client & Finder preview).
     */
    private String buildDeterministicQrSvg(String payload) {
        byte[] hash;
        try {
            hash = MessageDigest.getInstance("SHA-256").digest(payload.getBytes(StandardCharsets.UTF_8));
        } catch (Exception e) {
            hash = payload.getBytes(StandardCharsets.UTF_8);
        }
        int n = 21;
        int cell = 6;
        int size = (n + 2) * cell;
        StringBuilder sb = new StringBuilder();
        sb.append("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"").append(size)
                .append("\" height=\"").append(size).append("\" viewBox=\"0 0 ").append(size).append(' ').append(size).append("\">");
        sb.append("<rect width=\"100%\" height=\"100%\" fill=\"#ffffff\"/>");
        for (int r = 0; r < n; r++) {
            for (int c = 0; c < n; c++) {
                boolean dark = isFinderPattern(r, c, n);
                if (!dark && !inFinderZone(r, c, n)) {
                    int bitIdx = (r * n + c) % (hash.length * 8);
                    dark = ((hash[bitIdx / 8] >> (bitIdx % 8)) & 1) == 1;
                }
                if (dark) {
                    sb.append("<rect x=\"").append((c + 1) * cell).append("\" y=\"").append((r + 1) * cell)
                            .append("\" width=\"").append(cell).append("\" height=\"").append(cell).append("\" fill=\"#0f172a\"/>");
                }
            }
        }
        sb.append("</svg>");
        return sb.toString();
    }

    private boolean inFinderZone(int r, int c, int n) {
        return (r < 8 && c < 8) || (r < 8 && c >= n - 8) || (r >= n - 8 && c < 8);
    }

    private boolean isFinderPattern(int r, int c, int n) {
        return isCornerFinder(r, c) || isCornerFinder(r, c - (n - 7)) || isCornerFinder(r - (n - 7), c);
    }

    private boolean isCornerFinder(int r, int c) {
        if (r < 0 || r > 6 || c < 0 || c > 6) return false;
        return r == 0 || r == 6 || c == 0 || c == 6 || (r >= 2 && r <= 4 && c >= 2 && c <= 4);
    }

    private String safe(String s) {
        return s != null ? s : "";
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    private String sanitizeFilename(String s) {
        if (s == null || s.isBlank()) return "mail";
        return s.replaceAll("[^a-zA-Z0-9_-]", "_");
    }
}
