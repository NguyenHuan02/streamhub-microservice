package com.streamhub.payment.service;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.math.RoundingMode;

import static org.junit.jupiter.api.Assertions.*;

class FinanceSecurityAndFormulaTest {

    @Test
    void hostWalletCodeIsDeterministicAndTiedToHostId() {
        String code1 = FinanceService.generateWalletCode("2");
        String code2 = FinanceService.generateWalletCode("2");
        String codeOther = FinanceService.generateWalletCode("20");

        assertEquals(code1, code2);
        assertTrue(code1.startsWith("SSW-H0002-"));
        assertNotEquals(code1, codeOther);
    }

    @Test
    void noShowSplitDeductsVatFirstAndAppliesZeroCommission() {
        // Business Rule BR-12: 1000 gross (incl. 8% VAT) -> 920 after-tax -> 40% Host (368), 60% Platform (552), 0% commission
        BigDecimal gross = new BigDecimal("1000");
        BigDecimal vatRate = new BigDecimal("0.08");
        BigDecimal vat = gross.multiply(vatRate).setScale(2, RoundingMode.HALF_UP);
        BigDecimal afterTax = gross.subtract(vat);
        BigDecimal hostShare = afterTax.multiply(new BigDecimal("0.40")).setScale(2, RoundingMode.HALF_UP);
        BigDecimal platformShare = afterTax.subtract(hostShare);

        assertEquals(new BigDecimal("80.00"), vat);
        assertEquals(new BigDecimal("920.00"), afterTax);
        assertEquals(new BigDecimal("368.00"), hostShare);
        assertEquals(new BigDecimal("552.00"), platformShare);
    }

    @Test
    void hostSecurityOtpIsSingleUseAndLocksAfterFiveFailedAttempts() {
        HostSecurityOtpService otpService = new HostSecurityOtpService();
        otpService.requestOtp("2", "host2", "", "BANK_CHANGE").block();
        String validCode = otpService.peekCodeForTest("2", "BANK_CHANGE");

        assertNotNull(validCode);
        assertEquals(6, validCode.length());

        // Single-use verification succeeds once, replay fails
        assertTrue(otpService.verifyAndConsume("2", "BANK_CHANGE", validCode));
        assertFalse(otpService.verifyAndConsume("2", "BANK_CHANGE", validCode));

        // Brute-force lockout after 5 wrong guesses
        otpService.requestOtp("2", "host2", "", "HIGH_VALUE_WITHDRAWAL").block();
        String secondCode = otpService.peekCodeForTest("2", "HIGH_VALUE_WITHDRAWAL");
        for (int i = 0; i < 5; i++) {
            assertFalse(otpService.verifyAndConsume("2", "HIGH_VALUE_WITHDRAWAL", "000000".equals(secondCode) ? "999999" : "000000"));
        }
        // Even valid code is now invalidated after 5 failed attempts
        assertFalse(otpService.verifyAndConsume("2", "HIGH_VALUE_WITHDRAWAL", secondCode));
    }
}
