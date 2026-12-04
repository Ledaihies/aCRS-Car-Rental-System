package com.swp391.acrs.dao;

import com.swp391.acrs.model.VehicleTimelineItem;
import com.swp391.acrs.model.VehicleTimelineItem.TimelineBooking;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class VehicleTimelineDAO extends DBContext {

    public List<VehicleTimelineItem> getTimelineData(LocalDate startDate, LocalDate endDate, String search, String statusFilter) {
        List<VehicleTimelineItem> vehicles = new ArrayList<>();
        Map<Integer, VehicleTimelineItem> vehicleMap = new HashMap<>();

        // 1. Fetch Vehicles
        StringBuilder sqlVehicle = new StringBuilder(
            "SELECT v.VehicleId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, " +
            "       vm.ModelName, cb.BrandName, " +
            "       (SELECT TOP 1 vi.ImageUrl FROM VehicleImages vi WHERE vi.VehicleId = v.VehicleId AND vi.IsPrimary = 1) AS PrimaryImageUrl " +
            "FROM Vehicles v " +
            "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
            "JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
            "WHERE 1=1 "
        );

        List<Object> vParams = new ArrayList<>();
        if (search != null && !search.trim().isEmpty()) {
            sqlVehicle.append(" AND (v.LicensePlate LIKE ? OR vm.ModelName LIKE ? OR cb.BrandName LIKE ?) ");
            String pat = "%" + search.trim() + "%";
            vParams.add(pat);
            vParams.add(pat);
            vParams.add(pat);
        }

        if ("Available".equalsIgnoreCase(statusFilter)) {
            sqlVehicle.append(" AND v.VehicleStatus = 'Available' ");
        } else if ("Rented".equalsIgnoreCase(statusFilter)) {
            sqlVehicle.append(" AND v.VehicleStatus = 'Rented' ");
        } else if ("Maintenance".equalsIgnoreCase(statusFilter)) {
            sqlVehicle.append(" AND v.VehicleStatus = 'Maintenance' ");
        }

        sqlVehicle.append(" ORDER BY v.VehicleId ASC ");

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sqlVehicle.toString())) {
            for (int i = 0; i < vParams.size(); i++) {
                ps.setObject(i + 1, vParams.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    VehicleTimelineItem item = new VehicleTimelineItem();
                    item.setVehicleId(rs.getInt("VehicleId"));
                    item.setLicensePlate(rs.getString("LicensePlate"));
                    item.setColor(rs.getString("Color"));
                    item.setCurrentOdo(rs.getInt("CurrentOdo"));
                    item.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    item.setVehicleStatus(rs.getString("VehicleStatus"));
                    item.setModelName(rs.getString("ModelName"));
                    item.setBrandName(rs.getString("BrandName"));
                    item.setPrimaryImageUrl(rs.getString("PrimaryImageUrl"));

                    vehicles.add(item);
                    vehicleMap.put(item.getVehicleId(), item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        if (vehicles.isEmpty()) {
            return vehicles;
        }

        // 2. Fetch Overlapping Bookings with RentalExtensions
        Timestamp windowStart = Timestamp.valueOf(startDate.atStartOfDay());
        Timestamp windowEnd = Timestamp.valueOf(endDate.plusDays(1).atStartOfDay().minusNanos(1000));

        String sqlBookings = 
            "SELECT " +
            "    b.BookingId, b.BookingCode, b.VehicleId, b.BookingStatus, " +
            "    b.PickupDateTime, b.ReturnDateTime, b.ActualReturnDateTime, " +
            "    b.TotalAmount, b.DepositAmount, " +
            "    COALESCE(u.FullName, N'Khách hàng') AS CustomerName, " +
            "    COALESCE(u.PhoneNumber, N'') AS CustomerPhone, " +
            "    re.ExtraHours, re.ExtraAmount, re.ExtendedReturnDateTime, re.CustomerNote, re.ManagerNote " +
            "FROM Bookings b " +
            "JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId " +
            "JOIN Users u ON cp.UserId = u.UserId " +
            "LEFT JOIN ( " +
            "    SELECT BookingId, " +
            "           SUM(ExtraHours) AS ExtraHours, " +
            "           SUM(ExtraAmount) AS ExtraAmount, " +
            "           MAX(RequestedReturnDateTime) AS ExtendedReturnDateTime, " +
            "           MAX(CustomerNote) AS CustomerNote, " +
            "           MAX(ManagerNote) AS ManagerNote " +
            "    FROM RentalExtensions " +
            "    WHERE Status = 'Approved' " +
            "    GROUP BY BookingId " +
            ") re ON b.BookingId = re.BookingId " +
            "WHERE b.BookingStatus NOT IN ('Cancelled') " +
            "  AND b.PickupDateTime <= ? " +
            "  AND ( " +
            "      CASE " +
            "          WHEN b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL " +
            "               AND COALESCE(re.ExtendedReturnDateTime, b.ReturnDateTime) < SYSDATETIME() " +
            "          THEN SYSDATETIME() " +
            "          ELSE COALESCE(re.ExtendedReturnDateTime, b.ReturnDateTime) " +
            "      END " +
            "  ) >= ? " +
            "ORDER BY b.PickupDateTime ASC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sqlBookings)) {
            ps.setTimestamp(1, windowEnd);
            ps.setTimestamp(2, windowStart);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int vId = rs.getInt("VehicleId");
                    VehicleTimelineItem vehicle = vehicleMap.get(vId);
                    if (vehicle != null) {
                        TimelineBooking tb = new TimelineBooking();
                        tb.setBookingId(rs.getInt("BookingId"));
                        tb.setBookingCode(rs.getString("BookingCode"));
                        tb.setBookingStatus(rs.getString("BookingStatus"));
                        tb.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                        tb.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                        tb.setActualReturnDateTime(rs.getTimestamp("ActualReturnDateTime"));
                        tb.setTotalAmount(rs.getBigDecimal("TotalAmount"));
                        tb.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                        tb.setCustomerName(rs.getString("CustomerName"));
                        tb.setCustomerPhone(rs.getString("CustomerPhone"));

                        int extraHours = rs.getInt("ExtraHours");
                        if (!rs.wasNull() && extraHours > 0) {
                            tb.setExtended(true);
                            tb.setExtraHours(extraHours);
                            tb.setExtraAmount(rs.getBigDecimal("ExtraAmount"));
                            tb.setExtendedReturnDateTime(rs.getTimestamp("ExtendedReturnDateTime"));
                            tb.setCustomerNote(rs.getString("CustomerNote"));
                            tb.setManagerNote(rs.getString("ManagerNote"));
                        }

                        vehicle.addBooking(tb);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // 3. Optional filter: "extended" (only vehicles with extensions in window) or "overdue"
        if ("Extended".equalsIgnoreCase(statusFilter)) {
            vehicles.removeIf(v -> v.getBookings().stream().noneMatch(TimelineBooking::isExtended));
        } else if ("Overdue".equalsIgnoreCase(statusFilter)) {
            vehicles.removeIf(v -> !v.isCurrentlyOverdue());
        }

        return vehicles;
    }
}
