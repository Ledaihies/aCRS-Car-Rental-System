package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.YearMonth;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

/** UC44 - số liệu tổng quan cho Manager Dashboard. */
class DashboardMetricsTest {

    @Test
    void fleetExcludesDeletedAndInactiveFromActive() {
        Map<String, Integer> byStatus = new HashMap<>();
        byStatus.put("Available", 5);
        byStatus.put("Rented", 3);
        byStatus.put("Maintenance", 1);
        byStatus.put("Inactive", 1);
        byStatus.put("Deleted", 4);
        Map<String, Integer> fleet = DashboardMetrics.fleet(byStatus);
        assertEquals(10, fleet.get("total"));
        assertEquals(9, fleet.get("active"));
        assertEquals(3, fleet.get("rented"));
        assertEquals(5, fleet.get("available"));
        assertEquals(1, fleet.get("maintenance"));
        assertEquals(1, fleet.get("inactive"));
    }

    @Test
    void fleetHandlesEmptyOrNull() {
        Map<String, Integer> fleet = DashboardMetrics.fleet(null);
        assertEquals(0, fleet.get("total"));
        assertEquals(0, fleet.get("rented"));
    }

    @Test
    void occupancyIsRoundedHalfUp() {
        assertEquals(17, DashboardMetrics.occupancyPercent(1, 6));
        assertEquals(33, DashboardMetrics.occupancyPercent(1, 3));
        assertEquals(67, DashboardMetrics.occupancyPercent(2, 3));
        assertEquals(100, DashboardMetrics.occupancyPercent(4, 4));
    }

    @Test
    void occupancyIsZeroWithoutActiveFleet() {
        assertEquals(0, DashboardMetrics.occupancyPercent(0, 0));
        assertEquals(0, DashboardMetrics.occupancyPercent(2, 0));
        assertEquals(0, DashboardMetrics.occupancyPercent(0, 5));
    }

    @Test
    void monthlySeriesFillsMissingMonthsAndScalesBars() {
        Map<String, BigDecimal> data = new HashMap<>();
        data.put("2026-08", new BigDecimal("2000000"));
        data.put("2026-10", new BigDecimal("4000000"));
        List<Map<String, Object>> series = DashboardMetrics.monthlySeries(data, YearMonth.of(2026, 10), 6);
        assertEquals(6, series.size());
        assertEquals("2026-05", series.get(0).get("key"));
        assertEquals("10/2026", series.get(5).get("label"));
        assertEquals(BigDecimal.ZERO, series.get(0).get("amount"));
        assertEquals(0, series.get(0).get("percent"));
        assertEquals(50, series.get(3).get("percent"));
        assertEquals(100, series.get(5).get("percent"));
    }

    @Test
    void monthlySeriesCrossesYearBoundary() {
        List<Map<String, Object>> series = DashboardMetrics.monthlySeries(Map.of(), YearMonth.of(2027, 2), 6);
        assertEquals("2026-09", series.get(0).get("key"));
        assertEquals("2027-02", series.get(5).get("key"));
        assertTrue(series.stream().allMatch(m -> (int) m.get("percent") == 0));
    }

    @Test
    void sumTreatsNullAsZero() {
        assertEquals(new BigDecimal("5"), DashboardMetrics.sum(null, new BigDecimal("5")));
        assertEquals(BigDecimal.ZERO, DashboardMetrics.sum(null, null));
    }
}
