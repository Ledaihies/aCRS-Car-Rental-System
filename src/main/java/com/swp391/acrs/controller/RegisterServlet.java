package com.swp391.acrs.controller;

import com.swp391.acrs.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * URL Mapping: /register
 * Chức năng: Đăng ký tài khoản khách hàng mới (Customer - RoleId = 4).
 * Phương thức: doGet (hiển thị form), doPost (validate email/SĐT, băm mật khẩu bằng BCrypt, kích hoạt Active ngay).
 * DAO & Tables: UserDAO -> Bảng Users.
 */

@WebServlet(name = "RegisterServlet", value = "/register")
public class RegisterServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Nếu user truy cập /register bằng phương thức GET (gõ trực tiếp trên url), thì chuyển về trang đăng ký
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Set encoding để nhận tiếng Việt
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        // 1. Lấy dữ liệu từ form
        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String terms = request.getParameter("terms"); // Sẽ là "on" nếu được check

        // 2. Validate dữ liệu cơ bản
        if (fullName == null || phone == null || email == null || password == null || confirmPassword == null || terms == null) {
            request.setAttribute("errorMessage", "Vui lòng điền đầy đủ thông tin và đồng ý với điều khoản!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "Mật khẩu xác nhận không khớp!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 3. Kiểm tra email đã tồn tại chưa
        if (userDAO.checkEmailExist(email)) {
            request.setAttribute("errorMessage", "Email này đã được sử dụng. Vui lòng chọn email khác!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 4. Lưu xuống DB bằng mật khẩu đã mã hóa BCrypt
        String hashedPassword = org.mindrot.jbcrypt.BCrypt.hashpw(password, org.mindrot.jbcrypt.BCrypt.gensalt());
        boolean isSuccess = userDAO.registerCustomer(fullName, email, phone, hashedPassword);

        if (isSuccess) {
            // Nếu thành công, có thể chuyển hướng về trang đăng nhập kèm thông báo
            // Ở đây tạm thời chưa có login.jsp nên mình trả về lại trang register kèm thông báo thành công
            request.setAttribute("successMessage", "Đăng ký thành công! Vui lòng đăng nhập.");
            // Hoặc chuyển hướng: response.sendRedirect("login.jsp");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        } else {
            // Nếu lỗi DB
            request.setAttribute("errorMessage", "Đăng ký thất bại do lỗi hệ thống. Vui lòng thử lại!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}
