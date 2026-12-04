package com.swp391.acrs.controller;

import com.swp391.acrs.util.GoogleAuthConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.UUID;

/**
 * URL Mapping: /auth/google, /auth/google/callback
 * Chức năng: Đăng nhập bằng tài khoản Google (OAuth 2.0). Tiếp nhận Auth Code từ Google, lấy thông tin cá nhân và tạo tài khoản Customer nếu chưa tồn tại.
 * DAO & Tables: UserDAO -> Bảng Users (lưu GoogleId).
 */
@WebServlet(name = "GoogleAuthServlet", value = "/auth/google")
public class GoogleAuthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!GoogleAuthConfig.isConfigured()) {
            req.setAttribute("errorMessage",
                    "Đăng nhập Google chưa được cấu hình (thiếu biến môi trường ACRS_GOOGLE_CLIENT_ID / ACRS_GOOGLE_CLIENT_SECRET).");
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
            return;
        }

        // Sinh state token ngẫu nhiên để chống tấn công CSRF
        String state = UUID.randomUUID().toString();
        HttpSession session = req.getSession(true);
        session.setAttribute("oauth_state", state);

        // Tạo URL đăng nhập Google và chuyển hướng người dùng
        String googleAuthUrl = GoogleAuthConfig.buildGoogleAuthUrl(req, state);
        resp.sendRedirect(googleAuthUrl);
    }
}
