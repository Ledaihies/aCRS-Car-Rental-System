package com.swp391.acrs.controller;

import com.swp391.acrs.dao.UserDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.EmailUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.security.SecureRandom;

/**
 * URL Mapping: /forgot-password, /reset-password
 * Chức năng: Quên mật khẩu, gửi email mã token xác thực và đặt lại mật khẩu mới.
 * Phương thức: doGet (form nhập email / form đổi mật khẩu), doPost (xác thực token và cập nhật mật khẩu mới).
 * DAO & Tables: UserDAO -> Bảng Users.
 */
@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgot-password", "/auth/forgot-password"})
public class ForgotPasswordServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final SecureRandom random = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        // Nếu người dùng đã đăng nhập rồi thì chuyển về trang chủ
        if (session != null && session.getAttribute("user") != null) {
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }

        // Cho phép quay lại bước 1 (nhập lại email khác) nếu có ?step=1
        String stepParam = req.getParameter("step");
        if ("1".equals(stepParam) && session != null) {
            clearResetSession(session);
        }

        int currentStep = 1;
        if (session != null && session.getAttribute("fpStep") != null && !"1".equals(stepParam)) {
            currentStep = (Integer) session.getAttribute("fpStep");
        }
        req.setAttribute("step", currentStep);

        req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            action = "verifyEmail";
        }

        switch (action) {
            case "verifyEmail":
                handleVerifyEmail(req, resp);
                break;
            case "resendOtp":
                handleResendOtp(req, resp);
                break;
            case "resetPassword":
                handleResetPassword(req, resp);
                break;
            default:
                handleVerifyEmail(req, resp);
                break;
        }
    }

    private void handleVerifyEmail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email = req.getParameter("email");
        if (email == null || email.trim().isEmpty()) {
            req.setAttribute("step", 1);
            req.setAttribute("errorMessage", "Vui lòng nhập địa chỉ email đã đăng ký tài khoản.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        email = email.trim();
        User user = userDAO.getUserByEmail(email);

        if (user == null) {
            req.setAttribute("step", 1);
            req.setAttribute("inputEmail", email);
            req.setAttribute("errorMessage", "Không tìm thấy tài khoản nào được đăng ký với địa chỉ email này.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        if ("Locked".equalsIgnoreCase(user.getAccountStatus()) || "Inactive".equalsIgnoreCase(user.getAccountStatus())) {
            req.setAttribute("step", 1);
            req.setAttribute("inputEmail", email);
            req.setAttribute("errorMessage", "Tài khoản này đã bị khóa hoặc vô hiệu hóa. Vui lòng liên hệ bộ phận hỗ trợ.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        if (!EmailUtil.isConfigured()) {
            req.setAttribute("step", 1);
            req.setAttribute("inputEmail", email);
            req.setAttribute("errorMessage",
                    "Hệ thống chưa được cấu hình Gmail gửi thư (SMTP_EMAIL & SMTP_APP_PASSWORD trong EmailUtil.java).");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        String otp = String.format("%06d", random.nextInt(1000000));
        boolean sent = EmailUtil.sendOtpEmail(user.getEmail(), user.getFullName(), otp);

        if (!sent) {
            req.setAttribute("step", 1);
            req.setAttribute("inputEmail", email);
            req.setAttribute("errorMessage",
                    "Không thể gửi email OTP. Vui lòng kiểm tra lại cấu hình Gmail & Mật khẩu ứng dụng (App Password) trong EmailUtil.java.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        HttpSession session = req.getSession(true);
        session.setAttribute("fpStep", 2);
        session.setAttribute("fpOtp", otp);
        session.setAttribute("fpEmail", user.getEmail());
        session.setAttribute("fpUserId", user.getUserId());
        session.setAttribute("fpFullName", user.getFullName());
        session.setAttribute("fpOtpTime", System.currentTimeMillis());

        req.setAttribute("step", 2);
        req.setAttribute("successMessage",
                "Mã xác thực OTP đã được gửi đến email " + user.getEmail() + ". Vui lòng kiểm tra hộp thư đến (hoặc mục Spam).");
        req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
    }

    private void handleResendOtp(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("fpUserId") == null) {
            req.setAttribute("step", 1);
            req.setAttribute("errorMessage", "Phiên khôi phục đã hết hạn. Vui lòng nhập lại email của bạn.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        String email = (String) session.getAttribute("fpEmail");
        String fullName = (String) session.getAttribute("fpFullName");
        String otp = String.format("%06d", random.nextInt(1000000));

        boolean sent = EmailUtil.sendOtpEmail(email, fullName, otp);
        if (!sent) {
            req.setAttribute("step", 2);
            req.setAttribute("errorMessage", "Không thể gửi lại email OTP. Vui lòng thử lại sau.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        session.setAttribute("fpOtp", otp);
        session.setAttribute("fpOtpTime", System.currentTimeMillis());

        req.setAttribute("step", 2);
        req.setAttribute("successMessage", "Mã xác thực OTP mới đã được gửi tới " + email + "!");
        req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
    }

    private void handleResetPassword(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("fpUserId") == null || session.getAttribute("fpOtp") == null) {
            req.setAttribute("step", 1);
            req.setAttribute("errorMessage", "Phiên khôi phục mật khẩu đã hết hạn. Vui lòng nhập lại email.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        int userId = (Integer) session.getAttribute("fpUserId");
        String sessionOtp = (String) session.getAttribute("fpOtp");
        Long otpTime = (Long) session.getAttribute("fpOtpTime");

        // Kiểm tra thời hạn OTP (10 phút)
        if (otpTime != null && (System.currentTimeMillis() - otpTime > 10 * 60 * 1000L)) {
            clearResetSession(session);
            req.setAttribute("step", 1);
            req.setAttribute("errorMessage", "Mã xác thực OTP đã hết hạn sau 10 phút. Vui lòng thực hiện lại.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        String inputOtp = req.getParameter("otp");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (inputOtp == null || !sessionOtp.equals(inputOtp.trim())) {
            req.setAttribute("step", 2);
            req.setAttribute("errorMessage", "Mã xác thực OTP không chính xác. Vui lòng kiểm tra lại hộp thư email.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        if (newPassword == null || newPassword.length() < 6) {
            req.setAttribute("step", 2);
            req.setAttribute("inputOtp", inputOtp.trim());
            req.setAttribute("errorMessage", "Mật khẩu mới phải có độ dài tối thiểu 6 ký tự.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("step", 2);
            req.setAttribute("inputOtp", inputOtp.trim());
            req.setAttribute("errorMessage", "Mật khẩu xác nhận không khớp với mật khẩu mới.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        String newPasswordHash = BCrypt.hashpw(newPassword, BCrypt.gensalt());
        boolean updated = userDAO.updatePassword(userId, newPasswordHash);

        if (!updated) {
            req.setAttribute("step", 2);
            req.setAttribute("inputOtp", inputOtp.trim());
            req.setAttribute("errorMessage", "Có lỗi xảy ra khi cập nhật mật khẩu. Vui lòng thử lại.");
            req.getRequestDispatcher("/views/auth/forgot-password.jsp").forward(req, resp);
            return;
        }

        clearResetSession(session);
        resp.sendRedirect(req.getContextPath() + "/login?reset=success");
    }

    private void clearResetSession(HttpSession session) {
        session.removeAttribute("fpStep");
        session.removeAttribute("fpOtp");
        session.removeAttribute("fpEmail");
        session.removeAttribute("fpUserId");
        session.removeAttribute("fpFullName");
        session.removeAttribute("fpOtpTime");
    }
}
