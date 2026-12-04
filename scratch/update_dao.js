const fs = require('fs');

const file = 'src/main/java/com/swp391/acrs/dao/VehicleMaintenanceDAO.java';
let content = fs.readFileSync(file, 'utf8');
const isCRLF = content.includes('\r\n');
content = content.replace(/\r\n/g, '\n');

// 1. Update listVehicles
const oldListVehicles = `    /** Xe có thể chọn khi tạo lịch (bỏ xe đã xóa / ngưng hoạt động / đang thuê), kèm số lần đã bảo dưỡng và mốc 6 tháng tiếp theo. */
    public List<Map<String, Object>> listVehicles() throws Exception {
        String sql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
                + "last.ServiceDate AS LastServiceDate, "
                + "DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date))) AS NextDueDate6M, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date)))) AS RemainingDays6M "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.ServiceDate FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Rented') "
                + "AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId "
                + "AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL) "
                + "ORDER BY v.LicensePlate";
        return query(sql, List.of());
    }`;

const newListVehicles = `    /** Xe có thể chọn khi tạo lịch (bỏ xe đã xóa / ngưng hoạt động / đang thuê), kèm số lần đã bảo dưỡng và hạn đăng kiểm. */
    public List<Map<String, Object>> listVehicles() throws Exception {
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
    }`;

if (content.includes(oldListVehicles)) {
    content = content.replace(oldListVehicles, newListVehicles);
    console.log('Replaced listVehicles');
} else {
    console.error('Could not find oldListVehicles');
}

// 2. Update dueSoon and add inspectionDueSoon + updateInspectionDate
const oldDueSoon = `    /**
     * Xe sắp tới mốc bảo dưỡng theo ODO (còn <= thresholdKm) HOẶC theo chu kỳ 6 tháng (còn <= thresholdDays),
     * kể cả khi xe chưa chạy hết số km ODO.
     */
    public List<Map<String, Object>> dueSoon(int thresholdKm) throws Exception {
        return dueSoon(thresholdKm, MaintenanceRules.DUE_SOON_DAYS);
    }

    public List<Map<String, Object>> dueSoon(int thresholdKm, int thresholdDays) throws Exception {
        String sql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, "
                + "COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) AS NextDueOdo, "
                + "COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) - v.CurrentOdo AS RemainingKm, "
                + "last.ServiceDate AS LastServiceDate, "
                + "DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date))) AS NextDueDate, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date)))) AS RemainingDays, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.NextDueOdo, x.ServiceDate FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId "
                + "AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Rented') "
                + "AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId "
                + "AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL) "
                + "AND NOT EXISTS (SELECT 1 FROM VehicleMaintenances p WHERE p.VehicleId = v.VehicleId "
                + "AND p.Status IN ('Scheduled', 'InProgress')) "
                + "AND (((COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) - v.CurrentOdo) <= ?) "
                + "OR (DATEDIFF(day, CAST(SYSDATETIME() AS date), DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date)))) <= ?)) "
                + "ORDER BY RemainingKm ASC, RemainingDays ASC";
        return query(sql, List.of(thresholdKm, thresholdDays));
    }`;

