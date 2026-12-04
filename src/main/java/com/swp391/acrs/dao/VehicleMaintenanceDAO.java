package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import com.swp391.acrs.util.MaintenanceRules;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Iter2/Iter3 - Quản lý lịch bảo dưỡng xe (Manager & Staff).
 * Bắt đầu bảo dưỡng: VehicleMaintenances.Status = InProgress và Vehicles.VehicleStatus = Maintenance.
 * Nghiệm thu: Status = Completed, cập nhật CurrentOdo, trả xe về Available khi không còn hạng mục đang làm.
 */
public class VehicleMaintenanceDAO extends DBContext {

    private static final String LIST_SQL = "SELECT vm.MaintenanceId, vm.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, "
            + "v.VehicleStatus, v.ParkingLocation, vm.MaintenanceType, vm.OdoAtService, vm.Cost, vm.ServiceDate, vm.NextDueOdo, vm.Status, "
            + "COALESCE(vm.ExtraCost, 0) AS ExtraCost, vm.InvoiceImageUrl, vm.Notes, "
            + "COALESCE(u.FullName, N'Lê Giao Ca Sáng (Staff 1)') AS StaffName, "
            + "CASE WHEN vm.Status = 'Scheduled' AND vm.ServiceDate < CAST(SYSDATETIME() AS date) THEN 1 ELSE 0 END AS Overdue, "
            + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = vm.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
            + "DATEADD(month, 6, vm.ServiceDate) AS NextDueDate6Months, "
            + "DATEDIFF(day, CAST(SYSDATETIME() AS date), DATEADD(month, 6, vm.ServiceDate)) AS RemainingDays6Months "
            + "FROM VehicleMaintenances vm JOIN Vehicles v ON v.VehicleId = vm.VehicleId "
            + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
            + "LEFT JOIN Users u ON u.UserId = vm.StaffId";

    private static String likePattern(String keyword) {
        String escaped = keyword.replace("!", "!!").replace("%", "!%").replace("_", "!_").replace("[", "![");
        return "%" + escaped + "%";
    }

    /** Danh sách lịch bảo dưỡng; đang làm và sắp tới hiển thị trước, đã xong hiển thị sau. */
    public List<Map<String, Object>> list(String status, String keyword) throws Exception {
        return list(status, keyword, null);
    }

    /**
     * Tự động chuyển xe đang ở trạng thái Sẵn sàng (Available) sang Bảo dưỡng (Maintenance)
     * khi xe đã chạm hoặc vượt mốc bảo dưỡng định kỳ (CurrentOdo >= NextDueOdo) hoặc đến/quá hạn đăng kiểm.
     */
    public void syncMaintenanceDueVehicles() {
        String syncSql = "UPDATE v SET v.VehicleStatus = 'Maintenance' "
                + "FROM Vehicles v "
                + "OUTER APPLY (SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId "
                + "AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleStatus = 'Available' "
                + "AND (v.CurrentOdo >= COALESCE(last.NextDueOdo, 10000) "
                + "     OR (v.InspectionDate IS NOT NULL AND v.InspectionDate <= CAST(SYSDATETIME() AS DATE))) "
                + "AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId "
                + "AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL)";
        try (Connection connSync = getConnection();
             PreparedStatement psSync = connSync != null ? connSync.prepareStatement(syncSql) : null) {
            if (psSync != null) {
                psSync.executeUpdate();
            }
        } catch (Exception ignored) {}
    }

    /** Danh sách lịch bảo dưỡng kèm bộ lọc theo xe cụ thể. */
    public List<Map<String, Object>> list(String status, String keyword, Integer vehicleId) throws Exception {
        syncMaintenanceDueVehicles();
        StringBuilder sql = new StringBuilder(LIST_SQL).append(" WHERE 1=1");
        List<Object> args = new ArrayList<>();
        if (status != null && !status.isBlank()) {
            sql.append(" AND vm.Status = ?");
            args.add(status);
        }
        if (vehicleId != null && vehicleId > 0) {
            sql.append(" AND vm.VehicleId = ?");
            args.add(vehicleId);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (v.LicensePlate LIKE ? ESCAPE '!' OR m.ModelName LIKE ? ESCAPE '!' OR vm.MaintenanceType LIKE ? ESCAPE '!' OR u.FullName LIKE ? ESCAPE '!')");
            String p = likePattern(keyword.trim());
            args.add(p);
            args.add(p);
            args.add(p);
            args.add(p);
        }
        sql.append(" ORDER BY CASE vm.Status WHEN 'InProgress' THEN 0 WHEN 'Scheduled' THEN 1 ELSE 2 END, ")
                .append("CASE WHEN vm.Status = 'Completed' THEN NULL ELSE vm.ServiceDate END ASC, vm.ServiceDate DESC, vm.MaintenanceId DESC");
        return query(sql.toString(), args);
    }

