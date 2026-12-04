package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.IncidentDamageDAO;
import com.swp391.acrs.dao.IncidentImageDAO;
import com.swp391.acrs.dao.VehicleDAO;

import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.IncidentDamageCase;
import com.swp391.acrs.model.IncidentImage;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.VehicleDTO;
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
import java.util.ArrayList;
import java.util.List;

/**
 * URL Mapping: /manager/incidents, /manager/incident/detail
 * Chức năng: Quản lý tiếp nhận và thẩm định sự cố va quẹt do khách hàng báo: duyệt chi phí đền bù thiệt hại (ApprovedRepairCost), điều phối xe đi gara sửa chữa.
 * Phương thức: doGet (danh sách/chi tiết sự cố), doPost (duyệt số tiền khách bồi thường, chuyển xe đi bảo dưỡng).
 * DAO & Tables: IncidentDamageDAO -> Bảng IncidentDamageCases, IncidentImages, Bookings, Vehicles.
 */

@WebServlet(name = "DamageCaseServlet", urlPatterns = { "/manager/incidents", "/damage-case" })
@MultipartConfig(
        fileSizeThreshold = 10 * 1024 * 1024,
        maxFileSize = 20 * 1024 * 1024,
        maxRequestSize = 50 * 1024 * 1024
)
public class DamageCaseServlet extends HttpServlet {

    private final IncidentDamageDAO incidentDamageDAO = new IncidentDamageDAO();
    private final IncidentImageDAO incidentImageDAO = new IncidentImageDAO();
    private final BookingDAO bookingDAO = new BookingDAO();
    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        HttpSession session = request.getSession(false);
        User currentUser = session == null ? null : (User) session.getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        if (session != null) {
            String success = (String) session.getAttribute("successMessage");
            String error = (String) session.getAttribute("errorMessage");
            if (success != null) {
                request.setAttribute("successMessage", success);
                session.removeAttribute("successMessage");
            }
            if (error != null) {
                request.setAttribute("errorMessage", error);
                session.removeAttribute("errorMessage");
            }
        }

