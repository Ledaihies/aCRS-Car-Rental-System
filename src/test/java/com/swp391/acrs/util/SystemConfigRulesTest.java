package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

/** UC64/UC65: chỉ tham số trong danh sách trắng mới được sửa và giá trị phải hợp lệ. */
class SystemConfigRulesTest {

    @Test
    void unknownKeyIsNotEditable() {
        assertFalse(SystemConfigRules.isEditable("DROP_TABLE"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("DROP_TABLE", "1"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate(null, "1"));
    }

    @Test
    void existingSeedKeysAreEditable() {
        for (String key : new String[]{"BUFFER_HOURS_BETWEEN_RENTALS", "DEPOSIT_TRAFFIC_FINE_HOLD_DAYS",
                "HOLD_TIMEOUT_MINUTES", "VNPay_TMN_CODE"}) {
            assertTrue(SystemConfigRules.isEditable(key), key);
        }
    }

    @Test
    void integerRangesAreEnforced() {
        assertEquals("2", SystemConfigRules.validate("BUFFER_HOURS_BETWEEN_RENTALS", " 2 "));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("BUFFER_HOURS_BETWEEN_RENTALS", "-1"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("BUFFER_HOURS_BETWEEN_RENTALS", "25"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("HOLD_TIMEOUT_MINUTES", "abc"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("DEPOSIT_TRAFFIC_FINE_HOLD_DAYS", "0"));
    }

    @Test
    void emptyValueIsRejected() {
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("HOLD_TIMEOUT_MINUTES", "  "));
    }

    @Test
    void minDailyPriceRespectsBr65AndAcceptsThousandSeparators() {
        assertEquals("150000", SystemConfigRules.validate("MIN_DAILY_RENTAL_PRICE", "150.000"));
        assertEquals("150000", SystemConfigRules.validate("MIN_DAILY_RENTAL_PRICE", "150,000"));
        assertEquals("100000", SystemConfigRules.validate("MIN_DAILY_RENTAL_PRICE", "100000"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("MIN_DAILY_RENTAL_PRICE", "99999"));
        // Dấu thập phân không được hiểu nhầm thành phân cách hàng nghìn
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("MIN_DAILY_RENTAL_PRICE", "100000.50"));
    }

    @Test
    void merchantCodeMustBeAlphanumeric() {
        assertEquals("CARRENT01", SystemConfigRules.validate("VNPay_TMN_CODE", "CARRENT01"));
        assertThrows(IllegalArgumentException.class, () -> SystemConfigRules.validate("VNPay_TMN_CODE", "CAR RENT;--"));
    }
}
