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
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Date;

/**
 * URL Mapping: /payment/vnpay-simulator
 * Chức năng: Bộ giả lập thanh toán VNPay phục vụ môi trường kiểm thử và demo nội bộ khi không có kết nối internet ra cổng thật.
 * Phương thức: doGet, doPost.
 */
@WebServlet(name = "VNPaySimulatorServlet", urlPatterns = {"/vnpay-simulator"})
public class VNPaySimulatorServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processSimulation(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processSimulation(request, response);
    }

    private void processSimulation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String bookingCode = request.getParameter("code");
        String action = request.getParameter("action"); // "success" or "fail"

        if (bookingCode == null || bookingCode.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/vehicles");
            return;
        }

        Booking booking = bookingDAO.getBookingByCode(bookingCode.trim());
        if (booking == null) {
            response.sendRedirect(request.getContextPath() + "/vehicles?error=booking_not_found");
            return;
        }

        if (user.getRoleId() == 4) {
            CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
            if (profile == null || booking.getCustomerId() != profile.getCustomerId()) {
                response.sendRedirect(request.getContextPath() + "/my-bookings");
                return;
            }
        }

        if ("fail".equalsIgnoreCase(action)) {
            response.sendRedirect(request.getContextPath() + "/booking-details?code=" 
                    + URLEncoder.encode(bookingCode, StandardCharsets.UTF_8) + "&payment=failed&errCode=24");
            return;
        }

        // Mặc định là thành công (action=success)
        // 1. Chuyển trạng thái đơn sang Confirmed
        bookingDAO.updateBookingStatus(booking.getBookingId(), "Confirmed");

        // 2. Ghi nhận giao dịch PaymentTransaction
        String simRef = "SIM_VNP_" + (System.currentTimeMillis() % 10000000);
        PaymentTransaction pt = new PaymentTransaction();
        pt.setBookingId(booking.getBookingId());
        pt.setTransactionRef(simRef);
        pt.setPaymentMethod("VNPay Sandbox (Dev Simulator)");
        pt.setTransactionType("Full_Pay");
        pt.setAmount(booking.getTotalAmount());
        pt.setTransactionStatus("Success");
        pt.setBankCode("NCB");
        pt.setPayDate(new Date());

        paymentTransactionDAO.createTransaction(pt);

        response.sendRedirect(request.getContextPath() + "/booking-details?code=" 
                + URLEncoder.encode(bookingCode, StandardCharsets.UTF_8) + "&payment=success");
    }
}
