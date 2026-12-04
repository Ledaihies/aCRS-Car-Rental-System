package com.swp391.acrs.controller;

import com.swp391.acrs.dao.ManagerDashboardDAO;
import com.swp391.acrs.dao.VehicleMaintenanceDAO;
import com.swp391.acrs.util.DashboardMetrics;
import com.swp391.acrs.util.MaintenanceRules;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.YearMonth;
import java.util.List;
import java.util.Map;
/**
 * URL Mapping: /manager, /manager/dashboard
 * Chức năng: Bảng điều khiển quản lý - theo dõi tổng quan tỷ lệ khai thác xe (Fleet Utilization), xe đang bảo dưỡng, xe quá hạn và cuốc xe active.
 * Phương thức: doGet.
 * DAO & Tables: ManagerDashboardDAO -> Bảng Bookings, Vehicles, VehicleMaintenances.
 */
@WebServlet(name = "ManagerDashboardServlet", value = "/manager/dashboard")
public class ManagerDashboardServlet extends HttpServlet {

    static final int REVENUE_MONTHS = 6;

    private final ManagerDashboardDAO dashboardDAO;
    private final VehicleMaintenanceDAO maintenanceDAO;

    public ManagerDashboardServlet() {
        this(new ManagerDashboardDAO(), new VehicleMaintenanceDAO());
    }

    ManagerDashboardServlet(ManagerDashboardDAO dashboardDAO, VehicleMaintenanceDAO maintenanceDAO) {
        this.dashboardDAO = dashboardDAO;
        this.maintenanceDAO = maintenanceDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        YearMonth current = YearMonth.now();
        Map<String, Integer> fleet = DashboardMetrics.fleet(Map.of());
        try {
            fleet = DashboardMetrics.fleet(dashboardDAO.vehicleStatusCounts());

            Map<String, Object> month = dashboardDAO.monthRevenue(current);
            BigDecimal completed = (BigDecimal) month.get("completedAmount");
            BigDecimal inProgress = (BigDecimal) month.get("inProgressAmount");
            request.setAttribute("monthRevenue", DashboardMetrics.sum(completed, inProgress));
            request.setAttribute("monthCompletedRevenue", completed);
            request.setAttribute("monthInProgressRevenue", inProgress);
            request.setAttribute("monthCompletedCount", month.get("completedCount"));
            request.setAttribute("monthInProgressCount", month.get("inProgressCount"));

            Map<String, BigDecimal> byMonth = dashboardDAO.revenueByMonth(current.minusMonths(REVENUE_MONTHS - 1), current);
            request.setAttribute("revenueSeries", DashboardMetrics.monthlySeries(byMonth, current, REVENUE_MONTHS));

            request.setAttribute("pendingIncidents", dashboardDAO.pendingIncidents());
            request.setAttribute("pendingSettlements", dashboardDAO.pendingSettlements());
            request.setAttribute("activeRentals", dashboardDAO.activeRentals());

            List<Map<String, Object>> dueSoon = maintenanceDAO.dueSoon(MaintenanceRules.DUE_SOON_KM);
            request.setAttribute("dueSoon", dueSoon.size() > 5 ? dueSoon.subList(0, 5) : dueSoon);
            request.setAttribute("dueSoonTotal", dueSoon.size());
            request.setAttribute("maintenanceSummary", maintenanceDAO.summary());
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không tải được đầy đủ số liệu tổng quan. Vui lòng thử lại sau.");
        }

        request.setAttribute("totalVehicles", fleet.get("total"));
        request.setAttribute("activeVehicles", fleet.get("active"));
        request.setAttribute("rentedVehicles", fleet.get("rented"));
        request.setAttribute("availableVehicles", fleet.get("available"));
        request.setAttribute("maintenanceVehicles", fleet.get("maintenance"));
        request.setAttribute("inactiveVehicles", fleet.get("inactive"));
        request.setAttribute("occupancyRate", DashboardMetrics.occupancyPercent(fleet.get("rented"), fleet.get("active")));
        request.setAttribute("currentMonthLabel", String.format("%02d/%d", current.getMonthValue(), current.getYear()));
        request.setAttribute("dueSoonKm", MaintenanceRules.DUE_SOON_KM);

        request.getRequestDispatcher("/views/manager/manager-dashboard.jsp").forward(request, response);
    }
}
