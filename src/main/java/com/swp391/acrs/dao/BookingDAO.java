package com.swp391.acrs.dao;

import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.Vehicle;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO extends DBContext {

    /**
     * Tự động đồng bộ trạng thái đơn và phương tiện theo quy tắc:
     * 1. Xe quá ngày trả mà khách vẫn chưa đến nhận (No-show):
     *    - Đơn Confirmed có ReturnDateTime < SYSDATETIME() và chưa từng được giao xe (không có PreHandover):
     *      -> Chuyển đơn sang 'Cancelled'.
     *    - Xe được giải phóng hoàn toàn và chuyển về trạng thái 'Available' (Sẵn sàng) để cho thuê lại.
     * 2. Trong thời gian giao trả (hoặc có lịch hẹn hợp lệ) mà khách chưa đến nhận:
     *    - Xe được giữ ở trạng thái 'Reserved' (Đặt trước), không cho người khác thuê đè.
     * 3. Hết thời gian giữ chỗ thanh toán 15 phút (PendingPayment):
     *    - Tự động hủy đơn và giải phóng xe.
     */
    public int syncOverdueBookingsAndVehicles() {
        String sql = """
            BEGIN TRANSACTION;

            -- 1. Hủy các đơn PendingPayment hết hạn giữ chỗ 15 phút
            UPDATE dbo.Bookings 
            SET BookingStatus = 'Cancelled' 
            WHERE BookingStatus = 'PendingPayment' 
              AND PaymentHoldExpiresAt <= SYSDATETIME();

            -- 2. Hủy các đơn Confirmed đã quá ngày trả xe mà khách không đến nhận (No-show)
            UPDATE b
            SET b.BookingStatus = 'Cancelled'
            FROM dbo.Bookings b
            WHERE b.BookingStatus = 'Confirmed'
              AND b.ReturnDateTime < SYSDATETIME()
              AND NOT EXISTS (
                  SELECT 1 FROM dbo.InspectionReports ir 
                  WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'PreHandover'
              );

            -- 3. Cập nhật trạng thái xe đang được đặt trước (trong thời gian giao trả mà chưa nhận xe)
            UPDATE v
            SET v.VehicleStatus = 'Reserved'
            FROM dbo.Vehicles v
            WHERE v.VehicleStatus = 'Available'
              AND EXISTS (
                  SELECT 1 FROM dbo.Bookings b
                  WHERE b.VehicleId = v.VehicleId
                    AND b.BookingStatus = 'Confirmed'
                    AND b.PickupDateTime <= SYSDATETIME()
                    AND b.ReturnDateTime >= SYSDATETIME()
                    AND NOT EXISTS (
                        SELECT 1 FROM dbo.InspectionReports ir 
                        WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'PreHandover'
                    )
              );

            -- 4. Chuyển xe về trạng thái 'Available' (Sẵn sàng) nếu đã hết hạn hoặc không còn đơn đặt trước nào
            UPDATE v
            SET v.VehicleStatus = 'Available'
            FROM dbo.Vehicles v
            WHERE v.VehicleStatus = 'Reserved'
              AND NOT EXISTS (
                  SELECT 1 FROM dbo.Bookings b
                  WHERE b.VehicleId = v.VehicleId
                    AND (
                        (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME())
                        OR (b.BookingStatus = 'Confirmed' AND b.ReturnDateTime >= SYSDATETIME())
                        OR (b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL)
                    )
              );

            COMMIT TRANSACTION;
        """;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public int cancelExpiredPendingBookings() {
        return syncOverdueBookingsAndVehicles();
    }

    public boolean isVehicleCurrentlyHeld(int vehicleId) {
        cancelExpiredPendingBookings();
        String sql = "SELECT COUNT(*) FROM Bookings " +
                     "WHERE VehicleId = ? AND BookingStatus = 'PendingPayment' AND PaymentHoldExpiresAt > SYSDATETIME()";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public String generateUniqueBookingCode() {
        String datePart = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
        java.util.Random rnd = new java.util.Random();
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        for (int attempt = 0; attempt < 10; attempt++) {
            StringBuilder sb = new StringBuilder("BK-");
            sb.append(datePart).append("-");
            for (int i = 0; i < 4; i++) {
                sb.append(chars.charAt(rnd.nextInt(chars.length())));
            }
            String code = sb.toString();
            if (getBookingByCode(code) == null) {
                return code;
            }
        }
        return "BK-" + datePart + "-" + (int)(System.currentTimeMillis() % 10000);
    }

    public boolean isVehicleAvailableForPeriod(int vehicleId, java.util.Date pickup, java.util.Date returnDate) {
        cancelExpiredPendingBookings();
        String sql = "SELECT COUNT(*) FROM Bookings bk " +
                     "WHERE bk.VehicleId = ? " +
                     "AND ( " +
                     "    (bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME()) " +
                     "    OR " +
                     "    (bk.BookingStatus IN ('Confirmed', 'InProgress') " +
                     "     AND bk.ActualReturnDateTime IS NULL " +
                     "     AND NOT EXISTS ( " +
                     "         SELECT 1 FROM InspectionReports ir " +
                     "         WHERE ir.BookingId = bk.BookingId AND ir.InspectionType = 'Return' " +
                     "     ) " +
                     "    ) " +
                     ") " +
                     "AND ? < (CASE WHEN bk.BookingStatus = 'InProgress' AND bk.ActualReturnDateTime IS NULL AND bk.ReturnDateTime < SYSDATETIME() THEN SYSDATETIME() ELSE bk.ReturnDateTime END) " +
                     "AND ? > bk.PickupDateTime";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            ps.setTimestamp(2, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) == 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return true;
    }

    /**
     * Tìm 1 xe khả dụng trong cụm xe (pool) thuộc ModelId trong khoảng thời gian [pickup, returnDate].
     * Ưu tiên chiếc xe mà khách đang xem (preferredVehicleId) nếu nó còn trống; nếu bận thì tự động gán xe khác cùng mẫu.
     */
    public Vehicle findAvailableVehicleForModel(int modelId, java.util.Date pickup, java.util.Date returnDate, int preferredVehicleId) {
        cancelExpiredPendingBookings();
        new VehicleDAO().syncMaintenanceDueVehicles();
        String sql = "SELECT v.VehicleId, v.ModelId, v.LicensePlate, v.Color, v.CurrentOdo, " +
                     "       v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation " +
                     "FROM Vehicles v " +
                     "WHERE v.ModelId = ? " +
                     "  AND v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Maintenance') " +
                     "  AND v.CurrentOdo < COALESCE((SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC), 10000) " +
                     "  AND NOT EXISTS ( " +
                     "      SELECT 1 FROM Bookings bk " +
                     "      WHERE bk.VehicleId = v.VehicleId " +
                     "        AND ( " +
                     "            (bk.BookingStatus = 'PendingPayment' AND bk.PaymentHoldExpiresAt > SYSDATETIME()) " +
                     "            OR " +
                     "            (bk.BookingStatus IN ('Confirmed', 'InProgress') " +
                     "             AND bk.ActualReturnDateTime IS NULL " +
                     "             AND NOT EXISTS ( " +
                     "                 SELECT 1 FROM InspectionReports ir " +
                     "                 WHERE ir.BookingId = bk.BookingId AND ir.InspectionType = 'Return' " +
                     "             ) " +
                     "            ) " +
                     "        ) " +
                     "        AND ? < (CASE WHEN bk.BookingStatus = 'InProgress' AND bk.ActualReturnDateTime IS NULL AND bk.ReturnDateTime < SYSDATETIME() THEN SYSDATETIME() ELSE bk.ReturnDateTime END) " +
                     "        AND ? > bk.PickupDateTime " +
                     "  ) " +
                     "  AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(? AS DATE)) " +
                     "ORDER BY " +
                     "  CASE WHEN v.VehicleId = ? AND v.VehicleStatus = 'Available' THEN 0 " +
                     "       WHEN v.VehicleId = ? THEN 1 " +
                     "       WHEN v.VehicleStatus = 'Available' THEN 2 " +
                     "       ELSE 3 END, " +
                     "  v.VehicleId ASC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, modelId);
            ps.setTimestamp(2, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));
            ps.setInt(5, preferredVehicleId);
            ps.setInt(6, preferredVehicleId);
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
                    return v;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Kiểm tra xem các xe thuộc model này có đang bị người khác tạm giữ chỗ thanh toán (PendingPayment) hay không.
     */
    public boolean isModelHolding(int modelId, java.util.Date pickup, java.util.Date returnDate) {
        cancelExpiredPendingBookings();
        new VehicleDAO().syncMaintenanceDueVehicles();
        String sql = "SELECT COUNT(*) FROM Vehicles v " +
                     "WHERE v.ModelId = ? " +
                     "  AND v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Maintenance') " +
                     "  AND v.CurrentOdo < COALESCE((SELECT TOP 1 x.NextDueOdo FROM VehicleMaintenances x WHERE x.VehicleId = v.VehicleId AND x.Status = 'Completed' ORDER BY x.ServiceDate DESC, x.MaintenanceId DESC), 10000) " +
                     "  AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(? AS DATE)) " +
                     "  AND EXISTS ( " +
                     "      SELECT 1 FROM Bookings bk " +
                     "      WHERE bk.VehicleId = v.VehicleId " +
                     "        AND bk.BookingStatus = 'PendingPayment' " +
                     "        AND bk.PaymentHoldExpiresAt > SYSDATETIME() " +
                     "        AND ? < bk.ReturnDateTime " +
                     "        AND ? > bk.PickupDateTime " +
                     "  )";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, modelId);
            ps.setTimestamp(2, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public int createBooking(Booking booking) throws Exception {
        // Lưu kèm snapshot tên model + biển số tại thời điểm đặt (VehicleModelSnapshot/LicensePlateSnapshot).
        String sql = "INSERT INTO Bookings (" +
                "BookingCode, CustomerId, VehicleId, PolicyId, " +
                "PickupDateTime, ReturnDateTime, PickupLocation, ReturnLocation, " +
                "DeliveryFee, RentalAmount, DepositAmount, TotalAmount, " +
                "BookingStatus, PaymentHoldExpiresAt, CreatedAt, " +
                "VehicleModelSnapshot, LicensePlateSnapshot) " +
                "OUTPUT INSERTED.BookingId " +
                "SELECT ?, ?, v.VehicleId, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATETIME(), vm.ModelName, v.LicensePlate " +
                "FROM Vehicles v JOIN VehicleModels vm ON vm.ModelId = v.ModelId " +
                "WHERE v.VehicleId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, booking.getBookingCode());
            ps.setInt(2, booking.getCustomerId());
            ps.setInt(3, booking.getPolicyId() > 0 ? booking.getPolicyId() : 1);
            ps.setTimestamp(4, new java.sql.Timestamp(booking.getPickupDateTime().getTime()));
            ps.setTimestamp(5, new java.sql.Timestamp(booking.getReturnDateTime().getTime()));
            ps.setString(6, booking.getPickupLocation() != null ? booking.getPickupLocation() : "Bãi xe trung tâm aCRS");
            ps.setString(7, booking.getReturnLocation() != null ? booking.getReturnLocation() : "Bãi xe trung tâm aCRS");
            ps.setBigDecimal(8, booking.getDeliveryFee() != null ? booking.getDeliveryFee() : java.math.BigDecimal.ZERO);
            ps.setBigDecimal(9, booking.getRentalAmount() != null ? booking.getRentalAmount() : java.math.BigDecimal.ZERO);
            ps.setBigDecimal(10, booking.getDepositAmount() != null ? booking.getDepositAmount() : java.math.BigDecimal.ZERO);
            ps.setBigDecimal(11, booking.getTotalAmount() != null ? booking.getTotalAmount() : java.math.BigDecimal.ZERO);
            ps.setString(12, booking.getBookingStatus() != null ? booking.getBookingStatus() : "PendingPayment");
            ps.setTimestamp(13, new java.sql.Timestamp(booking.getPaymentHoldExpiresAt().getTime()));
            ps.setInt(14, booking.getVehicleId());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int id = rs.getInt(1);
                    booking.setBookingId(id);
                    return id;
                }
            }
        }
        throw new Exception("Không thể tạo đơn đặt xe trong hệ thống.");
    }
    public Booking getBookingById(int bookingId) {
        String sql = "select * from Bookings where BookingId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToBooking(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Booking getBookingByCode(String bookingCode) {
        String sql = "select * from Bookings where BookingCode = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, bookingCode);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToBooking(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Booking getFirstActiveBooking() {
        String sql = "select top 1 * from Bookings where BookingStatus in ('InProgress', 'Confirmed') order by BookingId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return mapResultSetToBooking(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateActualReturnTime(int bookingId) {
        String sql = "UPDATE Bookings SET ActualReturnDateTime = SYSDATETIME(), " +
                     "ReturnDateTime = CASE WHEN ReturnDateTime > SYSDATETIME() THEN SYSDATETIME() ELSE ReturnDateTime END " +
                     "WHERE BookingId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean completeRentalContract(int bookingId) {
        String sql = "UPDATE Bookings SET BookingStatus = 'Completed', ActualReturnDateTime = COALESCE(ActualReturnDateTime, SYSDATETIME()) WHERE BookingId = ? AND BookingStatus = 'InProgress'";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateBookingStatus(int bookingId, String status) {
        String sql = "update Bookings set BookingStatus = ? where BookingId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, bookingId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        String sql = "select * from Bookings order by BookingId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSetToBooking(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Tối ưu hóa hiệu năng cao cho trang Return Inspection của Staff (không bị N+1 query).
     * Chỉ lấy các booking đang InProgress, đã có PreHandover và CHƯA có Return inspection.
     */
    public List<Booking> getEligibleReturnBookings() {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT b.* FROM Bookings b "
                   + "WHERE b.BookingStatus = 'InProgress' "
                   + "  AND EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'PreHandover') "
                   + "  AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return') "
                   + "ORDER BY b.BookingId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSetToBooking(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy danh sách các booking vừa hoàn tất thu hồi xe gần đây.
     */
    public List<Booking> getRecentReturnedBookings(int limit) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT TOP (?) b.* FROM Bookings b "
                   + "JOIN (SELECT BookingId, MAX(InspectedAt) AS MaxInspectedAt FROM InspectionReports WHERE InspectionType = 'Return' GROUP BY BookingId) ir ON ir.BookingId = b.BookingId "
                   + "ORDER BY ir.MaxInspectedAt DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit <= 0 ? 5 : limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToBooking(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }


    public List<com.swp391.acrs.model.BookingSettlementView> getAllContractSettlementViews() {
        List<com.swp391.acrs.model.BookingSettlementView> list = new ArrayList<>();
        String sql = "SELECT b.BookingId, b.BookingCode, b.CustomerId, b.VehicleId, b.PolicyId, "
                   + "       b.PickupDateTime, b.ReturnDateTime, b.ActualPickupDateTime, b.ActualReturnDateTime, "
                   + "       b.PickupLocation, b.ReturnLocation, b.DeliveryFee, b.RentalAmount, "
                   + "       b.DepositAmount, b.TotalAmount, b.BookingStatus, b.PaymentHoldExpiresAt, b.CreatedAt, "
                   + "       v.LicensePlate, v.VehicleStatus, vm.ModelName, vm.ModelYear, "
                   + "       u.FullName AS CustomerFullName, u.PhoneNumber AS CustomerPhone, "
                   + "       CASE WHEN EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return') THEN 1 ELSE 0 END AS HasReturn, "
                   + "       (SELECT COUNT(*) FROM IncidentDamageCases idc WHERE idc.BookingId = b.BookingId AND idc.Status = 'Pending') AS PendingDamageCount, "
                   + "       ds.SettlementStatus AS RawSettlementStatus, "
                   + "       ds.HoldUntilDate, ds.TrafficFineChecked, ds.InitialDeposit, "
                   + "       ds.DeductedDamage, ds.DeductedCharges, ds.DeductedTrafficFine, ds.RefundAmount "
                   + "FROM Bookings b "
                   + "JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId "
                   + "JOIN Users u ON cp.UserId = u.UserId "
                   + "LEFT JOIN DepositSettlements ds ON ds.BookingId = b.BookingId "
                   + "WHERE b.BookingStatus IN ('InProgress', 'Completed') "
                   + "ORDER BY b.CreatedAt DESC, b.BookingId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                com.swp391.acrs.model.BookingSettlementView view = new com.swp391.acrs.model.BookingSettlementView();
                
                Booking b = mapResultSetToBooking(rs);
                view.setBooking(b);
                
                String modelName = rs.getString("ModelName");
                int modelYear = rs.getInt("ModelYear");
                String plate = rs.getString("LicensePlate");
                String vName = (modelName != null ? modelName + (modelYear > 0 ? " (" + modelYear + ")" : "") : "Xe #" + b.getVehicleId()) 
                             + (plate != null ? " (" + plate + ")" : "");
                view.setVehicleName(vName);
                view.setVehicleModel(modelName != null ? modelName + (modelYear > 0 ? " (" + modelYear + ")" : "") : vName);
                view.setLicensePlate(plate != null ? plate : "");
                view.setVehicleStatus(rs.getString("VehicleStatus"));
                
                String custName = rs.getString("CustomerFullName");
                String phone = rs.getString("CustomerPhone");
                view.setCustomerName((custName != null ? custName : "Khách #" + b.getCustomerId()) 
                                   + (phone != null ? " (" + phone + ")" : ""));
                view.setCustomerFullName(custName != null ? custName : "");
                view.setCustomerPhone(phone != null ? phone : "");
                
                boolean hasReturn = rs.getInt("HasReturn") == 1;
                int pendingDamage = rs.getInt("PendingDamageCount");
                view.setHasReturn(hasReturn);
                view.setPendingDamageCount(pendingDamage);

                java.sql.Date holdDate = rs.getDate("HoldUntilDate");
                view.setHoldUntilDate(holdDate);
                view.setTrafficFineChecked(rs.getBoolean("TrafficFineChecked"));
                view.setInitialDeposit(rs.getBigDecimal("InitialDeposit"));
                view.setDeductedDamage(rs.getBigDecimal("DeductedDamage"));
                view.setDeductedCharges(rs.getBigDecimal("DeductedCharges"));
                view.setDeductedTrafficFine(rs.getBigDecimal("DeductedTrafficFine"));
                view.setRefundAmount(rs.getBigDecimal("RefundAmount"));

                int daysRem = 0;
                if (holdDate != null) {
                    long diff = holdDate.getTime() - System.currentTimeMillis();
                    daysRem = (int) Math.ceil((double) diff / (24 * 60 * 60 * 1000));
                    if (daysRem < 0) daysRem = 0;
                }
                view.setDaysRemaining(daysRem);

                String rawStatus = rs.getString("RawSettlementStatus");
                view.setRawSettlementStatus(rawStatus);
                boolean isSettled = "RefundedByManager".equalsIgnoreCase(rawStatus)
                                 || "Completed".equalsIgnoreCase(rawStatus)
                                 || ("HeldForTrafficFine".equalsIgnoreCase(rawStatus) && b != null && "Completed".equalsIgnoreCase(b.getBookingStatus()));
                view.setSettled(isSettled);
                
                if (rawStatus != null) {
                    if ("RefundedByManager".equalsIgnoreCase(rawStatus) || "Completed".equalsIgnoreCase(rawStatus)) {
                        view.setSettlementStatus("Đã quyết toán cọc");
                    } else if ("HeldForTrafficFine".equalsIgnoreCase(rawStatus) || "HoldingForTrafficFine".equalsIgnoreCase(rawStatus)) {
                        if (b != null && "Completed".equalsIgnoreCase(b.getBookingStatus())) {
                            view.setSettlementStatus("Đã quyết toán cọc");
                        } else {
                            view.setSettlementStatus("Chờ quyết toán cọc");
                        }
                    } else if ("StaffSettled".equalsIgnoreCase(rawStatus)) {
                        view.setSettlementStatus("Chờ quyết toán cọc");
                    } else if ("PendingManagerRefund".equalsIgnoreCase(rawStatus)) {
                        view.setSettlementStatus("Chờ Manager duyệt hoàn cọc");
                    } else {
                        view.setSettlementStatus(rawStatus);
                    }
                } else {
                    view.setSettlementStatus("Chưa quyết toán cọc");
                }
                
                list.add(view);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private Booking mapResultSetToBooking(ResultSet rs) throws Exception {
        Booking b = new Booking();
        b.setBookingId(rs.getInt("BookingId"));
        b.setBookingCode(rs.getString("BookingCode"));
        b.setCustomerId(rs.getInt("CustomerId"));
        b.setVehicleId(rs.getInt("VehicleId"));
        b.setPolicyId(rs.getInt("PolicyId"));
        b.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
        b.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
        b.setActualPickupDateTime(rs.getTimestamp("ActualPickupDateTime"));
        b.setActualReturnDateTime(rs.getTimestamp("ActualReturnDateTime"));
        b.setPickupLocation(rs.getString("PickupLocation"));
        b.setReturnLocation(rs.getString("ReturnLocation"));
        b.setDeliveryFee(rs.getBigDecimal("DeliveryFee"));
        b.setRentalAmount(rs.getBigDecimal("RentalAmount"));
        try {
            b.setAddonAmount(rs.getBigDecimal("AddonAmount"));
        } catch (Exception ignored) {
            b.setAddonAmount(java.math.BigDecimal.ZERO);
        }
        b.setDepositAmount(rs.getBigDecimal("DepositAmount"));
        b.setTotalAmount(rs.getBigDecimal("TotalAmount"));
        b.setBookingStatus(rs.getString("BookingStatus"));
        b.setPaymentHoldExpiresAt(rs.getTimestamp("PaymentHoldExpiresAt"));
        b.setCreatedAt(rs.getTimestamp("CreatedAt"));
        return b;
    }

    /**
     * Tra cứu hợp đồng đang hoạt động phục vụ nghiệm thu trả xe.
     * Hỗ trợ tìm kiếm đa tiêu chí: Biển số xe, Mã booking, SĐT khách, Tên khách hàng.
     * Ràng buộc trạng thái: b.BookingStatus IN ('InProgress', 'Overdue').
     */
    public List<com.swp391.acrs.model.BookingSearchResult> searchActiveBookingsForReturn(String keyword) {
        List<com.swp391.acrs.model.BookingSearchResult> list = new ArrayList<>();
        String sql = "SELECT b.BookingId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, "
                   + "       b.ActualPickupDateTime, b.DepositAmount, b.RentalAmount, "
                   + "       v.VehicleId, v.LicensePlate, v.Color, vm.ModelName, "
                   + "       cp.CustomerId, u.FullName AS CustomerFullName, u.PhoneNumber AS CustomerPhone "
                   + "FROM Bookings b "
                   + "JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId "
                   + "JOIN Users u ON cp.UserId = u.UserId "
                   + "WHERE b.BookingStatus IN ('InProgress', 'Overdue') "
                   + "  AND EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'PreHandover') "
                   + "  AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return') ";

        boolean hasKeyword = keyword != null && !keyword.trim().isEmpty();
        if (hasKeyword) {
            sql += "  AND (v.LicensePlate LIKE ? OR b.BookingCode LIKE ? OR u.PhoneNumber LIKE ? OR u.FullName LIKE ?) ";
        }
        sql += "ORDER BY b.ReturnDateTime ASC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (hasKeyword) {
                String pattern = "%" + keyword.trim() + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
                ps.setString(4, pattern);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    com.swp391.acrs.model.BookingSearchResult r = new com.swp391.acrs.model.BookingSearchResult();
                    r.setBookingId(rs.getInt("BookingId"));
                    r.setBookingCode(rs.getString("BookingCode"));
                    r.setBookingStatus(rs.getString("BookingStatus"));
                    r.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    r.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    r.setActualPickupDateTime(rs.getTimestamp("ActualPickupDateTime"));
                    r.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                    r.setRentalAmount(rs.getBigDecimal("RentalAmount"));
                    r.setVehicleId(rs.getInt("VehicleId"));
                    r.setLicensePlate(rs.getString("LicensePlate"));
                    r.setModelName(rs.getString("ModelName"));
                    r.setColor(rs.getString("Color"));
                    r.setCustomerId(rs.getInt("CustomerId"));
                    r.setCustomerName(rs.getString("CustomerFullName"));
                    r.setPhoneNumber(rs.getString("CustomerPhone"));

                    if (r.getReturnDateTime() != null && r.getReturnDateTime().before(new java.util.Date())) {
                        r.setOverdue(true);
                        long diffMillis = System.currentTimeMillis() - r.getReturnDateTime().getTime();
                        long hours = diffMillis / (1000 * 60 * 60);
                        long mins = (diffMillis / (1000 * 60)) % 60;
                        if (hours > 0) {
                            r.setOverdueText(hours + " giờ " + mins + " phút");
                        } else {
                            r.setOverdueText(mins + " phút");
                        }
                    } else {
                        r.setOverdue(false);
                    }
                    list.add(r);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * UC17 - View Booking History: Lấy danh sách chuyến đi của khách hàng theo bộ lọc tab và từ khóa
     */
    public List<com.swp391.acrs.model.CustomerBookingView> getCustomerBookings(int customerId, String tabFilter, String keyword) {
        cancelExpiredPendingBookings();
        List<com.swp391.acrs.model.CustomerBookingView> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT b.BookingId, b.BookingCode, b.CustomerId, b.VehicleId, b.PolicyId, ")
           .append("       b.PickupDateTime, b.ReturnDateTime, b.ActualPickupDateTime, b.ActualReturnDateTime, ")
           .append("       b.PickupLocation, b.ReturnLocation, b.DeliveryFee, b.RentalAmount, ")
           .append("       b.DepositAmount, b.TotalAmount, b.BookingStatus, b.PaymentHoldExpiresAt, b.CreatedAt, ")
           .append("       v.LicensePlate, vm.ModelName, cb.BrandName, ct.TypeName, sc.SeatCount, ")
           .append("       (SELECT TOP 1 vi.ImageUrl FROM VehicleImages vi WHERE vi.VehicleId = v.VehicleId AND vi.IsPrimary = 1) AS PrimaryImageUrl, ")
           .append("       CASE WHEN EXISTS (SELECT 1 FROM PaymentTransactions pt WHERE pt.BookingId = b.BookingId AND pt.TransactionStatus = 'Success') THEN 'Paid' ELSE 'Unpaid' END AS PaymentStatus ")
           .append("FROM Bookings b ")
           .append("JOIN Vehicles v ON b.VehicleId = v.VehicleId ")
           .append("LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId ")
           .append("LEFT JOIN CarBrands cb ON vm.BrandId = cb.BrandId ")
           .append("LEFT JOIN CarTypes ct ON vm.TypeId = ct.TypeId ")
           .append("LEFT JOIN SeatingCapacities sc ON vm.CapacityId = sc.CapacityId ")
           .append("WHERE b.CustomerId = ? ");

        if ("upcoming".equalsIgnoreCase(tabFilter)) {
            sql.append("AND b.BookingStatus IN ('PendingPayment', 'Confirmed') ");
        } else if ("renting".equalsIgnoreCase(tabFilter)) {
            sql.append("AND b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL ");
        } else if ("completed".equalsIgnoreCase(tabFilter)) {
            sql.append("AND (b.BookingStatus = 'Completed' OR (b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NOT NULL)) ");
        } else if ("cancelled".equalsIgnoreCase(tabFilter)) {
            sql.append("AND b.BookingStatus = 'Cancelled' ");
        }

        boolean hasKeyword = keyword != null && !keyword.trim().isEmpty();
        if (hasKeyword) {
            sql.append("AND (b.BookingCode LIKE ? OR vm.ModelName LIKE ? OR cb.BrandName LIKE ?) ");
        }

        sql.append("ORDER BY b.CreatedAt DESC, b.BookingId DESC");

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            int paramIndex = 1;
            ps.setInt(paramIndex++, customerId);
            if (hasKeyword) {
                String pattern = "%" + keyword.trim() + "%";
                ps.setString(paramIndex++, pattern);
                ps.setString(paramIndex++, pattern);
                ps.setString(paramIndex++, pattern);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    com.swp391.acrs.model.CustomerBookingView view = new com.swp391.acrs.model.CustomerBookingView();
                    view.setBookingId(rs.getInt("BookingId"));
                    view.setBookingCode(rs.getString("BookingCode"));
                    view.setBookingStatus(rs.getString("BookingStatus"));
                    view.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    view.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    view.setActualPickupDateTime(rs.getTimestamp("ActualPickupDateTime"));
                    view.setActualReturnDateTime(rs.getTimestamp("ActualReturnDateTime"));
                    view.setPickupLocation(rs.getString("PickupLocation"));
                    view.setReturnLocation(rs.getString("ReturnLocation"));
                    view.setRentalAmount(rs.getBigDecimal("RentalAmount"));
                    view.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                    view.setTotalAmount(rs.getBigDecimal("TotalAmount"));
                    view.setCreatedAt(rs.getTimestamp("CreatedAt"));
                    view.setPaymentHoldExpiresAt(rs.getTimestamp("PaymentHoldExpiresAt"));
                    view.setVehicleId(rs.getInt("VehicleId"));
                    view.setModelName(rs.getString("ModelName"));
                    view.setBrandName(rs.getString("BrandName"));
                    view.setTypeName(rs.getString("TypeName"));
                    view.setSeatCount(rs.getInt("SeatCount"));
                    view.setLicensePlate(rs.getString("LicensePlate"));
                    view.setPrimaryImageUrl(rs.getString("PrimaryImageUrl"));
                    view.setPaymentStatus(rs.getString("PaymentStatus"));
                    list.add(view);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * UC18 - Cancel Booking: Hủy đơn đặt xe và giải phóng trạng thái xe
     */
    public boolean cancelBookingOrder(int bookingId) {
        String sql = "UPDATE Bookings SET BookingStatus = 'Cancelled' WHERE BookingId = ? AND BookingStatus IN ('PendingPayment', 'Confirmed')";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}

