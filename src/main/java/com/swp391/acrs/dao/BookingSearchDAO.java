package com.swp391.acrs.dao;

import com.swp391.acrs.model.BookingSearchCriteria;
import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

/** Read-only queries for UC24. Location scope comes from the trusted login session. */
public class BookingSearchDAO extends DBContext {
    public record Result(List<Map<String, Object>> rows, int total) {}
    private static final String FROM = """
        FROM dbo.Bookings b
        JOIN dbo.CustomerProfiles cp ON cp.CustomerId = b.CustomerId
        JOIN dbo.Users u ON u.UserId = cp.UserId
        JOIN dbo.Vehicles v ON v.VehicleId = b.VehicleId
        JOIN dbo.VehicleModels m ON m.ModelId = v.ModelId
        """;

    //kiểm tra tính hợp lệ của nhân viên
    public boolean isActiveStaff(int userId) throws Exception {
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement("""
                SELECT 1 FROM dbo.Users WHERE UserId=? AND RoleId=3 AND AccountStatus=N'Active'
                AND (LockoutUntil IS NULL OR LockoutUntil <= SYSDATETIME())
                """)) {
            p.setInt(1, userId);
            try (ResultSet r = p.executeQuery()) { return r.next(); }
        }
    }

    //tìm kiếm lọc
    public Result search(BookingSearchCriteria f, Set<String> locations, boolean allLocations) throws Exception {
        return search(f, locations, allLocations, false);
    }

    public Result search(BookingSearchCriteria f, Set<String> locations, boolean allLocations, boolean contractOnly) throws Exception {
        new BookingDAO().syncOverdueBookingsAndVehicles();
        if (!allLocations && locations.isEmpty()) return new Result(List.of(), 0);
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        List<Object> args = new ArrayList<>();
        if (contractOnly) {
            // Quản lý hợp đồng: Chỉ xe đã giao và đang thuê (InProgress), hoặc đã trả xe (InProgress có ActualReturnDateTime hoặc Completed)
            where.append(" AND b.BookingStatus IN (N'InProgress', N'Completed')");
        }
        if (!allLocations) {
            where.append(" AND b.PickupLocation IN (").append(String.join(",", Collections.nCopies(locations.size(), "?"))).append(")");
            args.addAll(locations);
        }
        if (!f.keyword().isEmpty()) {
            where.append(" AND (b.BookingCode LIKE ? ESCAPE '!' OR u.FullName LIKE ? ESCAPE '!' OR u.PhoneNumber LIKE ? ESCAPE '!' OR cp.CitizenId LIKE ? ESCAPE '!' OR v.LicensePlate LIKE ? ESCAPE '!' OR b.LicensePlateSnapshot LIKE ? ESCAPE '!')");
            for (int i = 0; i < 6; i++) args.add(f.likePattern());
        }
        if (f.plate() != null && !f.plate().isEmpty()) {
            where.append(" AND (v.LicensePlate LIKE ? ESCAPE '!' OR b.LicensePlateSnapshot LIKE ? ESCAPE '!')");
            args.add(f.plateLikePattern());
            args.add(f.plateLikePattern());
        }
        if (!f.status().isEmpty()) {
            if ("Returned".equalsIgnoreCase(f.status())) {
                where.append(" AND b.BookingStatus=N'InProgress' AND b.ActualReturnDateTime IS NOT NULL");
            } else if ("InProgress".equalsIgnoreCase(f.status())) {
                where.append(" AND b.BookingStatus=N'InProgress' AND b.ActualReturnDateTime IS NULL");
            } else if (contractOnly && ("Confirmed".equalsIgnoreCase(f.status()) || "Cancelled".equalsIgnoreCase(f.status()) || "PendingPayment".equalsIgnoreCase(f.status()))) {
                where.append(" AND 1=0");
            } else {
                where.append(" AND b.BookingStatus=?");
                args.add(f.status());
            }
        }
        if (f.from() != null) { where.append(" AND b.PickupDateTime>=?"); args.add(Timestamp.valueOf(f.from().atStartOfDay())); }
        if (f.to() != null) { where.append(" AND b.PickupDateTime<?"); args.add(Timestamp.valueOf(f.to().plusDays(1).atStartOfDay())); }
        try (Connection c = getConnection()) {
            int total;
            try (PreparedStatement p = c.prepareStatement("SELECT COUNT(*) " + FROM + where)) {
                bind(p, args);
                try (ResultSet r = p.executeQuery()) { r.next(); total = r.getInt(1); }
            }
            String sql = """
                SELECT b.BookingId, b.BookingCode, u.FullName, u.PhoneNumber, COALESCE(b.VehicleModelSnapshot, m.ModelName) AS ModelName, COALESCE(b.LicensePlateSnapshot, v.LicensePlate) AS LicensePlate,
                    b.PickupDateTime, b.ReturnDateTime, b.ActualReturnDateTime, b.PickupLocation, b.ReturnLocation,
                    b.BookingStatus, b.TotalAmount, b.DepositAmount,
                    -- Tự động cộng tổng tiền thuê đã trả (RentalPaid) và tiền cọc đã đóng trừ đi tiền đã hoàn (DepositPaid) từ bảng PaymentTransactions.
                    COALESCE(pay.RentalPaid,0) RentalPaid, COALESCE(pay.DepositPaid,0) DepositPaid,
                    -- Lấy chữ ký của khách lúc nhận xe
                    preSig.CustomerSignature AS HandoverSignature,
                    -- Lấy chữ ký của khách lúc trả xe
                    retSig.CustomerSignature AS ReturnSignature,
                    -- Lấy ảnh bản hợp đồng giấy đã ký từ RentalContractEvidences
                    ev.ContractImageUrl,
                    -- Lấy tổng số giờ khách đã xin gia hạn thêm
                    COALESCE((SELECT SUM(re.ExtraHours) FROM dbo.RentalExtensions re WHERE re.BookingId = b.BookingId AND re.Status = 'Approved'), 0) AS ExtraHours
                """ + FROM + """
                OUTER APPLY (SELECT
                    SUM(CASE WHEN TransactionType IN (N'Full_Pay', N'RENTAL_PAYMENT') THEN Amount ELSE 0 END) RentalPaid,
                    SUM(CASE WHEN TransactionType IN (N'Deposit_Pay', N'DEPOSIT_PAYMENT') THEN Amount
                             WHEN TransactionType IN (N'Settlement_Refund', N'DEPOSIT_REFUND', N'REFUND') THEN -Amount ELSE 0 END) DepositPaid
                    FROM dbo.PaymentTransactions WHERE BookingId=b.BookingId AND TransactionStatus=N'Success') pay
                OUTER APPLY (SELECT TOP 1 CustomerSignature FROM dbo.InspectionReports WHERE BookingId=b.BookingId AND InspectionType='PreHandover' ORDER BY InspectionId DESC) preSig
                OUTER APPLY (SELECT TOP 1 CustomerSignature FROM dbo.InspectionReports WHERE BookingId=b.BookingId AND InspectionType='Return' ORDER BY InspectionId DESC) retSig
                OUTER APPLY (SELECT TOP 1 ContractImageUrl FROM dbo.RentalContractEvidences WHERE BookingId=b.BookingId ORDER BY EvidenceId DESC) ev
                """ + where + " ORDER BY b.PickupDateTime DESC, b.BookingId DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
            List<Map<String, Object>> rows = new ArrayList<>();
            try (PreparedStatement p = c.prepareStatement(sql)) {
                bind(p, args);
                p.setInt(args.size() + 1, (f.page() - 1) * BookingSearchCriteria.PAGE_SIZE);
                p.setInt(args.size() + 2, BookingSearchCriteria.PAGE_SIZE);
                try (ResultSet r = p.executeQuery()) {
                    while (r.next()) {
                        Map<String, Object> row = new LinkedHashMap<>();
                        for (int i = 1; i <= r.getMetaData().getColumnCount(); i++)
                            row.put(r.getMetaData().getColumnLabel(i), r.getObject(i));
                        java.math.BigDecimal rentalPaid = r.getBigDecimal("RentalPaid");
                        java.math.BigDecimal totalAmount = r.getBigDecimal("TotalAmount");
                        boolean paymentComplete = (rentalPaid != null && totalAmount != null) && rentalPaid.compareTo(totalAmount) >= 0;
                        row.put("PaymentComplete", paymentComplete);

                        String contractImg = r.getString("ContractImageUrl");
                        String sigStatus = (contractImg != null && !contractImg.isBlank()) ? "Đã ký hợp đồng" : "Chưa ký";
                        row.put("SignatureStatus", sigStatus);

                        rows.add(row);
                    }
                }
            }
            return new Result(rows, total);
        }
    }

    /** Số liệu hôm nay cho 3 thẻ thống kê, cùng phạm vi địa điểm với kết quả tra cứu. */
    public Map<String, Integer> todayStats(Set<String> locations, boolean allLocations) throws Exception {
        String scope = allLocations ? "" : " AND b.PickupLocation IN (" + String.join(",", Collections.nCopies(locations.size(), "?")) + ")";
        String sql = """
            SELECT
              (SELECT COUNT(*) FROM dbo.Bookings b WHERE b.BookingStatus=N'Confirmed'
                 AND CAST(b.PickupDateTime AS date)=CAST(SYSDATETIME() AS date)""" + scope + """
              ) PickupsToday,
              (SELECT COUNT(*) FROM dbo.Bookings b WHERE b.BookingStatus=N'InProgress'
                 AND CAST(b.ReturnDateTime AS date)=CAST(SYSDATETIME() AS date)""" + scope + """
              ) ReturnsToday,
              (SELECT COUNT(*) FROM dbo.InspectionReports i JOIN dbo.Bookings b ON b.BookingId=i.BookingId
                 WHERE CAST(i.InspectedAt AS date)=CAST(SYSDATETIME() AS date)""" + scope + """
              ) InspectedToday
            """;
        List<Object> args = new ArrayList<>();
        if (!allLocations) for (int i = 0; i < 3; i++) args.addAll(locations);
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(sql)) {
            bind(p, args);
            try (ResultSet r = p.executeQuery()) {
                r.next();
                return Map.of("pickups", r.getInt("PickupsToday"), "returns", r.getInt("ReturnsToday"), "inspected", r.getInt("InspectedToday"));
            }
        }
    }

    private static void bind(PreparedStatement p, List<Object> args) throws SQLException {
        p.setQueryTimeout(15);
        for (int i = 0; i < args.size(); i++) p.setObject(i + 1, args.get(i));
    }
}
