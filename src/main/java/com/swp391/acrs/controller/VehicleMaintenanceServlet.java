package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleMaintenanceDAO;
import com.swp391.acrs.util.CsrfTokens;
import com.swp391.acrs.util.MaintenanceRules;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * URL Mapping: /manager/maintenance
 * Chức năng: Quản lý toàn bộ chi phí và tiến độ bảo dưỡng/sửa chữa đội xe: phê duyệt phiếu bảo dưỡng lớn, kiểm tra hóa đơn gara, cập nhật mốc ODO bảo dưỡng kế tiếp (NextDueOdo).
 * Phương thức: doGet, doPost.
 * DAO & Tables: VehicleMaintenanceDAO -> Bảng VehicleMaintenances, Vehicles.
 */
@WebServlet(name = "VehicleMaintenanceServlet", urlPatterns = {"/manager/maintenance"})
public class VehicleMaintenanceServlet extends HttpServlet {

    private static final Set<String> STATUSES = Set.of("Scheduled", "InProgress", "Completed");
    private static final String FLASH = "managerMaintenanceFlash_";

    private final VehicleMaintenanceDAO dao;

    public VehicleMaintenanceServlet() {
        this(new VehicleMaintenanceDAO());
    }

    VehicleMaintenanceServlet(VehicleMaintenanceDAO dao) {
        this.dao = dao;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        if ("history".equals(trim(req.getParameter("action")))) {
            handleHistory(req, resp);
            return;
        }

        String status = trim(req.getParameter("status"));
        if (!status.isEmpty() && !STATUSES.contains(status)) status = "";
        String q = trim(req.getParameter("q"));
        String vParam = trim(req.getParameter("vehicleId"));
        Integer selectedVehicleId = null;
        if (!vParam.isEmpty()) {
            try { selectedVehicleId = Integer.parseInt(vParam); } catch (Exception ignored) {}
        }

        HttpSession session = req.getSession();
        moveFlash(session, req);
        req.setAttribute("csrf", CsrfTokens.token(session));
        req.setAttribute("status", status);
        req.setAttribute("q", q);
        req.setAttribute("selectedVehicleId", selectedVehicleId);
        req.setAttribute("today", LocalDate.now().toString());
        req.setAttribute("dueSoonKm", MaintenanceRules.DUE_SOON_KM);
        req.setAttribute("dueSoonDays", MaintenanceRules.DUE_SOON_DAYS);
        req.setAttribute("maintenanceMonths", MaintenanceRules.MAINTENANCE_INTERVAL_MONTHS);
        req.setAttribute("defaultInterval", MaintenanceRules.DEFAULT_INTERVAL_KM);
        req.setAttribute("managerPage", "maintenance");
        try {
            List<Map<String, Object>> dueSoon = dao.dueSoon(MaintenanceRules.DUE_SOON_KM);
            Map<String, Number> summary = dao.summary();
            int odoOverdue = (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() <= 0;
            }).count();
            int scheduledTotal = summary.get("Scheduled").intValue() + (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() > 0;
            }).count();
            summary.put("Scheduled", scheduledTotal);
            int overdueTotal = summary.get("Overdue").intValue() + odoOverdue;
            summary.put("Overdue", overdueTotal);

