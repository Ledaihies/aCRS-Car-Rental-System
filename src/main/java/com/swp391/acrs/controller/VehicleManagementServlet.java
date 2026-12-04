package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.dao.CarBrandDAO;
import com.swp391.acrs.dao.CarTypeDAO;
import com.swp391.acrs.dao.SeatingCapacityDAO;
import com.swp391.acrs.model.RentalPolicy;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.Vehicle;
import com.swp391.acrs.model.VehicleDTO;
import com.swp391.acrs.model.VehicleModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * URL Mapping: /admin/vehicles
 * Chức năng: Quản lý xe của Admin: Thêm xe mới vào đội xe, sửa thông tin xe, số khung, số máy, biển số xe, cấu hình tiền cọc riêng cho từng xe.
 * Phương thức: doGet, doPost.
 * DAO & Tables: VehicleDAO, VehicleModelDAO -> Bảng Vehicles, VehicleModels, RentalPolicies.
 */
@MultipartConfig(maxFileSize = 10 * 1024 * 1024, maxRequestSize = 50 * 1024 * 1024)
@WebServlet(name = "VehicleManagementServlet", urlPatterns = {"/manager/vehicles"})
public class VehicleManagementServlet extends HttpServlet {

    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CarBrandDAO brandDAO = new CarBrandDAO();
    private final CarTypeDAO typeDAO = new CarTypeDAO();
    private final SeatingCapacityDAO capacityDAO = new SeatingCapacityDAO();

    // =========================================================================
    // Kiểm tra phân quyền: Chỉ Manager mới vào được
    // =========================================================================
    private boolean isManager(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return false;
        User user = (User) session.getAttribute("user");
        return user != null && user.getRoleId() == 2;
    }

    // =========================================================================
    // GET: UC51 - Hiển thị danh sách xe, tìm kiếm, lọc theo trạng thái
    // =========================================================================
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isManager(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String searchKeyword = req.getParameter("search");
        String statusFilter = req.getParameter("status");

        try {
            // Lấy danh sách xe từ DB (có tìm kiếm/lọc)
            List<VehicleDTO> vehicleList = vehicleDAO.getVehicleList(searchKeyword, statusFilter);

            // Lấy danh sách dùng cho form Thêm/Sửa xe
            List<VehicleModel> modelList    = vehicleDAO.getAllVehicleModels();
            List<?> brandList    = brandDAO.getAllBrands();
            List<?> typeList     = typeDAO.getAllTypes();
            List<?> capacityList = capacityDAO.getAllCapacities();
            List<RentalPolicy> policyList = vehicleDAO.getAllPolicies();

            req.setAttribute("vehicleList",   vehicleList);
            req.setAttribute("modelList",     modelList);
            req.setAttribute("brandList",     brandList);
            req.setAttribute("typeList",      typeList);
            req.setAttribute("capacityList",  capacityList);
            req.setAttribute("policyList",    policyList);
            req.setAttribute("searchKeyword", searchKeyword != null ? searchKeyword : "");
            req.setAttribute("statusFilter",  statusFilter  != null ? statusFilter  : "all");

            req.getRequestDispatcher("/views/manager/vehicle-list.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", "Không thể tải danh sách xe. Vui lòng thử lại sau.");
            req.getRequestDispatcher("/views/manager/vehicle-list.jsp").forward(req, resp);
        }
    }

