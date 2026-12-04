package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.Vehicle;
import com.swp391.acrs.model.VehicleDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

/**
 * URL Mapping: /checkout, /booking/confirm
 * Chức năng: Màn hình Checkout - kiểm tra xung đột xe (Conflict Booking), tạo bản ghi đơn đặt xe mới (Status = PendingPayment) và chuyển sang cổng thanh toán.
 * Phương thức: doGet (hiển thị đơn hàng), doPost (tạo đơn đặt xe).
 * DAO & Tables: BookingDAO, VehicleDAO -> Bảng Bookings, Vehicles.
 */
@WebServlet(name = "BookingConfirmationController", urlPatterns = {"/checkout", "/booking-confirm", "/create-booking", "/booking-details"})
public class BookingConfirmationController extends HttpServlet {

    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final BookingDAO bookingDAO = new BookingDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();
    private final com.swp391.acrs.dao.DepositSettlementDAO depositSettlementDAO = new com.swp391.acrs.dao.DepositSettlementDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String servletPath = request.getServletPath();
        if ("/booking-details".equals(servletPath)) {
            showBookingDetails(request, response);
        } else {
            showCheckoutPage(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String servletPath = request.getServletPath();
        if ("/create-booking".equals(servletPath)) {
            handleCreateBooking(request, response);
        } else {
            showCheckoutPage(request, response);
        }
    }

    // =========================================================================
    // 1. Hiển thị trang Checkout (Tính toán chi phí & Chuẩn bị đơn đặt)
    // =========================================================================
    private void showCheckoutPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String vehicleIdParam = request.getParameter("vehicleId");
        String pickupDateStr = request.getParameter("pickupDate");
        String returnDateStr = request.getParameter("returnDate");

        // Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            StringBuilder redirectUrl = new StringBuilder("/checkout");
            boolean hasParam = false;
            if (vehicleIdParam != null && !vehicleIdParam.trim().isEmpty()) {
                redirectUrl.append("?vehicleId=").append(URLEncoder.encode(vehicleIdParam.trim(), StandardCharsets.UTF_8));
                hasParam = true;
            }
            if (pickupDateStr != null && !pickupDateStr.trim().isEmpty()) {
                redirectUrl.append(hasParam ? "&" : "?").append("pickupDate=").append(URLEncoder.encode(pickupDateStr.trim(), StandardCharsets.UTF_8));
                hasParam = true;
            }
            if (returnDateStr != null && !returnDateStr.trim().isEmpty()) {
                redirectUrl.append(hasParam ? "&" : "?").append("returnDate=").append(URLEncoder.encode(returnDateStr.trim(), StandardCharsets.UTF_8));
            }

            response.sendRedirect(request.getContextPath() + "/login?redirect=" + URLEncoder.encode(redirectUrl.toString(), StandardCharsets.UTF_8));
            return;
        }

        if (vehicleIdParam == null || vehicleIdParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/vehicles");
            return;
        }

