package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.VehicleDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * URL Mapping: /vehicle-details, /car-details
 * Chức năng: Xem thông số kỹ thuật chi tiết của xe, tính toán tạm tính số tiền thuê và tiền cọc theo số ngày chọn.
 * Phương thức: doGet.
 * DAO & Tables: VehicleDAO -> Bảng Vehicles, VehicleModels, VehicleImages, RentalPriceConfigs.
 */

@WebServlet(name = "VehicleDetailController", urlPatterns = {"/vehicle-detail", "/car-details"})
public class VehicleDetailController extends HttpServlet {

    private final VehicleDAO vehicleDAO = new VehicleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/vehicles");
            return;
        }

        try {
            int vehicleId = Integer.parseInt(idParam);
            VehicleDTO vehicle = vehicleDAO.getVehicleDetailsById(vehicleId);

            if (vehicle == null) {
                response.sendRedirect(request.getContextPath() + "/vehicles?error=not_found");
                return;
            }

            // Lấy thêm 3 xe cùng phân khúc để gợi ý (Similar Vehicles)
            List<VehicleDTO> similarVehicles = vehicleDAO.getFeaturedVehicles(3);

            request.setAttribute("vehicle", vehicle);
            request.setAttribute("similarVehicles", similarVehicles);

            request.getRequestDispatcher("/car-details.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/vehicles");
        }
    }
}
