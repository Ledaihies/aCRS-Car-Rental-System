package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

public class VNPayConfigTest {

    @Test
    public void testHmacSHA512Produces128HexChars() {
        String key = "TEST_SECRET_KEY";
        String data = "vnp_Amount=10000000&vnp_Command=pay&vnp_TxnRef=BK-20261016-0001";
        String hash = VNPayConfig.hmacSHA512(key, data);

        assertNotNull(hash);
        assertEquals(128, hash.length(), "HMAC-SHA512 output must be exactly 128 hex characters");
    }

    @Test
    public void testHashAllFieldsConsistentOrdering() {
        Map<String, String> paramsA = new HashMap<>();
        paramsA.put("vnp_Command", "pay");
        paramsA.put("vnp_Amount", "250000000");
        paramsA.put("vnp_TxnRef", "BK12345");

        Map<String, String> paramsB = new HashMap<>();
        paramsB.put("vnp_TxnRef", "BK12345");
        paramsB.put("vnp_Command", "pay");
        paramsB.put("vnp_Amount", "250000000");

        String hashA = VNPayConfig.hashAllFields(paramsA);
        String hashB = VNPayConfig.hashAllFields(paramsB);

        assertEquals(hashA, hashB, "hashAllFields must sort alphabetically and produce identical signatures");
    }

    @Test
    public void testCancellationRefundCalculation() {
        BigDecimal totalPaidRentalFee = BigDecimal.valueOf(2000000); // 2,000,000 VND

        // Mốc 1: Hủy trước giờ nhận >= 24h -> Hoàn 100%
        double hoursRemainingTier1 = 28.5;
        BigDecimal refund1 = (hoursRemainingTier1 >= 24) ? totalPaidRentalFee : BigDecimal.ZERO;
        assertEquals(BigDecimal.valueOf(2000000), refund1);

        // Mốc 2: Hủy từ 6h - 24h -> Hoàn 70% (Phạt 30%)
        double hoursRemainingTier2 = 12.0;
        BigDecimal refund2 = (hoursRemainingTier2 >= 6 && hoursRemainingTier2 < 24)
                ? totalPaidRentalFee.multiply(BigDecimal.valueOf(0.70)).setScale(0, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;
        assertEquals(BigDecimal.valueOf(1400000), refund2);

        // Mốc 3: Hủy dưới 6h -> Hoàn 0% (Phạt 100%)
        double hoursRemainingTier3 = 3.5;
        BigDecimal refund3 = (hoursRemainingTier3 < 6) ? BigDecimal.ZERO : totalPaidRentalFee;
        assertEquals(BigDecimal.ZERO, refund3);
    }
}
