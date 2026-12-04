package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleTimelineDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.VehicleTimelineItem;
import com.swp391.acrs.model.VehicleTimelineItem.TimelineBooking;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * URL Mapping: /admin/vehicle-timeline
 * Chức năng: Biểu đồ Timeline lịch trình vận hành trực quan: hiển thị tình trạng bận/rảnh của từng xe theo trục thời gian thực.
 * Phương thức: doGet.
 * DAO & Tables: VehicleTimelineDAO -> Bảng Bookings, Vehicles.
 */

@WebServlet(name = "VehicleTimelineServlet", urlPatterns = {"/admin/vehicle-timeline", "/manager/vehicle-timeline"})
public class VehicleTimelineServlet extends HttpServlet {

    private final VehicleTimelineDAO timelineDAO = new VehicleTimelineDAO();

    public static class TimelineDateInfo {
        private final LocalDate date;
        private final String isoDate;
        private final String formattedDate;
        private final String dayOfWeek;
        private final boolean today;
        private final boolean past;
        private final boolean future;

        public TimelineDateInfo(LocalDate date, String isoDate, String formattedDate, String dayOfWeek, boolean today, boolean past, boolean future) {
            this.date = date;
            this.isoDate = isoDate;
            this.formattedDate = formattedDate;
            this.dayOfWeek = dayOfWeek;
            this.today = today;
            this.past = past;
            this.future = future;
        }

        public LocalDate getDate() { return date; }
        public String getIsoDate() { return isoDate; }
        public String getFormattedDate() { return formattedDate; }
        public String getDayOfWeek() { return dayOfWeek; }
        public boolean isToday() { return today; }
        public boolean isPast() { return past; }
        public boolean isFuture() { return future; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        String servletPath = request.getServletPath();
        boolean isManagerRoute = servletPath.startsWith("/manager");

        if (isManagerRoute) {
            if (user.getRoleId() != 2 && user.getRoleId() != 1) {
                response.sendRedirect(request.getContextPath() + "/");
                return;
            }
        } else {
            if (user.getRoleId() != 1) {
                response.sendRedirect(request.getContextPath() + "/");
                return;
            }
        }

        String startDateParam = request.getParameter("startDate");
        String daysParam = request.getParameter("days");
        String search = request.getParameter("search");
        String status = request.getParameter("status");

        LocalDate today = LocalDate.now();
        LocalDate startDate;

        if (startDateParam != null && !startDateParam.trim().isEmpty()) {
            try {
                startDate = LocalDate.parse(startDateParam.trim());
            } catch (DateTimeParseException e) {
                startDate = today.minusDays(2);
            }
        } else {
            startDate = today.minusDays(2);
        }

        int days = 7;
        if (daysParam != null && !daysParam.trim().isEmpty()) {
            try {
                int parsed = Integer.parseInt(daysParam.trim());
                if (parsed == 7 || parsed == 14 || parsed == 30) {
                    days = parsed;
                }
            } catch (NumberFormatException ignored) {}
        }

        LocalDate endDate = startDate.plusDays(days - 1);

        // Fetch Timeline Vehicles and Bookings
        List<VehicleTimelineItem> vehicles = timelineDAO.getTimelineData(startDate, endDate, search, status);

        // Build list of days for grid columns
        DateTimeFormatter dayMonthFmt = DateTimeFormatter.ofPattern("dd/MM");
        DateTimeFormatter dayOfWeekFmt = DateTimeFormatter.ofPattern("EEE", new Locale("vi", "VN"));

        List<TimelineDateInfo> timelineDates = new ArrayList<>();
        LocalDate cur = startDate;
        while (!cur.isAfter(endDate)) {
            boolean isCurToday = cur.isEqual(today);
            boolean isCurPast = cur.isBefore(today);
            boolean isCurFuture = cur.isAfter(today);

            String rawDow = cur.format(dayOfWeekFmt);
            String dow = rawDow.substring(0, 1).toUpperCase() + rawDow.substring(1);
            if (isCurToday) {
                dow = "Hôm nay";
            }

            timelineDates.add(new TimelineDateInfo(
                cur,
                cur.toString(),
                cur.format(dayMonthFmt),
                dow,
                isCurToday,
                isCurPast,
                isCurFuture
            ));
            cur = cur.plusDays(1);
        }

        // Metrics calculations
        int totalVehicles = vehicles.size();
        int currentlyRented = 0;
        int extendedCount = 0;
        int futureBooked = 0;
        int availableCount = 0;
        int overdueCount = 0;

        for (VehicleTimelineItem v : vehicles) {
            if ("Rented".equalsIgnoreCase(v.getVehicleStatus())) {
                currentlyRented++;
            } else if ("Available".equalsIgnoreCase(v.getVehicleStatus())) {
                availableCount++;
            }

            if (v.isCurrentlyOverdue()) {
                overdueCount++;
            }

            boolean hasExt = false;
            boolean hasFut = false;
            for (TimelineBooking b : v.getBookings()) {
                if (b.isExtended()) hasExt = true;
                if ("future".equals(b.getTimeCategory())) hasFut = true;
            }
            if (hasExt) extendedCount++;
            if (hasFut) futureBooked++;
        }

        request.setAttribute("vehicles", vehicles);
        request.setAttribute("timelineDates", timelineDates);
        request.setAttribute("startDate", startDate.toString());
        request.setAttribute("endDate", endDate.toString());
        request.setAttribute("days", days);
        request.setAttribute("search", (search != null) ? search.trim() : "");
        request.setAttribute("statusFilter", (status != null && !status.trim().isEmpty()) ? status.trim() : "all");
        request.setAttribute("portalRole", isManagerRoute ? "manager" : "admin");
        request.setAttribute("todayStr", today.toString());
        request.setAttribute("prevStartDate", startDate.minusDays(days).toString());
        request.setAttribute("nextStartDate", startDate.plusDays(days).toString());
        request.setAttribute("thisWeekStartDate", today.minusDays(2).toString());

        request.setAttribute("totalVehicles", totalVehicles);
        request.setAttribute("currentlyRented", currentlyRented);
        request.setAttribute("extendedCount", extendedCount);
        request.setAttribute("futureBooked", futureBooked);
        request.setAttribute("availableCount", availableCount);
        request.setAttribute("overdueCount", overdueCount);

        request.getRequestDispatcher("/views/admin-vehicle-timeline.jsp").forward(request, response);
    }
}
