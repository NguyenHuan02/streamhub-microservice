package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.Booking;
import com.ecomer.productmanagement.entity.Customer;
import com.ecomer.productmanagement.entity.Invoice;
import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.repository.InvoiceRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;

/**
 * Archives completed Guest Payment Receipts into Finder directory structured by date:
 *   finder/invoices/<YYYY>/<MM>/<DD>/<HoVaTen>_<SoBienLai>_Invoice.html
 * Example:
 *   finder/invoices/2027/01/02/PhamThuTrang_BL-00000035_Invoice.html
 *
 * Guarantees globally unique filenames via both DB lookup and atomic Files.write(CREATE_NEW),
 * and persists receipt_number, receipt_file_name, receipt_file_path, receipt_archived_at in public.invoices.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class InvoiceReceiptArchiveService {

    private static final DateTimeFormatter DATE_VN = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter TIME_VN = DateTimeFormatter.ofPattern("HH:mm - dd/MM/yyyy");
    private static final DateTimeFormatter COMPACT_TIME = DateTimeFormatter.ofPattern("HHmmss");

    private final InvoiceRepository invoiceRepository;
    private final JdbcTemplate jdbcTemplate;

    @Value("${app.finder.invoices-dir:/Users/huannguyen/Documents/stay-manager-microservice/finder/invoices}")
    private String invoicesBaseDir;

    public static String formatReceiptNumber(Long invoiceId) {
        long id = invoiceId != null && invoiceId > 0 ? invoiceId : 0L;
        return String.format("BL-%08d", id);
    }

    /**
     * Converts Vietnamese full name into clean PascalCase ASCII token:
     * e.g. "Phạm Thu Trang" -> "PhamThuTrang", "Nguyễn Văn Đạt" -> "NguyenVanDat"
     */
    public static String toSafeNameToken(String fullName) {
        if (!StringUtils.hasText(fullName)) {
            return "KhachHang";
        }
        String normalized = Normalizer.normalize(fullName.trim(), Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd')
                .replace('Đ', 'D');
        String[] parts = normalized.split("[^A-Za-z0-9]+");
        StringBuilder sb = new StringBuilder();
        for (String p : parts) {
            if (p.isEmpty()) continue;
            sb.append(Character.toUpperCase(p.charAt(0)));
            if (p.length() > 1) {
                sb.append(p.substring(1).toLowerCase(Locale.ROOT));
            }
        }
        String result = sb.toString();
        return result.isEmpty() ? "KhachHang" : (result.length() > 48 ? result.substring(0, 48) : result);
    }

    public static String toSafeReceiptCode(String receiptNumber) {
        if (!StringUtils.hasText(receiptNumber)) {
            return "BL-00000000";
        }
        return receiptNumber.trim().replaceAll("[^A-Za-z0-9-]", "");
    }

    /**
     * Automatically renders and archives a printable A4 receipt right after checkout invoice creation.
     */
    public Invoice archiveInvoiceAutomatically(Invoice invoice, Property property, Customer customer, Booking booking) {
        if (invoice == null) return null;
        if (!StringUtils.hasText(invoice.getReceiptNumber())) {
            invoice.setReceiptNumber(formatReceiptNumber(invoice.getId()));
        }
        String customerName = StringUtils.hasText(invoice.getCustomerName())
                ? invoice.getCustomerName()
                : (customer != null && StringUtils.hasText(customer.getFullName()) ? customer.getFullName() : "Khách hàng");
        String html = renderOfficialReceiptHtml(invoice, property, customer, booking);
        return writeAndPersistReceipt(invoice, customerName, invoice.getReceiptNumber(), html);
    }

    /**
     * Archives a complete rendered HTML receipt submitted from the Frontend Modal (e.g. including digital signatures)
     * or falls back to rendering from DB if htmlContent is empty.
     */
    public Map<String, Object> archiveReceiptFromUi(
            Long invoiceId,
            Long bookingId,
            String customerName,
            String receiptNumber,
            String htmlContent) {
        Invoice invoice = null;
        if (invoiceId != null) {
            invoice = invoiceRepository.findById(invoiceId).orElse(null);
        }
        if (invoice == null && bookingId != null) {
            invoice = invoiceRepository.findByBookingId(bookingId).stream()
                    .reduce((first, second) -> second)
                    .orElse(null);
        }

        String resolvedReceiptNo = StringUtils.hasText(receiptNumber)
                ? receiptNumber.trim()
                : (invoice != null && StringUtils.hasText(invoice.getReceiptNumber())
                    ? invoice.getReceiptNumber()
                    : formatReceiptNumber(invoice != null ? invoice.getId() : (bookingId != null ? bookingId : System.currentTimeMillis() % 1000000)));

        String resolvedName = StringUtils.hasText(customerName)
                ? customerName.trim()
                : (invoice != null && StringUtils.hasText(invoice.getCustomerName()) ? invoice.getCustomerName() : "Khách hàng");

        String finalHtml = StringUtils.hasText(htmlContent)
                ? htmlContent
                : (invoice != null ? renderOfficialReceiptHtml(invoice, null, null, null) : "<html><body>Biên lai thanh toán</body></html>");

        if (invoice != null) {
            invoice.setReceiptNumber(resolvedReceiptNo);
            Invoice saved = writeAndPersistReceipt(invoice, resolvedName, resolvedReceiptNo, finalHtml);
            Map<String, Object> res = new LinkedHashMap<>();
            res.put("invoiceId", saved.getId());
            res.put("bookingId", saved.getBookingId());
            res.put("receiptNumber", saved.getReceiptNumber());
            res.put("fileName", saved.getReceiptFileName());
            res.put("finderPath", saved.getReceiptFilePath());
            res.put("archivedAt", saved.getReceiptArchivedAt());
            return res;
        }

        // Fallback: booking has no invoice row yet -> still archive uniquely to Finder
        ArchivedFileMeta meta = writeUniqueHtmlFile(resolvedName, resolvedReceiptNo, finalHtml);
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("bookingId", bookingId);
        res.put("receiptNumber", resolvedReceiptNo);
        res.put("fileName", meta.fileName());
        res.put("finderPath", meta.relativeFinderPath());
        res.put("archivedAt", LocalDateTime.now());
        return res;
    }

    public record ArchivedReceiptDownload(String fileName, String htmlContent) {}

    /**
     * Loads the archived HTML receipt content + exact unique filename for direct download from Finder storage.
     */
    public ArchivedReceiptDownload loadArchivedReceiptForDownload(Long invoiceId) {
        Invoice invoice = invoiceRepository.findById(invoiceId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biên lai #" + invoiceId));
        if (!StringUtils.hasText(invoice.getReceiptFilePath())) {
            Invoice archived = archiveInvoiceAutomatically(invoice, null, null, null);
            invoice = archived != null ? archived : invoice;
        }
        String rel = invoice.getReceiptFilePath();
        if (rel == null || !rel.startsWith("/invoices/")) {
            throw new IllegalArgumentException("Đường dẫn lưu trữ biên lai không hợp lệ.");
        }
        Path root = Paths.get(invoicesBaseDir).toAbsolutePath().normalize();
        Path file = root.resolve(rel.substring("/invoices/".length())).normalize();
        if (!file.startsWith(root) || !Files.exists(file)) {
            // Re-archive gracefully if file was manually removed from disk
            Invoice reArchived = archiveInvoiceAutomatically(invoice, null, null, null);
            if (reArchived == null || !StringUtils.hasText(reArchived.getReceiptFilePath())) {
                throw new IllegalArgumentException("Không tìm thấy tệp biên lai trong kho Finder: " + rel);
            }
            invoice = reArchived;
            file = root.resolve(invoice.getReceiptFilePath().substring("/invoices/".length())).normalize();
        }
        try {
            String html = Files.readString(file, StandardCharsets.UTF_8);
            String fileName = StringUtils.hasText(invoice.getReceiptFileName())
                    ? invoice.getReceiptFileName()
                    : file.getFileName().toString();
            return new ArchivedReceiptDownload(fileName, html);
        } catch (IOException e) {
            throw new IllegalStateException("Không thể đọc tệp biên lai: " + e.getMessage(), e);
        }
    }

    public String loadArchivedReceiptHtml(Long invoiceId) {
        return loadArchivedReceiptForDownload(invoiceId).htmlContent();
    }

    private Invoice writeAndPersistReceipt(Invoice invoice, String customerName, String receiptNumber, String html) {
        ArchivedFileMeta meta = writeUniqueHtmlFile(customerName, receiptNumber, html);
        invoice.setReceiptNumber(receiptNumber);
        invoice.setReceiptFileName(meta.fileName());
        invoice.setReceiptFilePath(meta.relativeFinderPath());
        invoice.setReceiptArchivedAt(LocalDateTime.now());
        return invoiceRepository.save(invoice);
    }

    private ArchivedFileMeta writeUniqueHtmlFile(String customerName, String receiptNumber, String html) {
        LocalDate today = LocalDate.now();
        String yyyy = String.valueOf(today.getYear());
        String mm = String.format("%02d", today.getMonthValue());
        String dd = String.format("%02d", today.getDayOfMonth());

        Path root = Paths.get(invoicesBaseDir).toAbsolutePath().normalize();
        Path dayDir = root.resolve(Paths.get(yyyy, mm, dd)).normalize();
        try {
            Files.createDirectories(dayDir);
        } catch (IOException e) {
            throw new IllegalStateException("Không thể tạo thư mục lưu biên lai: " + dayDir, e);
        }

        String nameToken = toSafeNameToken(customerName);
        String codeToken = toSafeReceiptCode(receiptNumber);
        String baseStem = nameToken + "_" + codeToken + "_Invoice";

        // Attempt 1: clean canonical filename <HoVaTen>_<SoBienLai>_Invoice.html
        // Attempt 2..N: append timestamp / short UUID suffix so filenames NEVER collide on disk or in DB
        for (int attempt = 0; attempt < 10; attempt++) {
            String candidate;
            if (attempt == 0) {
                candidate = baseStem + ".html";
            } else if (attempt == 1) {
                candidate = baseStem + "_" + LocalDateTime.now().format(COMPACT_TIME) + ".html";
            } else {
                String rand = UUID.randomUUID().toString().substring(0, 6).toUpperCase(Locale.ROOT);
                candidate = baseStem + "_" + LocalDateTime.now().format(COMPACT_TIME) + "_" + rand + ".html";
            }

            if (filenameExistsInDb(candidate)) {
                continue;
            }
            Path target = dayDir.resolve(candidate).normalize();
            if (!target.startsWith(root)) {
                throw new IllegalArgumentException("Invalid invoice path");
            }
            try {
                Files.writeString(target, html, StandardCharsets.UTF_8, StandardOpenOption.CREATE_NEW);
                String relFinderPath = "/invoices/" + yyyy + "/" + mm + "/" + dd + "/" + candidate;
                log.info("[INVOICE-ARCHIVE] Saved official receipt: {}", relFinderPath);
                return new ArchivedFileMeta(candidate, relFinderPath);
            } catch (FileAlreadyExistsException ignored) {
                // Retry with unique suffix
            } catch (IOException e) {
                throw new IllegalStateException("Lỗi ghi file biên lai vào Finder: " + e.getMessage(), e);
            }
        }
        throw new IllegalStateException("Không thể sinh tên file biên lai duy nhất sau nhiều lần thử.");
    }

    private boolean filenameExistsInDb(String fileName) {
        try {
            Integer cnt = jdbcTemplate.queryForObject(
                    "SELECT COUNT(1) FROM invoices WHERE receipt_file_name = ?", Integer.class, fileName);
            return cnt != null && cnt > 0;
        } catch (Exception e) {
            return false;
        }
    }

    private String renderOfficialReceiptHtml(Invoice inv, Property property, Customer customer, Booking booking) {
        LocalDateTime now = LocalDateTime.now();
        String dateVn = now.format(DATE_VN);
        String timeVn = now.format(TIME_VN);
        String dateSentence = String.format("Ngày %02d tháng %02d năm %d", now.getDayOfMonth(), now.getMonthValue(), now.getYear());

        String sellerName = property != null && StringUtils.hasText(property.getName())
                ? property.getName().toUpperCase(Locale.ROOT)
                : "CÔNG TY TNHH LƯU TRÚ SMARTSTAY HOSPITALITY";
        String sellerAddr = property != null && StringUtils.hasText(property.getAddress())
                ? property.getAddress() : "Việt Nam";
        String sellerPhone = property != null && StringUtils.hasText(property.getPhone())
                ? property.getPhone() : "0912 345 678";

        String guestName = StringUtils.hasText(inv.getCustomerName())
                ? inv.getCustomerName()
                : (customer != null && StringUtils.hasText(customer.getFullName()) ? customer.getFullName() : "Khách vãng lai");
        String guestIdCard = customer != null && StringUtils.hasText(customer.getIdentityCard()) ? customer.getIdentityCard() : "........................";
        String guestPhone = customer != null && StringUtils.hasText(customer.getPhone()) ? customer.getPhone() : "........................";
        String guestAddr = customer != null && StringUtils.hasText(customer.getAddress()) ? customer.getAddress() : "Việt Nam";

        String receiptNo = StringUtils.hasText(inv.getReceiptNumber()) ? inv.getReceiptNumber() : formatReceiptNumber(inv.getId());
        String bookingCode = inv.getBookingId() != null ? ("BK-" + inv.getBookingId()) : ("INV-" + inv.getId());
        String roomNum = StringUtils.hasText(inv.getRoomNumber()) ? inv.getRoomNumber() : String.valueOf(inv.getRoomId());
        int nights = inv.getNightsCount() != null && inv.getNightsCount() > 0 ? inv.getNightsCount() : 1;
        BigDecimal roomCharge = inv.getRoomCharge() != null ? inv.getRoomCharge() : BigDecimal.ZERO;
        BigDecimal unitPrice = nights > 0 ? roomCharge.divide(BigDecimal.valueOf(nights), 0, java.math.RoundingMode.HALF_UP) : roomCharge;
        BigDecimal serviceFee = inv.getServiceFee() != null ? inv.getServiceFee() : BigDecimal.ZERO;
        BigDecimal discount = inv.getDiscountAmount() != null ? inv.getDiscountAmount() : BigDecimal.ZERO;
        BigDecimal deposit = inv.getDepositDeducted() != null ? inv.getDepositDeducted() : BigDecimal.ZERO;
        BigDecimal total = inv.getTotalAmount() != null ? inv.getTotalAmount() : BigDecimal.ZERO;
        BigDecimal subTotal = roomCharge.add(serviceFee).subtract(discount).max(BigDecimal.ZERO);

        String checkIn = booking != null && booking.getCheckInDate() != null ? booking.getCheckInDate().toString() : inv.getBillingMonth();
        String checkOut = booking != null && booking.getCheckOutDate() != null ? booking.getCheckOutDate().toString() : dateVn;
        String serviceRow = serviceFee.compareTo(BigDecimal.ZERO) > 0
                ? "<tr><td class=\"tc mono\">2</td><td>Dịch vụ bổ sung / Minibar (" + esc(inv.getServiceOrdersSummary()) + ")</td><td class=\"tc\">Gói</td><td class=\"tc mono\">1</td><td class=\"tr mono\">" + fmtVnd(serviceFee) + "</td><td class=\"tr mono\">" + fmtVnd(serviceFee) + "</td></tr>"
                : "<tr style=\"height:24px\"><td>&nbsp;</td><td></td><td></td><td></td><td></td><td></td></tr>";
        String discountRow = discount.compareTo(BigDecimal.ZERO) > 0
                ? "<tr><td class=\"tc\"></td><td class=\"italic\">Chiết khấu khuyến mãi (" + esc(inv.getVoucherCode()) + ")</td><td></td><td></td><td></td><td class=\"tr mono\">-" + fmtVnd(discount) + "</td></tr>"
                : "";
        String depositRow = deposit.compareTo(BigDecimal.ZERO) > 0
                ? "<tr><td colspan=\"5\" class=\"tr\">Đã thanh toán trước / Đặt cọc:</td><td class=\"tr mono\">-" + fmtVnd(deposit) + "</td></tr>"
                : "";

        return """
                <!DOCTYPE html>
                <html lang="vi">
                <head>
                  <meta charset="utf-8">
                  <title>Biên Lai Thanh Toán %s</title>
                  <style>
                    @page { size: A4 portrait; margin: 12mm; }
                    * { box-sizing: border-box; margin: 0; padding: 0; }
                    body { font-family: "Times New Roman", Times, Georgia, serif; color: #111827; background: #fff; font-size: 13px; line-height: 1.45; padding: 20px; }
                    .frame { max-width: 780px; margin: 0 auto; border: 1.5px solid #1e293b; padding: 22px 26px 18px; }
                    .mono { font-family: "Courier New", Courier, monospace; }
                    .bold { font-weight: 700; } .italic { font-style: italic; }
                    .tc { text-align: center; } .tr { text-align: right; }
                    .header { display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; padding-bottom: 10px; border-bottom: 1px solid #1e293b; }
                    .seller-name { font-size: 15px; font-weight: 700; margin-bottom: 3px; }
                    .seller-line { font-size: 12.5px; }
                    .serial { min-width: 180px; font-size: 12.5px; }
                    .serial-row { display: flex; justify-content: space-between; gap: 8px; }
                    .serial-no { color: #991b1b; font-weight: 700; }
                    .title { text-align: center; padding: 14px 0 10px; border-bottom: 1px solid #cbd5e1; }
                    .title-main { font-size: 19px; font-weight: 700; letter-spacing: 0.04em; }
                    .title-sub { font-size: 12px; font-style: italic; color: #374151; }
                    .buyer { padding: 10px 0 12px; font-size: 13px; }
                    .frow { display: flex; gap: 8px; padding: 2px 0; }
                    .fsplit { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
                    .fhalf { display: flex; gap: 6px; }
                    .flbl { color: #374151; white-space: nowrap; }
                    .fval { flex: 1; border-bottom: 1px dotted #cbd5e1; }
                    table { width: 100%%; border-collapse: collapse; font-size: 12.5px; margin-top: 4px; }
                    th, td { border: 1px solid #1e293b; padding: 6px 8px; vertical-align: middle; }
                    thead tr:first-child th { background: #f8fafc; font-weight: 700; text-align: center; }
                    thead tr:last-child th { background: #f8fafc; font-style: italic; font-weight: 400; text-align: center; font-size: 11px; }
                    .grand td { background: #f8fafc; font-size: 13.5px; font-weight: 700; }
                    .sigs { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin-top: 20px; text-align: center; }
                    .esign { border: 1px solid #16a34a; background: #f0fdf4; padding: 7px 10px; text-align: left; font-family: Arial, sans-serif; font-size: 10.5px; color: #14532d; margin: 10px auto 6px; max-width: 240px; }
                    .esign-t { font-weight: 700; color: #15803d; margin-bottom: 2px; }
                    .footer { margin-top: 22px; padding-top: 8px; border-top: 1px solid #cbd5e1; text-align: center; font-size: 11px; font-style: italic; color: #4b5563; }
                    .print-bar { max-width: 780px; margin: 0 auto 12px; text-align: right; }
                    .print-btn { padding: 6px 14px; background: #0f172a; color: #fff; border: none; cursor: pointer; font-family: Arial, sans-serif; font-size: 12px; }
                    @media print { .print-bar { display: none; } body { padding: 0; } }
                  </style>
                </head>
                <body>
                  <div class="print-bar"><button class="print-btn" onclick="window.print()">In Biên Lai (A4)</button></div>
                  <div class="frame">
                    <div class="header">
                      <div>
                        <div class="seller-name">%s</div>
                        <div class="seller-line"><strong>Mã số thuế:</strong> <span class="mono">0108992345-001</span></div>
                        <div class="seller-line"><strong>Địa chỉ:</strong> %s</div>
                        <div class="seller-line"><strong>Điện thoại:</strong> %s</div>
                      </div>
                      <div class="serial">
                        <div class="serial-row"><span>Số biên lai:</span><span class="mono serial-no">%s</span></div>
                        <div class="serial-row"><span>Mã đặt phòng:</span><span class="mono bold">%s</span></div>
                        <div class="serial-row"><span>Ngày lập:</span><span class="mono bold">%s</span></div>
                      </div>
                    </div>
                    <div class="title">
                      <div class="title-main">BIÊN LAI THANH TOÁN DỊCH VỤ LƯU TRÚ</div>
                      <div class="title-sub">(Guest Folio &amp; Official Payment Receipt)</div>
                      <div class="italic" style="margin-top:4px;">%s</div>
                    </div>
                    <div class="buyer">
                      <div class="frow"><span class="flbl">Họ tên khách hàng:</span><span class="fval bold">%s</span></div>
                      <div class="frow fsplit">
                        <div class="fhalf"><span class="flbl">CCCD / Hộ chiếu:</span><span class="fval mono">%s</span></div>
                        <div class="fhalf"><span class="flbl">Số điện thoại:</span><span class="fval mono">%s</span></div>
                      </div>
                      <div class="frow"><span class="flbl">Địa chỉ:</span><span class="fval">%s</span></div>
                      <div class="frow fsplit">
                        <div class="fhalf"><span class="flbl">Phòng lưu trú:</span><span class="fval bold">Phòng %s</span></div>
                        <div class="fhalf"><span class="flbl">Thời gian ở:</span><span class="fval mono">%s – %s (%d đêm)</span></div>
                      </div>
                      <div class="frow fsplit">
                        <div class="fhalf"><span class="flbl">Hình thức TT:</span><span class="fval">%s</span></div>
                        <div class="fhalf"><span class="flbl">Trạng thái:</span><span class="fval bold">Đã thanh toán (%s)</span></div>
                      </div>
                    </div>
                    <table>
                      <thead>
                        <tr>
                          <th style="width:6%%;">STT</th><th style="width:44%%;">Tên hàng hóa, dịch vụ</th>
                          <th style="width:10%%;">ĐVT</th><th style="width:10%%;">SL</th>
                          <th style="width:15%%;">Đơn giá (VND)</th><th style="width:15%%;">Thành tiền (VND)</th>
                        </tr>
                        <tr><th>(1)</th><th>(2)</th><th>(3)</th><th>(4)</th><th>(5)</th><th>(6) = (4) × (5)</th></tr>
                      </thead>
                      <tbody>
                        <tr>
                          <td class="tc mono">1</td>
                          <td>Tiền thuê phòng lưu trú #%s</td>
                          <td class="tc">Đêm</td>
                          <td class="tc mono">%d</td>
                          <td class="tr mono">%s</td>
                          <td class="tr mono">%s</td>
                        </tr>
                        %s
                        %s
                        <tr><td colspan="5" class="tr">Cộng tiền hàng hóa, dịch vụ:</td><td class="tr mono bold">%s</td></tr>
                        %s
                        <tr class="grand"><td colspan="5" class="tr">Tổng cộng tiền thanh toán:</td><td class="tr mono">%s VND</td></tr>
                      </tbody>
                    </table>
                    <div class="sigs">
                      <div>
                        <div class="bold">Khách hàng</div>
                        <div class="italic" style="font-size:11.5px;color:#4b5563;">(Ký, ghi rõ họ, tên)</div>
                        <div style="height:68px;"></div>
                        <div class="bold">%s</div>
                      </div>
                      <div>
                        <div class="bold">Thu ngân / Đại diện cơ sở</div>
                        <div class="italic" style="font-size:11.5px;color:#4b5563;">(Ký, ghi rõ họ, tên)</div>
                        <div class="esign">
                          <div class="esign-t">Xác nhận đã thu đủ</div>
                          <div>Cơ sở: <strong>%s</strong></div>
                          <div>Thời điểm: %s</div>
                        </div>
                        <div class="bold">Bộ phận Lễ tân / Thu ngân</div>
                      </div>
                    </div>
                    <div class="footer">
                      <div>(Biên lai lưu trữ điện tử chính thức trên SmartStay PMS — Quý khách cần xuất Hóa đơn GTGT doanh nghiệp vui lòng liên hệ quầy lễ tân)</div>
                      <div style="font-style:normal;margin-top:2px;font-size:10px;">Thời điểm lưu kho: %s</div>
                    </div>
                  </div>
                </body>
                </html>
                """.formatted(
                esc(receiptNo), esc(sellerName), esc(sellerAddr), esc(sellerPhone),
                esc(receiptNo), esc(bookingCode), esc(dateVn), esc(dateSentence),
                esc(guestName.toUpperCase(Locale.ROOT)), esc(guestIdCard), esc(guestPhone), esc(guestAddr),
                esc(roomNum), esc(checkIn), esc(checkOut), nights,
                esc(inv.getPaymentMethod() != null ? inv.getPaymentMethod() : "BANK_TRANSFER"), esc(dateVn),
                esc(roomNum), nights, fmtVnd(unitPrice), fmtVnd(roomCharge),
                serviceRow, discountRow, fmtVnd(subTotal), depositRow, fmtVnd(total),
                esc(guestName), esc(sellerName), esc(timeVn), esc(timeVn)
        );
    }

    private String fmtVnd(BigDecimal v) {
        DecimalFormatSymbols syms = new DecimalFormatSymbols(Locale.US);
        syms.setGroupingSeparator(',');
        return new DecimalFormat("#,##0", syms).format(v != null ? v : BigDecimal.ZERO);
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    private record ArchivedFileMeta(String fileName, String relativeFinderPath) {}
}
