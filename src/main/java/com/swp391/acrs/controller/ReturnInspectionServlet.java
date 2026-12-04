package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.DepositSettlementDAO;
import com.swp391.acrs.dao.ExtraChargeDAO;
import com.swp391.acrs.dao.IncidentDamageDAO;
import com.swp391.acrs.dao.IncidentImageDAO;
import com.swp391.acrs.dao.InspectionDAO;
import com.swp391.acrs.dao.InspectionImageDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.dao.RentalExtensionDAO;
import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.DepositSettlement;
import com.swp391.acrs.model.ExtraCharge;
import com.swp391.acrs.model.IncidentDamageCase;
import com.swp391.acrs.model.InspectionReport;
import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.model.RentalExtension;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.Vehicle;
import com.swp391.acrs.util.FileUploadUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import com.swp391.acrs.util.SignatureImage;
import com.swp391.acrs.util.UploadStorage;

/**
 * URL Mapping: /staff/return-inspection
 * Chức năng: Nghiệm thu xe khách trả về bãi: đo số ODO thực tế, mức nhiên liệu, kiểm tra trầy xước ngoại thất, tự động tính phụ phí trễ hạn (calculateLateReturnFee) và ghi nhận sự cố hư hỏng.
 * Phương thức: doGet (form kiểm tra xe trả), doPost (lưu biên bản nghiệm thu).
 * DAO & Tables: BookingDAO, VehicleDAO, IncidentDamageDAO -> Bảng InspectionReports, Bookings, Vehicles.
 */


