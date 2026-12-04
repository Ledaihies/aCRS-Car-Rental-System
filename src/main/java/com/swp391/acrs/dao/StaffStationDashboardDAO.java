package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

/**
 * UC65 - Staff Station Dashboard: việc trong ngày tại trạm/bãi của Staff. Chỉ đọc.
 * Phạm vi trạm lấy từ session đăng nhập (StaffStationAssignments), giống UC24.
 *
 * Quy tắc lọc theo ngày [day 00:00, day+1 00:00):
 *  - Cần bàn giao: booking Confirmed, PickupDateTime trước hết ngày (gồm cả đơn trễ hẹn chưa giao), trạm = PickupLocation.
 *  - Cần nhận trả: booking InProgress, ReturnDateTime trước hết ngày (gồm cả đơn quá hạn trả), đã có biên bản PreHandover
 *    và chưa có biên bản Return (cùng điều kiện với BookingDAO.getEligibleReturnBookings của module trả xe), trạm = ReturnLocation.
 *  - Xe nhàn rỗi: xe Available tại bãi, không có booking còn hiệu lực (Confirmed, InProgress, PendingPayment còn giữ chỗ)
 *    giao nhau với ngày đang xem, trạm = Vehicles.ParkingLocation.
 */
public class StaffStationDashboardDAO extends DBContext {
    public record Snapshot(List<Map<String, Object>> handovers, List<Map<String, Object>> returns, List<Map<String, Object>> idleVehicles) {}

    private static final String BOOKING_COLUMNS = """
        SELECT b.BookingId, b.BookingCode, u.FullName, u.PhoneNumber,
            COALESCE(b.VehicleModelSnapshot, m.ModelName) AS ModelName, COALESCE(b.LicensePlateSnapshot, v.LicensePlate) AS LicensePlate,
            v.VehicleStatus, b.PickupDateTime, b.ReturnDateTime, b.ActualReturnDateTime, b.PickupLocation, b.ReturnLocation,
            COALESCE((SELECT SUM(re.ExtraHours) FROM dbo.RentalExtensions re WHERE re.BookingId = b.BookingId AND re.Status = 'Approved'), 0) AS ExtraHours
        """;
    private static final String BOOKING_FROM = """
        FROM dbo.Bookings b
        JOIN dbo.CustomerProfiles cp ON cp.CustomerId = b.CustomerId
        JOIN dbo.Users u ON u.UserId = cp.UserId
        JOIN dbo.Vehicles v ON v.VehicleId = b.VehicleId
        JOIN dbo.VehicleModels m ON m.ModelId = v.ModelId
        """;

    private static final String ACTIVE_BOOKING = "(b.BookingStatus IN (N'Confirmed', N'InProgress') OR (b.BookingStatus = N'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME()))";

    public Snapshot load(LocalDate day, Set<String> locations, boolean allLocations) throws Exception {
        new BookingDAO().syncOverdueBookingsAndVehicles();
        if (!allLocations && locations.isEmpty()) return new Snapshot(List.of(), List.of(), List.of());
        Timestamp start = Timestamp.valueOf(day.atStartOfDay());
        Timestamp end = Timestamp.valueOf(day.plusDays(1).atStartOfDay());

        String handoverSql = BOOKING_COLUMNS + """
            , CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = N'PreHandover') THEN 1 ELSE 0 END AS bit) AS HasPreHandover
            """ + BOOKING_FROM + """
            WHERE b.BookingStatus = N'Confirmed' AND b.ReturnDateTime >= SYSDATETIME() AND b.PickupDateTime < ?""" + scope("b.PickupLocation", locations, allLocations)
            + " ORDER BY b.PickupDateTime, b.BookingId";
        String returnSql = BOOKING_COLUMNS + BOOKING_FROM + """
            WHERE b.BookingStatus = N'InProgress' AND b.ReturnDateTime < ?
              AND b.ActualReturnDateTime IS NULL
              AND EXISTS (SELECT 1 FROM dbo.InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = N'PreHandover')
              AND NOT EXISTS (SELECT 1 FROM dbo.InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = N'Return')"""
            + scope("b.ReturnLocation", locations, allLocations) + " ORDER BY b.ReturnDateTime, b.BookingId";
        String idleSql = """
            SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.ParkingLocation, nb.NextPickupDateTime
            FROM dbo.Vehicles v
            JOIN dbo.VehicleModels m ON m.ModelId = v.ModelId
            OUTER APPLY (SELECT MIN(b.PickupDateTime) AS NextPickupDateTime FROM dbo.Bookings b
                         WHERE b.VehicleId = v.VehicleId AND b.PickupDateTime >= ? AND """ + ACTIVE_BOOKING + """
                        ) nb
            WHERE (v.VehicleStatus = N'Available' OR v.VehicleStatus = N'Sẵn sàng' OR v.VehicleStatus = N'available')
              AND NOT EXISTS (SELECT 1 FROM dbo.Bookings b WHERE b.VehicleId = v.VehicleId AND """ + ACTIVE_BOOKING + """
                              AND b.PickupDateTime < ? AND b.ReturnDateTime > ?)"""
            + scope("v.ParkingLocation", locations, allLocations) + " ORDER BY v.ParkingLocation, m.ModelName, v.LicensePlate";

        try (Connection c = getConnection()) {
            List<Map<String, Object>> handovers = query(c, handoverSql, withScope(List.of(end), locations, allLocations));
            List<Map<String, Object>> returns = query(c, returnSql, withScope(List.of(end), locations, allLocations));
            List<Map<String, Object>> idle = query(c, idleSql, withScope(List.of(end, end, start), locations, allLocations));
            for (Map<String, Object> row : handovers) row.put("Overdue", ((Timestamp) row.get("PickupDateTime")).before(start));
            for (Map<String, Object> row : returns) row.put("Overdue", ((Timestamp) row.get("ReturnDateTime")).before(start));
            return new Snapshot(handovers, returns, idle);
        }
    }

    private static String scope(String column, Set<String> locations, boolean allLocations) {
        if (allLocations) return "";
        return " AND " + column + " IN (" + String.join(",", Collections.nCopies(locations.size(), "?")) + ")";
    }

    private static List<Object> withScope(List<Object> head, Set<String> locations, boolean allLocations) {
        List<Object> args = new ArrayList<>(head);
        if (!allLocations) args.addAll(locations);
        return args;
    }

    private static List<Map<String, Object>> query(Connection c, String sql, List<Object> args) throws SQLException {
        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setQueryTimeout(15);
            for (int i = 0; i < args.size(); i++) p.setObject(i + 1, args.get(i));
            List<Map<String, Object>> rows = new ArrayList<>();
            try (ResultSet r = p.executeQuery()) {
                ResultSetMetaData md = r.getMetaData();
                while (r.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= md.getColumnCount(); i++) row.put(md.getColumnLabel(i), r.getObject(i));
                    rows.add(row);
                }
            }
            return rows;
        }
    }
}
