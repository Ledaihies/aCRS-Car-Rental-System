package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminDashboardDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.util.*;

/**
 * URL Mapping: /admin, /admin/dashboard
 * Chức năng: Bảng điều khiển quản trị tối cao của Admin: doanh thu tổng, tổng số khách hàng, tổng xe, hợp đồng đang chạy.
 * Phương thức: doGet.
 * DAO & Tables: AdminDashboardDAO.
 */


@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin", "/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    private AdminDashboardDAO dao;

    public AdminDashboardServlet() {
        this(new AdminDashboardDAO());
    }

    AdminDashboardServlet(AdminDashboardDAO dao) {
        this.dao = dao;
    }

    @Override
    public void init() throws ServletException {
        if (dao == null) {
            dao = new AdminDashboardDAO();
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if ("export".equals(action)) {
            exportRevenueCsv(response);
            return;
        }

        int totalCustomers = dao.getTotalCustomers();
        int totalStaffs = dao.getTotalStaffs();
        int totalCars = dao.getTotalCars();
        double thisMonthGMV = dao.getThisMonthGMV();
        Map<Integer, Double> monthlyGMV = dao.getMonthlyGMV();

        int currentMonth = LocalDate.now().getMonthValue();
        int currentYear = LocalDate.now().getYear();

        double maxGmv = 0;
        double totalPeriodGMV = 0;
        for (Double val : monthlyGMV.values()) {
            if (val > maxGmv) maxGmv = val;
            totalPeriodGMV += val;
        }
        if (maxGmv == 0) maxGmv = 1000000; // prevent division by zero

        double avgMonthlyGMV = monthlyGMV.isEmpty() ? 0 : (totalPeriodGMV / monthlyGMV.size());

        // Prepare structured list for monthly breakdown table and JSON data for Chart.js
        List<Map<String, Object>> monthlyTableData = new ArrayList<>();
        List<String> chartLabels = new ArrayList<>();
        List<Double> chartValues = new ArrayList<>();
        List<Boolean> isCurrentMonthFlags = new ArrayList<>();

        Double prevVal = null;
        Double growthThisMonth = null;

        for (Map.Entry<Integer, Double> entry : monthlyGMV.entrySet()) {
            int m = entry.getKey();
            double val = entry.getValue();
            boolean isCur = (m == currentMonth);

            Map<String, Object> row = new HashMap<>();
            row.put("month", m);
            row.put("monthName", "Tháng " + m + (isCur ? " (Hiện tại)" : ""));
            row.put("isCurrent", isCur);
            row.put("revenue", val);

            double pct = totalPeriodGMV > 0 ? (val / totalPeriodGMV * 100.0) : 0;
            row.put("contributionPct", Math.round(pct * 10.0) / 10.0);

            if (prevVal != null && prevVal > 0) {
                double growth = ((val - prevVal) / prevVal) * 100.0;
                double roundedGrowth = Math.round(growth * 10.0) / 10.0;
                row.put("growthPct", roundedGrowth);
                if (isCur) growthThisMonth = roundedGrowth;
            } else if (prevVal != null && prevVal == 0 && val > 0) {
                row.put("growthPct", 100.0);
                if (isCur) growthThisMonth = 100.0;
            } else {
                row.put("growthPct", null);
            }
            prevVal = val;
            monthlyTableData.add(row);

            chartLabels.add("Tháng " + m + (isCur ? " (HT)" : ""));
            chartValues.add(val);
            isCurrentMonthFlags.add(isCur);
        }

        // Build simple JSON strings for Chart.js
        StringBuilder labelsJson = new StringBuilder("[");
        StringBuilder valuesJson = new StringBuilder("[");
        StringBuilder isCurrentJson = new StringBuilder("[");
        for (int i = 0; i < chartLabels.size(); i++) {
            if (i > 0) {
                labelsJson.append(",");
                valuesJson.append(",");
                isCurrentJson.append(",");
            }
            labelsJson.append("\"").append(chartLabels.get(i)).append("\"");
            valuesJson.append(chartValues.get(i));
            isCurrentJson.append(isCurrentMonthFlags.get(i));
        }
        labelsJson.append("]");
        valuesJson.append("]");
        isCurrentJson.append("]");

        request.setAttribute("currentMonth", currentMonth);
        request.setAttribute("currentYear", currentYear);
        request.setAttribute("totalCustomers", totalCustomers);
        request.setAttribute("totalStaffs", totalStaffs);
        request.setAttribute("totalCars", totalCars);
        request.setAttribute("thisMonthGMV", thisMonthGMV);
        request.setAttribute("monthlyGMV", monthlyGMV);
        request.setAttribute("maxGmv", maxGmv);
        request.setAttribute("totalPeriodGMV", totalPeriodGMV);
        request.setAttribute("avgMonthlyGMV", avgMonthlyGMV);
        request.setAttribute("growthThisMonth", growthThisMonth);
        request.setAttribute("monthlyTableData", monthlyTableData);
        request.setAttribute("labelsJson", labelsJson.toString());
        request.setAttribute("valuesJson", valuesJson.toString());
        request.setAttribute("isCurrentJson", isCurrentJson.toString());

        request.getRequestDispatcher("/views/admin-dashboard.jsp").forward(request, response);
    }

    private void exportRevenueCsv(HttpServletResponse response) throws IOException {
        response.setContentType("text/csv; charset=UTF-8");
        String filename = "Bao_cao_Doanh_thu_GMV_" + LocalDate.now() + ".csv";
        response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");

        // UTF-8 BOM so Excel opens it with correct Vietnamese accents
        response.getOutputStream().write(0xEF);
        response.getOutputStream().write(0xBB);
        response.getOutputStream().write(0xBF);

        PrintWriter writer = response.getWriter();
        writer.println("Thang,Nam,Doanh Thu GMV (VND),Ghi chu");

        Map<Integer, Double> map = dao.getMonthlyGMV();
        int curMonth = LocalDate.now().getMonthValue();
        int curYear = LocalDate.now().getYear();

        for (Map.Entry<Integer, Double> entry : map.entrySet()) {
            int m = entry.getKey();
            double val = entry.getValue();
            String note = (m == curMonth) ? "Thang hien tai" : "Da dong so";
            writer.printf("\"Tháng %d\",%d,%.0f,\"%s\"%n", m, curYear, val, note);
        }
        writer.flush();
    }
}
