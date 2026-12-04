package com.swp391.acrs.dao;

import com.swp391.acrs.model.RentalPolicy;
import com.swp391.acrs.model.Vehicle;
import com.swp391.acrs.model.VehicleDTO;
import com.swp391.acrs.model.VehicleModel;
import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * VehicleDAO - Xử lý toàn bộ nghiệp vụ CSDL liên quan đến xe (Vehicles)
 * Phục vụ các Use Case: UC51 (View vehicle list), UC52 (Add vehicle), UC53 (Update vehicle)
 */
public class VehicleDAO extends DBContext {

    /**
     * Tự động đồng bộ trạng thái xe: nếu xe đang ở trạng thái Sẵn sàng (Available)
     * nhưng đã đến hoặc vượt mốc bảo dưỡng định kỳ (CurrentOdo >= NextDueOdo)
     * hoặc đã đến/quá hạn đăng kiểm (InspectionDate <= hôm nay) thì tự động chuyển
     * sang trạng thái Bảo dưỡng (Maintenance) và khóa không cho khách hàng đặt thuê.
     */
    public void syncMaintenanceDueVehicles() {
        String sql = "UPDATE v SET v.VehicleStatus = 'Maintenance' " +
                     "FROM Vehicles v " +
                     "OUTER APPLY ( " +
                     "    SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x " +
                     "    WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' " +
                     "    ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC " +
                     ") last " +
                     "WHERE v.VehicleStatus = 'Available' " +
                     "  AND ( " +
                     "      v.CurrentOdo >= COALESCE(last.NextDueOdo, 10000) " +
                     "      OR (v.InspectionDate IS NOT NULL AND v.InspectionDate <= CAST(SYSDATETIME() AS DATE)) " +
                     "  ) " +
                     "  AND NOT EXISTS ( " +
                     "      SELECT 1 FROM Bookings b " +
                     "      WHERE b.VehicleId = v.VehicleId " +
                     "        AND b.BookingStatus = 'InProgress' " +
                     "        AND b.ActualReturnDateTime IS NULL " +
                     "  )";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps != null) {
                ps.executeUpdate();
            }
        } catch (Exception ignored) {}
    }

    /**
     * Kiểm tra xe có đang chạm/vượt mốc bảo dưỡng định kỳ theo ODO hoặc quá hạn đăng kiểm hay không.
     */
    public boolean isVehicleMaintenanceDue(int vehicleId) {
        String sql = "SELECT 1 FROM Vehicles v " +
                     "OUTER APPLY ( " +
                     "    SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x " +
                     "    WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' " +
                     "    ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC " +
                     ") last " +
                     "WHERE v.VehicleId = ? " +
                     "  AND ( " +
                     "      v.CurrentOdo >= COALESCE(last.NextDueOdo, 10000) " +
                     "      OR (v.InspectionDate IS NOT NULL AND v.InspectionDate <= CAST(SYSDATETIME() AS DATE)) " +
                     "  )";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps != null) {
                ps.setInt(1, vehicleId);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs != null && rs.next();
                }
            }
        } catch (Exception ignored) {}
        return false;
    }

    // =========================================================================
    // UC51 - Lấy danh sách xe với đầy đủ thông tin (JOIN nhiều bảng)
    // Hỗ trợ tìm kiếm theo biển số/tên xe và lọc theo trạng thái
    // =========================================================================
    public List<VehicleDTO> getVehicleList(String searchKeyword, String statusFilter) {
        syncMaintenanceDueVehicles();
        List<VehicleDTO> list = new ArrayList<>();

        StringBuilder sql = new StringBuilder(
            "SELECT DISTINCT " +
            "  v.VehicleId, v.ModelId, v.LicensePlate, v.Color, " +
            "  v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation, " +
            "  v.InspectionDate, v.ChassisNumber, v.EngineNumber, " +
            "  vm.ModelName, vm.ModelYear, vm.Transmission, vm.FuelType, " +
            "  cb.BrandName, ct.TypeName, sc.SeatCount, " +
            "  rpc.BasePriceDaily, rp.DepositAmount, vi.ImageUrl AS PrimaryImageUrl " +
            "FROM Vehicles v " +
            "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
            "JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
            "JOIN CarTypes ct ON vm.TypeId = ct.TypeId " +
            "JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId " +
            "LEFT JOIN RentalPriceConfigs rpc ON vm.ModelId = rpc.ModelId AND rpc.Status = 'Active' " +
            "LEFT JOIN RentalPolicies rp ON vm.PolicyId = rp.PolicyId " +
            "LEFT JOIN VehicleImages vi ON vi.VehicleId = v.VehicleId AND vi.IsPrimary = 1 " +
            "WHERE 1=1 ");

        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            sql.append(" AND (v.LicensePlate LIKE ? OR vm.ModelName LIKE ? OR cb.BrandName LIKE ?)");
        }
        if ("all_including_inactive".equalsIgnoreCase(statusFilter)) {
            // Không áp điều kiện lọc trạng thái, hiển thị toàn bộ
        } else if (statusFilter != null && !statusFilter.trim().isEmpty() && !"all".equalsIgnoreCase(statusFilter)) {
            sql.append(" AND v.VehicleStatus = ?");
        } else {
            // Mặc định (khi không lọc hoặc chọn "all"): Loại trừ xe đã ngừng kinh doanh (Inactive - BR-63)
            sql.append(" AND v.VehicleStatus != 'Inactive'");
        }
        sql.append(" ORDER BY v.VehicleId ASC");

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
                String kw = "%" + searchKeyword.trim() + "%";
                ps.setString(paramIndex++, kw);
                ps.setString(paramIndex++, kw);
                ps.setString(paramIndex++, kw);
            }
            if (statusFilter != null && !statusFilter.trim().isEmpty() && !"all".equalsIgnoreCase(statusFilter) && !"all_including_inactive".equalsIgnoreCase(statusFilter)) {
                ps.setString(paramIndex++, statusFilter.trim());
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    VehicleDTO dto = new VehicleDTO();
                    dto.setVehicleId(rs.getInt("VehicleId"));
                    dto.setModelId(rs.getInt("ModelId"));
                    dto.setLicensePlate(rs.getString("LicensePlate"));
                    dto.setColor(rs.getString("Color"));
                    dto.setCurrentOdo(rs.getInt("CurrentOdo"));
                    dto.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    java.sql.Date d = rs.getDate("InspectionDate");
                    if(d != null) dto.setInspectionDate(new java.util.Date(d.getTime()));
                    dto.setChassisNumber(rs.getString("ChassisNumber"));
                    dto.setEngineNumber(rs.getString("EngineNumber"));
                    dto.setVehicleStatus(rs.getString("VehicleStatus"));
                    dto.setParkingLocation(rs.getString("ParkingLocation"));
                    dto.setModelName(rs.getString("ModelName"));
                    dto.setModelYear(rs.getInt("ModelYear"));
                    dto.setBrandName(rs.getString("BrandName"));
                    dto.setTypeName(rs.getString("TypeName"));
                    dto.setSeatCount(rs.getInt("SeatCount"));
                    dto.setTransmission(rs.getString("Transmission"));
                    dto.setFuelType(rs.getString("FuelType"));
                    dto.setBasePriceDaily(rs.getDouble("BasePriceDaily"));
                    dto.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                    dto.setPrimaryImageUrl(rs.getString("PrimaryImageUrl"));
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =========================================================================
    // UC52 - Thêm xe mới vào đội xe
    // =========================================================================
    public int addVehicle(Vehicle vehicle) throws Exception {
        if (isLicensePlateExists(vehicle.getLicensePlate(), 0)) {
            throw new Exception("Biển số xe '" + vehicle.getLicensePlate() + "' đã tồn tại trong hệ thống!");
        }

        String sql = "INSERT INTO Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation) " +
                     "OUTPUT INSERTED.VehicleId " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicle.getModelId());
            ps.setString(2, vehicle.getLicensePlate().trim().toUpperCase());
            ps.setString(3, vehicle.getColor());
            ps.setInt(4, vehicle.getCurrentOdo());
            ps.setInt(5, vehicle.getCurrentFuelPercent());
            String initStatus = vehicle.getVehicleStatus() != null ? vehicle.getVehicleStatus() : "Available";
            if ("Available".equalsIgnoreCase(initStatus) && vehicle.getCurrentOdo() >= 10000) {
                initStatus = "Maintenance";
            }
            ps.setString(6, initStatus);
            ps.setString(7, vehicle.getParkingLocation());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        throw new Exception("Không thể tạo xe mới. Vui lòng thử lại.");
    }

    // =========================================================================
    // UC52 (mới) - Thêm xe đầy đủ theo form 3-section:
    //   1. INSERT VehicleModels (tên, hãng, năm, loại, chỗ, hộp số, nhiên liệu)
    //   2. INSERT RentalPriceConfigs (giá ngày, giá giờ)
    //   3. INSERT Vehicles (biển số, màu, trạng thái, odo, fuel, bãi đỗ)
    // Thực hiện trong 1 transaction, rollback nếu lỗi.
    // =========================================================================
    public int addFullVehicle(VehicleModel model, BigDecimal priceDaily,
                              BigDecimal priceHourly, Vehicle vehicle, BigDecimal depositAmount) throws Exception {
        if (isLicensePlateExists(vehicle.getLicensePlate(), 0)) {
            throw new Exception("Biển số xe '" + vehicle.getLicensePlate() + "' đã tồn tại!");
        }

        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            // Step 1: INSERT VehicleModels
            int policyId = model.getPolicyId();
            if (depositAmount != null && depositAmount.compareTo(BigDecimal.ZERO) >= 0) {
                String sqlCreatePolicy = "INSERT INTO RentalPolicies (PolicyName, DepositAmount, LateFeePerHour, Status) OUTPUT INSERTED.PolicyId VALUES (?, ?, 100000, 'Active')";
                try (PreparedStatement psCreate = conn.prepareStatement(sqlCreatePolicy)) {
                    psCreate.setString(1, "Policy for " + vehicle.getLicensePlate());
                    psCreate.setBigDecimal(2, depositAmount);
                    try (ResultSet rsCreate = psCreate.executeQuery()) {
                        if (rsCreate.next()) {
                            policyId = rsCreate.getInt(1);
                        }
                    }
                }
            } else if (policyId <= 0) {
                String sqlGetPolicy = "SELECT TOP 1 PolicyId FROM RentalPolicies WHERE Status = 'Active' ORDER BY PolicyId ASC";
                try (PreparedStatement psPolicy = conn.prepareStatement(sqlGetPolicy);
                     ResultSet rsPolicy = psPolicy.executeQuery()) {
                    if (rsPolicy.next()) {
                        policyId = rsPolicy.getInt(1);
                    } else {
                        policyId = 1;
                    }
                }
            }

            int modelId = -1;
            String sqlFindModel = "SELECT TOP 1 ModelId FROM VehicleModels WHERE LOWER(LTRIM(RTRIM(ModelName))) = LOWER(LTRIM(RTRIM(?))) AND BrandId = ?";
            try (PreparedStatement psFind = conn.prepareStatement(sqlFindModel)) {
                psFind.setString(1, model.getModelName().trim());
                psFind.setInt(2, model.getBrandId());
                try (ResultSet rsFind = psFind.executeQuery()) {
                    if (rsFind.next()) {
                        modelId = rsFind.getInt("ModelId");
                    }
                }
            }

            if (modelId <= 0) {
                String sqlModel = "INSERT INTO VehicleModels (BrandId, TypeId, CapacityId, PolicyId, ModelName, ModelYear, " +
                                  "Transmission, FuelType, FuelConsumption) " +
                                  "OUTPUT INSERTED.ModelId " +
                                  "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(sqlModel)) {
                    ps.setInt(1, model.getBrandId());
                    ps.setInt(2, model.getTypeId());
                    ps.setInt(3, model.getCapacityId());
                    ps.setInt(4, policyId);
                    ps.setString(5, model.getModelName().trim());
                    ps.setInt(6, model.getModelYear());
                    ps.setString(7, model.getTransmission());
                    ps.setString(8, model.getFuelType());
                    ps.setString(9, model.getFuelConsumption());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) throw new Exception("Không thể tạo dòng xe.");
                        modelId = rs.getInt(1);
                    }
                }

                // Step 2: INSERT RentalPriceConfigs
                String sqlPrice = "INSERT INTO RentalPriceConfigs (ModelId, BasePriceDaily, BasePriceHourly, EffectiveFrom, EffectiveTo, Status) " +
                                  "VALUES (?, ?, ?, GETDATE(), DATEADD(year, 10, GETDATE()), 'Active')";
                try (PreparedStatement ps = conn.prepareStatement(sqlPrice)) {
                    ps.setInt(1, modelId);
                    ps.setBigDecimal(2, priceDaily);
                    ps.setBigDecimal(3, priceHourly);
                    ps.executeUpdate();
                }
            } else {
                // Đã có dòng xe, cập nhật giá mới nếu có truyền vào
                if (priceDaily != null && priceDaily.compareTo(BigDecimal.ZERO) > 0) {
                    String sqlUpPrice = "UPDATE RentalPriceConfigs SET BasePriceDaily = ?, BasePriceHourly = ? WHERE ModelId = ? AND Status = 'Active'";
                    try (PreparedStatement psUpPrice = conn.prepareStatement(sqlUpPrice)) {
                        psUpPrice.setBigDecimal(1, priceDaily);
                        psUpPrice.setBigDecimal(2, priceHourly);
                        psUpPrice.setInt(3, modelId);
                        int affected = psUpPrice.executeUpdate();
                        if (affected == 0) {
                            String sqlInsPrice = "INSERT INTO RentalPriceConfigs (ModelId, BasePriceDaily, BasePriceHourly, EffectiveFrom, EffectiveTo, Status) VALUES (?, ?, ?, GETDATE(), DATEADD(year, 10, GETDATE()), 'Active')";
                            try (PreparedStatement psIns = conn.prepareStatement(sqlInsPrice)) {
                                psIns.setInt(1, modelId);
                                psIns.setBigDecimal(2, priceDaily);
                                psIns.setBigDecimal(3, priceHourly);
                                psIns.executeUpdate();
                            }
                        }
                    }
                }
            }

            // Step 3: INSERT Vehicles
            String sqlVehicle = "INSERT INTO Vehicles (ModelId, LicensePlate, Color, CurrentOdo, " +
                                "CurrentFuelPercent, VehicleStatus, ParkingLocation, InspectionDate, ChassisNumber, EngineNumber) " +
                                "OUTPUT INSERTED.VehicleId VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            int vehicleId;
            try (PreparedStatement ps = conn.prepareStatement(sqlVehicle)) {
                ps.setInt(1, modelId);
                ps.setString(2, vehicle.getLicensePlate().trim().toUpperCase());
                ps.setString(3, vehicle.getColor());
                ps.setInt(4, vehicle.getCurrentOdo());
                ps.setInt(5, vehicle.getCurrentFuelPercent());
                String initFullStatus = vehicle.getVehicleStatus() != null ? vehicle.getVehicleStatus() : "Available";
                boolean inspOverdue = vehicle.getInspectionDate() != null && !vehicle.getInspectionDate().after(new java.util.Date());
                if ("Available".equalsIgnoreCase(initFullStatus) && (vehicle.getCurrentOdo() >= 10000 || inspOverdue)) {
                    initFullStatus = "Maintenance";
                }
                ps.setString(6, initFullStatus);
                ps.setString(7, vehicle.getParkingLocation() != null ? vehicle.getParkingLocation() : "Bãi đỗ trung tâm");
                if (vehicle.getInspectionDate() != null) {
                    ps.setDate(8, new java.sql.Date(vehicle.getInspectionDate().getTime()));
                } else {
                    ps.setNull(8, java.sql.Types.DATE);
                }
                ps.setString(9, vehicle.getChassisNumber());
                ps.setString(10, vehicle.getEngineNumber());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) throw new Exception("Không thể tạo xe.");
                    vehicleId = rs.getInt(1);
                }
            }

            conn.commit();
            return vehicleId;

        } catch (Exception e) {
            if (conn != null) try { conn.rollback(); } catch (Exception ignored) {}
            throw e;
        } finally {
            if (conn != null) try { conn.setAutoCommit(true); conn.close(); } catch (Exception ignored) {}
        }
    }

    // =========================================================================
    // UC53 - Cập nhật thông tin xe hiện có
    // =========================================================================
    public boolean updateVehicle(Vehicle vehicle) throws Exception {
        if (isLicensePlateExists(vehicle.getLicensePlate(), vehicle.getVehicleId())) {
            throw new Exception("Biển số xe '" + vehicle.getLicensePlate() + "' đã được dùng bởi xe khác!");
        }

        String sql = "UPDATE Vehicles " +
                     "SET ModelId = ?, LicensePlate = ?, Color = ?, " +
                     "CurrentOdo = ?, CurrentFuelPercent = ?, " +
                     "VehicleStatus = ?, ParkingLocation = ?, " +
                     "InspectionDate = ?, ChassisNumber = ?, EngineNumber = ? " +
                     "WHERE VehicleId = ?";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicle.getModelId());
            ps.setString(2, vehicle.getLicensePlate().trim().toUpperCase());
            ps.setString(3, vehicle.getColor());
            ps.setInt(4, vehicle.getCurrentOdo());
            ps.setInt(5, vehicle.getCurrentFuelPercent());
            ps.setString(6, vehicle.getVehicleStatus());
            ps.setString(7, vehicle.getParkingLocation());
            if (vehicle.getInspectionDate() != null) {
                ps.setDate(8, new java.sql.Date(vehicle.getInspectionDate().getTime()));
            } else {
                ps.setNull(8, java.sql.Types.DATE);
            }
            ps.setString(9, vehicle.getChassisNumber());
            ps.setString(10, vehicle.getEngineNumber());
            ps.setInt(11, vehicle.getVehicleId());
            boolean ok = ps.executeUpdate() > 0;
            if (ok) {
                // Nếu Quản lý chủ động cập nhật xe sang trạng thái Sẵn sàng (Available)
                // trong khi ODO hiện tại >= mốc bảo dưỡng (hoặc hạn đăng kiểm cũ),
                // tự động hoàn tất bảo dưỡng và nâng NextDueOdo lên mốc mới (20.000 / 30.000 km),
                // tránh việc syncMaintenanceDueVehicles() kéo ngược xe về Maintenance ngay lập tức.
                if ("Available".equalsIgnoreCase(vehicle.getVehicleStatus())) {
                    int newNextDue = ((vehicle.getCurrentOdo() / 10000) + 1) * 10000;
                    if (newNextDue <= vehicle.getCurrentOdo()) {
                        newNextDue = vehicle.getCurrentOdo() + 10000;
                    }

                    // 1. Hoàn tất mọi phiếu bảo dưỡng đang mở (InProgress / Scheduled) của xe này
                    String sqlClosePending = "UPDATE VehicleMaintenances SET Status = 'Completed', NextDueOdo = ?, Cost = COALESCE(Cost, 0), Notes = COALESCE(Notes + ' | ', '') + N'Quản lý nghiệm thu mở xe sẵn sàng' WHERE VehicleId = ? AND Status IN ('InProgress', 'Scheduled')";
                    try (PreparedStatement psClose = conn.prepareStatement(sqlClosePending)) {
                        psClose.setInt(1, newNextDue);
                        psClose.setInt(2, vehicle.getVehicleId());
                        psClose.executeUpdate();
                    }

                    // 2. Kiểm tra xem đã có mốc Completed nào có NextDueOdo > CurrentOdo chưa
                    int maxNextDue = 0;
                    String sqlCheckDue = "SELECT MAX(NextDueOdo) AS MaxDue FROM VehicleMaintenances WHERE VehicleId = ? AND Status = 'Completed'";
                    try (PreparedStatement psCheck = conn.prepareStatement(sqlCheckDue)) {
                        psCheck.setInt(1, vehicle.getVehicleId());
                        try (ResultSet rsCheck = psCheck.executeQuery()) {
                            if (rsCheck.next() && rsCheck.getObject("MaxDue") != null) {
                                maxNextDue = rsCheck.getInt("MaxDue");
                            }
                        }
                    }

                    // Nếu chưa có hoặc mốc cũ nhỏ hơn hoặc bằng ODO hiện tại, chèn bản ghi bảo dưỡng hoàn tất
                    if (maxNextDue <= vehicle.getCurrentOdo()) {
                        String sqlInsertMaint = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status, Notes) " +
                                                "VALUES (?, N'Bảo dưỡng định kỳ (Quản lý nghiệm thu)', ?, 0, CAST(SYSDATETIME() AS date), ?, 'Completed', N'Quản lý xác nhận xe đã hoàn tất bảo dưỡng kỹ thuật và sẵn sàng phục vụ.')";
                        try (PreparedStatement psMaint = conn.prepareStatement(sqlInsertMaint)) {
                            psMaint.setInt(1, vehicle.getVehicleId());
                            psMaint.setInt(2, vehicle.getCurrentOdo());
                            psMaint.setInt(3, newNextDue);
                            psMaint.executeUpdate();
                        }
                    }

                    // 3. Nếu hạn đăng kiểm cũ đã hết hạn hoặc chưa có, tự động gia hạn 1 năm để xe đủ điều kiện Available
                    if (vehicle.getInspectionDate() == null || !vehicle.getInspectionDate().after(new java.util.Date())) {
                        String sqlExtendInsp = "UPDATE Vehicles SET InspectionDate = DATEADD(year, 1, CAST(SYSDATETIME() AS DATE)) WHERE VehicleId = ? AND (InspectionDate IS NULL OR InspectionDate <= CAST(SYSDATETIME() AS DATE))";
                        try (PreparedStatement psExt = conn.prepareStatement(sqlExtendInsp)) {
                            psExt.setInt(1, vehicle.getVehicleId());
                            psExt.executeUpdate();
                        }
                    }
                }
                syncMaintenanceDueVehicles();
            }
            return ok;
        }
    }

    // =========================================================================
    // Lấy thông tin 1 xe theo ID (dùng cho VehicleDetailController, Checkout, form sửa)
    // =========================================================================
    public VehicleDTO getVehicleById(int vehicleId) {
        new BookingDAO().cancelExpiredPendingBookings();
        syncMaintenanceDueVehicles();
        String sql =
            "SELECT v.VehicleId, v.ModelId, vm.PolicyId, v.LicensePlate, v.Color, " +
            "v.CurrentOdo, v.CurrentFuelPercent, v.InspectionDate, v.ChassisNumber, v.EngineNumber, " +
            "CASE " +
            "    WHEN v.VehicleStatus IN ('Deleted', 'Inactive', 'Maintenance') THEN v.VehicleStatus " +
            "    WHEN v.CurrentOdo >= COALESCE((SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC), 10000) THEN 'Maintenance' " +
            "    WHEN v.InspectionDate IS NOT NULL AND v.InspectionDate <= CAST(SYSDATETIME() AS DATE) THEN 'Maintenance' " +
            "    WHEN EXISTS (SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId AND bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME()) THEN 'Holding' " +
            "    WHEN EXISTS (SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId AND bk.BookingStatus = 'InProgress' AND bk.ActualReturnDateTime IS NULL AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = bk.BookingId AND ir.InspectionType = 'Return')) THEN 'Rented' " +
            "    WHEN EXISTS (SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId AND bk.BookingStatus = 'Confirmed' AND bk.ActualReturnDateTime IS NULL AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = bk.BookingId AND ir.InspectionType = 'Return') AND SYSDATETIME() BETWEEN bk.PickupDateTime AND COALESCE(bk.ActualReturnDateTime, bk.ReturnDateTime)) THEN 'Rented' " +
            "    ELSE v.VehicleStatus " +
            "END AS VehicleStatus, v.ParkingLocation, " +
            "vm.ModelName, vm.ModelYear, vm.Transmission, vm.FuelType, vm.FuelConsumption, " +
            "cb.BrandId, cb.BrandName, cb.Country AS BrandCountry, cb.LogoUrl AS BrandLogoUrl, " +
            "ct.TypeId, ct.TypeName, sc.CapacityId, sc.SeatCount, " +
            "rpc.BasePriceDaily, rpc.BasePriceHourly, " +
            "rp.DepositAmount, rp.LateFeePerHour, rp.CancellationRules, " +
            "vi.ImageUrl AS PrimaryImageUrl " +
            "FROM Vehicles v " +
            "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
            "JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
            "JOIN CarTypes ct ON vm.TypeId = ct.TypeId " +
            "JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId " +
            "LEFT JOIN RentalPriceConfigs rpc ON vm.ModelId = rpc.ModelId AND rpc.Status = 'Active' " +
            "LEFT JOIN RentalPolicies rp ON vm.PolicyId = rp.PolicyId " +
            "LEFT JOIN VehicleImages vi ON vi.VehicleId = v.VehicleId AND vi.IsPrimary = 1 " +
            "WHERE v.VehicleId = ?";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    VehicleDTO dto = new VehicleDTO();
                    dto.setVehicleId(rs.getInt("VehicleId"));
                    dto.setModelId(rs.getInt("ModelId"));
                    dto.setPolicyId(rs.getInt("PolicyId"));
                    dto.setLicensePlate(rs.getString("LicensePlate"));
                    dto.setColor(rs.getString("Color"));
                    dto.setCurrentOdo(rs.getInt("CurrentOdo"));
                    dto.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    java.sql.Date d = rs.getDate("InspectionDate");
                    if (d != null) dto.setInspectionDate(new java.util.Date(d.getTime()));
                    dto.setChassisNumber(rs.getString("ChassisNumber"));
                    dto.setEngineNumber(rs.getString("EngineNumber"));
                    dto.setVehicleStatus(rs.getString("VehicleStatus"));
                    dto.setParkingLocation(rs.getString("ParkingLocation"));
                    dto.setModelName(rs.getString("ModelName"));
                    dto.setModelYear(rs.getInt("ModelYear"));
                    dto.setTransmission(rs.getString("Transmission"));
                    dto.setFuelType(rs.getString("FuelType"));
                    dto.setFuelConsumption(rs.getString("FuelConsumption"));
                    dto.setBrandId(rs.getInt("BrandId"));
                    dto.setBrandName(rs.getString("BrandName"));
                    dto.setBrandCountry(rs.getString("BrandCountry"));
                    dto.setBrandLogoUrl(rs.getString("BrandLogoUrl"));
                    dto.setTypeId(rs.getInt("TypeId"));
                    dto.setTypeName(rs.getString("TypeName"));
                    dto.setCapacityId(rs.getInt("CapacityId"));
                    dto.setSeatCount(rs.getInt("SeatCount"));

                    BigDecimal priceDaily = rs.getBigDecimal("BasePriceDaily");
                    dto.setBasePriceDaily(priceDaily != null ? priceDaily : BigDecimal.ZERO);
                    BigDecimal priceHourly = rs.getBigDecimal("BasePriceHourly");
                    dto.setBasePriceHourly(priceHourly != null ? priceHourly : BigDecimal.ZERO);
                    BigDecimal deposit = rs.getBigDecimal("DepositAmount");
                    dto.setDepositAmount(deposit != null ? deposit : BigDecimal.ZERO);
                    BigDecimal lateFee = rs.getBigDecimal("LateFeePerHour");
                    dto.setLateFeePerHour(lateFee != null ? lateFee : BigDecimal.ZERO);
                    dto.setCancellationRules(rs.getString("CancellationRules"));
                    dto.setPrimaryImageUrl(rs.getString("PrimaryImageUrl"));

                    // Tải toàn bộ ảnh thư viện của xe (Gallery Images)
                    List<String> gallery = new ArrayList<>();
                    String imgSql = "SELECT ImageUrl FROM VehicleImages WHERE VehicleId = ? ORDER BY IsPrimary DESC, ImageId ASC";
                    try (PreparedStatement imgPs = conn.prepareStatement(imgSql)) {
                        imgPs.setInt(1, vehicleId);
                        try (ResultSet imgRs = imgPs.executeQuery()) {
                            while (imgRs.next()) {
                                gallery.add(imgRs.getString("ImageUrl"));
                            }
                        }
                    }
                    if (gallery.isEmpty() && dto.getPrimaryImageUrl() != null) {
                        gallery.add(dto.getPrimaryImageUrl());
                    }
                    dto.setGalleryImages(gallery);

                    return dto;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // =========================================================================
    // Lấy danh sách VehicleModels để load dropdown form Thêm/Sửa xe
    // =========================================================================
        public List<VehicleModel> getAllVehicleModels() {
        List<VehicleModel> list = new ArrayList<>();
        String sql = "SELECT * FROM VehicleModels ORDER BY ModelName ASC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                VehicleModel m = new VehicleModel();
                m.setModelId(rs.getInt("ModelId"));
                m.setBrandId(rs.getInt("BrandId"));
                m.setTypeId(rs.getInt("TypeId"));
                m.setCapacityId(rs.getInt("CapacityId"));
                m.setPolicyId(rs.getInt("PolicyId"));
                m.setModelName(rs.getString("ModelName"));
                m.setModelYear(rs.getInt("ModelYear"));
                m.setTransmission(rs.getString("Transmission"));
                m.setFuelType(rs.getString("FuelType"));
                m.setFuelConsumption(rs.getString("FuelConsumption"));
                list.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =========================================================================
    // Kiểm tra biển số đã tồn tại (dùng nội bộ cho UC52/UC53)
    // excludeId = 0 nghĩa là không loại trừ xe nào (dùng khi thêm mới)
    // =========================================================================
    private boolean isLicensePlateExists(String licensePlate, int excludeId) {
        String sql = "SELECT COUNT(*) FROM Vehicles WHERE LicensePlate = ? AND VehicleId <> ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, licensePlate.trim().toUpperCase());
            ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Lấy danh sách xe nổi bật cho trang chủ (HomeController - binh)
    // Trả về model.VehicleDTO (đầy đủ thông tin giá, ảnh, deposit)
    // =========================================================================
    public List<VehicleDTO> getFeaturedVehicles(int limit) {
        new BookingDAO().cancelExpiredPendingBookings();
        syncMaintenanceDueVehicles();
        List<VehicleDTO> list = new ArrayList<>();
        String sql =
            "WITH VehicleState AS (" +
            "    SELECT v.VehicleId, v.ModelId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation, " +
            "    CASE WHEN v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Maintenance') " +
            "         AND v.CurrentOdo < COALESCE((SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC), 10000) " +
            "         AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(SYSDATETIME() AS DATE)) " +
            "         AND NOT EXISTS (" +
            "             SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId " +
            "             AND ((bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME()) " +
            "                  OR (bk.BookingStatus IN ('Confirmed', 'InProgress') AND bk.ActualReturnDateTime IS NULL " +
            "                      AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = bk.BookingId AND ir.InspectionType = 'Return') " +
            "                      AND SYSDATETIME() BETWEEN bk.PickupDateTime AND (CASE WHEN bk.BookingStatus = 'InProgress' AND bk.ActualReturnDateTime IS NULL AND bk.ReturnDateTime < SYSDATETIME() THEN SYSDATETIME() ELSE bk.ReturnDateTime END)))" +
            "         ) THEN 1 ELSE 0 END AS IsAvail, " +
            "    CASE WHEN EXISTS (" +
            "             SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId " +
            "             AND bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME()" +
            "         ) THEN 1 ELSE 0 END AS IsHolding " +
            "    FROM Vehicles v" +
            "), " +
            "ModelSummary AS (" +
            "    SELECT ModelId, SUM(IsAvail) AS AvailCount, SUM(IsHolding) AS HoldingCount FROM VehicleState GROUP BY ModelId" +
            "), " +
            "RankedVehicles AS (" +
            "SELECT vs.VehicleId, vs.ModelId, vs.LicensePlate, vs.Color, vs.CurrentOdo, vs.CurrentFuelPercent, " +
            "CASE WHEN ms.AvailCount > 0 THEN 'Available' WHEN ms.HoldingCount > 0 THEN 'Holding' ELSE 'Unavailable' END AS VehicleStatus, " +
            "vs.ParkingLocation, " +
            "vm.ModelName, vm.ModelYear, vm.Transmission, vm.FuelType, vm.FuelConsumption, " +
            "cb.BrandId, cb.BrandName, cb.Country AS BrandCountry, cb.LogoUrl AS BrandLogoUrl, " +
            "ct.TypeId, ct.TypeName, sc.CapacityId, sc.SeatCount, " +
            "rpc.BasePriceDaily, rpc.BasePriceHourly, rp.DepositAmount, rp.LateFeePerHour, rp.CancellationRules, " +
            "vi.ImageUrl AS PrimaryImageUrl, " +
            "ROW_NUMBER() OVER(PARTITION BY LOWER(LTRIM(RTRIM(vm.ModelName))) ORDER BY CASE WHEN vs.IsAvail = 1 AND vs.VehicleStatus = 'Available' THEN 1 WHEN vs.IsAvail = 1 THEN 2 ELSE 3 END, vs.VehicleId ASC) as rn " +
            "FROM VehicleState vs " +
            "JOIN VehicleModels vm ON vs.ModelId = vm.ModelId " +
            "JOIN ModelSummary ms ON ms.ModelId = vs.ModelId " +
            "JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
            "JOIN CarTypes ct ON vm.TypeId = ct.TypeId " +
            "JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId " +
            "JOIN RentalPriceConfigs rpc ON vm.ModelId = rpc.ModelId AND rpc.Status = 'Active' " +
            "    AND rpc.BasePriceDaily IS NOT NULL AND rpc.BasePriceDaily > 0 " +
            "    AND (rpc.EffectiveFrom IS NULL OR rpc.EffectiveFrom <= SYSDATETIME()) " +
            "    AND (rpc.EffectiveTo IS NULL OR rpc.EffectiveTo >= SYSDATETIME()) " +
            "LEFT JOIN RentalPolicies rp ON vm.PolicyId = rp.PolicyId " +
            "LEFT JOIN VehicleImages vi ON vi.VehicleId = vs.VehicleId AND vi.IsPrimary = 1 " +
            ") " +
            "SELECT TOP " + limit + " * FROM RankedVehicles WHERE rn = 1 AND VehicleStatus = 'Available' ORDER BY VehicleId DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                VehicleDTO dto = new VehicleDTO();
                dto.setVehicleId(rs.getInt("VehicleId"));
                dto.setModelId(rs.getInt("ModelId"));
                dto.setLicensePlate(rs.getString("LicensePlate"));
                dto.setColor(rs.getString("Color"));
                dto.setCurrentOdo(rs.getInt("CurrentOdo"));
                dto.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                dto.setVehicleStatus(rs.getString("VehicleStatus"));
                dto.setParkingLocation(rs.getString("ParkingLocation"));
                dto.setModelName(rs.getString("ModelName"));
                dto.setModelYear(rs.getInt("ModelYear"));
                dto.setTransmission(rs.getString("Transmission"));
                dto.setFuelType(rs.getString("FuelType"));
                dto.setFuelConsumption(rs.getString("FuelConsumption"));
                dto.setBrandId(rs.getInt("BrandId"));
                dto.setBrandName(rs.getString("BrandName"));
                dto.setBrandCountry(rs.getString("BrandCountry"));
                dto.setBrandLogoUrl(rs.getString("BrandLogoUrl"));
                dto.setTypeId(rs.getInt("TypeId"));
                dto.setTypeName(rs.getString("TypeName"));
                dto.setCapacityId(rs.getInt("CapacityId"));
                dto.setSeatCount(rs.getInt("SeatCount"));
                BigDecimal priceDaily = rs.getBigDecimal("BasePriceDaily");
                dto.setBasePriceDaily(priceDaily != null ? priceDaily : BigDecimal.ZERO);
                BigDecimal priceHourly = rs.getBigDecimal("BasePriceHourly");
                dto.setBasePriceHourly(priceHourly != null ? priceHourly : BigDecimal.ZERO);
                BigDecimal deposit = rs.getBigDecimal("DepositAmount");
                dto.setDepositAmount(deposit != null ? deposit : BigDecimal.ZERO);
                BigDecimal lateFee = rs.getBigDecimal("LateFeePerHour");
                dto.setLateFeePerHour(lateFee != null ? lateFee : BigDecimal.ZERO);
                dto.setCancellationRules(rs.getString("CancellationRules"));
                dto.setPrimaryImageUrl(rs.getString("PrimaryImageUrl"));
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =========================================================================
    // Alias: getVehicleDetailsById = getVehicleById (dùng bởi BookingConfirmationController, VehicleDetailController)
    // =========================================================================
    public VehicleDTO getVehicleDetailsById(int vehicleId) {
        return getVehicleById(vehicleId);
    }

    // =========================================================================
    // Lấy Vehicle entity thuần túy (dùng bởi CompleteContractServlet, ReturnInspectionServlet)
    // Trả về Vehicle model (không join) — chỉ cần licensePlate, vehicleName, status
    // =========================================================================
    public Vehicle getVehicleEntityById(int vehicleId) {
        String sql = "SELECT v.VehicleId, v.ModelId, v.LicensePlate, v.Color, " +
                     "v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation, " +
                     "vm.ModelName, vm.ModelYear " +
                     "FROM Vehicles v " +
                     "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "WHERE v.VehicleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Vehicle v = new Vehicle();
                    v.setVehicleId(rs.getInt("VehicleId"));
                    v.setModelId(rs.getInt("ModelId"));
                    v.setLicensePlate(rs.getString("LicensePlate"));
                    v.setColor(rs.getString("Color"));
                    v.setCurrentOdo(rs.getInt("CurrentOdo"));
                    v.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    v.setVehicleStatus(rs.getString("VehicleStatus"));
                    v.setParkingLocation(rs.getString("ParkingLocation"));
                    v.setModelName(rs.getString("ModelName"));
                    v.setModelYear(rs.getInt("ModelYear"));
                    return v;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // =========================================================================
    // UC53 / BR-78 - Kiểm tra ràng buộc toàn vẹn phương tiện trước khi xóa/ngừng kinh doanh
    // Chặn xóa nếu xe đang trong hành trình thuê (InProgress), đơn đặt trước đã cọc (Confirmed/PendingPayment)
    // hoặc đang nằm trong xưởng sửa chữa/bảo dưỡng (Maintenance / InProgress).
    // =========================================================================
    public boolean hasActiveDependencies(int vehicleId) {
        String sql =
            "SELECT 1 WHERE EXISTS (" +
            "    SELECT 1 FROM Bookings WHERE VehicleId = ? AND BookingStatus IN ('InProgress', 'Confirmed', 'PendingPayment') " +
            ") OR EXISTS (" +
            "    SELECT 1 FROM VehicleMaintenances WHERE VehicleId = ? AND Status = 'InProgress' " +
            ") OR EXISTS (" +
            "    SELECT 1 FROM Vehicles WHERE VehicleId = ? AND VehicleStatus IN ('Rented', 'Reserved', 'Maintenance') " +
            ")";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            ps.setInt(2, vehicleId);
            ps.setInt(3, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // UC53 / BR-63 - Xóa mềm phương tiện (Soft Delete & Fleet Integrity Guard)
    // Không chạy hard delete! Chuyển VehicleStatus = 'Inactive', chặn vi phạm BR-78.
    // =========================================================================
    public boolean softDeleteVehicle(int vehicleId) throws Exception {
        if (hasActiveDependencies(vehicleId)) {
            throw new Exception("Không thể ngừng kinh doanh phương tiện: Xe đang có hợp đồng hoạt động (InProgress), lịch hẹn đã cọc (Confirmed) hoặc đang trong xưởng bảo dưỡng (BR-78).");
        }
        String sql = "UPDATE Vehicles SET VehicleStatus = 'Inactive' WHERE VehicleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            return ps.executeUpdate() > 0;
        }
    }

    // =========================================================================
    // UC53 - Kích hoạt lại phương tiện từ trạng thái Ngừng kinh doanh (Reactivate)
    // =========================================================================
    public boolean reactivateVehicle(int vehicleId) throws Exception {
        String sql = "UPDATE Vehicles SET VehicleStatus = 'Available' WHERE VehicleId = ? AND VehicleStatus = 'Inactive'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            return ps.executeUpdate() > 0;
        }
    }

    // =========================================================================
    // UC54 / BR-63 - Xóa xe (Định tuyến sang Soft Delete để bảo vệ lịch sử dữ liệu)
    // =========================================================================
    public boolean deleteVehicle(int vehicleId) throws Exception {
        return softDeleteVehicle(vehicleId);
    }

    // =========================================================================
    // Cập nhật trạng thái xe (dùng bởi ReturnInspectionServlet, CompleteContractServlet)
    // =========================================================================
    public boolean updateVehicleStatus(int vehicleId, String newStatus) {
        String effectiveStatus = newStatus;
        if ("Available".equalsIgnoreCase(newStatus) && isVehicleMaintenanceDue(vehicleId)) {
            effectiveStatus = "Maintenance";
        }
        String sql = "UPDATE Vehicles SET VehicleStatus = ? WHERE VehicleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, effectiveStatus);
            ps.setInt(2, vehicleId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Cập nhật ODO và nhiên liệu khi trả xe (dùng bởi ReturnInspectionServlet)
    // =========================================================================
    public boolean updateOdoAndFuel(int vehicleId, int newOdo, int fuelPercent) {
        String sql = "UPDATE Vehicles SET CurrentOdo = ?, CurrentFuelPercent = ? WHERE VehicleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, newOdo);
            ps.setInt(2, fuelPercent);
            ps.setInt(3, vehicleId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Tìm kiếm và lọc xe nâng cao (dùng bởi VehicleSearchController - binh)
    // Params: keyword, brandId, typeId, capacityId, minPrice, maxPrice, pickupDate, returnDate
    // =========================================================================
    public List<VehicleDTO> searchAndFilterVehicles(
            String keyword, Integer brandId, Integer typeId, Integer capacityId,
            BigDecimal minPrice, BigDecimal maxPrice, String pickupDate, String returnDate) {

        new BookingDAO().cancelExpiredPendingBookings();
        syncMaintenanceDueVehicles();
        List<VehicleDTO> list = new ArrayList<>();
        List<Object> timeParams = new ArrayList<>();
        boolean hasDateFilter = (pickupDate != null && !pickupDate.trim().isEmpty() && returnDate != null && !returnDate.trim().isEmpty());
        String pDate = hasDateFilter ? pickupDate.trim().replace("T", " ") : null;
        String rDate = hasDateFilter ? returnDate.trim().replace("T", " ") : null;

        StringBuilder sql = new StringBuilder();
        sql.append("WITH VehicleState AS (");
        sql.append("    SELECT v.VehicleId, v.ModelId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation, v.InspectionDate, ");
        sql.append("    CASE WHEN v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Maintenance') ");
        sql.append("         AND v.CurrentOdo < COALESCE((SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC), 10000) ");
        sql.append("         AND NOT EXISTS ( ");
        sql.append("             SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId ");
        sql.append("             AND ( ");
        sql.append("                 (bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME()) ");
        sql.append("                 OR ");
        sql.append("                 (bk.BookingStatus IN ('Confirmed', 'InProgress') AND bk.ActualReturnDateTime IS NULL ");
        sql.append("                  AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = bk.BookingId AND ir.InspectionType = 'Return')) ");
        sql.append("             ) ");
        if (hasDateFilter) {
            sql.append("             AND ? < (CASE WHEN bk.BookingStatus = 'InProgress' AND bk.ActualReturnDateTime IS NULL AND bk.ReturnDateTime < SYSDATETIME() THEN SYSDATETIME() ELSE bk.ReturnDateTime END) AND ? > bk.PickupDateTime ");
            timeParams.add(pDate);
            timeParams.add(rDate);
        } else {
            sql.append("             AND SYSDATETIME() < (CASE WHEN bk.BookingStatus = 'InProgress' AND bk.ActualReturnDateTime IS NULL AND bk.ReturnDateTime < SYSDATETIME() THEN SYSDATETIME() ELSE bk.ReturnDateTime END) AND DATEADD(hour, 24, SYSDATETIME()) > bk.PickupDateTime ");
        }
        sql.append("         ) ");
        if (hasDateFilter) {
            sql.append("         AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(? AS DATE)) ");
            timeParams.add(rDate);
        } else {
            sql.append("         AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(SYSDATETIME() AS DATE)) ");
        }
        sql.append("    THEN 1 ELSE 0 END AS IsAvail, ");
        sql.append("    CASE WHEN EXISTS ( ");
        sql.append("             SELECT 1 FROM Bookings bk WHERE bk.VehicleId = v.VehicleId ");
        sql.append("             AND bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME() ");
        if (hasDateFilter) {
            sql.append("             AND ? < bk.ReturnDateTime AND ? > bk.PickupDateTime ");
            timeParams.add(pDate);
            timeParams.add(rDate);
        } else {
            sql.append("             AND SYSDATETIME() < bk.ReturnDateTime AND DATEADD(hour, 24, SYSDATETIME()) > bk.PickupDateTime ");
        }
        sql.append("         ) THEN 1 ELSE 0 END AS IsHolding ");
        sql.append("    FROM Vehicles v ");
        sql.append("), ");
        sql.append("ModelSummary AS ( ");
        sql.append("    SELECT ModelId, SUM(IsAvail) AS AvailCount, SUM(IsHolding) AS HoldingCount, SUM(CASE WHEN VehicleStatus = 'Maintenance' THEN 1 ELSE 0 END) AS MaintCount FROM VehicleState GROUP BY ModelId ");
        sql.append("), ");
        sql.append("RankedVehicles AS ( ");
        sql.append("    SELECT vs.VehicleId, vs.ModelId, vs.LicensePlate, vs.Color, vs.CurrentOdo, vs.CurrentFuelPercent, ");
        sql.append("    CASE WHEN ms.AvailCount > 0 THEN 'Available' WHEN ms.HoldingCount > 0 THEN 'Holding' WHEN ms.MaintCount > 0 THEN 'Maintenance' ELSE 'Unavailable' END AS VehicleStatus, ");
        sql.append("    vs.ParkingLocation, ");
        sql.append("    vm.ModelName, vm.ModelYear, vm.Transmission, vm.FuelType, vm.FuelConsumption, ");
        sql.append("    cb.BrandId, cb.BrandName, cb.Country AS BrandCountry, cb.LogoUrl AS BrandLogoUrl, ");
        sql.append("    ct.TypeId, ct.TypeName, sc.CapacityId, sc.SeatCount, ");
        sql.append("    rpc.BasePriceDaily, rpc.BasePriceHourly, rp.DepositAmount, rp.LateFeePerHour, rp.CancellationRules, ");
        sql.append("    vi.ImageUrl AS PrimaryImageUrl, ");
        sql.append("    ROW_NUMBER() OVER(PARTITION BY LOWER(LTRIM(RTRIM(vm.ModelName))) ORDER BY CASE WHEN vs.IsAvail = 1 AND vs.VehicleStatus = 'Available' THEN 1 WHEN vs.IsAvail = 1 THEN 2 ELSE 3 END, vs.VehicleId ASC) as rn ");
        sql.append("    FROM VehicleState vs ");
        sql.append("    JOIN VehicleModels vm ON vs.ModelId = vm.ModelId ");
        sql.append("    JOIN ModelSummary ms ON ms.ModelId = vs.ModelId ");
        sql.append("    JOIN CarBrands cb ON vm.BrandId = cb.BrandId ");
        sql.append("    JOIN CarTypes ct ON vm.TypeId = ct.TypeId ");
        sql.append("    JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId ");
        sql.append("    LEFT JOIN RentalPriceConfigs rpc ON vm.ModelId = rpc.ModelId AND rpc.Status = 'Active' ");
        sql.append("    LEFT JOIN RentalPolicies rp ON vm.PolicyId = rp.PolicyId ");
        sql.append("    LEFT JOIN VehicleImages vi ON vi.VehicleId = vs.VehicleId AND vi.IsPrimary = 1 ");
        sql.append("    WHERE 1=1 ");

        List<Object> filterParams = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (vm.ModelName LIKE ? OR cb.BrandName LIKE ? OR vs.LicensePlate LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            filterParams.add(kw); filterParams.add(kw); filterParams.add(kw);
        }
        if (brandId != null) { sql.append("AND cb.BrandId = ? "); filterParams.add(brandId); }
        if (typeId  != null) { sql.append("AND ct.TypeId = ? ");  filterParams.add(typeId);  }
        if (capacityId != null) { sql.append("AND sc.CapacityId = ? "); filterParams.add(capacityId); }
        if (minPrice != null) { sql.append("AND rpc.BasePriceDaily >= ? "); filterParams.add(minPrice); }
        if (maxPrice != null) { sql.append("AND rpc.BasePriceDaily <= ? "); filterParams.add(maxPrice); }

        sql.append(") SELECT * FROM RankedVehicles WHERE rn = 1 AND VehicleStatus = 'Available' ORDER BY VehicleId DESC");

        List<Object> allParams = new ArrayList<>(timeParams);
        allParams.addAll(filterParams);

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < allParams.size(); i++) {
                ps.setObject(i + 1, allParams.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    VehicleDTO dto = new VehicleDTO();
                    dto.setVehicleId(rs.getInt("VehicleId"));
                    dto.setModelId(rs.getInt("ModelId"));
                    dto.setLicensePlate(rs.getString("LicensePlate"));
                    dto.setColor(rs.getString("Color"));
                    dto.setCurrentOdo(rs.getInt("CurrentOdo"));
                    dto.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    dto.setVehicleStatus(rs.getString("VehicleStatus"));
                    dto.setParkingLocation(rs.getString("ParkingLocation"));
                    dto.setModelName(rs.getString("ModelName"));
                    dto.setModelYear(rs.getInt("ModelYear"));
                    dto.setTransmission(rs.getString("Transmission"));
                    dto.setFuelType(rs.getString("FuelType"));
                    dto.setFuelConsumption(rs.getString("FuelConsumption"));
                    dto.setBrandId(rs.getInt("BrandId"));
                    dto.setBrandName(rs.getString("BrandName"));
                    dto.setBrandCountry(rs.getString("BrandCountry"));
                    dto.setBrandLogoUrl(rs.getString("BrandLogoUrl"));
                    dto.setTypeId(rs.getInt("TypeId"));
                    dto.setTypeName(rs.getString("TypeName"));
                    dto.setCapacityId(rs.getInt("CapacityId"));
                    dto.setSeatCount(rs.getInt("SeatCount"));
                    BigDecimal pd = rs.getBigDecimal("BasePriceDaily");
                    dto.setBasePriceDaily(pd != null ? pd : BigDecimal.ZERO);
                    BigDecimal dep = rs.getBigDecimal("DepositAmount");
                    dto.setDepositAmount(dep != null ? dep : BigDecimal.ZERO);
                    dto.setPrimaryImageUrl(rs.getString("PrimaryImageUrl"));
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // =========================================================================
    // UC53 - Cập nhật giá thuê xe (RentalPriceConfigs)
    // =========================================================================
    public boolean updateRentalPrice(int modelId, BigDecimal priceDaily, BigDecimal priceHourly) {
        // Cập nhật nếu đã có config theo ModelId, insert nếu chưa có (MERGE / UPSERT)
        String sqlCheck = "SELECT PriceConfigId FROM RentalPriceConfigs WHERE ModelId = ? AND Status = 'Active'";
        String sqlUpdate = "UPDATE RentalPriceConfigs SET BasePriceDaily = ?, BasePriceHourly = ? WHERE ModelId = ? AND Status = 'Active'";
        String sqlInsert = "INSERT INTO RentalPriceConfigs (ModelId, BasePriceDaily, BasePriceHourly, EffectiveFrom, EffectiveTo, Status) VALUES (?, ?, ?, GETDATE(), DATEADD(year, 10, GETDATE()), 'Active')";
        try (Connection conn = getConnection()) {
            boolean exists = false;
            try (PreparedStatement ps = conn.prepareStatement(sqlCheck)) {
                ps.setInt(1, modelId);
                try (ResultSet rs = ps.executeQuery()) {
                    exists = rs.next();
                }
            }
            if (exists) {
                try (PreparedStatement ps = conn.prepareStatement(sqlUpdate)) {
                    ps.setBigDecimal(1, priceDaily);
                    ps.setBigDecimal(2, priceHourly);
                    ps.setInt(3, modelId);
                    return ps.executeUpdate() > 0;
                }
            } else {
                try (PreparedStatement ps = conn.prepareStatement(sqlInsert)) {
                    ps.setInt(1, modelId);
                    ps.setBigDecimal(2, priceDaily);
                    ps.setBigDecimal(3, priceHourly);
                    return ps.executeUpdate() > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Lấy danh sách hãng xe (dùng cho dropdown form Edit)
    // =========================================================================
    public java.util.List<com.swp391.acrs.model.CarBrand> getAllBrands() {
        java.util.List<com.swp391.acrs.model.CarBrand> list = new java.util.ArrayList<>();
        String sql = "SELECT BrandId, BrandName FROM CarBrands ORDER BY BrandName";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                com.swp391.acrs.model.CarBrand b = new com.swp391.acrs.model.CarBrand();
                b.setBrandId(rs.getInt("BrandId"));
                b.setBrandName(rs.getString("BrandName"));
                list.add(b);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // =========================================================================
    // Lấy danh sách loại xe (dùng cho dropdown form Edit)
    // =========================================================================
    public java.util.List<com.swp391.acrs.model.CarType> getAllTypes() {
        java.util.List<com.swp391.acrs.model.CarType> list = new java.util.ArrayList<>();
        String sql = "SELECT TypeId, TypeName FROM CarTypes ORDER BY TypeName";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                com.swp391.acrs.model.CarType t = new com.swp391.acrs.model.CarType();
                t.setTypeId(rs.getInt("TypeId"));
                t.setTypeName(rs.getString("TypeName"));
                list.add(t);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // =========================================================================
    // Lấy danh sách số chỗ ngồi (dùng cho dropdown form Edit)
    // =========================================================================
    public java.util.List<com.swp391.acrs.model.SeatingCapacity> getAllCapacities() {
        java.util.List<com.swp391.acrs.model.SeatingCapacity> list = new java.util.ArrayList<>();
        String sql = "SELECT CapacityId, SeatCount FROM SeatingCapacities ORDER BY SeatCount";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                com.swp391.acrs.model.SeatingCapacity c = new com.swp391.acrs.model.SeatingCapacity();
                c.setCapacityId(rs.getInt("CapacityId"));
                c.setSeatCount(rs.getInt("SeatCount"));
                list.add(c);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // =========================================================================
    // Lấy danh sách ảnh của 1 xe (cho modal Edit - Image Gallery)
    // =========================================================================
    public java.util.List<java.util.Map<String, Object>> getVehicleImages(int vehicleId) {
        java.util.List<java.util.Map<String, Object>> list = new java.util.ArrayList<>();
        String sql = "SELECT ImageId, ImageUrl, IsPrimary FROM VehicleImages WHERE VehicleId = ? ORDER BY IsPrimary DESC, ImageId ASC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    java.util.Map<String, Object> img = new java.util.LinkedHashMap<>();
                    img.put("id", rs.getInt("ImageId"));
                    img.put("url", rs.getString("ImageUrl"));
                    img.put("isPrimary", rs.getBoolean("IsPrimary"));
                    list.add(img);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // =========================================================================
    // Xóa 1 ảnh theo ImageId
    // =========================================================================
    public boolean deleteVehicleImage(int imageId) {
        String sql = "DELETE FROM VehicleImages WHERE ImageId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, imageId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    // =========================================================================
    // Thêm ảnh mới cho xe (UC53 - Upload ảnh khi cập nhật)
    // isPrimary = true nếu xe chưa có ảnh nào, hoặc file đầu tiên và forceFirst=true
    // =========================================================================
    public void addVehicleImages(int vehicleId, java.util.List<String> imageUrls, boolean replaceExistingPrimary) {
        if (imageUrls == null || imageUrls.isEmpty()) return;

        // Kiểm tra xe đã có ảnh primary chưa
        boolean hasPrimary = false;
        String checkSql = "SELECT COUNT(*) FROM VehicleImages WHERE VehicleId = ? AND IsPrimary = 1";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) hasPrimary = rs.getInt(1) > 0;
            }
        } catch (Exception e) { e.printStackTrace(); return; }

        // Nếu cần thay thế ảnh bìa cũ
        if (replaceExistingPrimary && hasPrimary) {
            String updateSql = "UPDATE VehicleImages SET IsPrimary = 0 WHERE VehicleId = ?";
            try (Connection conn = getConnection();
                 PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setInt(1, vehicleId);
                ps.executeUpdate();
            } catch (Exception e) { e.printStackTrace(); }
            hasPrimary = false; // Sau khi reset, ảnh đầu tiên mới sẽ là primary
        }

        String insertSql = "INSERT INTO VehicleImages (VehicleId, ImageUrl, IsPrimary) VALUES (?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(insertSql)) {
            for (int i = 0; i < imageUrls.size(); i++) {
                boolean setAsPrimary = (i == 0 && !hasPrimary);
                ps.setInt(1, vehicleId);
                ps.setString(2, imageUrls.get(i));
                ps.setBoolean(3, setAsPrimary);
                ps.addBatch();
                if (setAsPrimary) hasPrimary = true;
            }
            ps.executeBatch();
        } catch (Exception e) { e.printStackTrace(); }
    }

    // =========================================================================
    // Lấy danh sách chính sách thuê (Rental Policies)
    // =========================================================================
    public List<RentalPolicy> getAllPolicies() {
        List<RentalPolicy> list = new ArrayList<>();
        String sql = "SELECT PolicyId, PolicyName, MinRentalHours, BufferHours, DepositAmount, LateFeePerHour, CancellationRules, Status FROM RentalPolicies WHERE Status = 'Active' ORDER BY PolicyId";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                RentalPolicy p = new RentalPolicy();
                p.setPolicyId(rs.getInt("PolicyId"));
                p.setPolicyName(rs.getString("PolicyName"));
                p.setMinRentalHours(rs.getInt("MinRentalHours"));
                p.setBufferHours(rs.getInt("BufferHours"));
                p.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                p.setLateFeePerHour(rs.getBigDecimal("LateFeePerHour"));
                p.setCancellationRules(rs.getString("CancellationRules"));
                p.setStatus(rs.getString("Status"));
                list.add(p);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    // =========================================================================
    // Cập nhật Deposit Amount bằng cách sửa hoặc tạo Policy mới
    // =========================================================================
    public void updateDepositAmount(int modelId, BigDecimal newDeposit) {
        if (newDeposit == null) return;
        
        try (Connection conn = getConnection()) {
            int currentPolicyId = -1;
            String modelName = "";
            String sqlGetPolicy = "SELECT PolicyId, ModelName FROM VehicleModels WHERE ModelId = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlGetPolicy)) {
                ps.setInt(1, modelId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        currentPolicyId = rs.getInt(1);
                        modelName = rs.getString(2);
                    }
                }
            }
            if (currentPolicyId <= 0) return;
            
            int usageCount = 0;
            String sqlCheckCount = "SELECT COUNT(*) FROM VehicleModels WHERE PolicyId = ?";
            try (PreparedStatement ps = conn.prepareStatement(sqlCheckCount)) {
                ps.setInt(1, currentPolicyId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) usageCount = rs.getInt(1);
                }
            }
            
            if (usageCount > 1) {
                int newPolicyId = -1;
                String sqlCreate = "INSERT INTO RentalPolicies (PolicyName, DepositAmount, LateFeePerHour, Status) OUTPUT INSERTED.PolicyId VALUES (?, ?, 100000, 'Active')";
                try (PreparedStatement ps = conn.prepareStatement(sqlCreate)) {
                    ps.setString(1, "Policy for " + modelName);
                    ps.setBigDecimal(2, newDeposit);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) newPolicyId = rs.getInt(1);
                    }
                }
                if (newPolicyId > 0) {
                    String sqlUpdateModel = "UPDATE VehicleModels SET PolicyId = ? WHERE ModelId = ?";
                    try (PreparedStatement ps = conn.prepareStatement(sqlUpdateModel)) {
                        ps.setInt(1, newPolicyId);
                        ps.setInt(2, modelId);
                        ps.executeUpdate();
                    }
                }
            } else {
                String sqlUpdatePolicy = "UPDATE RentalPolicies SET DepositAmount = ? WHERE PolicyId = ?";
                try (PreparedStatement ps = conn.prepareStatement(sqlUpdatePolicy)) {
                    ps.setBigDecimal(1, newDeposit);
                    ps.setInt(2, currentPolicyId);
                    ps.executeUpdate();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}


