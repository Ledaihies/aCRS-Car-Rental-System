package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.dao.StaffStationDashboardDAO;
import com.swp391.acrs.model.BookingSearchCriteria;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.*;

/**
 * URL Mapping: /booking-search, /booking-details
 * Chức năng: Tra cứu nhanh thông tin cuốc thuê xe theo mã đơn (BookingCode) cho khách vãng lai hoặc nhân viên tiếp nhận.
 * Phương thức: doGet.
 * DAO & Tables: BookingSearchDAO, BookingDAO -> Bảng Bookings.
 */

@WebServlet(name = "BookingSearchServlet", urlPatterns = {"/staff", "/staff/bookings"})
public class BookingSearchServlet extends HttpServlet {
    private final BookingSearchDAO dao = new BookingSearchDAO();
    private StaffStationDashboardDAO stationDao = new StaffStationDashboardDAO();

    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Referrer-Policy", "same-origin");
        req.setAttribute("staffTitle", "Bảng điều khiển trạm (Dashboard)");
        req.setAttribute("rows", List.of());
        req.setAttribute("total", 0);
        req.setAttribute("page", 1);
        req.setAttribute("pages", 1);
        req.setAttribute("handovers", List.of());
        req.setAttribute("returns", List.of());
        req.setAttribute("idleVehicles", List.of());
        req.setAttribute("overdueHandoversList", List.of());
        req.setAttribute("overdueReturnsList", List.of());
        req.setAttribute("overdueHandovers", 0L);
        req.setAttribute("overdueReturns", 0L);
        req.setAttribute("totalOverdue", 0L);

        HttpSession session = req.getSession(false);
        Object principal = session == null ? null : session.getAttribute("user");
        if (!(principal instanceof User user)) {
            req.setAttribute("notice", "Đăng nhập tài khoản Staff để tìm booking của khách hàng.");
        } else if (user.getRoleId() != 3) {
            resp.setStatus(403);
            req.setAttribute("error", "Chỉ nhân viên Staff có quyền tra cứu booking.");
        } else {
            req.setAttribute("staffName", user.getFullName());
            // Thông báo "giao xe thành công" do VehicleHandoverServlet để lại; chỉ hiện một lần.
            Object handoverSuccess = session.getAttribute("handoverSuccess");
            if (handoverSuccess != null) {
                session.removeAttribute("handoverSuccess");
                req.setAttribute("handoverSuccess", handoverSuccess);
            }
            try {
                if (!dao.isActiveStaff(user.getUserId())) {
                    resp.setStatus(403);
                    req.setAttribute("error", "Tài khoản Staff không còn hoạt động. Vui lòng đăng nhập lại.");
                } else {
                    Set<String> locations = new LinkedHashSet<>();
                    Object scope = session.getAttribute("staffPickupLocations");
                    if (scope instanceof Collection<?> items) {
                        for (Object item : items) if (item instanceof String s && !s.isBlank()) locations.add(s);
                    }
                    boolean all = Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
                    if (!all && locations.isEmpty()) {
                        req.setAttribute("notice", "Tài khoản chưa được phân quyền địa điểm tra cứu. Vui lòng liên hệ quản lý.");
                    } else {
                        req.setAttribute("canSearch", true);
                        req.setAttribute("stats", dao.todayStats(locations, all));
                        req.setAttribute("scopeLabel", all ? "Tất cả địa điểm được cấp quyền" : String.join(" · ", locations));
                        BookingSearchCriteria f = BookingSearchCriteria.parse(req.getParameter("q"), req.getParameter("status"),
                                req.getParameter("from"), req.getParameter("to"), req.getParameter("page"));
                        BookingSearchDAO.Result result = dao.search(f, locations, all);
                        req.setAttribute("rows", result.rows());
                        req.setAttribute("total", result.total());
                        req.setAttribute("page", f.page());
                        req.setAttribute("pages", Math.max(1, (result.total() + BookingSearchCriteria.PAGE_SIZE - 1) / BookingSearchCriteria.PAGE_SIZE));
                        req.setAttribute("searched", true);

                        // Nạp thêm dữ liệu điều phối trạm hôm nay cho giao diện Dashboard hợp nhất
                        try {
                            if (stationDao != null) {
                                LocalDate today = LocalDate.now();
                                req.setAttribute("today", Timestamp.valueOf(today.atStartOfDay()));
                                StaffStationDashboardDAO.Snapshot stationData = stationDao.load(today, locations, all);
                                req.setAttribute("loaded", true);
                                req.setAttribute("handovers", stationData.handovers());
                                req.setAttribute("returns", stationData.returns());
                                req.setAttribute("idleVehicles", stationData.idleVehicles());
                                long odH = stationData.handovers().stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).count();
                                long odR = stationData.returns().stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).count();
                                req.setAttribute("overdueHandovers", odH);
                                req.setAttribute("overdueReturns", odR);
                                req.setAttribute("totalOverdue", odH + odR);
                                req.setAttribute("overdueHandoversList", stationData.handovers().stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).toList());
                                req.setAttribute("overdueReturnsList", stationData.returns().stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).toList());
                            }
                        } catch (Exception ignored) {}
                    }
                }
            } catch (IllegalArgumentException e) {
                resp.setStatus(400);
                req.setAttribute("error", e.getMessage());
            } catch (Exception e) {
                log("UC24 booking search failed", e);
                resp.setStatus(503);
                req.setAttribute("error", "Chưa tải được booking. Vui lòng thử lại hoặc kiểm tra kết nối database.");
            }
        }
        req.getRequestDispatcher("/WEB-INF/views/staff/booking-search.jsp").forward(req, resp);
    }
}
