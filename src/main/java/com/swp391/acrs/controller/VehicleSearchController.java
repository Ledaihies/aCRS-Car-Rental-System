package com.swp391.acrs.controller;

import com.swp391.acrs.dao.CarBrandDAO;
import com.swp391.acrs.dao.CarTypeDAO;
import com.swp391.acrs.dao.SeatingCapacityDAO;
import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.CarBrand;
import com.swp391.acrs.model.CarType;
import com.swp391.acrs.model.SeatingCapacity;
import com.swp391.acrs.model.VehicleDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * URL Mapping: /search, /vehicles
 * Chức năng: Tìm kiếm và bộ lọc xe nâng cao theo ngày nhận/trả, địa điểm, hãng xe, phân khúc, số chỗ và mức giá.
 * Phương thức: doGet.
 * DAO & Tables: VehicleDAO, VehicleModelDAO -> Bảng Vehicles, VehicleModels, Bookings (kiểm tra xe bận).
 */

@WebServlet(name = "VehicleSearchController", urlPatterns = {"/vehicles", "/search-vehicles"})
public class VehicleSearchController extends HttpServlet {

    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CarBrandDAO brandDAO = new CarBrandDAO();
    private final CarTypeDAO typeDAO = new CarTypeDAO();
    private final SeatingCapacityDAO capacityDAO = new SeatingCapacityDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Nhận tham số tìm kiếm và bộ lọc từ Request
        String keyword = request.getParameter("keyword");
        
        Integer brandId = null;
        try {
            if (request.getParameter("brandId") != null && !request.getParameter("brandId").isEmpty()) {
                brandId = Integer.parseInt(request.getParameter("brandId"));
            }
        } catch (NumberFormatException ignored) {}

        Integer typeId = null;
        try {
            if (request.getParameter("typeId") != null && !request.getParameter("typeId").isEmpty()) {
                typeId = Integer.parseInt(request.getParameter("typeId"));
            }
        } catch (NumberFormatException ignored) {}

        Integer capacityId = null;
        try {
            if (request.getParameter("capacityId") != null && !request.getParameter("capacityId").isEmpty()) {
                capacityId = Integer.parseInt(request.getParameter("capacityId"));
            }
        } catch (NumberFormatException ignored) {}

        BigDecimal minPrice = null;
        try {
            if (request.getParameter("minPrice") != null && !request.getParameter("minPrice").isEmpty()) {
                minPrice = new BigDecimal(request.getParameter("minPrice"));
            }
        } catch (Exception ignored) {}

        BigDecimal maxPrice = null;
        try {
            if (request.getParameter("maxPrice") != null && !request.getParameter("maxPrice").isEmpty()) {
                maxPrice = new BigDecimal(request.getParameter("maxPrice"));
            }
        } catch (Exception ignored) {}

        String pickupDate = request.getParameter("pickupDate");
        String returnDate = request.getParameter("returnDate");

        // Validate ngày nhận & ngày trả
        String errorMessage = null;
        if (pickupDate != null && !pickupDate.trim().isEmpty() && returnDate != null && !returnDate.trim().isEmpty()) {
            try {
                java.time.LocalDateTime pDate = java.time.LocalDateTime.parse(pickupDate.trim());
                java.time.LocalDateTime rDate = java.time.LocalDateTime.parse(returnDate.trim());
                if (pDate.isBefore(java.time.LocalDateTime.now().minusMinutes(5))) {
                    errorMessage = "Thời gian nhận xe không được ở thời điểm quá khứ.";
                } else if (!rDate.isBefore(java.time.LocalDateTime.now().minusMinutes(5))) {
                    errorMessage = "Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày.";
                }
            } catch (Exception e) {
                errorMessage = "Định dạng thời gian nhận hoặc trả xe không hợp lệ.";
            }
        } else if (pickupDate != null && !pickupDate.trim().isEmpty()) {
            errorMessage = "Vui lòng chọn thêm ngày trả xe.";
        } else if (returnDate != null && !returnDate.trim().isEmpty()) {
            errorMessage = "Vui lòng chọn ngày nhận xe trước khi chọn ngày trả xe.";
        }

        // Validate khoảng giá: maxPrice >= minPrice
        if (minPrice != null && maxPrice != null && maxPrice.compareTo(minPrice) < 0) {
            errorMessage = "Mức giá 'Đến' phải lớn hơn hoặc bằng mức giá 'Từ'.";
        }

        // 2. Thực hiện truy vấn lọc dữ liệu
        List<VehicleDTO> vehicleList;
        if (errorMessage != null) {
            vehicleList = vehicleDAO.searchAndFilterVehicles(
                    keyword, brandId, typeId, capacityId, null, null, null, null
            );
            request.setAttribute("errorMessage", errorMessage);
        } else {
            vehicleList = vehicleDAO.searchAndFilterVehicles(
                    keyword, brandId, typeId, capacityId, minPrice, maxPrice, pickupDate, returnDate
            );
        }

        // 3. Tải danh mục hỗ trợ cho thanh bộ lọc bên trái (Sidebar Filter)
        List<CarBrand> brandList = brandDAO.getAllBrands();
        List<CarType> typeList = typeDAO.getAllTypes();
        List<SeatingCapacity> capacityList = capacityDAO.getAllCapacities();

        // 4. Đặt thuộc tính sang JSP và duy trì trạng thái tìm kiếm
        request.setAttribute("vehicleList", vehicleList);
        request.setAttribute("totalResults", vehicleList.size());
        request.setAttribute("brandList", brandList);
        request.setAttribute("typeList", typeList);
        request.setAttribute("capacityList", capacityList);

        request.setAttribute("selectedKeyword", keyword);
        request.setAttribute("selectedBrandId", brandId);
        request.setAttribute("selectedTypeId", typeId);
        request.setAttribute("selectedCapacityId", capacityId);
        request.setAttribute("selectedMinPrice", minPrice);
        request.setAttribute("selectedMaxPrice", maxPrice);
        request.setAttribute("selectedPickupDate", pickupDate);
        request.setAttribute("selectedReturnDate", returnDate);

        request.getRequestDispatcher("/vehicle-list.jsp").forward(request, response);
    }
}
