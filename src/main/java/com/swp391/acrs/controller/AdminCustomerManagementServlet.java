package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminUserDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.AdminUserRules;
import com.swp391.acrs.util.CsrfTokens;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * URL Mapping: /admin/customers
 * Chức năng: Quản lý danh sách khách hàng toàn hệ thống: lịch sử cuốc xe, tình trạng xác minh CCCD/GPLX, khóa tài khoản khách vi phạm hợp đồng.
 * Phương thức: doGet, doPost.
 * DAO & Tables: AdminCustomerDAO, UserDAO -> Bảng Users, CustomerProfiles, Bookings.
 */
@WebServlet(name = "AdminCustomerManagementServlet", urlPatterns = {"/admin/customers"})
public class AdminCustomerManagementServlet extends HttpServlet {

    private final AdminUserDAO dao = new AdminUserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String q = trim(req.getParameter("q"));
        String status = trim(req.getParameter("status"));
        if (!status.isEmpty() && !AdminUserRules.STATUSES.contains(status)) {
            status = "";
        }
        String kyc = trim(req.getParameter("kyc"));
        if (!"verified".equalsIgnoreCase(kyc) && !"unverified".equalsIgnoreCase(kyc)) {
            kyc = "";
        }

        HttpSession session = req.getSession();
        moveFlash(session, req);
        req.setAttribute("csrf", CsrfTokens.token(session));
        req.setAttribute("q", q);
        req.setAttribute("status", status);
        req.setAttribute("kyc", kyc);

        try {
            List<AdminUserDAO.CustomerSummary> customers = dao.searchCustomers(
                    q,
                    status.isEmpty() ? null : status,
                    kyc.isEmpty() ? null : kyc
            );
            Map<String, Integer> kpiCounts = dao.getCustomerKpiCounts();

            req.setAttribute("customers", customers);
            req.setAttribute("kpiCounts", kpiCounts);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không tải được danh sách khách hàng. Vui lòng thử lại sau.");
        }

        req.getRequestDispatcher("/views/admin-customers.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        User actor = (User) session.getAttribute("user");
        String back = req.getContextPath() + "/admin/customers" + preservedQuery(req);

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
            if ("status".equals(action)) {
                changeCustomerStatus(req, session);
            } else {
                flash(session, "error", "Thao tác không hợp lệ.");
            }
        } catch (IllegalArgumentException e) {
            flash(session, "error", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            flash(session, "error", "Có lỗi xảy ra khi cập nhật trạng thái khách hàng.");
        }
        resp.sendRedirect(back);
    }

    private void changeCustomerStatus(HttpServletRequest req, HttpSession session) throws Exception {
        Integer userId = parseIntOrNull(req.getParameter("userId"));
        User target = userId == null ? null : dao.findById(userId);
        if (target == null || target.getRoleId() != AdminUserRules.ROLE_CUSTOMER) {
            throw new IllegalArgumentException("Không tìm thấy tài khoản khách hàng cần cập nhật.");
        }

        String newStatus = trim(req.getParameter("accountStatus"));
        if (!"Active".equals(newStatus) && !"Locked".equals(newStatus)) {
            throw new IllegalArgumentException("Trạng thái tài khoản không hợp lệ.");
        }

        if ("Locked".equals(newStatus) && dao.hasActiveRental(target.getUserId())) {
            throw new IllegalArgumentException(
                    "Không thể khóa tài khoản khi khách hàng \"" + target.getFullName()
                            + "\" đang trong chuyến thuê xe (Active). Vui lòng hoàn tất thu hồi xe trước.");
        }

        dao.updateStatus(target.getUserId(), newStatus);
        String actionLabel = "Active".equals(newStatus) ? "mở khóa" : "khóa";
        flash(session, "notice", "Đã " + actionLabel + " tài khoản khách hàng " + target.getFullName() + " (#" + target.getUserId() + ").");
    }

    private static String preservedQuery(HttpServletRequest req) {
        StringBuilder sb = new StringBuilder();
        for (String key : new String[]{"q", "status", "kyc"}) {
            String v = trim(req.getParameter("f_" + key));
            if (!v.isEmpty()) {
                sb.append(sb.length() == 0 ? '?' : '&').append(key).append('=')
                        .append(URLEncoder.encode(v, StandardCharsets.UTF_8));
            }
        }
        return sb.toString();
    }

    private static void flash(HttpSession session, String type, String message) {
        session.setAttribute("adminCustomersFlash_" + type, message);
    }

    private static void moveFlash(HttpSession session, HttpServletRequest req) {
        for (String type : new String[]{"notice", "error"}) {
            Object v = session.getAttribute("adminCustomersFlash_" + type);
            if (v != null) {
                req.setAttribute(type, v);
                session.removeAttribute("adminCustomersFlash_" + type);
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