        String action = request.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            action = "list";
        }

        switch (action) {
            case "detail":
                showCaseDetail(request, response);
                break;
            case "list":
            default:
                showCaseList(request, response);
                break;
        }
    }

    private void showCaseList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String status = request.getParameter("status");
        String bookingCode = request.getParameter("bookingCode");
        List<IncidentDamageCase> cases;

        if ((bookingCode != null && !bookingCode.trim().isEmpty())
                || (status != null && !status.trim().isEmpty())) {
            cases = incidentDamageDAO.searchCases(status, bookingCode);
        } else {
            cases = incidentDamageDAO.getAllCases();
        }

        request.setAttribute("damageCases", cases);
        request.setAttribute("selectedStatus", status != null ? status.trim() : "");
        request.setAttribute("bookingCode", bookingCode != null ? bookingCode.trim() : "");
        request.getRequestDispatcher("/views/manager-incidents.jsp").forward(request, response);
    }

    private void showCaseDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String caseIdStr = request.getParameter("caseId");
        int caseId = 0;
        if (caseIdStr != null && !caseIdStr.trim().isEmpty()) {
            try {
                caseId = Integer.parseInt(caseIdStr.trim());
            } catch (Exception e) {
                caseId = 0;
            }
        }

        IncidentDamageCase damageCase = null;
        if (caseId > 0) {
            damageCase = incidentDamageDAO.getCaseById(caseId);
        } else {
            List<IncidentDamageCase> all = incidentDamageDAO.getAllCases();
            if (all != null && !all.isEmpty()) {
                damageCase = all.get(0);
                caseId = damageCase.getCaseId();
            }
        }

        List<IncidentImage> incidentImages = (damageCase != null) ? incidentImageDAO.getImagesByCaseId(caseId)
                : new ArrayList<>();

        Booking booking = null;
        VehicleDTO vehicle = null;
        User customer = null;

        if (damageCase != null) {
            int bookingId = damageCase.getBookingId();
            booking = bookingDAO.getBookingById(bookingId);
            if (booking != null) {
                vehicle = vehicleDAO.getVehicleById(booking.getVehicleId());
                customer = customerProfileDAO.getUserByCustomerId(booking.getCustomerId());
            }
        }

        request.setAttribute("damageCase", damageCase);
        request.setAttribute("incidentImages", incidentImages);
        request.setAttribute("booking", booking);
        request.setAttribute("vehicle", vehicle);
        request.setAttribute("customer", customer);

        request.getRequestDispatcher("/views/manager-incident-detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User currentManager = session == null ? null : (User) session.getAttribute("user");
        if (currentManager == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (currentManager.getRoleId() != 2 && currentManager.getRoleId() != 1) {
            session.setAttribute("errorMessage", "Chỉ tài khoản Quản lý (Manager) mới có quyền phê duyệt hồ sơ tổn thất.");
            String caseIdParam = request.getParameter("caseId");
            if (caseIdParam != null && !caseIdParam.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/manager/incidents?action=detail&caseId=" + caseIdParam.trim());
            } else {
                response.sendRedirect(request.getContextPath() + "/manager/incidents?action=list");
            }
            return;
        }
        int managerId = currentManager.getUserId();

        String action = request.getParameter("action");
        if ("review_decision".equalsIgnoreCase(action)) {
            int caseId;
            try {
                caseId = Integer.parseInt(request.getParameter("caseId"));
            } catch (NumberFormatException exception) {
                session.setAttribute("errorMessage", "Mã hồ sơ sự cố không hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/manager/incidents?action=list");
                return;
            }
            String newStatus = request.getParameter("newStatus");
            if (newStatus == null || newStatus.trim().isEmpty()) {
                newStatus = "ManagerApproved";
            }
            String managerNote = request.getParameter("managerNote");

            if (!"ManagerApproved".equals(newStatus) && !"Rejected".equals(newStatus)) {
                session.setAttribute("errorMessage", "Quyết định xử lý không hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/manager/incidents?action=detail&caseId=" + caseId);
                return;
            }

            BigDecimal approvedCost = BigDecimal.ZERO;
            String costStr = request.getParameter("approvedRepairCost");
            if (costStr != null && !costStr.trim().isEmpty()) {
                try {
                    String cleaned = costStr.trim().replaceAll("[^0-9.]", "");
                    if (!cleaned.isEmpty()) {
                        approvedCost = new BigDecimal(cleaned);
                    }
                } catch (Exception ignored) {}
            }
            if ("Rejected".equals(newStatus)) {
                approvedCost = BigDecimal.ZERO;
            }

            boolean escalateSection2 = "true".equalsIgnoreCase(request.getParameter("escalateSection2"))
                    || "1".equalsIgnoreCase(request.getParameter("escalateSection2"))
                    || "on".equalsIgnoreCase(request.getParameter("escalateSection2"));
            String resolutionNote = request.getParameter("resolutionNote");
            String invoicePhotoUrl = null;
            String repairedPhotoUrl = null;
            try {
                String realPath = request.getServletContext().getRealPath("");
                Part invoicePart = request.getPart("garaInvoiceFile");
                if (invoicePart != null && invoicePart.getSize() > 0) {
                    invoicePhotoUrl = FileUploadUtil.saveFile(invoicePart, realPath, "incidents");
                }
                Part repairedPart = request.getPart("repairedPhotoFile");
                if (repairedPart != null && repairedPart.getSize() > 0) {
                    repairedPhotoUrl = FileUploadUtil.saveFile(repairedPart, realPath, "incidents");
                }
            } catch (Exception ignored) {}

            String resolutionType = (escalateSection2 || invoicePhotoUrl != null || approvedCost.compareTo(BigDecimal.ZERO) > 0)
                    ? "ManagerAssisted" : null;

            boolean updated = incidentDamageDAO.reviewAndEscalateDamage(caseId, managerId, approvedCost, newStatus,
                    managerNote, resolutionType, resolutionNote, invoicePhotoUrl, repairedPhotoUrl);

            if (updated) {
                if ("Rejected".equals(newStatus)) {
                    request.getSession().setAttribute("successMessage",
                            "Đã từ chối / bác bỏ hồ sơ sự cố #CASE-" + caseId + " (Không tính phí khách hàng).");
                } else if (approvedCost.compareTo(BigDecimal.ZERO) > 0) {
                    request.getSession().setAttribute("successMessage",
                            "Đã duyệt hồ sơ sự cố #CASE-" + caseId + " với mức bồi thường: "
                            + String.format("%,d", approvedCost.longValue()) + " VNĐ!");
                } else {
                    request.getSession().setAttribute("successMessage",
                            "Đã ghi nhận sự cố #CASE-" + caseId + " thành công!");
                }

                // Tự động chuyển hướng về phần Quyết toán & Đóng hợp đồng (/complete-contract)
                IncidentDamageCase currentCase = incidentDamageDAO.getCaseById(caseId);
                Booking booking = null;
                if (currentCase != null) {
                    booking = bookingDAO.getBookingById(currentCase.getBookingId());
                }
                if (booking != null && booking.getBookingCode() != null) {
                    response.sendRedirect(request.getContextPath() + "/complete-contract?bookingCode=" + booking.getBookingCode() + "&autoOpen=true");
                } else {
                    response.sendRedirect(request.getContextPath() + "/complete-contract");
                }
                return;
            } else {
                request.getSession().setAttribute("errorMessage", "Không thể cập nhật quyết định xử lý sự cố!");
                response.sendRedirect(request.getContextPath() + "/manager/incidents?action=detail&caseId=" + caseId);
                return;
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/manager/incidents?action=list");
        }
    }
}