            req.setAttribute("records", dao.list(status.isEmpty() ? null : status, q, selectedVehicleId));
            req.setAttribute("vehicles", dao.listVehicles());
            req.setAttribute("dueSoon", dueSoon);
            req.setAttribute("summary", summary);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không tải được dữ liệu bảo dưỡng. Vui lòng thử lại sau.");
        }
        req.getRequestDispatcher("/views/manager/manager-maintenance.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        String back = req.getContextPath() + "/manager/maintenance" + preservedQuery(req);

        if (!CsrfTokens.isValid(session, req.getParameter(CsrfTokens.PARAM))) {
            flash(session, "error", "Phiên biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
            resp.sendRedirect(back);
            return;
        }

        try {
            switch (trim(req.getParameter("action"))) {
                case "create" -> create(req, session);
                case "startAuto" -> {
                    int vehicleId = requireId(req, "vehicleId");
                    int nextDue = 0;
                    try {
                        nextDue = Integer.parseInt(trim(req.getParameter("nextDueOdo")));
                    } catch (Exception ignored) {}
                    int upcoming = dao.startAutoMaintenance(vehicleId, nextDue);
                    flash(session, "notice", "Đã đưa xe vào bảo dưỡng định kỳ chu kỳ 10.000 km. Xe chuyển sang trạng thái [Bảo dưỡng] và sẵn sàng để nghiệm thu sau khi hoàn tất." + upcomingWarning(upcoming));
                }
                case "start" -> {
                    int upcoming = dao.start(requireId(req, "maintenanceId"));
                    flash(session, "notice", "Xe đã chuyển sang trạng thái Bảo dưỡng." + upcomingWarning(upcoming));
                }
                case "complete" -> complete(req, session);
                case "delete" -> {
                    if (!dao.deleteScheduled(requireId(req, "maintenanceId"))) {
                        throw new IllegalStateException("Chỉ có thể hủy lịch chưa bắt đầu.");
                    }
                    flash(session, "notice", "Đã hủy lịch bảo dưỡng.");
                }
                default -> flash(session, "error", "Thao tác không hợp lệ.");
            }
        } catch (IllegalArgumentException | IllegalStateException e) {
            flash(session, "error", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            flash(session, "error", "Có lỗi xảy ra khi lưu dữ liệu. Vui lòng thử lại.");
        }
        resp.sendRedirect(back);
    }

    private void create(HttpServletRequest req, HttpSession session) throws Exception {
        int vehicleId = requireId(req, "vehicleId");
        String category = trim(req.getParameter("category"));
        String type = MaintenanceRules.buildType(category, req.getParameter("description"));
        if (MaintenanceRules.URGENT.equals(category)) {
            int upcoming = dao.startUrgent(vehicleId, type);
            flash(session, "notice", "Đã ghi nhận bảo dưỡng đột xuất, xe chuyển sang trạng thái Bảo dưỡng." + upcomingWarning(upcoming));
        } else {
            LocalDate planned = MaintenanceRules.parseDate(req.getParameter("plannedDate"), "Ngày bảo dưỡng dự kiến");
            MaintenanceRules.validatePlannedDate(planned, LocalDate.now());
            int interval = MaintenanceRules.parseInterval(req.getParameter("intervalKm"));
            dao.schedule(vehicleId, type, planned, interval);
            flash(session, "notice", "Đã lên lịch bảo dưỡng định kỳ ngày " + planned.getDayOfMonth() + "/"
                    + planned.getMonthValue() + "/" + planned.getYear() + ".");
        }
    }

    private void complete(HttpServletRequest req, HttpSession session) throws Exception {
        int id = requireId(req, "maintenanceId");
        int actualOdo = MaintenanceRules.parseOdo(req.getParameter("actualOdo"), "ODO thực tế");
        int nextDue = MaintenanceRules.parseOdo(req.getParameter("nextDueOdo"), "Mốc ODO kế tiếp");
        BigDecimal cost = MaintenanceRules.parseCost(req.getParameter("cost"));
        LocalDate serviceDate = MaintenanceRules.parseDate(req.getParameter("serviceDate"), "Ngày hoàn tất");
        boolean released = dao.complete(id, actualOdo, cost, serviceDate, nextDue);
        flash(session, "notice", "Đã nghiệm thu bảo dưỡng." + (released
                ? " Xe đã trở lại trạng thái Sẵn sàng."
                : " Xe vẫn còn hạng mục đang bảo dưỡng khác nên chưa mở cho thuê."));
    }

    private static String upcomingWarning(int upcoming) {
        return upcoming > 0 ? " Lưu ý: xe đang có " + upcoming + " đơn đã xác nhận sắp tới, cần sắp xếp xe thay thế nếu chưa kịp hoàn tất." : "";
    }

    private static int requireId(HttpServletRequest req, String name) {
        try {
            return Integer.parseInt(trim(req.getParameter(name)));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(name.equals("vehicleId") ? "Vui lòng chọn xe." : "Không tìm thấy lịch bảo dưỡng.");
        }
    }

    private void handleHistory(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        try {
            int vehicleId = Integer.parseInt(trim(req.getParameter("vehicleId")));
            java.util.Map<String, Object> data = dao.getVehicleMaintenanceHistory(vehicleId);
            if (data == null) {
                resp.getWriter().write("{\"success\":false,\"message\":\"Không tìm thấy thông tin xe.\"}");
                return;
            }
            resp.getWriter().write(toJson(data));
        } catch (Exception e) {
            resp.getWriter().write("{\"success\":false,\"message\":\"Lỗi tải lịch sử bảo dưỡng.\"}");
        }
    }

    @SuppressWarnings("unchecked")
    private String toJson(java.util.Map<String, Object> data) {
        StringBuilder sb = new StringBuilder();
        sb.append("{\"success\":true,");

        java.util.Map<String, Object> v = (java.util.Map<String, Object>) data.get("vehicle");
        sb.append("\"vehicle\":{");
        if (v != null) {
            boolean first = true;
            for (java.util.Map.Entry<String, Object> entry : v.entrySet()) {
                if (!first) sb.append(",");
                first = false;
                sb.append("\"").append(entry.getKey()).append("\":");
                appendJsonValue(sb, entry.getValue());
            }
        }
        sb.append("},");

        java.util.List<java.util.Map<String, Object>> list = (java.util.List<java.util.Map<String, Object>>) data.get("history");
        sb.append("\"history\":[");
        if (list != null) {
            boolean firstItem = true;
            for (java.util.Map<String, Object> item : list) {
                if (!firstItem) sb.append(",");
                firstItem = false;
                sb.append("{");
                boolean firstField = true;
                for (java.util.Map.Entry<String, Object> entry : item.entrySet()) {
                    if (!firstField) sb.append(",");
                    firstField = false;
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
        } else if (val instanceof java.util.Date || val instanceof java.sql.Date || val instanceof java.time.LocalDate) {
            sb.append("\"").append(val.toString()).append("\"");
        } else {
            sb.append("\"").append(escapeJson(val.toString())).append("\"");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"' -> sb.append("\\\"");
                case '\\' -> sb.append("\\\\");
                case '\b' -> sb.append("\\b");
                case '\f' -> sb.append("\\f");
                case '\n' -> sb.append("\\n");
                case '\r' -> sb.append("\\r");
                case '\t' -> sb.append("\\t");
                default -> {
                    if (c <= 0x1F) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
                }
            }
        }
        return sb.toString();
    }

    private static String preservedQuery(HttpServletRequest req) {
        StringBuilder sb = new StringBuilder();
        for (String key : new String[]{"status", "q", "vehicleId"}) {
            String v = trim(req.getParameter("f_" + key));
            if (v.isEmpty()) v = trim(req.getParameter(key));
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
        for (String type : new String[]{"notice", "error"}) {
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
}
