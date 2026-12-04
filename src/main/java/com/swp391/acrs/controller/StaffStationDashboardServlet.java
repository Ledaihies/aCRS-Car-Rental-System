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
import java.time.Clock;
import java.time.LocalDate;
import java.util.*;

/**
 * URL Mapping: /staff, /staff/dashboard, /staff/station
 * Chức năng: Bàn làm việc tổng quan của Nhân viên bãi: theo dõi danh sách xe tại bãi, xe chuẩn bị giao trong ngày, xe chờ khách trả về.
 * Phương thức: doGet.
 * DAO & Tables: StaffStationDashboardDAO, VehicleDAO -> Bảng Bookings, Vehicles, DailyLotInspections.
 */
@WebServlet(name = "StaffStationDashboardServlet", urlPatterns = "/staff/dashboard")
public class StaffStationDashboardServlet extends HttpServlet {
    static final String VIEW = "/WEB-INF/views/staff/station-dashboard.jsp";
    private final StaffStationDashboardDAO dao = new StaffStationDashboardDAO();
    private final BookingSearchDAO staffDao = new BookingSearchDAO();
    private final Clock clock = Clock.systemDefaultZone();

    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Referrer-Policy", "same-origin");
        HttpSession session = req.getSession(false);
        if (!((session == null ? null : session.getAttribute("user")) instanceof User user)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        new com.swp391.acrs.dao.BookingDAO().syncOverdueBookingsAndVehicles();
        LocalDate today = LocalDate.now(clock);
        req.setAttribute("staffTitle", "Bảng điều khiển trạm (Dashboard)");
        req.setAttribute("staffName", user.getFullName());
        req.setAttribute("today", Timestamp.valueOf(today.atStartOfDay()));
        req.setAttribute("handovers", List.of());
        req.setAttribute("returns", List.of());
        req.setAttribute("idleVehicles", List.of());
        req.setAttribute("overdueHandoversList", List.of());
        req.setAttribute("overdueReturnsList", List.of());
        req.setAttribute("overdueHandovers", 0L);
        req.setAttribute("overdueReturns", 0L);
        req.setAttribute("totalOverdue", 0L);
        req.setAttribute("rows", List.of());
        req.setAttribute("total", 0);
        req.setAttribute("page", 1);
        req.setAttribute("pages", 1);

        if (user.getRoleId() != 3) {
            resp.setStatus(403);
            req.setAttribute("error", "Chỉ nhân viên Staff có quyền xem bảng điều phối trạm.");
        } else {
            try {
                if (!staffDao.isActiveStaff(user.getUserId())) {
                    resp.setStatus(403);
                    req.setAttribute("error", "Tài khoản Staff không còn hoạt động. Vui lòng đăng nhập lại.");
                } else {
                    Set<String> locations = new LinkedHashSet<>();
                    if (session.getAttribute("staffPickupLocations") instanceof Collection<?> items)
                        for (Object item : items) if (item instanceof String s && !s.isBlank()) locations.add(s);
                    boolean all = Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
                    if (!all && locations.isEmpty()) {
                        req.setAttribute("notice", "Tài khoản chưa được phân công trạm/bãi xe. Vui lòng liên hệ quản lý.");
                    } else {
                        StaffStationDashboardDAO.Snapshot data = dao.load(today, locations, all);
                        req.setAttribute("loaded", true);
                        req.setAttribute("scopeLabel", all ? "Tất cả trạm/bãi" : String.join(" · ", locations));
                        req.setAttribute("handovers", data.handovers());
                        req.setAttribute("returns", data.returns());
                        req.setAttribute("idleVehicles", data.idleVehicles());
                        long odH = countOverdue(data.handovers());
                        long odR = countOverdue(data.returns());
                        req.setAttribute("overdueHandovers", odH);
                        req.setAttribute("overdueReturns", odR);
                        req.setAttribute("totalOverdue", odH + odR);
                        req.setAttribute("overdueHandoversList", data.handovers().stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).toList());
                        req.setAttribute("overdueReturnsList", data.returns().stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).toList());

                        // Tra cứu & bộ lọc booking hợp nhất
                        try {
                            BookingSearchCriteria f = BookingSearchCriteria.parse(
                                    req.getParameter("q"),
                                    req.getParameter("status"),
                                    req.getParameter("from"),
                                    req.getParameter("to"),
                                    req.getParameter("page")
                            );
                            BookingSearchDAO.Result searchResult = staffDao.search(f, locations, all);
                            req.setAttribute("rows", searchResult.rows());
                            req.setAttribute("total", searchResult.total());
                            req.setAttribute("page", f.page());
                            req.setAttribute("pages", Math.max(1, (searchResult.total() + BookingSearchCriteria.PAGE_SIZE - 1) / BookingSearchCriteria.PAGE_SIZE));
                            boolean hasSearch = (f.keyword() != null && !f.keyword().isBlank())
                                    || (f.status() != null && !f.status().isBlank())
                                    || f.from() != null || f.to() != null;
                            req.setAttribute("searched", hasSearch);
                            req.setAttribute("canSearch", true);
                        } catch (Exception ex) {
                            // Bộ lọc sai (ngày bắt đầu sau ngày kết thúc, trạng thái lạ...) thì báo cho Staff biết thay vì hiện danh sách rỗng.
                            if (ex instanceof IllegalArgumentException) {
                                req.setAttribute("error", ex.getMessage());
                                req.setAttribute("searched", true);
                                req.setAttribute("canSearch", true);
                            } else {
                                log("UC24 booking search failed", ex);
                                req.setAttribute("error", "Chưa tải được kết quả tra cứu booking. Vui lòng thử lại.");
                            }
                            req.setAttribute("rows", List.of());
                            req.setAttribute("total", 0);
                            req.setAttribute("page", 1);
                            req.setAttribute("pages", 1);
                        }

                        // Thống kê nhanh hôm nay
                        try {
                            req.setAttribute("stats", staffDao.todayStats(locations, all));
                        } catch (Exception ignored) {}

                        // Flash message thông báo giao xe thành công
                        Object handoverSuccess = session.getAttribute("handoverSuccess");
                        if (handoverSuccess != null) {
                            session.removeAttribute("handoverSuccess");
                            req.setAttribute("handoverSuccess", handoverSuccess);
                        }
                    }
                }
            } catch (Exception e) {
                log("UC65 station dashboard failed", e);
                resp.setStatus(503);
                req.setAttribute("retryable", true);
                req.setAttribute("error", "Không tải được dữ liệu bảng điều phối. Vui lòng thử lại hoặc kiểm tra kết nối database.");
            }
        }
        req.getRequestDispatcher(VIEW).forward(req, resp);
    }

    private static long countOverdue(List<Map<String, Object>> rows) {
        return rows.stream().filter(r -> Boolean.TRUE.equals(r.get("Overdue"))).count();
    }
}
