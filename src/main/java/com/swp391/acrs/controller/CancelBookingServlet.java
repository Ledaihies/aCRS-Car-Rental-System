package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Date;

/**
 * URL Mapping: /booking/cancel
 * Chức năng: Xử lý hủy đơn đặt xe của khách hàng theo chính sách hủy (hủy trước hạn hoàn cọc hoặc tính phí hủy).
 * Phương thức: doPost.
 * DAO & Tables: BookingDAO, PaymentTransactionDAO -> Bảng Bookings, PaymentTransactions.
 */
@WebServlet(name = "CancelBookingServlet", urlPatterns = {"/cancel-booking"})
public class CancelBookingServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String bookingCode = request.getParameter("bookingCode");
        String cancelReason = request.getParameter("cancelReason");

        if (bookingCode == null || bookingCode.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/my-bookings");
            return;
        }

        Booking booking = bookingDAO.getBookingByCode(bookingCode.trim());
        if (booking == null) {
            response.sendRedirect(request.getContextPath() + "/my-bookings?error=not_found");
            return;
        }

        // Kiểm tra quyền sở hữu đơn đặt (trừ trường hợp Admin/Manager)
        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        if (user.getRoleId() > 2 && (profile == null || booking.getCustomerId() != profile.getCustomerId())) {
            response.sendRedirect(request.getContextPath() + "/my-bookings?error=forbidden");
            return;
        }

        String currentStatus = booking.getBookingStatus();
        if (!"PendingPayment".equalsIgnoreCase(currentStatus) && !"Confirmed".equalsIgnoreCase(currentStatus)) {
            session.setAttribute("errorMessage", "Đơn hàng ở trạng thái " + currentStatus + " không thể thực hiện hủy.");
            response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(booking.getBookingCode(), StandardCharsets.UTF_8));
            return;
        }

        // Xử lý hủy đơn
        if ("PendingPayment".equalsIgnoreCase(currentStatus)) {
            // Đơn chưa thanh toán: Hủy ngay lập tức, không phát sinh hoàn tiền hay phí phạt
            bookingDAO.cancelBookingOrder(booking.getBookingId());
            session.setAttribute("successMessage", "Đã hủy đơn đặt xe thành công. Xe đã được giải phóng trên hệ thống.");
        } else if ("Confirmed".equalsIgnoreCase(currentStatus)) {
            // Đơn đã thanh toán trực tuyến tiền thuê: Áp dụng chính sách hủy theo mốc thời gian (UC19)
            long nowMillis = System.currentTimeMillis();
            long pickupMillis = booking.getPickupDateTime().getTime();
            double hoursRemaining = (pickupMillis - nowMillis) / (1000.0 * 60 * 60);

            BigDecimal refundAmount = BigDecimal.ZERO;
            String policyNote;

            if (hoursRemaining >= 24) {
                // Hủy trước giờ nhận >= 24h: Hoàn 100% tiền thuê
                refundAmount = booking.getTotalAmount();
                policyNote = "Hủy trước giờ nhận ≥ 24h: Hoàn 100% tiền thuê (" + refundAmount.setScale(0, RoundingMode.HALF_UP) + " ₫).";
            } else if (hoursRemaining >= 6) {
                // Hủy từ 6h - 24h: Hoàn 70% tiền thuê, phạt 30%
                refundAmount = booking.getTotalAmount().multiply(BigDecimal.valueOf(0.70)).setScale(0, RoundingMode.HALF_UP);
                policyNote = "Hủy từ 6h - 24h trước giờ nhận: Phí phạt hủy 30%, hoàn 70% tiền thuê (" + refundAmount + " ₫).";
            } else {
                // Hủy dưới 6h: Phạt 100% tiền thuê
                refundAmount = BigDecimal.ZERO;
                policyNote = "Hủy dưới 6h trước giờ nhận: Áp dụng phí phạt 100% tiền thuê, không hoàn tiền.";
            }

            // Cập nhật trạng thái Booking sang Cancelled
            bookingDAO.cancelBookingOrder(booking.getBookingId());

            // Nếu có hoàn tiền, tạo bản ghi giao dịch REFUND
            if (refundAmount.compareTo(BigDecimal.ZERO) > 0) {
                PaymentTransaction refundTx = new PaymentTransaction();
                refundTx.setBookingId(booking.getBookingId());
                refundTx.setTransactionRef("REFUND_" + booking.getBookingCode() + "_" + System.currentTimeMillis() + "_" + (int)(Math.random() * 9000 + 1000));
                refundTx.setPaymentMethod("VNPay");
                refundTx.setTransactionType("Settlement_Refund");
                refundTx.setAmount(refundAmount);
                refundTx.setTransactionStatus("Success");
                refundTx.setBankCode("VNPAY");
                refundTx.setPayDate(new Date());
                paymentTransactionDAO.createTransaction(refundTx);
            }

            session.setAttribute("successMessage", "Hủy đơn thành công! " + policyNote + " (Lưu ý: Tiền cọc chưa phát sinh do thanh toán tại trạm). Lý do hủy: " + (cancelReason != null ? cancelReason : "N/A"));
        }

        response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(booking.getBookingCode(), StandardCharsets.UTF_8));
    }
}
