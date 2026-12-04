package com.swp391.acrs.dao;

import com.swp391.acrs.model.User;
import com.swp391.acrs.util.DBContext;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class UserDAO extends DBContext {

    // =========================================================================
    // Hàm dùng chung để map ResultSet -> User object
    // =========================================================================
    private User mapUser(ResultSet rs) throws Exception {
        User user = new User();
        user.setUserId(rs.getInt("UserId"));
        user.setRoleId(rs.getInt("RoleId"));
        user.setFullName(rs.getString("FullName"));
        user.setEmail(rs.getString("Email"));
        user.setPhoneNumber(rs.getString("PhoneNumber"));
        user.setPasswordHash(rs.getString("PasswordHash"));
        user.setGoogleId(rs.getString("GoogleId"));
        user.setEmailVerified(rs.getBoolean("IsEmailVerified"));
        user.setAccountStatus(rs.getString("AccountStatus"));
        user.setLockoutUntil(rs.getTimestamp("LockoutUntil"));
        user.setCreatedAt(rs.getTimestamp("CreatedAt"));
        try {
            user.setWorkShift(rs.getString("WorkShift"));
        } catch (Exception ignored) {
            user.setWorkShift("Ca sáng");
        }
        return user;
    }

    // =========================================================================
    // UC06 - Đăng nhập (Login)
    //
    // Logic theo Use Case Specification:
    //   1. Tìm user theo email
    //   2. Kiểm tra tài khoản có bị khóa không (E2 - Locked account)
    //   3. Kiểm tra mật khẩu bằng BCrypt (E1 - Incorrect information)
    //
    // Trả về: User object nếu thành công, null nếu thất bại
    // Ném LoginException với message tùy trường hợp để LoginServlet hiển thị lỗi đúng
    // =========================================================================
    public User login(String email, String rawPassword) throws LoginException {
        String sql = "SELECT * FROM Users WHERE Email = ?";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    // Không tìm thấy email -> E1: sai thông tin
                    throw new LoginException("Tài khoản hoặc mật khẩu không đúng.");
                }

                User user = mapUser(rs);

                // E2: Kiểm tra tài khoản bị khóa
                if ("Locked".equals(user.getAccountStatus())) {
                    throw new LoginException("Tài khoản của bạn đã bị khóa. Vui lòng liên hệ hỗ trợ.");
                }

                // Kiểm tra tài khoản ngưng hoạt động
                if ("Inactive".equals(user.getAccountStatus())) {
                    throw new LoginException("Tài khoản của bạn không còn hoạt động.");
                }

                // E1: Kiểm tra mật khẩu bằng BCrypt
                try {
                    if (!BCrypt.checkpw(rawPassword, user.getPasswordHash())) {
                        throw new LoginException("Tài khoản hoặc mật khẩu không đúng.");
                    }
                } catch (IllegalArgumentException ex) {
                    // Mật khẩu trong DB không phải dạng hash BCrypt (do dữ liệu cũ bị lỗi)
                    throw new LoginException("Tài khoản bị lỗi dữ liệu mật khẩu. Vui lòng đăng ký lại.");
                }

                return user;
            }
        } catch (LoginException e) {
            // Re-throw LoginException để LoginServlet xử lý
            throw e;
        } catch (Exception e) {
            e.printStackTrace();
            throw new LoginException("Lỗi hệ thống. Vui lòng thử lại sau.");
        }
    }

    // =========================================================================
    // Lấy User theo ID (dùng cho session validation)
    // =========================================================================
    public User getUserById(int userId) {
        String sql = "SELECT * FROM Users WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // =========================================================================
    // Lấy danh sách toàn bộ người dùng (dùng cho Admin)
    // =========================================================================
    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM Users ORDER BY CreatedAt DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapUser(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Lỗi khi lấy danh sách User: " + e.getMessage());
        }
        return list;
    }

    // =========================================================================
    // Exception class riêng cho Login để phân biệt lỗi nghiệp vụ vs lỗi hệ thống
    // =========================================================================
    public static class LoginException extends RuntimeException {
        public LoginException(String message) {
            super(message);
        }
    }

    // =========================================================================
    // Cập nhật thông tin cơ bản (tên + số điện thoại) - từ LongPT
    // =========================================================================
    public boolean updateUserBasicInfo(int userId, String fullName, String phone) {
        String sql = "UPDATE Users SET FullName = ?, PhoneNumber = ? WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fullName);
            ps.setString(2, phone);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Cập nhật mật khẩu (đã hash)
    // =========================================================================
    public boolean updatePassword(int userId, String newPasswordHash) {
        String sql = "UPDATE Users SET PasswordHash = ? WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newPasswordHash);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Kiểm tra xem Email đã tồn tại chưa - từ LongPT
    // =========================================================================
    public boolean checkEmailExist(String email) {
        String sql = "SELECT 1 FROM Users WHERE Email = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // Đăng ký Customer mới (Mặc định RoleId = 4 - Customer, AccountStatus = 'Active')
    // =========================================================================
    public boolean registerCustomer(String fullName, String email, String phone, String passwordHash) {
        // RoleId = 4 là Customer, AccountStatus = 'Active'
        String sql = "INSERT INTO Users (RoleId, FullName, Email, PhoneNumber, PasswordHash, IsEmailVerified, AccountStatus) " +
                     "VALUES (4, ?, ?, ?, ?, 0, 'Active')";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fullName);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, passwordHash);

            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // GOOGLE OAUTH 2.0 METHODS
    // =========================================================================

    /**
     * Tìm người dùng theo GoogleId
     */
    public User getUserByGoogleId(String googleId) {
        if (googleId == null || googleId.trim().isEmpty()) return null;
        String sql = "SELECT * FROM Users WHERE GoogleId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, googleId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Tìm người dùng theo Email
     */
    public User getUserByEmail(String email) {
        if (email == null || email.trim().isEmpty()) return null;
        String sql = "SELECT * FROM Users WHERE Email = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Liên kết GoogleId vào tài khoản đã có sẵn email trong hệ thống
     */
    public boolean linkGoogleAccount(int userId, String googleId) {
        String sql = "UPDATE Users SET GoogleId = ?, IsEmailVerified = 1 WHERE UserId = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, googleId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Đăng ký tài khoản Customer mới từ thông tin Google OAuth
     */
    public User registerGoogleUser(String fullName, String email, String googleId) {
        // Sinh mật khẩu ngẫu nhiên an toàn cho tài khoản Google (thỏa mãn ràng buộc NOT NULL)
        String randomPassword = java.util.UUID.randomUUID().toString();
        String hashedPassword = BCrypt.hashpw(randomPassword, BCrypt.gensalt());

        String sql = "INSERT INTO Users (RoleId, FullName, Email, PhoneNumber, PasswordHash, GoogleId, IsEmailVerified, AccountStatus) " +
                     "VALUES (4, ?, ?, ?, ?, ?, 1, 'Active')";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, fullName != null && !fullName.trim().isEmpty() ? fullName : "Google User");
            ps.setString(2, email);
            ps.setString(3, "Chưa cập nhật"); // Ràng buộc PhoneNumber NOT NULL trong DB
            ps.setString(4, hashedPassword);
            ps.setString(5, googleId);

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        int newUserId = rs.getInt(1);
                        return getUserById(newUserId);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}
