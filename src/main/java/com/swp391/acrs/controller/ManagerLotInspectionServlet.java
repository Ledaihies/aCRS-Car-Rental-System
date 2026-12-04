package com.swp391.acrs.controller;

import com.swp391.acrs.dao.DailyLotInspectionDAO;
import com.swp391.acrs.model.DailyLotInspection;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
/**
 * URL Mapping: /manager/lot-inspections
 * Chức năng: Quản lý duyệt các báo cáo kiểm tra xe lưu bãi từ nhân viên, phát hiện xe đỗ lâu ngày bị tụt bình hoặc hỏng lốp.
 * Phương thức: doGet.
 * DAO & Tables: LotInspectionDAO -> Bảng DailyLotInspections.
 */


@WebServlet(name = "ManagerLotInspectionServlet", urlPatterns = {"/manager/lot-reports", "/admin/lot-reports"})
public class ManagerLotInspectionServlet extends HttpServlet {

    private final DailyLotInspectionDAO lotDAO = new DailyLotInspectionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/auth/login");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (user.getRoleId() != 2 && user.getRoleId() != 1) {
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

        // Lọc ngày để xem biên bản kiểm tra
        String filterDateStr = req.getParameter("filterDate");
        Date filterDate;

        if (filterDateStr == null || filterDateStr.isEmpty()) {
            filterDate = Date.valueOf(LocalDate.now());
            filterDateStr = LocalDate.now().format(DateTimeFormatter.ISO_LOCAL_DATE);
        } else {
            filterDate = Date.valueOf(filterDateStr);
        }

        try {
            // Danh sách toàn bộ biên bản kiểm tra trong ngày được chọn
            List<DailyLotInspection> reports = lotDAO.getInspectionsByDate(filterDate);

            // Map ảnh chụp của từng biên bản
            Map<Integer, List<String>> reportImages = new HashMap<>();
            for (DailyLotInspection r : reports) {
                reportImages.put(r.getInspectionId(), lotDAO.getInspectionImages(r.getInspectionId()));
            }

            // Danh sách các xe đang ở trạng thái Maintenance cần Manager nghiệm thu kỹ thuật
            List<Map<String, Object>> pendingMaintenances = lotDAO.getPendingMaintenanceVehicles();

            req.setAttribute("reports", reports);
            req.setAttribute("reportImages", reportImages);
            req.setAttribute("filterDate", filterDateStr);
            req.setAttribute("pendingMaintenances", pendingMaintenances);

            // Điều hướng linh hoạt admin hoặc manager
            String path = req.getServletPath();
            if (path.startsWith("/admin")) {
                req.setAttribute("adminPage", "lot-reports");
                req.getRequestDispatcher("/views/admin-lot-reports.jsp").forward(req, resp);
            } else {
                req.setAttribute("managerPage", "lot-reports");
                req.getRequestDispatcher("/views/manager/lot-reports.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Lỗi tải báo cáo: " + e.getMessage());
            req.getRequestDispatcher(req.getServletPath().startsWith("/admin") ? "/views/admin-dashboard.jsp" : "/views/manager/manager-dashboard.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/auth/login");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (user.getRoleId() != 2 && user.getRoleId() != 1) {
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

        String action = req.getParameter("action");
        String filterDate = req.getParameter("filterDate");
        String redirectUrl = req.getContextPath() + (req.getServletPath().startsWith("/admin") ? "/admin/lot-reports" : "/manager/lot-reports");
        if (filterDate != null && !filterDate.isEmpty()) {
            redirectUrl += "?filterDate=" + filterDate;
        }

        if ("completeMaintenance".equals(action)) {
            session.setAttribute("warningMessage", "Chức năng Nghiệm thu kỹ thuật & Mở xe do Nhân viên bãi (Staff) trực tiếp kiểm tra và thực hiện trên Staff Portal.");
        } else {
            session.setAttribute("errorMessage", "Thao tác không hợp lệ.");
        }

        resp.sendRedirect(redirectUrl);
    }
}
