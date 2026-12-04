package com.swp391.acrs.controller;

import com.swp391.acrs.dao.StaffManagementDAO;
import com.swp391.acrs.dao.UserDAO;
import com.swp391.acrs.dao.UserDAO.LoginException;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * URL Mapping: /login
 * Chức năng: Đăng nhập tài khoản hệ thống (Email + Mật khẩu).
 * Phương thức: doGet (hiển thị trang login), doPost (xác thực BCrypt, tạo Session, phân luồng theo RoleId 1..4).
 * DAO & Tables: UserDAO -> Bảng Users.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    private static List<String> loadAssignedStations(int staffId) {
        try {
            return new ArrayList<>(new StaffManagementDAO().stationsOf(staffId));
        } catch (Exception e) {
            System.err.println("[LoginServlet] Không nạp được trạm của Staff " + staffId + ": " + e.getMessage());
            return new ArrayList<>();
        }
    }

    // =========================================================================
    // GET: Hiển thị trang login
    // Nếu đã đăng nhập rồi thì chuyển thẳng về trang dashboard tương ứng
    // =========================================================================
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String redirect = req.getParameter("redirect");
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            if (redirect != null && !redirect.trim().isEmpty() && user.getRoleId() == 4) {
                if (!redirect.startsWith("/")) redirect = "/" + redirect;
                resp.sendRedirect(req.getContextPath() + redirect);
                return;
            }
            redirectByRole(req, user, resp);
            return;
        }

        req.setAttribute("redirect", redirect);
        req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
    }

    // =========================================================================
    // POST: Xử lý đăng nhập
    // Flow theo UC06:
    //   1. Nhận email + password từ form
    //   2. Gọi UserDAO.login() để xác thực
    //   3. Thành công -> lưu session, redirect theo Role hoặc theo redirect param
    //   4. Thất bại -> quay lại login.jsp kèm thông báo lỗi
    // =========================================================================
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String rememberMe = req.getParameter("rememberMe");
        String redirect = req.getParameter("redirect");

        // Kiểm tra đầu vào sơ bộ (E1)
        if (email == null || email.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {
            req.setAttribute("errorMessage", "Vui lòng nhập đầy đủ email và mật khẩu.");
            req.setAttribute("inputEmail", email);
            req.setAttribute("redirect", redirect);
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
            return;
        }

        try {
            // Gọi DAO để xác thực (BCrypt check bên trong)
            User user = userDAO.login(email.trim(), password);

            // ---- Đăng nhập thành công ----
            // Tạo session mới (tránh session fixation)
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) oldSession.invalidate();

            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getUserId());
            session.setAttribute("roleId", user.getRoleId());
            session.setAttribute("fullName", user.getFullName());
            session.setAttribute("workShift", user.getWorkShift());

            // Phạm vi địa điểm của Staff (dùng cho tra cứu / xác minh / giao xe).
            // Nạp trạm do Manager phân công (BR-67). Staff chưa được phân trạm, hoặc DB chưa chạy
            // docs/migration-iter2-staff-stations.sql, thì vẫn được xem tất cả các bãi như trước.
            if (user.getRoleId() == 3) {
                List<String> stations = loadAssignedStations(user.getUserId());
                if (stations.isEmpty()) {
                    session.setAttribute("staffAllLocations", Boolean.TRUE);
                } else {
                    session.setAttribute("staffPickupLocations", stations);
                }
            }

            // Nếu chọn "Ghi nhớ đăng nhập" -> Session tồn tại 30 ngày
            if ("on".equals(rememberMe)) {
                session.setMaxInactiveInterval(30 * 24 * 60 * 60);
            } else {
                session.setMaxInactiveInterval(60 * 60); // 1 giờ mặc định
            }

            // Nếu có redirect url và là Customer (RoleId = 4) -> chuyển tiếp về url đã lưu (VD: checkout)
            if (redirect != null && !redirect.trim().isEmpty() && user.getRoleId() == 4) {
                if (!redirect.startsWith("/")) redirect = "/" + redirect;
                resp.sendRedirect(req.getContextPath() + redirect);
                return;
            }

            // Chuyển hướng theo vai trò (Role)
            redirectByRole(req, user, resp);

        } catch (LoginException e) {
            // ---- Đăng nhập thất bại: lỗi nghiệp vụ ----
            req.setAttribute("errorMessage", e.getMessage());
            req.setAttribute("inputEmail", email); // Giữ lại email để người dùng không nhập lại
            req.setAttribute("redirect", redirect);
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
        }
    }

    // =========================================================================
    // Phân quyền chuyển hướng sau khi đăng nhập thành công
    //   RoleId 1 = Admin     -> /admin
    //   RoleId 2 = Manager   -> /manager/vehicles (UC51)
    //   RoleId 3 = Staff     -> /staff/bookings
    //   RoleId 4 = Customer  -> /home
    // =========================================================================
    private void redirectByRole(HttpServletRequest req, User user, HttpServletResponse resp) throws IOException {
        String ctx = req.getContextPath(); // VD: "/aCRS_war_exploded" hoặc ""
        switch (user.getRoleId()) {
            case 1 -> resp.sendRedirect(ctx + "/admin");
            case 2 -> resp.sendRedirect(ctx + "/manager/vehicles");
            case 3 -> resp.sendRedirect(ctx + "/staff/bookings");
            default -> resp.sendRedirect(ctx + "/home");
        }
    }
}
