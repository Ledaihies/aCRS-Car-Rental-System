const fs = require('fs');

const daoPath = 'src/main/java/com/swp391/acrs/dao/VehicleMaintenanceDAO.java';
let content = fs.readFileSync(daoPath, 'utf8');
let norm = content.replace(/\r\n/g, '\n');

const marker = '    /**\n     * Lấy toàn bộ lịch sử bảo dưỡng của một xe cùng các chỉ số thống kê tổng hợp:';

const newMethods = `    /**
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

`;

if (norm.includes(marker)) {
    norm = norm.replace(marker, newMethods + marker);
    const updated = norm.replace(/\r?\n/g, '\r\n');
    fs.writeFileSync(daoPath, updated, 'utf8');
    console.log('Successfully added inspection methods to VehicleMaintenanceDAO.java');
} else {
    console.error('Marker not found in VehicleMaintenanceDAO.java');
}
