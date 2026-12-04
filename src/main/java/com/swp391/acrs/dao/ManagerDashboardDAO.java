package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.YearMonth;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Iter2 - UC44 Manager Dashboard Executive Summary.
 * Doanh thu tạm tính của một booking = RentalAmount + DeliveryFee + tổng phụ phí (ExtraCharges),
 * chỉ tính booking đã nhận xe (InProgress) hoặc đã hoàn tất (Completed), theo tháng của PickupDateTime.
 */
public class ManagerDashboardDAO extends DBContext {

    private static final String REVENUE_EXPR = "(b.RentalAmount + b.DeliveryFee + ISNULL(ec.Extra, 0))";
    /** Tổng phụ phí theo booking (SQL Server không cho SUM trên subquery lồng). */
    private static final String BOOKINGS_WITH_EXTRA = "FROM Bookings b LEFT JOIN (SELECT BookingId, SUM(Amount) AS Extra "
            + "FROM ExtraCharges GROUP BY BookingId) ec ON ec.BookingId = b.BookingId ";

    /** Số xe theo VehicleStatus (gồm cả Deleted/Inactive; lọc ở DashboardMetrics). */
    public Map<String, Integer> vehicleStatusCounts() throws Exception {
        Map<String, Integer> result = new LinkedHashMap<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT VehicleStatus, COUNT(*) AS Total FROM Vehicles GROUP BY VehicleStatus");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) result.put(rs.getString("VehicleStatus"), rs.getInt("Total"));
        }
        return result;
    }

    /** Doanh thu tạm tính trong tháng, tách Completed / InProgress và số hợp đồng tương ứng. */
    public Map<String, Object> monthRevenue(YearMonth month) throws Exception {
        String sql = "SELECT "
                + "SUM(CASE WHEN b.BookingStatus = 'Completed' THEN " + REVENUE_EXPR + " ELSE 0 END) AS CompletedAmount, "
                + "SUM(CASE WHEN b.BookingStatus = 'InProgress' THEN " + REVENUE_EXPR + " ELSE 0 END) AS InProgressAmount, "
                + "SUM(CASE WHEN b.BookingStatus = 'Completed' THEN 1 ELSE 0 END) AS CompletedCount, "
                + "SUM(CASE WHEN b.BookingStatus = 'InProgress' THEN 1 ELSE 0 END) AS InProgressCount "
                + BOOKINGS_WITH_EXTRA + "WHERE b.BookingStatus IN ('Completed', 'InProgress') "
                + "AND b.PickupDateTime >= ? AND b.PickupDateTime < ?";
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("completedAmount", BigDecimal.ZERO);
        result.put("inProgressAmount", BigDecimal.ZERO);
        result.put("completedCount", 0);
        result.put("inProgressCount", 0);
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTimestamp(1, Timestamp.valueOf(month.atDay(1).atStartOfDay()));
            ps.setTimestamp(2, Timestamp.valueOf(month.plusMonths(1).atDay(1).atStartOfDay()));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    result.put("completedAmount", nz(rs.getBigDecimal("CompletedAmount")));
                    result.put("inProgressAmount", nz(rs.getBigDecimal("InProgressAmount")));
                    result.put("completedCount", rs.getInt("CompletedCount"));
                    result.put("inProgressCount", rs.getInt("InProgressCount"));
                }
            }
        }
        return result;
    }

    /** Doanh thu tạm tính theo tháng (key yyyy-MM) từ tháng {@code from} tới hết tháng {@code to}. */
    public Map<String, BigDecimal> revenueByMonth(YearMonth from, YearMonth to) throws Exception {
        String sql = "SELECT FORMAT(b.PickupDateTime, 'yyyy-MM') AS MonthKey, SUM(" + REVENUE_EXPR + ") AS Amount "
                + BOOKINGS_WITH_EXTRA + "WHERE b.BookingStatus IN ('Completed', 'InProgress') "
                + "AND b.PickupDateTime >= ? AND b.PickupDateTime < ? "
                + "GROUP BY FORMAT(b.PickupDateTime, 'yyyy-MM')";
        Map<String, BigDecimal> result = new LinkedHashMap<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setTimestamp(1, Timestamp.valueOf(from.atDay(1).atStartOfDay()));
            ps.setTimestamp(2, Timestamp.valueOf(to.plusMonths(1).atDay(1).atStartOfDay()));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) result.put(rs.getString("MonthKey"), nz(rs.getBigDecimal("Amount")));
            }
        }
        return result;
    }

    /** Sự cố / hư hỏng đang chờ Manager duyệt. */
    public int pendingIncidents() throws Exception {
        return count("SELECT COUNT(*) FROM IncidentDamageCases WHERE Status = 'Pending'");
    }

    /** Hợp đồng đã trả xe (Completed) nhưng chưa được Manager hoàn cọc (RefundedByManager). */
    public int pendingSettlements() throws Exception {
        return count("SELECT COUNT(*) FROM Bookings b WHERE b.BookingStatus = 'Completed' "
                + "AND NOT EXISTS (SELECT 1 FROM DepositSettlements s WHERE s.BookingId = b.BookingId "
                + "AND s.SettlementStatus = 'RefundedByManager')");
    }

    /** Hợp đồng đang diễn ra (xe đang ở phía khách). */
    public int activeRentals() throws Exception {
        return count("SELECT COUNT(*) FROM Bookings WHERE BookingStatus = 'InProgress'");
    }

    private int count(String sql) throws Exception {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private static BigDecimal nz(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }
}
