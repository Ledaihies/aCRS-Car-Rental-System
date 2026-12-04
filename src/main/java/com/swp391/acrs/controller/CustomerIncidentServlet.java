package com.swp391.acrs.controller;

import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.IncidentDamageDAO;
import com.swp391.acrs.dao.IncidentImageDAO;
import com.swp391.acrs.model.CustomerBookingOption;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.IncidentDamageCase;
import com.swp391.acrs.model.User;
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
import java.util.Collection;
import java.util.List;

/**
 * URL Mapping: /customer/incident/report, /customer/incident/history
 * Chức năng: Khách hàng báo cáo sự cố hư hại / tai nạn / va quẹt xe trên đường, tải ảnh hiện trường và theo dõi tiến độ thẩm định của Manager.
 * Phương thức: doGet (form báo cáo / lịch sử), doPost (gửi sự cố).
 * DAO & Tables: IncidentDamageDAO -> Bảng IncidentDamageCases, IncidentImages, Bookings.
 */


@WebServlet(name = "CustomerIncidentServlet", urlPatterns = {
        "/customer/incident-report",
        "/customer/incident-resolve",
        "/customer/incident-history"
})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 30,      // 30MB
        maxRequestSize = 1024 * 1024 * 300    // 300MB
)
public class CustomerIncidentServlet extends HttpServlet {

    private final IncidentDamageDAO incidentDamageDAO = new IncidentDamageDAO();
    private final IncidentImageDAO incidentImageDAO = new IncidentImageDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        //kiểm tra đăng nhập phân quyền người dùng
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        int customerId = (profile != null) ? profile.getCustomerId() : 0;