const newDueSoon = `    /**
     * Xe sắp tới mốc bảo dưỡng định kỳ chu kỳ 10.000 km theo ODO (còn <= thresholdKm hoặc đã quá mốc).
     * Mặc định là chu kỳ 10.000 km thuần túy theo ODO, không phụ thuộc vào 6 tháng.
     */
    public List<Map<String, Object>> dueSoon(int thresholdKm) throws Exception {
        String sql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, "
                + "COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) AS NextDueOdo, "
                + "COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) - v.CurrentOdo AS RemainingKm, "
                + "last.ServiceDate AS LastServiceDate, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.NextDueOdo, x.ServiceDate FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId "
                + "AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Rented') "
                + "AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId "
                + "AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL) "
                + "AND NOT EXISTS (SELECT 1 FROM VehicleMaintenances p WHERE p.VehicleId = v.VehicleId "
                + "AND p.Status IN ('Scheduled', 'InProgress')) "
                + "AND ((COALESCE(last.NextDueOdo, CASE WHEN v.CurrentOdo >= 10000 THEN ((v.CurrentOdo / 10000) * 10000) ELSE 10000 END) - v.CurrentOdo) <= ?) "
                + "ORDER BY RemainingKm ASC, v.LicensePlate ASC";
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
        String sql = "UPDATE Vehicles SET InspectionDate = ? WHERE VehicleId = ?";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setDate(1, Date.valueOf(newInspectionDate));
                ps.setInt(2, vehicleId);
                int updated = ps.executeUpdate();

                String type = "Định kỳ: Đăng kiểm xe & kiểm định an toàn kỹ thuật (Hạn mới: " + newInspectionDate.getDayOfMonth() + "/" + newInspectionDate.getMonthValue() + "/" + newInspectionDate.getYear() + ")";
                String insertSql = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status, StaffId, Notes) "
                        + "VALUES (?, ?, (SELECT CurrentOdo FROM Vehicles WHERE VehicleId = ?), ?, ?, (SELECT CurrentOdo FROM Vehicles WHERE VehicleId = ?) + ?, 'Completed', ?, ?)";
                try (PreparedStatement psM = conn.prepareStatement(insertSql)) {
                    psM.setInt(1, vehicleId);
                    psM.setString(2, type);
                    psM.setInt(3, vehicleId);
                    psM.setBigDecimal(4, cost != null ? cost : BigDecimal.ZERO);
                    psM.setDate(5, Date.valueOf(LocalDate.now()));
                    psM.setInt(6, vehicleId);
                    psM.setInt(7, MaintenanceRules.DEFAULT_INTERVAL_KM);
                    if (staffId != null) psM.setInt(8, staffId); else psM.setNull(8, java.sql.Types.INTEGER);
                    psM.setString(9, (note != null && !note.isBlank()) ? note : "Đã hoàn tất đăng kiểm định kỳ tại trung tâm đăng kiểm phương tiện.");
                    psM.executeUpdate();
                }
                conn.commit();
                return updated > 0;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }`;

if (content.includes(oldDueSoon)) {
    content = content.replace(oldDueSoon, newDueSoon);
    console.log('Replaced dueSoon and added inspection methods');
} else {
    console.error('Could not find oldDueSoon');
}

// 3. Update getVehicleMaintenanceHistory
const oldHistorySql = `        String vehicleSql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, v.ParkingLocation, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
                + "(SELECT COALESCE(SUM(c.Cost + COALESCE(c.ExtraCost, 0)), 0) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS TotalCost, "
                + "last.ServiceDate AS LastServiceDate, last.OdoAtService AS LastOdoAtService, last.NextDueOdo, "
                + "last.NextDueOdo - v.CurrentOdo AS RemainingKm, "
                + "DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date))) AS NextDueDate, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), DATEADD(month, 6, COALESCE(last.ServiceDate, v.InspectionDate, CAST(v.CreatedAt AS date)))) AS RemainingDays "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.ServiceDate, x.OdoAtService, x.NextDueOdo FROM VehicleMaintenances x "
                + "WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleId = ?";`;

const newHistorySql = `        String vehicleSql = "SELECT v.VehicleId, v.LicensePlate, m.ModelName, v.CurrentOdo, v.VehicleStatus, v.ParkingLocation, v.InspectionDate, "
                + "(SELECT COUNT(*) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS CompletedCount, "
                + "(SELECT COALESCE(SUM(c.Cost + COALESCE(c.ExtraCost, 0)), 0) FROM VehicleMaintenances c WHERE c.VehicleId = v.VehicleId AND c.Status = 'Completed') AS TotalCost, "
                + "last.ServiceDate AS LastServiceDate, last.OdoAtService AS LastOdoAtService, last.NextDueOdo, "
                + "last.NextDueOdo - v.CurrentOdo AS RemainingKm, "
                + "DATEDIFF(day, CAST(SYSDATETIME() AS date), v.InspectionDate) AS RemainingInspectionDays "
                + "FROM Vehicles v "
                + "JOIN VehicleModels m ON m.ModelId = v.ModelId "
                + "OUTER APPLY (SELECT TOP 1 x.ServiceDate, x.OdoAtService, x.NextDueOdo FROM VehicleMaintenances x "
                + "WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC) last "
                + "WHERE v.VehicleId = ?";`;

if (content.includes(oldHistorySql)) {
    content = content.replace(oldHistorySql, newHistorySql);
    console.log('Replaced historySql in getVehicleMaintenanceHistory');
} else {
    console.error('Could not find oldHistorySql');
}

if (isCRLF) {
    content = content.replace(/\n/g, '\r\n');
}

fs.writeFileSync(file, content, 'utf8');
console.log('Successfully written updated VehicleMaintenanceDAO.java');
