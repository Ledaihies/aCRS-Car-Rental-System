package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminDashboardDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.DashboardMetrics;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
/**
 * URL Mapping: /manager/revenue
 * Chức năng: Báo cáo đối soát doanh thu quản lý: GMV, Lợi nhuận ròng, tiền khách đền bù sự cố, chi phí đi gara sửa chữa, đối soát 3 tab giao dịch khách - chi phí đội xe - quyết toán cọc.
 * Phương thức: doGet.
 * DAO & Tables: AdminDashboardDAO, PaymentTransactionDAO -> Bảng PaymentTransactions, VehicleMaintenances, DepositSettlements.
 */


@WebServlet(name = "ManagerRevenueServlet", urlPatterns = {"/manager/revenue"})
public class ManagerRevenueServlet extends HttpServlet {

    private final AdminDashboardDAO adminDashboardDAO = new AdminDashboardDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;
        if (user == null || (user.getRoleId() != 2 && user.getRoleId() != 1)) { // Manager (Role 2) hoặc Admin (Role 1)
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int currentYear = LocalDate.now().getYear();
        int currentMonth = LocalDate.now().getMonthValue();

        double thisMonthGMV = adminDashboardDAO.getThisMonthGMV();
        Map<Integer, Double> monthlyGMV = adminDashboardDAO.getMonthlyGMV();
        Map<Integer, Double> monthlyMaintenanceOnly = adminDashboardDAO.getMonthlyMaintenanceOnlyExpenses(currentYear);
        Map<Integer, Double> monthlyInspection = adminDashboardDAO.getMonthlyInspectionExpenses(currentYear);

        // Tổng chi phí vận hành từng tháng (Bảo dưỡng + Đăng kiểm)
        java.util.Map<Integer, Double> monthlyFleetExpense = new java.util.LinkedHashMap<>();
        for (Integer m : monthlyGMV.keySet()) {
            double maint = monthlyMaintenanceOnly.getOrDefault(m, 0.0);
            double insp = monthlyInspection.getOrDefault(m, 0.0);
            monthlyFleetExpense.put(m, maint + insp);
        }

        // Lợi nhuận ròng = GMV - Chi phí vận hành (Bảo dưỡng + Đăng kiểm)
        Map<Integer, Double> monthlyNetProfit = DashboardMetrics.calculateMonthlyNetProfit(monthlyGMV, monthlyFleetExpense);

        double thisMonthMaintenanceOnly = adminDashboardDAO.getThisMonthMaintenanceOnlyExpense();
        double thisMonthIncidentRepair = adminDashboardDAO.getThisMonthIncidentRepairExpense();
        double thisMonthRegularMaintenance = adminDashboardDAO.getThisMonthRegularMaintenanceExpense();
        double thisMonthDamageCompensation = adminDashboardDAO.getThisMonthDamageCompensation();
        double thisMonthInspection = adminDashboardDAO.getThisMonthInspectionExpense();
        double thisMonthFleetCost = thisMonthMaintenanceOnly + thisMonthInspection;

        double totalMaintenanceOnly = adminDashboardDAO.getTotalMaintenanceOnlyExpense();
        double totalIncidentRepair = adminDashboardDAO.getTotalIncidentRepairExpense();
        double totalRegularMaintenance = adminDashboardDAO.getTotalRegularMaintenanceExpense();
        double totalDamageCompensation = adminDashboardDAO.getTotalDamageCompensation();
        double totalInspection = adminDashboardDAO.getTotalInspectionExpense();
        double totalFleetCost = totalMaintenanceOnly + totalInspection;

        double thisMonthDamageNet = thisMonthDamageCompensation - thisMonthIncidentRepair;
        double totalDamageNet = totalDamageCompensation - totalIncidentRepair;

        double thisMonthNetProfit = DashboardMetrics.calculateNetProfit(thisMonthGMV, thisMonthFleetCost);

        Map<String, Double> segmentRevenue = adminDashboardDAO.getRevenueByVehicleType();
        Map<String, Double> dailyRevenue = adminDashboardDAO.getDailyRevenue(7);

        double totalDepositsHeld = adminDashboardDAO.getTotalDepositsHeld();
        double totalDepositsRefunded = adminDashboardDAO.getTotalDepositsRefunded();
        double totalRentalRevenue = adminDashboardDAO.getTotalRentalRevenue();
        List<PaymentTransaction> transactions = paymentTransactionDAO.getAllTransactions();
        List<Map<String, Object>> fleetExpenses = adminDashboardDAO.getFleetExpenseRecords();
        List<Map<String, Object>> damageSettlements = adminDashboardDAO.getCustomerDamageSettlementRecords();

        double maxGmv = 0;
        for (Double val : monthlyGMV.values()) {
            if (val > maxGmv) maxGmv = val;
        }
        if (maxGmv == 0) maxGmv = 1000000;

        request.setAttribute("managerPage", "revenue");
        request.setAttribute("currentYear", currentYear);
        request.setAttribute("currentMonth", currentMonth);
        request.setAttribute("thisMonthGMV", thisMonthGMV);
        request.setAttribute("thisMonthMaintenance", thisMonthMaintenanceOnly);
        request.setAttribute("thisMonthIncidentRepair", thisMonthIncidentRepair);
        request.setAttribute("thisMonthRegularMaintenance", thisMonthRegularMaintenance);
        request.setAttribute("thisMonthDamageCompensation", thisMonthDamageCompensation);
        request.setAttribute("thisMonthDamageNet", thisMonthDamageNet);
        request.setAttribute("thisMonthInspection", thisMonthInspection);
        request.setAttribute("thisMonthFleetCost", thisMonthFleetCost);

        request.setAttribute("totalMaintenance", totalMaintenanceOnly);
        request.setAttribute("totalIncidentRepair", totalIncidentRepair);
        request.setAttribute("totalRegularMaintenance", totalRegularMaintenance);
        request.setAttribute("totalDamageCompensation", totalDamageCompensation);
        request.setAttribute("totalDamageNet", totalDamageNet);
        request.setAttribute("totalInspection", totalInspection);
        request.setAttribute("totalFleetCost", totalFleetCost);

        request.setAttribute("thisMonthNetProfit", thisMonthNetProfit);
        request.setAttribute("monthlyGMV", monthlyGMV);
        request.setAttribute("monthlyMaintenance", monthlyMaintenanceOnly);
        request.setAttribute("monthlyInspection", monthlyInspection);
        request.setAttribute("monthlyFleetExpense", monthlyFleetExpense);
        request.setAttribute("monthlyNetProfit", monthlyNetProfit);
        request.setAttribute("segmentRevenue", segmentRevenue);
        request.setAttribute("dailyRevenue", dailyRevenue);
        request.setAttribute("maxGmv", maxGmv);
        request.setAttribute("totalDepositsHeld", totalDepositsHeld);
        request.setAttribute("totalDepositsRefunded", totalDepositsRefunded);
        request.setAttribute("totalRentalRevenue", totalRentalRevenue);
        request.setAttribute("transactions", transactions);
        request.setAttribute("fleetExpenses", fleetExpenses);
        request.setAttribute("damageSettlements", damageSettlements);

        request.getRequestDispatcher("/views/manager/manager-revenue.jsp").forward(request, response);
    }
}
