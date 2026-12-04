package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleMaintenanceDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.CsrfTokens;
import com.swp391.acrs.util.MaintenanceRules;
import com.swp391.acrs.util.FileUploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * URL Mapping: /staff/maintenance
 * Chức năng: Nhân viên bãi tạo phiếu xuất xe đi gara bảo dưỡng/sửa chữa và làm thủ tục nghiệm thu xe bảo dưỡng xong về bãi.
 * Phương thức: doGet (danh sách xe bảo dưỡng), doPost (tạo phiếu / cập nhật trạng thái InProgress -> Completed).
 * DAO & Tables: VehicleMaintenanceDAO, VehicleDAO -> Bảng VehicleMaintenances, Vehicles.
 */
@WebServlet(name = "StaffMaintenanceServlet", urlPatterns = {"/staff/maintenance"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 10 * 1024 * 1024, maxRequestSize = 20 * 1024 * 1024)
public class StaffMaintenanceServlet extends HttpServlet {

    private static final Set<String> STATUSES = Set.of("Scheduled", "InProgress", "Completed");
    private static final String FLASH = "staffMaintenanceFlash_";

    private final VehicleMaintenanceDAO dao;

    public StaffMaintenanceServlet() {
        this(new VehicleMaintenanceDAO());
    }

    StaffMaintenanceServlet(VehicleMaintenanceDAO dao) {
        this.dao = dao;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String status = trim(req.getParameter("status"));
        if (!status.isEmpty() && !STATUSES.contains(status)) status = "";
        String q = trim(req.getParameter("q"));

        moveFlash(session, req);
        req.setAttribute("csrf", CsrfTokens.token(session));
        req.setAttribute("status", status);
        req.setAttribute("q", q);
        req.setAttribute("today", LocalDate.now().toString());
        req.setAttribute("dueSoonKm", MaintenanceRules.DUE_SOON_KM);
        req.setAttribute("defaultInterval", MaintenanceRules.DEFAULT_INTERVAL_KM);
        req.setAttribute("staffPage", "maintenance");
        req.setAttribute("staffTitle", "Bảo dưỡng và đăng kiểm xe");

        try {
            List<Map<String, Object>> dueSoon = dao.dueSoon(MaintenanceRules.DUE_SOON_KM);
            List<Map<String, Object>> inspectionDue = dao.inspectionDueSoon(MaintenanceRules.DUE_SOON_DAYS);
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

            req.setAttribute("records", dao.list(status.isEmpty() ? null : status, q));
            req.setAttribute("vehicles", dao.listVehicles());
            req.setAttribute("dueSoon", dueSoon);
            req.setAttribute("inspectionDue", inspectionDue);
            req.setAttribute("summary", summary);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không tải được dữ liệu bảo dưỡng. Vui lòng thử lại sau.");
        }
        req.getRequestDispatcher("/WEB-INF/views/staff/staff-maintenance.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String back = req.getContextPath() + "/staff/maintenance" + preservedQuery(req);

        if (!CsrfTokens.isValid(session, req.getParameter(CsrfTokens.PARAM))) {
            flash(session, "error", "Phiên biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
            resp.sendRedirect(back);
            return;
        }

        try {
            switch (trim(req.getParameter("action"))) {
                case "startAuto" -> {
                    int vehicleId = requireId(req, "vehicleId");
                    int nextDue = 0;
                    try {
                        nextDue = Integer.parseInt(trim(req.getParameter("nextDueOdo")));
                    } catch (Exception ignored) {}
                    int upcoming = dao.startAutoMaintenance(vehicleId, nextDue);
                    flash(session, "notice", "Nhân viên bãi đã đưa xe vào bảo dưỡng định kỳ chu kỳ 10.000 km. Xe chuyển sang trạng thái [Bảo dưỡng] và sẵn sàng để nghiệm thu sau khi hoàn tất." + upcomingWarning(upcoming));
                }
                case "start" -> {
                    int upcoming = dao.start(requireId(req, "maintenanceId"));
                    flash(session, "notice", "Xe đã chuyển sang trạng thái Bảo dưỡng (xưởng tiếp nhận)." + upcomingWarning(upcoming));
                }
                case "create" -> create(req, session);
                case "complete" -> complete(req, session);
                case "updateInspection" -> updateInspection(req, session);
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
        BigDecimal extraCost = BigDecimal.ZERO;
        try {
            String extraStr = trim(req.getParameter("extraCost"));
            if (!extraStr.isEmpty()) {
                extraCost = new BigDecimal(extraStr.replaceAll("[^0-9.]", ""));
            }
        } catch (Exception ignored) {}
        LocalDate serviceDate = MaintenanceRules.parseDate(req.getParameter("serviceDate"), "Ngày hoàn tất nghiệm thu");
        User user = (User) session.getAttribute("user");
        Integer staffId = (user != null) ? user.getUserId() : null;
        String invoiceImageUrl = null;
        try {
            Part filePart = req.getPart("invoicePhoto");
            if (filePart != null && filePart.getSize() > 0) {
                String realAppPath = req.getServletContext().getRealPath("");
                invoiceImageUrl = FileUploadUtil.saveFile(filePart, realAppPath, "maintenance");
            }
        } catch (Exception ignored) {}
        String staffNote = trim(req.getParameter("staffNote"));
        boolean released = dao.complete(id, actualOdo, cost, extraCost, serviceDate, nextDue, staffId, invoiceImageUrl, staffNote);
        flash(session, "notice", "✓ Nhân viên bãi đã nghiệm thu kỹ thuật thành công! Chi phí " 
                + String.format("%,d", cost.longValue()) + " đ đã được gửi vào báo cáo của Quản lý." + (released
                ? " Xe đã khôi phục trạng thái Sẵn sàng (Available) để đón khách."
                : " Xe vẫn còn hạng mục bảo dưỡng khác đang thực hiện."));
    }

    private void updateInspection(HttpServletRequest req, HttpSession session) throws Exception {
        int vehicleId = requireId(req, "vehicleId");
        LocalDate newInspectionDate = MaintenanceRules.parseDate(req.getParameter("newInspectionDate"), "Hạn đăng kiểm mới");
        if (newInspectionDate.isBefore(LocalDate.now())) {
            throw new IllegalArgumentException("Hạn đăng kiểm mới phải từ ngày hôm nay trở đi.");
        }
        BigDecimal cost = MaintenanceRules.parseCost(req.getParameter("cost"));
        String note = trim(req.getParameter("note"));
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        Integer staffId = (user != null) ? user.getUserId() : null;
        String invoiceImageUrl = null;
        try {
            Part filePart = req.getPart("inspectionInvoicePhoto");
            if (filePart != null && filePart.getSize() > 0) {
                String realAppPath = req.getServletContext().getRealPath("");
                invoiceImageUrl = FileUploadUtil.saveFile(filePart, realAppPath, "maintenance");
            }
        } catch (Exception ignored) {}
        dao.updateInspectionDate(vehicleId, newInspectionDate, cost, note, staffId, invoiceImageUrl);
        flash(session, "notice", "✓ Đã cập nhật hạn đăng kiểm mới đến ngày " 
                + newInspectionDate.getDayOfMonth() + "/" + newInspectionDate.getMonthValue() + "/" + newInspectionDate.getYear() 
                + " và tự động ghi nhận chi phí vào báo cáo bảo dưỡng kỹ thuật.");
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

    private static String preservedQuery(HttpServletRequest req) {
        StringBuilder sb = new StringBuilder();
        for (String key : new String[]{"status", "q"}) {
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
