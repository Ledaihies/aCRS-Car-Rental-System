package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

/** Iter2: quy tắc quản lý bảo dưỡng xe (định kỳ / đột xuất, BR-64). */
class MaintenanceRulesTest {

    private static final LocalDate TODAY = LocalDate.of(2026, 10, 13);

    @Test
    void typeCombinesCategoryAndDescription() {
        assertEquals("Định kỳ: Thay dầu, lọc gió", MaintenanceRules.buildType("Định kỳ", "  Thay dầu,   lọc gió "));
        assertTrue(MaintenanceRules.isUrgent(MaintenanceRules.buildType("Đột xuất", "Thay lốp bị thủng")));
        assertFalse(MaintenanceRules.isUrgent("Định kỳ: Thay dầu"));
    }

    @Test
    void invalidCategoryOrDescriptionRejected() {
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.buildType("Khác", "Thay dầu"));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.buildType("Định kỳ", "ab"));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.buildType("Định kỳ", "x".repeat(81)));
    }

    @Test
    void cannotStartWhileRentedReservedOrActiveContract() {
        IllegalStateException rented = assertThrows(IllegalStateException.class,
                () -> MaintenanceRules.ensureCanStart("Rented", false));
        assertTrue(rented.getMessage().contains("BR-64"));
        assertThrows(IllegalStateException.class, () -> MaintenanceRules.ensureCanStart("Reserved", false));
        assertThrows(IllegalStateException.class, () -> MaintenanceRules.ensureCanStart("Available", true));
        assertThrows(IllegalStateException.class, () -> MaintenanceRules.ensureCanStart("Deleted", false));
    }

    @Test
    void canStartFromAvailableOrMaintenance() {
        assertDoesNotThrow(() -> MaintenanceRules.ensureCanStart("Available", false));

        assertDoesNotThrow(() -> MaintenanceRules.ensureCanStart("Maintenance", false));
    }

    @Test
    void plannedDateMustBeTodayOrLaterWithinOneYear() {
        assertDoesNotThrow(() -> MaintenanceRules.validatePlannedDate(TODAY, TODAY));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.validatePlannedDate(TODAY.minusDays(1), TODAY));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.validatePlannedDate(TODAY.plusYears(1).plusDays(1), TODAY));
    }

    @Test
    void completionValidatesOdoAndDate() {
        assertDoesNotThrow(() -> MaintenanceRules.validateCompletion(15000, 15020, 20020, TODAY, TODAY));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.validateCompletion(15000, 14999, 20000, TODAY, TODAY));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.validateCompletion(15000, 15000, 15000, TODAY, TODAY));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.validateCompletion(15000, 15000, 70001, TODAY, TODAY));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.validateCompletion(15000, 15000, 20000, TODAY.plusDays(1), TODAY));
    }

    @Test
    void urgentJobKeepsUpcomingPeriodicMilestone() {
        assertEquals(20000, MaintenanceRules.urgentNextDue(18000, 20000));
        assertEquals(28000, MaintenanceRules.urgentNextDue(18000, 17500));
        assertEquals(28000, MaintenanceRules.urgentNextDue(18000, null));
    }

    @Test
    void numbersAcceptThousandSeparators() {
        assertEquals(15000, MaintenanceRules.parseOdo("15.000", "ODO"));
        assertEquals(new BigDecimal("1500000"), MaintenanceRules.parseCost("1,500,000"));
        assertEquals(BigDecimal.ZERO, MaintenanceRules.parseCost(""));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.parseOdo("-5", "ODO"));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.parseCost("12.5k"));
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.parseInterval("100"));
        assertEquals(10000, MaintenanceRules.parseInterval("10000"));
    }

    @Test
    void invalidDateRejected() {
        assertThrows(IllegalArgumentException.class, () -> MaintenanceRules.parseDate("13/10/2026", "Ngày"));
        assertEquals(TODAY, MaintenanceRules.parseDate("2026-10-13", "Ngày"));
    }

    @Test
    void calculateNextDueDateByTimeAddsSixMonths() {
        LocalDate serviceDate = LocalDate.of(2026, 5, 15);
        LocalDate expectedNext = LocalDate.of(2026, 11, 15);
        assertEquals(expectedNext, MaintenanceRules.calculateNextDueDateByTime(serviceDate));
        assertNull(MaintenanceRules.calculateNextDueDateByTime(null));
    }
}
