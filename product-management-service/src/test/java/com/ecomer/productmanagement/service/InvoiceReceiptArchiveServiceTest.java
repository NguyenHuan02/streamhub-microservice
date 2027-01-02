package com.ecomer.productmanagement.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class InvoiceReceiptArchiveServiceTest {

    @Test
    void formatsVietnameseNameAndReceiptNumberCleanly() {
        assertEquals("PhamThuTrang", InvoiceReceiptArchiveService.toSafeNameToken("Phạm Thu Trang"));
        assertEquals("NguyenVanDat", InvoiceReceiptArchiveService.toSafeNameToken("Nguyễn Văn Đạt"));
        assertEquals("BL-00000042", InvoiceReceiptArchiveService.formatReceiptNumber(42L));
        assertEquals("BL-00000042", InvoiceReceiptArchiveService.toSafeReceiptCode("BL-00000042"));
    }
}