    /** Xe có thể chọn khi tạo lịch (bỏ xe đã xóa / ngưng hoạt động / đang thuê), kèm số lần đã bảo dưỡng và hạn đăng kiểm. */
    public List<Map<String, Object>> listVehicles() throws Exception {
        syncMaintenanceDueVehicles();
        String sql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, v.InspectionDate, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
                + "last.ServiceDate AS LastServiceDate, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) AS RemainingInspectionDays "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.ServiceDate FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Rented') "
                + "AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId "
                + "AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL) "
                + "ORDER BY v.LicensePlate";
        return query(sql, List.of());
    }

    /**
     * Xe sắp tới mốc bảo dưỡng định kỳ chu kỳ 10.000 km theo ODO (còn <= thresholdKm hoặc đã quá mốc).
     * Mặc định là chu kỳ 10.000 km thuần túy theo ODO, không phụ thuộc vào 6 tháng.
     */
    public List<Map<String, Object>> dueSoon(int thresholdKm) throws Exception {
        syncMaintenanceDueVehicles();
        String sql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, "
                + "COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) AS NextDueOdo, "
                + "COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) - v.CurrentOdo AS RemainingKm, "
                + "last.ServiceDate AS LastServiceDate, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
                + "latestBooking.BookingCode AS IncidentBookingCode, "
                + "incInfo.StaffIncidentReason, "
                + "incInfo.CustomerIncidentReason "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.NextDueOdo, x.ServiceDate FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId "
                + "AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "OUTER APPLY (SELECT TOP 1 b.BookingId, b.BookingCode, b.ActualReturnDateTime FROM Bookings b "
                + "WHERE b.VehicleId = v.VehicleId AND b.BookingStatus IN ('InProgress', 'Completed') "
                + "ORDER BY COALESCE(b.ActualReturnDateTime, b.ReturnDateTime) DESC, b.BookingId DESC) latestBooking "
                + "OUTER APPLY ("
                + "    SELECT "
                + "        STRING_AGG(CASE WHEN ic.ResolutionType IS NULL THEN "
                + "            (CASE ic.IncidentType "
                + "                WHEN 'Scratch' THEN N'Trầy xước thân vỏ' "
                + "                WHEN 'Collision' THEN N'Va chạm / Móp méo' "
                + "                WHEN 'TirePuncture' THEN N'Thủng / Hư lốp' "
                + "                WHEN 'MechanicalBreakdown' THEN N'Hỏng hóc động cơ / kỹ thuật' "
                + "                WHEN 'LostKey' THEN N'Mất chìa khóa' "
                + "                ELSE N'Tổn thất khác' END) + ISNULL(N': ' + NULLIF(LTRIM(RTRIM(ic.Description)), N''), N'') "
                + "        END, N'; ') AS StaffIncidentReason, "
                + "        STRING_AGG(CASE WHEN ic.ResolutionType IS NOT NULL THEN "
                + "            (CASE ic.IncidentType "
                + "                WHEN 'Scratch' THEN N'Trầy xước thân vỏ' "
                + "                WHEN 'Collision' THEN N'Va chạm / Móp méo' "
                + "                WHEN 'TirePuncture' THEN N'Thủng / Hư lốp' "
                + "                WHEN 'MechanicalBreakdown' THEN N'Hỏng hóc động cơ / kỹ thuật' "
                + "                WHEN 'LostKey' THEN N'Mất chìa khóa' "
                + "                ELSE N'Sự cố khác' END) + ISNULL(N': ' + NULLIF(LTRIM(RTRIM(ic.Description)), N''), N'') "
                + "        END, N'; ') AS CustomerIncidentReason "
                + "    FROM IncidentDamageCases ic "
                + "    WHERE ic.BookingId = latestBooking.BookingId "
                + "      AND ic.Status <> 'Rejected' "
                + "      AND (v.VehicleStatus = 'Maintenance' OR last.ServiceDate IS NULL OR CAST(ic.IncidentDateTime AS DATE) >= last.ServiceDate) "
                + ") incInfo "
                + "WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Rented') "
                + "AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId "
                + "AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL) "
                + "AND NOT EXISTS (SELECT 1 FROM VehicleMaintenances p WHERE p.VehicleId = v.VehicleId "
                + "AND p.Status IN ('Scheduled', 'InProgress')) "
                + "AND ("
                + "    v.VehicleStatus = 'Maintenance' "
                + "    OR ((COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) - v.CurrentOdo) <= ?) "
                + ") "
                + "ORDER BY CASE WHEN incInfo.StaffIncidentReason IS NOT NULL OR incInfo.CustomerIncidentReason IS NOT NULL THEN 0 ELSE 1 END ASC, "
                + "RemainingKm ASC, v.LicensePlate ASC";
        return query(sql, List.of(thresholdKm));
    }

    public List<Map<String, Object>> dueSoon(int thresholdKm, int unusedDays) throws Exception {
        return dueSoon(thresholdKm);
    }

    /**
     * Lấy danh sách xe cần đi đăng kiểm (sắp đến hạn trước <= thresholdDays hoặc đã quá hạn).
     * Mặc định hệ thống cảnh báo trước 30 ngày cho Staff/Manager.
     */
    public List<Map<String, Object>> inspectionDueSoon(int thresholdDays) throws Exception {
        try (Connection connSync = getConnection();
             PreparedStatement psSync = connSync.prepareStatement(
                     "UPDATE Vehicles SET VehicleStatus = 'Maintenance' WHERE VehicleStatus = 'Available' AND InspectionDate IS NOT NULL AND InspectionDate <= CAST(SYSDATETIME() AS DATE)")) {
            psSync.executeUpdate();
        } catch (Exception ignored) {}
        String sql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, v.ParkingLocation, "
                + "v.InspectionDate, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) AS RemainingDays "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive') "
                + "AND v.InspectionDate IS NOT NULL "
                + "AND DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) <= ? "
                + "ORDER BY RemainingDays ASC, v.LicensePlate ASC";
        return query(sql, List.of(thresholdDays));
    }

    /**
     * Cập nhật hạn đăng kiểm xe mới (sau khi nhân viên đưa xe đi kiểm định tại trung tâm đăng kiểm)
     * và lưu vết kiểm định vào lịch sử bảo dưỡng kỹ thuật.
     */
    public boolean updateInspectionDate(int vehicleId, LocalDate newInspectionDate, BigDecimal cost, String note, Integer staffId) throws Exception {
        return updateInspectionDate(vehicleId, newInspectionDate, cost, note, staffId, null);
    }

    public boolean updateInspectionDate(int vehicleId, LocalDate newInspectionDate, BigDecimal cost, String note, Integer staffId, String invoiceImageUrl) throws Exception {
        String sql = "UPDATE Vehicles SET InspectionDate = ? WHERE VehicleId = ?";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setDate(1, Date.valueOf(newInspectionDate));
                ps.setInt(2, vehicleId);
                int updated = ps.executeUpdate();

                String type = "Định kỳ: Đăng kiểm xe & kiểm định an toàn kỹ thuật (Hạn mới: " + newInspectionDate.getDayOfMonth() + "/" + newInspectionDate.getMonthValue() + "/" + newInspectionDate.getYear() + ")";
                String insertSql = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status, StaffId, Notes, InvoiceImageUrl) "
                        + "VALUES (?, ?, (SELECT CurrentOdo FROM Vehicles WHERE VehicleId = ?), ?, ?, (SELECT CurrentOdo FROM Vehicles WHERE VehicleId = ?) + ?, 'Completed', ?, ?, ?)";
                try (PreparedStatement psM = conn.prepareStatement(insertSql)) {
                    psM.setInt(1, vehicleId);
                    psM.setString(2, type);
                    psM.setInt(3, vehicleId);
                    psM.setBigDecimal(4, cost != null ? cost : BigDecimal.ZERO);
                    psM.setDate(5, Date.valueOf(LocalDate.now()));
                    psM.setInt(6, vehicleId);
                    psM.setInt(7, MaintenanceRules.DEFAULT_INTERVAL_KM);
                    if (staffId != null) psM.setInt(8, staffId); else psM.setNull(8, java.sql.Types.INTEGER);
                    psM.setString(9, (note != null && !note.isBlank()) ? note.trim() : "Đã hoàn tất đăng kiểm định kỳ tại trung tâm đăng kiểm phương tiện.");
                    if (invoiceImageUrl != null && !invoiceImageUrl.isBlank()) {
                        psM.setString(10, invoiceImageUrl.trim());
                    } else {
                        psM.setNull(10, java.sql.Types.NVARCHAR);
                    }
                    psM.executeUpdate();
                }
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                if ("Maintenance".equals(vehicle.get("VehicleStatus")) && !hasOtherInProgress(conn, vehicleId, -1)) {
                    setVehicleStatus(conn, vehicleId, "Available");
                }
                conn.commit();
                return updated > 0;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /**
     * Thống kê toàn diện về tình trạng đăng kiểm đội xe và chi phí kiểm định cho Manager Portal.
     */
    public Map<String, Object> inspectionSummary() throws Exception {
        Map<String, Object> result = new HashMap<>();
        result.put("TotalVehicles", 0);
        result.put("ValidCount", 0);
        result.put("DueSoonCount", 0);
        result.put("OverdueCount", 0);
        result.put("TotalCost", BigDecimal.ZERO);
        result.put("CostThisMonth", BigDecimal.ZERO);

        String sqlVehicles = "SELECT "
                + "COUNT(*) AS TotalVehicles, "
                + "COUNT(CASE WHEN InspectionDate > DATEADD(day, 30, CAST(SYSDATETIME() AS date)) THEN 1 END) AS ValidCount, "
                + "COUNT(CASE WHEN InspectionDate >= CAST(SYSDATETIME() AS date) AND InspectionDate <= DATEADD(day, 30, CAST(SYSDATETIME() AS date)) THEN 1 END) AS DueSoonCount, "
                + "COUNT(CASE WHEN InspectionDate < CAST(SYSDATETIME() AS date) THEN 1 END) AS OverdueCount "
                + "FROM Vehicles "
                + "WHERE VehicleStatus NOT IN ('Deleted', 'Inactive')";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sqlVehicles);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                result.put("TotalVehicles", rs.getInt("TotalVehicles"));
                result.put("ValidCount", rs.getInt("ValidCount"));
                result.put("DueSoonCount", rs.getInt("DueSoonCount"));
                result.put("OverdueCount", rs.getInt("OverdueCount"));
            }
        }

        String sqlCost = "SELECT "
                + "COALESCE(SUM(Cost), 0) AS TotalCost, "
                + "COALESCE(SUM(CASE WHEN ServiceDate >= DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1) THEN Cost ELSE 0 END), 0) AS CostThisMonth "
                + "FROM VehicleMaintenances "
                + "WHERE Status = 'Completed' AND MaintenanceType LIKE N'%Đăng kiểm%'";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sqlCost);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                BigDecimal totalCost = rs.getBigDecimal("TotalCost");
                BigDecimal costThisMonth = rs.getBigDecimal("CostThisMonth");
                result.put("TotalCost", totalCost != null ? totalCost : BigDecimal.ZERO);
                result.put("CostThisMonth", costThisMonth != null ? costThisMonth : BigDecimal.ZERO);
            }
        }
        return result;
    }

    /**
     * Bảng danh sách toàn bộ đội xe và hạn đăng kiểm cho trang Giám sát Đăng kiểm của Manager.
     */
    public List<Map<String, Object>> listFleetInspections(String filter, String keyword) throws Exception {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, v.ParkingLocation, v.InspectionDate, ")
           .append("DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) AS RemainingDays, ")
           .append("lastInsp.ServiceDate AS LastInspectionDate, lastInsp.Cost AS LastInspectionCost, lastInsp.InvoiceImageUrl AS LastInvoiceImageUrl, lastInsp.Notes AS LastInspectionNotes ")
           .append("FROM Vehicles v ")
           .append("JOIN VehicleModels m ON m.ModelId = v.ModelId ")
           .append("OUTER APPLY (SELECT TOP 1 x.ServiceDate, x.Cost, x.InvoiceImageUrl, x.Notes FROM VehicleMaintenances x ")
           .append("WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' AND x.MaintenanceType LIKE N'%Đăng kiểm%' ")
           .append("ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) lastInsp ")
           .append("WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive') ");

        List<Object> args = new ArrayList<>();
        if ("dueSoon".equalsIgnoreCase(filter)) {
            sql.append("AND DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) BETWEEN 0 AND 30 ");
        } else if ("overdue".equalsIgnoreCase(filter)) {
            sql.append("AND DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) < 0 ");
        } else if ("valid".equalsIgnoreCase(filter)) {
            sql.append("AND DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) > 30 ");
        }

        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (v.LicensePlate LIKE ? ESCAPE '!' OR m.ModelName LIKE ? ESCAPE '!' OR v.ParkingLocation LIKE ? ESCAPE '!') ");
            String p = likePattern(keyword.trim());
            args.add(p);
            args.add(p);
            args.add(p);
        }

        sql.append("ORDER BY CASE WHEN v.InspectionDate IS NULL THEN 999999 ELSE DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) END ASC, v.LicensePlate ASC");
        return query(sql.toString(), args);
    }

    /**
     * Danh sách các đợt đăng kiểm & kiểm định kèm biên lai/hóa đơn và ghi chú do Nhân viên nộp lên.
     */
    public List<Map<String, Object>> listInspectionRecords(String keyword) throws Exception {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT vm.MaintenanceId, vm.VehicleId, vm.MaintenanceType, vm.OdoAtService, vm.Cost, ")
           .append("vm.ServiceDate, vm.NextDueOdo, vm.Status, vm.Notes, vm.InvoiceImageUrl, ")
           .append("v.LicensePlate, m.ModelName, u.FullName AS StaffName ")
           .append("FROM VehicleMaintenances vm ")
           .append("JOIN Vehicles v ON v.VehicleId = vm.VehicleId ")
           .append("JOIN VehicleModels m ON m.ModelId = v.ModelId ")
           .append("LEFT JOIN Users u ON u.UserId = vm.StaffId ")
           .append("WHERE vm.Status = 'Completed' AND vm.MaintenanceType LIKE N'%Đăng kiểm%' ");

        List<Object> args = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (v.LicensePlate LIKE ? ESCAPE '!' OR m.ModelName LIKE ? ESCAPE '!' OR u.FullName LIKE ? ESCAPE '!' OR vm.Notes LIKE ? ESCAPE '!') ");
            String p = likePattern(keyword.trim());
            args.add(p);
            args.add(p);
            args.add(p);
            args.add(p);
        }

        sql.append("ORDER BY vm.ServiceDate DESC, vm.MaintenanceId DESC");
        return query(sql.toString(), args);
    }

    /**
     * Lấy toàn bộ lịch sử bảo dưỡng của một xe cùng các chỉ số thống kê tổng hợp:
     * - Số lần đã bảo dưỡng (CompletedCount)
     * - Tổng chi phí bảo dưỡng từ trước đến nay (TotalCost)
     * - Lần bảo dưỡng gần nhất (LastServiceDate, OdoAtService)
     * - Mốc bảo dưỡng kế tiếp theo chu kỳ 6 tháng (NextDueDate, RemainingDays)
     * - Mốc bảo dưỡng kế tiếp theo ODO (NextDueOdo, RemainingKm)
     */
    public Map<String, Object> getVehicleMaintenanceHistory(int vehicleId) throws Exception {
        Map<String, Object> data = new HashMap<>();
        String vehicleSql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, v.ParkingLocation, v.InspectionDate, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
                + "(SELECT COALESCE(SUM(c.Cost + COALESCE(c.ExtraCost, 0)), 0) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS TotalCost, "
                + "last.ServiceDate AS LastServiceDate, last.OdoAtService AS LastOdoAtService, last.NextDueOdo, "
                + "last.NextDueOdo - v.CurrentOdo AS RemainingKm, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) AS RemainingInspectionDays "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.ServiceDate, x.OdoAtService, x.NextDueOdo FROM VehicleMaintenances x "
                + "WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleId = ?";
        List<Map<String, Object>> vList = query(vehicleSql, List.of(vehicleId));
        if (vList.isEmpty()) return null;
        data.put("vehicle", vList.get(0));

        String historySql = "SELECT vm.MaintenanceId, vm.VehicleId, vm.MaintenanceType, vm.OdoAtService, vm.Cost, "
                + "COALESCE(vm.ExtraCost, 0) AS ExtraCost, vm.ServiceDate, vm.NextDueOdo, vm.Status, "
                + "DATEADD(month, 6, vm.ServiceDate) AS NextDueDate6M "
                + "FROM VehicleMaintenances vm "
                + "WHERE vm.VehicleId = ? "
                + "ORDER BY vm.ServiceDate DESC, vm.MaintenanceId DESC";
        data.put("history", query(historySql, List.of(vehicleId)));
        return data;
    }

    /** Tự động đưa xe đến mốc 10.000 km vào bảo dưỡng định kỳ và khóa xe khỏi hệ thống đặt thuê. */
    public int startAutoMaintenance(int vehicleId, int targetNextDue) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                MaintenanceRules.ensureCanStart((String) vehicle.get("VehicleStatus"), hasActiveContract(conn, vehicleId));
                int odo = (Integer) vehicle.get("CurrentOdo");
                int nextDue = targetNextDue > odo ? targetNextDue : (odo + MaintenanceRules.DEFAULT_INTERVAL_KM);
                String type = MaintenanceRules.PERIODIC + ": Bảo dưỡng định kỳ mốc 10.000 km (Hệ thống tự động phát hiện theo ODO)";
                try (PreparedStatement psInc = conn.prepareStatement(
                        "SELECT TOP 1 ic.Description, ic.ResolutionType FROM Bookings b "
                        + "JOIN IncidentDamageCases ic ON ic.BookingId = b.BookingId "
                        + "WHERE b.VehicleId = ? AND ic.Status <> 'Rejected' "
                        + "ORDER BY COALESCE(b.ActualReturnDateTime, b.ReturnDateTime) DESC, ic.CaseId DESC")) {
                    if (psInc != null) {
                        psInc.setInt(1, vehicleId);
                        try (ResultSet rsInc = psInc.executeQuery()) {
                            if (rsInc != null && rsInc.next() && odo < targetNextDue) {
                                String desc = rsInc.getString("Description");
                                String resType = rsInc.getString("ResolutionType");
                                String src = (resType == null || resType.isBlank()) ? "Staff phát hiện" : "Khách báo cáo";
                                String detail = (desc != null && !desc.isBlank()) ? desc.trim() : "Sự cố sau chuyến đi";
                                type = MaintenanceRules.URGENT + ": Khắc phục sự cố (" + src + ": " + detail + ")";
                                if (type.length() > 95) type = type.substring(0, 92) + "...";
                            }
                        }
                    }
                } catch (Exception ignored) {}
                insert(conn, vehicleId, type, odo, LocalDate.now(), nextDue, "InProgress");
                setVehicleStatus(conn, vehicleId, "Maintenance");
                int upcoming = upcomingConfirmed(conn, vehicleId);
                conn.commit();
                return upcoming;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /** Thống kê nhanh: Scheduled, InProgress, Overdue (lịch định kỳ đã quá ngày mà chưa bắt đầu). */
    public Map<String, Number> summary() throws Exception {
        String sql = "SELECT "
                + "SUM(CASE WHEN Status = 'Scheduled' THEN 1 ELSE 0 END) AS Scheduled, "
                + "SUM(CASE WHEN Status = 'InProgress' THEN 1 ELSE 0 END) AS InProgress, "
                + "SUM(CASE WHEN Status = 'Scheduled' AND ServiceDate < CAST(SYSDATETIME() AS date) THEN 1 ELSE 0 END) AS Overdue, "
                + "SUM(CASE WHEN Status = 'Completed' AND ServiceDate >= DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1) "
                + "THEN Cost ELSE 0 END) AS CostThisMonth, "
                + "SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed, "
                + "SUM(CASE WHEN Status = 'Completed' THEN Cost ELSE 0 END) AS CostTotal "
                + "FROM VehicleMaintenances";
        Map<String, Number> result = new HashMap<>();
        result.put("Scheduled", 0);
        result.put("InProgress", 0);
        result.put("Overdue", 0);
        result.put("CostThisMonth", BigDecimal.ZERO);
        result.put("Completed", 0);
        result.put("CostTotal", BigDecimal.ZERO);
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                result.put("Scheduled", rs.getInt("Scheduled"));
                result.put("InProgress", rs.getInt("InProgress"));
                result.put("Overdue", rs.getInt("Overdue"));
                BigDecimal cost = rs.getBigDecimal("CostThisMonth");
                result.put("CostThisMonth", cost == null ? BigDecimal.ZERO : cost);
                result.put("Completed", rs.getInt("Completed"));
                BigDecimal costTotal = rs.getBigDecimal("CostTotal");
                result.put("CostTotal", costTotal == null ? BigDecimal.ZERO : costTotal);
            }
        }
        return result;
    }

    /** Lên lịch bảo dưỡng định kỳ. Xe vẫn giữ trạng thái hiện tại cho tới khi bắt đầu. */
    public void schedule(int vehicleId, String maintenanceType, LocalDate plannedDate, int intervalKm) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                String status = (String) vehicle.get("VehicleStatus");
                if ("Deleted".equals(status) || "Inactive".equals(status)) {
                    throw new IllegalStateException("Xe đã ngưng hoạt động, không thể lên lịch bảo dưỡng.");
                }
                ensureNoOpenJob(conn, vehicleId);
                int odo = (Integer) vehicle.get("CurrentOdo");
                insert(conn, vehicleId, maintenanceType, odo, plannedDate, odo + intervalKm, "Scheduled");
                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /**
     * Bảo dưỡng/sửa chữa đột xuất: tạo hạng mục InProgress và đưa xe vào Maintenance ngay.
     *
     * @return số đơn đã xác nhận sắp tới của xe (để cảnh báo Manager)
     */
    public int startUrgent(int vehicleId, String maintenanceType) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                MaintenanceRules.ensureCanStart((String) vehicle.get("VehicleStatus"), hasActiveContract(conn, vehicleId));
                int odo = (Integer) vehicle.get("CurrentOdo");
                int nextDue = MaintenanceRules.urgentNextDue(odo, lastCompletedDue(conn, vehicleId));
                insert(conn, vehicleId, maintenanceType, odo, LocalDate.now(), nextDue, "InProgress");
                setVehicleStatus(conn, vehicleId, "Maintenance");
                int upcoming = upcomingConfirmed(conn, vehicleId);
                conn.commit();
                return upcoming;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /**
     * Bắt đầu một lịch đã lên (Scheduled -> InProgress), xe chuyển sang Maintenance.
     *
     * @return số đơn đã xác nhận sắp tới của xe (để cảnh báo Manager)
     */
    public int start(int maintenanceId) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                Map<String, Object> job = lockJob(conn, maintenanceId);
                if (!"Scheduled".equals(job.get("Status"))) {
                    throw new IllegalStateException("Chỉ có thể bắt đầu lịch đang ở trạng thái Đã lên lịch.");
                }
                int vehicleId = (Integer) job.get("VehicleId");
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                MaintenanceRules.ensureCanStart((String) vehicle.get("VehicleStatus"), hasActiveContract(conn, vehicleId));

                // Dời mốc kế tiếp theo ODO thực tế lúc vào xưởng, giữ nguyên chu kỳ đã chọn khi lên lịch.
                int odoNow = (Integer) vehicle.get("CurrentOdo");
                int interval = (Integer) job.get("NextDueOdo") - (Integer) job.get("OdoAtService");
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE VehicleMaintenances SET Status = 'InProgress', OdoAtService = ?, NextDueOdo = ?, "
                                + "ServiceDate = CAST(SYSDATETIME() AS date) WHERE MaintenanceId = ? AND Status = 'Scheduled'")) {
                    ps.setInt(1, odoNow);
                    ps.setInt(2, odoNow + Math.max(interval, 1));
                    ps.setInt(3, maintenanceId);
                    ps.executeUpdate();
                }
                setVehicleStatus(conn, vehicleId, "Maintenance");
                int upcoming = upcomingConfirmed(conn, vehicleId);
                conn.commit();
                return upcoming;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /**
     * Nghiệm thu (InProgress -> Completed): lưu chi phí, ODO thực tế, ngày hoàn tất, mốc kế tiếp.
     *
     * @return true nếu xe được trả về trạng thái Available
     */
    public boolean complete(int maintenanceId, int actualOdo, BigDecimal cost, LocalDate serviceDate, int nextDueOdo) throws Exception {
        return complete(maintenanceId, actualOdo, cost, BigDecimal.ZERO, serviceDate, nextDueOdo, null, null, null);
    }

    public boolean complete(int maintenanceId, int actualOdo, BigDecimal cost, BigDecimal extraCost, LocalDate serviceDate, int nextDueOdo, Integer staffId) throws Exception {
        return complete(maintenanceId, actualOdo, cost, extraCost, serviceDate, nextDueOdo, staffId, null, null);
    }

    public boolean complete(int maintenanceId, int actualOdo, BigDecimal cost, BigDecimal extraCost, LocalDate serviceDate, int nextDueOdo, Integer staffId, String invoiceImageUrl, String notes) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                Map<String, Object> job = lockJob(conn, maintenanceId);
                if (!"InProgress".equals(job.get("Status"))) {
                    throw new IllegalStateException("Chỉ có thể nghiệm thu hạng mục đang bảo dưỡng.");
                }
                int vehicleId = (Integer) job.get("VehicleId");
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                MaintenanceRules.validateCompletion((Integer) vehicle.get("CurrentOdo"), actualOdo, nextDueOdo, serviceDate, LocalDate.now());

                StringBuilder updateSql = new StringBuilder("UPDATE VehicleMaintenances SET Status = 'Completed', OdoAtService = ?, Cost = ?, ExtraCost = ?, ServiceDate = ?, NextDueOdo = ?");
                if (staffId != null) updateSql.append(", StaffId = ?");
                if (invoiceImageUrl != null && !invoiceImageUrl.isBlank()) updateSql.append(", InvoiceImageUrl = ?");
                if (notes != null && !notes.isBlank()) updateSql.append(", Notes = ?");
                updateSql.append(" WHERE MaintenanceId = ? AND Status = 'InProgress'");
                List<Object> params = new ArrayList<>();
                params.add(actualOdo);
                params.add(cost != null ? cost : BigDecimal.ZERO);
                params.add(extraCost != null ? extraCost : BigDecimal.ZERO);
                params.add(Date.valueOf(serviceDate));
                params.add(nextDueOdo);
                if (staffId != null) params.add(staffId);
                if (invoiceImageUrl != null && !invoiceImageUrl.isBlank()) params.add(invoiceImageUrl.trim());
                if (notes != null && !notes.isBlank()) params.add(notes.trim());
                params.add(maintenanceId);

                try (PreparedStatement ps = conn.prepareStatement(updateSql.toString())) {
                    for (int i = 0; i < params.size(); i++) ps.setObject(i + 1, params.get(i));
                    ps.executeUpdate();
                }
                try (PreparedStatement ps2 = conn.prepareStatement("UPDATE Vehicles SET CurrentOdo = ? WHERE VehicleId = ?")) {
                    ps2.setInt(1, actualOdo);
                    ps2.setInt(2, vehicleId);
                    ps2.executeUpdate();
                }
                boolean released = false;
                if ("Maintenance".equals(vehicle.get("VehicleStatus")) && !hasOtherInProgress(conn, vehicleId, maintenanceId)) {
                    setVehicleStatus(conn, vehicleId, "Available");
                    released = true;
                }
                conn.commit();
                return released;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /** Hủy lịch chưa bắt đầu (bảng không có trạng thái Cancelled nên xóa hẳn bản ghi Scheduled). */
    public boolean deleteScheduled(int maintenanceId) throws Exception {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "DELETE FROM VehicleMaintenances WHERE MaintenanceId = ? AND Status = 'Scheduled'")) {
            ps.setInt(1, maintenanceId);
            return ps.executeUpdate() > 0;
        }
    }

    // ---------------------------------------------------------------- helpers

    private Map<String, Object> lockVehicle(Connection conn, int vehicleId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT VehicleId, CurrentOdo, VehicleStatus FROM Vehicles WITH (UPDLOCK, ROWLOCK) WHERE VehicleId = ?")) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new IllegalArgumentException("Không tìm thấy xe.");
                Map<String, Object> v = new HashMap<>();
                v.put("CurrentOdo", rs.getInt("CurrentOdo"));
                v.put("VehicleStatus", rs.getString("VehicleStatus"));
                return v;
            }
        }
    }

    private Map<String, Object> lockJob(Connection conn, int maintenanceId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT VehicleId, Status, OdoAtService, NextDueOdo FROM VehicleMaintenances WITH (UPDLOCK, ROWLOCK) "
                        + "WHERE MaintenanceId = ?")) {
            ps.setInt(1, maintenanceId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new IllegalArgumentException("Không tìm thấy lịch bảo dưỡng.");
                Map<String, Object> j = new HashMap<>();
                j.put("VehicleId", rs.getInt("VehicleId"));
                j.put("Status", rs.getString("Status"));
                j.put("OdoAtService", rs.getInt("OdoAtService"));
                j.put("NextDueOdo", rs.getInt("NextDueOdo"));
                return j;
            }
        }
    }

    private void ensureNoOpenJob(Connection conn, int vehicleId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT 1 FROM VehicleMaintenances WHERE VehicleId = ? AND Status IN ('Scheduled', 'InProgress')")) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) throw new IllegalStateException("Xe này đã có lịch bảo dưỡng chưa hoàn tất.");
            }
        }
    }

    private boolean hasActiveContract(Connection conn, int vehicleId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT 1 FROM Bookings WHERE VehicleId = ? AND BookingStatus = 'InProgress' AND ActualReturnDateTime IS NULL")) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private int upcomingConfirmed(Connection conn, int vehicleId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM Bookings WHERE VehicleId = ? AND BookingStatus = 'Confirmed' AND ReturnDateTime >= SYSDATETIME()")) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    private Integer lastCompletedDue(Connection conn, int vehicleId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT TOP 1 NextDueOdo FROM VehicleMaintenances WHERE VehicleId = ? AND Status = 'Completed' "
                        + "ORDER BY ServiceDate DESC, MaintenanceId DESC")) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : null;
            }
        }
    }

    private boolean hasOtherInProgress(Connection conn, int vehicleId, int excludeId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(
                "SELECT 1 FROM VehicleMaintenances WHERE VehicleId = ? AND Status = 'InProgress' AND MaintenanceId <> ?")) {
            ps.setInt(1, vehicleId);
            ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private void setVehicleStatus(Connection conn, int vehicleId, String status) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement("UPDATE Vehicles SET VehicleStatus = ? WHERE VehicleId = ?")) {
            ps.setString(1, status);
            ps.setInt(2, vehicleId);
            ps.executeUpdate();
        }
    }

    private void insert(Connection conn, int vehicleId, String type, int odo, LocalDate date, int nextDue, String status) throws Exception {
        insert(conn, vehicleId, type, odo, date, nextDue, status, null);
    }

    private void insert(Connection conn, int vehicleId, String type, int odo, LocalDate date, int nextDue, String status, Integer staffId) throws Exception {
        String sql = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status"
                + (staffId != null ? ", StaffId" : "") + ") VALUES (?, ?, ?, 0, ?, ?, ?"
                + (staffId != null ? ", ?" : "") + ")";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            ps.setString(2, type);
            ps.setInt(3, odo);
            ps.setDate(4, Date.valueOf(date));
            ps.setInt(5, nextDue);
            ps.setString(6, status);
            if (staffId != null) ps.setInt(7, staffId);
            ps.executeUpdate();
        }
    }

    private List<Map<String, Object>> query(String sql, List<Object> args) throws Exception {
        List<Map<String, Object>> rows = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < args.size(); i++) ps.setObject(i + 1, args.get(i));
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData md = rs.getMetaData();
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int c = 1; c <= md.getColumnCount(); c++) row.put(md.getColumnLabel(c), rs.getObject(c));
                    rows.add(row);
                }
            }
        }
        return rows;
    }
}
