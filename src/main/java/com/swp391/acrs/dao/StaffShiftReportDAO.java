package com.swp391.acrs.dao;

import com.swp391.acrs.model.ShiftWindow;
import com.swp391.acrs.util.DBContext;
import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

/**
 * Báo cáo ca cá nhân của Staff (BR-67) và việc nộp / duyệt báo cáo (bảng StaffShiftReports,
 * docs/migration-iter3-staff-shift-reports.sql).
 *
 * <p>Báo cáo chỉ lấy từ dữ liệu hệ thống đã ghi nhận do CHÍNH staff đó làm trong khung giờ ca, staff không nhập số liệu tay:</p>
 * <ul>
 *   <li>Giao xe: biên bản PreHandover do staff lập (booking đã giao xe).</li>
 *   <li>Nhận trả xe: biên bản Return do staff lập.</li>
 *   <li>Thu tiền: giao dịch thu cọc của booking staff giao xe, thu bù vượt cọc của booking staff nhận trả
 *       (PaymentTransactions không lưu nhân viên nên gắn qua biên bản; bỏ dòng khấu trừ cọc tự sinh 'DED_').</li>
 *   <li>Quyết toán cọc: DepositSettlements.ProcessedByStaffId (thời điểm StaffSettledAt).</li>
 *   <li>Phụ phí ghi nhận: ExtraCharges.RecordedByStaffId.</li>
 *   <li>Kiểm kê bãi: DailyLotInspections.StaffId.</li>
 *   <li>Việc khác: AuditLogs.UserId (vd đổi xe tại bãi).</li>
 * </ul>
 */
public class StaffShiftReportDAO extends DBContext {
    static final String DEPOSIT_TYPES = "'Deposit_Pay','DEPOSIT_PAYMENT'";
    static final String COMPENSATION_TYPES = "'Extra_Charge_Pay','EXTRA_COMPENSATION','COMPENSATION_PAYMENT'";
    public static final Set<String> STATUSES = Set.of("Submitted", "Approved", "NeedsRevision");
    public static final int NOTE_MAX = 1000;

    /** Những việc staff đã làm trong một ca. */
    public record Activity(List<Map<String,Object>> handovers, List<Map<String,Object>> returns, List<Map<String,Object>> payments,
                           List<Map<String,Object>> settlements, List<Map<String,Object>> charges,
                           List<Map<String,Object>> lotChecks, List<Map<String,Object>> otherLogs) {
        public static Activity empty() { return new Activity(List.of(), List.of(), List.of(), List.of(), List.of(), List.of(), List.of()); }
        public int handoverCount() { return handovers.size(); }
        public int returnCount() { return returns.size(); }
        /** Tiền staff thu trong ca: cọc khi giao xe + thu bù khi trả xe. */
        public BigDecimal collectedTotal() { return sum(payments, "Amount"); }
        /** Tiền cọc hoàn lại cho khách trong các quyết toán staff thực hiện. */
        public BigDecimal refundTotal() { return sum(settlements, "RefundAmount"); }
        public BigDecimal chargeTotal() { return sum(charges, "Amount"); }
        public int total() {
            return handovers.size() + returns.size() + payments.size() + settlements.size() + charges.size() + lotChecks.size() + otherLogs.size();
        }
        private static BigDecimal sum(List<Map<String,Object>> rows, String column) {
            BigDecimal t = BigDecimal.ZERO;
            for (Map<String,Object> r : rows) if (r.get(column) instanceof BigDecimal a) t = t.add(a);
            return t;
        }
    }

    /** Báo cáo đã nộp (một dòng StaffShiftReports). */
    public record Submitted(int reportId, int staffId, String staffName, String staffEmail, LocalDate shiftDate, int shiftNo,
                            int handoverCount, int returnCount, BigDecimal collectedTotal, BigDecimal refundTotal, int activityCount,
                            String staffNote, String status, Timestamp submittedAt, String reviewerName, Timestamp reviewedAt, String managerNote) {
        public ShiftWindow shift() { return new ShiftWindow(shiftDate, shiftNo); }
        public boolean needsRevision() { return "NeedsRevision".equals(status); }
        public boolean pending() { return "Submitted".equals(status); }
    }

