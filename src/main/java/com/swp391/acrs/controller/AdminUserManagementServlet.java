package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminUserDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.AdminUserRules;
import com.swp391.acrs.util.CsrfTokens;
import com.swp391.acrs.util.StaffAccountRules;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;

/**
 * URL Mapping: /admin/users
 * Chức năng: Quản lý tài khoản nội bộ công ty (Admin, Manager, Staff): tạo mới nhân sự, cấp quyền, khóa/mở khóa tài khoản (`AccountStatus = 'Active'/'Inactive'`).
 * Phương thức: doGet, doPost.
 * DAO & Tables: AdminUserDAO, UserDAO -> Bảng Users, Roles.
 */
@WebServlet(name = "AdminUserManagementServlet", urlPatterns = {"/admin/users"})
public class AdminUserManagementServlet extends HttpServlet {

    private static final SecureRandom RANDOM = new SecureRandom();
    private final AdminUserDAO dao;

    public AdminUserManagementServlet() {
        this(new AdminUserDAO());
    }

    AdminUserManagementServlet(AdminUserDAO dao) {
        this.dao = dao;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String q = trim(req.getParameter("q"));
        Integer role = parseIntOrNull(req.getParameter("role"));
        if (role != null && role != AdminUserRules.ROLE_MANAGER && role != AdminUserRules.ROLE_STAFF) {
            role = null;
        }
        String status = trim(req.getParameter("status"));
        if (!status.isEmpty() && !AdminUserRules.STATUSES.contains(status)) status = "";
        Integer pageParam = parseIntOrNull(req.getParameter("page"));
        int page = pageParam == null ? 1 : Math.max(1, pageParam);

        HttpSession session = req.getSession();
        moveFlash(session, req);
        req.setAttribute("csrf", CsrfTokens.token(session));
        req.setAttribute("q", q);
        req.setAttribute("role", role);
        req.setAttribute("status", status);
        try {
            AdminUserDAO.Page result = dao.search(q, role, status.isEmpty() ? null : status, page);
            req.setAttribute("users", result.rows());
            req.setAttribute("totalItems", result.total());
            req.setAttribute("totalPages", Math.max(1, (int) Math.ceil(result.total() / (double) AdminUserDAO.PAGE_SIZE)));
            req.setAttribute("page", page);

            java.util.Map<String, Integer> roleCounts = new java.util.HashMap<>();
            dao.countByRole().forEach((id, total) -> roleCounts.put(AdminUserRules.roleName(id), total));
            req.setAttribute("roleCounts", roleCounts);
            req.setAttribute("shiftCounts", dao.countByShift());
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không tải được danh sách nhân sự. Vui lòng thử lại sau.");
        }
        req.getRequestDispatcher("/views/admin-users.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        User actor = (User) session.getAttribute("user");
        String back = req.getContextPath() + "/admin/users" + preservedQuery(req);

        if (!CsrfTokens.isValid(session, req.getParameter(CsrfTokens.PARAM))) {
            flash(session, "error", "Phiên biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
            resp.sendRedirect(back);
            return;
        }
        if (actor == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = trim(req.getParameter("action"));
        try {
            switch (action) {
                case "create" -> create(req, session);
                case "role" -> changeRole(req, session, actor);
                case "shift" -> changeShift(req, session);
                case "status" -> changeStatus(req, session, actor);
                default -> flash(session, "error", "Thao tác không hợp lệ.");
            }
        } catch (IllegalArgumentException e) {
            flash(session, "error", e.getMessage());
            if ("create".equals(action)) {
                flash(session, "createError", e.getMessage());
                flash(session, "formFullName", req.getParameter("fullName"));
                flash(session, "formEmail", req.getParameter("email"));
                flash(session, "formPhone", req.getParameter("phone"));
                flash(session, "formRoleId", req.getParameter("roleId"));
                flash(session, "formWorkShift", req.getParameter("workShift"));
            }
        } catch (Exception e) {
            e.printStackTrace();
            flash(session, "error", "Có lỗi xảy ra khi lưu dữ liệu. Vui lòng thử lại.");
            if ("create".equals(action)) {
                flash(session, "createError", "Có lỗi xảy ra khi lưu dữ liệu. Vui lòng thử lại.");
                flash(session, "formFullName", req.getParameter("fullName"));
                flash(session, "formEmail", req.getParameter("email"));
                flash(session, "formPhone", req.getParameter("phone"));
                flash(session, "formRoleId", req.getParameter("roleId"));
                flash(session, "formWorkShift", req.getParameter("workShift"));
            }
        }
        resp.sendRedirect(back);
    }

    private void create(HttpServletRequest req, HttpSession session) throws Exception {
        String fullName = trim(req.getParameter("fullName"));
        String phone = trim(req.getParameter("phone"));
        String password = req.getParameter("password");
        Integer roleId = parseIntOrNull(req.getParameter("roleId"));

        // Chỉ cho phép tạo tài khoản Manager hoặc Staff
        if (roleId == null || (roleId != AdminUserRules.ROLE_MANAGER && roleId != AdminUserRules.ROLE_STAFF)) {
            throw new IllegalArgumentException("Hệ thống chỉ cho phép tạo tài khoản Quản lý (Manager) hoặc Nhân viên (Staff).");
        }

        boolean generated = password == null || password.isBlank();
        if (generated) {
            password = StaffAccountRules.generateTempPassword(RANDOM);
        }

        String email = AdminUserRules.validateNewUser(fullName, req.getParameter("email"), phone,
                password, roleId);
        if (dao.emailExists(email)) {
            throw new IllegalArgumentException("Email này đã được sử dụng bởi tài khoản khác.");
        }

        String workShift = StaffAccountRules.normalizeWorkShift(req.getParameter("workShift"));
        dao.createUser(roleId, fullName, email, phone, BCrypt.hashpw(password, BCrypt.gensalt()), workShift);
        flash(session, "notice", "Đã tạo tài khoản " + AdminUserRules.roleName(roleId)
                + " (" + workShift + ") cho " + fullName + "."
                + (generated ? " Mật khẩu tạm: " + password + " (chỉ hiển thị một lần)." : ""));
    }

    private void changeRole(HttpServletRequest req, HttpSession session, User actor) throws Exception {
        User target = requireTarget(req);
        if (target.getRoleId() != AdminUserRules.ROLE_MANAGER && target.getRoleId() != AdminUserRules.ROLE_STAFF) {
            throw new IllegalArgumentException("Chỉ quản lý vai trò của tài khoản Manager và Staff tại màn hình này.");
        }
        Integer newRole = parseIntOrNull(req.getParameter("roleId"));
        if (newRole == null || (newRole != AdminUserRules.ROLE_MANAGER && newRole != AdminUserRules.ROLE_STAFF)) {
            throw new IllegalArgumentException("Chỉ có thể chuyển đổi giữa vai trò Manager và Staff.");
        }
        if (newRole == target.getRoleId()) {
            flash(session, "notice", "Vai trò không thay đổi.");
            return;
        }
        AdminUserRules.validateRoleChange(actor.getUserId(), target.getUserId(), target.getRoleId(), newRole,
                dao.countOtherActiveAdmins(target.getUserId()));
        dao.updateRole(target.getUserId(), newRole);
        flash(session, "notice", "Đã đổi vai trò của " + target.getFullName() + " thành " + AdminUserRules.roleName(newRole) + ".");
    }

    private void changeShift(HttpServletRequest req, HttpSession session) throws Exception {
        User target = requireTarget(req);
        if (target.getRoleId() != AdminUserRules.ROLE_MANAGER && target.getRoleId() != AdminUserRules.ROLE_STAFF) {
            throw new IllegalArgumentException("Chỉ tài khoản Manager hoặc Staff mới áp dụng ca làm việc.");
        }
        String shift = StaffAccountRules.normalizeWorkShift(req.getParameter("workShift"));
        dao.updateWorkShift(target.getUserId(), shift);
        flash(session, "notice", "Đã đổi ca làm việc của " + target.getFullName() + " thành " + shift + ".");
    }

    private void changeStatus(HttpServletRequest req, HttpSession session, User actor) throws Exception {
        User target = requireTarget(req);
        String newStatus = trim(req.getParameter("accountStatus"));
        AdminUserRules.validateStatusChange(actor.getUserId(), target.getUserId(), target.getRoleId(), newStatus,
                dao.countOtherActiveAdmins(target.getUserId()));
        dao.updateStatus(target.getUserId(), newStatus);
        String label = switch (newStatus) {
            case "Active" -> "kích hoạt";
            case "Locked" -> "khóa";
            default -> "ngưng hoạt động";
        };
        flash(session, "notice", "Đã " + label + " tài khoản " + target.getFullName() + ".");
    }

    private User requireTarget(HttpServletRequest req) throws Exception {
        Integer id = parseIntOrNull(req.getParameter("userId"));
        User target = id == null ? null : dao.findById(id);
        if (target == null) throw new IllegalArgumentException("Không tìm thấy tài khoản cần cập nhật.");
        return target;
    }

    /** Giữ lại bộ lọc/trang hiện tại sau khi POST-Redirect-GET. */
    private static String preservedQuery(HttpServletRequest req) {
        StringBuilder sb = new StringBuilder();
        for (String key : new String[]{"q", "role", "status", "page"}) {
            String v = trim(req.getParameter("f_" + key));
            if (!v.isEmpty()) {
                sb.append(sb.length() == 0 ? '?' : '&').append(key).append('=')
                        .append(URLEncoder.encode(v, StandardCharsets.UTF_8));
            }
        }
        return sb.toString();
    }

    static void flash(HttpSession session, String type, String message) {
        session.setAttribute("adminUsersFlash_" + type, message);
    }

    private static void moveFlash(HttpSession session, HttpServletRequest req) {
        for (String type : new String[]{"notice", "error", "createError", "formFullName", "formEmail", "formPhone", "formRoleId", "formWorkShift"}) {
            Object v = session.getAttribute("adminUsersFlash_" + type);
            if (v != null) {
                req.setAttribute(type, v);
                session.removeAttribute("adminUsersFlash_" + type);
            }
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static Integer parseIntOrNull(String s) {
        try {
            return s == null || s.isBlank() ? null : Integer.valueOf(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
