package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

public class AdminVehicleLifecycleDAO extends DBContext {

    // 1. Lấy danh sách tóm tắt vòng đời của tất cả các xe
    public List<Map<String, Object>> getVehiclesLifecycleSummary(String keyword, String status) {
        new VehicleDAO().syncMaintenanceDueVehicles();
        List<Map<String, Object>> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT " +
            "  v.VehicleId, v.ModelId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, " +
            "  v.VehicleStatus, v.ParkingLocation, v.InspectionDate, v.ChassisNumber, v.EngineNumber, " +
            "  vm.ModelName, vm.ModelYear, vm.Transmission, vm.FuelType, " +
            "  cb.BrandName, ct.TypeName, sc.SeatCount, " +
            "  (SELECT COUNT(*) FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.BookingStatus NOT IN ('Cancelled', 'Pending')) AS TotalRentals, " +
            "  (SELECT COALESCE(SUM(b.TotalAmount), 0) FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.BookingStatus NOT IN ('Cancelled', 'Pending')) AS TotalRevenue, " +
            "  (SELECT COUNT(*) FROM IncidentDamageCases idc JOIN Bookings b ON idc.BookingId = b.BookingId WHERE b.VehicleId = v.VehicleId) AS TotalIncidents, " +
            "  (SELECT TOP 1 vi.ImageUrl FROM VehicleImages vi WHERE vi.VehicleId = v.VehicleId AND vi.IsPrimary = 1) AS PrimaryImageUrl " +
            "FROM Vehicles v " +
            "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
            "JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
            "JOIN CarTypes ct ON vm.TypeId = ct.TypeId " +
            "JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId " +
            "WHERE 1=1 "
        );

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (v.LicensePlate LIKE ? OR vm.ModelName LIKE ? OR cb.BrandName LIKE ? OR v.ChassisNumber LIKE ?)");
        }
        if (status != null && !status.trim().isEmpty() && !"all".equalsIgnoreCase(status)) {
            sql.append(" AND v.VehicleStatus = ?");
        }
        sql.append(" ORDER BY v.VehicleId ASC");

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int p = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(p++, kw);
                ps.setString(p++, kw);
                ps.setString(p++, kw);
                ps.setString(p++, kw);
            }
            if (status != null && !status.trim().isEmpty() && !"all".equalsIgnoreCase(status)) {
                ps.setString(p++, status.trim());
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    ResultSetMetaData md = rs.getMetaData();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        item.put(md.getColumnLabel(i), rs.getObject(i));
                    }
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 2. Chi tiết 1 xe kèm thống kê tổng quan
    public Map<String, Object> getVehicleLifecycleDetail(int vehicleId) {
        new VehicleDAO().syncMaintenanceDueVehicles();
        Map<String, Object> detail = null;
        String sql = "SELECT " +
            "  v.VehicleId, v.ModelId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, " +
            "  v.VehicleStatus, v.ParkingLocation, v.InspectionDate, v.ChassisNumber, v.EngineNumber, " +
            "  vm.ModelName, vm.ModelYear, vm.Transmission, vm.FuelType, " +
            "  cb.BrandName, ct.TypeName, sc.SeatCount, " +
            "  (SELECT COUNT(*) FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.BookingStatus NOT IN ('Cancelled', 'Pending')) AS TotalRentals, " +
            "  (SELECT COALESCE(SUM(b.TotalAmount), 0) FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.BookingStatus NOT IN ('Cancelled', 'Pending')) AS TotalRevenue, " +
            "  (SELECT COUNT(*) FROM IncidentDamageCases idc JOIN Bookings b ON idc.BookingId = b.BookingId WHERE b.VehicleId = v.VehicleId) AS TotalIncidents, " +
            "  (SELECT COALESCE(SUM(idc.ApprovedRepairCost), 0) FROM IncidentDamageCases idc JOIN Bookings b ON idc.BookingId = b.BookingId WHERE b.VehicleId = v.VehicleId) AS TotalRepairCost, " +
            "  (SELECT TOP 1 vi.ImageUrl FROM VehicleImages vi WHERE vi.VehicleId = v.VehicleId AND vi.IsPrimary = 1) AS PrimaryImageUrl " +
            "FROM Vehicles v " +
            "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
            "JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
            "JOIN CarTypes ct ON vm.TypeId = ct.TypeId " +
            "JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId " +
            "WHERE v.VehicleId = ?";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    detail = new HashMap<>();
                    ResultSetMetaData md = rs.getMetaData();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        detail.put(md.getColumnLabel(i), rs.getObject(i));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return detail;
    }

    // 3. Lịch sử thuê xe
    public List<Map<String, Object>> getVehicleRentalHistory(int vehicleId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT " +
            "  b.BookingId, b.BookingCode, b.PickupDateTime, b.ReturnDateTime, b.ActualPickupDateTime, b.ActualReturnDateTime, " +
            "  b.BookingStatus, b.RentalAmount, b.DepositAmount, b.TotalAmount, b.CreatedAt, " +
            "  u.FullName AS CustomerName, u.PhoneNumber, cp.CitizenId, " +
            "  (SELECT TOP 1 uStaff.FullName FROM InspectionReports ir JOIN Users uStaff ON ir.StaffId = uStaff.UserId WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Handover') AS HandoverStaff, " +
            "  (SELECT TOP 1 uStaff.FullName FROM InspectionReports ir JOIN Users uStaff ON ir.StaffId = uStaff.UserId WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return') AS ReturnStaff, " +
            "  (SELECT COUNT(*) FROM IncidentDamageCases idc WHERE idc.BookingId = b.BookingId) AS HasIncidents " +
            "FROM Bookings b " +
            "JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId " +
            "JOIN Users u ON cp.UserId = u.UserId " +
            "WHERE b.VehicleId = ? " +
            "ORDER BY b.PickupDateTime DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    ResultSetMetaData md = rs.getMetaData();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        item.put(md.getColumnLabel(i), rs.getObject(i));
                    }
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 4. Lịch sử sự cố & hư hỏng
    public List<Map<String, Object>> getVehicleIncidents(int vehicleId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT " +
            "  idc.CaseId, idc.BookingId, idc.IncidentType, idc.Description, idc.IncidentDateTime, idc.Status, " +
            "  idc.EstimatedRepairCost, idc.ApprovedRepairCost, idc.ManagerNote, " +
            "  b.BookingCode, uCustomer.FullName AS CustomerName, uCustomer.PhoneNumber AS CustomerPhone, " +
            "  uManager.FullName AS ApprovedByManager " +
            "FROM IncidentDamageCases idc " +
            "JOIN Bookings b ON idc.BookingId = b.BookingId " +
            "JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId " +
            "JOIN Users uCustomer ON cp.UserId = uCustomer.UserId " +
            "LEFT JOIN Users uManager ON idc.ApprovedByManagerId = uManager.UserId " +
            "WHERE b.VehicleId = ? " +
            "ORDER BY idc.IncidentDateTime DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    ResultSetMetaData md = rs.getMetaData();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        item.put(md.getColumnLabel(i), rs.getObject(i));
                    }

