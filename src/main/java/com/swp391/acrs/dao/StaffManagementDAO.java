package com.swp391.acrs.dao;

import com.swp391.acrs.model.User;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * UC58 - Manager quản lý tài khoản Staff, phân ca làm việc (Ca sáng / Ca tối) và bãi xe (BR-67).
 * Mọi câu lệnh cập nhật đều giới hạn RoleId = 3 để Manager không thể tác động tới tài khoản khác.
 */
public class StaffManagementDAO extends DBContext {

    private static final int ROLE_STAFF = 3;
    private static final String USER_COLUMNS = "UserId, RoleId, FullName, Email, PhoneNumber, GoogleId, IsEmailVerified, "
            + "AccountStatus, LockoutUntil, CreatedAt, WorkShift";

    private static String likePattern(String keyword) {
        String escaped = keyword.replace("!", "!!").replace("%", "!%").replace("_", "!_").replace("[", "![");
        return "%" + escaped + "%";
    }

    /** Danh sách Staff, lọc theo từ khóa (tên/email/SĐT) và trạng thái. */
    public List<User> listStaff(String keyword, String status) throws Exception {
        StringBuilder sql = new StringBuilder("SELECT " + USER_COLUMNS + " FROM Users WHERE RoleId = ?");
        List<Object> args = new ArrayList<>();
        args.add(ROLE_STAFF);
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (FullName LIKE ? ESCAPE '!' OR Email LIKE ? ESCAPE '!' OR PhoneNumber LIKE ? ESCAPE '!')");
            String p = likePattern(keyword.trim());
            args.add(p);
            args.add(p);
            args.add(p);
        }
        if (status != null && !status.isBlank()) {
            sql.append(" AND AccountStatus = ?");
            args.add(status);
        }
        sql.append(" ORDER BY FullName, UserId");
        List<User> rows = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < args.size(); i++) ps.setObject(i + 1, args.get(i));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) rows.add(mapUser(rs));
            }
        }
        return rows;
    }

    /** Trạm được phân công của từng Staff (UserId -> danh sách trạm). Staff không có trong map = tất cả bãi. */
    public Map<Integer, List<String>> stationsByStaff() throws Exception {
        Map<Integer, List<String>> result = new LinkedHashMap<>();
        String sql = "SELECT StaffUserId, StationName FROM StaffStationAssignments ORDER BY StaffUserId, StationName";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                result.computeIfAbsent(rs.getInt("StaffUserId"), k -> new ArrayList<>()).add(rs.getString("StationName"));
            }
        }
        return result;
    }

    /** Trạm được phân công của một Staff; dùng khi đăng nhập để giới hạn phạm vi làm việc. */
    public List<String> stationsOf(int staffId) throws Exception {
        List<String> result = new ArrayList<>();
        String sql = "SELECT StationName FROM StaffStationAssignments WHERE StaffUserId = ? ORDER BY StationName";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, staffId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) result.add(rs.getString(1));
            }
        }
        return result;
    }

    /** Danh sách trạm/bãi xe đang có xe hoạt động (lấy từ Vehicles.ParkingLocation). */
    public List<String> listStations() throws Exception {
        List<String> result = new ArrayList<>();
        String sql = "SELECT DISTINCT ParkingLocation FROM Vehicles "
                + "WHERE VehicleStatus <> 'Deleted' AND LEN(ParkingLocation) > 0 ORDER BY ParkingLocation";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) result.add(rs.getString(1));
        }
        return result;
    }

    public Map<String, Integer> countByStatus() throws Exception {
        Map<String, Integer> result = new LinkedHashMap<>();
        String sql = "SELECT AccountStatus, COUNT(*) FROM Users WHERE RoleId = ? GROUP BY AccountStatus";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ROLE_STAFF);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) result.put(rs.getString(1), rs.getInt(2));
            }
        }
        return result;
    }

    /** Tìm tài khoản Staff theo Id; trả về null nếu không tồn tại hoặc không phải Staff. */
    public User findStaff(int staffId) throws Exception {
        String sql = "SELECT " + USER_COLUMNS + " FROM Users WHERE UserId = ? AND RoleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, staffId);
            ps.setInt(2, ROLE_STAFF);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapUser(rs) : null;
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

    /** Tạo tài khoản Staff kèm ca làm việc và danh sách trạm trong cùng một transaction. Trả về UserId mới. */
    public int createStaff(String fullName, String email, String phone, String passwordHash,
                           String workShift, List<String> stations, int managerId) throws Exception {
        String insertUser = "INSERT INTO Users (RoleId, FullName, Email, PhoneNumber, PasswordHash, IsEmailVerified, AccountStatus, WorkShift) "
                + "VALUES (?, ?, ?, ?, ?, 1, 'Active', ?)";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                int staffId;
                try (PreparedStatement ps = conn.prepareStatement(insertUser, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, ROLE_STAFF);
                    ps.setString(2, fullName);
                    ps.setString(3, email);
                    ps.setString(4, phone);
                    ps.setString(5, passwordHash);
                    ps.setString(6, (workShift == null || workShift.isBlank()) ? "Ca sáng" : workShift.trim());
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) throw new IllegalStateException("Không lấy được mã tài khoản mới.");
                        staffId = keys.getInt(1);
                    }
                }
                insertStations(conn, staffId, stations, managerId);
                conn.commit();
                return staffId;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public int createStaff(String fullName, String email, String phone, String passwordHash,
                           List<String> stations, int managerId) throws Exception {
        return createStaff(fullName, email, phone, passwordHash, "Ca sáng", stations, managerId);
    }

    /** Đổi ca làm việc cho nhân viên Staff (Ca sáng / Ca tối). */
    public boolean updateWorkShift(int staffId, String workShift) throws Exception {
        String sql = "UPDATE Users SET WorkShift = ? WHERE UserId = ? AND RoleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, (workShift == null || workShift.isBlank()) ? "Ca sáng" : workShift.trim());
            ps.setInt(2, staffId);
            ps.setInt(3, ROLE_STAFF);
            return ps.executeUpdate() > 0;
        }
    }

    /** Thay toàn bộ phân công trạm của Staff (xóa cũ, thêm mới) trong một transaction. */
    public boolean replaceStations(int staffId, List<String> stations, int managerId) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement check = conn.prepareStatement(
                        "SELECT 1 FROM Users WITH (UPDLOCK) WHERE UserId = ? AND RoleId = ?")) {
                    check.setInt(1, staffId);
                    check.setInt(2, ROLE_STAFF);
                    try (ResultSet rs = check.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                    }
                }
                try (PreparedStatement del = conn.prepareStatement("DELETE FROM StaffStationAssignments WHERE StaffUserId = ?")) {
                    del.setInt(1, staffId);
                    del.executeUpdate();
                }
                insertStations(conn, staffId, stations, managerId);
                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public boolean updateStatus(int staffId, String status) throws Exception {
        String sql = "UPDATE Users SET AccountStatus = ?, "
                + "LockoutUntil = CASE WHEN ? = 'Active' THEN NULL ELSE LockoutUntil END "
                + "WHERE UserId = ? AND RoleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, status);
            ps.setInt(3, staffId);
            ps.setInt(4, ROLE_STAFF);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean resetPassword(int staffId, String passwordHash) throws Exception {
        String sql = "UPDATE Users SET PasswordHash = ?, LockoutUntil = NULL WHERE UserId = ? AND RoleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, passwordHash);
            ps.setInt(2, staffId);
            ps.setInt(3, ROLE_STAFF);
            return ps.executeUpdate() > 0;
        }
    }

    private static void insertStations(Connection conn, int staffId, List<String> stations, int managerId) throws Exception {
        if (stations == null || stations.isEmpty()) return;
        String sql = "INSERT INTO StaffStationAssignments (StaffUserId, StationName, AssignedByManagerId) VALUES (?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (String station : stations) {
                ps.setInt(1, staffId);
                ps.setString(2, station);
                ps.setInt(3, managerId);
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    private static User mapUser(ResultSet rs) throws Exception {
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
            u.setWorkShift("Ca sáng");
        }
        return u;
    }
}