    // ------------------------------------------------------------------ hoạt động trong ca

    public Activity activity(int staffId, ShiftWindow shift) throws Exception {
        Timestamp start = Timestamp.valueOf(shift.start()), end = Timestamp.valueOf(shift.end());
        String booking = """
            SELECT i.InspectionId, i.InspectedAt EventTime, b.BookingId, b.BookingCode, u.FullName CustomerName,
                   COALESCE(b.VehicleModelSnapshot, m.ModelName) ModelName, COALESCE(v.LicensePlate, b.LicensePlateSnapshot) LicensePlate,
                   i.OdoReading, i.FuelPercent
            FROM InspectionReports i JOIN Bookings b ON b.BookingId = i.BookingId
            JOIN CustomerProfiles cp ON cp.CustomerId = b.CustomerId JOIN Users u ON u.UserId = cp.UserId
            LEFT JOIN Vehicles v ON v.VehicleId = i.VehicleId LEFT JOIN VehicleModels m ON m.ModelId = v.ModelId
            WHERE i.StaffId = ? AND i.InspectionType = ? AND i.InspectedAt >= ? AND i.InspectedAt < ?""";
        String paymentSql = """
            SELECT p.PayDate EventTime, b.BookingCode, p.TransactionRef, p.TransactionType, p.PaymentMethod, p.Amount
            FROM PaymentTransactions p JOIN Bookings b ON b.BookingId = p.BookingId
            WHERE p.TransactionStatus = 'Success' AND p.PayDate >= ? AND p.PayDate < ? AND p.TransactionRef NOT LIKE 'DED[_]%'
              AND ((p.TransactionType IN (""" + DEPOSIT_TYPES + """
            ) AND EXISTS (SELECT 1 FROM InspectionReports i WHERE i.BookingId = p.BookingId AND i.StaffId = ? AND i.InspectionType = 'PreHandover'))
                OR (p.TransactionType IN (""" + COMPENSATION_TYPES + """
            ) AND EXISTS (SELECT 1 FROM InspectionReports i WHERE i.BookingId = p.BookingId AND i.StaffId = ? AND i.InspectionType = 'Return')))
            ORDER BY p.PayDate""";
        String settlementSql = """
            SELECT ds.StaffSettledAt EventTime, b.BookingCode, ds.InitialDeposit,
                   ISNULL(ds.DeductedCharges, 0) + ISNULL(ds.DeductedDamage, 0) + ISNULL(ds.DeductedTrafficFine, 0) Deducted,
                   ds.RefundAmount, ds.SettlementStatus
            FROM DepositSettlements ds JOIN Bookings b ON b.BookingId = ds.BookingId
            WHERE ds.ProcessedByStaffId = ? AND ds.StaffSettledAt >= ? AND ds.StaffSettledAt < ? ORDER BY ds.StaffSettledAt""";
        String chargeSql = """
            SELECT c.CreatedAt EventTime, b.BookingCode, c.ChargeType, c.Description, c.Amount
            FROM ExtraCharges c JOIN Bookings b ON b.BookingId = c.BookingId
            WHERE c.RecordedByStaffId = ? AND c.CreatedAt >= ? AND c.CreatedAt < ? ORDER BY c.CreatedAt""";
        String lotSql = """
            SELECT d.InspectedAt EventTime, v.LicensePlate, m.ModelName, d.OdoReading, d.FuelPercent, d.IssuesNoted
            FROM DailyLotInspections d JOIN Vehicles v ON v.VehicleId = d.VehicleId LEFT JOIN VehicleModels m ON m.ModelId = v.ModelId
            WHERE d.StaffId = ? AND d.InspectedAt >= ? AND d.InspectedAt < ? ORDER BY d.InspectedAt""";
        String logSql = """
            SELECT a.CreatedAt EventTime, a.Action, a.EntityName, a.RecordId
            FROM AuditLogs a WHERE a.UserId = ? AND a.CreatedAt >= ? AND a.CreatedAt < ? ORDER BY a.CreatedAt""";
        try (Connection c = getConnection()) {
            return new Activity(
                    query(c, booking + " AND b.ActualPickupDateTime IS NOT NULL ORDER BY i.InspectedAt", List.of(staffId, "PreHandover", start, end)),
                    query(c, booking + " ORDER BY i.InspectedAt", List.of(staffId, "Return", start, end)),
                    query(c, paymentSql, List.of(start, end, staffId, staffId)),
                    query(c, settlementSql, List.of(staffId, start, end)),
                    query(c, chargeSql, List.of(staffId, start, end)),
                    optional(c, lotSql, List.of(staffId, start, end)),
                    query(c, logSql, List.of(staffId, start, end)));
        }
    }

