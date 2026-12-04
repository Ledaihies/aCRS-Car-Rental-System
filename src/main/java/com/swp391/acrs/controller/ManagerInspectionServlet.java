package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleMaintenanceDAO;
import com.swp391.acrs.util.MaintenanceRules;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * URL Mapping: /manager/inspections
 * Chức năng: Quản lý lịch kiểm định kỹ thuật & tem đăng kiểm của đội xe cơ giới, cảnh báo xe sắp hết hạn đăng kiểm để đưa đi kiểm định.
 * Phương thức: doGet, doPost.
 * DAO & Tables: VehicleInspectionDAO, VehicleDAO -> Bảng Vehicles, VehicleMaintenances (loại Đăng kiểm).
 */
@WebServlet(name = "ManagerInspectionServlet", urlPatterns = {"/manager/inspections"})
public class ManagerInspectionServlet extends HttpServlet {

    private static final Set<String> FILTERS = Set.of("all", "dueSoon", "overdue", "valid");
    private final VehicleMaintenanceDAO dao;

    public ManagerInspectionServlet() {
        this(new VehicleMaintenanceDAO());
    }

    ManagerInspectionServlet(VehicleMaintenanceDAO dao) {
        this.dao = dao;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        if ("history".equals(trim(req.getParameter("action")))) {
            handleHistory(req, resp);
            return;
        }

        String filter = trim(req.getParameter("filter"));
        if (!filter.isEmpty() && !FILTERS.contains(filter)) filter = "all";
        if (filter.isEmpty()) filter = "all";
        String q = trim(req.getParameter("q"));

        req.setAttribute("managerPage", "inspections");
        req.setAttribute("filter", filter);
        req.setAttribute("q", q);
        req.setAttribute("today", LocalDate.now().toString());
        req.setAttribute("dueSoonDays", MaintenanceRules.DUE_SOON_DAYS);

        try {
            Map<String, Object> summary = dao.inspectionSummary();
            List<Map<String, Object>> inspectionDue = dao.inspectionDueSoon(MaintenanceRules.DUE_SOON_DAYS);
            List<Map<String, Object>> fleetInspections = dao.listFleetInspections(filter, q);
            List<Map<String, Object>> inspectionRecords = dao.listInspectionRecords(q);

            req.setAttribute("summary", summary);
            req.setAttribute("inspectionDue", inspectionDue);
            req.setAttribute("fleetInspections", fleetInspections);
            req.setAttribute("inspectionRecords", inspectionRecords);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không thể tải báo cáo đăng kiểm. Vui lòng thử lại sau.");
        }

        req.getRequestDispatcher("/views/manager/manager-inspections.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Manager là vai trò giám sát, không thực hiện cập nhật vận hành
        resp.sendRedirect(req.getContextPath() + "/manager/inspections");
    }

    private void handleHistory(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        try {
            int vehicleId = Integer.parseInt(trim(req.getParameter("vehicleId")));
            Map<String, Object> data = dao.getVehicleMaintenanceHistory(vehicleId);
            if (data == null) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Không tìm thấy thông tin xe.\"}");
                return;
            }
            resp.getWriter().write(toJson(data));
        } catch (Exception e) {
            resp.getWriter().write("{\"success\":false,\"message\":\"Lỗi tải lịch sử xe.\"}");
        }
    }

    @SuppressWarnings("unchecked")
    private String toJson(Map<String, Object> data) {
        StringBuilder sb = new StringBuilder();
        sb.append("{\"success\":true,");

        Map<String, Object> v = (Map<String, Object>) data.get("vehicle");
        sb.append("\"vehicle\":{");
        if (v != null) {
            boolean first = true;
            for (Map.Entry<String, Object> entry : v.entrySet()) {
                if (!first) sb.append(",");
                first = false;
                sb.append("\"").append(entry.getKey()).append("\":");
                appendJsonValue(sb, entry.getValue());
            }
        }
        sb.append("},");

        List<Map<String, Object>> list = (List<Map<String, Object>>) data.get("history");
        sb.append("\"history\":[");
        if (list != null) {
            boolean firstRow = true;
            for (Map<String, Object> row : list) {
                if (!firstRow) sb.append(",");
                firstRow = false;
                sb.append("{");
                boolean firstCol = true;
                for (Map.Entry<String, Object> entry : row.entrySet()) {
                    if (!firstCol) sb.append(",");
                    firstCol = false;
                    sb.append("\"").append(entry.getKey()).append("\":");
                    appendJsonValue(sb, entry.getValue());
                }
                sb.append("}");
            }
        }
        sb.append("]}");
        return sb.toString();
    }

    private void appendJsonValue(StringBuilder sb, Object val) {
        if (val == null) {
            sb.append("null");
        } else if (val instanceof Number || val instanceof Boolean) {
            sb.append(val);
        } else {
            String s = String.valueOf(val)
                    .replace("\\", "\\\\")
                    .replace("\"", "\\\"")
                    .replace("\r", "\\r")
                    .replace("\n", "\\n");
            sb.append("\"").append(s).append("\"");
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