        String servletPath = request.getServletPath();
        if ("/customer/incident-resolve".equals(servletPath)) {
            showResolvePage(request, response, customerId);
        } else if ("/customer/incident-history".equals(servletPath)) {
            showHistoryPage(request, response, customerId);
        } else {
            showReportPage(request, response, customerId);
        }
    }

    //trang tạo báo cáo sự cố
    private void showReportPage(HttpServletRequest request, HttpServletResponse response, int customerId)
            throws ServletException, IOException {
        List<CustomerBookingOption> bookingOptions = incidentDamageDAO.getCustomerActiveBookings(customerId);
        request.setAttribute("bookingOptions", bookingOptions);
        request.getRequestDispatcher("/views/customer-incident-report.jsp").forward(request, response);
    }
    //trang bổ sung hóa đơn và minh chứng sửa chữa
    private void showResolvePage(HttpServletRequest request, HttpServletResponse response, int customerId)
            throws ServletException, IOException {
        String caseIdParam = request.getParameter("caseId");
        int caseId = 0;
        try {
            if (caseIdParam != null) {
                caseId = Integer.parseInt(caseIdParam.trim());
            }
        } catch (NumberFormatException ignored) {}

        if (caseId <= 0 || customerId <= 0 || !incidentDamageDAO.isCaseOwnedByCustomer(caseId, customerId)) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy hồ sơ sự cố yêu cầu hoặc bạn không có quyền truy cập.");
            response.sendRedirect(request.getContextPath() + "/customer/incident-history");
            return;
        }
        //Lấy sự cố từ db
        IncidentDamageCase damageCase = incidentDamageDAO.getCaseById(caseId);
        if (damageCase == null) {
            request.getSession().setAttribute("errorMessage", "Không tìm thấy hồ sơ sự cố yêu cầu.");
            response.sendRedirect(request.getContextPath() + "/customer/incident-history");
            return;
        }

        request.setAttribute("damageCase", damageCase);
        request.getRequestDispatcher("/views/customer-incident-resolve.jsp").forward(request, response);
    }
   //xem lịch sử sự cố
    private void showHistoryPage(HttpServletRequest request, HttpServletResponse response, int customerId)
            throws ServletException, IOException {
        List<IncidentDamageCase> cases = incidentDamageDAO.getCustomerCases(customerId);
        if (cases != null) {
            for (IncidentDamageCase c : cases) {
                c.setImages(incidentImageDAO.getImagesByCaseId(c.getCaseId()));
            }
        }
        request.setAttribute("incidentCases", cases);
        request.getRequestDispatcher("/views/customer-incident-history.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        int customerId = (profile != null) ? profile.getCustomerId() : 0;

        String servletPath = request.getServletPath();
        if ("/customer/incident-resolve".equals(servletPath)) {
            handleResolveSubmit(request, response, customerId);
        } else {
            handleReportSubmit(request, response, customerId);
        }
    }
    // xử lý tạo báo cáo sự cố mới
    private void handleReportSubmit(HttpServletRequest request, HttpServletResponse response, int customerId)
            throws ServletException, IOException {
        //thu thập dữ liệu từ jsp
        String bookingIdStr = request.getParameter("bookingId");
        String incidentType = request.getParameter("incidentType");
        String resolutionType = request.getParameter("resolutionType");
        String description = request.getParameter("description");
        //kiểm tra dữ liệu bắt buộc
        if (bookingIdStr == null || bookingIdStr.trim().isEmpty() ||
            incidentType == null || incidentType.trim().isEmpty() ||
            description == null || description.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Vui lòng nhập đầy đủ các thông tin bắt buộc (*)");
            showReportPage(request, response, customerId);
            return;
        }

        int bookingId;
        try {
            bookingId = Integer.parseInt(bookingIdStr.trim());
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Đơn đặt xe không hợp lệ.");
            showReportPage(request, response, customerId);
            return;
        }


        //trả về list các xe mà khách đang thuê
        List<CustomerBookingOption> activeBookings = incidentDamageDAO.getCustomerActiveBookings(customerId);
        boolean isValidActiveBooking = false;
        //kiểm tra danh sách xác định booking hợp lệ
        for (CustomerBookingOption opt : activeBookings) {
            if (opt.getBookingId() == bookingId) {
                isValidActiveBooking = true;
                break;
            }
        }
        //nếu k nằm trong danh sách xe đag thuê thì báo lỗi
        if (!isValidActiveBooking) {
            request.setAttribute("errorMessage", "Bạn chỉ có thể báo cáo sự cố cho chuyến xe đang trong thời gian thuê (trạng thái Đang thuê).");
            showReportPage(request, response, customerId);
            return;
        }
        //tạo bảng ghi sự cố
        if (resolutionType == null || resolutionType.trim().isEmpty()) {
            resolutionType = "SelfResolved";          //mặc định đầu tiên là khách tự giải quyết
        }

        IncidentDamageCase c = new IncidentDamageCase();
        c.setBookingId(bookingId);
        c.setIncidentType(incidentType.trim());
        c.setDescription(description.trim());
        c.setResolutionType(resolutionType.trim());
        c.setStatus("Pending");

        int caseId = incidentDamageDAO.createCustomerReport(c);
        if (caseId <= 0) {
            request.setAttribute("errorMessage", "Không thể gửi báo cáo sự cố lúc này. Vui lòng thử lại!");
            showReportPage(request, response, customerId);
            return;
        }

        // lưu các ảnh sự cố ở hiện trường
        String realAppPath = request.getServletContext().getRealPath("");
        try {
            Collection<Part> parts = request.getParts();
            int photoIndex = 1;
            for (Part part : parts) {
                if ("scenePhotos".equals(part.getName()) && part.getSize() > 0) {
                    String photoUrl = FileUploadUtil.saveFile(part, realAppPath, "incidents");
                    if (photoUrl != null) {
                        incidentImageDAO.saveImage(caseId, photoUrl, "Ảnh hiện trường sự cố #" + photoIndex);
                        photoIndex++;
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
       //điều hướng thông minh phương án giải quyết
        HttpSession session = request.getSession();
        if ("SelfResolved".equalsIgnoreCase(resolutionType)) {
            session.setAttribute("successMessage", "Báo cáo sự cố đã ghi nhận! Vui lòng hoàn tất thông tin sửa chữa và hóa đơn minh chứng bên dưới.");
            response.sendRedirect(request.getContextPath() + "/customer/incident-resolve?caseId=" + caseId);
        } else {
            session.setAttribute("successMessage", "Báo cáo sự cố nghiêm trọng đã gửi thành công tới Quản lý xe.");
            response.sendRedirect(request.getContextPath() + "/customer/incident-history");
        }
    }
    // cập nhật minh chứng sau sửa chữa và hóa đơn gara
    private void handleResolveSubmit(HttpServletRequest request, HttpServletResponse response, int customerId)
            throws ServletException, IOException {
        String caseIdStr = request.getParameter("caseId");
        String resolutionNote = request.getParameter("resolutionNote");

        int caseId = 0;
        try {
            if (caseIdStr != null) {
                caseId = Integer.parseInt(caseIdStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        if (caseId <= 0 || customerId <= 0 || !incidentDamageDAO.isCaseOwnedByCustomer(caseId, customerId)) {
            request.getSession().setAttribute("errorMessage", "Bạn không có quyền cập nhật hồ sơ sự cố này.");
            response.sendRedirect(request.getContextPath() + "/customer/incident-history");
            return;
        }

        String realAppPath = request.getServletContext().getRealPath("");
        String repairedPhotoUrl = null;
        String invoicePhotoUrl = null;

        try {
            //tải ảnh xe
            Part repairedPart = request.getPart("repairedPhoto");
            if (repairedPart != null && repairedPart.getSize() > 0) {
                repairedPhotoUrl = FileUploadUtil.saveFile(repairedPart, realAppPath, "incidents");
                if (repairedPhotoUrl != null) {
                    incidentImageDAO.saveImage(caseId, repairedPhotoUrl, "Minh chứng xe sau khi khắc phục/sửa chữa");
                }
            }
            // tải ảnh hóa đơn
            Part invoicePart = request.getPart("invoicePhoto");
            if (invoicePart != null && invoicePart.getSize() > 0) {
                invoicePhotoUrl = FileUploadUtil.saveFile(invoicePart, realAppPath, "incidents");
                if (invoicePhotoUrl != null) {
                    incidentImageDAO.saveImage(caseId, invoicePhotoUrl, "Hóa đơn / Biên lai chi phí sửa chữa Gara");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        incidentDamageDAO.updateSelfResolutionProof(caseId, resolutionNote, repairedPhotoUrl, invoicePhotoUrl);

        HttpSession session = request.getSession();
        session.setAttribute("successMessage", "Cập nhật kết quả sửa chữa và hóa đơn thành công! Quản lý sẽ kiểm tra hồ sơ sự cố.");
        response.sendRedirect(request.getContextPath() + "/customer/incident-history");
    }
}