        try {
            int vehicleId = Integer.parseInt(vehicleIdParam.trim());
            VehicleDTO vehicle = vehicleDAO.getVehicleDetailsById(vehicleId);

            if (vehicle == null) {
                response.sendRedirect(request.getContextPath() + "/vehicles?error=not_found");
                return;
            }

            LocalDateTime pickupDate = null;
            LocalDateTime returnDate = null;

            try {
                if (pickupDateStr != null && !pickupDateStr.trim().isEmpty()) {
                    pickupDate = LocalDateTime.parse(pickupDateStr.trim());
                }
            } catch (Exception ignored) {}

            try {
                if (returnDateStr != null && !returnDateStr.trim().isEmpty()) {
                    returnDate = LocalDateTime.parse(returnDateStr.trim());
                }
            } catch (Exception ignored) {}

            if (pickupDate == null || pickupDate.isBefore(LocalDateTime.now().minusMinutes(5))) {
                pickupDate = LocalDateTime.now().plusDays(1).withHour(8).withMinute(0).withSecond(0).withNano(0);
            }
            if (returnDate == null || !returnDate.toLocalDate().isAfter(pickupDate.toLocalDate())) {
                returnDate = pickupDate.plusDays(1).withHour(20).withMinute(0).withSecond(0).withNano(0);
            }

            // Nếu xe đang bảo dưỡng / ngừng hoạt động và không còn xe khả dụng cùng mẫu, chặn vào trang thanh toán
            if ("Maintenance".equalsIgnoreCase(vehicle.getVehicleStatus())
                    || "Inactive".equalsIgnoreCase(vehicle.getVehicleStatus())
                    || "Deleted".equalsIgnoreCase(vehicle.getVehicleStatus())) {
                Vehicle altVehicle = bookingDAO.findAvailableVehicleForModel(
                        vehicle.getModelId(), Timestamp.valueOf(pickupDate), Timestamp.valueOf(returnDate), vehicleId);
                if (altVehicle == null) {
                    response.sendRedirect(request.getContextPath() + "/vehicle-detail?id=" + vehicleId);
                    return;
                }
            }

            long hours = ChronoUnit.HOURS.between(pickupDate, returnDate);
            long days = (long) Math.ceil(hours / 24.0);
            if (days < 1) days = 1;

            BigDecimal dailyPrice = vehicle.getBasePriceDaily() != null ? vehicle.getBasePriceDaily() : BigDecimal.ZERO;
            BigDecimal rentalAmount = dailyPrice.multiply(BigDecimal.valueOf(days));
            BigDecimal taxAmount = rentalAmount.multiply(BigDecimal.valueOf(0.10));
            BigDecimal depositAmount = vehicle.getDepositAmount() != null ? vehicle.getDepositAmount() : BigDecimal.ZERO;
            BigDecimal totalAmount = rentalAmount.add(taxAmount);

            request.setAttribute("taxAmount", taxAmount);

            CustomerProfile profile = customerProfileDAO.getCustomerProfileByUserId(user.getUserId());
            if (profile != null && profile.getCitizenId() != null) {
                request.setAttribute("citizenId", profile.getCitizenId());
            }

            java.time.format.DateTimeFormatter dtf = java.time.format.DateTimeFormatter.ofPattern("HH:mm dd-MM-yyyy");
            request.setAttribute("pickupDateDisplay", pickupDate.format(dtf));
            request.setAttribute("returnDateDisplay", returnDate.format(dtf));

            request.setAttribute("vehicle", vehicle);
            request.setAttribute("pickupDate", pickupDate.toString());
            request.setAttribute("returnDate", returnDate.toString());
            request.setAttribute("rentalDays", days);
            request.setAttribute("rentalAmount", rentalAmount);
            request.setAttribute("depositAmount", depositAmount);
            request.setAttribute("totalAmount", totalAmount);

            request.getRequestDispatcher("/checkout.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/vehicles");
        }
    }

    // =========================================================================
    // 2. Khởi tạo đơn đặt xe mới (UC15 - Create Booking với 15 phút tạm giữ xe)
    // =========================================================================
    private void handleCreateBooking(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String vehicleIdStr = request.getParameter("vehicleId");
        String pickupDateStr = request.getParameter("pickupDate");
        String returnDateStr = request.getParameter("returnDate");
        String citizenId = request.getParameter("citizenId");

        if (vehicleIdStr == null || pickupDateStr == null || returnDateStr == null) {
            response.sendRedirect(request.getContextPath() + "/vehicles");
            return;
        }

        try {
            int vehicleId = Integer.parseInt(vehicleIdStr.trim());
            VehicleDTO vehicle = vehicleDAO.getVehicleDetailsById(vehicleId);

            if (vehicle == null) {
                response.sendRedirect(request.getContextPath() + "/vehicles?error=not_found");
                return;
            }

            LocalDateTime pDate = LocalDateTime.parse(pickupDateStr.trim());
            LocalDateTime rDate = LocalDateTime.parse(returnDateStr.trim());

            if (pDate.isBefore(LocalDateTime.now().minusMinutes(5))) {
                request.setAttribute("errorMessage", "Thời gian nhận xe không được ở thời điểm quá khứ. Vui lòng chọn lại thời gian nhận xe từ thời điểm hiện tại trở đi!");
                showCheckoutPage(request, response);
                return;
            }

            if (!rDate.toLocalDate().isAfter(pDate.toLocalDate())) {
                request.setAttribute("errorMessage", "Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày.");
                showCheckoutPage(request, response);
                return;
            }

            Timestamp pickupTs = Timestamp.valueOf(pDate);
            Timestamp returnTs = Timestamp.valueOf(rDate);

            // Tự động tìm xe khả dụng trong nhóm xe thuộc Model này (ưu tiên xe người dùng đang xem, nếu bận thì tự động gán xe khác cùng mẫu)
            Vehicle assignedVehicle = bookingDAO.findAvailableVehicleForModel(vehicle.getModelId(), pickupTs, returnTs, vehicleId);
            if (assignedVehicle == null) {
                boolean isHolding = bookingDAO.isModelHolding(vehicle.getModelId(), pickupTs, returnTs);
                if (isHolding) {
                    request.setAttribute("errorMessage", "Mẫu xe này hiện đang được giữ chỗ trong khoảng thời gian bạn chọn. Vui lòng chọn xe khác hoặc đổi lịch trình.");
                } else {
                    request.setAttribute("errorMessage", "Mẫu xe này đã hết xe khả dụng trong khoảng thời gian bạn chọn. Vui lòng chọn mẫu xe khác hoặc đổi lịch trình.");
                }
                showCheckoutPage(request, response);
                return;
            }

            int actualVehicleId = assignedVehicle.getVehicleId();

            // Lưu/cập nhật hồ sơ khách hàng CCCD
            CustomerProfile profile = customerProfileDAO.getOrCreateCustomerProfile(user.getUserId(), citizenId);
            if (profile == null) {
                request.setAttribute("errorMessage", "Không thể cập nhật hồ sơ khách hàng. Vui lòng kiểm tra lại số CCCD.");
                showCheckoutPage(request, response);
                return;
            }

            // Tính toán chi phí
            long hours = ChronoUnit.HOURS.between(pDate, rDate);
            long days = (long) Math.ceil(hours / 24.0);
            if (days < 1) days = 1;

            BigDecimal dailyPrice = vehicle.getBasePriceDaily() != null ? vehicle.getBasePriceDaily() : BigDecimal.ZERO;
            BigDecimal rentalAmount = dailyPrice.multiply(BigDecimal.valueOf(days));
            BigDecimal taxAmount = rentalAmount.multiply(BigDecimal.valueOf(0.10));
            BigDecimal depositAmount = vehicle.getDepositAmount() != null ? vehicle.getDepositAmount() : BigDecimal.ZERO;
            BigDecimal totalAmount = rentalAmount.add(taxAmount);

            request.setAttribute("taxAmount", taxAmount);

            // Sinh mã đặt xe duy nhất định dạng BK-YYYYMMDD-XXXX
            String bookingCode = bookingDAO.generateUniqueBookingCode();

            // Khởi tạo đối tượng Booking (gán xe khả dụng và biển số tự động được phân bổ)
            Booking booking = new Booking();
            booking.setBookingCode(bookingCode);
            booking.setCustomerId(profile.getCustomerId());
            booking.setVehicleId(actualVehicleId);
            booking.setPolicyId(vehicle.getPolicyId() > 0 ? vehicle.getPolicyId() : 1);
            booking.setPickupDateTime(pickupTs);
            booking.setReturnDateTime(returnTs);
            booking.setPickupLocation(assignedVehicle.getParkingLocation() != null ? assignedVehicle.getParkingLocation() : (vehicle.getParkingLocation() != null ? vehicle.getParkingLocation() : "Bãi xe trung tâm"));
            booking.setReturnLocation(assignedVehicle.getParkingLocation() != null ? assignedVehicle.getParkingLocation() : (vehicle.getParkingLocation() != null ? vehicle.getParkingLocation() : "Bãi xe trung tâm"));
            booking.setDeliveryFee(BigDecimal.ZERO);
            booking.setRentalAmount(rentalAmount);
            booking.setDepositAmount(depositAmount);
            booking.setTotalAmount(totalAmount);
            
            // Trạng thái đơn: PendingPayment (Chờ thanh toán)
            booking.setBookingStatus("PendingPayment");
            
            // Tạm giữ chỗ xe 15 phút (PaymentHoldExpiresAt = NOW + 15 phút)
            Timestamp holdExpiresAt = new Timestamp(System.currentTimeMillis() + 15 * 60 * 1000);
            booking.setPaymentHoldExpiresAt(holdExpiresAt);

            // Lưu vào CSDL
            bookingDAO.createBooking(booking);

            // Chuyển tiếp sang màn hình chi tiết đơn đặt xe & giữ chỗ
            response.sendRedirect(request.getContextPath() + "/booking-details?code=" + URLEncoder.encode(bookingCode, StandardCharsets.UTF_8));

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Đã xảy ra lỗi khi khởi tạo đơn đặt xe: " + e.getMessage());
            showCheckoutPage(request, response);
        }
    }

    // =========================================================================
    // 3. Hiển thị thông tin đơn đặt xe & Đồng hồ đếm ngược 15 phút giữ chỗ
    // =========================================================================
    private void showBookingDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String code = request.getParameter("code");
        String idStr = request.getParameter("id");

        Booking booking = null;
        if (code != null && !code.trim().isEmpty()) {
            booking = bookingDAO.getBookingByCode(code.trim());
        } else if (idStr != null && !idStr.trim().isEmpty()) {
            try {
                booking = bookingDAO.getBookingById(Integer.parseInt(idStr.trim()));
            } catch (Exception ignored) {}
        }

        if (booking == null) {
            response.sendRedirect(request.getContextPath() + "/vehicles?error=booking_not_found");
            return;
        }

        // Tự động kiểm tra hủy nếu đơn ở trạng thái PendingPayment đã quá hạn 15 phút
        if ("PendingPayment".equalsIgnoreCase(booking.getBookingStatus())
                && booking.getPaymentHoldExpiresAt() != null
                && booking.getPaymentHoldExpiresAt().before(new java.util.Date())) {
            bookingDAO.cancelExpiredPendingBookings();
            booking = bookingDAO.getBookingById(booking.getBookingId());
        }

        VehicleDTO vehicle = vehicleDAO.getVehicleDetailsById(booking.getVehicleId());
        User customerUser = customerProfileDAO.getUserByCustomerId(booking.getCustomerId());

        // Nếu là khách hàng (RoleId == 4), chỉ được phép xem đơn đặt xe của chính mình
        if (user.getRoleId() == 4 && (customerUser == null || customerUser.getUserId() != user.getUserId())) {
            response.sendRedirect(request.getContextPath() + "/my-bookings");
            return;
        }

        long holdExpiresMillis = (booking.getPaymentHoldExpiresAt() != null) 
                ? booking.getPaymentHoldExpiresAt().getTime() 
                : (System.currentTimeMillis() + 15 * 60 * 1000);

        List<PaymentTransaction> transactions = paymentTransactionDAO.getTransactionsByBookingId(booking.getBookingId());
        com.swp391.acrs.model.DepositSettlement depositSettlement = depositSettlementDAO.getByBookingId(booking.getBookingId());

        request.setAttribute("booking", booking);
        request.setAttribute("vehicle", vehicle);
        request.setAttribute("customerUser", customerUser);
        request.setAttribute("holdExpiresMillis", holdExpiresMillis);
        request.setAttribute("paymentTransactions", transactions);
        request.setAttribute("depositSettlement", depositSettlement);
        request.setAttribute("paymentStatusParam", request.getParameter("payment"));
        request.setAttribute("errCodeParam", request.getParameter("errCode"));

        request.getRequestDispatcher("/booking-details.jsp").forward(request, response);
    }
}