    // ------------------------------------------------------------------ nộp / duyệt

    private static final String SELECT_REPORT = """
        SELECT r.ReportId, r.StaffId, s.FullName StaffName, s.Email StaffEmail, r.ShiftDate, r.ShiftNo, r.HandoverCount, r.ReturnCount,
               r.CollectedTotal, r.RefundTotal, r.ActivityCount, r.StaffNote, r.Status, r.SubmittedAt, mg.FullName ReviewerName,
               r.ReviewedAt, r.ManagerNote
        FROM StaffShiftReports r JOIN Users s ON s.UserId = r.StaffId LEFT JOIN Users mg ON mg.UserId = r.ReviewedByManagerId
        """;

    /** Báo cáo staff đã nộp cho ca này; null nếu chưa nộp. */
    public Submitted find(int staffId, ShiftWindow shift) throws Exception {
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(SELECT_REPORT + " WHERE r.StaffId = ? AND r.ShiftDate = ? AND r.ShiftNo = ?")) {
            p.setInt(1, staffId); p.setDate(2, java.sql.Date.valueOf(shift.date())); p.setInt(3, shift.shift()); p.setQueryTimeout(15);
            try (ResultSet r = p.executeQuery()) { return r.next() ? map(r) : null; }
        }
    }

    public Submitted findById(int reportId) throws Exception {
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(SELECT_REPORT + " WHERE r.ReportId = ?")) {
            p.setInt(1, reportId); p.setQueryTimeout(15);
            try (ResultSet r = p.executeQuery()) { return r.next() ? map(r) : null; }
        }
    }

    /**
     * Danh sách cho Manager: báo cáo chờ duyệt lên đầu, sau đó mới nộp trước.
     * @param status một trong {@link #STATUSES}, trống = tất cả
     * @param date   ngày ca, null = mọi ngày
     */
    public List<Submitted> list(String status, LocalDate date) throws Exception {
        StringBuilder sql = new StringBuilder("SELECT TOP (200) * FROM (" + SELECT_REPORT + ") x WHERE 1 = 1");
        List<Object> args = new ArrayList<>();
        if (status != null && !status.isBlank()) { sql.append(" AND x.Status = ?"); args.add(status); }
        if (date != null) { sql.append(" AND x.ShiftDate = ?"); args.add(java.sql.Date.valueOf(date)); }
        sql.append(" ORDER BY CASE WHEN x.Status = N'Submitted' THEN 0 ELSE 1 END, x.SubmittedAt DESC");
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(sql.toString())) {
            for (int i = 0; i < args.size(); i++) p.setObject(i + 1, args.get(i));
            p.setQueryTimeout(15);
            List<Submitted> list = new ArrayList<>();
            try (ResultSet r = p.executeQuery()) { while (r.next()) list.add(map(r)); }
            return list;
        }
    }

    /** Báo cáo của staff đang bị Manager yêu cầu bổ sung (staff được nộp lại bất kỳ lúc nào). */
    public List<Submitted> revisionsFor(int staffId) throws Exception {
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(
                SELECT_REPORT + " WHERE r.StaffId = ? AND r.Status = N'NeedsRevision' ORDER BY r.ShiftDate DESC, r.ShiftNo DESC")) {
            p.setInt(1, staffId); p.setQueryTimeout(15);
            List<Submitted> list = new ArrayList<>();
            try (ResultSet r = p.executeQuery()) { while (r.next()) list.add(map(r)); }
            return list;
        }
    }

    /** Số báo cáo theo từng trạng thái (cho các tab), lọc theo ngày ca nếu có. Luôn có đủ 3 trạng thái + "All". */
    public Map<String,Integer> statusCounts(LocalDate date) throws Exception {
        Map<String,Integer> counts = new LinkedHashMap<>();
        for (String s : List.of("Submitted", "NeedsRevision", "Approved")) counts.put(s, 0);
        String sql = "SELECT Status, COUNT(*) FROM StaffShiftReports" + (date == null ? "" : " WHERE ShiftDate = ?") + " GROUP BY Status";
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(sql)) {
            if (date != null) p.setDate(1, java.sql.Date.valueOf(date));
            p.setQueryTimeout(15);
            try (ResultSet r = p.executeQuery()) { while (r.next()) counts.put(r.getString(1), r.getInt(2)); }
        }
        counts.put("All", counts.values().stream().mapToInt(Integer::intValue).sum());
        return counts;
    }

    /** Báo cáo chờ duyệt nộp sớm nhất (để Manager duyệt tiếp); null nếu không còn. */
    public Integer nextPendingId() throws Exception {
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(
                "SELECT TOP (1) ReportId FROM StaffShiftReports WHERE Status = N'Submitted' ORDER BY SubmittedAt, ReportId")) {
            p.setQueryTimeout(15);
            try (ResultSet r = p.executeQuery()) { return r.next() ? r.getInt(1) : null; }
        }
    }

    /** Số báo cáo đang chờ Manager duyệt. */
    public int pendingCount() throws Exception {
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement("SELECT COUNT(*) FROM StaffShiftReports WHERE Status = N'Submitted'")) {
            p.setQueryTimeout(15);
            try (ResultSet r = p.executeQuery()) { return r.next() ? r.getInt(1) : 0; }
        }
    }

    /**
     * Staff nộp báo cáo ca (lưu số liệu tổng hợp tại thời điểm nộp + ghi chú). Báo cáo bị yêu cầu bổ sung thì nộp lại trên cùng dòng.
     * @throws IllegalStateException ca này đã nộp và đang chờ duyệt / đã duyệt
     */
    public void submit(int staffId, ShiftWindow shift, Activity a, String note, Timestamp now) throws Exception {
        String staffNote = note == null || note.isBlank() ? null : note.trim();
        if (staffNote != null && staffNote.length() > NOTE_MAX) throw new IllegalArgumentException("Ghi chú tối đa " + NOTE_MAX + " ký tự.");
        try (Connection c = getConnection()) {
            c.setTransactionIsolation(Connection.TRANSACTION_SERIALIZABLE);
            c.setAutoCommit(false);
            try {
                String status = null;
                try (PreparedStatement p = c.prepareStatement(
                        "SELECT Status FROM StaffShiftReports WITH (UPDLOCK,HOLDLOCK) WHERE StaffId = ? AND ShiftDate = ? AND ShiftNo = ?")) {
                    p.setInt(1, staffId); p.setDate(2, java.sql.Date.valueOf(shift.date())); p.setInt(3, shift.shift()); p.setQueryTimeout(15);
                    try (ResultSet r = p.executeQuery()) { if (r.next()) status = r.getString(1); }
                }
                if (status != null && !"NeedsRevision".equals(status))
                    throw new IllegalStateException("Báo cáo ca này đã được nộp" + ("Approved".equals(status) ? " và đã được duyệt." : ", đang chờ Manager duyệt."));
                String sql = status == null
                        ? "INSERT INTO StaffShiftReports (HandoverCount, ReturnCount, CollectedTotal, RefundTotal, ActivityCount, StaffNote, Status, SubmittedAt, StaffId, ShiftDate, ShiftNo) "
                          + "VALUES (?, ?, ?, ?, ?, ?, N'Submitted', ?, ?, ?, ?)"
                        : "UPDATE StaffShiftReports SET HandoverCount = ?, ReturnCount = ?, CollectedTotal = ?, RefundTotal = ?, ActivityCount = ?, StaffNote = ?, "
                          + "Status = N'Submitted', SubmittedAt = ?, ReviewedAt = NULL, ReviewedByManagerId = NULL "
                          + "WHERE StaffId = ? AND ShiftDate = ? AND ShiftNo = ? AND Status = N'NeedsRevision'";
                try (PreparedStatement p = c.prepareStatement(sql)) {
                    p.setInt(1, a.handoverCount()); p.setInt(2, a.returnCount()); p.setBigDecimal(3, a.collectedTotal());
                    p.setBigDecimal(4, a.refundTotal()); p.setInt(5, a.total()); p.setString(6, staffNote); p.setTimestamp(7, now);
                    p.setInt(8, staffId); p.setDate(9, java.sql.Date.valueOf(shift.date())); p.setInt(10, shift.shift()); p.setQueryTimeout(15);
                    if (p.executeUpdate() != 1) throw new SQLException("Shift report save failed");
                }
                c.commit();
            } catch (Exception e) {
                c.rollback();
                throw e;
            }
        }
    }

    /**
     * Manager duyệt hoặc yêu cầu bổ sung một báo cáo đang chờ duyệt.
     * @param decision "Approved" hoặc "NeedsRevision" (bắt buộc ghi chú lý do)
     * @throws IllegalStateException báo cáo không còn ở trạng thái chờ duyệt
     */
    public void review(int reportId, int managerId, String decision, String note, Timestamp now) throws Exception {
        if (!"Approved".equals(decision) && !"NeedsRevision".equals(decision)) throw new IllegalArgumentException("Quyết định không hợp lệ.");
        String managerNote = note == null || note.isBlank() ? null : note.trim();
        if ("NeedsRevision".equals(decision) && managerNote == null) throw new IllegalArgumentException("Nhập nội dung cần staff bổ sung.");
        if (managerNote != null && managerNote.length() > NOTE_MAX) throw new IllegalArgumentException("Ghi chú tối đa " + NOTE_MAX + " ký tự.");
        try (Connection c = getConnection(); PreparedStatement p = c.prepareStatement(
                "UPDATE StaffShiftReports SET Status = ?, ReviewedByManagerId = ?, ReviewedAt = ?, ManagerNote = ? WHERE ReportId = ? AND Status = N'Submitted'")) {
            p.setString(1, decision); p.setInt(2, managerId); p.setTimestamp(3, now); p.setString(4, managerNote); p.setInt(5, reportId);
            p.setQueryTimeout(15);
            if (p.executeUpdate() != 1) throw new IllegalStateException("Báo cáo không còn ở trạng thái chờ duyệt (có thể đã được xử lý).");
        }
    }

    // ------------------------------------------------------------------ tiện ích

    private static Submitted map(ResultSet r) throws SQLException {
        return new Submitted(r.getInt("ReportId"), r.getInt("StaffId"), r.getString("StaffName"), r.getString("StaffEmail"),
                r.getDate("ShiftDate").toLocalDate(), r.getInt("ShiftNo"), r.getInt("HandoverCount"), r.getInt("ReturnCount"),
                r.getBigDecimal("CollectedTotal"), r.getBigDecimal("RefundTotal"), r.getInt("ActivityCount"), r.getString("StaffNote"),
                r.getString("Status"), r.getTimestamp("SubmittedAt"), r.getString("ReviewerName"), r.getTimestamp("ReviewedAt"), r.getString("ManagerNote"));
    }

    /** Bảng tùy chọn (vd DailyLotInspections chưa có trên DB cũ): thiếu bảng thì coi như không có dữ liệu. */
    private static List<Map<String,Object>> optional(Connection c, String sql, List<Object> args) throws SQLException {
        try { return query(c, sql, args); }
        catch (SQLException e) { if (e.getErrorCode() == 208) return List.of(); throw e; }
    }

    private static List<Map<String,Object>> query(Connection c, String sql, List<Object> args) throws SQLException {
        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setQueryTimeout(15);
            for (int i = 0; i < args.size(); i++) p.setObject(i + 1, args.get(i));
            List<Map<String,Object>> rows = new ArrayList<>();
            try (ResultSet r = p.executeQuery()) {
                ResultSetMetaData md = r.getMetaData();
                while (r.next()) {
                    Map<String,Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= md.getColumnCount(); i++) row.put(md.getColumnLabel(i), r.getObject(i));
                    rows.add(row);
                }
            }
            return rows;
        }
    }
}
