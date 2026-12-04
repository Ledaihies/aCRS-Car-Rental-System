package com.swp391.acrs.util;

import jakarta.servlet.http.HttpSession;

import java.util.Objects;
import java.util.UUID;

/**
 * Token chống CSRF lưu theo session cho các form quản trị (Admin/Manager).
 * Cùng cơ chế với handoverCsrf/precheckCsrf của phân hệ Staff.
 */
public final class CsrfTokens {

    public static final String SESSION_KEY = "adminCsrf";
    public static final String PARAM = "csrf";

    private CsrfTokens() {
    }

    /** Lấy (hoặc tạo mới) token của session hiện tại. */
    public static String token(HttpSession session) {
        Object t = session.getAttribute(SESSION_KEY);
        if (t == null) {
            t = UUID.randomUUID().toString();
            session.setAttribute(SESSION_KEY, t);
        }
        return t.toString();
    }

    /** Kiểm tra token gửi lên có khớp token trong session không. */
    public static boolean isValid(HttpSession session, String submitted) {
        if (session == null || submitted == null) {
            return false;
        }
        return Objects.equals(session.getAttribute(SESSION_KEY), submitted);
    }
}
