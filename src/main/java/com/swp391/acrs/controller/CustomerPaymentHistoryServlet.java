package com.swp391.acrs.controller;

import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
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
import java.util.ArrayList;
import java.util.List;

/**
 * URL Mapping: /customer/payments
 * Chức năng: Xem lịch sử toàn bộ các giao dịch nộp tiền thuê, nộp cọc tại trạm và nhận tiền hoàn cọc của khách hàng.
 * Phương thức: doGet.
 * DAO & Tables: PaymentTransactionDAO -> Bảng PaymentTransactions, Bookings.
 */


@WebServlet(name = "CustomerPaymentHistoryServlet", urlPatterns = {"/payment-history", "/customer/payment-history", "/customer-payments"})
public class CustomerPaymentHistoryServlet extends HttpServlet {

    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login?redirect=/payment-history");
            return;
        }

        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        int customerId = (profile != null) ? profile.getCustomerId() : 0;

        List<PaymentTransaction> allList = paymentTransactionDAO.getTransactionsByCustomerId(customerId);

        String typeFilter = request.getParameter("type");
        if (typeFilter == null || typeFilter.isBlank()) {
            typeFilter = "all";
        }

        String search = request.getParameter("keyword");
        if (search != null) {
            search = search.trim().toLowerCase();
        }

        BigDecimal totalRentalPaid = BigDecimal.ZERO;
        BigDecimal totalDepositPaid = BigDecimal.ZERO;
        BigDecimal totalRefundReceived = BigDecimal.ZERO;

        List<PaymentTransaction> filteredList = new ArrayList<>();

        for (PaymentTransaction tx : allList) {
            BigDecimal amt = tx.getAmount() != null ? tx.getAmount() : BigDecimal.ZERO;
            String type = tx.getTransactionType() != null ? tx.getTransactionType() : "";

            if ("RENTAL_PAYMENT".equalsIgnoreCase(type) || "Full_Pay".equalsIgnoreCase(type)) {
                totalRentalPaid = totalRentalPaid.add(amt);
            } else if ("DEPOSIT_PAYMENT".equalsIgnoreCase(type) || "Deposit_Pay".equalsIgnoreCase(type)) {
                totalDepositPaid = totalDepositPaid.add(amt);
            } else if ("DEPOSIT_REFUND".equalsIgnoreCase(type) || "Settlement_Refund".equalsIgnoreCase(type) || "REFUND".equalsIgnoreCase(type)) {
                totalRefundReceived = totalRefundReceived.add(amt);
            }

            boolean matchesType = true;
            if ("rental".equals(typeFilter)) {
                matchesType = "RENTAL_PAYMENT".equalsIgnoreCase(type) || "Full_Pay".equalsIgnoreCase(type);
            } else if ("deposit".equals(typeFilter)) {
                matchesType = "DEPOSIT_PAYMENT".equalsIgnoreCase(type) || "Deposit_Pay".equalsIgnoreCase(type);
            } else if ("refund".equals(typeFilter)) {
                matchesType = "DEPOSIT_REFUND".equalsIgnoreCase(type) || "Settlement_Refund".equalsIgnoreCase(type) || "REFUND".equalsIgnoreCase(type);
            }

            boolean matchesKeyword = true;
            if (search != null && !search.isEmpty()) {
                String ref = tx.getTransactionRef() != null ? tx.getTransactionRef().toLowerCase() : "";
                String bCode = tx.getBookingCode() != null ? tx.getBookingCode().toLowerCase() : "";
                String vName = tx.getVehicleName() != null ? tx.getVehicleName().toLowerCase() : "";
                matchesKeyword = ref.contains(search) || bCode.contains(search) || vName.contains(search);
            }

            if (matchesType && matchesKeyword) {
                filteredList.add(tx);
            }
        }

        request.setAttribute("transactions", filteredList);
        request.setAttribute("totalCount", allList.size());
        request.setAttribute("totalRentalPaid", totalRentalPaid);
        request.setAttribute("totalDepositPaid", totalDepositPaid);
        request.setAttribute("totalRefundReceived", totalRefundReceived);
        request.setAttribute("currentTypeFilter", typeFilter);
        request.setAttribute("searchKeyword", search != null ? search : "");

        request.getRequestDispatcher("/views/customer-payment-history.jsp").forward(request, response);
    }
}
