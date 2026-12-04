package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.util.VNPayConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * URL Mapping: /payment/vnpay, /payment/vnpay-return
 * Chức năng: Tích hợp cổng thanh toán trực tuyến VNPay Sandbox. Tạo URL thanh toán bảo mật SHA512 và tiếp nhận phản hồi IPN/Return cập nhật đơn hàng thành Confirmed.
 * DAO & Tables: BookingDAO, PaymentTransactionDAO -> Bảng Bookings, PaymentTransactions.
 */
@WebServlet(name = "VNPayReturnServlet", urlPatterns = {"/vnpay-return"})
public class VNPayReturnServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processReturn(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processReturn(request, response);
    }

    private void processReturn(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Map<String, String> fields = new HashMap<>();
        for (Enumeration<String> params = request.getParameterNames(); params.hasMoreElements(); ) {
            String fieldName = params.nextElement();
            String fieldValue = request.getParameter(fieldName);
            if ((fieldValue != null) && (fieldValue.length() > 0)) {
                fields.put(fieldName, fieldValue);
            }
        }

        String vnp_SecureHash = request.getParameter("vnp_SecureHash");
        if (fields.containsKey("vnp_SecureHashType")) {
            fields.remove("vnp_SecureHashType");
        }
        if (fields.containsKey("vnp_SecureHash")) {
            fields.remove("vnp_SecureHash");
        }

        // Tính toán chữ ký để kiểm tra tính toàn vẹn của dữ liệu
        String signValue = VNPayConfig.hashAllFields(fields);
        boolean isSignatureValid = signValue.equalsIgnoreCase(vnp_SecureHash);

        String vnp_TxnRef = request.getParameter("vnp_TxnRef");
        String vnp_Amount = request.getParameter("vnp_Amount");
        String vnp_ResponseCode = request.getParameter("vnp_ResponseCode");
        String vnp_TransactionNo = request.getParameter("vnp_TransactionNo");
        String vnp_BankCode = request.getParameter("vnp_BankCode");
        String vnp_PayDate = request.getParameter("vnp_PayDate");

        String bookingCode = "";
        if (vnp_TxnRef != null && vnp_TxnRef.contains("_")) {
            bookingCode = vnp_TxnRef.split("_")[0];
        } else if (vnp_TxnRef != null) {
            bookingCode = vnp_TxnRef;
        }

        Booking booking = bookingDAO.getBookingByCode(bookingCode);
        if (booking == null) {
            response.sendRedirect(request.getContextPath() + "/vehicles?error=booking_not_found");
            return;
        }

        if (isSignatureValid && "00".equals(vnp_ResponseCode)) {
            // Thanh toán thành công: Cập nhật trạng thái Booking sang Confirmed
            bookingDAO.updateBookingStatus(booking.getBookingId(), "Confirmed");

            // Lưu giao dịch thanh toán vào bảng PaymentTransactions
            BigDecimal paidAmount = (vnp_Amount != null && !vnp_Amount.isEmpty())
                    ? BigDecimal.valueOf(Long.parseLong(vnp_Amount) / 100)
                    : booking.getTotalAmount();

            Date payDate = new Date();
            try {
                if (vnp_PayDate != null && vnp_PayDate.length() >= 14) {
                    payDate = new SimpleDateFormat("yyyyMMddHHmmss").parse(vnp_PayDate);
                }
            } catch (Exception ignored) {}

            PaymentTransaction pt = new PaymentTransaction();
            pt.setBookingId(booking.getBookingId());
            pt.setTransactionRef((vnp_TransactionNo != null && !vnp_TransactionNo.isEmpty()) ? vnp_TransactionNo : vnp_TxnRef);
            pt.setPaymentMethod("VNPay");
            pt.setTransactionType("Full_Pay");
            pt.setAmount(paidAmount);
            pt.setTransactionStatus("Success");
            pt.setBankCode(vnp_BankCode != null ? vnp_BankCode : "VNPAY");
            pt.setPayDate(payDate);

            // Tránh lưu trùng lặp nếu khách reload lại trang
            if (paymentTransactionDAO.getTransactionByRef(pt.getTransactionRef()) == null) {
                paymentTransactionDAO.createTransaction(pt);
            }

            response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(bookingCode, StandardCharsets.UTF_8) + "&payment=success");
        } else {
            // Thanh toán thất bại hoặc người dùng bấm Hủy giao dịch
            String err = (vnp_ResponseCode != null) ? vnp_ResponseCode : "failed";
            response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(bookingCode, StandardCharsets.UTF_8) + "&payment=failed&errCode=" + err);
        }
    }
}
