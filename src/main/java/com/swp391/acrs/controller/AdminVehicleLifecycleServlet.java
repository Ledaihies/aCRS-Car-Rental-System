package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminVehicleLifecycleDAO;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * URL Mapping: /admin/vehicle-lifecycle
 * Chức năng: Quản lý vòng đời trạng thái của phương tiện (Available -> Rented -> Maintenance -> Reserved) và theo dõi khấu hao đội xe.
 * Phương thức: doGet.
 * DAO & Tables: VehicleDAO -> Bảng Vehicles.
 */

@WebServlet(name = "AdminVehicleLifecycleServlet", urlPatterns = {"/admin/vehicles", "/admin/vehicles/detail"})
public class AdminVehicleLifecycleServlet extends HttpServlet {

    private AdminVehicleLifecycleDAO dao;

    @Override
    public void init() throws ServletException {
        dao = new AdminVehicleLifecycleDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
  // xác thực đăng nhập và phân quyền
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/auth/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user.getRoleId() != 1) { // 1 = Admin
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

        String servletPath = req.getServletPath();

        if ("/admin/vehicles/detail".equals(servletPath)) {
            handleVehicleDetail(req, resp);
        } else {
            handleVehicleList(req, resp);
        }
    }

    //quản lý danh sách đội xe
    private void handleVehicleList(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String search = req.getParameter("search");
        String status = req.getParameter("status");

        List<Map<String, Object>> vehicles = dao.getVehiclesLifecycleSummary(search, status);

        // Đếm tổng quan nhanh
        int totalVehicles = vehicles.size();
        int rentedCount = 0;
        int availableCount = 0;
        int maintenanceCount = 0;
        long totalFleetRentals = 0;

        for (Map<String, Object> v : vehicles) {
            String st = (String) v.get("VehicleStatus");
            if ("Rented".equalsIgnoreCase(st)) rentedCount++;
            else if ("Available".equalsIgnoreCase(st)) availableCount++;
            else if ("Maintenance".equalsIgnoreCase(st)) maintenanceCount++;

            Number rentals = (Number) v.get("TotalRentals");
            if (rentals != null) totalFleetRentals += rentals.longValue();
        }

        req.setAttribute("vehicles", vehicles);
        req.setAttribute("search", search);
        req.setAttribute("status", status != null ? status : "all");
        req.setAttribute("totalVehicles", totalVehicles);  //tổng số xe hiện có
        req.setAttribute("rentedCount", rentedCount);       //tổng số xe đang cho khách thuê
        req.setAttribute("availableCount", availableCount);  //số xe sẵn sàng tại bãi
        req.setAttribute("maintenanceCount", maintenanceCount);   // số xe đang nămg bảo dưỡng
        req.setAttribute("totalFleetRentals", totalFleetRentals);  // tổng số lượt xe đã từng lăn bánh

        req.getRequestDispatcher("/views/admin-vehicles.jsp").forward(req, resp);
    }

    //cụ thể vòng đời của 1 chiếc xe
    private void handleVehicleDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/admin/vehicles");
            return;
        }

        try {
            //kiểm tra tính hợp lệ đúng id của xe
            int vehicleId = Integer.parseInt(idStr.trim());
            //lấy toàn bộ thông tin của xe đó
            Map<String, Object> vehicle = dao.getVehicleLifecycleDetail(vehicleId);

            if (vehicle == null) {
                resp.sendRedirect(req.getContextPath() + "/admin/vehicles?error=not_found");
                return;
            }

            List<Map<String, Object>> rentals = dao.getVehicleRentalHistory(vehicleId);
            List<Map<String, Object>> incidents = dao.getVehicleIncidents(vehicleId);
            // Da bo luong kiem ke bai cuoi ngay
            List<Map<String, Object>> maintenances = dao.getVehicleMaintenances(vehicleId);

            req.setAttribute("vehicle", vehicle);
            req.setAttribute("rentals", rentals);  //Toàn bộ các hợp đồng khách đã từng thuê chiếc xe này, giá tiền, ngày nhận/trả thực tế, nhân viên giao và nhận xe.
            req.setAttribute("incidents", incidents);  // Toàn bộ các vụ tai nạn, đâm đụng, trầy xước, kèm chi phí bồi thường và thư viện ảnh hiện trường.
            // Bo inspections khoi attribute
            req.setAttribute("maintenances", maintenances);  // Lịch sử bảo dưỡng và đăng kiểm xe

            req.getRequestDispatcher("/views/admin-vehicle-detail.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/admin/vehicles");
        }
    }
}
