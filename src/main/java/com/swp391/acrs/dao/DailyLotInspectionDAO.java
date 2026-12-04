package com.swp391.acrs.dao;

import com.swp391.acrs.model.DailyLotInspection;
import com.swp391.acrs.model.VehicleDTO;
import com.swp391.acrs.util.DBContext;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;

public class DailyLotInspectionDAO extends DBContext {
    // Danh sách xe trong bãi và số ngày nằm bãi (DaysInLot)
    public List<VehicleDTO> getAvailableVehiclesForInspection() throws Exception {
        List<VehicleDTO> list = new ArrayList<>();
        String sql = "SELECT v.VehicleId, v.LicensePlate, vm.ModelName, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.ParkingLocation, v.VehicleStatus, " +
                     "COALESCE( " +
                     "    (SELECT MAX(dli.InspectedAt) FROM DailyLotInspections dli WHERE dli.VehicleId = v.VehicleId), " +
                     "    (SELECT MAX(b.ActualReturnDateTime) FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.BookingStatus = 'Completed'), " +
                     "    CAST(v.CreatedAt AS DATETIME) " +
                     ") AS LastActiveDate, " +
                     "DATEDIFF(day, COALESCE( " +
                     "    (SELECT MAX(dli.InspectedAt) FROM DailyLotInspections dli WHERE dli.VehicleId = v.VehicleId), " +
                     "    (SELECT MAX(b.ActualReturnDateTime) FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.BookingStatus = 'Completed'), " +
                     "    CAST(v.CreatedAt AS DATETIME) " +
                     "), SYSDATETIME()) AS DaysInLot " +
                     "FROM Vehicles v JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "WHERE v.VehicleStatus IN ('Available') " +
                     "ORDER BY DaysInLot DESC, v.VehicleId ASC";
        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                VehicleDTO v = new VehicleDTO();
                v.setVehicleId(rs.getInt("VehicleId"));
                v.setLicensePlate(rs.getString("LicensePlate"));
                v.setModelName(rs.getString("ModelName"));
                v.setColor(rs.getString("Color"));
                v.setCurrentOdo(rs.getInt("CurrentOdo"));
                v.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                v.setParkingLocation(rs.getString("ParkingLocation"));
                v.setVehicleStatus(rs.getString("VehicleStatus"));
                v.setLastActiveDate(rs.getTimestamp("LastActiveDate"));
                v.setDaysInLot(rs.getInt("DaysInLot"));
                list.add(v);
            }
        }
        return list;
    }

    // Lưu kết quả kiểm kê / chăm sóc xe lưu bãi
    public int submitInspection(DailyLotInspection insp, List<String> images) throws Exception {
        return submitInspection(insp, images, false);
    }

    public int submitInspection(DailyLotInspection insp, List<String> images, boolean setMaintenance) throws Exception {
        return submitInspection(insp, images, setMaintenance, null);
    }

    public int submitInspection(DailyLotInspection insp, List<String> images, boolean setMaintenance, String maintenanceType) throws Exception {
        String sql = "INSERT INTO DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt) " +
                     "OUTPUT INSERTED.InspectionId VALUES (?, ?, ?, ?, ?, ?, ?, SYSDATETIME())";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                int id;
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, insp.getVehicleId());
                    ps.setInt(2, insp.getStaffId());
                    ps.setInt(3, insp.getOdoReading());
                    ps.setInt(4, insp.getFuelPercent());
                    ps.setString(5, insp.getExteriorCondition());
                    ps.setString(6, insp.getInteriorCondition());
                    ps.setString(7, insp.getIssuesNoted());
                    
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return -1;
                        }
                        id = rs.getInt(1);
                    }
                }

                if (images != null && !images.isEmpty()) {
                    String sqlImg = "INSERT INTO DailyLotInspectionImages (InspectionId, ImageUrl) VALUES (?, ?)";
                    try (PreparedStatement psImg = conn.prepareStatement(sqlImg)) {
                        for (String img : images) {
                            psImg.setInt(1, id);
                            psImg.setString(2, img);
                            psImg.addBatch();
                        }
                        psImg.executeBatch();
                    }
                }

                if (setMaintenance) {
                    // Chết bình ắc quy / hư hỏng -> Chuyển xe sang Maintenance để khóa khách không thuê được
                    String sqlUpdateVehicle = "UPDATE Vehicles SET CurrentOdo = ?, CurrentFuelPercent = ?, VehicleStatus = 'Maintenance' WHERE VehicleId = ?";
                    try (PreparedStatement psUpdate = conn.prepareStatement(sqlUpdateVehicle)) {
                        psUpdate.setInt(1, insp.getOdoReading());
                        psUpdate.setInt(2, insp.getFuelPercent());
                        psUpdate.setInt(3, insp.getVehicleId());
                        psUpdate.executeUpdate();
                    }

                    // Tự động tạo phiếu bảo dưỡng InProgress cho Quản lý & Kỹ thuật xưởng
                    String actualMaintType = (maintenanceType != null && !maintenanceType.trim().isEmpty())
                            ? maintenanceType.trim()
                            : "Sự cố bãi / Thay thế bình ắc quy 12V";
                    String sqlMaint = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status) " +
                                     "VALUES (?, ?, ?, 0.00, CAST(SYSDATETIME() AS date), ?, 'InProgress')";
                    try (PreparedStatement psMaint = conn.prepareStatement(sqlMaint)) {
                        psMaint.setInt(1, insp.getVehicleId());
                        psMaint.setString(2, actualMaintType);
                        psMaint.setInt(3, insp.getOdoReading());
                        psMaint.setInt(4, insp.getOdoReading() + 10000);
                        psMaint.executeUpdate();
                    }
                } else {
                    // Xe hoạt động bình thường, đồng bộ ODO và Mức pin/xăng cập nhật vào Vehicles
                    String sqlUpdateVehicle = "UPDATE Vehicles SET CurrentOdo = ?, CurrentFuelPercent = ? WHERE VehicleId = ?";
                    try (PreparedStatement psUpdate = conn.prepareStatement(sqlUpdateVehicle)) {
                        psUpdate.setInt(1, insp.getOdoReading());
                        psUpdate.setInt(2, insp.getFuelPercent());
                        psUpdate.setInt(3, insp.getVehicleId());
                        psUpdate.executeUpdate();
                    }
                }

                conn.commit();
                return id;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    // Tra cứu lịch sử kiểm tra theo ngày (manager / admin)
    public List<DailyLotInspection> getInspectionsByDate(java.sql.Date date) throws Exception {
        List<DailyLotInspection> list = new ArrayList<>();
        String sql = "SELECT i.*, v.LicensePlate, vm.ModelName, u.FullName AS StaffName, v.VehicleStatus, " +
                     "       vmaint.MaintenanceId, vmaint.MaintenanceType " +
                     "FROM DailyLotInspections i " +
                     "JOIN Vehicles v ON i.VehicleId = v.VehicleId " +
                     "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "JOIN Users u ON i.StaffId = u.UserId " +
                     "OUTER APPLY ( " +
                     "    SELECT TOP 1 MaintenanceId, MaintenanceType " +
                     "    FROM VehicleMaintenances " +
                     "    WHERE VehicleId = v.VehicleId AND Status = 'InProgress' " +
                     "    ORDER BY MaintenanceId DESC " +
                     ") vmaint " +
                     "WHERE CAST(i.InspectedAt AS DATE) = ? " +
                     "ORDER BY i.InspectedAt DESC";
        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, date);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DailyLotInspection insp = new DailyLotInspection();
                    insp.setInspectionId(rs.getInt("InspectionId"));
                    insp.setVehicleId(rs.getInt("VehicleId"));
                    insp.setStaffId(rs.getInt("StaffId"));
                    insp.setOdoReading(rs.getInt("OdoReading"));
                    insp.setFuelPercent(rs.getInt("FuelPercent"));
                    insp.setExteriorCondition(rs.getString("ExteriorCondition"));
                    insp.setInteriorCondition(rs.getString("InteriorCondition"));
                    insp.setIssuesNoted(rs.getString("IssuesNoted"));
                    insp.setInspectedAt(rs.getTimestamp("InspectedAt"));
                    
                    insp.setVehicleName(rs.getString("ModelName"));
                    insp.setLicensePlate(rs.getString("LicensePlate"));
                    insp.setStaffName(rs.getString("StaffName"));
                    insp.setVehicleStatus(rs.getString("VehicleStatus"));
                    insp.setMaintenanceId(rs.getInt("MaintenanceId"));
                    insp.setMaintenanceType(rs.getString("MaintenanceType"));
                    list.add(insp);
                }
            }
        }
        return list;
    }

    // Danh sách xe đang chờ nghiệm thu (Đang ở trạng thái Maintenance và có phiếu bảo dưỡng InProgress)
    public List<Map<String, Object>> getPendingMaintenanceVehicles() throws Exception {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT v.VehicleId, v.LicensePlate, vm.ModelName, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation, " +
                     "       vmaint.MaintenanceId, vmaint.MaintenanceType, vmaint.ServiceDate, vmaint.Status AS MaintenanceStatus, " +
                     "       dli.InspectionId, dli.InspectedAt, dli.IssuesNoted, u.FullName AS StaffName " +
                     "FROM Vehicles v " +
                     "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "JOIN VehicleMaintenances vmaint ON v.VehicleId = vmaint.VehicleId AND vmaint.Status = 'InProgress' " +
                     "OUTER APPLY ( " +
                     "    SELECT TOP 1 InspectionId, InspectedAt, IssuesNoted, StaffId " +
                     "    FROM DailyLotInspections " +
                     "    WHERE VehicleId = v.VehicleId " +
                     "    ORDER BY InspectionId DESC " +
                     ") dli " +
                     "LEFT JOIN Users u ON dli.StaffId = u.UserId " +
                     "WHERE v.VehicleStatus = 'Maintenance' " +
                     "ORDER BY vmaint.MaintenanceId DESC";
        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            ResultSetMetaData md = rs.getMetaData();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                for (int i = 1; i <= md.getColumnCount(); i++) {
                    map.put(md.getColumnLabel(i), rs.getObject(i));
                }
                list.add(map);
            }
        }
        return list;
    }

    // Quản lý nghiệm thu bảo dưỡng và trả xe về trạng thái Available
    public boolean completeInspectionMaintenance(int vehicleId, Integer maintenanceId, int actualOdo, BigDecimal cost, String managerNote) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Cập nhật xe trở lại trạng thái Available (Sẵn sàng phục vụ khách)
                String sqlVehicle = "UPDATE Vehicles SET VehicleStatus = 'Available', CurrentOdo = ? WHERE VehicleId = ?";
                try (PreparedStatement ps = conn.prepareStatement(sqlVehicle)) {
                    ps.setInt(1, actualOdo);
                    ps.setInt(2, vehicleId);
                    ps.executeUpdate();
                }

                // 2. Hoàn tất phiếu bảo dưỡng trong VehicleMaintenances
                if (maintenanceId != null && maintenanceId > 0) {
                    String sqlMaint = "UPDATE VehicleMaintenances SET Status = 'Completed', Cost = ?, OdoAtService = ?, ServiceDate = CAST(SYSDATETIME() AS date), NextDueOdo = ? " +
                                     "WHERE MaintenanceId = ? AND Status = 'InProgress'";
                    try (PreparedStatement ps = conn.prepareStatement(sqlMaint)) {
                        ps.setBigDecimal(1, cost != null ? cost : BigDecimal.ZERO);
                        ps.setInt(2, actualOdo);
                        ps.setInt(3, actualOdo + 10000);
                        ps.setInt(4, maintenanceId);
                        ps.executeUpdate();
                    }
                } else {
                    String sqlMaint = "UPDATE VehicleMaintenances SET Status = 'Completed', Cost = ?, OdoAtService = ?, ServiceDate = CAST(SYSDATETIME() AS date), NextDueOdo = ? " +
                                     "WHERE VehicleId = ? AND Status = 'InProgress'";
                    try (PreparedStatement ps = conn.prepareStatement(sqlMaint)) {
                        ps.setBigDecimal(1, cost != null ? cost : BigDecimal.ZERO);
                        ps.setInt(2, actualOdo);
                        ps.setInt(3, actualOdo + 10000);
                        ps.setInt(4, vehicleId);
                        ps.executeUpdate();
                    }
                }

                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    // Lấy ảnh minh chứng của 1 kiểm kê (manager)
    public List<String> getInspectionImages(int inspectionId) throws Exception {
        List<String> list = new ArrayList<>();
        String sql = "SELECT ImageUrl FROM DailyLotInspectionImages WHERE InspectionId = ?";
        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, inspectionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(rs.getString("ImageUrl"));
                }
            }
        }
        return list;
    }
}