// Khong can tai anh su co tren danh sach

                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 5. Lịch sử kiểm kê bãi xe cuối ngày
    public List<Map<String, Object>> getVehicleDailyInspections(int vehicleId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT " +
            "  dli.InspectionId, dli.VehicleId, dli.StaffId, dli.OdoReading, dli.FuelPercent, " +
            "  dli.ExteriorCondition, dli.InteriorCondition, dli.IssuesNoted, dli.InspectedAt, " +
            "  u.FullName AS StaffName " +
            "FROM DailyLotInspections dli " +
            "JOIN Users u ON dli.StaffId = u.UserId " +
            "WHERE dli.VehicleId = ? " +
            "ORDER BY dli.InspectedAt DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    ResultSetMetaData md = rs.getMetaData();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        item.put(md.getColumnLabel(i), rs.getObject(i));
                    }

                    // Lấy ảnh kiểm kê
                    int inspectionId = rs.getInt("InspectionId");
                    List<String> images = new ArrayList<>();
                    try (PreparedStatement psImg = conn.prepareStatement("SELECT ImageUrl FROM DailyLotInspectionImages WHERE InspectionId = ?")) {
                        psImg.setInt(1, inspectionId);
                        try (ResultSet rsImg = psImg.executeQuery()) {
                            while (rsImg.next()) {
                                images.add(rsImg.getString("ImageUrl"));
                            }
                        }
                    }
                    item.put("Images", images);

                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 6. Lịch sử bảo dưỡng và đăng kiểm xe
    public List<Map<String, Object>> getVehicleMaintenances(int vehicleId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT vm.*, u.FullName AS StaffName " +
                     "FROM VehicleMaintenances vm " +
                     "LEFT JOIN Users u ON u.UserId = vm.StaffId " +
                     "WHERE vm.VehicleId = ? " +
                     "ORDER BY vm.ServiceDate DESC, vm.MaintenanceId DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    ResultSetMetaData md = rs.getMetaData();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        item.put(md.getColumnLabel(i), rs.getObject(i));
                    }
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
