package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.RentalExtensionDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.RentalExtension;
import com.swp391.acrs.model.RentalExtensionBookingOption;
import com.swp391.acrs.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

/**
 * URL Mapping: /customer/rental-extension
 * Chức năng: Khách hàng tự gửi yêu cầu gia hạn cuốc thuê xe. Hệ thống tự động kiểm tra xung đột lịch xe (getConflictingBooking), tự động duyệt nếu thỏa mãn và cập nhật ReturnDateTime mới vào bảng Bookings.
 * Phương thức: doGet (lịch sử gia hạn), doPost (gửi yêu cầu gia hạn).
 * DAO & Tables: RentalExtensionDAO, BookingDAO -> Bảng RentalExtensions, Bookings.
 */

@WebServlet(name = "CustomerExtensionServlet", urlPatterns = { "/customer/rental-extension" })
public class CustomerExtensionServlet extends HttpServlet {

    private final RentalExtensionDAO rentalExtensionDAO = new RentalExtensionDAO();
    private final BookingDAO bookingDAO = new BookingDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        //hiển thị trang gia hạn, kiểm tra đăng nhập
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        // lấy customerId của tài khoản
        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        int customerId = (profile != null) ? profile.getCustomerId() : 0;

        String action = request.getParameter("action");
        //hủy gia hạn, kèm action là cancel
        if ("cancel".equalsIgnoreCase(action) || "cancel_extension".equalsIgnoreCase(action)) {
            handleCancelExtension(request, response, customerId);
            return;
        }

        List<RentalExtensionBookingOption> activeRentals = rentalExtensionDAO.getCustomerActiveBookingOptions(customerId);
        List<RentalExtension> extensionHistory = rentalExtensionDAO.getCustomerExtensions(customerId);
//danh sách xe khách hàng đang thuê
        request.setAttribute("activeRentals", activeRentals);
        //lịch sử gia hạn trc đây
        request.setAttribute("extensionHistory", extensionHistory);

        // Flash message handling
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

        request.getRequestDispatcher("/views/customer-rental-extension.jsp").forward(request, response);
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
        // lấy id của khách để gia hạn đúng xe của mình
        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        int customerId = (profile != null) ? profile.getCustomerId() : 0;


        //đọc action đc gửi từ jsp là cancel
        String action = request.getParameter("action");
        if ("cancel".equalsIgnoreCase(action) || "cancel_extension".equalsIgnoreCase(action)) {
            handleCancelExtension(request, response, customerId);
            return;
        }
        // hệ thống đọc dữ liệu mà client gửi qua http post
        String bookingIdStr = request.getParameter("bookingId");
        String extensionUnit = request.getParameter("extensionUnit"); // "hours" or "days"
        String durationStr = request.getParameter("duration");
        String requestedTimeStr = request.getParameter("requestedReturnDateTime");
        String customerNote = request.getParameter("customerNote");



