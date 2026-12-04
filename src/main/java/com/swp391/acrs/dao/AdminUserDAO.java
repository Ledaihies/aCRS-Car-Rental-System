package com.swp391.acrs.dao;

import com.swp391.acrs.model.User;
import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * UC58/UC59 - Truy cập dữ liệu cho màn hình Quản lý nhân sự nội bộ (Manager & Staff)
 * và màn hình Quản lý tài khoản khách hàng (Customer).
 * Mọi truy vấn đều dùng PreparedStatement với tham số bind.
 */
public class AdminUserDAO extends DBContext {

    public static final int PAGE_SIZE = 100;

    public record Page(List<User> rows, int total) {
    }

    /**
     * DTO tổng hợp thông tin 360 độ của Khách hàng (RoleId = 4) cho Admin.
     * Có đầy đủ getter chuẩn JavaBean để JSTL EL truy cập trực tiếp.
     */
    public static class CustomerSummary {
        private int userId;
        private String fullName;
        private String email;
        private String phoneNumber;
        private String googleId;
        private boolean emailVerified;
        private String accountStatus;
        private Timestamp createdAt;
        private Integer customerId;
        private String citizenId;
        private String address;
        private String dateOfBirth;
        private String driverLicenseNumber;
        private String citizenIdImageUrl;
        private String licenseImageUrl;
        private int totalBookings;
        private int completedBookings;
        private int activeBookings;
        private int cancelledBookings;
        private BigDecimal totalSpent = BigDecimal.ZERO;
        private int incidentCount;

