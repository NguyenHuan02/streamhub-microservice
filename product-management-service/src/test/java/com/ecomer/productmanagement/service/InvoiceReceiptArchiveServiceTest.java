package com.ecomer.productmanagement.service;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class InvoiceReceiptArchiveServiceTest {

    @Test
    void formatsVietnameseNameAndReceiptNumberCleanly() {
        assertEquals("PhamThuTrang", InvoiceReceiptArchiveService.toSafeNameToken("Phạm Thu Trang"));
        assertEquals("NguyenVanDat", InvoiceReceiptArchiveService.toSafeNameToken("Nguyễn Văn Đạt"));
        assertEquals("BL-00000042", InvoiceReceiptArchiveService.formatReceiptNumber(42L));
        assertEquals("BL-00000042", InvoiceReceiptArchiveService.toSafeReceiptCode("BL-00000042"));
        assertEquals("Một triệu năm trăm nghìn đồng chẵn.",
                InvoiceReceiptArchiveService.numberToVietnameseWords(1_500_000L));
    }

    @Test
    void splitsServiceOrdersSummaryIntoSeparateTableRows() {
        String raw = "Giặt Ủi Nhanh (Lấy trong ngày) (x1): 50000đ; Bia Heineken Silver (x2): 70000đ";
        var rows = InvoiceReceiptArchiveService.parseServiceOrdersSummary(raw, BigDecimal.valueOf(120_000));
        assertEquals(2, rows.size());

        assertEquals("Giặt Ủi Nhanh (Lấy trong ngày)", rows.get(0).itemName());
        assertEquals(1, rows.get(0).quantity());
        assertEquals(BigDecimal.valueOf(50_000), rows.get(0).unitPrice());
        assertEquals(BigDecimal.valueOf(50_000), rows.get(0).totalPrice());

        assertEquals("Bia Heineken Silver", rows.get(1).itemName());
        assertEquals(2, rows.get(1).quantity());
        assertEquals(BigDecimal.valueOf(35_000), rows.get(1).unitPrice());
        assertEquals(BigDecimal.valueOf(70_000), rows.get(1).totalPrice());
    }

    @Test
    void rendersRealA4VietnamesePdfBytes() {
        InvoiceReceiptArchiveService service = new InvoiceReceiptArchiveService(
                null, null, null, null, null, null);
        var model = new InvoiceReceiptArchiveService.ReceiptPdfModel(
                "BL-00000035",
                "BK-42",
                "SS-2027-BL-00000035",
                "KHÁCH SẠN BIỂN XANH ĐÀ NẴNG",
                "120 Bạch Đằng, Quận Hải Châu, TP. Đà Nẵng",
                "0912 345 678",
                "Phạm Thu Trang",
                "048198001234",
                "0905123456",
                "Đà Nẵng, Việt Nam",
                "302",
                "Deluxe Sea View",
                "2027-01-01",
                "2027-01-02",
                1,
                BigDecimal.valueOf(1_500_000),
                BigDecimal.valueOf(1_500_000),
                List.of(new InvoiceReceiptArchiveService.ServiceLine(
                        "Nước suối & Café sáng", "Phần", 2, BigDecimal.valueOf(50_000), BigDecimal.valueOf(100_000))),
                BigDecimal.ZERO,
                null,
                BigDecimal.valueOf(1_600_000),
                8,
                true,
                BigDecimal.valueOf(118_519),
                BigDecimal.valueOf(500_000),
                BigDecimal.valueOf(1_100_000),
                InvoiceReceiptArchiveService.numberToVietnameseWords(1_100_000L),
                "Chuyển khoản Ngân Hàng / VietQR Online",
                null,
                null
        );

        byte[] pdf = service.renderPdfBytes(model);
        assertNotNull(pdf);
        assertTrue(pdf.length > 5_000, "Generated PDF should contain embedded Vietnamese fonts & content");
        String header = new String(pdf, 0, 5, StandardCharsets.US_ASCII);
        assertEquals("%PDF-", header, "Output must be a real PDF file starting with %PDF-");
    }
}
