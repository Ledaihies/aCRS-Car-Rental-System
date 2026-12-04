package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

/** UC56/UC57 - quy tắc bảng giá theo mẫu xe và chính sách thuê (BR-65, BR-66). */
class PricingRulesTest {

    private static final LocalDate TODAY = LocalDate.of(2026, 10, 13);
    private static final BigDecimal MIN = PricingRules.DEFAULT_MIN_DAILY;

    private static BigDecimal vnd(long v) {
        return BigDecimal.valueOf(v);
    }

    @Test
    void parseMoneyAcceptsThousandSeparators() {
        assertEquals(vnd(1500000), PricingRules.parseMoney("1.500.000", "Giá"));
        assertEquals(vnd(1500000), PricingRules.parseMoney(" 1,500,000 ", "Giá"));
        assertEquals(vnd(0), PricingRules.parseMoney("0", "Giá"));
    }

    @Test
    void parseMoneyRejectsInvalidInput() {
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseMoney("", "Giá"));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseMoney(null, "Giá"));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseMoney("-100", "Giá"));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseMoney("12abc", "Giá"));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseMoney("1234567890123", "Giá"));
    }

    @Test
    void parseIntEnforcesRange() {
        assertEquals(4, PricingRules.parseInt("4", "Số giờ", 1, 72));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseInt("0", "Số giờ", 1, 72));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseInt("73", "Số giờ", 1, 72));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.parseInt("1.5", "Số giờ", 1, 72));
    }

    @Test
    void validPriceIsAccepted() {
        assertDoesNotThrow(() -> PricingRules.validatePrice(vnd(800000), vnd(120000), vnd(100000), vnd(200000),
                MIN, TODAY.plusMonths(6), TODAY));
    }

    @Test
    void dailyPriceBelowMinimumIsRejected() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(99999), vnd(10000), vnd(0), vnd(0), MIN, TODAY.plusDays(1), TODAY));
        assertTrue(e.getMessage().contains("BR-65"));
        assertTrue(e.getMessage().contains("100.000đ"));
    }

    @Test
    void configuredMinimumIsRespected() {
        BigDecimal min = vnd(300000);
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(250000), vnd(50000), vnd(0), vnd(0), min, TODAY.plusDays(1), TODAY));
        assertDoesNotThrow(() -> PricingRules.validatePrice(vnd(300000), vnd(50000), vnd(0), vnd(0), min, TODAY.plusDays(1), TODAY));
    }

    @Test
    void hourlyPriceMustBePositiveAndNotAboveDaily() {
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(0), vnd(0), vnd(0), MIN, TODAY.plusDays(1), TODAY));
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(500001), vnd(0), vnd(0), MIN, TODAY.plusDays(1), TODAY));
    }

    @Test
    void surchargeCannotExceedDailyPrice() {
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(80000), vnd(600000), vnd(0), MIN, TODAY.plusDays(1), TODAY));
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(80000), vnd(0), vnd(600000), MIN, TODAY.plusDays(1), TODAY));
    }

    @Test
    void effectiveToMustBeInFutureWithinFiveYears() {
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(80000), vnd(0), vnd(0), MIN, TODAY, TODAY));
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(80000), vnd(0), vnd(0), MIN, null, TODAY));
        assertThrows(IllegalArgumentException.class,
                () -> PricingRules.validatePrice(vnd(500000), vnd(80000), vnd(0), vnd(0), MIN, TODAY.plusYears(5).plusDays(1), TODAY));
        assertDoesNotThrow(() -> PricingRules.validatePrice(vnd(500000), vnd(80000), vnd(0), vnd(0), MIN, TODAY.plusYears(5), TODAY));
    }

    @Test
    void policyNameIsNormalized() {
        assertEquals("Chính sách Cuối tuần", PricingRules.policyName("  Chính   sách  Cuối tuần "));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.policyName("A"));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.policyName("x".repeat(101)));
    }

    @Test
    void cancellationRulesAreMandatory() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class, () -> PricingRules.cancellationRules("ngắn"));
        assertTrue(e.getMessage().contains("BR-66"));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.cancellationRules("x".repeat(1001)));
        assertEquals("Hủy trước 24h hoàn 100% cọc.", PricingRules.cancellationRules("  Hủy trước 24h hoàn 100% cọc. "));
    }

    @Test
    void policyMoneyLimits() {
        assertDoesNotThrow(() -> PricingRules.validatePolicyMoney(vnd(5000000), vnd(100000)));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.validatePolicyMoney(vnd(500000001), vnd(0)));
        assertThrows(IllegalArgumentException.class, () -> PricingRules.validatePolicyMoney(vnd(0), vnd(100000001)));
    }

    @Test
    void minDailyFallsBackToDefault() {
        assertEquals(MIN, PricingRules.minDailyFromConfig(null));
        assertEquals(MIN, PricingRules.minDailyFromConfig("abc"));
        assertEquals(MIN, PricingRules.minDailyFromConfig("50000"));
        assertEquals(vnd(200000), PricingRules.minDailyFromConfig("200.000"));
    }

    @Test
    void testLateReturnFee_CalculationRules() {
        java.util.Date scheduledEnd = new java.util.Date(1700000000000L); // base time
        
        // 1. Trả đúng hạn hoặc trước hạn -> 0 VNĐ, 0 giờ
        java.util.Date onTime = new java.util.Date(1700000000000L);
        java.util.Date earlyTime = new java.util.Date(1700000000000L - 1000 * 60 * 30);
        assertEquals(BigDecimal.ZERO, PricingRules.calculateLateReturnFee(scheduledEnd, onTime, vnd(120000)));
        assertEquals(BigDecimal.ZERO, PricingRules.calculateLateReturnFee(scheduledEnd, earlyTime, vnd(120000)));
        assertEquals(0, PricingRules.calculateLateHours(scheduledEnd, onTime));
        assertEquals(0, PricingRules.calculateLateHours(scheduledEnd, earlyTime));

        // 2. Trễ 15 phút -> tính 1 giờ (làm tròn lên), nhân đơn giá giờ của xe
        java.util.Date late15Mins = new java.util.Date(1700000000000L + 1000 * 60 * 15);
        assertEquals(1, PricingRules.calculateLateHours(scheduledEnd, late15Mins));
        assertEquals(vnd(120000), PricingRules.calculateLateReturnFee(scheduledEnd, late15Mins, vnd(120000)));

        // 3. Trễ 2 giờ 5 phút -> tính 3 giờ
        java.util.Date late2Hours5Mins = new java.util.Date(1700000000000L + 1000 * 60 * 125);
        assertEquals(3, PricingRules.calculateLateHours(scheduledEnd, late2Hours5Mins));
        assertEquals(vnd(360000), PricingRules.calculateLateReturnFee(scheduledEnd, late2Hours5Mins, vnd(120000)));

        // 4. Trễ 7 giờ (vượt 5 giờ cũ) -> tính đủ 7 giờ x giá thuê giờ, không chặn trần
        java.util.Date late7Hours = new java.util.Date(1700000000000L + 1000 * 60 * 60 * 7);
        assertEquals(7, PricingRules.calculateLateHours(scheduledEnd, late7Hours));
        assertEquals(vnd(1050000), PricingRules.calculateLateReturnFee(scheduledEnd, late7Hours, vnd(150000)));

        // 5. Kiểm tra note diễn giải
        String note = PricingRules.getLateReturnFeeNote(scheduledEnd, late2Hours5Mins, vnd(120000));
        assertTrue(note.contains("3 giờ") && note.contains("120.000đ/h") && note.contains("360.000đ"), 
                "Note giải trình phải thể hiện đúng số giờ và công thức nhân giá giờ");
    }
}