        if (bookingIdStr == null || bookingIdStr.trim().isEmpty()) {
            if (session != null) session.setAttribute("errorMessage", "Vui lòng chọn xe đang thuê.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        if (customerNote != null && customerNote.trim().length() > 500) {
            if (session != null) session.setAttribute("errorMessage", "Ghi chú gia hạn tối đa 500 ký tự.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }


        //id đc gửi từ UI là dạng chuỗi nên cần parse sang int
        int bookingId;
        try {
            bookingId = Integer.parseInt(bookingIdStr.trim());
        } catch (NumberFormatException e) {
            if (session != null) session.setAttribute("errorMessage", "Đơn đặt xe không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        //kiểm tra xem xe có đang ở trạng thái đang thuê hay k, nếu k thì k đc gia hạn
        Booking booking = bookingDAO.getBookingById(bookingId);
        if (booking == null || !"InProgress".equalsIgnoreCase(booking.getBookingStatus())) {
            if (session != null) session.setAttribute("errorMessage", "Đơn đặt xe không tồn tại hoặc đã kết thúc thuê.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        // Kiểm tra quyền sở hữu đơn đặt xe
        boolean isOwner = (customerId > 0 && booking.getCustomerId() == customerId);
        if (!isOwner) {
            if (session != null) session.setAttribute("errorMessage", "Bạn không có quyền thao tác trên đơn đặt xe này.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        Date currentReturn = booking.getReturnDateTime();
        if (currentReturn == null) {
            currentReturn = new Date();
        }

        // Lấy bảng giá cấu hình của mẫu xe (pricePerHour, pricePerDay)
        RentalExtensionBookingOption pricing = rentalExtensionDAO.getBookingPricing(bookingId);
        BigDecimal pricePerDay = (pricing != null && pricing.getPricePerDay() != null) 
                ? pricing.getPricePerDay() : new BigDecimal("1000000");
        BigDecimal pricePerHour = (pricing != null && pricing.getPricePerHour() != null) 
                ? pricing.getPricePerHour() : new BigDecimal("100000");

        int duration = 0;        // số lượng thời gian khách muốn thuê thêm
        try {
            if (durationStr != null && !durationStr.trim().isEmpty()) {
                duration = Integer.parseInt(durationStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        if (extensionUnit == null || (!"hours".equalsIgnoreCase(extensionUnit) && !"days".equalsIgnoreCase(extensionUnit))) {
            extensionUnit = "hours";
        }

        int extraHours;       // tổng số giờ thuê thêm
        BigDecimal extraAmount;             //số tiền phụ phí thuê thêm
        Date requestedDateTime;            //mốc ngày giờ trả xe mới

        if (duration > 0) {
            if ("days".equalsIgnoreCase(extensionUnit)) {
                extraHours = duration * 24;
                extraAmount = pricePerDay.multiply(BigDecimal.valueOf(duration));
                //thời gian trả mới
                requestedDateTime = new Date(currentReturn.getTime() + (long) duration * 24L * 3600L * 1000L);
            } else {
                extraHours = duration;
                extraAmount = pricePerHour.multiply(BigDecimal.valueOf(duration));
                //thời gian trả mới
                requestedDateTime = new Date(currentReturn.getTime() + (long) duration * 3600L * 1000L);
            }
        } else if (requestedTimeStr != null && !requestedTimeStr.trim().isEmpty()) {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            try {
                requestedDateTime = sdf.parse(requestedTimeStr.trim());
            } catch (ParseException e) {
                if (session != null) session.setAttribute("errorMessage", "Định dạng ngày giờ không hợp lệ.");
                response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
                return;
            }
            long diffMillis = requestedDateTime.getTime() - currentReturn.getTime();
            long diffHours = diffMillis / (1000 * 60 * 60);
            if (diffHours < 1) {
                if (session != null) session.setAttribute("errorMessage", "Thời gian gia hạn mới phải sau thời gian trả xe hiện tại ít nhất 1 giờ.");
                response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
                return;
            }
            extraHours = (int) diffHours;
            extraAmount = pricePerHour.multiply(BigDecimal.valueOf(diffHours));
        } else {
            if (session != null) session.setAttribute("errorMessage", "Vui lòng chọn số tiếng hoặc số ngày cần gia hạn.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        // KIỂM TRA HẠN ĐĂNG KIỂM XE: Không cho phép gia hạn nếu thời gian trả xe mới trùng hoặc vượt quá hạn đăng kiểm
        java.sql.Date inspectionDate = rentalExtensionDAO.getVehicleInspectionDateByBookingId(bookingId);
        if (inspectionDate != null) {
            //hạn đăng kiểm của xe
            java.time.LocalDate inspLocalDate = inspectionDate.toLocalDate();
            //ngày trả xe mới
            java.time.LocalDate reqLocalDate = new java.sql.Date(requestedDateTime.getTime()).toLocalDate();
            if (!inspLocalDate.isAfter(reqLocalDate)) {
                SimpleDateFormat displayFmt = new SimpleDateFormat("dd/MM/yyyy");
                if (session != null) {
                    session.setAttribute("errorMessage", "Không thể gia hạn: Xe đến hạn đăng kiểm định kỳ vào ngày " 
                            + displayFmt.format(inspectionDate) 
                            + ". Theo quy định an toàn giao thông đường bộ, phương tiện bắt buộc phải đưa đi kiểm định đúng hạn và không được phép gia hạn chuyến đi.");
                }
                response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
                return;
            }
        }

        // KIỂM TRA TRÙNG LỊCH: Đảm bảo trong khoảng thời gian gia hạn này xe không có ai đặt trước
        Booking conflict = rentalExtensionDAO.getConflictingBooking(booking.getVehicleId(), bookingId, currentReturn, requestedDateTime);
        if (conflict != null) {
            SimpleDateFormat displayFmt = new SimpleDateFormat("dd/MM/yyyy HH:mm");
            String conflictStart = (conflict.getPickupDateTime() != null) ? displayFmt.format(conflict.getPickupDateTime()) : "";
            if (session != null) {
                session.setAttribute("errorMessage", "Không thể gia hạn: Xe này đã có khách hàng khác đặt trước cho chuyến đi tiếp theo (bắt đầu từ " 
                        + conflictStart + "). Quý khách vui lòng chọn mốc thời gian trả xe trước lịch đặt tiếp theo.");
            }
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        RentalExtension ext = new RentalExtension();
        ext.setBookingId(bookingId);
        ext.setRequestedReturnDateTime(requestedDateTime);
        ext.setExtraHours(extraHours);
        ext.setExtraAmount(extraAmount);
        ext.setCustomerNote(customerNote != null ? customerNote.trim() : "");

        // TỰ ĐỘNG XÁC NHẬN GIA HẠN NGAY LẬP TỨC: cập nhật ReturnDateTime của Bookings và lưu bản ghi Approved
        boolean success = rentalExtensionDAO.autoApproveExtension(ext, requestedDateTime);
        if (success) {
            SimpleDateFormat displayFmt = new SimpleDateFormat("dd/MM/yyyy HH:mm");
            String unitLabel = "days".equalsIgnoreCase(extensionUnit) ? (duration + " ngày (" + extraHours + " giờ)") : (extraHours + " tiếng");
            if (session != null) {
                session.setAttribute("successMessage", "Gia hạn thuê xe thành công! Hạn trả xe mới của bạn là: "
                        + displayFmt.format(requestedDateTime) + " (Gia hạn +" + unitLabel + "). "
                        + "Khoản phí thuê thêm (" + String.format("%,d", extraAmount.longValue()) 
                        + " VNĐ) đã thanh toán/ghi nhận thành công và thời gian trả xe mới đã được tự động đồng bộ vào Hợp đồng Điện tử (UC46, UC49 - BR-05).");
            }
        } else {
            if (session != null) session.setAttribute("errorMessage", "Có lỗi xảy ra khi tự động xác nhận gia hạn. Vui lòng thử lại.");
        }

        response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
    }

    //hủy gia hạn chuyến đi
    private void handleCancelExtension(HttpServletRequest request, HttpServletResponse response, int customerId)
            throws IOException {
        HttpSession session = request.getSession(false);
        String extIdStr = request.getParameter("extensionId");
        if (extIdStr == null || extIdStr.trim().isEmpty()) {
            if (session != null) session.setAttribute("errorMessage", "Không tìm thấy yêu cầu gia hạn cần hủy.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        int extId;
        try {
            extId = Integer.parseInt(extIdStr.trim());
        } catch (NumberFormatException e) {
            if (session != null) session.setAttribute("errorMessage", "Mã yêu cầu gia hạn không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        RentalExtension ext = rentalExtensionDAO.getExtensionById(extId);
        if (ext == null) {
            if (session != null) session.setAttribute("errorMessage", "Yêu cầu gia hạn không tồn tại.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        Date startTime = ext.getInitialReturnDateTime();
        if (startTime != null && new Date().after(startTime)) {
            if (session != null) session.setAttribute("errorMessage", "Không thể hủy: Chuyến đi đã bắt đầu bước vào thời gian gia hạn thuê xe.");
            response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
            return;
        }

        boolean success = rentalExtensionDAO.cancelExtensionByCustomer(extId, customerId);
        if (success) {
            SimpleDateFormat displayFmt = new SimpleDateFormat("dd/MM/yyyy HH:mm");
            String oldTimeStr = (startTime != null) ? displayFmt.format(startTime) : "";
            if (session != null) {
                session.setAttribute("successMessage", "Đã hủy gia hạn chuyến đi thành công! Hạn trả xe đã được hoàn tác về " 
                        + oldTimeStr + " và khoản phụ phí gia hạn đã được xóa bỏ.");
            }
        } else {
            if (session != null) session.setAttribute("errorMessage", "Không thể hủy: Yêu cầu không hợp lệ hoặc đã qua thời gian được phép hủy.");
        }

        response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
    }
}
