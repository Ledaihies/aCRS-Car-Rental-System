package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

public class FintechPayoutServiceTest {

    @Test
    public void testZeroOrNegativeRefundAmountReturnsFailure() {
        FintechPayoutService.PayoutResult resZero = FintechPayoutService.processAutoRefund(
                999, BigDecimal.ZERO, "Vietcombank", "123456789", "NGUYEN VAN A"
        );
        assertNotNull(resZero);
        assertFalse(resZero.isSuccess(), "Zero refund amount should fail");

        FintechPayoutService.PayoutResult resNeg = FintechPayoutService.processAutoRefund(
                999, BigDecimal.valueOf(-1000), "Vietcombank", "123456789", "NGUYEN VAN A"
        );
        assertNotNull(resNeg);
        assertFalse(resNeg.isSuccess(), "Negative refund amount should fail");
    }

    @Test
    public void testPayoutResultModel() {
        FintechPayoutService.PayoutResult result = new FintechPayoutService.PayoutResult(
                true,
                "VNP_PAYOUT_20261016_120000_1234",
                BigDecimal.valueOf(3500000),
                "Techcombank",
                "190368889999",
                "TRAN VAN BINH",
                "Thành công"
        );

        assertTrue(result.isSuccess());
        assertEquals("VNP_PAYOUT_20261016_120000_1234", result.getTransactionRef());
        assertEquals(BigDecimal.valueOf(3500000), result.getAmount());
        assertEquals("Techcombank", result.getBankName());
        assertEquals("190368889999", result.getAccountNumber());
        assertEquals("TRAN VAN BINH", result.getAccountHolder());
        assertEquals("Thành công", result.getMessage());
    }

    @Test
    public void testToBankCode() {
        assertEquals("VCB", FintechPayoutService.toBankCode("Ngân hàng Ngoại Thương Việt Nam"));
        assertEquals("VCB", FintechPayoutService.toBankCode("Vietcombank"));
        assertEquals("TCB", FintechPayoutService.toBankCode("Techcombank"));
        assertEquals("MB", FintechPayoutService.toBankCode("Ngân hàng Quân đội MBBank"));
        assertEquals("BIDV", FintechPayoutService.toBankCode("Ngân hàng Đầu tư và Phát triển Việt Nam"));
        assertEquals("CTG", FintechPayoutService.toBankCode("Vietinbank"));
        assertEquals("AGRIBANK", FintechPayoutService.toBankCode("Ngân hàng Nông nghiệp"));
        
        // Random long custom name shouldn't exceed 20 characters
        String longBank = FintechPayoutService.toBankCode("A Very Long Custom International Commercial Bank");
        assertNotNull(longBank);
        assertTrue(longBank.length() <= 20, "Bank code must not exceed 20 characters");
    }
}
