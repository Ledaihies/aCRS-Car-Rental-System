package com.swp391.acrs.controller;

import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.UserDAO;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/**
 * URL Mapping: /customer/profile
 * Chức năng: Xem và cập nhật thông tin cá nhân khách hàng, đổi mật khẩu (xác thực mật khẩu cũ bằng BCrypt.checkpw).
 * Phương thức: doGet (nạp thông tin), doPost (cập nhật thông tin và mật khẩu mới).
 * DAO & Tables: UserDAO, CustomerProfileDAO -> Bảng Users, CustomerProfiles.
 */


@WebServlet(name = "CustomerProfileServlet", urlPatterns = { "/customer-profile" })
public class CustomerProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = session == null ? null : (User) session.getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (!isCustomer(currentUser)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn cần đăng nhập với quyền Khách hàng trước khi sử dụng dịch vụ");
            return;
        }

        User user = userDAO.getUserById(currentUser.getUserId());
        if (user == null) {
            // Alternative Flow A1: No matching results -> empty state message
            request.setAttribute("emptyState", true);
            request.getRequestDispatcher("/views/customer-profile.jsp").forward(request, response);
            return;
        }

        CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(currentUser.getUserId());
        if (profile == null) {
            profile = new CustomerProfile();
            profile.setUserId(currentUser.getUserId());
        }

        request.setAttribute("user", user);
        request.setAttribute("customerProfile", profile);
        copyFlashMessage(session, request, "successMessage");
        copyFlashMessage(session, request, "errorMessage");

        request.getRequestDispatcher("/views/customer-profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User currentUser = session == null ? null : (User) session.getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (!isCustomer(currentUser)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn cần đăng nhập trước khi sử dụng dịch vụ");
            return;
        }

        String fullName = trim(request.getParameter("fullName"));
        String phone = trim(request.getParameter("phone"));
        String citizenId = trim(request.getParameter("citizenId"));

        // Password change fields (UC12)
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        CustomerProfile profile = new CustomerProfile();
        profile.setUserId(currentUser.getUserId());
        profile.setCitizenId(citizenId);

        // Validation mapping
        Map<String, String> errors = new HashMap<>();

        // 1. Full name validation
        if (fullName == null || fullName.isBlank() || fullName.length() > 100) {
            errors.put("fullName", "Họ và tên không được để trống và tối đa 100 ký tự.");
        }

        // 2. Phone number validation (must be 10 digits starting with 0)
        if (phone == null || !phone.matches("^0[0-9]{9}$")) {
            errors.put("phone", "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.");
        }

        // 3. Citizen ID / Passport validation (BR-16)
        if (citizenId == null || citizenId.isBlank()) {
            errors.put("citizenId", "Số CCCD hoặc Hộ chiếu không được để trống.");
        } else if (!citizenId.matches("^[0-9]{12}$") && !citizenId.matches("^[A-Za-z0-9]{8,12}$")) {
            errors.put("citizenId", "Số định danh phải gồm đúng 12 chữ số CCCD hoặc mã Hộ chiếu hợp lệ (8-12 ký tự).");
        }

        // 4. Password change validation (if attempted)
        boolean isChangingPassword = currentPassword != null && !currentPassword.isBlank();
        if (isChangingPassword) {
            User userInDb = userDAO.getUserById(currentUser.getUserId());
            try {
                if (userInDb == null || !BCrypt.checkpw(currentPassword, userInDb.getPasswordHash())) {
                    errors.put("currentPassword", "Mật khẩu hiện tại không chính xác.");
                }
            } catch (Exception e) {
                errors.put("currentPassword", "Không thể kiểm tra mật khẩu hiện tại.");
            }

            if (newPassword == null || newPassword.length() < 6) {
                errors.put("newPassword", "Mật khẩu mới phải có ít nhất 6 ký tự.");
            } else if (currentPassword.equals(newPassword)) {
                errors.put("newPassword", "Mật khẩu mới không được trùng với mật khẩu hiện tại.");
            }

            if (confirmPassword == null || !confirmPassword.equals(newPassword)) {
                errors.put("confirmPassword", "Xác nhận mật khẩu mới không khớp.");
            }
        }

        // If there are validation errors -> Render inline errors (Exception E1)
        if (!errors.isEmpty()) {
            User formUser = new User();
            formUser.setUserId(currentUser.getUserId());
            formUser.setFullName(fullName != null ? fullName : "");
            formUser.setPhoneNumber(phone != null ? phone : "");
            formUser.setEmail(currentUser.getEmail());
            formUser.setAccountStatus(currentUser.getAccountStatus());

            request.setAttribute("user", formUser);
            request.setAttribute("customerProfile", profile);
            request.setAttribute("errors", errors);
            request.setAttribute("errorMessage", "Thông tin nhập không hợp lệ. Vui lòng kiểm tra các mục báo lỗi bên dưới.");

            request.getRequestDispatcher("/views/customer-profile.jsp").forward(request, response);
            return;
        }

        // Handle password change if requested
        if (isChangingPassword) {
            String newHash = BCrypt.hashpw(newPassword, BCrypt.gensalt());
            userDAO.updatePassword(currentUser.getUserId(), newHash);
        }

        // Update profile in DB
        try {
            boolean userUpdated = userDAO.updateUserBasicInfo(currentUser.getUserId(), fullName, phone);

            CustomerProfile existingProfile = customerProfileDAO.getCustomerProfileByUserId(currentUser.getUserId());
            boolean profileSaved;
            if (existingProfile != null) {
                profileSaved = customerProfileDAO.updateCustomerProfile(profile);
            } else {
                profileSaved = customerProfileDAO.createCustomerProfile(profile);
            }

            if (!userUpdated || !profileSaved) {
                session.setAttribute("errorMessage", "Không thể cập nhật hồ sơ cá nhân. Vui lòng thử lại sau.");
                response.sendRedirect(request.getContextPath() + "/customer-profile");
                return;
            }

            // Update user in session
            currentUser.setFullName(fullName);
            currentUser.setPhoneNumber(phone);
            session.setAttribute("user", currentUser);

            session.setAttribute("successMessage", "Cập nhật hồ sơ cá nhân thành công.");
        } catch (Exception exception) {
            String message = exception.getMessage() != null && exception.getMessage().toLowerCase().contains("unique")
                    ? "Số CCCD/Hộ chiếu này đã được sử dụng bởi một tài khoản khác."
                    : "Không thể lưu hồ sơ. Vui lòng thử lại sau.";
            session.setAttribute("errorMessage", message);
        }

        response.sendRedirect(request.getContextPath() + "/customer-profile");
    }

    private boolean isCustomer(User user) {
        return user != null && user.getRoleId() == 4;
    }

    private String trim(String value) {
        return value == null ? null : value.trim();
    }

    private void copyFlashMessage(HttpSession session, HttpServletRequest request, String key) {
        Object message = session.getAttribute(key);
        if (message != null) {
            request.setAttribute(key, message);
            session.removeAttribute(key);
        }
    }
}
