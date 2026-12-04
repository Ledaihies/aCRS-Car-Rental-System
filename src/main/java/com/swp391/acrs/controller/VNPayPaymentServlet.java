package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.VNPayConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * URL Mapping: /payment/vnpay, /payment/vnpay-return
 * Chức năng: Tích hợp cổng thanh toán trực tuyến VNPay Sandbox. Tạo URL thanh toán bảo mật SHA512 và tiếp nhận phản hồi IPN/Return cập nhật đơn hàng thành Confirmed.
 * DAO & Tables: BookingDAO, PaymentTransactionDAO -> Bảng Bookings, PaymentTransactions.
 */
@WebServlet(name = "VNPayPaymentServlet", urlPatterns = {"/vnpay-payment"})
public class VNPayPaymentServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processPayment(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processPayment(request, response);
    }

    private void processPayment(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String bookingCode = request.getParameter("code");
        String bookingIdStr = request.getParameter("bookingId");

        Booking booking = null;
        if (bookingCode != null && !bookingCode.trim().isEmpty()) {
            booking = bookingDAO.getBookingByCode(bookingCode.trim());
        } else if (bookingIdStr != null && !bookingIdStr.trim().isEmpty()) {
            try {
                booking = bookingDAO.getBookingById(Integer.parseInt(bookingIdStr.trim()));
            } catch (Exception ignored) {}
        }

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

        // Kiểm tra trạng thái đơn: Phải là PendingPayment
        if (!"PendingPayment".equalsIgnoreCase(booking.getBookingStatus())) {
            response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(booking.getBookingCode(), StandardCharsets.UTF_8));
            return;
        }

        // Kiểm tra thời hạn 15 phút giữ chỗ
        if (booking.getPaymentHoldExpiresAt() != null && booking.getPaymentHoldExpiresAt().before(new Date())) {
            response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(booking.getBookingCode(), StandardCharsets.UTF_8) + "&error=expired");
            return;
        }

        // Tính số tiền thanh toán (TotalAmount tính theo đơn vị VND * 100)
        long amountVnd = booking.getTotalAmount().longValue();
        long vnpAmount = amountVnd * 100;

        String vnp_TxnRef = booking.getBookingCode() + "_" + (System.currentTimeMillis() % 1000000);
        String vnp_IpAddr = VNPayConfig.getIpAddress(request);
        String vnp_TmnCode = VNPayConfig.VNP_TMN_CODE;

        Map<String, String> vnp_Params = new HashMap<>();
        vnp_Params.put("vnp_Version", VNPayConfig.VNP_VERSION);
        vnp_Params.put("vnp_Command", VNPayConfig.VNP_COMMAND);
        vnp_Params.put("vnp_TmnCode", vnp_TmnCode);
        vnp_Params.put("vnp_Amount", String.valueOf(vnpAmount));
        vnp_Params.put("vnp_CurrCode", "VND");
        vnp_Params.put("vnp_TxnRef", vnp_TxnRef);
        vnp_Params.put("vnp_OrderInfo", "Thanh toan don dat xe " + booking.getBookingCode());
        vnp_Params.put("vnp_OrderType", "other");
        vnp_Params.put("vnp_Locale", "vn");

        // Xây dựng dynamic Return URL
        String scheme = request.getScheme();
        String serverName = request.getServerName();
        int serverPort = request.getServerPort();
        String contextPath = request.getContextPath();
        String returnUrl = scheme + "://" + serverName + (serverPort == 80 || serverPort == 443 ? "" : ":" + serverPort) + contextPath + "/vnpay-return";
        vnp_Params.put("vnp_ReturnUrl", returnUrl);
        vnp_Params.put("vnp_IpAddr", vnp_IpAddr);

        TimeZone tz = TimeZone.getTimeZone("Asia/Ho_Chi_Minh");
        Calendar cld = Calendar.getInstance(tz);
        SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
        formatter.setTimeZone(tz);
        String vnp_CreateDate = formatter.format(cld.getTime());
        vnp_Params.put("vnp_CreateDate", vnp_CreateDate);

        cld.add(Calendar.MINUTE, 15);
        String vnp_ExpireDate = formatter.format(cld.getTime());
        vnp_Params.put("vnp_ExpireDate", vnp_ExpireDate);

        // Sắp xếp các trường và tạo chuỗi query
        List<String> fieldNames = new ArrayList<>(vnp_Params.keySet());
        Collections.sort(fieldNames);
        StringBuilder hashData = new StringBuilder();
        StringBuilder query = new StringBuilder();
        Iterator<String> itr = fieldNames.iterator();
        while (itr.hasNext()) {
            String fieldName = itr.next();
            String fieldValue = vnp_Params.get(fieldName);
            if ((fieldValue != null) && (fieldValue.length() > 0)) {
                hashData.append(fieldName);
                hashData.append('=');
                hashData.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII));
                query.append(URLEncoder.encode(fieldName, StandardCharsets.US_ASCII));
                query.append('=');
                query.append(URLEncoder.encode(fieldValue, StandardCharsets.US_ASCII));
                if (itr.hasNext()) {
                    query.append('&');
                    hashData.append('&');
                }
            }
        }

        String queryUrl = query.toString();
        String vnp_SecureHash = VNPayConfig.hmacSHA512(VNPayConfig.VNP_HASH_SECRET, hashData.toString());
        queryUrl += "&vnp_SecureHash=" + vnp_SecureHash;
        String paymentUrl = VNPayConfig.VNP_PAY_URL + "?" + queryUrl;

        response.sendRedirect(paymentUrl);
    }
}
