package com.swp391.acrs.controller;

import com.swp391.acrs.dao.CarBrandDAO;
import com.swp391.acrs.dao.CarTypeDAO;
import com.swp391.acrs.dao.SeatingCapacityDAO;
import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.CarBrand;
import com.swp391.acrs.model.CarType;
import com.swp391.acrs.model.SeatingCapacity;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.VehicleDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

/**
 * URL Mapping: /, /home
 * Chức năng: Trang chủ website - nạp danh sách xe nổi bật, xe mới và các chương trình ưu đãi cho khách.
 * Phương thức: doGet.
 * DAO & Tables: VehicleDAO, VehicleModelDAO -> Bảng Vehicles, VehicleModels.
 */
@WebServlet(name = "HomeController", urlPatterns = {"", "/home", "/index"})
public class HomeController extends HttpServlet {

    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CarBrandDAO brandDAO = new CarBrandDAO();
    private final CarTypeDAO typeDAO = new CarTypeDAO();
    private final SeatingCapacityDAO capacityDAO = new SeatingCapacityDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        // Nếu đã đăng nhập: Manager/Admin/Staff -> redirect về portal của họ
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            switch (user.getRoleId()) {
                case 1: resp.sendRedirect(req.getContextPath() + "/admin"); return;
                case 2: resp.sendRedirect(req.getContextPath() + "/manager/vehicles"); return;
                case 3: resp.sendRedirect(req.getContextPath() + "/staff/bookings"); return;
                // RoleId=4 (Customer) → ở lại trang chủ bình thường bên dưới
            }
        }

        // Customer hoặc khách chưa đăng nhập → load dữ liệu trang chủ
        List<VehicleDTO> featuredVehicles = vehicleDAO.getFeaturedVehicles(6);
        List<CarBrand> brandList = brandDAO.getAllBrands();
        List<CarType> typeList = typeDAO.getAllTypes();
        List<SeatingCapacity> capacityList = capacityDAO.getAllCapacities();

        req.setAttribute("featuredVehicles", featuredVehicles);
        req.setAttribute("brandList", brandList);
        req.setAttribute("typeList", typeList);
        req.setAttribute("capacityList", capacityList);

        req.getRequestDispatcher("/index.jsp").forward(req, resp);
    }
}
