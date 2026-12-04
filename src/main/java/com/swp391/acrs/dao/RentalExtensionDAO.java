package com.swp391.acrs.dao;

import com.swp391.acrs.model.RentalExtension;
import com.swp391.acrs.model.RentalExtensionBookingOption;
import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class RentalExtensionDAO extends DBContext {

    /**
     * Lấy ngày hết hạn đăng kiểm của xe gán với đơn đặt xe để chặn gia hạn nếu trùng/quá hạn đăng kiểm.
     */


    // kiểm tra thời gian đăng ký kiểm định xe, kiểm tra trước khi auto duyệt xe
    public java.sql.Date getVehicleInspectionDateByBookingId(int bookingId) {
        String sql = "SELECT v.InspectionDate FROM Bookings b JOIN Vehicles v ON b.VehicleId = v.VehicleId WHERE b.BookingId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDate("InspectionDate");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    //tạo yêu cầu gia hạn
    public int createExtensionRequest(RentalExtension ext) {
        String sql = "INSERT INTO RentalExtensions (BookingId, RequestedReturnDateTime, ExtraHours, ExtraAmount, Status, RequestedAt, CustomerNote) "
                   + "VALUES (?, ?, ?, ?, 'Pending', SYSDATETIME(), ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, ext.getBookingId());
            ps.setTimestamp(2, new Timestamp(ext.getRequestedReturnDateTime().getTime()));
            ps.setInt(3, ext.getExtraHours());
            ps.setBigDecimal(4, ext.getExtraAmount());
            ps.setString(5, ext.getCustomerNote());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }
   //kiểm tra yêu cầu, không cho khách tạo yêu  cầu mới khi còn yêu cầu đang chờ
    public boolean hasPendingExtension(int bookingId) {
        String sql = "SELECT COUNT(*) FROM RentalExtensions WHERE BookingId = ? AND Status = 'Pending'";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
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
    // lấy danh sách xe đang thuê để gia hạn
    public List<RentalExtensionBookingOption> getCustomerActiveBookingOptions(int customerId) {
        List<RentalExtensionBookingOption> list = new ArrayList<>();
        if (customerId <= 0) {
            return list;
        }
        String sql = "SELECT b.BookingId, b.VehicleId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.RentalAmount, "
                   + "coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, v.InspectionDate, "
                   + "rpc.BasePriceDaily, rpc.BasePriceHourly, "
                   + "(SELECT MIN(nb.PickupDateTime) FROM Bookings nb "
                   + " WHERE nb.VehicleId = b.VehicleId AND nb.BookingId != b.BookingId "
                   + "   AND (nb.BookingStatus IN ('Confirmed', 'InProgress') OR (nb.BookingStatus = 'PendingPayment' AND nb.PaymentHoldExpiresAt > SYSDATETIME())) "
                   + "   AND nb.PickupDateTime >= b.ReturnDateTime) AS NextBookingPickup, "
                   + "(SELECT COUNT(*) FROM RentalExtensions re WHERE re.BookingId = b.BookingId AND re.Status = 'Pending') AS PendingCount "
                   + "FROM Bookings b "
                   + "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "LEFT JOIN RentalPriceConfigs rpc ON vm.ModelId = rpc.ModelId AND rpc.Status = 'Active' "
                   + "WHERE b.BookingStatus = 'InProgress' AND b.ActualReturnDateTime IS NULL "
                   + "AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return') "
                   + "AND b.CustomerId = ? "
                   + "ORDER BY b.BookingId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RentalExtensionBookingOption opt = new RentalExtensionBookingOption();
                    opt.setBookingId(rs.getInt("BookingId"));
                    opt.setVehicleId(rs.getInt("VehicleId"));
                    opt.setBookingCode(rs.getString("BookingCode"));
                    opt.setBookingStatus(rs.getString("BookingStatus"));
                    opt.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    opt.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    opt.setCarName(rs.getString("CarName"));
                    opt.setLicensePlate(rs.getString("LicensePlate"));
                    opt.setInspectionDate(rs.getDate("InspectionDate"));
                    opt.setRentalAmount(rs.getBigDecimal("RentalAmount"));
                    opt.setHasPendingExtension(rs.getInt("PendingCount") > 0);
                    opt.setNextBookingPickup(rs.getTimestamp("NextBookingPickup"));

                    BigDecimal baseDaily = rs.getBigDecimal("BasePriceDaily");
                    BigDecimal baseHourly = rs.getBigDecimal("BasePriceHourly");
                    if (baseDaily != null && baseDaily.compareTo(BigDecimal.ZERO) > 0) {
                        opt.setPricePerDay(baseDaily);
                    } else {
                        opt.setPricePerDay(opt.getDailyRate());
                    }
                    if (baseHourly != null && baseHourly.compareTo(BigDecimal.ZERO) > 0) {
                        opt.setPricePerHour(baseHourly);
                    } else if (opt.getPricePerDay() != null) {
                        opt.setPricePerHour(opt.getPricePerDay().divide(BigDecimal.valueOf(10), 0, RoundingMode.HALF_UP));
                    }
                    list.add(opt);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    //tính phí gia hạn dựa trên giá của xe
    public RentalExtensionBookingOption getBookingPricing(int bookingId) {
        String sql = "SELECT b.BookingId, b.VehicleId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.RentalAmount, "
                   + "coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, v.InspectionDate, "
                   + "rpc.BasePriceDaily, rpc.BasePriceHourly, "
                   + "(SELECT MIN(nb.PickupDateTime) FROM Bookings nb "
                   + " WHERE nb.VehicleId = b.VehicleId AND nb.BookingId != b.BookingId "
                   + "   AND (nb.BookingStatus IN ('Confirmed', 'InProgress') OR (nb.BookingStatus = 'PendingPayment' AND nb.PaymentHoldExpiresAt > SYSDATETIME())) "
                   + "   AND nb.PickupDateTime >= b.ReturnDateTime) AS NextBookingPickup "
                   + "FROM Bookings b "
                   + "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "LEFT JOIN RentalPriceConfigs rpc ON vm.ModelId = rpc.ModelId AND rpc.Status = 'Active' "
                   + "WHERE b.BookingId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    RentalExtensionBookingOption opt = new RentalExtensionBookingOption();
                    opt.setBookingId(rs.getInt("BookingId"));
                    opt.setVehicleId(rs.getInt("VehicleId"));
                    opt.setBookingCode(rs.getString("BookingCode"));
                    opt.setBookingStatus(rs.getString("BookingStatus"));
                    opt.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    opt.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    opt.setCarName(rs.getString("CarName"));
                    opt.setLicensePlate(rs.getString("LicensePlate"));
                    opt.setInspectionDate(rs.getDate("InspectionDate"));
                    opt.setRentalAmount(rs.getBigDecimal("RentalAmount"));
                    opt.setNextBookingPickup(rs.getTimestamp("NextBookingPickup"));

                    BigDecimal baseDaily = rs.getBigDecimal("BasePriceDaily");
                    BigDecimal baseHourly = rs.getBigDecimal("BasePriceHourly");
                    if (baseDaily != null && baseDaily.compareTo(BigDecimal.ZERO) > 0) {
                        opt.setPricePerDay(baseDaily);
                    } else {
                        opt.setPricePerDay(opt.getDailyRate());
                    }
                    if (baseHourly != null && baseHourly.compareTo(BigDecimal.ZERO) > 0) {
                        opt.setPricePerHour(baseHourly);
                    } else if (opt.getPricePerDay() != null) {
                        opt.setPricePerHour(opt.getPricePerDay().divide(BigDecimal.valueOf(10), 0, RoundingMode.HALF_UP));
                    }
                    return opt;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    //kiểm tra trùng lịch xe
    public com.swp391.acrs.model.Booking getConflictingBooking(int vehicleId, int currentBookingId, Date currentReturn, Date requestedReturn) {
        String sql = "SELECT TOP 1 b.BookingId, b.BookingCode, b.PickupDateTime, b.ReturnDateTime "
                   + "FROM Bookings b "
                   + "WHERE b.VehicleId = ? "
                   + "  AND b.BookingId != ? "
                   + "  AND (b.BookingStatus IN ('Confirmed', 'InProgress') "
                   + "       OR (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME())) "
                   + "  AND ? < b.ReturnDateTime AND ? > b.PickupDateTime "
                   + "ORDER BY b.PickupDateTime ASC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, vehicleId);
            ps.setInt(2, currentBookingId);
            ps.setTimestamp(3, new Timestamp(currentReturn.getTime()));
            ps.setTimestamp(4, new Timestamp(requestedReturn.getTime()));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    com.swp391.acrs.model.Booking b = new com.swp391.acrs.model.Booking();
                    b.setBookingId(rs.getInt("BookingId"));
                    b.setBookingCode(rs.getString("BookingCode"));
                    b.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    b.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    return b;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
// tự động phê duyệt tưc thì
    public boolean autoApproveExtension(RentalExtension ext, Date newReturnTime) {
        String insertExtSql = "INSERT INTO RentalExtensions (BookingId, RequestedReturnDateTime, ExtraHours, ExtraAmount, Status, RequestedAt, ReviewedAt, CustomerNote, ManagerNote) "
                            + "VALUES (?, ?, ?, ?, 'Approved', SYSDATETIME(), SYSDATETIME(), ?, N'Tự động xác nhận bởi hệ thống')";
        String updateBookingSql = "UPDATE Bookings SET ReturnDateTime = ? WHERE BookingId = ?";

        Connection con = null;
        try {
            con = getConnection();
            con.setAutoCommit(false);

            try (PreparedStatement psExt = con.prepareStatement(insertExtSql, Statement.RETURN_GENERATED_KEYS)) {
                psExt.setInt(1, ext.getBookingId());
                psExt.setTimestamp(2, new Timestamp(ext.getRequestedReturnDateTime().getTime()));
                psExt.setInt(3, ext.getExtraHours());
                psExt.setBigDecimal(4, ext.getExtraAmount());
                psExt.setString(5, ext.getCustomerNote());
                psExt.executeUpdate();
                try (ResultSet rs = psExt.getGeneratedKeys()) {
                    if (rs.next()) {
                        ext.setExtensionId(rs.getInt(1));
                    }
                }
            }

            try (PreparedStatement psBook = con.prepareStatement(updateBookingSql)) {
                psBook.setTimestamp(1, new Timestamp(newReturnTime.getTime()));
                psBook.setInt(2, ext.getBookingId());
                psBook.executeUpdate();
            }

            if (ext.getExtraAmount() != null && ext.getExtraAmount().compareTo(BigDecimal.ZERO) > 0) {
                String insertTxSql = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) "
                                   + "VALUES (?, ?, N'VNPay', N'Extra_Charge_Pay', ?, N'Success', 'VNPAY', SYSDATETIME())";
                try (PreparedStatement psTx = con.prepareStatement(insertTxSql)) {
                    psTx.setInt(1, ext.getBookingId());
                    psTx.setString(2, "EXT-" + ext.getBookingId() + "-" + System.currentTimeMillis());
                    psTx.setBigDecimal(3, ext.getExtraAmount());
                    psTx.executeUpdate();
                } catch (Exception ignored) {}
            }
            if (true) {
            }

            con.commit();
            return true;
        } catch (Exception e) {
            if (con != null) {
                try { con.rollback(); } catch (Exception ignored) {}
            }
            e.printStackTrace();
            return false;
        } finally {
            if (con != null) {
                try { con.setAutoCommit(true); con.close(); } catch (Exception ignored) {}
            }
        }
    }
//lọc và tìm kiếm gia hạn
    public List<RentalExtension> getCustomerExtensions(int customerId) {
        List<RentalExtension> list = new ArrayList<>();
        if (customerId <= 0) {
            return list;
        }
        String sql = "SELECT e.*, b.BookingCode, b.ReturnDateTime AS CurrentReturnDateTime, "
                   + "coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate "
                   + "FROM RentalExtensions e "
                   + "JOIN Bookings b ON e.BookingId = b.BookingId "
                   + "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "WHERE b.CustomerId = ? "
                   + "ORDER BY e.ExtensionId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSet(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<RentalExtension> getAllExtensions(String statusFilter) {
        return getAllExtensions(statusFilter, null);
    }


    //loc và tìm kiếm
    public List<RentalExtension> getAllExtensions(String statusFilter, String keyword) {
        List<RentalExtension> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT e.*, b.BookingCode, b.ReturnDateTime AS CurrentReturnDateTime, b.PickupDateTime, b.BookingStatus, "
          + "coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, "
          + "v.Color AS CarColor, v.VehicleStatus, "
          + "coalesce(u.FullName, N'Khách hàng') AS CustomerName, u.PhoneNumber AS CustomerPhone, u.Email AS CustomerEmail, "
          + "cp.CitizenId "
          + "FROM RentalExtensions e "
          + "JOIN Bookings b ON e.BookingId = b.BookingId "
          + "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId "
          + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
          + "LEFT JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId "
          + "LEFT JOIN Users u ON cp.UserId = u.UserId "
          + "WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();

        if (statusFilter != null && !statusFilter.trim().isEmpty() && !"all".equalsIgnoreCase(statusFilter.trim())) {
            if ("in_progress".equalsIgnoreCase(statusFilter.trim())) {
                sql.append("AND b.BookingStatus = 'InProgress' ");
            } else if ("completed".equalsIgnoreCase(statusFilter.trim())) {
                sql.append("AND b.BookingStatus IN ('Completed', 'Returned') ");
            } else if ("Approved".equalsIgnoreCase(statusFilter.trim())) {
                sql.append("AND e.Status = 'Approved' ");
            } else if ("Pending".equalsIgnoreCase(statusFilter.trim())) {
                sql.append("AND e.Status = 'Pending' ");
            }
        }

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (b.BookingCode LIKE ? OR v.LicensePlate LIKE ? OR vm.ModelName LIKE ? OR u.FullName LIKE ? OR u.PhoneNumber LIKE ?) ");
            String pat = "%" + keyword.trim() + "%";
            params.add(pat);
            params.add(pat);
            params.add(pat);
            params.add(pat);
            params.add(pat);
        }

        sql.append("ORDER BY e.ExtensionId DESC");

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSet(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public RentalExtension getExtensionById(int extensionId) {
        String sql = "SELECT e.*, b.BookingCode, b.ReturnDateTime AS CurrentReturnDateTime, "
                   + "coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, "
                   + "coalesce(u.FullName, N'Khách hàng') AS CustomerName, u.PhoneNumber AS CustomerPhone "
                   + "FROM RentalExtensions e "
                   + "JOIN Bookings b ON e.BookingId = b.BookingId "
                   + "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "LEFT JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId "
                   + "LEFT JOIN Users u ON cp.UserId = u.UserId "
                   + "WHERE e.ExtensionId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, extensionId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean reviewExtension(int extensionId, int managerId, String decision, String managerNote) {
        String updateExtSql = "UPDATE RentalExtensions SET Status = ?, ReviewedByStaffId = ?, ReviewedAt = SYSDATETIME(), ManagerNote = ? "
                            + "WHERE ExtensionId = ? AND Status = 'Pending'";
        String updateBookingSql = "UPDATE Bookings SET ReturnDateTime = ? WHERE BookingId = ?";

        Connection con = null;
        try {
            con = getConnection();
            con.setAutoCommit(false);

            RentalExtension ext = getExtensionById(extensionId);
            if (ext == null || !"Pending".equalsIgnoreCase(ext.getStatus())) {
                con.rollback();
                return false;
            }

            try (PreparedStatement psExt = con.prepareStatement(updateExtSql)) {
                psExt.setString(1, decision);
                psExt.setInt(2, managerId);
                psExt.setString(3, managerNote);
                psExt.setInt(4, extensionId);
                int affected = psExt.executeUpdate();
                if (affected <= 0) {
                    con.rollback();
                    return false;
                }
            }

            if ("Approved".equalsIgnoreCase(decision)) {
                java.sql.Date inspDate = getVehicleInspectionDateByBookingId(ext.getBookingId());
                if (inspDate != null) {
                    java.time.LocalDate inspLocalDate = inspDate.toLocalDate();
                    java.time.LocalDate reqLocalDate = new java.sql.Date(ext.getRequestedReturnDateTime().getTime()).toLocalDate();
                    if (!inspLocalDate.isAfter(reqLocalDate)) {
                        con.rollback();
                        return false;
                    }
                }
                try (PreparedStatement psBook = con.prepareStatement(updateBookingSql)) {
                    psBook.setTimestamp(1, new Timestamp(ext.getRequestedReturnDateTime().getTime()));
                    psBook.setInt(2, ext.getBookingId());
                    psBook.executeUpdate();
            }

            if (!"Cancelled".equalsIgnoreCase(ext.getStatus()) && ext.getExtraAmount() != null && ext.getExtraAmount().compareTo(BigDecimal.ZERO) > 0) {
                String insertTxSql = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) "
                                   + "VALUES (?, ?, N'VNPay', N'Extra_Charge_Pay', ?, N'Success', 'VNPAY', SYSDATETIME())";
                try (PreparedStatement psTx = con.prepareStatement(insertTxSql)) {
                    psTx.setInt(1, ext.getBookingId());
                    psTx.setString(2, "EXT-" + ext.getBookingId() + "-" + System.currentTimeMillis());
                    psTx.setBigDecimal(3, ext.getExtraAmount());
                    psTx.executeUpdate();
                } catch (Exception ignored) {}
            }
            if (true) {
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try { con.rollback(); } catch (Exception ignored) {}
            }
        } finally {
            if (con != null) {
                try { con.setAutoCommit(true); con.close(); } catch (Exception ignored) {}
            }
        }
        return false;
    }

    //tính tiền gia hạn
    public BigDecimal getApprovedExtensionFeeByBookingId(int bookingId) {
        String sql = "SELECT coalesce(SUM(ExtraAmount), 0) FROM RentalExtensions WHERE BookingId = ? AND Status = 'Approved'";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getBigDecimal(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return BigDecimal.ZERO;
    }

    //hiển thị tiền gia hạn ở chi tiết hợp đồng
    public List<RentalExtension> getApprovedExtensionsByBookingId(int bookingId) {
        List<RentalExtension> list = new ArrayList<>();
        String sql = "SELECT e.*, b.BookingCode, b.ReturnDateTime AS CurrentReturnDateTime, "
                   + "coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate "
                   + "FROM RentalExtensions e "
                   + "JOIN Bookings b ON e.BookingId = b.BookingId "
                   + "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId "
                   + "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId "
                   + "WHERE e.BookingId = ? AND e.Status = 'Approved' "
                   + "ORDER BY e.ExtensionId ASC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSet(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    //hủy gia hạn và hoàn tác  giờ trả xe
    public boolean cancelExtensionByCustomer(int extensionId, int customerId) {
        if (extensionId <= 0 || customerId <= 0) {
            return false;
        }
        RentalExtension ext = getExtensionById(extensionId);
        if (ext == null) {
            return false;
        }

        if (!"Approved".equalsIgnoreCase(ext.getStatus()) && !"Pending".equalsIgnoreCase(ext.getStatus())) {
            return false;
        }

        Date startTime = ext.getInitialReturnDateTime();
        if (startTime != null && new Date().after(startTime)) {
            return false;
        }

        String updateExtSql = "UPDATE RentalExtensions SET Status = 'Cancelled', ManagerNote = N'Khách hàng đã hủy gia hạn' "
                + "WHERE ExtensionId = ? AND EXISTS (SELECT 1 FROM Bookings b WHERE b.BookingId = RentalExtensions.BookingId AND b.CustomerId = ?)";
        String updateBookingSql = "UPDATE Bookings SET ReturnDateTime = ? WHERE BookingId = ? AND CustomerId = ?";

        Connection con = null;
        try {
            con = getConnection();
            con.setAutoCommit(false);

            try (PreparedStatement psExt = con.prepareStatement(updateExtSql)) {
                psExt.setInt(1, extensionId);
                psExt.setInt(2, customerId);
                int aff = psExt.executeUpdate();
                if (aff <= 0) {
                    con.rollback();
                    return false;
                }
            }

            if ("Approved".equalsIgnoreCase(ext.getStatus()) && startTime != null) {
                Timestamp remainingMax = null;
                String checkOtherSql = "SELECT MAX(RequestedReturnDateTime) FROM RentalExtensions WHERE BookingId = ? AND Status = 'Approved' AND ExtensionId != ?";
                try (PreparedStatement psCheck = con.prepareStatement(checkOtherSql)) {
                    psCheck.setInt(1, ext.getBookingId());
                    psCheck.setInt(2, extensionId);
                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (rs.next()) {
                            remainingMax = rs.getTimestamp(1);
                        }
                    }
                }
                Date targetReturn = (remainingMax != null) ? new Date(remainingMax.getTime()) : startTime;
                try (PreparedStatement psBook = con.prepareStatement(updateBookingSql)) {
                    psBook.setTimestamp(1, new Timestamp(targetReturn.getTime()));
                    ext.setStatus("Cancelled");
                    psBook.setInt(2, ext.getBookingId());
                    psBook.setInt(3, customerId);
                    psBook.executeUpdate();
                }

            if (!"Cancelled".equalsIgnoreCase(ext.getStatus()) && ext.getExtraAmount() != null && ext.getExtraAmount().compareTo(BigDecimal.ZERO) > 0) {
                String insertTxSql = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) "
                                   + "VALUES (?, ?, N'VNPay', N'Extra_Charge_Pay', ?, N'Success', 'VNPAY', SYSDATETIME())";
                try (PreparedStatement psTx = con.prepareStatement(insertTxSql)) {
                    psTx.setInt(1, ext.getBookingId());
                    psTx.setString(2, "EXT-" + ext.getBookingId() + "-" + System.currentTimeMillis());
                    psTx.setBigDecimal(3, ext.getExtraAmount());
                    psTx.executeUpdate();
                } catch (Exception ignored) {}
            }
            if (true) {
                }
            }

            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try { con.rollback(); } catch (Exception ignored) {}
            }
        } finally {
            if (con != null) {
                try { con.setAutoCommit(true); con.close(); } catch (Exception ignored) {}
            }
        }
        return false;
    }

    private RentalExtension mapResultSet(ResultSet rs) throws Exception {
        RentalExtension e = new RentalExtension();
        e.setExtensionId(rs.getInt("ExtensionId"));
        e.setBookingId(rs.getInt("BookingId"));
        e.setRequestedReturnDateTime(rs.getTimestamp("RequestedReturnDateTime"));
        e.setExtraHours(rs.getInt("ExtraHours"));
        e.setExtraAmount(rs.getBigDecimal("ExtraAmount"));
        e.setStatus(rs.getString("Status"));
        e.setRequestedAt(rs.getTimestamp("RequestedAt"));
        int staffId = rs.getInt("ReviewedByStaffId");
        e.setReviewedByStaffId(rs.wasNull() ? null : staffId);
        e.setReviewedAt(rs.getTimestamp("ReviewedAt"));

        try { e.setCustomerNote(rs.getString("CustomerNote")); } catch (Exception ignored) {}
        try { e.setManagerNote(rs.getString("ManagerNote")); } catch (Exception ignored) {}
        try { e.setBookingCode(rs.getString("BookingCode")); } catch (Exception ignored) {}
        try { e.setCarName(rs.getString("CarName")); } catch (Exception ignored) {}
        try { e.setLicensePlate(rs.getString("LicensePlate")); } catch (Exception ignored) {}
        try { e.setCustomerName(rs.getString("CustomerName")); } catch (Exception ignored) {}
        try { e.setCustomerPhone(rs.getString("CustomerPhone")); } catch (Exception ignored) {}
        try { e.setCurrentReturnDateTime(rs.getTimestamp("CurrentReturnDateTime")); } catch (Exception ignored) {}
        try { e.setPickupDateTime(rs.getTimestamp("PickupDateTime")); } catch (Exception ignored) {}
        try { e.setBookingStatus(rs.getString("BookingStatus")); } catch (Exception ignored) {}
        try { e.setCustomerEmail(rs.getString("CustomerEmail")); } catch (Exception ignored) {}
        try { e.setCitizenId(rs.getString("CitizenId")); } catch (Exception ignored) {}
        try { e.setCarColor(rs.getString("CarColor")); } catch (Exception ignored) {}
        try { e.setVehicleStatus(rs.getString("VehicleStatus")); } catch (Exception ignored) {}

        return e;
    }
}