@WebServlet(name = "ReturnInspectionServlet", urlPatterns = { "/staff/return-inspection" })
@MultipartConfig(fileSizeThreshold = 32 * 1024 * 1024,
        maxFileSize = 32 * 1024 * 1024,
        maxRequestSize = 96 * 1024 * 1024
)
public class ReturnInspectionServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final InspectionDAO inspectionDAO = new InspectionDAO();
    private final InspectionImageDAO inspectionImageDAO = new InspectionImageDAO();
    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final IncidentDamageDAO incidentDamageDAO = new IncidentDamageDAO();
    private final IncidentImageDAO incidentImageDAO = new IncidentImageDAO();
    private final DepositSettlementDAO depositSettlementDAO = new DepositSettlementDAO();
    private final RentalExtensionDAO rentalExtensionDAO = new RentalExtensionDAO();
    private final ExtraChargeDAO extraChargeDAO = new ExtraChargeDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = null;
        User currentUser = null;
        try {
            session = request.getSession(false);
            currentUser = session == null ? null : (User) session.getAttribute("user");
        } catch (IllegalStateException e) {
            session = null;
            currentUser = null;
        }
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String bookingCode = request.getParameter("bookingCode");
        String bookingIdParam = request.getParameter("bookingId");
        String searchQuery = request.getParameter("searchQuery");
        Booking booking = null;

        // Xử lý tìm kiếm đa tiêu chí
        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            List<com.swp391.acrs.model.BookingSearchResult> searchResults = bookingDAO.searchActiveBookingsForReturn(searchQuery.trim());
            if (searchResults.size() == 1) {
                bookingCode = searchResults.get(0).getBookingCode();
            } else if (searchResults.size() > 1) {
                request.setAttribute("searchResults", searchResults);
                request.setAttribute("searchQuery", searchQuery.trim());
                request.setAttribute("infoMessage", "Tìm thấy " + searchResults.size() + " hợp đồng đang hoạt động khớp với: \"" + searchQuery.trim() + "\". Vui lòng chọn xe bên dưới.");
            } else {
                request.setAttribute("errorMessage", "Không tìm thấy hợp đồng nào đang hoạt động với từ khóa: \"" + searchQuery.trim() + "\" (Biển số xe, SĐT, Tên khách hoặc Mã booking).");
            }
        }

        if (bookingCode != null && !bookingCode.trim().isEmpty()) {
            booking = bookingDAO.getBookingByCode(bookingCode.trim());
        } else if (bookingIdParam != null && !bookingIdParam.trim().isEmpty()) {
            try {
                int bId = Integer.parseInt(bookingIdParam.trim());
                booking = bookingDAO.getBookingById(bId);
            } catch (NumberFormatException ignored) {}
        }

        boolean isAlreadyReturned = false;
        InspectionReport returnInspection = null;
        List<com.swp391.acrs.model.InspectionImage> returnImages = null;
        DepositSettlement settlement = null;
        List<IncidentDamageCase> damageCases = null;
        boolean isOverdue = false;
        String overdueDuration = null;

        if (booking != null) {
            // Tải danh sách sự cố đã ghi nhận trong chuyến đi (phục vụ đối soát cả khi đang trả và đã trả)
            damageCases = incidentDamageDAO.getCasesByBookingId(booking.getBookingId());
            if (damageCases != null) {
                for (IncidentDamageCase dc : damageCases) {
                    dc.setImages(incidentImageDAO.getImagesByCaseId(dc.getCaseId()));
                }
            }

            // Kiểm tra trạng thái quá hạn trả xe (Overdue)
            BigDecimal backendLateFee = BigDecimal.ZERO;
            long lateHours = 0;
            String lateFeeNote = "Trả đúng giờ (Không phụ thu)";
            if (booking.getReturnDateTime() != null) {
                java.util.Date now = new java.util.Date();
                if (booking.getReturnDateTime().before(now)) {
                    isOverdue = true;
                    long diffMillis = now.getTime() - booking.getReturnDateTime().getTime();
                    long hours = diffMillis / (1000 * 60 * 60);
                    long mins = (diffMillis / (1000 * 60)) % 60;
                    overdueDuration = (hours > 0 ? (hours + " giờ ") : "") + mins + " phút";
                }
                BigDecimal vehicleHourlyRate = null;
                try {
                    com.swp391.acrs.model.VehicleDTO vDto = vehicleDAO.getVehicleById(booking.getVehicleId());
                    if (vDto != null) {
                        if (vDto.getBasePriceHourly() != null && vDto.getBasePriceHourly().compareTo(BigDecimal.ZERO) > 0) {
                            vehicleHourlyRate = vDto.getBasePriceHourly();
                        } else if (vDto.getLateFeePerHour() != null && vDto.getLateFeePerHour().compareTo(BigDecimal.ZERO) > 0) {
                            vehicleHourlyRate = vDto.getLateFeePerHour();
                        } else if (vDto.getBasePriceDaily() != null && vDto.getBasePriceDaily().compareTo(BigDecimal.ZERO) > 0) {
                            vehicleHourlyRate = vDto.getBasePriceDaily().divide(BigDecimal.TEN, 0, java.math.RoundingMode.HALF_UP);
                        }
                    }
                } catch (Exception ignored) {}
                if (vehicleHourlyRate == null || vehicleHourlyRate.compareTo(BigDecimal.ZERO) <= 0) {
                    vehicleHourlyRate = (booking.getRentalAmount() != null && booking.getRentalAmount().compareTo(BigDecimal.ZERO) > 0)
                            ? booking.getRentalAmount().divide(BigDecimal.TEN, 0, java.math.RoundingMode.HALF_UP)
                            : new BigDecimal("100000");
                }
                backendLateFee = com.swp391.acrs.util.PricingRules.calculateLateReturnFee(booking.getReturnDateTime(), now, vehicleHourlyRate);
                lateHours = com.swp391.acrs.util.PricingRules.calculateLateHours(booking.getReturnDateTime(), now);
                lateFeeNote = com.swp391.acrs.util.PricingRules.getLateReturnFeeNote(booking.getReturnDateTime(), now, vehicleHourlyRate);
                request.setAttribute("hourlyRate", vehicleHourlyRate);
            }
            request.setAttribute("isOverdue", isOverdue);
            request.setAttribute("overdueDuration", overdueDuration);
            request.setAttribute("backendLateFee", backendLateFee);
            request.setAttribute("lateHours", lateHours);
            request.setAttribute("lateFeeNote", lateFeeNote);

            if ("calculate_late_fee".equals(request.getParameter("action"))) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write(String.format("{\"lateFee\":%s,\"lateHours\":%d,\"isOverdue\":%b,\"note\":\"%s\"}",
                        backendLateFee.toPlainString(), lateHours, isOverdue, lateFeeNote.replace("\"", "\\\"")));
                return;
            }

            boolean hasReturn = inspectionDAO.hasReturnInspectionByBookingId(booking.getBookingId());
            boolean isCompleted = "Completed".equalsIgnoreCase(booking.getBookingStatus());

            if (hasReturn || isCompleted) {
                // Đơn đã nghiệm thu thu hồi xe (đang chờ Quản lý đóng HĐ hoặc đã hoàn tất)
                isAlreadyReturned = true;
                returnInspection = inspectionDAO.getReturnInspectionByBookingId(booking.getBookingId());
                if (returnInspection != null) {
                    returnImages = inspectionImageDAO.getImagesByInspectionId(returnInspection.getInspectionId());
                }
                settlement = depositSettlementDAO.getByBookingId(booking.getBookingId());
                List<ExtraCharge> extraCharges = extraChargeDAO.getExtraChargesByBookingId(booking.getBookingId());
                request.setAttribute("extraCharges", extraCharges);

                if (isCompleted) {
                    request.setAttribute("infoMessage", "Đơn đặt xe " + booking.getBookingCode() + " đã hoàn tất toàn bộ quy trình và đã được Quản lý Đóng hợp đồng thành công (Status: Completed).");
                } else {
                    request.setAttribute("infoMessage", "Đơn đặt xe " + booking.getBookingCode() + " đã hoàn tất biên bản nghiệm thu xe trả lúc tiếp nhận. Hiện đang chờ Quản lý xử lý quyết toán & đóng hợp đồng.");
                }
            } else {
                // Đơn đang thuê và chờ lập biên bản trả xe
                if (!"InProgress".equalsIgnoreCase(booking.getBookingStatus())) {
                    request.setAttribute("errorMessage", "Đơn đặt xe " + booking.getBookingCode() + " có trạng thái " + booking.getBookingStatus() + ", chỉ có thể thu hồi xe cho đơn đang ở trạng thái Đang thuê (In Progress).");
                    booking = null;
                } else if (inspectionDAO.getPreHandoverInspectionByBookingId(booking.getBookingId()) == null) {
                    request.setAttribute("errorMessage", "Booking " + booking.getBookingCode() + " chưa có biên bản bàn giao xe ban đầu (PreHandover). Vui lòng kiểm tra lại quy trình giao xe.");
                    booking = null;
                }
            }
        } else if (bookingCode != null && !bookingCode.trim().isEmpty() && (searchQuery == null || searchQuery.trim().isEmpty())) {
            request.setAttribute("errorMessage", "Không tìm thấy thông tin đơn đặt xe với mã: " + bookingCode.trim());
        }

        // Tải danh sách hợp đồng hoạt động chi tiết phục vụ dropdown và gợi ý
        List<com.swp391.acrs.model.BookingSearchResult> activeBookings = bookingDAO.searchActiveBookingsForReturn(null);
        request.setAttribute("activeReturnList", activeBookings);

        List<Booking> eligibleBookings = bookingDAO.getEligibleReturnBookings();
        request.setAttribute("allBookings", eligibleBookings);

        if (booking == null && (request.getAttribute("searchResults") == null)) {
            request.setAttribute("pendingBookings", activeBookings);
        }

        // Danh sách 5 xe vừa hoàn tất thu hồi gần đây để Staff dễ theo dõi
        List<Booking> recentReturns = bookingDAO.getRecentReturnedBookings(5);
        request.setAttribute("recentReturns", recentReturns);

        if (session != null) {
            try {
                String success = (String) session.getAttribute("successMessage");
                String error = (String) session.getAttribute("errorMessage");
                if (success != null) {
                    request.setAttribute("successMessage", success);
                    session.removeAttribute("successMessage");
                }
                if (error != null) {
                    request.setAttribute("errorMessage", error);
                    session.removeAttribute("errorMessage");
                }
            } catch (IllegalStateException ignored) {}
        }

        if (booking != null) {
            Vehicle vehicle = vehicleDAO.getVehicleEntityById(booking.getVehicleId());
            User customer = customerProfileDAO.getUserByCustomerId(booking.getCustomerId());
            InspectionReport preHandover = inspectionDAO.getPreHandoverInspectionByBookingId(booking.getBookingId());

            request.setAttribute("booking", booking);
            request.setAttribute("vehicle", vehicle);
            request.setAttribute("customer", customer);
            request.setAttribute("preHandover", preHandover);
            request.setAttribute("isAlreadyReturned", isAlreadyReturned);
            request.setAttribute("returnInspection", returnInspection);
            request.setAttribute("returnImages", returnImages);
            request.setAttribute("settlement", settlement);
            request.setAttribute("damageCases", damageCases);



            //tiền gia hạn xe
            BigDecimal approvedExtensionFee = rentalExtensionDAO.getApprovedExtensionFeeByBookingId(booking.getBookingId());
            List<RentalExtension> approvedExtensions = rentalExtensionDAO.getApprovedExtensionsByBookingId(booking.getBookingId());
            request.setAttribute("approvedExtensionFee", approvedExtensionFee);
            request.setAttribute("approvedExtensions", approvedExtensions);

            // Giao dịch thanh toán bù phát sinh vượt cọc (Extra Compensation)
            BigDecimal extraPaidAmount = paymentTransactionDAO.getExtraCompensationPaid(booking.getBookingId());
            boolean extraPaid = extraPaidAmount != null && extraPaidAmount.compareTo(BigDecimal.ZERO) > 0;
            request.setAttribute("extraPaidAmount", extraPaidAmount);
            request.setAttribute("extraPaid", extraPaid);

            String step = request.getParameter("step");
            if ("extra_payment".equals(step)) {
                String extraAmountParam = request.getParameter("amount");
                BigDecimal extraAmount = parseBigDecimal(extraAmountParam);
                request.setAttribute("step", "extra_payment");
                request.setAttribute("extraAmount", extraAmount);
            }

            if ("save_return_draft".equals(request.getParameter("action"))) {
                int bId = 0;
                try {
                    bId = Integer.parseInt(request.getParameter("bookingId"));
                } catch (Exception ignored) {}
                if (bId > 0) {
                    HttpSession sess = request.getSession(true);
                    Map<String, Object> draft = new HashMap<>();
                    draft.put("odoReading", request.getParameter("odoReading"));
                    draft.put("fuelPercent", request.getParameter("fuelPercent"));
                    draft.put("hasDamage", request.getParameter("hasDamage"));
                    draft.put("damageType", request.getParameter("damageType"));
                    draft.put("damageDescription", request.getParameter("damageDescription"));
                    draft.put("estimatedRepairCost", request.getParameter("estimatedRepairCost"));
                    draft.put("tollFee", request.getParameter("tollFee"));
                    draft.put("cleaningFee", request.getParameter("cleaningFee"));
                    draft.put("smokingFee", request.getParameter("smokingFee"));
                    draft.put("extensionFee", request.getParameter("extensionFee"));
                    draft.put("incidentDepreciationFee", request.getParameter("incidentDepreciationFee"));
                    draft.put("staffIncidentAssessment", request.getParameter("staffIncidentAssessment"));
                    draft.put("customerSignature", request.getParameter("customerSignature"));
                    draft.put("signatureData", request.getParameter("signatureData"));
                    sess.setAttribute("returnDraft_" + bId, draft);
                }
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":true}");
                return;
            }

            if ("check_extra_payment_status".equals(request.getParameter("action"))) {
                if (extraPaid && !inspectionDAO.hasReturnInspectionByBookingId(booking.getBookingId())) {
                    int sId = currentUser != null ? currentUser.getUserId() : 1;
                    completeReturnFromDraft(request, booking, sId, extraPaidAmount);
                }
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"paid\":" + extraPaid + ",\"amount\":" + (extraPaidAmount != null ? extraPaidAmount : 0) + ",\"redirect\":\"" + request.getContextPath() + "/staff/return-inspection?bookingId=" + booking.getBookingId() + "\"}");
                return;
            }

            if ("confirm_extra_payment_ajax".equals(request.getParameter("action"))) {
                BigDecimal amount = parseBigDecimal(request.getParameter("amount"));
                BigDecimal alreadyPaid = paymentTransactionDAO.getExtraCompensationPaid(booking.getBookingId());
                if (alreadyPaid == null) alreadyPaid = BigDecimal.ZERO;
                if (amount.compareTo(BigDecimal.ZERO) > 0 && alreadyPaid.compareTo(amount) < 0) {
                    PaymentTransaction pt = new PaymentTransaction();
                    pt.setBookingId(booking.getBookingId());
                    pt.setTransactionRef("VQR_EXTRA_" + booking.getBookingCode() + "_" + System.currentTimeMillis() + "_" + (int)(Math.random() * 9000 + 1000));
                    pt.setPaymentMethod("VietQR MBBank");
                    pt.setTransactionType("Extra_Charge_Pay");
                    pt.setAmount(amount);
                    pt.setTransactionStatus("Success");
                    pt.setBankCode("MBBank");
                    pt.setPayDate(new java.util.Date());
                    paymentTransactionDAO.createTransaction(pt);
                }
                int sId = currentUser != null ? currentUser.getUserId() : 1;
                completeReturnFromDraft(request, booking, sId, amount);
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":true,\"redirect\":\"" + request.getContextPath() + "/staff/return-inspection?bookingId=" + booking.getBookingId() + "\"}");
                return;
            }

            // Phục hồi dữ liệu form đã nhập từ session nếu có (khi quay lại từ trang thanh toán bổ sung)
            if (session != null) {
                @SuppressWarnings("unchecked")
                Map<String, Object> returnDraft = (Map<String, Object>) session.getAttribute("returnDraft_" + booking.getBookingId());
                if (returnDraft != null) {
                    if (request.getAttribute("enteredOdo") == null && returnDraft.get("odoReading") != null) {
                        request.setAttribute("enteredOdo", returnDraft.get("odoReading"));
                    }
                    if (request.getAttribute("enteredFuel") == null && returnDraft.get("fuelPercent") != null) {
                        request.setAttribute("enteredFuel", returnDraft.get("fuelPercent"));
                    }
                    if (request.getAttribute("enteredSignature") == null && returnDraft.get("customerSignature") != null) {
                        request.setAttribute("enteredSignature", returnDraft.get("customerSignature"));
                    }
                    if (returnDraft.get("signatureData") != null) {
                        request.setAttribute("enteredSignatureData", returnDraft.get("signatureData"));
                    }
                    if (request.getAttribute("enteredDamageType") == null && returnDraft.get("damageType") != null) {
                        request.setAttribute("enteredDamageType", returnDraft.get("damageType"));
                    }
                    if (request.getAttribute("enteredDamageDesc") == null && returnDraft.get("damageDescription") != null) {
                        request.setAttribute("enteredDamageDesc", returnDraft.get("damageDescription"));
                    }
                    if (request.getAttribute("enteredEstimatedCost") == null && returnDraft.get("estimatedRepairCost") != null) {
                        request.setAttribute("enteredEstimatedCost", returnDraft.get("estimatedRepairCost"));
                    }
                    if (request.getAttribute("enteredTollFee") == null && returnDraft.get("tollFee") != null) {
                        request.setAttribute("enteredTollFee", returnDraft.get("tollFee"));
                    }
                    if (request.getAttribute("enteredCleaningFee") == null && returnDraft.get("cleaningFee") != null) {
                        request.setAttribute("enteredCleaningFee", returnDraft.get("cleaningFee"));
                    }
                    if (request.getAttribute("enteredSmokingFee") == null && returnDraft.get("smokingFee") != null) {
                        request.setAttribute("enteredSmokingFee", returnDraft.get("smokingFee"));
                    }
                    if (returnDraft.get("hasDamage") != null) {
                        request.setAttribute("enteredHasDamage", returnDraft.get("hasDamage"));
                    }
                    if (request.getAttribute("enteredIncidentDepreciation") == null && returnDraft.get("incidentDepreciationFee") != null) {
                        request.setAttribute("enteredIncidentDepreciation", returnDraft.get("incidentDepreciationFee"));
                    }
                    if (request.getAttribute("enteredStaffIncidentAssessment") == null && returnDraft.get("staffIncidentAssessment") != null) {
                        request.setAttribute("enteredStaffIncidentAssessment", returnDraft.get("staffIncidentAssessment"));
                    }
                }
            }
        }

        request.getRequestDispatcher("/views/staff-return.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = null;
        User currentStaff = null;
        try {
            session = request.getSession(false);
            currentStaff = session == null ? null : (User) session.getAttribute("user");
        } catch (IllegalStateException e) {
            session = null;
            currentStaff = null;
        }
        if (currentStaff == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (currentStaff.getRoleId() != 3 && currentStaff.getRoleId() != 1) {
            request.setAttribute("errorMessage", "Chỉ tài khoản Nhân viên (Staff) mới được lập biên bản trả xe.");
            doGet(request, response);
            return;
        }
        int staffId = currentStaff.getUserId();

        String action = getParam(request, "action");
        if ("save_return_draft".equals(action)) {
            int bId = 0;
            try {
                bId = Integer.parseInt(getParam(request, "bookingId"));
            } catch (Exception ignored) {}
            if (bId > 0 && session != null) {
                Map<String, Object> draft = new HashMap<>();
                draft.put("odoReading", getParam(request, "odoReading"));
                draft.put("fuelPercent", getParam(request, "fuelPercent"));
                draft.put("hasDamage", getParam(request, "hasDamage"));
                draft.put("damageType", getParam(request, "damageType"));
                draft.put("damageDescription", getParam(request, "damageDescription"));
                draft.put("estimatedRepairCost", getParam(request, "estimatedRepairCost"));
                draft.put("tollFee", getParam(request, "tollFee"));
                draft.put("cleaningFee", getParam(request, "cleaningFee"));
                draft.put("smokingFee", getParam(request, "smokingFee"));
                draft.put("extensionFee", getParam(request, "extensionFee"));
                draft.put("incidentDepreciationFee", getParam(request, "incidentDepreciationFee"));
                draft.put("staffIncidentAssessment", getParam(request, "staffIncidentAssessment"));
                draft.put("customerSignature", getParam(request, "customerSignature"));
                draft.put("signatureData", getParam(request, "signatureData"));
                session.setAttribute("returnDraft_" + bId, draft);
            }
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\":true}");
            return;
        }

        if ("confirm_extra_payment".equals(action) || "confirm_extra_payment_ajax".equals(action)) {
            int bId = 0;
            try {
                bId = Integer.parseInt(getParam(request, "bookingId"));
            } catch (Exception ignored) {}
            BigDecimal amount = parseBigDecimal(getParam(request, "amount"));
            Booking b = bookingDAO.getBookingById(bId);
            BigDecimal alreadyPaid = paymentTransactionDAO.getExtraCompensationPaid(bId);
            if (alreadyPaid == null) alreadyPaid = BigDecimal.ZERO;
            if (b != null && amount.compareTo(BigDecimal.ZERO) > 0 && alreadyPaid.compareTo(amount) < 0) {
                PaymentTransaction pt = new PaymentTransaction();
                pt.setBookingId(bId);
                pt.setTransactionRef("VQR_EXTRA_" + b.getBookingCode() + "_" + System.currentTimeMillis() + "_" + (int)(Math.random() * 9000 + 1000));
                pt.setPaymentMethod("VietQR MBBank");
                pt.setTransactionType("Extra_Charge_Pay");
                pt.setAmount(amount);
                pt.setTransactionStatus("Success");
                pt.setBankCode("MBBank");
                pt.setPayDate(new java.util.Date());
                paymentTransactionDAO.createTransaction(pt);
            }
            if (b != null) {
                completeReturnFromDraft(request, b, staffId, amount);
            }
            if ("confirm_extra_payment_ajax".equals(action)) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":true,\"redirect\":\"" + request.getContextPath() + "/staff/return-inspection?bookingId=" + bId + "\"}");
                return;
            }
            response.sendRedirect(request.getContextPath() + "/staff/return-inspection?bookingId=" + bId);
            return;
        }

        int bookingId;
        int vehicleId;
        try {
            bookingId = Integer.parseInt(getParam(request, "bookingId"));
            vehicleId = Integer.parseInt(getParam(request, "vehicleId"));
        } catch (NumberFormatException exception) {
            request.setAttribute("errorMessage", "Thông tin booking hoặc xe không hợp lệ.");
            doGet(request, response);
            return;
        }
        int odoReading;
        int fuelPercent = 100;
        try {
            odoReading = Integer.parseInt(getParam(request, "odoReading"));
            String fuelParam = getParam(request, "fuelPercent");
            if (fuelParam != null && !fuelParam.isBlank()) {
                fuelPercent = Integer.parseInt(fuelParam.trim());
            }
        } catch (NumberFormatException exception) {
            request.setAttribute("errorMessage", "ODO và mức nhiên liệu phải là số hợp lệ.");
            doGet(request, response);
            return;
        }

        String fuelCheck = getParam(request, "fuelCheck");
        if (fuelCheck == null && fuelPercent < 10) {
            request.setAttribute("errorMessage", "Vui lòng xác nhận mức nhiên liệu/pin trên 10% trước khi nhận trả xe.");
            doGet(request, response);
            return;
        }
        String interiorCondition = getParam(request, "interiorCondition");
        String existingDamage = getParam(request, "existingDamage");
        String customerSignature = getParam(request, "customerSignature");
        String signatureData = getParam(request, "signatureData");
        if ((signatureData == null || signatureData.isBlank()) && customerSignature != null && customerSignature.startsWith("data:image/png;base64,")) {
            signatureData = customerSignature;
        }
        boolean hasDamage = "true".equalsIgnoreCase(getParam(request, "hasDamage"));
        
        String incidentalFeesStr = getParam(request, "incidentalFees");
        BigDecimal incidentalFees = BigDecimal.ZERO;
        BigDecimal approvedExtensionFee = rentalExtensionDAO.getApprovedExtensionFeeByBookingId(bookingId);
        BigDecimal extensionFee = parseBigDecimal(getParam(request, "extensionFee"));
        if (extensionFee.compareTo(BigDecimal.ZERO) <= 0 && approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0) {
            extensionFee = approvedExtensionFee;
        }

        // Chi tiết các khoản phụ phí (Đã bỏ phí bù hao hụt nhiên liệu)
        BigDecimal lateFee = parseBigDecimal(getParam(request, "lateFee"));
        BigDecimal fuelFee = BigDecimal.ZERO;
        BigDecimal tollFee = parseBigDecimal(getParam(request, "tollFee"));
        BigDecimal cleaningFee = parseBigDecimal(getParam(request, "cleaningFee"));
        BigDecimal smokingFee = parseBigDecimal(getParam(request, "smokingFee"));
        BigDecimal incidentDepreciation = parseBigDecimal(getParam(request, "incidentDepreciationFee"));
        String staffIncidentAssessment = getParam(request, "staffIncidentAssessment");

        BigDecimal calculatedTotal = extensionFee.add(lateFee).add(tollFee).add(cleaningFee).add(smokingFee);
        if (calculatedTotal.compareTo(BigDecimal.ZERO) > 0) {
            incidentalFees = calculatedTotal;
            incidentalFeesStr = incidentalFees.toPlainString();
        } else if (incidentalFeesStr != null && !incidentalFeesStr.trim().isEmpty()) {
            try {
                incidentalFees = new BigDecimal(incidentalFeesStr);
            } catch (Exception e) {
                request.setAttribute("errorMessage", "Phí phát sinh phải là số hợp lệ.");
                doGet(request, response);
                return;
            }
        } else if (approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0) {
            incidentalFees = approvedExtensionFee;
            incidentalFeesStr = incidentalFees.toPlainString();
        }

        request.setAttribute("enteredOdo", odoReading);
        request.setAttribute("enteredFuel", fuelPercent);
        request.setAttribute("enteredSignature", customerSignature);
        request.setAttribute("enteredIncidentalFees", incidentalFeesStr);
        request.setAttribute("enteredExtensionFee", extensionFee);
        request.setAttribute("enteredLateFee", lateFee);
        request.setAttribute("enteredFuelFee", fuelFee);
        request.setAttribute("enteredTollFee", tollFee);
        request.setAttribute("enteredCleaningFee", cleaningFee);
        request.setAttribute("enteredSmokingFee", smokingFee);
        request.setAttribute("enteredIncidentDepreciation", incidentDepreciation);
        request.setAttribute("enteredStaffIncidentAssessment", staffIncidentAssessment);

        if (incidentDepreciation.signum() < 0) {
            request.setAttribute("errorMessage", "Số tiền khấu hao xe không được là số âm.");
            doGet(request, response);
            return;
        }

        if (odoReading < 0) {
            request.setAttribute("errorMessage", "Chỉ số ODO trả xe không được là số âm.");
            doGet(request, response);
            return;
        }
        if (fuelPercent < 0 || fuelPercent > 100) {
            request.setAttribute("errorMessage", "Mức nhiên liệu thực tế phải nằm trong khoảng từ 0% đến 100%.");
            doGet(request, response);
            return;
        }
        if (customerSignature == null || customerSignature.isBlank()) {
            customerSignature = "Đã xác nhận nghiệm thu trả xe";
        }

        // 1. Kiểm tra điều kiện booking và ODO nhận
        Booking booking = bookingDAO.getBookingById(bookingId);
        if (booking == null || !"InProgress".equalsIgnoreCase(booking.getBookingStatus())
                || booking.getVehicleId() != vehicleId) {
            request.setAttribute("errorMessage", "Booking không hợp lệ hoặc chưa ở trạng thái đang thuê.");
            doGet(request, response);
            return;
        }

        InspectionReport preHandover = inspectionDAO.getPreHandoverInspectionByBookingId(bookingId);
        if (preHandover == null) {
            request.setAttribute("errorMessage",
                    "Không thể nghiệm thu: booking chưa có biên bản bàn giao (PreHandover).");
            doGet(request, response);
            return;
        }

        if (inspectionDAO.hasReturnInspectionByBookingId(bookingId)) {
            request.setAttribute("errorMessage", "Booking này đã có biên bản trả xe, không được tạo trùng.");
            doGet(request, response);
            return;
        }

        boolean isOdoLower = preHandover != null && odoReading < preHandover.getOdoReading();
        if (isOdoLower) {
            // Tự động kích hoạt ghi nhận tổn thất can thiệp hệ thống nội thất/táp-lô
            hasDamage = true;
        }

        // BR-46: Tính toán và kiểm soát phụ phí trễ hạn tại Backend (xử lý logic BR tại Backend)
        BigDecimal vehicleHourlyRatePost = null;
        try {
            com.swp391.acrs.model.VehicleDTO vDto = vehicleDAO.getVehicleById(booking.getVehicleId());
            if (vDto != null) {
                if (vDto.getBasePriceHourly() != null && vDto.getBasePriceHourly().compareTo(BigDecimal.ZERO) > 0) {
                    vehicleHourlyRatePost = vDto.getBasePriceHourly();
                } else if (vDto.getLateFeePerHour() != null && vDto.getLateFeePerHour().compareTo(BigDecimal.ZERO) > 0) {
                    vehicleHourlyRatePost = vDto.getLateFeePerHour();
                } else if (vDto.getBasePriceDaily() != null && vDto.getBasePriceDaily().compareTo(BigDecimal.ZERO) > 0) {
                    vehicleHourlyRatePost = vDto.getBasePriceDaily().divide(BigDecimal.TEN, 0, java.math.RoundingMode.HALF_UP);
                }
            }
        } catch (Exception ignored) {}
        if (vehicleHourlyRatePost == null || vehicleHourlyRatePost.compareTo(BigDecimal.ZERO) <= 0) {
            vehicleHourlyRatePost = (booking.getRentalAmount() != null && booking.getRentalAmount().compareTo(BigDecimal.ZERO) > 0)
                    ? booking.getRentalAmount().divide(BigDecimal.TEN, 0, java.math.RoundingMode.HALF_UP)
                    : new BigDecimal("100000");
        }
        java.util.Date actualReturnTime = new java.util.Date();
        BigDecimal backendCalculatedLateFee = com.swp391.acrs.util.PricingRules.calculateLateReturnFee(booking.getReturnDateTime(), actualReturnTime, vehicleHourlyRatePost);
        if (backendCalculatedLateFee.compareTo(BigDecimal.ZERO) > 0) {
            lateFee = backendCalculatedLateFee;
        }

        // BR-84: Tự động tính phí bù xăng nếu thiếu hụt so với biên bản bàn giao
        if (fuelFee.compareTo(BigDecimal.ZERO) <= 0 && preHandover != null && fuelPercent < preHandover.getFuelPercent()) {
            int shortage = preHandover.getFuelPercent() - fuelPercent;
            fuelFee = BigDecimal.valueOf(shortage).multiply(new BigDecimal("15000"));
        }
        calculatedTotal = extensionFee.add(lateFee).add(fuelFee).add(tollFee).add(cleaningFee).add(smokingFee);
        if (calculatedTotal.compareTo(BigDecimal.ZERO) > 0) {
            incidentalFees = calculatedTotal;
            incidentalFeesStr = incidentalFees.toPlainString();
        }

        // 2. Kiểm tra tính hợp lệ của tổn thất phát sinh
        String damageType = null;
        String damageDescription = null;
        BigDecimal estimatedCost = BigDecimal.ZERO;

        if (hasDamage) {
            damageType = getParam(request, "damageType");
            damageDescription = getParam(request, "damageDescription");
            String estimatedCostStr = getParam(request, "estimatedRepairCost");

            if (isOdoLower) {
                String odoWarning = "Số Km ODO khi trả (" + odoReading
                        + " Km) thấp hơn ODO lúc bàn giao (" + preHandover.getOdoReading() + " Km)";
                if (damageDescription == null || damageDescription.isBlank()) {
                    damageDescription = odoWarning;
                } else if (!damageDescription.contains("Số Km ODO khi trả")) {
                    damageDescription = damageDescription.trim() + "\n" + odoWarning;
                }
                if (damageType == null || damageType.isBlank()) {
                    damageType = "Other";
                }
                if (estimatedCostStr == null || estimatedCostStr.isBlank()) {
                    estimatedCostStr = "500000"; // Phí kiểm tra / giám định can thiệp hệ thống táp-lô mặc định
                }
                interiorCondition = odoWarning;
            }

            request.setAttribute("enteredDamageType", damageType);
            request.setAttribute("enteredDamageDesc", damageDescription);
            request.setAttribute("enteredEstimatedCost", estimatedCostStr);

            if (damageType == null || damageType.isBlank()) {
                request.setAttribute("errorMessage", "Vui lòng chọn phân loại tổn thất phát sinh.");
                doGet(request, response);
                return;
            }
            if (damageDescription == null || damageDescription.isBlank()) {
                request.setAttribute("errorMessage", "Vui lòng nhập mô tả chi tiết tổn thất và đề xuất xử lý.");
                doGet(request, response);
                return;
            }
            if (estimatedCostStr == null || estimatedCostStr.isBlank()) {
                request.setAttribute("errorMessage", "Vui lòng nhập chi phí sửa chữa ước tính.");
                doGet(request, response);
                return;
            }
            try {
                estimatedCost = new BigDecimal(estimatedCostStr);
            } catch (Exception exception) {
                request.setAttribute("errorMessage", "Chi phí sửa chữa ước tính phải là số hợp lệ.");
                doGet(request, response);
                return;
            }
            if (estimatedCost.signum() < 0) {
                request.setAttribute("errorMessage", "Chi phí sửa chữa ước tính không được là số âm.");
                doGet(request, response);
                return;
            }
            BigDecimal maxAllowedCost = new BigDecimal("100000000000"); // Tối đa 100 tỷ
            if (estimatedCost.compareTo(maxAllowedCost) > 0) {
                request.setAttribute("errorMessage", "Chi phí sửa chữa ước tính vượt quá giới hạn cho phép (tối đa 100 tỷ VNĐ).");
                doGet(request, response);
                return;
            }
        }

        // 3. Toàn bộ dữ liệu hợp lệ -> Lưu ảnh chữ ký và biên bản nghiệm thu xe trả
        if (signatureData != null && signatureData.startsWith("data:image/png;base64,")) {
            try {
                byte[] signatureBytes = SignatureImage.decode(signatureData);
                String realAppPath = request.getServletContext() != null ? request.getServletContext().getRealPath("") : null;
                if (realAppPath == null) {
                    realAppPath = System.getProperty("java.io.tmpdir");
                }
                String uploadDirPath = realAppPath + File.separator + "uploads" + File.separator + "signatures";
                File uploadDir = new File(uploadDirPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                String fileName = "sig_return_" + bookingId + "_" + UUID.randomUUID().toString().substring(0, 8) + ".png";
                File sigFile = new File(uploadDir, fileName);
                java.nio.file.Files.write(sigFile.toPath(), signatureBytes);
                customerSignature = "uploads/signatures/" + fileName;

                try {
                    UploadStorage storage = new UploadStorage(getServletContext().getInitParameter("acrs.uploadDir"));
                    storage.save(signatureBytes, "return/" + bookingId);
                } catch (Exception ignored) {}
            } catch (IllegalArgumentException e) {
                request.setAttribute("errorMessage", e.getMessage());
                doGet(request, response);
                return;
            } catch (Exception e) {
                if (customerSignature == null || customerSignature.isBlank() || customerSignature.startsWith("data:")) {
                    customerSignature = "Đã ký xác nhận điện tử";
                }
            }
        }

        // Kiểm tra xem có khoản đền bù & phụ phí phát sinh vượt mức tiền cọc cần thanh toán bù hay không
        BigDecimal deposit = (booking.getDepositAmount() != null) ? booking.getDepositAmount() : BigDecimal.ZERO;
        BigDecimal totalRequired = estimatedCost.add(incidentDepreciation).add(incidentalFees);
        BigDecimal extraNeeded = totalRequired.compareTo(deposit) > 0 ? totalRequired.subtract(deposit) : BigDecimal.ZERO;
        BigDecimal extraPaid = paymentTransactionDAO.getExtraCompensationPaid(bookingId);
        if (extraPaid == null) extraPaid = BigDecimal.ZERO;

        if (extraNeeded.compareTo(BigDecimal.ZERO) > 0 && extraPaid.compareTo(extraNeeded) < 0) {
            BigDecimal stillNeeded = extraNeeded.subtract(extraPaid);
            request.setAttribute("errorMessage", "Đơn đặt xe này có tổng phụ phí và chi phí khắc phục/khấu hao xe vượt mức tiền cọc (" 
                    + deposit.toPlainString() + " VNĐ). Khách hàng cần thanh toán bổ sung: " 
                    + stillNeeded.toPlainString() + " VNĐ. Vui lòng bấm 'Thanh toán và hoàn tất trả xe' để quét mã VietQR trước khi hoàn tất nghiệm thu!");
            doGet(request, response);
            return;
        }

        InspectionReport returnReport = new InspectionReport();
        returnReport.setBookingId(bookingId);
        returnReport.setVehicleId(vehicleId);
        returnReport.setStaffId(staffId);
        returnReport.setInspectionType("Return");
        returnReport.setOdoReading(odoReading);
        returnReport.setFuelPercent(fuelPercent);
        returnReport.setExteriorCondition(hasDamage ? "Damaged" : "Good");
        returnReport.setInteriorCondition(interiorCondition != null ? interiorCondition : "Clean");
        returnReport.setExistingDamage(existingDamage);
        returnReport.setCustomerSignature(customerSignature);

        int inspectionId = inspectionDAO.createReturnInspection(returnReport);
        if (inspectionId <= 0) {
            request.setAttribute("errorMessage", "Không thể lưu biên bản trả xe, vui lòng thử lại.");
            doGet(request, response);
            return;
        }

        String contentType = request.getContentType();
        boolean isMultipart = contentType != null && contentType.toLowerCase().startsWith("multipart/");
        String realAppPath = request.getServletContext() != null ? request.getServletContext().getRealPath("") : null;
        if (realAppPath == null) {
            realAppPath = System.getProperty("java.io.tmpdir");
        }

        if (isMultipart) {
            try {
                Collection<Part> parts = request.getParts();
                for (Part part : parts) {
                    if (part.getSize() <= 0) continue;
                    String partName = part.getName();
                    String photoAngle = switch (partName) {
                        case "taploPhotos" -> "Dashboard";
                        case "frontPhotos" -> "Front";
                        case "rearPhotos" -> "Rear";
                        case "leftPhotos" -> "LeftSide";
                        case "rightPhotos" -> "RightSide";
                        case "interiorPhotos" -> "Interior";
                        case "underPhotos" -> "Undercarriage";
                        case "enginePhotos" -> "Engine";
                        default -> null;
                    };
                    if (photoAngle != null) {
                        String photoUrl = FileUploadUtil.saveFile(part, realAppPath, "inspections");
                        if (photoUrl != null) {
                            inspectionImageDAO.saveImage(inspectionId, photoAngle, photoUrl, "Ảnh kiểm tra - " + photoAngle);
                        }
                    }
                }
            } catch (Exception e) {
                System.err.println("[WARN] Không thể đọc tệp ảnh kiểm tra thu hồi: " + e.getMessage());
            }
        }

        // 5. Cập nhật ngày giờ trả xe thực tế và số Km / Nhiên liệu vào xe
        bookingDAO.updateActualReturnTime(bookingId);
        vehicleDAO.updateOdoAndFuel(vehicleId, odoReading, fuelPercent);

        // 6. Lưu các khoản phụ thu chi tiết vào bảng ExtraCharges
        extraChargeDAO.deleteExtraChargesByBookingId(bookingId);
        List<ExtraCharge> extraChargesList = new ArrayList<>();
        if (extensionFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("Other");
            ec.setAmount(extensionFee);
            ec.setDescription("Tiền thuê xe gia hạn thêm đã được Quản lý duyệt");
            extraChargesList.add(ec);
        }
        if (lateFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("LateReturnFee");
            ec.setAmount(lateFee);
            ec.setDescription("Phụ phí trả xe trễ hạn");
            extraChargesList.add(ec);
        }
        if (fuelFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("FuelShortageFee");
            ec.setAmount(fuelFee);
            ec.setDescription("Phí bù hao hụt nhiên liệu");
            extraChargesList.add(ec);
        }
        if (tollFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("Other");
            ec.setAmount(tollFee);
            ec.setDescription("Phí đường bộ / Cầu đường VETC/ePass");
            extraChargesList.add(ec);
        }
        if (cleaningFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("CleaningFee");
            ec.setAmount(cleaningFee);
            ec.setDescription("Phụ phí rửa xe / Dọn vệ sinh bùn đất");
            extraChargesList.add(ec);
        }
        if (smokingFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("SmokingViolationFee");
            ec.setAmount(smokingFee);
            ec.setDescription("Phí xử lý vi phạm hút thuốc trong khoang xe");
            extraChargesList.add(ec);
        }
        if (!extraChargesList.isEmpty()) {
            extraChargeDAO.saveExtraCharges(extraChargesList);
        }

        // 7. Xử lý tổn thất hoặc trả xe bình thường
        if (hasDamage) {
            // Cập nhật số tiền khấu hao Staff quyết định cho các sự cố đã gặp lúc thuê
            if (incidentDamageDAO.getCasesByBookingId(bookingId) != null && !incidentDamageDAO.getCasesByBookingId(bookingId).isEmpty()) {
                incidentDamageDAO.updateStaffDepreciation(bookingId, incidentDepreciation, staffIncidentAssessment);
            }

            IncidentDamageCase damageCase = new IncidentDamageCase();
            damageCase.setBookingId(bookingId);
            damageCase.setIncidentType(damageType);
            damageCase.setDescription(damageDescription);
            damageCase.setEstimatedRepairCost(estimatedCost);

            int caseId = incidentDamageDAO.createDamageCase(damageCase);

            // Lưu các ảnh hiện trường sự cố (damagePhotos)
            if (isMultipart && caseId > 0) {
                try {
                    Collection<Part> parts = request.getParts();
                    for (Part part : parts) {
                        if ("damagePhotos".equals(part.getName()) && part.getSize() > 0) {
                            String photoUrl = FileUploadUtil.saveFile(part, realAppPath, "damages");
                            if (photoUrl != null) {
                                incidentImageDAO.saveImage(caseId, photoUrl, "Ảnh tổn thất xe thực tế");
                            }
                        }
                    }
                } catch (Exception e) {
                    System.err.println("[WARN] Không thể đọc tệp ảnh damagePhotos: " + e.getMessage());
                }
            }

            // Tự động cập nhật/khởi tạo bản ghi quyết toán tiền cọc ở trạng thái giữ cọc xử lý sự cố
            DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
            if (settlement == null) {
                settlement = new DepositSettlement();
                settlement.setBookingId(bookingId);
            }
            settlement.setProcessedByStaffId(staffId);
            settlement.setApprovedByManagerId(null);
            settlement.setInitialDeposit(deposit);
            settlement.setDeductedCharges(incidentalFees);

            BigDecimal totalDamageCost = estimatedCost.add(incidentDepreciation);
            settlement.setDeductedDamage(totalDamageCost);
            settlement.setDeductedTrafficFine(BigDecimal.ZERO);
            BigDecimal refund = deposit.subtract(totalDamageCost).subtract(incidentalFees);
            settlement.setRefundAmount(refund.compareTo(BigDecimal.ZERO) > 0 ? refund : BigDecimal.ZERO);
            
            // Quyết toán 1 lần, bỏ giữ cọc phạt nguội 30 ngày (tài xế tự chịu phạt giao thông)
            settlement.setHoldUntilDate(new java.util.Date());
            settlement.setTrafficFineChecked(true);
            String feeDetail = (incidentalFees.compareTo(BigDecimal.ZERO) > 0) ? (" | Phụ phí khấu trừ: " + incidentalFees.toPlainString() + " VNĐ") : "";
            if (incidentDepreciation.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += " | Khấu hao xe sự cố trong chuyến đi: " + incidentDepreciation.toPlainString() + " VNĐ";
            }
            if (approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += " (gồm tiền gia hạn thuê: " + approvedExtensionFee + " VNĐ)";
            }
            if (extraPaid.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += " | Khách đã thanh toán bổ sung: " + extraPaid.toPlainString() + " VNĐ qua VietQR MBBank";
            }
            settlement.setTrafficFineDetails(caseId > 0
                    ? ("Hồ sơ tổn thất sự cố #" + caseId + feeDetail)
                    : ("Biên bản nghiệm thu thu hồi xe" + feeDetail));
            settlement.setSettlementStatus("StaffSettled");
            depositSettlementDAO.saveOrUpdateSettlement(settlement);
            bookingDAO.updateActualReturnTime(bookingId);

            // Xe bị tổn thất chuyển sang bảo dưỡng sửa chữa
            vehicleDAO.updateVehicleStatus(vehicleId, "Maintenance");

            if (session != null) {
                session.removeAttribute("returnDraft_" + bookingId);
            }
            session.setAttribute("successMessage", "Hoàn tất nghiệm thu xe thành công. Đã ghi nhận phụ phí và hồ sơ tổn thất gửi Quản lý phê duyệt.");
            response.sendRedirect(request.getContextPath() + "/staff/return-inspection");
            return;
        }

        // 8. Nếu không phát sinh hư hại mới tại trạm -> Kiểm tra xem khách hàng có báo cáo sự cố trong chuyến đi hay không
        List<IncidentDamageCase> tripIncidentCases = incidentDamageDAO.getCasesByBookingId(bookingId);
        boolean hasCustomerIncident = false;
        if (tripIncidentCases != null && !tripIncidentCases.isEmpty()) {
            incidentDamageDAO.updateStaffDepreciation(bookingId, incidentDepreciation, staffIncidentAssessment);
            for (IncidentDamageCase ic : tripIncidentCases) {
                if (ic != null && !"Rejected".equalsIgnoreCase(ic.getStatus())) {
                    hasCustomerIncident = true;
                    break;
                }
            }
        }

        DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
        if (settlement == null) {
            settlement = new DepositSettlement();
            settlement.setBookingId(bookingId);
        }
        settlement.setProcessedByStaffId(staffId);
        settlement.setApprovedByManagerId(null);
        settlement.setInitialDeposit(deposit);
        settlement.setDeductedCharges(incidentalFees);
        settlement.setDeductedDamage(incidentDepreciation);
        settlement.setDeductedTrafficFine(BigDecimal.ZERO);
        BigDecimal refund = deposit.subtract(incidentDepreciation).subtract(incidentalFees);
        settlement.setRefundAmount(refund.compareTo(BigDecimal.ZERO) > 0 ? refund : BigDecimal.ZERO);
        
        settlement.setHoldUntilDate(new java.util.Date());
        settlement.setTrafficFineChecked(true);
        String feeDetail = (incidentalFees.compareTo(BigDecimal.ZERO) > 0) 
                ? ("Phụ phí phát sinh: " + incidentalFees.toPlainString() + " VNĐ" + (approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0 ? " (gồm tiền gia hạn thuê: " + approvedExtensionFee + " VNĐ). " : ". "))
                : "Xe trả kiểm tra đạt chuẩn. ";
        if (incidentDepreciation.compareTo(BigDecimal.ZERO) > 0) {
            feeDetail += "Khấu hao xe do sự cố trong chuyến đi: " + incidentDepreciation.toPlainString() + " VNĐ. ";
        }
        if (extraPaid.compareTo(BigDecimal.ZERO) > 0) {
            feeDetail += "Khách đã thanh toán bổ sung: " + extraPaid.toPlainString() + " VNĐ qua VietQR MBBank. ";
        }
        settlement.setTrafficFineDetails(feeDetail + "Staff đã nghiệm thu trả xe, chờ Quản lý quyết toán cọc.");
        settlement.setSettlementStatus("StaffSettled");
        depositSettlementDAO.saveOrUpdateSettlement(settlement);
        bookingDAO.updateActualReturnTime(bookingId);

        // Chuyển trạng thái xe:
        // - Nếu khách có báo cáo sự cố trong chuyến đi (hoặc xe đến/quá hạn đăng kiểm) -> Chuyển sang Bảo dưỡng (Maintenance)
        // - Nếu Staff không ghi nhận thiệt hại và khách không báo cáo sự cố -> Chuyển về Sẵn sàng (Available) luôn
        com.swp391.acrs.model.Vehicle vReturned = vehicleDAO.getVehicleEntityById(vehicleId);
        boolean isInspDue = (vReturned != null && vReturned.getInspectionDate() != null && !vReturned.getInspectionDate().after(new java.util.Date()));
        if (hasCustomerIncident || isInspDue) {
            vehicleDAO.updateVehicleStatus(vehicleId, "Maintenance");
        } else {
            vehicleDAO.updateVehicleStatus(vehicleId, "Available");
        }

        if (session != null) {
            session.removeAttribute("returnDraft_" + bookingId);
        }

        if (session != null) {
            session.removeAttribute("returnDraft_" + bookingId);
        }

        String maintenanceAlert = (odoReading >= 10000) 
            ? " [LƯU Ý: Xe sau chuyến đi đã đạt " + odoReading + " km - chạm mốc chu kỳ bảo dưỡng 10.000 km. Hệ thống đã gửi cảnh báo cần bảo dưỡng & nghiệm thu tới Quản lý.]" 
            : "";
        session.setAttribute("successMessage", "Hoàn tất nghiệm thu thu hồi xe thành công. Đã ghi nhận phụ phí và biên bản nghiệm thu." + maintenanceAlert);
        response.sendRedirect(request.getContextPath() + "/staff/return-inspection");
    }

    private BigDecimal parseBigDecimal(String val) {
        if (val == null || val.trim().isEmpty()) {
            return BigDecimal.ZERO;
        }
        try {
            return new BigDecimal(val.trim());
        } catch (Exception e) {
            return BigDecimal.ZERO;
        }
    }

    private String getParam(HttpServletRequest request, String name) {
        try {
            Part part = request.getPart(name);
            if (part != null) {
                try (java.io.InputStream is = part.getInputStream()) {
                    byte[] bytes = is.readAllBytes();
                    String val = new String(bytes, java.nio.charset.StandardCharsets.UTF_8).trim();
                    if (!val.isEmpty()) {
                        return val;
                    }
                }
            }
        } catch (Exception ignored) {
        }
        String val = request.getParameter(name);
        return val == null ? null : val.trim();
    }

    private int parseInteger(Object val, int defaultVal) {
        if (val == null) return defaultVal;
        try {
            return Integer.parseInt(String.valueOf(val).trim());
        } catch (Exception e) {
            return defaultVal;
        }
    }

    private boolean completeReturnFromDraft(HttpServletRequest request, Booking booking, int staffId, BigDecimal extraPaidAmount) {
        if (booking == null) {
            return false;
        }
        int bookingId = booking.getBookingId();
        int vehicleId = booking.getVehicleId();

        if (inspectionDAO.hasReturnInspectionByBookingId(bookingId)) {
            return true;
        }

        HttpSession session = null;
        try {
            session = request.getSession(false);
        } catch (Exception ignored) {}

        @SuppressWarnings("unchecked")
        Map<String, Object> draft = (session != null) ? (Map<String, Object>) session.getAttribute("returnDraft_" + bookingId) : null;

        InspectionReport preHandover = inspectionDAO.getPreHandoverInspectionByBookingId(bookingId);
        com.swp391.acrs.model.VehicleDTO vDto = null;
        try {
            vDto = vehicleDAO.getVehicleById(vehicleId);
        } catch (Exception ignored) {}

        int defaultOdo = preHandover != null ? preHandover.getOdoReading() : (vDto != null ? vDto.getCurrentOdo() : 0);
        int odoReading = defaultOdo;
        int fuelPercent = 100;
        boolean hasDamage = false;
        String damageType = null;
        String damageDescription = null;
        BigDecimal estimatedCost = BigDecimal.ZERO;
        BigDecimal tollFee = BigDecimal.ZERO;
        BigDecimal cleaningFee = BigDecimal.ZERO;
        BigDecimal smokingFee = BigDecimal.ZERO;
        BigDecimal extensionFee = BigDecimal.ZERO;
        BigDecimal incidentDepreciation = BigDecimal.ZERO;
        String staffIncidentAssessment = null;
        String customerSignature = "Đã xác nhận nghiệm thu trả xe";
        String signatureData = null;

        if (draft != null) {
            odoReading = parseInteger(draft.get("odoReading"), defaultOdo);
            fuelPercent = parseInteger(draft.get("fuelPercent"), 100);
            hasDamage = "true".equalsIgnoreCase(String.valueOf(draft.get("hasDamage")));
            damageType = (String) draft.get("damageType");
            damageDescription = (String) draft.get("damageDescription");
            estimatedCost = parseBigDecimal(String.valueOf(draft.get("estimatedRepairCost")));
            tollFee = parseBigDecimal(String.valueOf(draft.get("tollFee")));
            cleaningFee = parseBigDecimal(String.valueOf(draft.get("cleaningFee")));
            smokingFee = parseBigDecimal(String.valueOf(draft.get("smokingFee")));
            extensionFee = parseBigDecimal(String.valueOf(draft.get("extensionFee")));
            incidentDepreciation = parseBigDecimal(String.valueOf(draft.get("incidentDepreciationFee")));
            staffIncidentAssessment = (String) draft.get("staffIncidentAssessment");
            if (draft.get("customerSignature") != null) {
                customerSignature = String.valueOf(draft.get("customerSignature"));
            }
            if (draft.get("signatureData") != null) {
                signatureData = String.valueOf(draft.get("signatureData"));
            }
        }

        BigDecimal approvedExtensionFee = rentalExtensionDAO.getApprovedExtensionFeeByBookingId(bookingId);
        if (extensionFee.compareTo(BigDecimal.ZERO) <= 0 && approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0) {
            extensionFee = approvedExtensionFee;
        }

        boolean isOdoLower = preHandover != null && odoReading < preHandover.getOdoReading();
        if (isOdoLower) {
            hasDamage = true;
            String odoWarning = "Số Km ODO khi trả (" + odoReading + " Km) thấp hơn ODO lúc bàn giao (" + preHandover.getOdoReading() + " Km)";
            if (damageDescription == null || damageDescription.isBlank()) {
                damageDescription = odoWarning;
            } else if (!damageDescription.contains("Số Km ODO khi trả")) {
                damageDescription = damageDescription.trim() + "\n" + odoWarning;
            }
            if (damageType == null || damageType.isBlank()) {
                damageType = "Other";
            }
            if (estimatedCost.compareTo(BigDecimal.ZERO) <= 0) {
                estimatedCost = new BigDecimal("500000");
            }
        }

        if (hasDamage) {
            if (damageType == null || damageType.isBlank()) {
                damageType = "Other";
            }
            if (damageDescription == null || damageDescription.isBlank()) {
                damageDescription = "Tổn thất phát sinh khi trả xe";
            }
        }

        BigDecimal vehicleHourlyRatePost = null;
        if (vDto != null) {
            if (vDto.getBasePriceHourly() != null && vDto.getBasePriceHourly().compareTo(BigDecimal.ZERO) > 0) {
                vehicleHourlyRatePost = vDto.getBasePriceHourly();
            } else if (vDto.getLateFeePerHour() != null && vDto.getLateFeePerHour().compareTo(BigDecimal.ZERO) > 0) {
                vehicleHourlyRatePost = vDto.getLateFeePerHour();
            } else if (vDto.getBasePriceDaily() != null && vDto.getBasePriceDaily().compareTo(BigDecimal.ZERO) > 0) {
                vehicleHourlyRatePost = vDto.getBasePriceDaily().divide(BigDecimal.TEN, 0, java.math.RoundingMode.HALF_UP);
            }
        }
        if (vehicleHourlyRatePost == null || vehicleHourlyRatePost.compareTo(BigDecimal.ZERO) <= 0) {
            vehicleHourlyRatePost = (booking.getRentalAmount() != null && booking.getRentalAmount().compareTo(BigDecimal.ZERO) > 0)
                    ? booking.getRentalAmount().divide(BigDecimal.TEN, 0, java.math.RoundingMode.HALF_UP)
                    : new BigDecimal("100000");
        }
        java.util.Date actualReturnTime = new java.util.Date();
        BigDecimal lateFee = com.swp391.acrs.util.PricingRules.calculateLateReturnFee(booking.getReturnDateTime(), actualReturnTime, vehicleHourlyRatePost);

        BigDecimal fuelFee = BigDecimal.ZERO;
        if (preHandover != null && fuelPercent < preHandover.getFuelPercent()) {
            int shortage = preHandover.getFuelPercent() - fuelPercent;
            fuelFee = BigDecimal.valueOf(shortage).multiply(new BigDecimal("15000"));
        }

        BigDecimal incidentalFees = extensionFee.add(lateFee).add(fuelFee).add(tollFee).add(cleaningFee).add(smokingFee);

        if ((signatureData == null || signatureData.isBlank()) && customerSignature != null && customerSignature.startsWith("data:image/png;base64,")) {
            signatureData = customerSignature;
        }
        if (signatureData != null && signatureData.startsWith("data:image/png;base64,")) {
            try {
                byte[] signatureBytes = SignatureImage.decode(signatureData);
                String realAppPath = request.getServletContext() != null ? request.getServletContext().getRealPath("") : null;
                if (realAppPath == null) {
                    realAppPath = System.getProperty("java.io.tmpdir");
                }
                String uploadDirPath = realAppPath + File.separator + "uploads" + File.separator + "signatures";
                File uploadDir = new File(uploadDirPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                String fileName = "sig_return_" + bookingId + "_" + UUID.randomUUID().toString().substring(0, 8) + ".png";
                File sigFile = new File(uploadDir, fileName);
                java.nio.file.Files.write(sigFile.toPath(), signatureBytes);
                customerSignature = "uploads/signatures/" + fileName;

                try {
                    UploadStorage storage = new UploadStorage(getServletContext().getInitParameter("acrs.uploadDir"));
                    storage.save(signatureBytes, "return/" + bookingId);
                } catch (Exception ignored) {}
            } catch (Exception e) {
                if (customerSignature == null || customerSignature.isBlank() || customerSignature.startsWith("data:")) {
                    customerSignature = "Đã ký xác nhận điện tử";
                }
            }
        }
        if (customerSignature == null || customerSignature.isBlank()) {
            customerSignature = "Đã xác nhận nghiệm thu trả xe";
        }

        InspectionReport returnReport = new InspectionReport();
        returnReport.setBookingId(bookingId);
        returnReport.setVehicleId(vehicleId);
        returnReport.setStaffId(staffId);
        returnReport.setInspectionType("Return");
        returnReport.setOdoReading(odoReading);
        returnReport.setFuelPercent(fuelPercent);
        returnReport.setExteriorCondition(hasDamage ? "Damaged" : "Good");
        returnReport.setInteriorCondition(isOdoLower ? ("Số Km ODO khi trả (" + odoReading + " Km) thấp hơn ODO lúc bàn giao") : "Clean");
        returnReport.setExistingDamage(null);
        returnReport.setCustomerSignature(customerSignature);

        int inspectionId = inspectionDAO.createReturnInspection(returnReport);
        if (inspectionId <= 0) {
            return false;
        }

        bookingDAO.updateActualReturnTime(bookingId);
        vehicleDAO.updateOdoAndFuel(vehicleId, odoReading, fuelPercent);

        extraChargeDAO.deleteExtraChargesByBookingId(bookingId);
        List<ExtraCharge> extraChargesList = new ArrayList<>();
        if (extensionFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("Other");
            ec.setAmount(extensionFee);
            ec.setDescription("Tiền thuê xe gia hạn thêm đã được Quản lý duyệt");
            extraChargesList.add(ec);
        }
        if (lateFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("LateReturnFee");
            ec.setAmount(lateFee);
            ec.setDescription("Phụ phí trả xe trễ hạn");
            extraChargesList.add(ec);
        }
        if (fuelFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("FuelShortageFee");
            ec.setAmount(fuelFee);
            ec.setDescription("Phí bù hao hụt nhiên liệu");
            extraChargesList.add(ec);
        }
        if (tollFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("Other");
            ec.setAmount(tollFee);
            ec.setDescription("Phí đường bộ / Cầu đường VETC/ePass");
            extraChargesList.add(ec);
        }
        if (cleaningFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("CleaningFee");
            ec.setAmount(cleaningFee);
            ec.setDescription("Phụ phí rửa xe / Dọn vệ sinh bùn đất");
            extraChargesList.add(ec);
        }
        if (smokingFee.compareTo(BigDecimal.ZERO) > 0) {
            ExtraCharge ec = new ExtraCharge();
            ec.setBookingId(bookingId);
            ec.setRecordedByStaffId(staffId);
            ec.setChargeType("SmokingViolationFee");
            ec.setAmount(smokingFee);
            ec.setDescription("Phí xử lý vi phạm hút thuốc trong khoang xe");
            extraChargesList.add(ec);
        }
        if (!extraChargesList.isEmpty()) {
            extraChargeDAO.saveExtraCharges(extraChargesList);
        }

        BigDecimal deposit = (booking.getDepositAmount() != null) ? booking.getDepositAmount() : BigDecimal.ZERO;
        BigDecimal extraPaid = extraPaidAmount != null ? extraPaidAmount : paymentTransactionDAO.getExtraCompensationPaid(bookingId);
        if (extraPaid == null) extraPaid = BigDecimal.ZERO;

        if (hasDamage) {
            if (incidentDamageDAO.getCasesByBookingId(bookingId) != null && !incidentDamageDAO.getCasesByBookingId(bookingId).isEmpty()) {
                incidentDamageDAO.updateStaffDepreciation(bookingId, incidentDepreciation, staffIncidentAssessment);
            }

            IncidentDamageCase damageCase = new IncidentDamageCase();
            damageCase.setBookingId(bookingId);
            damageCase.setIncidentType(damageType);
            damageCase.setDescription(damageDescription);
            damageCase.setEstimatedRepairCost(estimatedCost);
            int caseId = incidentDamageDAO.createDamageCase(damageCase);

            DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
            if (settlement == null) {
                settlement = new DepositSettlement();
                settlement.setBookingId(bookingId);
            }
            settlement.setProcessedByStaffId(staffId);
            settlement.setApprovedByManagerId(null);
            settlement.setInitialDeposit(deposit);
            settlement.setDeductedCharges(incidentalFees);

            BigDecimal totalDamageCost = estimatedCost.add(incidentDepreciation);
            settlement.setDeductedDamage(totalDamageCost);
            settlement.setDeductedTrafficFine(BigDecimal.ZERO);
            BigDecimal refund = deposit.subtract(totalDamageCost).subtract(incidentalFees);
            settlement.setRefundAmount(refund.compareTo(BigDecimal.ZERO) > 0 ? refund : BigDecimal.ZERO);

            settlement.setHoldUntilDate(new java.util.Date());
            settlement.setTrafficFineChecked(true);
            String feeDetail = (incidentalFees.compareTo(BigDecimal.ZERO) > 0) ? (" | Phụ phí khấu trừ: " + incidentalFees.toPlainString() + " VNĐ") : "";
            if (incidentDepreciation.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += " | Khấu hao xe sự cố trong chuyến đi: " + incidentDepreciation.toPlainString() + " VNĐ";
            }
            if (approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += " (gồm tiền gia hạn thuê: " + approvedExtensionFee + " VNĐ)";
            }
            if (extraPaid.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += " | Khách đã thanh toán bổ sung: " + extraPaid.toPlainString() + " VNĐ qua VietQR MBBank";
            }
            settlement.setTrafficFineDetails(caseId > 0
                    ? ("Hồ sơ tổn thất sự cố #" + caseId + feeDetail)
                    : ("Biên bản nghiệm thu thu hồi xe" + feeDetail));
            settlement.setSettlementStatus("StaffSettled");
            depositSettlementDAO.saveOrUpdateSettlement(settlement);
            bookingDAO.updateActualReturnTime(bookingId);
            vehicleDAO.updateVehicleStatus(vehicleId, "Maintenance");
        } else {
            List<IncidentDamageCase> tripIncidentCases = incidentDamageDAO.getCasesByBookingId(bookingId);
            boolean hasCustomerIncident = false;
            if (tripIncidentCases != null && !tripIncidentCases.isEmpty()) {
                incidentDamageDAO.updateStaffDepreciation(bookingId, incidentDepreciation, staffIncidentAssessment);
                for (IncidentDamageCase ic : tripIncidentCases) {
                    if (ic != null && !"Rejected".equalsIgnoreCase(ic.getStatus())) {
                        hasCustomerIncident = true;
                        break;
                    }
                }
            }

            DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
            if (settlement == null) {
                settlement = new DepositSettlement();
                settlement.setBookingId(bookingId);
            }
            settlement.setProcessedByStaffId(staffId);
            settlement.setApprovedByManagerId(null);
            settlement.setInitialDeposit(deposit);
            settlement.setDeductedCharges(incidentalFees);
            settlement.setDeductedDamage(incidentDepreciation);
            settlement.setDeductedTrafficFine(BigDecimal.ZERO);
            BigDecimal refund = deposit.subtract(incidentDepreciation).subtract(incidentalFees);
            settlement.setRefundAmount(refund.compareTo(BigDecimal.ZERO) > 0 ? refund : BigDecimal.ZERO);

            settlement.setHoldUntilDate(new java.util.Date());
            settlement.setTrafficFineChecked(true);
            String feeDetail = (incidentalFees.compareTo(BigDecimal.ZERO) > 0) 
                    ? ("Phụ phí phát sinh: " + incidentalFees.toPlainString() + " VNĐ" + (approvedExtensionFee != null && approvedExtensionFee.compareTo(BigDecimal.ZERO) > 0 ? " (gồm tiền gia hạn thuê: " + approvedExtensionFee + " VNĐ). " : ". "))
                    : "Xe trả kiểm tra đạt chuẩn. ";
            if (incidentDepreciation.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += "Khấu hao xe do sự cố trong chuyến đi: " + incidentDepreciation.toPlainString() + " VNĐ. ";
            }
            if (extraPaid.compareTo(BigDecimal.ZERO) > 0) {
                feeDetail += "Khách đã thanh toán bổ sung: " + extraPaid.toPlainString() + " VNĐ qua VietQR MBBank. ";
            }
            settlement.setTrafficFineDetails(feeDetail + "Staff đã nghiệm thu trả xe, chờ Quản lý quyết toán cọc.");
            settlement.setSettlementStatus("StaffSettled");
            depositSettlementDAO.saveOrUpdateSettlement(settlement);
            bookingDAO.updateActualReturnTime(bookingId);

            com.swp391.acrs.model.Vehicle vReturned = vehicleDAO.getVehicleEntityById(vehicleId);
            boolean isInspDue = (vReturned != null && vReturned.getInspectionDate() != null && !vReturned.getInspectionDate().after(new java.util.Date()));
            if (hasCustomerIncident || isInspDue) {
                vehicleDAO.updateVehicleStatus(vehicleId, "Maintenance");
            } else {
                vehicleDAO.updateVehicleStatus(vehicleId, "Available");
            }
        }

        if (session != null) {
            session.removeAttribute("returnDraft_" + bookingId);
        }

        String maintenanceAlert = (odoReading >= 10000) 
            ? " [LƯU Ý: Xe sau chuyến đi đã đạt " + odoReading + " km - chạm mốc chu kỳ bảo dưỡng 10.000 km. Hệ thống đã gửi cảnh báo cần bảo dưỡng & nghiệm thu tới Quản lý.]" 
            : "";
        if (session != null) {
            session.setAttribute("successMessage", "Hoàn tất nghiệm thu thu hồi xe và xác nhận thanh toán thành công!" + maintenanceAlert);
        }
        return true;
    }
}
