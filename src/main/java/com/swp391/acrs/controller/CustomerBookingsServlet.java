package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.model.CustomerBookingView;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * URL Mapping: /customer/bookings
 * Chức năng: Quản lý danh sách các cuốc xe của khách hàng: Đang chờ nhận, Đang thuê lăn bánh, Hoàn tất và Đã hủy.
 * Phương thức: doGet.
 * DAO & Tables: BookingDAO -> Bảng Bookings, Vehicles, VehicleModels.
 */

@WebServlet(name = "CustomerBookingsServlet", urlPatterns = {"/my-bookings", "/customer/bookings"})
public class CustomerBookingsServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login?redirect=/my-bookings");
            return;
        }

        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
        int customerId = (profile != null) ? profile.getCustomerId() : 0;

        String selectedTab = request.getParameter("tab");
        if (selectedTab == null || selectedTab.trim().isEmpty()) {
            selectedTab = "all";
        }

        String keyword = request.getParameter("keyword");

        List<CustomerBookingView> bookings = new ArrayList<>();
        int allCount = 0;
        int upcomingCount = 0;
        int rentingCount = 0;
        int completedCount = 0;
        int cancelledCount = 0;

        if (customerId > 0) {
            // Lấy toàn bộ đơn để tính số lượng badge từng tab
            List<CustomerBookingView> allList = bookingDAO.getCustomerBookings(customerId, "all", null);
            for (CustomerBookingView b : allList) {
                allCount++;
                String status = b.getBookingStatus();
                if ("PendingPayment".equalsIgnoreCase(status) || "Confirmed".equalsIgnoreCase(status)) {
                    upcomingCount++;
                } else if ("InProgress".equalsIgnoreCase(status)) {
                    if (b.getActualReturnDateTime() != null) {
                        completedCount++;
                    } else {
                        rentingCount++;
                    }
                } else if ("Completed".equalsIgnoreCase(status)) {
                    completedCount++;
                } else if ("Cancelled".equalsIgnoreCase(status)) {
                    cancelledCount++;
                }
            }

            // Lấy danh sách theo bộ lọc tab và từ khóa hiện tại
            bookings = bookingDAO.getCustomerBookings(customerId, selectedTab, keyword);
        }

        request.setAttribute("bookings", bookings);
        request.setAttribute("selectedTab", selectedTab);
        request.setAttribute("keyword", keyword);
        request.setAttribute("allCount", allCount);
        request.setAttribute("upcomingCount", upcomingCount);
        request.setAttribute("rentingCount", rentingCount);
        request.setAttribute("completedCount", completedCount);
        request.setAttribute("cancelledCount", cancelledCount);

        request.getRequestDispatcher("/views/customer-bookings.jsp").forward(request, response);
    }
}
