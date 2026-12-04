package com.swp391.acrs.util;

import org.junit.jupiter.api.RepeatedTest;
import org.junit.jupiter.api.Test;

import java.security.SecureRandom;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/** UC58: Manager quản lý tài khoản Staff, phân ca làm việc (Ca sáng / Ca tối / Ca đêm) và bãi xe (BR-67). */
class StaffAccountRulesTest {

    private static final List<String> STATIONS = List.of("Bãi Xe Số 1 - Mỹ Đình", "Bãi Xe Số 2 - Hoàn Kiếm");

    @Test
    void managerCanOnlyLockOrActivate() {
        assertDoesNotThrow(() -> StaffAccountRules.validateStatus("Active"));
        assertDoesNotThrow(() -> StaffAccountRules.validateStatus("Locked"));
        assertThrows(IllegalArgumentException.class, () -> StaffAccountRules.validateStatus("Inactive"));
        assertThrows(IllegalArgumentException.class, () -> StaffAccountRules.validateStatus(null));
    }

    @Test
    void validWorkShiftsAreAccepted() {
        assertEquals("Ca sáng", StaffAccountRules.normalizeWorkShift("Ca sáng"));
        assertEquals("Ca tối", StaffAccountRules.normalizeWorkShift("Ca tối"));
        assertEquals("Ca đêm", StaffAccountRules.normalizeWorkShift("Ca đêm"));
        assertEquals("Ca sáng", StaffAccountRules.normalizeWorkShift("  Ca sáng  "));
        assertEquals("Ca tối", StaffAccountRules.normalizeWorkShift("  Ca tối  "));
        assertEquals("Ca đêm", StaffAccountRules.normalizeWorkShift("  Ca đêm  "));
    }

    @Test
    void emptyOrNullWorkShiftDefaultsToMorningShift() {
        assertEquals("Ca sáng", StaffAccountRules.normalizeWorkShift(null));
        assertEquals("Ca sáng", StaffAccountRules.normalizeWorkShift(""));
        assertEquals("Ca sáng", StaffAccountRules.normalizeWorkShift("   "));
    }

    @Test
    void invalidWorkShiftIsRejected() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> StaffAccountRules.normalizeWorkShift("Ca gãy"));
        assertTrue(e.getMessage().contains("Ca làm việc không hợp lệ"));
    }

    @Test
    void stationsAreTrimmedAndDeduplicated() {
        List<String> result = StaffAccountRules.normalizeStations(
                new String[]{" Bãi Xe Số 1 - Mỹ Đình ", "Bãi Xe Số 1 - Mỹ Đình", "", "Bãi Xe Số 2 - Hoàn Kiếm"}, STATIONS);
        assertEquals(STATIONS, result);
    }

    @Test
    void noStationSelectedMeansAllStations() {
        assertTrue(StaffAccountRules.normalizeStations(null, STATIONS).isEmpty());
        assertTrue(StaffAccountRules.normalizeStations(new String[0], STATIONS).isEmpty());
    }

    @Test
    void unknownStationIsRejected() {
        IllegalArgumentException e = assertThrows(IllegalArgumentException.class,
                () -> StaffAccountRules.normalizeStations(new String[]{"Bãi giả mạo"}, STATIONS));
        assertTrue(e.getMessage().contains("Bãi giả mạo"));
    }

    @RepeatedTest(20)
    void tempPasswordSatisfiesPasswordPolicy() {
        String password = StaffAccountRules.generateTempPassword(new SecureRandom());
        assertEquals(10, password.length());
        assertDoesNotThrow(() -> AdminUserRules.validatePassword(password));
        assertFalse(password.matches(".*[0O1lI].*"), "Không dùng ký tự dễ nhầm");
    }
}
