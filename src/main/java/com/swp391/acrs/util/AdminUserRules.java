package com.swp391.acrs.util;

import java.util.Set;
import java.util.regex.Pattern;

/**
 * UC58/UC59 - Quy tắc nghiệp vụ quản lý người dùng & phân quyền của Admin.
 * Tách riêng khỏi Servlet/DAO để kiểm thử độc lập (không cần DB).
 *
 * BR-70: Admin được kích hoạt / khóa / ngưng tài khoản nhưng không sửa lịch sử giao dịch.
 * BR-71: Admin không được tự thu hồi quyền quản trị hoặc tự khóa chính mình.
 */
public final class AdminUserRules {

    public static final int ROLE_ADMIN = 1;
    public static final int ROLE_MANAGER = 2;
    public static final int ROLE_STAFF = 3;
    public static final int ROLE_CUSTOMER = 4;

    public static final Set<String> STATUSES = Set.of("Active", "Locked", "Inactive");

    private static final Pattern EMAIL = Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE = Pattern.compile("^0\\d{9}$");

    private AdminUserRules() {
    }

    public static boolean isValidRole(int roleId) {
        return roleId >= ROLE_ADMIN && roleId <= ROLE_CUSTOMER;
    }

    /**
     * Kiểm tra đổi trạng thái tài khoản.
     *
     * @param remainingActiveAdmins số Admin đang Active khác ngoài tài khoản đích
     */
    public static void validateStatusChange(int actorId, int targetId, int targetRoleId,
                                            String newStatus, int remainingActiveAdmins) {
        if (newStatus == null || !STATUSES.contains(newStatus)) {
            throw new IllegalArgumentException("Trạng thái tài khoản không hợp lệ.");
        }
        if (actorId == targetId && !"Active".equals(newStatus)) {
            throw new IllegalArgumentException("Bạn không thể tự khóa hoặc ngưng tài khoản của chính mình (BR-71).");
        }
        if (targetRoleId == ROLE_ADMIN && !"Active".equals(newStatus) && remainingActiveAdmins < 1) {
            throw new IllegalArgumentException("Hệ thống phải còn ít nhất một Admin đang hoạt động.");
        }
    }

    /**
     * Kiểm tra đổi vai trò người dùng.
     *
     * @param remainingActiveAdmins số Admin đang Active khác ngoài tài khoản đích
     */
    public static void validateRoleChange(int actorId, int targetId, int currentRoleId,
                                          int newRoleId, int remainingActiveAdmins) {
        if (!isValidRole(newRoleId)) {
            throw new IllegalArgumentException("Vai trò không hợp lệ.");
        }
        if (actorId == targetId && newRoleId != ROLE_ADMIN) {
            throw new IllegalArgumentException("Bạn không thể tự thu hồi quyền Admin của chính mình (BR-71).");
        }
        if (currentRoleId == ROLE_ADMIN && newRoleId != ROLE_ADMIN && remainingActiveAdmins < 1) {
            throw new IllegalArgumentException("Hệ thống phải còn ít nhất một Admin đang hoạt động.");
        }
    }

    /** Kiểm tra dữ liệu tạo tài khoản nội bộ mới (Admin tạo). Trả về email đã chuẩn hóa. */
    public static String validateNewUser(String fullName, String email, String phone,
                                         String password, int roleId) {
        if (fullName == null || fullName.trim().length() < 2 || fullName.trim().length() > 100) {
            throw new IllegalArgumentException("Họ tên phải từ 2 đến 100 ký tự.");
        }
        String normalizedEmail = email == null ? "" : email.trim().toLowerCase();
        if (!EMAIL.matcher(normalizedEmail).matches() || normalizedEmail.length() > 100) {
            throw new IllegalArgumentException("Email không hợp lệ.");
        }
        if (phone == null || !PHONE.matcher(phone.trim()).matches()) {
            throw new IllegalArgumentException("Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.");
        }
        validatePassword(password);
        if (!isValidRole(roleId)) {
            throw new IllegalArgumentException("Vai trò không hợp lệ.");
        }
        return normalizedEmail;
    }

    public static void validatePassword(String password) {
        if (password == null || password.length() < 8 || password.length() > 64) {
            throw new IllegalArgumentException("Mật khẩu phải từ 8 đến 64 ký tự.");
        }
        boolean hasLetter = password.chars().anyMatch(Character::isLetter);
        boolean hasDigit = password.chars().anyMatch(Character::isDigit);
        if (!hasLetter || !hasDigit) {
            throw new IllegalArgumentException("Mật khẩu phải chứa cả chữ và số.");
        }
    }

    public static String roleName(int roleId) {
        return switch (roleId) {
            case ROLE_ADMIN -> "Admin";
            case ROLE_MANAGER -> "Manager";
            case ROLE_STAFF -> "Staff";
            case ROLE_CUSTOMER -> "Customer";
            default -> "Unknown";
        };
    }
}