        public int getUserId() { return userId; }
        public void setUserId(int userId) { this.userId = userId; }

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName; }

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }

        public String getPhoneNumber() { return phoneNumber; }
        public void setPhoneNumber(String phoneNumber) { this.phoneNumber = phoneNumber; }

        public String getGoogleId() { return googleId; }
        public void setGoogleId(String googleId) { this.googleId = googleId; }

        public boolean isEmailVerified() { return emailVerified; }
        public void setEmailVerified(boolean emailVerified) { this.emailVerified = emailVerified; }

        public String getAccountStatus() { return accountStatus; }
        public void setAccountStatus(String accountStatus) { this.accountStatus = accountStatus; }

        public Timestamp getCreatedAt() { return createdAt; }
        public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

        public Integer getCustomerId() { return customerId; }
        public void setCustomerId(Integer customerId) { this.customerId = customerId; }

        public String getCitizenId() { return citizenId; }
        public void setCitizenId(String citizenId) { this.citizenId = citizenId; }

        public String getAddress() { return address; }
        public void setAddress(String address) { this.address = address; }

        public String getDateOfBirth() { return dateOfBirth; }
        public void setDateOfBirth(String dateOfBirth) { this.dateOfBirth = dateOfBirth; }

        public String getDriverLicenseNumber() { return driverLicenseNumber; }
        public void setDriverLicenseNumber(String driverLicenseNumber) { this.driverLicenseNumber = driverLicenseNumber; }

        public String getCitizenIdImageUrl() { return citizenIdImageUrl; }
        public void setCitizenIdImageUrl(String citizenIdImageUrl) { this.citizenIdImageUrl = citizenIdImageUrl; }

        public String getLicenseImageUrl() { return licenseImageUrl; }
        public void setLicenseImageUrl(String licenseImageUrl) { this.licenseImageUrl = licenseImageUrl; }

        public int getTotalBookings() { return totalBookings; }
        public void setTotalBookings(int totalBookings) { this.totalBookings = totalBookings; }

        public int getCompletedBookings() { return completedBookings; }
        public void setCompletedBookings(int completedBookings) { this.completedBookings = completedBookings; }

        public int getActiveBookings() { return activeBookings; }
        public void setActiveBookings(int activeBookings) { this.activeBookings = activeBookings; }

        public int getCancelledBookings() { return cancelledBookings; }
        public void setCancelledBookings(int cancelledBookings) { this.cancelledBookings = cancelledBookings; }

        public BigDecimal getTotalSpent() { return totalSpent; }
        public void setTotalSpent(BigDecimal totalSpent) { this.totalSpent = totalSpent != null ? totalSpent : BigDecimal.ZERO; }

        public int getIncidentCount() { return incidentCount; }
        public void setIncidentCount(int incidentCount) { this.incidentCount = incidentCount; }

        public boolean isKycVerified() {
            return citizenId != null && !citizenId.isBlank() && !"CHUA_CAP_NHAT".equalsIgnoreCase(citizenId.trim());
        }
    }

    private static String likePattern(String keyword) {
        String escaped = keyword.replace("!", "!!").replace("%", "!%").replace("_", "!_").replace("[", "![");
        return "%" + escaped + "%";
    }

    /** Tìm kiếm nhân sự nội bộ (Manager & Staff) theo từ khóa, vai trò và trạng thái, hiển thị một bảng duy nhất. */
    public Page search(String keyword, Integer roleId, String status, int page) throws Exception {
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        List<Object> args = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            where.append(" AND (FullName LIKE ? ESCAPE '!' OR Email LIKE ? ESCAPE '!' OR PhoneNumber LIKE ? ESCAPE '!')");
            String p = likePattern(keyword.trim());
            args.add(p);
            args.add(p);
            args.add(p);
        }
        if (roleId != null && (roleId == 2 || roleId == 3)) {
            where.append(" AND RoleId = ?");
            args.add(roleId);
        } else {
            where.append(" AND RoleId IN (2, 3)");
        }
        if (status != null && !status.isBlank()) {
            where.append(" AND AccountStatus = ?");
            args.add(status);
        }

        int safePage = Math.max(1, page);
        try (Connection conn = getConnection()) {
            int total;
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM Users" + where)) {
                bind(ps, args);
                try (ResultSet rs = ps.executeQuery()) {
                    total = rs.next() ? rs.getInt(1) : 0;
                }
            }
            List<User> rows = new ArrayList<>();
            String sql = "SELECT UserId, RoleId, FullName, Email, PhoneNumber, GoogleId, IsEmailVerified, "
                    + "AccountStatus, LockoutUntil, CreatedAt, WorkShift FROM Users" + where
                    + " ORDER BY RoleId ASC, CreatedAt DESC, UserId DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                List<Object> pageArgs = new ArrayList<>(args);
                pageArgs.add((safePage - 1) * PAGE_SIZE);
                pageArgs.add(PAGE_SIZE);
                bind(ps, pageArgs);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        rows.add(map(rs));
                    }
                }
            }
            return new Page(rows, total);
        }
    }

    /** Thống kê số lượng nhân sự theo vai trò (Manager & Staff). */
    public Map<Integer, Integer> countByRole() throws Exception {
        Map<Integer, Integer> result = new LinkedHashMap<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT RoleId, COUNT(*) AS Total FROM Users WHERE RoleId IN (2, 3) GROUP BY RoleId");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                result.put(rs.getInt("RoleId"), rs.getInt("Total"));
            }
        }
        return result;
    }

    /** Thống kê số lượng nhân sự theo ca làm việc (Manager & Staff). */
    public Map<String, Integer> countByShift() throws Exception {
        Map<String, Integer> result = new LinkedHashMap<>();
        String sql = "SELECT CASE WHEN WorkShift IS NULL OR LTRIM(RTRIM(WorkShift)) = '' THEN N'Ca sáng' ELSE WorkShift END AS Shift, "
                + "COUNT(*) AS Total FROM Users WHERE RoleId IN (2, 3) "
                + "GROUP BY CASE WHEN WorkShift IS NULL OR LTRIM(RTRIM(WorkShift)) = '' THEN N'Ca sáng' ELSE WorkShift END";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                result.put(rs.getString("Shift"), rs.getInt("Total"));
            }
        }
        return result;
    }

    // =========================================================================
    // QUẢN LÝ TÀI KHOẢN KHÁCH HÀNG (ROLE_ID = 4)
    // =========================================================================

    private Set<String> getCustomerProfileColumns(Connection conn) {
        Set<String> cols = new HashSet<>();
        try (PreparedStatement ps = conn.prepareStatement("SELECT TOP 0 * FROM CustomerProfiles");
             ResultSet rs = ps.executeQuery()) {
            ResultSetMetaData md = rs.getMetaData();
            for (int i = 1; i <= md.getColumnCount(); i++) {
                cols.add(md.getColumnName(i).toLowerCase());
            }
        } catch (Exception ignored) {
        }
        return cols;
    }

    /**
     * Tìm kiếm & tổng hợp thông tin 360 độ của Khách hàng (RoleId = 4).
     */
    public List<CustomerSummary> searchCustomers(String keyword, String status, String kycFilter) throws Exception {
        try (Connection conn = getConnection()) {
            Set<String> cpCols = getCustomerProfileColumns(conn);
            String addressCol = cpCols.contains("address") ? "cp.Address" : "CAST(NULL AS NVARCHAR(255))";
            String dobCol = cpCols.contains("dateofbirth") ? "cp.DateOfBirth" : "CAST(NULL AS VARCHAR(50))";
            String dlNumCol = cpCols.contains("driverlicensenumber") ? "cp.DriverLicenseNumber" : "CAST(NULL AS VARCHAR(50))";

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT u.UserId, u.FullName, u.Email, u.PhoneNumber, u.GoogleId, u.IsEmailVerified, ")
               .append("u.AccountStatus, u.CreatedAt, ")
               .append("cp.CustomerId, cp.CitizenId, ")
               .append(addressCol).append(" AS ProfileAddress, ")
               .append(dobCol).append(" AS ProfileDob, ")
               .append(dlNumCol).append(" AS ProfileDlNum, ")
               .append("ISNULL(bk.TotalBookings, 0) AS TotalBookings, ")
               .append("ISNULL(bk.CompletedBookings, 0) AS CompletedBookings, ")
               .append("ISNULL(bk.ActiveBookings, 0) AS ActiveBookings, ")
               .append("ISNULL(bk.CancelledBookings, 0) AS CancelledBookings, ")
               .append("ISNULL(bk.TotalSpent, 0) AS TotalSpent, ")
               .append("ISNULL(inc.IncidentCount, 0) AS IncidentCount, ")
               .append("ev.CitizenIdImageUrl, ev.LicenseImageUrl ")
               .append("FROM Users u ")
               .append("LEFT JOIN CustomerProfiles cp ON cp.UserId = u.UserId ")
               .append("OUTER APPLY ( ")
               .append("    SELECT COUNT(*) AS TotalBookings, ")
               .append("           SUM(CASE WHEN b.BookingStatus = 'Completed' THEN 1 ELSE 0 END) AS CompletedBookings, ")
               .append("           SUM(CASE WHEN b.BookingStatus = 'Active' THEN 1 ELSE 0 END) AS ActiveBookings, ")
               .append("           SUM(CASE WHEN b.BookingStatus = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledBookings, ")
               .append("           SUM(CASE WHEN b.BookingStatus IN ('Completed', 'Active', 'Confirmed') THEN b.RentalAmount ELSE 0 END) AS TotalSpent ")
               .append("    FROM Bookings b WHERE b.CustomerId = cp.CustomerId ")
               .append(") bk ")
               .append("OUTER APPLY ( ")
               .append("    SELECT COUNT(*) AS IncidentCount ")
               .append("    FROM IncidentDamageCases idc ")
               .append("    INNER JOIN Bookings b2 ON b2.BookingId = idc.BookingId ")
               .append("    WHERE b2.CustomerId = cp.CustomerId ")
               .append(") inc ")
               .append("OUTER APPLY ( ")
               .append("    SELECT TOP 1 rce.CitizenIdImageUrl, rce.LicenseImageUrl ")
               .append("    FROM RentalContractEvidences rce ")
               .append("    INNER JOIN Bookings b3 ON b3.BookingId = rce.BookingId ")
               .append("    WHERE b3.CustomerId = cp.CustomerId ")
               .append("    ORDER BY rce.UploadedAt DESC ")
               .append(") ev ")
               .append("WHERE u.RoleId = 4 ");

            List<Object> args = new ArrayList<>();
            if (keyword != null && !keyword.isBlank()) {
                sql.append("AND (u.FullName LIKE ? ESCAPE '!' OR u.Email LIKE ? ESCAPE '!' ")
                   .append("OR u.PhoneNumber LIKE ? ESCAPE '!' OR cp.CitizenId LIKE ? ESCAPE '!') ");
                String p = likePattern(keyword.trim());
                args.add(p);
                args.add(p);
                args.add(p);
                args.add(p);
            }
            if (status != null && !status.isBlank()) {
                sql.append("AND u.AccountStatus = ? ");
                args.add(status.trim());
            }
            if ("verified".equalsIgnoreCase(kycFilter)) {
                sql.append("AND cp.CitizenId IS NOT NULL AND LTRIM(RTRIM(cp.CitizenId)) <> '' AND cp.CitizenId <> 'CHUA_CAP_NHAT' ");
            } else if ("unverified".equalsIgnoreCase(kycFilter)) {
                sql.append("AND (cp.CitizenId IS NULL OR LTRIM(RTRIM(cp.CitizenId)) = '' OR cp.CitizenId = 'CHUA_CAP_NHAT') ");
            }

            sql.append("ORDER BY u.CreatedAt DESC, u.UserId DESC");

            List<CustomerSummary> list = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
                bind(ps, args);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        CustomerSummary cs = new CustomerSummary();
                        cs.setUserId(rs.getInt("UserId"));
                        cs.setFullName(rs.getString("FullName"));
                        cs.setEmail(rs.getString("Email"));
                        cs.setPhoneNumber(rs.getString("PhoneNumber"));
                        cs.setGoogleId(rs.getString("GoogleId"));
                        cs.setEmailVerified(rs.getBoolean("IsEmailVerified"));
                        cs.setAccountStatus(rs.getString("AccountStatus"));
                        cs.setCreatedAt(rs.getTimestamp("CreatedAt"));

                        int cid = rs.getInt("CustomerId");
                        cs.setCustomerId(rs.wasNull() ? null : cid);
                        cs.setCitizenId(rs.getString("CitizenId"));
                        cs.setAddress(rs.getString("ProfileAddress"));
                        cs.setDateOfBirth(rs.getString("ProfileDob"));
                        cs.setDriverLicenseNumber(rs.getString("ProfileDlNum"));

                        cs.setTotalBookings(rs.getInt("TotalBookings"));
                        cs.setCompletedBookings(rs.getInt("CompletedBookings"));
                        cs.setActiveBookings(rs.getInt("ActiveBookings"));
                        cs.setCancelledBookings(rs.getInt("CancelledBookings"));
                        cs.setTotalSpent(rs.getBigDecimal("TotalSpent"));
                        cs.setIncidentCount(rs.getInt("IncidentCount"));
                        cs.setCitizenIdImageUrl(rs.getString("CitizenIdImageUrl"));
                        cs.setLicenseImageUrl(rs.getString("LicenseImageUrl"));
                        list.add(cs);
                    }
                }
            }
            return list;
        }
    }

    /**
     * Thống kê nhanh 4 chỉ số KPI khách hàng trên toàn hệ thống.
     */
    public Map<String, Integer> getCustomerKpiCounts() throws Exception {
        Map<String, Integer> kpi = new LinkedHashMap<>();
        kpi.put("total", 0);
        kpi.put("active", 0);
        kpi.put("kycVerified", 0);
        kpi.put("locked", 0);

        String sql = "SELECT COUNT(*) AS Total, "
                + "SUM(CASE WHEN u.AccountStatus = 'Active' THEN 1 ELSE 0 END) AS ActiveCount, "
                + "SUM(CASE WHEN u.AccountStatus = 'Locked' THEN 1 ELSE 0 END) AS LockedCount, "
                + "SUM(CASE WHEN cp.CitizenId IS NOT NULL AND LTRIM(RTRIM(cp.CitizenId)) <> '' AND cp.CitizenId <> 'CHUA_CAP_NHAT' THEN 1 ELSE 0 END) AS KycCount "
                + "FROM Users u LEFT JOIN CustomerProfiles cp ON cp.UserId = u.UserId "
                + "WHERE u.RoleId = 4";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                kpi.put("total", rs.getInt("Total"));
                kpi.put("active", rs.getInt("ActiveCount"));
                kpi.put("kycVerified", rs.getInt("KycCount"));
                kpi.put("locked", rs.getInt("LockedCount"));
            }
        }
        return kpi;
    }

    /**
     * Kiểm tra xem khách hàng có đang trong chuyến thuê xe (Active) hay không.
     */
    public boolean hasActiveRental(int userId) throws Exception {
        String sql = "SELECT 1 FROM Bookings b "
                + "INNER JOIN CustomerProfiles cp ON cp.CustomerId = b.CustomerId "
                + "WHERE cp.UserId = ? AND b.BookingStatus = 'Active'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public User findById(int userId) throws Exception {
        String sql = "SELECT UserId, RoleId, FullName, Email, PhoneNumber, GoogleId, IsEmailVerified, "
                + "AccountStatus, LockoutUntil, CreatedAt, WorkShift FROM Users WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    /** Số Admin đang Active, không tính tài khoản excludeUserId. */
    public int countOtherActiveAdmins(int excludeUserId) throws Exception {
        String sql = "SELECT COUNT(*) FROM Users WHERE RoleId = 1 AND AccountStatus = 'Active' AND UserId <> ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, excludeUserId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public boolean emailExists(String email) throws Exception {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT 1 FROM Users WHERE Email = ?")) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Tạo tài khoản nội bộ mặc định (mật khẩu đã được hash BCrypt ở tầng trên). */
    public boolean createUser(int roleId, String fullName, String email, String phone, String passwordHash) throws Exception {
        return createUser(roleId, fullName, email, phone, passwordHash, (roleId == 2 || roleId == 3) ? "Ca sáng" : null);
    }

    /** Tạo tài khoản nội bộ kèm ca làm việc (cho Manager và Staff). */
    public boolean createUser(int roleId, String fullName, String email, String phone, String passwordHash, String workShift) throws Exception {
        String sql = "INSERT INTO Users (RoleId, FullName, Email, PhoneNumber, PasswordHash, IsEmailVerified, AccountStatus, WorkShift) "
                + "VALUES (?, ?, ?, ?, ?, 1, 'Active', ?)";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                int newUserId = 0;
                try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, roleId);
                    ps.setString(2, fullName);
                    ps.setString(3, email);
                    ps.setString(4, phone);
                    ps.setString(5, passwordHash);
                    ps.setString(6, (workShift == null || workShift.isBlank()) ? ((roleId == 2 || roleId == 3) ? "Ca sáng" : null) : workShift.trim());
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            newUserId = keys.getInt(1);
                        }
                    }
                }
                // Nếu là Staff, phân công trạm mặc định là 'Bãi xe trung tâm'
                if (roleId == 3 && newUserId > 0) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO StaffStationAssignments (StaffUserId, StationName, AssignedByManagerId) VALUES (?, ?, NULL)")) {
                        ps.setInt(1, newUserId);
                        ps.setString(2, "Bãi xe trung tâm");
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

    /** Cập nhật ca làm việc cho Manager hoặc Staff. */
    public boolean updateWorkShift(int userId, String workShift) throws Exception {
        String sql = "UPDATE Users SET WorkShift = ? WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, (workShift == null || workShift.isBlank()) ? "Ca sáng" : workShift.trim());
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateRole(int userId, int roleId) throws Exception {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE Users SET RoleId = ? WHERE UserId = ?")) {
            ps.setInt(1, roleId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Đổi trạng thái tài khoản; khi kích hoạt lại thì xóa thời hạn khóa tạm (LockoutUntil). */
    public boolean updateStatus(int userId, String status) throws Exception {
        String sql = "UPDATE Users SET AccountStatus = ?, "
                + "LockoutUntil = CASE WHEN ? = 'Active' THEN NULL ELSE LockoutUntil END WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, status);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        }
    }

    private static void bind(PreparedStatement ps, List<Object> args) throws Exception {
        for (int i = 0; i < args.size(); i++) {
            ps.setObject(i + 1, args.get(i));
        }
    }

    private static User map(ResultSet rs) throws Exception {
        User u = new User();
        u.setUserId(rs.getInt("UserId"));
        u.setRoleId(rs.getInt("RoleId"));
        u.setFullName(rs.getString("FullName"));
        u.setEmail(rs.getString("Email"));
        u.setPhoneNumber(rs.getString("PhoneNumber"));
        u.setGoogleId(rs.getString("GoogleId"));
        u.setEmailVerified(rs.getBoolean("IsEmailVerified"));
        u.setAccountStatus(rs.getString("AccountStatus"));
        u.setLockoutUntil(rs.getTimestamp("LockoutUntil"));
        u.setCreatedAt(rs.getTimestamp("CreatedAt"));
        try {
            u.setWorkShift(rs.getString("WorkShift"));
        } catch (Exception ignored) {
        }
        return u;
    }
}
