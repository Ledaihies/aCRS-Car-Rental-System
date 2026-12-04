package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Map;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.ArrayList;
import java.util.HashMap;

public class AdminDashboardDAO extends DBContext {
     //hiển thị tổng số khách hàng
    public int getTotalCustomers() {
        String sql = "SELECT COUNT(*) FROM Users WHERE RoleId = 4";
        return executeCount(sql);
    }
    // hiển thị tổng số nhân viên + quản lý
    public int getTotalStaffs() {
        String sql = "SELECT COUNT(*) FROM Users WHERE RoleId IN (2, 3)";
        return executeCount(sql);
    }
    //hiển thị tổng số xe có trong hệ thống
    public int getTotalCars() {
        String sql = "SELECT COUNT(*) FROM Vehicles";
        return executeCount(sql);
    }
    //hiển thị doanh thu của tháng hiện tại, năm hiện tại
    public double getThisMonthGMV() {
        String sql = "SELECT ISNULL(SUM(TotalAmount), 0) FROM Bookings " +
                     "WHERE MONTH(CreatedAt) = MONTH(GETDATE()) AND YEAR(CreatedAt) = YEAR(GETDATE()) " +
                     "AND BookingStatus IN ('Confirmed', 'InProgress', 'Completed')";
        //tự động đóng kết nối db khi chạy xong
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Lấy doanh thu theo từng tháng (hiển thị 6 tháng gần nhất lên đến tháng hiện tại)
    public Map<Integer, Double> getMonthlyGMV() {
        Map<Integer, Double> map = new LinkedHashMap<>();
        int currentMonth = java.time.LocalDate.now().getMonthValue();
        int startMonth = Math.max(1, currentMonth - 5);
        for (int i = startMonth; i <= currentMonth; i++) {
            map.put(i, 0.0);
        }

        String sql = "SELECT MONTH(CreatedAt) as m, ISNULL(SUM(TotalAmount), 0) as total " +
                     "FROM Bookings WHERE YEAR(CreatedAt) = YEAR(GETDATE()) " +
                     "AND BookingStatus IN ('Confirmed', 'InProgress', 'Completed') " +
                     "GROUP BY MONTH(CreatedAt) ORDER BY MONTH(CreatedAt)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int m = rs.getInt("m");
                if (map.containsKey(m)) {
                    map.put(m, rs.getDouble("total"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    public double getTotalDepositsHeld() {
        String sql = "SELECT ISNULL(SUM(b.DepositAmount), 0) FROM Bookings b WHERE b.BookingStatus = 'InProgress'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public double getTotalDepositsRefunded() {
        String sql = "SELECT ISNULL(SUM(Amount), 0) FROM PaymentTransactions WHERE TransactionType IN ('Settlement_Refund', 'DEPOSIT_REFUND', 'REFUND') AND TransactionStatus = 'Success'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public double getTotalRentalRevenue() {
        String sql = "SELECT ISNULL(SUM(RentalAmount), 0) FROM Bookings WHERE BookingStatus IN ('Confirmed', 'InProgress', 'Completed')";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Lấy chi phí bảo dưỡng xe theo tháng trong năm (phục vụ tính lợi nhuận ròng - BR-68)
    public Map<Integer, Double> getMonthlyMaintenanceExpenses(int year) {
        Map<Integer, Double> map = new LinkedHashMap<>();
        int currentMonth = java.time.LocalDate.now().getMonthValue();
        int startMonth = Math.max(1, currentMonth - 5);
        for (int i = startMonth; i <= currentMonth; i++) {
            map.put(i, 0.0);
        }

        String sql = "SELECT MONTH(ServiceDate) as m, ISNULL(SUM(Cost), 0) as total " +
                     "FROM VehicleMaintenances WHERE YEAR(ServiceDate) = ? " +
                     "GROUP BY MONTH(ServiceDate) ORDER BY MONTH(ServiceDate)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, year);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int m = rs.getInt("m");
                    if (map.containsKey(m)) {
                        map.put(m, rs.getDouble("total"));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // Doanh thu phân bổ theo dòng xe (Sedan, SUV, Crossover, Hatchback, v.v.)
    public Map<String, Double> getRevenueByVehicleType() {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = "SELECT ct.TypeName, ISNULL(SUM(b.RentalAmount), 0) AS total " +
                     "FROM CarTypes ct " +
                     "LEFT JOIN VehicleModels vm ON ct.TypeId = vm.TypeId " +
                     "LEFT JOIN Vehicles v ON vm.ModelId = v.ModelId " +
                     "LEFT JOIN Bookings b ON v.VehicleId = b.VehicleId AND b.BookingStatus IN ('Confirmed', 'InProgress', 'Completed') " +
                     "GROUP BY ct.TypeName ORDER BY total DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString("TypeName"), rs.getDouble("total"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // Doanh thu theo ngày (số ngày gần nhất)
    public Map<String, Double> getDailyRevenue(int days) {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = "SELECT FORMAT(CreatedAt, 'dd/MM') as dayStr, ISNULL(SUM(TotalAmount), 0) as total " +
                     "FROM Bookings WHERE CreatedAt >= DATEADD(day, -?, GETDATE()) " +
                     "AND BookingStatus IN ('Confirmed', 'InProgress', 'Completed') " +
                     "GROUP BY FORMAT(CreatedAt, 'dd/MM'), CAST(CreatedAt AS DATE) " +
                     "ORDER BY CAST(CreatedAt AS DATE) ASC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, days);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getString("dayStr"), rs.getDouble("total"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // Lấy chi phí bảo dưỡng riêng theo tháng trong năm (loại trừ đăng kiểm)
    public Map<Integer, Double> getMonthlyMaintenanceOnlyExpenses(int year) {
        Map<Integer, Double> map = new LinkedHashMap<>();
        int currentMonth = java.time.LocalDate.now().getMonthValue();
        int startMonth = Math.max(1, currentMonth - 5);
        for (int i = startMonth; i <= currentMonth; i++) {
            map.put(i, 0.0);
        }

        String sql = "SELECT MONTH(ServiceDate) as m, ISNULL(SUM(Cost), 0) as total " +
                     "FROM VehicleMaintenances WHERE YEAR(ServiceDate) = ? " +
                     "AND Status = 'Completed' AND MaintenanceType NOT LIKE N'%Đăng kiểm%' " +
                     "GROUP BY MONTH(ServiceDate) ORDER BY MONTH(ServiceDate)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, year);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int m = rs.getInt("m");
                    if (map.containsKey(m)) {
                        map.put(m, rs.getDouble("total"));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // Lấy chi phí đăng kiểm riêng theo tháng trong năm
    public Map<Integer, Double> getMonthlyInspectionExpenses(int year) {
        Map<Integer, Double> map = new LinkedHashMap<>();
        int currentMonth = java.time.LocalDate.now().getMonthValue();
        int startMonth = Math.max(1, currentMonth - 5);
        for (int i = startMonth; i <= currentMonth; i++) {
            map.put(i, 0.0);
        }

        String sql = "SELECT MONTH(ServiceDate) as m, ISNULL(SUM(Cost), 0) as total " +
                     "FROM VehicleMaintenances WHERE YEAR(ServiceDate) = ? " +
                     "AND Status = 'Completed' AND MaintenanceType LIKE N'%Đăng kiểm%' " +
                     "GROUP BY MONTH(ServiceDate) ORDER BY MONTH(ServiceDate)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, year);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int m = rs.getInt("m");
                    if (map.containsKey(m)) {
                        map.put(m, rs.getDouble("total"));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    // Chi phí bảo dưỡng tháng này (tất cả bảo dưỡng trừ đăng kiểm)
    public double getThisMonthMaintenanceOnlyExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND MaintenanceType NOT LIKE N'%Đăng kiểm%' " +
                     "AND ServiceDate >= DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Chi phí sửa chữa sự cố xe tháng này
    public double getThisMonthIncidentRepairExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND (MaintenanceType LIKE N'%Khắc phục sự cố%' OR MaintenanceType LIKE N'%Sự cố%') " +
                     "AND ServiceDate >= DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Tổng chi phí sửa chữa sự cố xe lũy kế
    public double getTotalIncidentRepairExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND (MaintenanceType LIKE N'%Khắc phục sự cố%' OR MaintenanceType LIKE N'%Sự cố%')";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Chi phí bảo dưỡng định kỳ tháng này
    public double getThisMonthRegularMaintenanceExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND MaintenanceType NOT LIKE N'%Đăng kiểm%' " +
                     "AND MaintenanceType NOT LIKE N'%Khắc phục sự cố%' AND MaintenanceType NOT LIKE N'%Sự cố%' " +
                     "AND ServiceDate >= DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Tổng chi phí bảo dưỡng định kỳ lũy kế
    public double getTotalRegularMaintenanceExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND MaintenanceType NOT LIKE N'%Đăng kiểm%' " +
                     "AND MaintenanceType NOT LIKE N'%Khắc phục sự cố%' AND MaintenanceType NOT LIKE N'%Sự cố%'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Tiền khách đền bù thiệt hại tháng này (từ quyết toán cọc)
    public double getThisMonthDamageCompensation() {
        String sql = "SELECT ISNULL(SUM(ds.DeductedDamage), 0) FROM DepositSettlements ds " +
                     "JOIN Bookings b ON ds.BookingId = b.BookingId " +
                     "WHERE MONTH(COALESCE(ds.StaffSettledAt, b.ActualReturnDateTime, b.ReturnDateTime)) = MONTH(SYSDATETIME()) " +
                     "AND YEAR(COALESCE(ds.StaffSettledAt, b.ActualReturnDateTime, b.ReturnDateTime)) = YEAR(SYSDATETIME())";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Tổng tiền khách đền bù thiệt hại lũy kế
    public double getTotalDamageCompensation() {
        String sql = "SELECT ISNULL(SUM(DeductedDamage), 0) FROM DepositSettlements";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Chi phí đăng kiểm tháng này
    public double getThisMonthInspectionExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND MaintenanceType LIKE N'%Đăng kiểm%' " +
                     "AND ServiceDate >= DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Tổng chi phí bảo dưỡng lũy kế
    public double getTotalMaintenanceOnlyExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND MaintenanceType NOT LIKE N'%Đăng kiểm%'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Tổng chi phí đăng kiểm lũy kế
    public double getTotalInspectionExpense() {
        String sql = "SELECT ISNULL(SUM(Cost), 0) FROM VehicleMaintenances " +
                     "WHERE Status = 'Completed' AND MaintenanceType LIKE N'%Đăng kiểm%'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Danh sách các đợt chi phí bảo dưỡng & đăng kiểm hoàn tất phục vụ đối soát
    public List<Map<String, Object>> getFleetExpenseRecords() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT vm.MaintenanceId, vm.VehicleId, v.LicensePlate, m.ModelName, " +
                     "vm.MaintenanceType, vm.Cost, vm.ExtraCost, vm.ServiceDate, vm.InvoiceImageUrl, " +
                     "vm.Notes, " +
                     "u.FullName as StaffName, " +
                     "CASE " +
                     "    WHEN vm.MaintenanceType LIKE N'%Đăng kiểm%' THEN N'Đăng kiểm xe' " +
                     "    WHEN vm.MaintenanceType LIKE N'%Khắc phục sự cố%' OR vm.MaintenanceType LIKE N'%Sự cố%' THEN N'Sửa chữa sự cố' " +
                     "    ELSE N'Bảo dưỡng định kỳ' END as Category " +
                     "FROM VehicleMaintenances vm " +
                     "JOIN Vehicles v ON vm.VehicleId = v.VehicleId " +
                     "JOIN VehicleModels m ON v.ModelId = m.ModelId " +
                     "LEFT JOIN Users u ON vm.StaffId = u.UserId " +
                     "WHERE vm.Status = 'Completed' AND vm.Cost > 0 " +
                     "ORDER BY vm.ServiceDate DESC, vm.MaintenanceId DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                int mId = rs.getInt("MaintenanceId");
                int vId = rs.getInt("VehicleId");
                String plate = rs.getString("LicensePlate");
                String model = rs.getString("ModelName");
                String mType = rs.getString("MaintenanceType");
                BigDecimal cost = rs.getBigDecimal("Cost");
                BigDecimal extraCost = rs.getBigDecimal("ExtraCost");
                java.sql.Date sDate = rs.getDate("ServiceDate");
                String invoiceUrl = rs.getString("InvoiceImageUrl");
                String staff = rs.getString("StaffName");
                String category = rs.getString("Category");
                String notes = rs.getString("Notes");

                boolean isInspection = "Đăng kiểm xe".equals(category);
                boolean isIncident = "Sửa chữa sự cố".equals(category);
                boolean isRegular = "Bảo dưỡng định kỳ".equals(category);

                // Lưu cả camelCase và PascalCase để JSP EL truy xuất an toàn
                map.put("maintenanceId", mId);
                map.put("MaintenanceId", mId);
                map.put("vehicleId", vId);
                map.put("VehicleId", vId);
                map.put("licensePlate", plate);
                map.put("LicensePlate", plate);
                map.put("modelName", model);
                map.put("ModelName", model);
                map.put("maintenanceType", mType);
                map.put("MaintenanceType", mType);
                map.put("cost", cost);
                map.put("Cost", cost);
                map.put("extraCost", extraCost);
                map.put("ExtraCost", extraCost);
                map.put("serviceDate", sDate);
                map.put("ServiceDate", sDate);
                map.put("maintenanceDate", sDate);
                map.put("MaintenanceDate", sDate);
                map.put("invoiceImageUrl", invoiceUrl);
                map.put("InvoiceImageUrl", invoiceUrl);
                map.put("staffName", (staff != null && !staff.isBlank()) ? staff : "Hệ thống");
                map.put("StaffName", (staff != null && !staff.isBlank()) ? staff : "Hệ thống");
                map.put("category", category);
                map.put("Category", category);
                map.put("notes", notes != null ? notes : "");
                map.put("Notes", notes != null ? notes : "");
                map.put("isInspection", isInspection);
                map.put("inspection", isInspection);
                map.put("isIncidentRepair", isIncident);
                map.put("incidentRepair", isIncident);
                map.put("isRegularMaintenance", isRegular);
                map.put("regularMaintenance", isRegular);

                list.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Danh sách đối soát các khoản đền bù thiệt hại từ khách hàng
    public List<Map<String, Object>> getCustomerDamageSettlementRecords() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT ds.SettlementId, b.BookingId, b.BookingCode, u.FullName AS CustomerName, " +
                     "v.LicensePlate, vm.ModelName, " +
                     "ds.InitialDeposit, ds.DeductedDamage, ds.DeductedCharges, ds.RefundAmount, ds.SettlementStatus, " +
                     "COALESCE(ds.StaffSettledAt, b.ActualReturnDateTime, b.ReturnDateTime) AS SettledDate " +
                     "FROM DepositSettlements ds " +
                     "JOIN Bookings b ON ds.BookingId = b.BookingId " +
                     "LEFT JOIN Users u ON b.CustomerId = u.UserId " +
                     "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId " +
                     "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "WHERE ds.DeductedDamage > 0 " +
                     "ORDER BY SettledDate DESC, ds.SettlementId DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                int sId = rs.getInt("SettlementId");
                int bId = rs.getInt("BookingId");
                String bCode = rs.getString("BookingCode");
                String cName = rs.getString("CustomerName");
                String plate = rs.getString("LicensePlate");
                String model = rs.getString("ModelName");
                BigDecimal damage = rs.getBigDecimal("DeductedDamage");
                BigDecimal initDep = rs.getBigDecimal("InitialDeposit");
                BigDecimal charges = rs.getBigDecimal("DeductedCharges");
                BigDecimal refund = rs.getBigDecimal("RefundAmount");
                String status = rs.getString("SettlementStatus");
                java.sql.Timestamp sDate = rs.getTimestamp("SettledDate");

                map.put("settlementId", sId);
                map.put("bookingId", bId);
                map.put("bookingCode", bCode);
                map.put("customerName", cName != null ? cName : "Khách hàng");
                map.put("licensePlate", plate != null ? plate : "---");
                map.put("modelName", model != null ? model : "---");
                map.put("deductedDamage", damage != null ? damage : BigDecimal.ZERO);
                map.put("initialDeposit", initDep != null ? initDep : BigDecimal.ZERO);
                map.put("deductedCharges", charges != null ? charges : BigDecimal.ZERO);
                map.put("refundAmount", refund != null ? refund : BigDecimal.ZERO);
                map.put("settlementStatus", status);
                map.put("settledDate", sDate);

                list.add(map);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private int executeCount(String sql) {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}
