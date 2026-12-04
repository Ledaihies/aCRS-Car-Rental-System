package com.swp391.acrs.controller;

import com.swp391.acrs.dao.DailyLotInspectionDAO;
import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.DailyLotInspection;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.VehicleDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.math.BigDecimal;
import java.util.Map;
import java.util.List;

/**
 * URL Mapping: /staff/lot-inspection
 * Chức năng: Kiểm tra xe lưu bãi định kỳ cuối ngày (Lot Inspection): kiểm tra ắc quy, bụi bẩn, áp suất lốp của các xe đậu lâu trong bãi.
 * Phương thức: doGet (danh sách xe cần kiểm), doPost (lưu kết quả kiểm tra bãi).
 * DAO & Tables: LotInspectionDAO -> Bảng DailyLotInspections, DailyLotInspectionImages.
 */


@WebServlet(name = "StaffLotInspectionServlet", urlPatterns = {"/staff/lot-inspections", "/staff/lot-inspections/inspect"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, maxFileSize = 1024 * 1024 * 10, maxRequestSize = 1024 * 1024 * 50)
public class StaffLotInspectionServlet extends HttpServlet {

    private final DailyLotInspectionDAO lotDAO = new DailyLotInspectionDAO();
    private final VehicleDAO vehicleDAO = new VehicleDAO();

    @SuppressWarnings("unused")
    private boolean isEveningShift(User user, HttpSession session) {
        if (user == null) return false;
        if ("Ca tối".equalsIgnoreCase(user.getWorkShift())) return true;
        if (session != null) {
            Object ws = session.getAttribute("workShift");
            if (ws != null && "Ca tối".equalsIgnoreCase(ws.toString())) return true;
        }
        return user.getFullName() != null && user.getFullName().toLowerCase().contains("ca tối");
    }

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
        // Role 3 = Staff, Role 2 = Manager, Role 1 = Admin
        if (user.getRoleId() != 3 && user.getRoleId() != 2 && user.getRoleId() != 1) {
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

        String action = req.getServletPath();

        try {
            List<VehicleDTO> allVehicles = lotDAO.getAvailableVehiclesForInspection();

            if ("/staff/lot-inspections/inspect".equals(action)) {
                String vehicleIdStr = req.getParameter("vehicleId");
                if (vehicleIdStr != null && !vehicleIdStr.isEmpty()) {
                    int vehicleId = Integer.parseInt(vehicleIdStr);
                    VehicleDTO v = allVehicles.stream()
                            .filter(x -> x.getVehicleId() == vehicleId)
                            .findFirst()
                            .orElse(null);

                    if (v == null) {
                        v = vehicleDAO.getVehicleById(vehicleId);
                    }

                    req.setAttribute("vehicle", v);
                    req.setAttribute("staffPage", "lot-inspections");
                    req.getRequestDispatcher("/WEB-INF/views/staff/lot-inspection-form.jsp").forward(req, resp);
                    return;
                }
            }

            // Calculate Metrics
            int totalInLot = allVehicles.size();
            int stagnantCount = 0;
            int urgentCount = 0;
            int safeCount = 0;

            for (VehicleDTO v : allVehicles) {
                if (v.getDaysInLot() > 14) {
                    urgentCount++;
                    stagnantCount++;
                } else if (v.getDaysInLot() >= 7) {
                    stagnantCount++;
                } else {
                    safeCount++;
                }
            }

            // Filter parameter: all (default if no stagnant cars), stagnant (>= 7 days), urgent (> 14 days), safe (< 7 days)
            String filter = req.getParameter("filter");
            if (filter == null || filter.trim().isEmpty()) {
                filter = "all"; // Mặc định hiển thị toàn bộ xe đang ở trạng thái Sẵn sàng (Available)
            }

            List<VehicleDTO> displayList = new ArrayList<>();
            if ("urgent".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() > 14) displayList.add(v);
                }
            } else if ("safe".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() < 7) displayList.add(v);
                }
            } else if ("stagnant".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() >= 7) displayList.add(v);
                }
            } else {
                filter = "all";
                displayList.addAll(allVehicles);
            }

            req.setAttribute("vehicles", displayList);
            req.setAttribute("allAvailableVehicles", allVehicles);
            req.setAttribute("filter", filter);
            req.setAttribute("totalInLot", totalInLot);
            req.setAttribute("stagnantCount", stagnantCount);
            req.setAttribute("urgentCount", urgentCount);
            req.setAttribute("safeCount", safeCount);
            req.setAttribute("staffPage", "lot-inspections");

            List<Map<String, Object>> pendingMaintenances = lotDAO.getPendingMaintenanceVehicles();
            req.setAttribute("pendingMaintenances", pendingMaintenances);

            req.getRequestDispatcher("/WEB-INF/views/staff/lot-inspections.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            req.setAttribute("staffPage", "lot-inspections");
            req.getRequestDispatcher("/WEB-INF/views/staff/lot-inspections.jsp").forward(req, resp);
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
        if (user.getRoleId() != 3 && user.getRoleId() != 2 && user.getRoleId() != 1) {
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

                String action = req.getParameter("action");
        if ("reportIncident".equals(action)) {
            try {
                int vehicleId = Integer.parseInt(req.getParameter("vehicleId"));
                String incidentType = req.getParameter("incidentType");
                String severity = req.getParameter("severity");
                String description = req.getParameter("description");

                int odoReading = 0;
                String odoStr = req.getParameter("odoReading");
                if (odoStr != null && !odoStr.trim().isEmpty()) {
                    odoReading = Integer.parseInt(odoStr.trim());
                }

                int fuelPercent = 100;
                String fuelStr = req.getParameter("fuelPercent");
                if (fuelStr != null && !fuelStr.trim().isEmpty()) {
                    fuelPercent = Integer.parseInt(fuelStr.trim());
                }

                DailyLotInspection insp = new DailyLotInspection();
                insp.setVehicleId(vehicleId);
                insp.setStaffId(user.getUserId());
                insp.setOdoReading(odoReading);
                insp.setFuelPercent(fuelPercent);
                insp.setExteriorCondition("Báo cáo sự cố bãi: " + incidentType);
                insp.setInteriorCondition("Ghi nhận tại bãi");
                insp.setIssuesNoted("[Sự cố phát hiện bất thường: " + incidentType + "] " + (description != null ? description.trim() : ""));

                // Upload inspection photos
                String uploadDir = getServletContext().getRealPath("/files");
                File uploadDirFile = new File(uploadDir);
                if (!uploadDirFile.exists()) uploadDirFile.mkdirs();

                List<String> imageUrls = new ArrayList<>();
                for (Part part : req.getParts()) {
                    if ("images".equals(part.getName()) && part.getSize() > 0) {
                        String fileName = "lot_incident_" + vehicleId + "_" + System.currentTimeMillis() + "_" + part.getSubmittedFileName();
                        part.write(uploadDir + File.separator + fileName);
                        imageUrls.add(fileName);
                    }
                }

                boolean isMaintenance = !"warning".equalsIgnoreCase(severity);
                String maintType = "Sự cố bãi: " + incidentType;

                lotDAO.submitInspection(insp, imageUrls, isMaintenance, maintType);

                VehicleDTO v = vehicleDAO.getVehicleById(vehicleId);
                String plate = (v != null && v.getLicensePlate() != null) ? v.getLicensePlate() : ("ID #" + vehicleId);

                if (isMaintenance) {
                    session.setAttribute("warningMessage", "⚠️ Đã ghi nhận báo cáo sự cố cho xe " + plate + " (" + incidentType + ")! Xe đã tự động chuyển sang trạng thái [Bảo dưỡng (Maintenance)], lập phiếu sửa chữa và KHÓA KHỎI HỆ THỐNG ĐẶT XE của khách hàng.");
                } else {
                    session.setAttribute("successMessage", "✓ Đã ghi nhận báo cáo sự cố theo dõi cho xe " + plate + " thành công.");
                }

                resp.sendRedirect(req.getContextPath() + "/staff/lot-inspections");
                return;
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("errorMessage", "Lỗi khi báo cáo sự cố: " + e.getMessage());
                resp.sendRedirect(req.getContextPath() + "/staff/lot-inspections");
                return;
            }
        }

        if ("completeMaintenance".equals(action)) {
            try {
                int vehicleId = Integer.parseInt(req.getParameter("vehicleId"));
                String maintenanceIdStr = req.getParameter("maintenanceId");
                Integer maintenanceId = (maintenanceIdStr != null && !maintenanceIdStr.trim().isEmpty() && !maintenanceIdStr.equals("0")) 
                                        ? Integer.parseInt(maintenanceIdStr.trim()) : null;

                int actualOdo = 0;
                String odoStr = req.getParameter("actualOdo");
                if (odoStr != null && !odoStr.trim().isEmpty()) {
                    actualOdo = Integer.parseInt(odoStr.trim());
                }

                BigDecimal cost = BigDecimal.ZERO;
                String costStr = req.getParameter("cost");
                if (costStr != null && !costStr.trim().isEmpty()) {
                    cost = new BigDecimal(costStr.replaceAll("[^0-9.]", ""));
                }

                String staffNote = req.getParameter("staffNote");
                if (staffNote == null || staffNote.trim().isEmpty()) {
                    staffNote = req.getParameter("managerNote");
                }

                // Nhân viên (Staff) tiến hành nghiệm thu & mở xe về trạng thái Available
                lotDAO.completeInspectionMaintenance(vehicleId, maintenanceId, actualOdo, cost, staffNote);

                VehicleDTO v = vehicleDAO.getVehicleById(vehicleId);
                String plate = (v != null && v.getLicensePlate() != null) ? v.getLicensePlate() : ("ID #" + vehicleId);

                session.setAttribute("successMessage", "✓ Nhân viên bãi đã nghiệm thu kỹ thuật và mở lại trạng thái [Sẵn sàng (Available)] cho xe " + plate + " thành công! Xe đã có thể đón khách thuê ngay.");
                resp.sendRedirect(req.getContextPath() + "/staff/lot-inspections");
                return;
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("errorMessage", "Lỗi khi nghiệm thu kỹ thuật: " + e.getMessage());
                resp.sendRedirect(req.getContextPath() + "/staff/lot-inspections");
                return;
            }
        }

        try {
            DailyLotInspection insp = new DailyLotInspection();
            insp.setVehicleId(Integer.parseInt(req.getParameter("vehicleId")));
            insp.setStaffId(user.getUserId());
            insp.setOdoReading(Integer.parseInt(req.getParameter("odoReading")));
            insp.setFuelPercent(Integer.parseInt(req.getParameter("fuelPercent")));
            insp.setExteriorCondition(req.getParameter("exteriorCondition"));
            insp.setInteriorCondition(req.getParameter("interiorCondition"));
            
            // Build issues and maintenance notes
            String tireStatus = req.getParameter("tireStatus");
            String batteryStatus = req.getParameter("batteryStatus");
            String generalNotes = req.getParameter("issuesNoted");

            StringBuilder sb = new StringBuilder();
            if (batteryStatus != null && !batteryStatus.isBlank()) {
                sb.append("[Ắc quy/Pin: ").append(batteryStatus).append("] ");
            }
            if (tireStatus != null && !tireStatus.isBlank()) {
                sb.append("[Áp suất lốp: ").append(tireStatus).append("] ");
            }
            if (generalNotes != null && !generalNotes.isBlank()) {
                sb.append(generalNotes.trim());
            }
            insp.setIssuesNoted(sb.toString().trim());

            // Upload inspection photos
            String uploadDir = getServletContext().getRealPath("/files");
            File uploadDirFile = new File(uploadDir);
            if (!uploadDirFile.exists()) uploadDirFile.mkdirs();

            List<String> imageUrls = new ArrayList<>();
            for (Part part : req.getParts()) {
                if ("images".equals(part.getName()) && part.getSize() > 0) {
                    String fileName = "stagnant_" + insp.getVehicleId() + "_" + System.currentTimeMillis() + "_" + part.getSubmittedFileName();
                    part.write(uploadDir + File.separator + fileName);
                    imageUrls.add(fileName);
                }
            }

            // Kiểm tra kết luận tình trạng xe sau kiểm tra (Sẵn sàng hoặc Phát hiện sự cố)
            String overallStatus = req.getParameter("overallStatus");
            String incidentType = req.getParameter("incidentType");

            boolean isDeadBattery = batteryStatus != null && (
                batteryStatus.toLowerCase().contains("chết bình") ||
                batteryStatus.toLowerCase().contains("cần thay") ||
                batteryStatus.toLowerCase().contains("hỏng")
            );

            boolean hasIssue = "ISSUE".equalsIgnoreCase(overallStatus) || isDeadBattery;

            String maintType = (incidentType != null && !incidentType.isBlank())
                    ? ("Sự cố kiểm tra bãi: " + incidentType.trim())
                    : (isDeadBattery ? "Sự cố bãi / Thay thế bình ắc quy 12V" : "Sự cố phát hiện khi kiểm tra xe bãi");

            // Lưu biên bản kiểm tra & đồng bộ ODO/nhiên liệu & chuyển sang Maintenance nếu có sự cố
            lotDAO.submitInspection(insp, imageUrls, hasIssue, maintType);

            VehicleDTO inspectedVehicle = vehicleDAO.getVehicleById(insp.getVehicleId());
            String plate = (inspectedVehicle != null && inspectedVehicle.getLicensePlate() != null) ? inspectedVehicle.getLicensePlate() : ("ID #" + insp.getVehicleId());

            if (hasIssue) {
                session.setAttribute("warningMessage", "⚠️ Xe " + plate + " phát hiện sự cố: Hệ thống đã tự động chuyển trạng thái sang [Bảo dưỡng (Maintenance)], lập phiếu kỹ thuật xưởng và KHÓA XE khỏi hệ thống đặt xe của khách hàng!");
            } else {
                session.setAttribute("successMessage", "✓ Đã lưu biên bản kiểm tra & chăm sóc xe " + plate + " thành công. Xe đạt chuẩn an toàn và tiếp tục ở trạng thái [Sẵn sàng (Available)] phục vụ khách hàng.");
            }
            resp.sendRedirect(req.getContextPath() + "/staff/lot-inspections");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "Lỗi khi lưu biên bản kiểm tra: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/staff/lot-inspections");
        }
    }
}
