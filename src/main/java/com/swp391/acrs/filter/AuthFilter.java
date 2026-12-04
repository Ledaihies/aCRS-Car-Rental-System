package com.swp391.acrs.filter;

import com.swp391.acrs.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * AuthFilter - Bộ lọc xác thực và phân quyền
 *
 * Bảo vệ các trang nội bộ, đảm bảo chỉ người dùng đã đăng nhập mới truy cập được.
 * Tự động chuyển hướng về /login nếu chưa đăng nhập.
 * Kiểm tra RoleId để ngăn Customer vào trang Manager/Staff và ngược lại.
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {"/manager/*", "/staff/*", "/admin/*", "/admin"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Chưa đăng nhập -> về trang login
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String requestURI = req.getRequestURI();

        // Ảnh chứng từ & biên bản giao xe (/staff/handover-evidence/image) được phép xem bởi Staff (3), Manager (2) và Admin (1)
        if (requestURI.contains("/handover-evidence/image") && (user.getRoleId() == 1 || user.getRoleId() == 2 || user.getRoleId() == 3)) {
            chain.doFilter(request, response);
            return;
        }

        // Kiểm tra phân quyền theo path
        if (requestURI.contains("/manager/") && user.getRoleId() != 2 && user.getRoleId() != 1) {
            // Không phải Manager hoặc Admin -> từ chối truy cập
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền truy cập trang này.");
            return;
        }

        if (requestURI.contains("/staff/") && user.getRoleId() != 3 && user.getRoleId() != 1) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền truy cập trang này.");
            return;
        }

        if ((requestURI.contains("/admin/") || requestURI.endsWith("/admin")) && user.getRoleId() != 1) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền truy cập trang này.");
            return;
        }

        // Hợp lệ -> cho tiếp tục
        chain.doFilter(request, response);
    }
}
