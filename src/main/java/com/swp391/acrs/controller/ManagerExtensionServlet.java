package com.swp391.acrs.controller;

import com.swp391.acrs.dao.RentalExtensionDAO;
import com.swp391.acrs.model.RentalExtension;
import com.swp391.acrs.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
/**
 * URL Mapping: /manager/extensions
 * Chức năng: Quản lý xem xét, phê duyệt hoặc từ chối các yêu cầu xin gia hạn thuê xe phức tạp của khách hàng.
 * Phương thức: doGet, doPost.
 * DAO & Tables: RentalExtensionDAO -> Bảng RentalExtensions, Bookings.
 */


@WebServlet(name = "ManagerExtensionServlet", urlPatterns = { "/manager/extensions" })
public class ManagerExtensionServlet extends HttpServlet {

    private final RentalExtensionDAO rentalExtensionDAO = new RentalExtensionDAO();

    @Override
    //xác thực phân quyền người dùng
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Role 2 is Manager, Role 1 is Admin
        if (user.getRoleId() != 2 && user.getRoleId() != 1) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }
       // filter và lọc
        String statusFilter = request.getParameter("status");
        if (statusFilter == null || statusFilter.trim().isEmpty()) {
            statusFilter = "all";
        }

        String keyword = request.getParameter("keyword");
        if (keyword != null) {
            keyword = keyword.trim();
        }

        List<RentalExtension> extensions = rentalExtensionDAO.getAllExtensions(statusFilter, keyword);

        // Fetch all extensions without filter to calculate global dashboard statistics
        List<RentalExtension> allExts = rentalExtensionDAO.getAllExtensions("all", null);
        //tổng lượt xe gia hạn từ trc đến nay
        int totalExtensions = allExts.size();
        //xe đang trong qúa trình gia hạn
        long inProgressCount = allExts.stream().filter(e -> "InProgress".equalsIgnoreCase(e.getBookingStatus())).count();
        //xe đã hoàn tất
        long completedCount = allExts.stream().filter(e -> "Completed".equalsIgnoreCase(e.getBookingStatus()) || "Returned".equalsIgnoreCase(e.getBookingStatus())).count();
        //tổng tiền phụ thu và giờ thuê thêm
        java.math.BigDecimal totalExtraAmount = java.math.BigDecimal.ZERO;
        int totalExtraHours = 0;
        for (RentalExtension e : allExts) {
            if ("Approved".equalsIgnoreCase(e.getStatus())) {
                if (e.getExtraAmount() != null) {
                    totalExtraAmount = totalExtraAmount.add(e.getExtraAmount());
                }
                totalExtraHours += e.getExtraHours();
            }
        }
        //gắn toàn bộ danh sách và số liệu vào request attributes
        request.setAttribute("extensions", extensions);
        request.setAttribute("currentStatus", statusFilter);
        request.setAttribute("keyword", keyword);
        request.setAttribute("totalExtensions", totalExtensions);
        request.setAttribute("inProgressCount", inProgressCount);
        request.setAttribute("completedCount", completedCount);
        request.setAttribute("totalExtraAmount", totalExtraAmount);
        request.setAttribute("totalExtraHours", totalExtraHours);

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

        request.getRequestDispatcher("/views/manager-extensions.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null || (user.getRoleId() != 2 && user.getRoleId() != 1)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
       // thu nhập và xác thực tham số
        String action = request.getParameter("action");
        String extensionIdStr = request.getParameter("extensionId");
        String managerNote = request.getParameter("managerNote");

        int extensionId = 0;
        try {
            if (extensionIdStr != null) {
                extensionId = Integer.parseInt(extensionIdStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        if (extensionId <= 0) {
            if (session != null) session.setAttribute("errorMessage", "Yêu cầu gia hạn không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/manager/extensions");
            return;
        }

        if (managerNote != null && managerNote.trim().length() > 1000) {
            if (session != null) session.setAttribute("errorMessage", "Ghi chú của Manager tối đa 1000 ký tự.");
            response.sendRedirect(request.getContextPath() + "/manager/extensions");
            return;
        }
        //kích hoạt cập nhật
        String decision = "approve".equalsIgnoreCase(action) ? "Approved" : "Rejected";
        boolean success = rentalExtensionDAO.reviewExtension(extensionId, user.getUserId(), decision, managerNote != null ? managerNote.trim() : "");
       // thiết lập thông báo phản hồi
        if (session != null) {
            if (success) {
                if ("Approved".equalsIgnoreCase(decision)) {
                    session.setAttribute("successMessage", "Đã phê duyệt gia hạn thêm cho hồ sơ #" + extensionId 
                            + ". Thời gian trả xe đã được cập nhật thành công, phí phát sinh sẽ được khấu trừ vào tiền cọc khi trả xe.");
                } else {
                    session.setAttribute("successMessage", "Đã từ chối yêu cầu gia hạn thuê xe #" + extensionId + ".");
                }
            } else {
                RentalExtension extCheck = rentalExtensionDAO.getExtensionById(extensionId);
                java.sql.Date inspDate = (extCheck != null) ? rentalExtensionDAO.getVehicleInspectionDateByBookingId(extCheck.getBookingId()) : null;
                if (inspDate != null && extCheck != null && !inspDate.toLocalDate().isAfter(new java.sql.Date(extCheck.getRequestedReturnDateTime().getTime()).toLocalDate())) {
                    session.setAttribute("errorMessage", "Không thể phê duyệt gia hạn: Xe đến/quá hạn đăng kiểm định kỳ vào ngày " + new java.text.SimpleDateFormat("dd/MM/yyyy").format(inspDate) + ". Phương tiện bắt buộc phải đưa đi kiểm định đúng hạn, không được phép gia hạn qua mốc này!");
                } else {
                    session.setAttribute("errorMessage", "Không thể xử lý yêu cầu gia hạn. Hồ sơ có thể đã được duyệt trước đó.");
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/manager/extensions");
    }
}
