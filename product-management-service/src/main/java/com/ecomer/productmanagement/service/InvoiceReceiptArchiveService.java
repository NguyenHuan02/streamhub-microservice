package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.Booking;
import com.ecomer.productmanagement.entity.Customer;
import com.ecomer.productmanagement.entity.Invoice;
import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.entity.Room;
import com.ecomer.productmanagement.repository.BookingRepository;
import com.ecomer.productmanagement.repository.CustomerRepository;
import com.ecomer.productmanagement.repository.InvoiceRepository;
import com.ecomer.productmanagement.repository.PropertyRepository;
import com.ecomer.productmanagement.repository.RoomRepository;
import com.openhtmltopdf.outputdevice.helper.BaseRendererBuilder;
import com.openhtmltopdf.pdfboxout.PdfRendererBuilder;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.file.*;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.regex.Pattern;

/**
 * Generates and archives real A4 PDF Guest Payment Receipts into Finder directory structured by date:
 *   finder/invoices/<YYYY>/<MM>/<DD>/<HoVaTen>_<SoBienLai>_Invoice.pdf
 * Example:
 *   finder/invoices/2027/01/02/PhamThuTrang_BL-00000035_Invoice.pdf
 *
 * Guarantees globally unique filenames via both DB lookup and atomic Files.write(CREATE_NEW),
 * embeds full Unicode Vietnamese TrueType fonts (Times New Roman + Arial), and persists
 * receipt_number, receipt_file_name, receipt_file_path, receipt_archived_at in public.invoices.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class InvoiceReceiptArchiveService {

    private static final DateTimeFormatter DATE_VN = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter TIME_VN = DateTimeFormatter.ofPattern("HH:mm - dd/MM/yyyy");
    private static final DateTimeFormatter COMPACT_TIME = DateTimeFormatter.ofPattern("HHmmss");
    private static final Pattern SAFE_DATA_IMAGE_URL = Pattern.compile(
            "^data:image/(png|jpeg|jpg);base64,[A-Za-z0-9+/=\\r\\n]+$");

    private final InvoiceRepository invoiceRepository;
    private final PropertyRepository propertyRepository;
    private final CustomerRepository customerRepository;
    private final BookingRepository bookingRepository;
    private final RoomRepository roomRepository;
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
     * Automatically renders and archives a real A4 PDF receipt right after checkout invoice creation.
     */
    public Invoice archiveInvoiceAutomatically(Invoice invoice, Property property, Customer customer, Booking booking) {
        if (invoice == null) return null;
        if (!StringUtils.hasText(invoice.getReceiptNumber())) {
            invoice.setReceiptNumber(formatReceiptNumber(invoice.getId()));
        }

        Property resolvedProperty = property != null ? property : resolveProperty(invoice.getPropertyId());
        Customer resolvedCustomer = customer != null ? customer : resolveCustomer(invoice.getCustomerId());
        Booking resolvedBooking = booking != null ? booking : resolveBooking(invoice.getBookingId());
        Room resolvedRoom = resolveRoom(invoice.getRoomId());

        ReceiptPdfModel model = buildModelFromEntities(invoice, resolvedProperty, resolvedCustomer, resolvedBooking, resolvedRoom);
        byte[] pdfBytes = renderPdfBytes(model);
        return writeAndPersistReceipt(invoice, model.guestName(), model.receiptNumber(), pdfBytes);
    }

    /**
     * Generates and archives a real A4 PDF receipt from structured modal payload (including optional digital
     * signature PNG images drawn/typed/uploaded on the UI). Never accepts raw untrusted HTML into the PDF engine.
     */
    public Map<String, Object> archiveReceiptFromUi(Map<String, Object> payload) {
        if (payload == null) {
            payload = Collections.emptyMap();
        }
        Long invoiceId = asLong(payload.get("invoiceId"));
        Long bookingId = asLong(payload.get("bookingId"));

        Invoice invoice = null;
        if (invoiceId != null) {
            invoice = invoiceRepository.findById(invoiceId).orElse(null);
        }
        if (invoice == null && bookingId != null) {
            invoice = invoiceRepository.findByBookingId(bookingId).stream()
                    .reduce((first, second) -> second)
                    .orElse(null);
        }

        Property property = invoice != null ? resolveProperty(invoice.getPropertyId()) : null;
        Customer customer = invoice != null ? resolveCustomer(invoice.getCustomerId()) : null;
        Booking booking = invoice != null ? resolveBooking(invoice.getBookingId()) : resolveBooking(bookingId);
        Room room = invoice != null ? resolveRoom(invoice.getRoomId()) : (booking != null ? resolveRoom(booking.getRoomId()) : null);
        if (property == null && booking != null) {
            property = resolveProperty(booking.getPropertyId());
        }
        if (customer == null && booking != null) {
            customer = resolveCustomer(booking.getCustomerId());
        }

        ReceiptPdfModel base = invoice != null
                ? buildModelFromEntities(invoice, property, customer, booking, room)
                : buildFallbackModel(bookingId, property, customer, booking, room);

        ReceiptPdfModel merged = mergeUiPayload(base, payload);
        byte[] pdfBytes = renderPdfBytes(merged);

        if (invoice != null) {
            invoice.setReceiptNumber(merged.receiptNumber());
            Invoice saved = writeAndPersistReceipt(invoice, merged.guestName(), merged.receiptNumber(), pdfBytes);
            Map<String, Object> res = new LinkedHashMap<>();
            res.put("invoiceId", saved.getId());
            res.put("bookingId", saved.getBookingId());
            res.put("receiptNumber", saved.getReceiptNumber());
            res.put("fileName", saved.getReceiptFileName());
            res.put("finderPath", saved.getReceiptFilePath());
            res.put("archivedAt", saved.getReceiptArchivedAt());
            res.put("sizeBytes", pdfBytes.length);
            return res;
        }

        ArchivedFileMeta meta = writeUniquePdfFile(merged.guestName(), merged.receiptNumber(), pdfBytes);
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("bookingId", bookingId);
        res.put("receiptNumber", merged.receiptNumber());
        res.put("fileName", meta.fileName());
        res.put("finderPath", meta.relativeFinderPath());
        res.put("archivedAt", LocalDateTime.now());
        res.put("sizeBytes", pdfBytes.length);
        return res;
    }

    public record ArchivedReceiptDownload(String fileName, byte[] pdfBytes) {}

    /**
     * Loads the archived real PDF receipt bytes + exact unique filename for direct download from Finder storage.
     * Automatically upgrades legacy .html or missing files to real .pdf files on demand.
     */
    public ArchivedReceiptDownload loadArchivedReceiptForDownload(Long invoiceId) {
        Invoice invoice = invoiceRepository.findById(invoiceId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biên lai #" + invoiceId));

        String rel = invoice.getReceiptFilePath();
        boolean needsPdfGeneration = !StringUtils.hasText(rel) || !rel.toLowerCase(Locale.ROOT).endsWith(".pdf");

        Path root = Paths.get(invoicesBaseDir).toAbsolutePath().normalize();
        Path file = null;
        if (!needsPdfGeneration && rel.startsWith("/invoices/")) {
            file = root.resolve(rel.substring("/invoices/".length())).normalize();
            if (!file.startsWith(root) || !Files.exists(file)) {
                needsPdfGeneration = true;
            }
        } else {
            needsPdfGeneration = true;
        }

        if (needsPdfGeneration) {
            Invoice archived = archiveInvoiceAutomatically(invoice, null, null, null);
            if (archived == null || !StringUtils.hasText(archived.getReceiptFilePath())) {
                throw new IllegalStateException("Không thể tạo tệp PDF biên lai cho #" + invoiceId);
            }
            invoice = archived;
            rel = invoice.getReceiptFilePath();
            file = root.resolve(rel.substring("/invoices/".length())).normalize();
        }

        try {
            byte[] pdfBytes = Files.readAllBytes(file);
            String fileName = StringUtils.hasText(invoice.getReceiptFileName())
                    ? invoice.getReceiptFileName()
                    : file.getFileName().toString();
            return new ArchivedReceiptDownload(fileName, pdfBytes);
        } catch (IOException e) {
            throw new IllegalStateException("Không thể đọc tệp PDF biên lai: " + e.getMessage(), e);
        }
    }

    /**
     * Renders a clean, official Vietnamese A4 PDF document from the structured receipt model.
     */
    public byte[] renderPdfBytes(ReceiptPdfModel m) {
        String xhtml = renderOfficialReceiptXhtml(m);
        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            PdfRendererBuilder builder = new PdfRendererBuilder();
            builder.useFastMode();
            registerBundledFonts(builder);
            builder.withHtmlContent(xhtml, null);
            builder.toStream(baos);
            builder.run();
            return baos.toByteArray();
        } catch (Exception e) {
            throw new IllegalStateException("Lỗi xuất tệp PDF biên lai: " + e.getMessage(), e);
        }
    }

    private void registerBundledFonts(PdfRendererBuilder builder) {
        addClasspathFont(builder, "fonts/TimesNewRoman-Regular.ttf", "VNSerif", 400, BaseRendererBuilder.FontStyle.NORMAL);
        addClasspathFont(builder, "fonts/TimesNewRoman-Bold.ttf", "VNSerif", 700, BaseRendererBuilder.FontStyle.NORMAL);
        addClasspathFont(builder, "fonts/TimesNewRoman-Italic.ttf", "VNSerif", 400, BaseRendererBuilder.FontStyle.ITALIC);
        addClasspathFont(builder, "fonts/TimesNewRoman-BoldItalic.ttf", "VNSerif", 700, BaseRendererBuilder.FontStyle.ITALIC);
        addClasspathFont(builder, "fonts/Arial-Regular.ttf", "VNSans", 400, BaseRendererBuilder.FontStyle.NORMAL);
        addClasspathFont(builder, "fonts/Arial-Bold.ttf", "VNSans", 700, BaseRendererBuilder.FontStyle.NORMAL);
    }

    private void addClasspathFont(
            PdfRendererBuilder builder,
            String classpathLocation,
            String family,
            int weight,
            BaseRendererBuilder.FontStyle style) {
        ClassPathResource res = new ClassPathResource(classpathLocation);
        if (!res.exists()) {
            log.warn("[INVOICE-PDF] Missing bundled font resource: {}", classpathLocation);
            return;
        }
        builder.useFont(() -> {
            try {
                return res.getInputStream();
            } catch (IOException e) {
                throw new RuntimeException("Cannot load font " + classpathLocation, e);
            }
        }, family, weight, style, true);
    }

    private Invoice writeAndPersistReceipt(Invoice invoice, String customerName, String receiptNumber, byte[] pdfBytes) {
        ArchivedFileMeta meta = writeUniquePdfFile(customerName, receiptNumber, pdfBytes);
        invoice.setReceiptNumber(receiptNumber);
        invoice.setReceiptFileName(meta.fileName());
        invoice.setReceiptFilePath(meta.relativeFinderPath());
        invoice.setReceiptArchivedAt(LocalDateTime.now());
        return invoiceRepository.save(invoice);
    }

    private ArchivedFileMeta writeUniquePdfFile(String customerName, String receiptNumber, byte[] pdfBytes) {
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

        // Attempt 0: clean canonical filename <HoVaTen>_<SoBienLai>_Invoice.pdf
        // Attempt 1..9: append timestamp / short UUID suffix so filenames NEVER collide on disk or in DB
        for (int attempt = 0; attempt < 10; attempt++) {
            String candidate;
            if (attempt == 0) {
                candidate = baseStem + ".pdf";
            } else if (attempt == 1) {
                candidate = baseStem + "_" + LocalDateTime.now().format(COMPACT_TIME) + ".pdf";
            } else {
                String rand = UUID.randomUUID().toString().substring(0, 6).toUpperCase(Locale.ROOT);
                candidate = baseStem + "_" + LocalDateTime.now().format(COMPACT_TIME) + "_" + rand + ".pdf";
            }

            if (filenameExistsInDb(candidate)) {
                continue;
            }
            Path target = dayDir.resolve(candidate).normalize();
            if (!target.startsWith(root)) {
                throw new IllegalArgumentException("Invalid invoice path");
            }
            try {
                Files.write(target, pdfBytes, StandardOpenOption.CREATE_NEW);
                String relFinderPath = "/invoices/" + yyyy + "/" + mm + "/" + dd + "/" + candidate;
                log.info("[INVOICE-ARCHIVE] Saved official PDF receipt: {} ({} bytes)", relFinderPath, pdfBytes.length);
                return new ArchivedFileMeta(candidate, relFinderPath);
            } catch (FileAlreadyExistsException ignored) {
                // Retry with unique suffix
            } catch (IOException e) {
                throw new IllegalStateException("Lỗi ghi file PDF biên lai vào Finder: " + e.getMessage(), e);
            }
        }
        throw new IllegalStateException("Không thể sinh tên file PDF biên lai duy nhất sau nhiều lần thử.");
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

    private Property resolveProperty(Long propertyId) {
        if (propertyId == null || propertyRepository == null) return null;
        return propertyRepository.findById(propertyId).orElse(null);
    }

    private Customer resolveCustomer(Long customerId) {
        if (customerId == null || customerRepository == null) return null;
        return customerRepository.findById(customerId).orElse(null);
    }

    private Booking resolveBooking(Long bookingId) {
        if (bookingId == null || bookingRepository == null) return null;
        return bookingRepository.findById(bookingId).orElse(null);
    }

    private Room resolveRoom(Long roomId) {
        if (roomId == null || roomRepository == null) return null;
        return roomRepository.findById(roomId).orElse(null);
    }

    private ReceiptPdfModel buildModelFromEntities(
            Invoice inv, Property property, Customer customer, Booking booking, Room room) {
        String receiptNo = StringUtils.hasText(inv.getReceiptNumber())
                ? inv.getReceiptNumber()
                : formatReceiptNumber(inv.getId());
        String bookingCode = inv.getBookingId() != null ? ("BK-" + inv.getBookingId()) : ("INV-" + inv.getId());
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
        String guestIdCard = customer != null && StringUtils.hasText(customer.getIdentityCard())
                ? customer.getIdentityCard() : "........................";
        String guestPhone = customer != null && StringUtils.hasText(customer.getPhone())
                ? customer.getPhone() : "........................";
        String guestAddr = customer != null && StringUtils.hasText(customer.getAddress())
                ? customer.getAddress()
                : (customer != null && StringUtils.hasText(customer.getEmail()) ? customer.getEmail() : "Việt Nam");

        String roomNum = StringUtils.hasText(inv.getRoomNumber())
                ? inv.getRoomNumber()
                : (room != null && StringUtils.hasText(room.getRoomNumber()) ? room.getRoomNumber() : String.valueOf(inv.getRoomId()));
        String roomType = room != null && StringUtils.hasText(room.getRoomType()) ? room.getRoomType() : "Standard";
        int nights = inv.getNightsCount() != null && inv.getNightsCount() > 0 ? inv.getNightsCount() : 1;

        BigDecimal roomCharge = nz(inv.getRoomCharge());
        BigDecimal unitPrice = nights > 0
                ? roomCharge.divide(BigDecimal.valueOf(nights), 0, RoundingMode.HALF_UP)
                : roomCharge;
        BigDecimal serviceFee = nz(inv.getServiceFee());
        BigDecimal discount = nz(inv.getDiscountAmount());
        BigDecimal deposit = nz(inv.getDepositDeducted());
        BigDecimal total = nz(inv.getTotalAmount());
        BigDecimal subTotal = roomCharge.add(serviceFee).subtract(discount).max(BigDecimal.ZERO);

        List<ServiceLine> services = parseServiceOrdersSummary(inv.getServiceOrdersSummary(), serviceFee);

        // Standard 8% VAT inclusive display for hospitality invoices when not overridden by UI
        int vatRate = 8;
        boolean vatInclusive = true;
        BigDecimal vatAmount = subTotal.multiply(BigDecimal.valueOf(vatRate))
                .divide(BigDecimal.valueOf(100 + vatRate), 0, RoundingMode.HALF_UP);

        String checkIn = booking != null && booking.getCheckInDate() != null
                ? booking.getCheckInDate().toString()
                : (StringUtils.hasText(inv.getBillingMonth()) ? inv.getBillingMonth() : LocalDate.now().toString());
        String checkOut = booking != null && booking.getCheckOutDate() != null
                ? booking.getCheckOutDate().toString()
                : (inv.getDueDate() != null ? inv.getDueDate().toString() : LocalDate.now().toString());

        String verifyCode = "SS-" + LocalDate.now().getYear() + "-" + toSafeReceiptCode(receiptNo);

        return new ReceiptPdfModel(
                receiptNo,
                bookingCode,
                verifyCode,
                sellerName,
                sellerAddr,
                sellerPhone,
                guestName,
                guestIdCard,
                guestPhone,
                guestAddr,
                roomNum,
                roomType,
                checkIn,
                checkOut,
                nights,
                unitPrice,
                roomCharge,
                services,
                discount,
                inv.getVoucherCode(),
                subTotal,
                vatRate,
                vatInclusive,
                vatAmount,
                deposit,
                total,
                numberToVietnameseWords(total.longValue()),
                formatPaymentMethod(inv.getPaymentMethod()),
                null,
                null
        );
    }

    private ReceiptPdfModel buildFallbackModel(
            Long bookingId, Property property, Customer customer, Booking booking, Room room) {
        long fallbackId = bookingId != null ? bookingId : (System.currentTimeMillis() % 1000000);
        String receiptNo = formatReceiptNumber(fallbackId);
        String bookingCode = bookingId != null ? ("BK-" + bookingId) : "BK-0000";
        BigDecimal total = booking != null && booking.getTotalAmount() != null ? booking.getTotalAmount() : BigDecimal.ZERO;
        BigDecimal deposit = booking != null && booking.getDeposit() != null ? booking.getDeposit() : BigDecimal.ZERO;
        int nights = 1;
        return new ReceiptPdfModel(
                receiptNo,
                bookingCode,
                "SS-" + LocalDate.now().getYear() + "-" + receiptNo,
                property != null && StringUtils.hasText(property.getName()) ? property.getName().toUpperCase(Locale.ROOT) : "CÔNG TY TNHH LƯU TRÚ SMARTSTAY HOSPITALITY",
                property != null && StringUtils.hasText(property.getAddress()) ? property.getAddress() : "Việt Nam",
                property != null && StringUtils.hasText(property.getPhone()) ? property.getPhone() : "0912 345 678",
                customer != null && StringUtils.hasText(customer.getFullName()) ? customer.getFullName() : "Khách vãng lai",
                customer != null && StringUtils.hasText(customer.getIdentityCard()) ? customer.getIdentityCard() : "........................",
                customer != null && StringUtils.hasText(customer.getPhone()) ? customer.getPhone() : "........................",
                customer != null && StringUtils.hasText(customer.getAddress()) ? customer.getAddress() : "Việt Nam",
                room != null && StringUtils.hasText(room.getRoomNumber()) ? room.getRoomNumber() : "101",
                room != null && StringUtils.hasText(room.getRoomType()) ? room.getRoomType() : "Standard",
                booking != null && booking.getCheckInDate() != null ? booking.getCheckInDate().toString() : LocalDate.now().toString(),
                booking != null && booking.getCheckOutDate() != null ? booking.getCheckOutDate().toString() : LocalDate.now().toString(),
                nights,
                total,
                total,
                Collections.emptyList(),
                BigDecimal.ZERO,
                null,
                total,
                8,
                true,
                BigDecimal.ZERO,
                deposit,
                total.subtract(deposit).max(BigDecimal.ZERO),
                numberToVietnameseWords(total.subtract(deposit).max(BigDecimal.ZERO).longValue()),
                formatPaymentMethod(null),
                null,
                null
        );
    }

    @SuppressWarnings("unchecked")
    private ReceiptPdfModel mergeUiPayload(ReceiptPdfModel base, Map<String, Object> p) {
        String receiptNo = firstNonBlank(asString(p.get("receiptNumber")), base.receiptNumber());
        String bookingCode = firstNonBlank(asString(p.get("bookingCode")), base.bookingCode());
        String verifyCode = firstNonBlank(asString(p.get("verificationCode")), base.verificationCode());
        String sellerName = firstNonBlank(asString(p.get("propertyName")), base.sellerName()).toUpperCase(Locale.ROOT);
        String sellerAddr = firstNonBlank(asString(p.get("propertyAddress")), base.sellerAddress());
        String sellerPhone = firstNonBlank(asString(p.get("propertyPhone")), base.sellerPhone());

        String guestName = firstNonBlank(asString(p.get("customerName")), base.guestName());
        String guestId = firstNonBlank(asString(p.get("customerIdentityCard")), base.guestIdentityCard());
        String guestPhone = firstNonBlank(asString(p.get("customerPhone")), base.guestPhone());
        String guestAddr = firstNonBlank(asString(p.get("customerAddress")), base.guestAddress());

        String roomNum = firstNonBlank(asString(p.get("roomNumber")), base.roomNumber());
        String roomType = firstNonBlank(asString(p.get("roomType")), base.roomType());
        String checkIn = firstNonBlank(asString(p.get("checkInDate")), base.checkInDate());
        String checkOut = firstNonBlank(asString(p.get("checkOutDate")), base.checkOutDate());
        int nights = asInt(p.get("nightsCount"), base.nightsCount());
        if (nights <= 0) nights = 1;

        BigDecimal totalRoom = asBigDecimal(p.get("totalRoomCharge"), base.roomCharge());
        BigDecimal unitPrice = asBigDecimal(p.get("unitPrice"),
                nights > 0 ? totalRoom.divide(BigDecimal.valueOf(nights), 0, RoundingMode.HALF_UP) : totalRoom);

        List<ServiceLine> services = base.services();
        Object rawServices = p.get("servicesUsed");
        if (rawServices instanceof List<?> list) {
            List<ServiceLine> parsed = new ArrayList<>();
            for (Object o : list) {
                if (o instanceof Map<?, ?> sm) {
                    String itemName = firstNonBlank(asString(sm.get("itemName")), "Dịch vụ bổ sung");
                    int qty = Math.max(1, asInt(sm.get("quantity"), 1));
                    BigDecimal up = asBigDecimal(sm.get("unitPrice"), BigDecimal.ZERO);
                    BigDecimal tp = asBigDecimal(sm.get("totalPrice"), up.multiply(BigDecimal.valueOf(qty)));
                    parsed.add(new ServiceLine(itemName, "Phần", qty, up, tp));
                }
            }
            services = parsed;
        }

        BigDecimal discount = asBigDecimal(p.get("discountAmount"), base.discountAmount());
        String voucherCode = firstNonBlank(asString(p.get("voucherCode")), base.voucherCode());
        BigDecimal servicesSum = services.stream().map(ServiceLine::totalPrice).reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal subTotal = asBigDecimal(p.get("subTotalAmount"),
                totalRoom.add(servicesSum).subtract(discount).max(BigDecimal.ZERO));

        int vatRate = asInt(p.get("vatRate"), base.vatRate());
        boolean vatInclusive = p.get("vatInclusive") instanceof Boolean b ? b : base.vatInclusive();
        BigDecimal vatAmount = asBigDecimal(p.get("vatAmount"), base.vatAmount());
        BigDecimal deposit = asBigDecimal(p.get("depositPaid"), base.depositPaid());
        BigDecimal finalTotal = asBigDecimal(p.get("finalTotalDue"), base.finalTotalDue());

        String words = firstNonBlank(asString(p.get("amountInWords")), numberToVietnameseWords(finalTotal.longValue()));
        String payMethod = StringUtils.hasText(asString(p.get("paymentMethod")))
                ? formatPaymentMethod(asString(p.get("paymentMethod")))
                : base.paymentMethodText();

        String guestSig = sanitizeDataImageUrl(asString(p.get("guestSignatureImage")));
        String cashierSig = sanitizeDataImageUrl(asString(p.get("cashierSignatureImage")));

        return new ReceiptPdfModel(
                receiptNo, bookingCode, verifyCode,
                sellerName, sellerAddr, sellerPhone,
                guestName, guestId, guestPhone, guestAddr,
                roomNum, roomType, checkIn, checkOut, nights,
                unitPrice, totalRoom, services,
                discount, voucherCode, subTotal,
                vatRate, vatInclusive, vatAmount,
                deposit, finalTotal, words, payMethod,
                guestSig, cashierSig
        );
    }

    private String renderOfficialReceiptXhtml(ReceiptPdfModel m) {
        LocalDateTime now = LocalDateTime.now();
        String dateVn = now.format(DATE_VN);
        String timeVn = now.format(TIME_VN);
        String dateSentence = String.format("Ngày %02d tháng %02d năm %d",
                now.getDayOfMonth(), now.getMonthValue(), now.getYear());

        StringBuilder serviceRows = new StringBuilder();
        if (m.services() != null && !m.services().isEmpty()) {
            int idx = 2;
            for (ServiceLine s : m.services()) {
                serviceRows.append("<tr>")
                        .append("<td class=\"tc mono\">").append(idx++).append("</td>")
                        .append("<td>").append(esc(s.itemName())).append("</td>")
                        .append("<td class=\"tc\">").append(esc(s.unit())).append("</td>")
                        .append("<td class=\"tc mono\">").append(s.quantity()).append("</td>")
                        .append("<td class=\"tr mono\">").append(fmtVnd(s.unitPrice())).append("</td>")
                        .append("<td class=\"tr mono\">").append(fmtVnd(s.totalPrice())).append("</td>")
                        .append("</tr>");
            }
        } else {
            serviceRows.append("<tr class=\"filler\"><td>&#160;</td><td>&#160;</td><td>&#160;</td><td>&#160;</td><td>&#160;</td><td>&#160;</td></tr>");
        }

        String discountRow = m.discountAmount() != null && m.discountAmount().compareTo(BigDecimal.ZERO) > 0
                ? "<tr><td class=\"tc\">&#160;</td><td class=\"italic\">Chiết khấu khuyến mãi (Mã: "
                    + esc(StringUtils.hasText(m.voucherCode()) ? m.voucherCode() : "PROMO")
                    + ")</td><td>&#160;</td><td>&#160;</td><td>&#160;</td><td class=\"tr mono\">-"
                    + fmtVnd(m.discountAmount()) + "</td></tr>"
                : "";

        String depositRow = m.depositPaid() != null && m.depositPaid().compareTo(BigDecimal.ZERO) > 0
                ? "<tr><td colspan=\"5\" class=\"tr\">Đã thanh toán trước / Đặt cọc:</td><td class=\"tr mono\">-"
                    + fmtVnd(m.depositPaid()) + "</td></tr>"
                : "";

        String guestSigHtml = m.guestSignatureDataUrl() != null
                ? "<div class=\"sig-slot\"><img class=\"sig-img\" src=\"" + m.guestSignatureDataUrl() + "\" alt=\"Guest Signature\"/></div>"
                : "<div class=\"sig-slot\">&#160;</div>";

        String cashierSigHtml = m.cashierSignatureDataUrl() != null
                ? "<div class=\"sig-slot\"><img class=\"sig-img\" src=\"" + m.cashierSignatureDataUrl() + "\" alt=\"Cashier Signature\"/></div>"
                : "<div class=\"esign\">"
                    + "<div class=\"esign-t\">Xác nhận đã thu đủ</div>"
                    + "<div class=\"esign-l\">Cơ sở: <strong>" + esc(m.sellerName()) + "</strong></div>"
                    + "<div class=\"esign-l\">Thời điểm: " + esc(timeVn) + "</div>"
                    + "</div>";

        String vatNote = m.vatInclusive() ? "Đã bao gồm trong đơn giá" : "Chưa bao gồm trong đơn giá";

        return "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
                + "<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Strict//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd\">\n"
                + "<html xmlns=\"http://www.w3.org/1999/xhtml\" lang=\"vi\">\n"
                + "<head>\n"
                + "  <meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\"/>\n"
                + "  <title>Biên Lai Thanh Toán " + esc(m.receiptNumber()) + "</title>\n"
                + "  <style type=\"text/css\">\n"
                + "    @page { size: A4 portrait; margin: 12mm 13mm; }\n"
                + "    body { font-family: 'VNSerif', serif; color: #111827; font-size: 11.5pt; line-height: 1.4; margin: 0; padding: 0; }\n"
                + "    .frame { border: 1.5px solid #1e293b; padding: 16px 20px 14px 20px; }\n"
                + "    .bold { font-weight: 700; }\n"
                + "    .italic { font-style: italic; }\n"
                + "    .tc { text-align: center; }\n"
                + "    .tr { text-align: right; }\n"
                + "    .tl { text-align: left; }\n"
                + "    .mono { font-family: 'VNSans', sans-serif; }\n"
                + "    table.layout { width: 100%; border-collapse: collapse; }\n"
                + "    table.layout td { border: none; padding: 0; vertical-align: top; }\n"
                + "    .header-box { border-bottom: 1px solid #1e293b; padding-bottom: 10px; }\n"
                + "    .seller-name { font-size: 12.5pt; font-weight: 700; color: #0f172a; margin-bottom: 3px; }\n"
                + "    .seller-line { font-size: 10.2pt; color: #1f2937; margin-bottom: 1px; }\n"
                + "    table.serial { width: 100%; border-collapse: collapse; font-size: 10.2pt; }\n"
                + "    table.serial td { border: none; padding: 1.5px 0; }\n"
                + "    .serial-no { color: #991b1b; font-weight: 700; font-family: 'VNSans', sans-serif; font-size: 10.8pt; }\n"
                + "    .title-box { text-align: center; padding: 12px 0 9px 0; border-bottom: 1px solid #cbd5e1; }\n"
                + "    .title-main { font-size: 15.5pt; font-weight: 700; color: #0f172a; letter-spacing: 0.4px; }\n"
                + "    .title-sub { font-size: 10pt; font-style: italic; color: #374151; margin-top: 2px; }\n"
                + "    .title-date { font-size: 10.5pt; font-style: italic; color: #111827; margin-top: 3px; }\n"
                + "    .title-code { font-size: 9.2pt; color: #4b5563; margin-top: 2px; }\n"
                + "    .buyer-box { padding: 8px 0 10px 0; }\n"
                + "    table.buyer { width: 100%; border-collapse: collapse; font-size: 9.8pt; }\n"
                + "    table.buyer td { border: none; padding: 2.5px 0; vertical-align: baseline; }\n"
                + "    .blbl { color: #374151; white-space: nowrap; padding-right: 5px; }\n"
                + "    .bval { border-bottom: 1px dotted #94a3b8; color: #111827; }\n"
                + "    .nw { white-space: nowrap; }\n"
                + "    table.items { width: 100%; border-collapse: collapse; font-size: 10.2pt; margin-top: 4px; }\n"
                + "    table.items th, table.items td { border: 1px solid #1e293b; padding: 5px 6px; vertical-align: middle; }\n"
                + "    table.items thead tr.hmain th { background-color: #f8fafc; font-weight: 700; text-align: center; font-size: 10pt; }\n"
                + "    table.items thead tr.hnums th { background-color: #f8fafc; font-style: italic; font-weight: 400; text-align: center; font-size: 9pt; color: #374151; padding: 3px 4px; }\n"
                + "    .item-note { font-size: 9pt; font-style: italic; color: #4b5563; margin-top: 2px; }\n"
                + "    .vat-note { font-size: 9pt; font-style: italic; color: #4b5563; }\n"
                + "    tr.filler td { height: 22px; }\n"
                + "    tr.grand td { background-color: #f8fafc; font-size: 11pt; font-weight: 700; }\n"
                + "    tr.words td { font-size: 10.4pt; padding: 6px 7px; }\n"
                + "    table.sigs { width: 100%; border-collapse: collapse; margin-top: 18px; text-align: center; }\n"
                + "    table.sigs td { border: none; width: 50%; vertical-align: top; padding: 0 10px; }\n"
                + "    .sig-role { font-size: 10.8pt; font-weight: 700; color: #0f172a; }\n"
                + "    .sig-hint { font-size: 9.2pt; font-style: italic; color: #4b5563; margin-bottom: 6px; }\n"
                + "    .sig-slot { height: 64px; text-align: center; padding-top: 4px; }\n"
                + "    .sig-img { max-height: 54px; max-width: 190px; }\n"
                + "    .sig-person { font-size: 10.5pt; font-weight: 700; color: #0f172a; margin-top: 4px; }\n"
                + "    .esign { border: 1px solid #16a34a; background-color: #f0fdf4; padding: 6px 9px; text-align: left; font-family: 'VNSans', sans-serif; color: #14532d; width: 215px; margin: 4px auto 4px auto; }\n"
                + "    .esign-t { font-size: 8.8pt; font-weight: 700; color: #15803d; margin-bottom: 2px; }\n"
                + "    .esign-l { font-size: 8.2pt; line-height: 1.35; }\n"
                + "    .footer { margin-top: 18px; padding-top: 7px; border-top: 1px solid #cbd5e1; text-align: center; font-size: 9pt; font-style: italic; color: #4b5563; }\n"
                + "    .footer-sub { font-style: normal; font-size: 8.2pt; color: #6b7280; margin-top: 2px; }\n"
                + "  </style>\n"
                + "</head>\n"
                + "<body>\n"
                + "  <div class=\"frame\">\n"
                + "    <div class=\"header-box\">\n"
                + "      <table class=\"layout\">\n"
                + "        <tr>\n"
                + "          <td style=\"width: 64%; padding-right: 12px;\">\n"
                + "            <div class=\"seller-name\">" + esc(m.sellerName()) + "</div>\n"
                + "            <div class=\"seller-line\"><strong>Mã số thuế:</strong> <span class=\"mono\">0108992345-001</span></div>\n"
                + "            <div class=\"seller-line\"><strong>Địa chỉ:</strong> " + esc(m.sellerAddress()) + "</div>\n"
                + "            <div class=\"seller-line\"><strong>Điện thoại:</strong> <span class=\"mono\">" + esc(m.sellerPhone()) + "</span></div>\n"
                + "          </td>\n"
                + "          <td style=\"width: 36%;\">\n"
                + "            <table class=\"serial\">\n"
                + "              <tr><td>Số biên lai:</td><td class=\"tr serial-no\">" + esc(m.receiptNumber()) + "</td></tr>\n"
                + "              <tr><td>Mã đặt phòng:</td><td class=\"tr mono bold\">" + esc(m.bookingCode()) + "</td></tr>\n"
                + "              <tr><td>Ngày lập:</td><td class=\"tr mono bold\">" + esc(dateVn) + "</td></tr>\n"
                + "            </table>\n"
                + "          </td>\n"
                + "        </tr>\n"
                + "      </table>\n"
                + "    </div>\n"
                + "    <div class=\"title-box\">\n"
                + "      <div class=\"title-main\">BIÊN LAI THANH TOÁN DỊCH VỤ LƯU TRÚ</div>\n"
                + "      <div class=\"title-sub\">(Guest Folio &amp; Official Payment Receipt)</div>\n"
                + "      <div class=\"title-date\">" + esc(dateSentence) + "</div>\n"
                + "      <div class=\"title-code\">Mã đối soát: <span class=\"mono\">" + esc(m.verificationCode()) + "</span></div>\n"
                + "    </div>\n"
                + "    <div class=\"buyer-box\">\n"
                + "      <table class=\"buyer\">\n"
                + "        <tr>\n"
                + "          <td class=\"blbl\" style=\"width: 22%;\">Họ tên khách hàng:</td>\n"
                + "          <td class=\"bval bold\" colspan=\"3\">" + esc(m.guestName().toUpperCase(Locale.ROOT)) + "</td>\n"
                + "        </tr>\n"
                + "        <tr>\n"
                + "          <td class=\"blbl\">CCCD / Hộ chiếu:</td>\n"
                + "          <td class=\"bval mono\" style=\"width: 30%;\">" + esc(m.guestIdentityCard()) + "</td>\n"
                + "          <td class=\"blbl\" style=\"width: 18%; padding-left: 12px;\">Số điện thoại:</td>\n"
                + "          <td class=\"bval mono\" style=\"width: 30%;\">" + esc(m.guestPhone()) + "</td>\n"
                + "        </tr>\n"
                + "        <tr>\n"
                + "          <td class=\"blbl\">Địa chỉ / Email:</td>\n"
                + "          <td class=\"bval\" colspan=\"3\">" + esc(m.guestAddress()) + "</td>\n"
                + "        </tr>\n"
                + "        <tr>\n"
                + "          <td class=\"blbl\">Phòng lưu trú:</td>\n"
                + "          <td class=\"bval\"><strong>Phòng " + esc(m.roomNumber()) + "</strong> (" + esc(m.roomType()) + ")</td>\n"
                + "          <td class=\"blbl\" style=\"padding-left: 12px;\">Thời gian ở:</td>\n"
                + "          <td class=\"bval mono\">" + esc(m.checkInDate()) + " – " + esc(m.checkOutDate()) + " (" + m.nightsCount() + " đêm)</td>\n"
                + "        </tr>\n"
                + "        <tr>\n"
                + "          <td class=\"blbl\">Hình thức TT:</td>\n"
                + "          <td class=\"bval\">" + esc(m.paymentMethodText()) + "</td>\n"
                + "          <td class=\"blbl\" style=\"padding-left: 12px;\">Trạng thái:</td>\n"
                + "          <td class=\"bval bold\">Đã thanh toán (" + esc(dateVn) + ")</td>\n"
                + "        </tr>\n"
                + "      </table>\n"
                + "    </div>\n"
                + "    <table class=\"items\">\n"
                + "      <thead>\n"
                + "        <tr class=\"hmain\">\n"
                + "          <th style=\"width: 6%;\">STT</th>\n"
                + "          <th style=\"width: 41%;\">Tên hàng hóa, dịch vụ</th>\n"
                + "          <th style=\"width: 9%;\">ĐVT</th>\n"
                + "          <th style=\"width: 8%;\">SL</th>\n"
                + "          <th style=\"width: 17%;\">Đơn giá (VND)</th>\n"
                + "          <th style=\"width: 19%;\">Thành tiền (VND)</th>\n"
                + "        </tr>\n"
                + "        <tr class=\"hnums\">\n"
                + "          <th>(1)</th><th>(2)</th><th>(3)</th><th>(4)</th><th>(5)</th><th>(6) = (4) × (5)</th>\n"
                + "        </tr>\n"
                + "      </thead>\n"
                + "      <tbody>\n"
                + "        <tr>\n"
                + "          <td class=\"tc mono\">1</td>\n"
                + "          <td>\n"
                + "            <div>Tiền thuê phòng lưu trú #" + esc(m.roomNumber()) + " (" + esc(m.roomType()) + ")</div>\n"
                + "            <div class=\"item-note\">Từ ngày " + esc(m.checkInDate()) + " đến ngày " + esc(m.checkOutDate()) + "</div>\n"
                + "          </td>\n"
                + "          <td class=\"tc\">Đêm</td>\n"
                + "          <td class=\"tc mono\">" + m.nightsCount() + "</td>\n"
                + "          <td class=\"tr mono\">" + fmtVnd(m.unitPrice()) + "</td>\n"
                + "          <td class=\"tr mono\">" + fmtVnd(m.roomCharge()) + "</td>\n"
                + "        </tr>\n"
                + serviceRows
                + discountRow
                + "        <tr>\n"
                + "          <td colspan=\"5\" class=\"tr\">Cộng tiền hàng hóa, dịch vụ:</td>\n"
                + "          <td class=\"tr mono bold\">" + fmtVnd(m.subTotalAmount()) + "</td>\n"
                + "        </tr>\n"
                + "        <tr>\n"
                + "          <td colspan=\"2\" class=\"tl\">Thuế suất GTGT: <strong>" + m.vatRate() + "%</strong> <span class=\"vat-note\">(" + vatNote + ")</span></td>\n"
                + "          <td colspan=\"3\" class=\"tr\">Tiền thuế GTGT:</td>\n"
                + "          <td class=\"tr mono bold\">" + fmtVnd(m.vatAmount()) + "</td>\n"
                + "        </tr>\n"
                + depositRow
                + "        <tr class=\"grand\">\n"
                + "          <td colspan=\"5\" class=\"tr\">Tổng cộng tiền thanh toán:</td>\n"
                + "          <td class=\"tr mono nw\">" + fmtVnd(m.finalTotalDue()) + " VND</td>\n"
                + "        </tr>\n"
                + "        <tr class=\"words\">\n"
                + "          <td colspan=\"6\">Số tiền viết bằng chữ: <strong class=\"italic\">" + esc(m.amountInWords()) + "</strong></td>\n"
                + "        </tr>\n"
                + "      </tbody>\n"
                + "    </table>\n"
                + "    <table class=\"sigs\">\n"
                + "      <tr>\n"
                + "        <td>\n"
                + "          <div class=\"sig-role\">Khách hàng</div>\n"
                + "          <div class=\"sig-hint\">(Ký, ghi rõ họ, tên)</div>\n"
                + guestSigHtml + "\n"
                + "          <div class=\"sig-person\">" + esc(m.guestName()) + "</div>\n"
                + "        </td>\n"
                + "        <td>\n"
                + "          <div class=\"sig-role\">Thu ngân / Đại diện cơ sở</div>\n"
                + "          <div class=\"sig-hint\">(Ký, ghi rõ họ, tên)</div>\n"
                + cashierSigHtml + "\n"
                + "          <div class=\"sig-person\">Bộ phận Lễ tân / Thu ngân</div>\n"
                + "        </td>\n"
                + "      </tr>\n"
                + "    </table>\n"
                + "    <div class=\"footer\">\n"
                + "      <div>(Biên lai có giá trị xác nhận thanh toán lưu trú — Quý khách cần xuất Hóa đơn GTGT doanh nghiệp vui lòng liên hệ quầy lễ tân)</div>\n"
                + "      <div class=\"footer-sub\">Phát hành bởi Hệ thống SmartStay PMS · Thời điểm lưu kho PDF: " + esc(timeVn) + "</div>\n"
                + "    </div>\n"
                + "  </div>\n"
                + "</body>\n"
                + "</html>";
    }

    public static String numberToVietnameseWords(long amount) {
        if (amount == 0) return "Không đồng chẵn.";
        boolean negative = amount < 0;
        long n = Math.abs(amount);
        String[] units = {"", "nghìn", "triệu", "tỷ", "nghìn tỷ", "triệu tỷ"};
        List<String> parts = new ArrayList<>();
        int unitIdx = 0;
        while (n > 0 && unitIdx < units.length) {
            int triple = (int) (n % 1000);
            n /= 1000;
            if (triple > 0) {
                String block = readThreeDigits(triple, n > 0);
                if (!units[unitIdx].isEmpty()) {
                    parts.add(0, block + " " + units[unitIdx]);
                } else {
                    parts.add(0, block);
                }
            }
            unitIdx++;
        }
        String joined = String.join(" ", parts).trim().replaceAll("\\s+", " ");
        if (joined.isEmpty()) return "Không đồng chẵn.";
        String prefix = negative ? "Âm " : "";
        String sentence = prefix + Character.toUpperCase(joined.charAt(0)) + joined.substring(1) + " đồng chẵn.";
        return sentence;
    }

    private static String readThreeDigits(int num, boolean full) {
        String[] digits = {"không", "một", "hai", "ba", "bốn", "năm", "sáu", "bảy", "tám", "chín"};
        int hundred = num / 100;
        int ten = (num % 100) / 10;
        int one = num % 10;
        StringBuilder sb = new StringBuilder();
        if (hundred > 0 || full) {
            sb.append(digits[hundred]).append(" trăm");
        }
        if (ten > 1) {
            if (sb.length() > 0) sb.append(" ");
            sb.append(digits[ten]).append(" mươi");
            if (one == 1) sb.append(" mốt");
            else if (one == 4) sb.append(" tư");
            else if (one == 5) sb.append(" lăm");
            else if (one > 0) sb.append(" ").append(digits[one]);
        } else if (ten == 1) {
            if (sb.length() > 0) sb.append(" ");
            sb.append("mười");
            if (one == 5) sb.append(" lăm");
            else if (one > 0) sb.append(" ").append(digits[one]);
        } else if (one > 0) {
            if (sb.length() > 0) sb.append(" lẻ ");
            sb.append(digits[one]);
        }
        return sb.toString().trim();
    }

    private static final Pattern SERVICE_ITEM_WITH_QTY = Pattern.compile(
            "^(.*?)\\s*(?:\\(\\s*[x×](\\d+)\\s*\\)|[x×](\\d+))\\s*:\\s*([0-9.,]+)\\s*(?:đ|d|vnd|vnđ)?\\s*$",
            Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE);
    private static final Pattern SERVICE_ITEM_PRICE_ONLY = Pattern.compile(
            "^(.*?)\\s*:\\s*([0-9.,]+)\\s*(?:đ|d|vnd|vnđ)?\\s*$",
            Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE);

    /**
     * Parses semicolon-separated serviceOrdersSummary strings such as:
     *   "Giặt Ủi Nhanh (Lấy trong ngày) (x1): 50000đ; Bia Heineken Silver (x2): 70000đ"
     * into individual accounting table rows (STT 2, STT 3, ...) with exact quantity, unit price, and line total.
     */
    public static List<ServiceLine> parseServiceOrdersSummary(String summary, BigDecimal totalServiceFee) {
        List<ServiceLine> lines = new ArrayList<>();
        BigDecimal fee = nz(totalServiceFee);

        if (StringUtils.hasText(summary)) {
            String trimmed = summary.trim();
            String lower = trimmed.toLowerCase(Locale.ROOT);
            if (!lower.contains("không sử dụng dịch vụ")) {
                String[] tokens = trimmed.split("[;\\n|]+");
                for (String raw : tokens) {
                    String token = raw.trim();
                    if (token.isEmpty()) continue;

                    var mQty = SERVICE_ITEM_WITH_QTY.matcher(token);
                    if (mQty.matches()) {
                        String name = mQty.group(1).trim();
                        String qtyStr = mQty.group(2) != null ? mQty.group(2) : mQty.group(3);
                        int qty = Math.max(1, Integer.parseInt(qtyStr));
                        BigDecimal lineTotal = parseVndDigits(mQty.group(4));
                        BigDecimal unitPrice = qty > 0
                                ? lineTotal.divide(BigDecimal.valueOf(qty), 0, RoundingMode.HALF_UP)
                                : lineTotal;
                        lines.add(new ServiceLine(name.isEmpty() ? "Dịch vụ bổ sung" : name, "Phần", qty, unitPrice, lineTotal));
                        continue;
                    }

                    var mPrice = SERVICE_ITEM_PRICE_ONLY.matcher(token);
                    if (mPrice.matches()) {
                        String name = mPrice.group(1).trim();
                        BigDecimal lineTotal = parseVndDigits(mPrice.group(2));
                        lines.add(new ServiceLine(name.isEmpty() ? "Dịch vụ bổ sung" : name, "Phần", 1, lineTotal, lineTotal));
                    }
                }
            }
        }

        if (lines.isEmpty() && fee.compareTo(BigDecimal.ZERO) > 0) {
            lines.add(new ServiceLine("Dịch vụ bổ sung / Minibar", "Gói", 1, fee, fee));
        } else if (!lines.isEmpty() && fee.compareTo(BigDecimal.ZERO) > 0) {
            BigDecimal parsedSum = lines.stream().map(ServiceLine::totalPrice).reduce(BigDecimal.ZERO, BigDecimal::add);
            BigDecimal diff = fee.subtract(parsedSum);
            if (diff.compareTo(BigDecimal.ZERO) > 0) {
                lines.add(new ServiceLine("Phụ thu / Dịch vụ bổ sung khác", "Gói", 1, diff, diff));
            }
        }
        return lines;
    }

    private static BigDecimal parseVndDigits(String raw) {
        if (!StringUtils.hasText(raw)) return BigDecimal.ZERO;
        String digits = raw.replaceAll("[^0-9]", "");
        if (digits.isEmpty()) return BigDecimal.ZERO;
        return new BigDecimal(digits);
    }

    private static String formatPaymentMethod(String method) {
        if (!StringUtils.hasText(method)) return "Chuyển khoản Ngân Hàng / VietQR Online";
        return switch (method.trim().toUpperCase(Locale.ROOT)) {
            case "CASH" -> "Tiền mặt tại quầy lễ tân";
            case "PREPAID_ONLINE" -> "Đã thanh toán trước Online";
            case "VNPAY" -> "Thanh toán trực tuyến VNPAY";
            case "MOMO" -> "Ví điện tử MoMo Online";
            case "CREDIT_CARD" -> "Thẻ thanh toán Quốc tế Online";
            case "BANK_TRANSFER" -> "Chuyển khoản Ngân Hàng / VietQR Online";
            default -> method.trim();
        };
    }

    private static String sanitizeDataImageUrl(String raw) {
        if (!StringUtils.hasText(raw)) return null;
        String trimmed = raw.trim();
        if (trimmed.length() > 2_000_000) return null;
        return SAFE_DATA_IMAGE_URL.matcher(trimmed).matches() ? trimmed : null;
    }

    private static BigDecimal nz(BigDecimal v) {
        return v != null ? v : BigDecimal.ZERO;
    }

    private static String firstNonBlank(String primary, String fallback) {
        return StringUtils.hasText(primary) ? primary.trim() : (fallback != null ? fallback : "");
    }

    private static String asString(Object o) {
        return o != null ? o.toString() : null;
    }

    private static Long asLong(Object o) {
        if (o instanceof Number n) return n.longValue();
        if (o instanceof String s && StringUtils.hasText(s)) {
            try { return Long.parseLong(s.trim()); } catch (NumberFormatException ignored) {}
        }
        return null;
    }

    private static int asInt(Object o, int fallback) {
        if (o instanceof Number n) return n.intValue();
        if (o instanceof String s && StringUtils.hasText(s)) {
            try { return Integer.parseInt(s.trim()); } catch (NumberFormatException ignored) {}
        }
        return fallback;
    }

    private static BigDecimal asBigDecimal(Object o, BigDecimal fallback) {
        if (o instanceof BigDecimal bd) return bd;
        if (o instanceof Number n) return BigDecimal.valueOf(n.doubleValue());
        if (o instanceof String s && StringUtils.hasText(s)) {
            try { return new BigDecimal(s.trim()); } catch (NumberFormatException ignored) {}
        }
        return fallback != null ? fallback : BigDecimal.ZERO;
    }

    private String fmtVnd(BigDecimal v) {
        DecimalFormatSymbols syms = new DecimalFormatSymbols(Locale.US);
        syms.setGroupingSeparator(',');
        return new DecimalFormat("#,##0", syms).format(v != null ? v : BigDecimal.ZERO);
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public record ServiceLine(String itemName, String unit, int quantity, BigDecimal unitPrice, BigDecimal totalPrice) {}

    public record ReceiptPdfModel(
            String receiptNumber,
            String bookingCode,
            String verificationCode,
            String sellerName,
            String sellerAddress,
            String sellerPhone,
            String guestName,
            String guestIdentityCard,
            String guestPhone,
            String guestAddress,
            String roomNumber,
            String roomType,
            String checkInDate,
            String checkOutDate,
            int nightsCount,
            BigDecimal unitPrice,
            BigDecimal roomCharge,
            List<ServiceLine> services,
            BigDecimal discountAmount,
            String voucherCode,
            BigDecimal subTotalAmount,
            int vatRate,
            boolean vatInclusive,
            BigDecimal vatAmount,
            BigDecimal depositPaid,
            BigDecimal finalTotalDue,
            String amountInWords,
            String paymentMethodText,
            String guestSignatureDataUrl,
            String cashierSignatureDataUrl
    ) {}

    private record ArchivedFileMeta(String fileName, String relativeFinderPath) {}
}
