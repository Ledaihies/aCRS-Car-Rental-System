package com.swp391.acrs.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;

import java.io.IOException;

/**
 * CharacterEncodingFilter - Thiết lập mã hóa UTF-8 toàn cục cho tất cả Request & Response.
 * Đảm bảo các ký tự tiếng Việt (mô tả sự cố, ghi chú, họ tên...) luôn được giải mã chính xác,
 * ngăn ngừa lỗi phông chữ / Mojibake.
 */
@WebFilter(filterName = "CharacterEncodingFilter", urlPatterns = {"/*"})
public class CharacterEncodingFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        chain.doFilter(request, response);
    }
}