    // =========================================================================
    // POST: Phân loại hành động qua parameter "action"
    //   action=add    -> UC52 Thêm xe mới
    //   action=update -> UC53 Cập nhật xe
    // =========================================================================
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        if (!isManager(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");

        if ("add".equals(action)) {
            handleAddVehicle(req, resp);
        } else if ("update".equals(action)) {
            handleUpdateVehicle(req, resp);
        } else if ("delete".equals(action)) {
            handleDeleteVehicle(req, resp);
        } else if ("reactivate".equals(action)) {
            handleReactivateVehicle(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/manager/vehicles");
        }
    }

    // =========================================================================
    // UC53 / BR-63 & BR-78 - Xóa mềm phương tiện & Kiểm soát toàn vẹn đội xe
    // =========================================================================
    private void handleDeleteVehicle(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String vehicleIdStr = req.getParameter("vehicleId");
            if (vehicleIdStr == null || vehicleIdStr.trim().isEmpty()) {
                throw new Exception("Không tìm thấy mã phương tiện để xóa.");
            }
            int vehicleId = Integer.parseInt(vehicleIdStr.trim());
            VehicleDTO vehicle = vehicleDAO.getVehicleById(vehicleId);
            if (vehicle == null) {
                throw new Exception("Phương tiện không tồn tại trong hệ thống.");
            }

            // BR-78: Kiểm tra ràng buộc hợp đồng và bảo dưỡng
            if (vehicleDAO.hasActiveDependencies(vehicleId)) {
                req.getSession().setAttribute("errorMessage", 
                    "Không thể ngừng kinh doanh xe [" + vehicle.getLicensePlate() + "]: Xe đang có hợp đồng hoạt động (InProgress), lịch hẹn đã cọc (Confirmed) hoặc đang trong xưởng bảo dưỡng (BR-78).");
                resp.sendRedirect(req.getContextPath() + "/manager/vehicles");
                return;
            }

            // BR-63: Thực hiện Soft Delete
            boolean deleted = vehicleDAO.softDeleteVehicle(vehicleId);
            if (deleted) {
                req.getSession().setAttribute("successMessage", 
                    "Đã chuyển xe [" + vehicle.getLicensePlate() + "] sang trạng thái Ngừng kinh doanh (Inactive) thành công (BR-63)!");
            } else {
                req.getSession().setAttribute("errorMessage", "Không thể cập nhật trạng thái xe. Xe có thể không tồn tại.");
            }
        } catch (Exception e) {
            req.getSession().setAttribute("errorMessage", "Lỗi xóa xe: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/manager/vehicles");
    }

    // =========================================================================
    // UC53 - Kích hoạt lại phương tiện từ trạng thái Ngừng kinh doanh (Reactivate)
    // =========================================================================
    private void handleReactivateVehicle(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String vehicleIdStr = req.getParameter("vehicleId");
            if (vehicleIdStr == null || vehicleIdStr.trim().isEmpty()) {
                throw new Exception("Không tìm thấy mã phương tiện để kích hoạt.");
            }
            int vehicleId = Integer.parseInt(vehicleIdStr.trim());
            VehicleDTO vehicle = vehicleDAO.getVehicleById(vehicleId);
            if (vehicle == null) {
                throw new Exception("Phương tiện không tồn tại trong hệ thống.");
            }

            boolean ok = vehicleDAO.reactivateVehicle(vehicleId);
            if (ok) {
                req.getSession().setAttribute("successMessage", 
                    "Đã kích hoạt lại xe [" + vehicle.getLicensePlate() + "] về trạng thái Sẵn sàng (Available) thành công!");
            } else {
                req.getSession().setAttribute("errorMessage", "Không thể kích hoạt lại xe. Vui lòng thử lại.");
            }
        } catch (Exception e) {
            req.getSession().setAttribute("errorMessage", "Lỗi kích hoạt xe: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/manager/vehicles");
    }

    // =========================================================================
    // UC52 - Xử lý thêm xe mới (form 3-section đầy đủ)
    // Section 1: VehicleModel (brandId, modelName, modelYear, typeId, capacityId, fuelType, transmission, fuelConsumption)
    // Section 2: RentalPriceConfig (basePriceDaily, basePriceHourly)
    // Section 3: Vehicle thực tế (licensePlate, color, status, odo, fuel, parkingLocation, images)
    // =========================================================================
    private void handleAddVehicle(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            // -- Lấy dữ liệu Section 3: Vehicle thực tế --
            Vehicle vehicle = buildVehicleFromRequest(req, 0);

            // -- Lấy dữ liệu Section 1: VehicleModel --
            String brandIdStr   = req.getParameter("brandId");
            String modelName    = req.getParameter("modelName");
            String modelYearStr = req.getParameter("modelYear");
            String typeIdStr    = req.getParameter("typeId");
            String capIdStr     = req.getParameter("capacityId");
            String policyIdStr  = req.getParameter("policyId");
            String transmission = req.getParameter("transmission");
            String fuelType     = req.getParameter("fuelType");
            String fuelConsumption = req.getParameter("fuelConsumption");

            // -- Lấy dữ liệu Section 2: Giá thuê --
            String priceDailyStr  = req.getParameter("basePriceDaily");
            String priceHourlyStr = req.getParameter("basePriceHourly");
            String depositAmountStr = req.getParameter("depositAmount");
            BigDecimal priceDaily  = (priceDailyStr  != null && !priceDailyStr.isEmpty())  ? new BigDecimal(priceDailyStr)  : BigDecimal.ZERO;
            BigDecimal priceHourly = (priceHourlyStr != null && !priceHourlyStr.isEmpty()) ? new BigDecimal(priceHourlyStr) : BigDecimal.ZERO;
            BigDecimal depositAmount = (depositAmountStr != null && !depositAmountStr.isEmpty()) ? new BigDecimal(depositAmountStr) : null;

            // E1: Validate cơ bản
            if (brandIdStr == null || brandIdStr.trim().isEmpty()) {
                req.setAttribute("errorMessage", "Vui lòng chọn hãng xe.");
                doGet(req, resp); return;
            }
            if (modelName == null || modelName.trim().isEmpty()) {
                req.setAttribute("errorMessage", "Vui lòng nhập tên dòng xe.");
                doGet(req, resp); return;
            }
            String validationError = validateVehicle(vehicle, false);
            if (validationError != null) {
                req.setAttribute("errorMessage", validationError);
                doGet(req, resp); return;
            }

            // Tạo VehicleModel object để truyền vào DAO
            VehicleModel model = new VehicleModel();
            model.setModelName(modelName.trim());
            if (modelYearStr != null && !modelYearStr.isEmpty())
                model.setModelYear(Integer.parseInt(modelYearStr));
            if (brandIdStr != null && !brandIdStr.isEmpty())
                model.setBrandId(Integer.parseInt(brandIdStr));
            if (typeIdStr != null && !typeIdStr.isEmpty())
                model.setTypeId(Integer.parseInt(typeIdStr));
            if (capIdStr != null && !capIdStr.isEmpty())
                model.setCapacityId(Integer.parseInt(capIdStr));
            if (policyIdStr != null && !policyIdStr.trim().isEmpty()) {
                try {
                    model.setPolicyId(Integer.parseInt(policyIdStr.trim()));
                } catch (NumberFormatException ignored) {}
            }
            model.setTransmission(transmission);
            model.setFuelType(fuelType);
            model.setFuelConsumption(fuelConsumption);

            // Gọi DAO tạo xe đầy đủ (model + price + vehicle)
            int newId = vehicleDAO.addFullVehicle(model, priceDaily, priceHourly, vehicle, depositAmount);

            // Xử lý upload ảnh cho xe mới (nếu có)
            java.util.List<String> newImageUrls = new java.util.ArrayList<>();
            String uploadDir = getServletContext().getRealPath("/assets/images/cars");
            java.io.File uploadFolder = new java.io.File(uploadDir);
            if (!uploadFolder.exists()) uploadFolder.mkdirs();

            java.util.Collection<Part> parts = req.getParts();
            for (Part part : parts) {
                if (!"vehicleImages".equals(part.getName())) continue;
                String submittedFileName = part.getSubmittedFileName();
                if (submittedFileName == null || submittedFileName.isBlank()) continue;
                if (part.getSize() == 0) continue;

                String ext = "";
                int dotIdx = submittedFileName.lastIndexOf('.');
                if (dotIdx >= 0) ext = submittedFileName.substring(dotIdx).toLowerCase();
                if (!ext.matches("\\.(jpg|jpeg|png|webp|gif|bmp|jfif|avif|svg|tiff|tif|heic)")) continue;

                String fileName = "vehicle_" + newId + "_" + java.util.UUID.randomUUID() + ext;
                String savePath = uploadDir + java.io.File.separator + fileName;
                part.write(savePath);

                String imageUrl = req.getContextPath() + "/assets/images/cars/" + fileName;
                newImageUrls.add(imageUrl);
            }
            if (!newImageUrls.isEmpty()) {
                vehicleDAO.addVehicleImages(newId, newImageUrls, true);
            }

            req.getSession().setAttribute("successMessage",
                "Thêm xe thành công! Mã xe: V" + String.format("%03d", newId)
                + " | Dòng xe: " + modelName);
            resp.sendRedirect(req.getContextPath() + "/manager/vehicles");

        } catch (Exception e) {
            req.setAttribute("errorMessage", e.getMessage());
            doGet(req, resp);
        }
    }

    // =========================================================================
    // UC53 - Xử lý cập nhật thông tin xe
    // =========================================================================
    private void handleUpdateVehicle(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            String vehicleIdStr = req.getParameter("vehicleId");
            if (vehicleIdStr == null || vehicleIdStr.trim().isEmpty()) {
                throw new Exception("Không tìm thấy mã xe để cập nhật.");
            }
            int vehicleId = Integer.parseInt(vehicleIdStr);
            Vehicle vehicle = buildVehicleFromRequest(req, vehicleId);

            // Kiểm tra dữ liệu
            String validationError = validateVehicle(vehicle, true);
            if (validationError != null) {
                req.setAttribute("errorMessage", validationError);
                doGet(req, resp);
                return;
            }

            // Lấy thêm dữ liệu giá thuê và thông số dòng xe
            String priceDailyStr  = req.getParameter("basePriceDaily");
            String priceHourlyStr = req.getParameter("basePriceHourly");
            String depositAmountStr = req.getParameter("depositAmount");
            BigDecimal priceDaily  = (priceDailyStr  != null && !priceDailyStr.isEmpty())  ? new BigDecimal(priceDailyStr)  : BigDecimal.ZERO;
            BigDecimal priceHourly = (priceHourlyStr != null && !priceHourlyStr.isEmpty()) ? new BigDecimal(priceHourlyStr) : BigDecimal.ZERO;
            BigDecimal depositAmount = (depositAmountStr != null && !depositAmountStr.isEmpty()) ? new BigDecimal(depositAmountStr) : null;

            // Gọi DAO cập nhật xe + giá
            boolean updated = vehicleDAO.updateVehicle(vehicle);

            // Cập nhật giá thuê (nếu có dữ liệu)
            if (priceDaily.compareTo(BigDecimal.ZERO) > 0 || priceHourly.compareTo(BigDecimal.ZERO) > 0) {
                vehicleDAO.updateRentalPrice(vehicle.getModelId(), priceDaily, priceHourly);
            }
            
            // Cập nhật tiền cọc (nếu có dữ liệu)
            if (depositAmount != null) {
                vehicleDAO.updateDepositAmount(vehicle.getModelId(), depositAmount);
            }

            // ── Xử lý upload ảnh mới ──
            java.util.List<String> newImageUrls = new java.util.ArrayList<>();
            String uploadDir = getServletContext().getRealPath("/assets/images/cars");
            java.io.File uploadFolder = new java.io.File(uploadDir);
            if (!uploadFolder.exists()) uploadFolder.mkdirs();

            java.util.Collection<Part> parts = req.getParts();
            for (Part part : parts) {
                if (!"vehicleImages".equals(part.getName())) continue;
                String submittedFileName = part.getSubmittedFileName();
                if (submittedFileName == null || submittedFileName.isBlank()) continue;
                if (part.getSize() == 0) continue;

                // Hỗ trợ tất cả định dạng ảnh phổ biến: JPG, JPEG, PNG, WEBP, GIF, BMP, JFIF, AVIF, SVG, TIFF, HEIC
                String ext = "";
                int dotIdx = submittedFileName.lastIndexOf('.');
                if (dotIdx >= 0) ext = submittedFileName.substring(dotIdx).toLowerCase();
                if (!ext.matches("\\.(jpg|jpeg|png|webp|gif|bmp|jfif|avif|svg|tiff|tif|heic)")) continue;

                String fileName = "vehicle_" + vehicleId + "_" + java.util.UUID.randomUUID() + ext;
                String savePath = uploadDir + java.io.File.separator + fileName;
                part.write(savePath);

                // URL truy cập từ browser
                String imageUrl = req.getContextPath() + "/assets/images/cars/" + fileName;
                newImageUrls.add(imageUrl);
            }

            if (!newImageUrls.isEmpty()) {
                // Ảnh đầu tiên trong lần upload mới trở thành primary nếu chưa có primary
                vehicleDAO.addVehicleImages(vehicleId, newImageUrls, false);
            }
            // ── End upload ảnh ──

            if (updated) {
                String successMsg = "Cập nhật thông tin xe thành công!";
                if (!newImageUrls.isEmpty()) {
                    successMsg += " Đã thêm " + newImageUrls.size() + " ảnh mới.";
                }
                req.getSession().setAttribute("successMessage", successMsg);
            } else {
                req.setAttribute("errorMessage", "Không tìm thấy xe để cập nhật.");
                doGet(req, resp);
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/manager/vehicles");

        } catch (Exception e) {
            req.setAttribute("errorMessage", e.getMessage());
            doGet(req, resp);
        }
    }


    // =========================================================================
    // Hàm hỗ trợ: Lấy và chuyển đổi dữ liệu form thành Vehicle object
    // =========================================================================
    private Vehicle buildVehicleFromRequest(HttpServletRequest req, int vehicleId) {
        Vehicle vehicle = new Vehicle();
        vehicle.setVehicleId(vehicleId);

        String modelIdStr = req.getParameter("modelId");
        if (modelIdStr != null && !modelIdStr.isEmpty()) {
            vehicle.setModelId(Integer.parseInt(modelIdStr));
        }

        vehicle.setLicensePlate(req.getParameter("licensePlate"));
        vehicle.setColor(req.getParameter("color"));

        String odoStr = req.getParameter("currentOdo");
        vehicle.setCurrentOdo(odoStr != null && !odoStr.isEmpty() ? Integer.parseInt(odoStr) : 0);

        String fuelStr = req.getParameter("currentFuelPercent");
        vehicle.setCurrentFuelPercent(fuelStr != null && !fuelStr.isEmpty() ? Integer.parseInt(fuelStr) : 100);

        vehicle.setVehicleStatus(req.getParameter("vehicleStatus"));
        
        // Công ty vận hành 1 bãi duy nhất: Bãi xe trung tâm (cố định không cho phép thay đổi)
        vehicle.setParkingLocation("Bãi xe trung tâm");
        String inspectionDateStr = req.getParameter("inspectionDate");
        if (inspectionDateStr != null && !inspectionDateStr.trim().isEmpty()) {
            try {
                vehicle.setInspectionDate(java.sql.Date.valueOf(inspectionDateStr));
            } catch (Exception e) {
                // Ignore invalid date format
            }
        }
        vehicle.setChassisNumber(req.getParameter("chassisNumber"));
        vehicle.setEngineNumber(req.getParameter("engineNumber"));

        return vehicle;
    }

    // =========================================================================
    // Hàm hỗ trợ: Validate dữ liệu xe (E1 trong UC52/UC53)
    // Trả về thông báo lỗi nếu có, null nếu hợp lệ
    // =========================================================================
    private String validateVehicle(Vehicle vehicle, boolean isUpdate) {
        if (isUpdate && vehicle.getModelId() <= 0) return "Vui lòng chọn mẫu xe.";
        if (vehicle.getLicensePlate() == null || vehicle.getLicensePlate().trim().isEmpty())
            return "Vui lòng nhập biển số xe.";
        if (vehicle.getColor() == null || vehicle.getColor().trim().isEmpty())
            return "Vui lòng nhập màu xe.";
        if (vehicle.getParkingLocation() == null || vehicle.getParkingLocation().trim().isEmpty())
            return "Vui lòng nhập vị trí đậu xe.";
        if (vehicle.getCurrentOdo() < 0) return "Số km hiện tại không hợp lệ.";
        if (vehicle.getCurrentFuelPercent() < 0 || vehicle.getCurrentFuelPercent() > 100)
            return "Mức nhiên liệu phải từ 0 đến 100%.";
        return null;
    }
}
