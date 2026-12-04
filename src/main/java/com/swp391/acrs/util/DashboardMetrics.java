package com.swp391.acrs.util;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Iter2 - UC44 Manager Dashboard Executive Summary.
 * Các phép tính thuần (không truy cập DB) để dễ kiểm thử.
 */
public final class DashboardMetrics {

    public static final DateTimeFormatter MONTH_KEY = DateTimeFormatter.ofPattern("yyyy-MM");
    private static final DateTimeFormatter MONTH_LABEL = DateTimeFormatter.ofPattern("MM/yyyy");

    private DashboardMetrics() {
    }

    /**
     * Gom số xe theo trạng thái: Total bỏ xe Deleted; Active bỏ thêm Inactive (xe có thể khai thác).
     */
    public static Map<String, Integer> fleet(Map<String, Integer> byStatus) {
        int total = 0;
        int active = 0;
        if (byStatus != null) {
            for (Map.Entry<String, Integer> e : byStatus.entrySet()) {
                int n = e.getValue() == null ? 0 : e.getValue();
                if ("Deleted".equals(e.getKey())) continue;
                total += n;
                if (!"Inactive".equals(e.getKey())) active += n;
            }
        }
        Map<String, Integer> result = new LinkedHashMap<>();
        result.put("total", total);
        result.put("active", active);
        result.put("rented", count(byStatus, "Rented"));
        result.put("available", count(byStatus, "Available"));
        result.put("maintenance", count(byStatus, "Maintenance"));
        result.put("inactive", count(byStatus, "Inactive"));
        return result;
    }

    /** Tỷ lệ lấp đầy đội xe (%) = xe đang thuê / xe đang khai thác, làm tròn half-up. */
    public static int occupancyPercent(int rented, int active) {
        if (active <= 0 || rented <= 0) return 0;
        int pct = BigDecimal.valueOf(rented * 100L)
                .divide(BigDecimal.valueOf(active), 0, RoundingMode.HALF_UP).intValue();
        return Math.min(pct, 100);
    }

    /**
     * Iter3 - BR-68: Tính lợi nhuận ròng sau khi khấu trừ chi phí bảo dưỡng.
     * Net Profit = max(0, GMV - MaintenanceCost).
     */
    public static double calculateNetProfit(double gmv, double maintenanceCost) {
        return Math.max(0.0, gmv - Math.max(0.0, maintenanceCost));
    }

    /**
     * Dựng Map lợi nhuận ròng từng tháng từ Map GMV và Map chi phí bảo dưỡng (BR-68).
     */
    public static Map<Integer, Double> calculateMonthlyNetProfit(Map<Integer, Double> monthlyGMV, Map<Integer, Double> monthlyMaintenance) {
        Map<Integer, Double> result = new LinkedHashMap<>();
        if (monthlyGMV != null) {
            for (Map.Entry<Integer, Double> entry : monthlyGMV.entrySet()) {
                int month = entry.getKey();
                double gmv = entry.getValue() != null ? entry.getValue() : 0.0;
                double maint = (monthlyMaintenance != null && monthlyMaintenance.get(month) != null) ? monthlyMaintenance.get(month) : 0.0;
                result.put(month, calculateNetProfit(gmv, maint));
            }
        }
        return result;
    }

    /**
     * Dựng chuỗi doanh thu {@code months} tháng gần nhất (kết thúc ở {@code current}), tháng không có
     * dữ liệu = 0. Mỗi phần tử gồm key, label, amount và percent (chiều cao cột so với tháng cao nhất).
     */
    public static List<Map<String, Object>> monthlySeries(Map<String, BigDecimal> byMonth, YearMonth current, int months) {
        List<Map<String, Object>> series = new ArrayList<>();
        if (current == null || months <= 0) return series;
        BigDecimal max = BigDecimal.ZERO;
        for (int i = months - 1; i >= 0; i--) {
            YearMonth ym = current.minusMonths(i);
            String key = ym.format(MONTH_KEY);
            BigDecimal amount = byMonth == null ? null : byMonth.get(key);
            if (amount == null || amount.signum() < 0) amount = BigDecimal.ZERO;
            if (amount.compareTo(max) > 0) max = amount;
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("key", key);
            row.put("label", ym.format(MONTH_LABEL));
            row.put("amount", amount);
            series.add(row);
        }
        for (Map<String, Object> row : series) {
            BigDecimal amount = (BigDecimal) row.get("amount");
            int pct = max.signum() == 0 ? 0
                    : amount.multiply(BigDecimal.valueOf(100)).divide(max, 0, RoundingMode.HALF_UP).intValue();
            row.put("percent", pct);
        }
        return series;
    }

    /** Cộng an toàn hai giá trị tiền có thể null. */
    public static BigDecimal sum(BigDecimal a, BigDecimal b) {
        return (a == null ? BigDecimal.ZERO : a).add(b == null ? BigDecimal.ZERO : b);
    }

    private static int count(Map<String, Integer> byStatus, String status) {
        if (byStatus == null) return 0;
        Integer n = byStatus.get(status);
        return n == null ? 0 : n;
    }
}
