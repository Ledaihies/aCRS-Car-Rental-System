package com.swp391.acrs.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * URL Mapping: /admin/system-config
 * Chức năng: Cấu hình tham số vận hành hệ thống (ngưỡng giá tối thiểu BR-65, thời gian đệm giữ chỗ thanh toán, cọc tối thiểu).
 * Phương thức: doGet, doPost.
 * DAO & Tables: SystemConfigDAO -> Bảng SystemConfigs.
 */
@WebServlet(name = "AdminSystemConfigServlet", urlPatterns = {"/admin/system-config"})
public class AdminSystemConfigServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/admin");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/admin");
    }
}
