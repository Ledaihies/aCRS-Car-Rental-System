package com.swp391.acrs.controller;

import com.swp391.acrs.dao.StaffManagementDAO;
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
import java.util.List;

/**
 * URL Mapping: /manager/staff
 * Chức năng: Quản lý danh sách nhân viên bãi xe, điều phối phân công trạm làm việc cho nhân viên.
 * Phương thức: doGet, doPost.
 * DAO & Tables: ManagerStaffDAO, UserDAO -> Bảng Users, StaffStationAssignments.
 */
@WebServlet(name = "ManagerStaffManagementServlet", urlPatterns = {"/manager/staff"})
public class ManagerStaffManagementServlet extends HttpServlet {

    private static final String FLASH = "managerStaffFlash_";
    private static final SecureRandom RANDOM = new SecureRandom();

    private final StaffManagementDAO dao;

    public ManagerStaffManagementServlet() {
        this(new StaffManagementDAO());
    }

    ManagerStaffManagementServlet(StaffManagementDAO dao) {
        this.dao = dao;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String q = trim(req.getParameter("q"));
        String status = trim(req.getParameter("status"));
        if (!status.isEmpty() && !AdminUserRules.STATUSES.contains(status)) status = "";

        HttpSession session = req.getSession();
        moveFlash(session, req);
        req.setAttribute("csrf", CsrfTokens.token(session));
        req.setAttribute("q", q);
        req.setAttribute("status", status);
        try {
            req.setAttribute("staffList", dao.listStaff(q, status.isEmpty() ? null : status));
            req.setAttribute("stationMap", dao.stationsByStaff());
            req.setAttribute("stations", dao.listStations());
            req.setAttribute("statusCounts", dao.countByStatus());
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không tải được danh sách nhân viên. Vui lòng thử lại sau.");
        }
        req.getRequestDispatcher("/views/manager/manager-staff.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        User manager = (User) session.getAttribute("user");
        String back = req.getContextPath() + "/manager/staff" + preservedQuery(req);

        if (!CsrfTokens.isValid(session, req.getParameter(CsrfTokens.PARAM))) {
            flash(session, "error", "Phiên biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
            resp.sendRedirect(back);
            return;
        }
        if (manager == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            switch (trim(req.getParameter("action"))) {
                case "create" -> create(req, session, manager);
                case "shift" -> changeShift(req, session);
                case "stations" -> assignStations(req, session, manager);
                case "status" -> changeStatus(req, session);
                case "reset" -> resetPassword(req, session);
                default -> flash(session, "error", "Thao tác không hợp lệ.");
            }
        } catch (IllegalArgumentException e) {
            flash(session, "error", e.getMessage());
            if ("create".equals(req.getParameter("action"))) {
                flash(session, "createError", e.getMessage());
                flash(session, "formFullName", req.getParameter("fullName"));
                flash(session, "formEmail", req.getParameter("email"));
                flash(session, "formPhone", req.getParameter("phone"));
                flash(session, "formWorkShift", req.getParameter("workShift"));
            }
        } catch (Exception e) {
            e.printStackTrace();
            flash(session, "error", "Có lỗi xảy ra khi lưu dữ liệu. Vui lòng thử lại.");
            if ("create".equals(req.getParameter("action"))) {
                flash(session, "createError", "Có lỗi xảy ra khi lưu dữ liệu. Vui lòng thử lại.");
                flash(session, "formFullName", req.getParameter("fullName"));
                flash(session, "formEmail", req.getParameter("email"));
                flash(session, "formPhone", req.getParameter("phone"));
                flash(session, "formWorkShift", req.getParameter("workShift"));
            }
        }
        resp.sendRedirect(back);
    }

    private void create(HttpServletRequest req, HttpSession session, User manager) throws Exception {
        String fullName = trim(req.getParameter("fullName"));
        String phone = trim(req.getParameter("phone"));
        String password = req.getParameter("password");
        boolean generated = password == null || password.isBlank();
        if (generated) password = StaffAccountRules.generateTempPassword(RANDOM);

        String email = AdminUserRules.validateNewUser(fullName, req.getParameter("email"), phone,
                password, AdminUserRules.ROLE_STAFF);
        String workShift = StaffAccountRules.normalizeWorkShift(req.getParameter("workShift"));
        List<String> stations = StaffAccountRules.normalizeStations(req.getParameterValues("stations"), dao.listStations());
        if (stations.isEmpty()) {
            stations = List.of("Bãi xe trung tâm");
        }
        if (dao.emailExists(email)) {
            throw new IllegalArgumentException("Email này đã được sử dụng bởi tài khoản khác.");
        }
        dao.createStaff(fullName.trim(), email, phone, BCrypt.hashpw(password, BCrypt.gensalt()), workShift, stations, manager.getUserId());
        flash(session, "notice", "Đã tạo tài khoản Staff (" + workShift + ") cho " + fullName.trim() + "."
                + (generated ? " Mật khẩu tạm: " + password + " (chỉ hiển thị một lần)." : ""));
    }

    private void changeShift(HttpServletRequest req, HttpSession session) throws Exception {
        User staff = requireStaff(req);
        String workShift = StaffAccountRules.normalizeWorkShift(req.getParameter("workShift"));
        dao.updateWorkShift(staff.getUserId(), workShift);
        flash(session, "notice", "Đã cập nhật ca làm việc cho " + staff.getFullName() + ": " + workShift + ".");
    }

    private void assignStations(HttpServletRequest req, HttpSession session, User manager) throws Exception {
        User staff = requireStaff(req);
        List<String> stations = StaffAccountRules.normalizeStations(req.getParameterValues("stations"), dao.listStations());
        if (!dao.replaceStations(staff.getUserId(), stations, manager.getUserId())) {
            throw new IllegalArgumentException("Không tìm thấy nhân viên cần phân công.");
        }
        flash(session, "notice", "Đã cập nhật trạm cho " + staff.getFullName() + ": "
                + (stations.isEmpty() ? "Bãi xe trung tâm." : String.join(", ", stations) + ".")
                + " Thay đổi có hiệu lực từ lần đăng nhập tiếp theo.");
    }

    private void changeStatus(HttpServletRequest req, HttpSession session) throws Exception {
        User staff = requireStaff(req);
        String status = trim(req.getParameter("accountStatus"));
        StaffAccountRules.validateStatus(status);
        dao.updateStatus(staff.getUserId(), status);
        flash(session, "notice", ("Active".equals(status) ? "Đã kích hoạt" : "Đã khóa") + " tài khoản " + staff.getFullName() + ".");
    }

    private void resetPassword(HttpServletRequest req, HttpSession session) throws Exception {
        User staff = requireStaff(req);
        String password = StaffAccountRules.generateTempPassword(RANDOM);
        dao.resetPassword(staff.getUserId(), BCrypt.hashpw(password, BCrypt.gensalt()));
        flash(session, "notice", "Đã đặt lại mật khẩu cho " + staff.getFullName() + ". Mật khẩu tạm: "
                + password + " (chỉ hiển thị một lần).");
    }

    private User requireStaff(HttpServletRequest req) throws Exception {
        Integer id = parseIntOrNull(req.getParameter("userId"));
        User staff = id == null ? null : dao.findStaff(id);
        if (staff == null) throw new IllegalArgumentException("Không tìm thấy tài khoản Staff cần cập nhật.");
        return staff;
    }

    private static String preservedQuery(HttpServletRequest req) {
        StringBuilder sb = new StringBuilder();
        for (String key : new String[]{"q", "status"}) {
            String v = trim(req.getParameter("f_" + key));
            if (!v.isEmpty()) {
                sb.append(sb.length() == 0 ? '?' : '&').append(key).append('=')
                        .append(URLEncoder.encode(v, StandardCharsets.UTF_8));
            }
        }
        return sb.toString();
    }

    private static void flash(HttpSession session, String type, String message) {
        session.setAttribute(FLASH + type, message);
    }

    private static void moveFlash(HttpSession session, HttpServletRequest req) {
        for (String type : new String[]{"notice", "error", "createError", "formFullName", "formEmail", "formPhone", "formWorkShift"}) {
            Object v = session.getAttribute(FLASH + type);
            if (v != null) {
                req.setAttribute(type, v);
                session.removeAttribute(FLASH + type);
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
