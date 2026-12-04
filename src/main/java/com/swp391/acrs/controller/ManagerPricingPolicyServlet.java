package com.swp391.acrs.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * URL Mapping: /manager/pricing-policy
 * Chức năng: Xem và quản lý cấu hình các gói chính sách giá thuê và tiền cọc theo dòng xe.
 * Phương thức: doGet, doPost.
 * DAO & Tables: RentalPricingPolicyDAO -> Bảng RentalPolicies, RentalPriceConfigs.
 */
@WebServlet(name = "ManagerPricingPolicyServlet", urlPatterns = {"/manager/pricing-policy"})
public class ManagerPricingPolicyServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/manager/vehicles");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/manager/vehicles");
    }
}
