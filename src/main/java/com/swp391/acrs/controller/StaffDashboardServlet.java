package com.swp391.acrs.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * URL Mapping: /staff, /staff/dashboard, /staff/station
 * Chức năng: Bàn làm việc tổng quan của Nhân viên bãi: theo dõi danh sách xe tại bãi, xe chuẩn bị giao trong ngày, xe chờ khách trả về.
 * Phương thức: doGet.
 * DAO & Tables: StaffStationDashboardDAO, VehicleDAO -> Bảng Bookings, Vehicles, DailyLotInspections.
 */
@WebServlet(name = "StaffDashboardServlet", value = "/staff-dashboard")
public class StaffDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String target = request.getContextPath() + "/staff/bookings";
        String search = request.getParameter("search");
        if (search != null && !search.isBlank()) {
            target += "?q=" + URLEncoder.encode(search.trim(), StandardCharsets.UTF_8);
        }
        response.sendRedirect(target);
    }
}
