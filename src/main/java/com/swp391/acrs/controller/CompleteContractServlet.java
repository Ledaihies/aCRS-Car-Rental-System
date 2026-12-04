package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminContractDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import java.util.Map;
import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.DepositSettlementDAO;
import com.swp391.acrs.dao.ExtraChargeDAO;
import com.swp391.acrs.dao.IncidentDamageDAO;
import com.swp391.acrs.dao.IncidentImageDAO;
import com.swp391.acrs.dao.InspectionDAO;

import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.BookingSettlementView;
import com.swp391.acrs.model.DepositSettlement;
import com.swp391.acrs.model.IncidentDamageCase;
import com.swp391.acrs.model.IncidentImage;
import com.swp391.acrs.model.InspectionReport;
import com.swp391.acrs.model.User;

import com.swp391.acrs.util.FileUploadUtil;
import com.swp391.acrs.util.FintechPayoutService;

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
 * URL Mapping: /complete-contract, /staff/complete-contract
 * Chức năng: Đóng hợp đồng & Quyết toán tài chính: cấn trừ tiền cọc với phụ phí và bồi thường hư hỏng, tạo QR thanh toán bù nếu vượt cọc, chuyển booking sang 'Completed' và chuyển xe sang 'Available' hoặc 'Maintenance'.
 * Phương thức: doGet (bảng tính quyết toán), doPost (xác nhận đóng hợp đồng).
 * DAO & Tables: DepositSettlementDAO, PaymentTransactionDAO, BookingDAO, VehicleDAO -> Bảng DepositSettlements, PaymentTransactions, Bookings, Vehicles.
 */


@WebServlet(name = "CompleteContractServlet", urlPatterns = { "/complete-contract" })
@MultipartConfig(fileSizeThreshold = 32 * 1024 * 1024,
        maxFileSize = 32 * 1024 * 1024,
        maxRequestSize = 96 * 1024 * 1024
)
public class CompleteContractServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final InspectionDAO inspectionDAO = new InspectionDAO();
    private final IncidentDamageDAO incidentDamageDAO = new IncidentDamageDAO();
    private final IncidentImageDAO incidentImageDAO = new IncidentImageDAO();
    private final DepositSettlementDAO depositSettlementDAO = new DepositSettlementDAO();
    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final ExtraChargeDAO extraChargeDAO = new ExtraChargeDAO();

    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final AdminContractDAO adminContractDAO = new AdminContractDAO();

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

        String action = request.getParameter("action");
        if ("get_contract_details".equalsIgnoreCase(action)) {
            handleGetContractDetails(request, response);
            return;
        }

        // Tối ưu hóa hiệu năng cao: 1 truy vấn JOIN duy nhất thay cho hơn 400 câu query DB (10s -> <20ms)
        List<BookingSettlementView> contractViews = bookingDAO.getAllContractSettlementViews();
        int activeCount = 0;
        int completedCount = 0;
        int readyToCompleteCount = 0;
        int inRentingCount = 0;
        int holdingTrafficFineCount = 0;

        if (contractViews != null) {
            for (BookingSettlementView v : contractViews) {
                if (v.isHoldingTrafficFine()) {
                    holdingTrafficFineCount++;
                }
                if (v.getBooking() != null && "Completed".equalsIgnoreCase(v.getBooking().getBookingStatus())) {
                    completedCount++;
                } else {
                    activeCount++;
                    if (v.isReadyToComplete()) {
                        readyToCompleteCount++;
                    }
                    if (!v.isHasReturn()) {
                        inRentingCount++;
                    }
                }
            }
        }

        request.setAttribute("contractList", contractViews);
        request.setAttribute("activeContractCount", activeCount);
        request.setAttribute("completedContractCount", completedCount);
        request.setAttribute("readyToCompleteCount", readyToCompleteCount);
        request.setAttribute("inRentingCount", inRentingCount);
        request.setAttribute("holdingTrafficFineCount", holdingTrafficFineCount);
        request.setAttribute("totalContractCount", contractViews != null ? contractViews.size() : 0);

        String selectedFilter = request.getParameter("filter");
        if (selectedFilter == null || selectedFilter.trim().isEmpty() || "all".equalsIgnoreCase(selectedFilter)) {
            selectedFilter = "ready";
        }
        request.setAttribute("selectedFilter", selectedFilter);

        String searchBookingCode = request.getParameter("bookingCode");
        request.setAttribute("searchBookingCode", searchBookingCode != null ? searchBookingCode.trim() : "");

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

        request.getRequestDispatcher("/views/manager-settlements.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = null;
        User currentManager = null;
        try {
            session = request.getSession(false);
            currentManager = session == null ? null : (User) session.getAttribute("user");
        } catch (IllegalStateException e) {
            session = null;
            currentManager = null;
        }
        if (currentManager == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (currentManager.getRoleId() != 2 && currentManager.getRoleId() != 3 && currentManager.getRoleId() != 1) {
            session.setAttribute("errorMessage", "Chỉ Staff hoặc Manager mới được đóng hợp đồng.");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }
        int managerId = currentManager.getUserId();

        String action = request.getParameter("action");
        if ("settleTrafficFinePart2".equalsIgnoreCase(action)) {
            handleSettleTrafficFinePart2(request, response, currentManager);
            return;
        }
        if ("mark_cleaned".equalsIgnoreCase(action)) {
            try {
                int vId = Integer.parseInt(request.getParameter("vehicleId"));
                String bCode = request.getParameter("bookingCode");
                com.swp391.acrs.model.Vehicle vEnt = vehicleDAO.getVehicleEntityById(vId);
                boolean isInspOverdue = (vEnt != null && vEnt.getInspectionDate() != null && !vEnt.getInspectionDate().after(new java.util.Date()));
                boolean isMaintDue = vehicleDAO.isVehicleMaintenanceDue(vId);
                boolean needMaint = isInspOverdue || isMaintDue;
                String nextStatus = needMaint ? "Maintenance" : "Available";
                if (vehicleDAO.updateVehicleStatus(vId, nextStatus)) {
                    session.setAttribute("successMessage", needMaint
                            ? "Đã hoàn tất dọn xe. Tuy nhiên xe đã đến mốc bảo dưỡng định kỳ / hạn đăng kiểm nên được tự động chuyển sang Bảo dưỡng (Maintenance)!"
                            : "Đã hoàn tất dọn dẹp vệ sinh và chuyển trạng thái xe (Đơn #" + (bCode != null ? bCode : vId) + ") về Sẵn sàng (Available - BR-76)!");
                } else {
                    session.setAttribute("errorMessage", "Không thể cập nhật trạng thái xe về Available.");
                }
            } catch (Exception ex) {
                session.setAttribute("errorMessage", "Mã phương tiện không hợp lệ.");
            }
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }
        if ("settle_part2".equalsIgnoreCase(action)) {
            handleSettleTrafficFinePart2(request, response, currentManager);
            return;
        }

        int bookingId;
        try {
            bookingId = Integer.parseInt(request.getParameter("bookingId"));
        } catch (NumberFormatException exception) {
            session.setAttribute("errorMessage", "Mã booking không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }
        Booking booking = bookingDAO.getBookingById(bookingId);

        if (booking == null) {
            session.setAttribute("errorMessage", "Không tìm thấy thông tin Booking #" + bookingId + "!");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        if (!"InProgress".equalsIgnoreCase(booking.getBookingStatus())) {
            session.setAttribute("errorMessage", "Chỉ booking đang ở trạng thái InProgress mới được đóng hợp đồng.");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        // Điều kiện 1:       Phải có biên bản nghiệm thu xe trả
        boolean hasReturn = inspectionDAO.hasReturnInspectionByBookingId(bookingId);
        if (!hasReturn) {
            session.setAttribute("errorMessage",
                    "Điều kiện 1 chưa thỏa mãn: Xe chưa hoàn tất biên bản kiểm tra thu hồi!");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        // Điều kiện 2:           Không được có sự cố nào ở trạng thái chờ giải quyết
        int pendingCases = incidentDamageDAO.countPendingCases(bookingId);
        if (pendingCases > 0) {
            session.setAttribute("errorMessage",
                    "Điều kiện 2 chưa thỏa mãn: Còn " + pendingCases + " ca tổn thất/sự cố đang chờ Manager duyệt!");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        //Điều kiện 3:            Kiểm tra quyết toán cọc
        DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
        if (settlement == null) {
            settlement = new DepositSettlement();
            settlement.setBookingId(bookingId);
            settlement.setProcessedByStaffId(managerId);
            BigDecimal deposit = booking.getDepositAmount() != null ? booking.getDepositAmount() : BigDecimal.ZERO;
            settlement.setInitialDeposit(deposit);
            settlement.setDeductedCharges(BigDecimal.ZERO);
            settlement.setDeductedDamage(BigDecimal.ZERO);
            settlement.setDeductedTrafficFine(BigDecimal.ZERO);
            settlement.setRefundAmount(deposit);
            settlement.setSettlementStatus("StaffSettled");
        }
        boolean isSettled = depositSettlementDAO.isSettlementFinished(bookingId);

        // Tiếp nhận ảnh chứng từ hoàn cọc (nếu quản lý tải lên hoặc chọn mẫu)
        String evidencePath = null;
        try {
            Part filePart = request.getPart("refundEvidenceFile");
            if (filePart != null && filePart.getSize() > 0) {
                String realPath = request.getServletContext().getRealPath("");
                evidencePath = FileUploadUtil.saveFile(filePart, realPath, "refunds");
            }
        } catch (Exception ignored) {}

        String base64Evidence = request.getParameter("refundEvidenceBase64");
        if (evidencePath == null && base64Evidence != null && !base64Evidence.trim().isEmpty()) {
            evidencePath = base64Evidence.trim();
        }

        // Cập nhật bản ghi quyết toán khi quản lý xác nhận hoàn tất quyết toán
        {
            BigDecimal initDep = settlement.getInitialDeposit() != null ? settlement.getInitialDeposit() : BigDecimal.ZERO;

            // Tính tổng tiền bồi thường hư hại từ các sự cố đã duyệt
            List<IncidentDamageCase> approvedCases = incidentDamageDAO.getCasesByBookingId(bookingId);
            BigDecimal dmg = BigDecimal.ZERO;
            if (approvedCases != null) {
                for (IncidentDamageCase c : approvedCases) {
                    if (("ManagerApproved".equalsIgnoreCase(c.getStatus()) || "Settled".equalsIgnoreCase(c.getStatus()))
                            && c.getApprovedRepairCost() != null) {
                        dmg = dmg.add(c.getApprovedRepairCost());
                    }
                }
            }
            if (dmg.compareTo(BigDecimal.ZERO) == 0 && settlement.getDeductedDamage() != null) {
                dmg = settlement.getDeductedDamage();
            }

            // Tính tổng phụ phí từ ExtraCharges
            BigDecimal totalExtra = extraChargeDAO.getTotalExtraCharges(bookingId);
            if (totalExtra == null) totalExtra = BigDecimal.ZERO;

            // Toàn bộ tiền cọc dùng riêng cho phần đền bù hư hại và phụ phí. Bỏ phạt nguội (tài xế tự chịu).
            // Quyết toán 1 lần duy nhất, không chia đợt 1 / đợt 2.
            BigDecimal totalDeductions = dmg.add(totalExtra);
            BigDecimal netRefund = BigDecimal.ZERO;
            BigDecimal extraCompensationNeeded = BigDecimal.ZERO;
            if (totalDeductions.compareTo(initDep) <= 0) {
                netRefund = initDep.subtract(totalDeductions);
            } else {
                extraCompensationNeeded = totalDeductions.subtract(initDep);
            }

            settlement.setDeductedDamage(dmg);
            settlement.setDeductedCharges(totalExtra);
            settlement.setDeductedTrafficFine(BigDecimal.ZERO);
            settlement.setRefundAmount(netRefund);
            settlement.setApprovedByManagerId(managerId);
            settlement.setManagerRefundedAt(new java.util.Date());
            settlement.setSettlementStatus(extraCompensationNeeded.compareTo(BigDecimal.ZERO) > 0 
                    ? "RequiresAdditionalPayment" : "RefundedByManager");
            settlement.setTrafficFineChecked(true);
            settlement.setHoldUntilDate(null);

            // Fintech Auto Payout Integration (100% Cashless):
            // Kích hoạt chi hộ Napas 24/7 (VNPay Payout) bắn tiền cọc về tài khoản của khách
            if (netRefund.compareTo(BigDecimal.ZERO) > 0) {
                String bankName = request.getParameter("refundBankName");
                if (bankName == null || bankName.trim().isEmpty()) bankName = settlement.getRefundBankName();
                if (bankName == null || bankName.trim().isEmpty()) bankName = "Vietcombank";

                String accNumber = request.getParameter("refundAccountNumber");
                if (accNumber == null || accNumber.trim().isEmpty()) accNumber = settlement.getRefundAccountNumber();
                if (accNumber == null || accNumber.trim().isEmpty()) accNumber = "190368889999";

                String accHolder = request.getParameter("refundAccountHolder");
                if (accHolder == null || accHolder.trim().isEmpty()) accHolder = settlement.getRefundAccountHolder();
                if (accHolder == null || accHolder.trim().isEmpty()) {
                    try {
                        User customer = customerProfileDAO.getUserByCustomerId(booking.getCustomerId());
                        if (customer != null && customer.getFullName() != null && !customer.getFullName().trim().isEmpty()) {
                            accHolder = customer.getFullName().trim().toUpperCase();
                        }
                    } catch (Exception ignored) {}
                }
                if (accHolder == null || accHolder.trim().isEmpty()) accHolder = "KHACH HANG";

                FintechPayoutService.PayoutResult payout = FintechPayoutService.processAutoRefund(
                    bookingId, netRefund, bankName, accNumber, accHolder
                );
                if (payout != null && payout.isSuccess()) {
                    settlement.setRefundBankName(bankName);
                    settlement.setRefundAccountNumber(accNumber);
                    settlement.setRefundAccountHolder(accHolder);
                    settlement.setRefundTransactionRef(payout.getTransactionRef());
                }
            }

            String detailNote = "Quyết toán hoàn tất (1 lần duy nhất). Cọc ban đầu: " + initDep + " VNĐ. Khấu trừ: Hư hại (-" + dmg 
                              + " VNĐ), Phụ phí (-" + totalExtra + " VNĐ). Tiền phạt vi phạm giao thông do tài xế tự chịu. "
                              + (extraCompensationNeeded.compareTo(BigDecimal.ZERO) > 0 
                                  ? ("Tổng khấu trừ vượt quá mức cọc ban đầu. Tiền đền bù cần bổ sung: " + extraCompensationNeeded + " VNĐ.") 
                                  : ("Thực tế hoàn cọc cho khách: " + netRefund + " VNĐ."));
            if (settlement.getRefundTransactionRef() != null) {
                detailNote += " [Fintech VNPay Payout: " + settlement.getRefundTransactionRef() + " - Đã chuyển tiền hoàn cọc qua Napas 24/7]";
            }
            if (evidencePath != null && !evidencePath.startsWith("data:")) {
                detailNote += " [Ảnh chứng từ hoàn cọc: " + evidencePath + "]";
            }
            if (detailNote.length() > 490) {
                detailNote = detailNote.substring(0, 487) + "...";
            }
            settlement.setTrafficFineDetails(detailNote);
            isSettled = depositSettlementDAO.saveOrUpdateSettlement(settlement) || isSettled;
        }

        if (!isSettled) {
            session.setAttribute("errorMessage",
                    "Điều kiện 3 chưa thỏa mãn: Manager chưa hoàn tất hoàn cọc hoặc hồ sơ quyết toán chưa sẵn sàng!");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        // Khi thỏa mãn cả 3 điều kiện: Tiến hành đóng hợp đồng
        boolean completed = bookingDAO.completeRentalContract(bookingId);
        if (completed) {
            // Cập nhật trạng thái xe tương ứng theo BR-05 & BR-76
            int vehicleId = booking.getVehicleId();
            // Trả xe / hoàn tất hợp đồng -> Nếu xe có sự cố cần bảo dưỡng hoặc đến mốc bảo dưỡng / đăng kiểm thì giữ trạng thái Bảo dưỡng, ngược lại về Sẵn sàng
            com.swp391.acrs.model.Vehicle vComp = vehicleDAO.getVehicleEntityById(vehicleId);
            boolean alreadyInMaint = (vComp != null && "Maintenance".equalsIgnoreCase(vComp.getVehicleStatus()));
            List<IncidentDamageCase> bookingIncidents = incidentDamageDAO.getCasesByBookingId(bookingId);
            boolean hasBookingIncident = false;
            if (bookingIncidents != null) {
                for (IncidentDamageCase ic : bookingIncidents) {
                    if (ic != null && !"Rejected".equalsIgnoreCase(ic.getStatus())) {
                        hasBookingIncident = true;
                        break;
                    }
                }
            }
            boolean isCompInspOverdue = (vComp != null && vComp.getInspectionDate() != null && !vComp.getInspectionDate().after(new java.util.Date()));
            boolean isCompMaintDue = vehicleDAO.isVehicleMaintenanceDue(vehicleId);
            boolean toMaint = alreadyInMaint || hasBookingIncident || isCompInspOverdue || isCompMaintDue;
            vehicleDAO.updateVehicleStatus(vehicleId, toMaint ? "Maintenance" : "Available");

            session.setAttribute("successMessage",
                    toMaint
                            ? "Hợp đồng thuê xe #" + booking.getBookingCode() + " đã được ĐÓNG thành công (Status: Completed). Xe đã đến mốc bảo dưỡng/đăng kiểm nên được tự động chuyển sang trạng thái Bảo dưỡng (Maintenance)!"
                            : "Hợp đồng thuê xe #" + booking.getBookingCode() + " đã được ĐÓNG thành công (Status: Completed) và tự động chuyển trạng thái xe về Sẵn sàng (Available - BR-76)!");
        } else {
            session.setAttribute("errorMessage",
                    "Không thể đóng hợp đồng! Trạng thái booking hiện tại không ở trạng thái InProgress.");
        }

        response.sendRedirect(request.getContextPath() + "/complete-contract");
    }

    private void handleGetContractDetails(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        int bookingId = 0;
        try {
            bookingId = Integer.parseInt(request.getParameter("bookingId"));
        } catch (Exception e) {
            response.getWriter().write("{\"success\":false,\"message\":\"Mã booking không hợp lệ\"}");
            return;
        }

        Booking booking = bookingDAO.getBookingById(bookingId);
        if (booking == null) {
            response.getWriter().write("{\"success\":false,\"message\":\"Không tìm thấy thông tin booking\"}");
            return;
        }

        InspectionReport returnInspection = inspectionDAO.getReturnInspectionByBookingId(bookingId);
        InspectionReport preHandover = inspectionDAO.getPreHandoverInspectionByBookingId(bookingId);
        List<IncidentDamageCase> cases = incidentDamageDAO.getCasesByBookingId(bookingId);
        BigDecimal totalApprovedDamage = BigDecimal.ZERO;
        if (cases != null) {
            for (IncidentDamageCase c : cases) {
                c.setImages(incidentImageDAO.getImagesByCaseId(c.getCaseId()));
                if (("ManagerApproved".equalsIgnoreCase(c.getStatus()) || "Settled".equalsIgnoreCase(c.getStatus()))
                        && c.getApprovedRepairCost() != null) {
                    totalApprovedDamage = totalApprovedDamage.add(c.getApprovedRepairCost());
                }
            }
        }
        DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
        if (settlement != null && totalApprovedDamage.compareTo(BigDecimal.ZERO) > 0
                && (settlement.getDeductedDamage() == null || settlement.getDeductedDamage().compareTo(BigDecimal.ZERO) == 0)) {
            settlement.setDeductedDamage(totalApprovedDamage);
            depositSettlementDAO.saveOrUpdateSettlement(settlement);
        }
        List<com.swp391.acrs.model.ExtraCharge> extraCharges = extraChargeDAO.getExtraChargesByBookingId(bookingId);

        Map<String, Object> detail = null;
        try {
            detail = adminContractDAO.getContractDetail(bookingId);
        } catch (Exception e) {
            System.err.println("[WARN] Không thể lấy contract detail qua AdminContractDAO: " + e.getMessage());
        }

        StringBuilder json = new StringBuilder();
        json.append("{");
        json.append("\"success\":true,");
        json.append("\"booking\":{");
        json.append("\"bookingId\":").append(booking.getBookingId()).append(",");
        json.append("\"bookingCode\":\"").append(escapeJson(booking.getBookingCode())).append("\",");
        json.append("\"status\":\"").append(escapeJson(booking.getBookingStatus())).append("\",");
        json.append("\"totalAmount\":").append(booking.getTotalAmount() != null ? booking.getTotalAmount().toPlainString() : "0").append(",");
        json.append("\"rentalAmount\":").append(booking.getRentalAmount() != null ? booking.getRentalAmount().toPlainString() : "0").append(",");
        json.append("\"depositAmount\":").append(booking.getDepositAmount() != null ? booking.getDepositAmount().toPlainString() : "0").append(",");
        com.swp391.acrs.model.Vehicle vEntity = vehicleDAO.getVehicleEntityById(booking.getVehicleId());
        String vStatusNow = (vEntity != null && vEntity.getVehicleStatus() != null) ? vEntity.getVehicleStatus() : "Available";
        json.append("\"vehicleStatus\":\"").append(escapeJson(vStatusNow)).append("\",");
        json.append("\"actualReturnTime\":\"").append(booking.getActualReturnDateTime() != null ? booking.getActualReturnDateTime().toString() : "").append("\",");
        if (detail != null) {
            json.append("\"vehicleModel\":\"").append(escapeJson((String) detail.get("ModelName"))).append("\",");
            json.append("\"licensePlate\":\"").append(escapeJson((String) detail.get("LicensePlate"))).append("\",");
            json.append("\"customerName\":\"").append(escapeJson((String) detail.get("CustomerName"))).append("\",");
            json.append("\"customerPhone\":\"").append(escapeJson((String) detail.get("PhoneNumber"))).append("\",");
            json.append("\"pickupLocation\":\"").append(escapeJson((String) detail.get("PickupLocation"))).append("\",");
            json.append("\"returnLocation\":\"").append(escapeJson((String) detail.get("ReturnLocation"))).append("\",");
            json.append("\"pickupTime\":\"").append(detail.get("PickupDateTime") != null ? detail.get("PickupDateTime").toString() : "").append("\",");
            json.append("\"returnTime\":\"").append(detail.get("ReturnDateTime") != null ? detail.get("ReturnDateTime").toString() : "").append("\",");
            json.append("\"kmDriven\":").append(detail.get("KmDriven") != null ? detail.get("KmDriven") : "0").append(",");
            json.append("\"fuelDiff\":").append(detail.get("FuelDiff") != null ? detail.get("FuelDiff") : "0");
        } else {
            json.append("\"kmDriven\":0,\"fuelDiff\":0");
        }
        json.append("},");

        json.append("\"preHandover\":");
        if (preHandover != null) {
            json.append("{");
            json.append("\"odo\":").append(preHandover.getOdoReading()).append(",");
            json.append("\"fuel\":").append(preHandover.getFuelPercent()).append(",");
            json.append("\"exterior\":\"").append(escapeJson(preHandover.getExteriorCondition())).append("\",");
            json.append("\"interior\":\"").append(escapeJson(preHandover.getInteriorCondition())).append("\",");
            json.append("\"existingDamage\":\"").append(escapeJson(preHandover.getExistingDamage())).append("\",");
            json.append("\"customerSignature\":\"").append(escapeJson(preHandover.getCustomerSignature())).append("\",");
            json.append("\"inspectedAt\":\"").append(preHandover.getInspectedAt() != null ? preHandover.getInspectedAt().toString() : "").append("\",");
            String staffName = "";
            if (detail != null && detail.get("PreHandover") instanceof Map<?, ?> m && m.get("StaffName") != null) {
                staffName = m.get("StaffName").toString();
            }
            json.append("\"staffName\":\"").append(escapeJson(staffName)).append("\",");
            json.append("\"images\":[");
            if (detail != null && detail.get("PreHandover") instanceof Map<?, ?> m && m.get("images") instanceof List<?> imgList) {
                for (int i = 0; i < imgList.size(); i++) {
                    if (i > 0) json.append(",");
                    if (imgList.get(i) instanceof Map<?, ?> imgMap) {
                        json.append("{");
                        json.append("\"angle\":\"").append(escapeJson((String) imgMap.get("angle"))).append("\",");
                        json.append("\"url\":\"").append(escapeJson((String) imgMap.get("url"))).append("\"");
                        json.append("}");
                    }
                }
            }
            json.append("]");
            json.append("},");
        } else {
            json.append("null,");
        }

        json.append("\"returnInspection\":");
        if (returnInspection != null) {
            json.append("{");
            json.append("\"inspectionId\":").append(returnInspection.getInspectionId()).append(",");
            json.append("\"odo\":").append(returnInspection.getOdoReading()).append(",");
            json.append("\"fuel\":").append(returnInspection.getFuelPercent()).append(",");
            json.append("\"exterior\":\"").append(escapeJson(returnInspection.getExteriorCondition())).append("\",");
            json.append("\"interior\":\"").append(escapeJson(returnInspection.getInteriorCondition())).append("\",");
            json.append("\"existingDamage\":\"").append(escapeJson(returnInspection.getExistingDamage())).append("\",");
            json.append("\"customerSignature\":\"").append(escapeJson(returnInspection.getCustomerSignature())).append("\",");
            json.append("\"inspectedAt\":\"").append(returnInspection.getInspectedAt() != null ? returnInspection.getInspectedAt().toString() : "").append("\",");
            String staffName = "";
            if (detail != null && detail.get("ReturnReport") instanceof Map<?, ?> m && m.get("StaffName") != null) {
                staffName = m.get("StaffName").toString();
            }
            json.append("\"staffName\":\"").append(escapeJson(staffName)).append("\",");
            json.append("\"images\":[");
            if (detail != null && detail.get("ReturnReport") instanceof Map<?, ?> m && m.get("images") instanceof List<?> imgList) {
                for (int i = 0; i < imgList.size(); i++) {
                    if (i > 0) json.append(",");
                    if (imgList.get(i) instanceof Map<?, ?> imgMap) {
                        json.append("{");
                        json.append("\"angle\":\"").append(escapeJson((String) imgMap.get("angle"))).append("\",");
                        json.append("\"url\":\"").append(escapeJson((String) imgMap.get("url"))).append("\"");
                        json.append("}");
                    }
                }
            }
            json.append("]");
            json.append("},");
        } else {
            json.append("null,");
        }

        json.append("\"damageCases\":[");
        if (cases != null) {
            for (int i = 0; i < cases.size(); i++) {
                if (i > 0) json.append(",");
                IncidentDamageCase c = cases.get(i);
                json.append("{");
                json.append("\"caseId\":").append(c.getCaseId()).append(",");
                json.append("\"incidentType\":\"").append(escapeJson(c.getIncidentType())).append("\",");
                json.append("\"description\":\"").append(escapeJson(c.getDescription())).append("\",");
                json.append("\"status\":\"").append(escapeJson(c.getStatus())).append("\",");
                json.append("\"estimatedCost\":").append(c.getEstimatedRepairCost() != null ? c.getEstimatedRepairCost().toPlainString() : "0").append(",");
                json.append("\"approvedCost\":").append(c.getApprovedRepairCost() != null ? c.getApprovedRepairCost().toPlainString() : "0").append(",");
                json.append("\"images\":[");
                List<IncidentImage> imgs = c.getImages();
                if (imgs != null) {
                    for (int j = 0; j < imgs.size(); j++) {
                        if (j > 0) json.append(",");
                        IncidentImage img = imgs.get(j);
                        json.append("{");
                        json.append("\"photoUrl\":\"").append(escapeJson(img.getPhotoUrl())).append("\",");
                        json.append("\"description\":\"").append(escapeJson(img.getDescription())).append("\"");
                        json.append("}");
                    }
                }
                json.append("]");
                json.append("}");
            }
        }
        json.append("],");

        json.append("\"extraCharges\":[");
        if (extraCharges != null) {
            for (int i = 0; i < extraCharges.size(); i++) {
                if (i > 0) json.append(",");
                com.swp391.acrs.model.ExtraCharge ec = extraCharges.get(i);
                json.append("{");
                json.append("\"chargeId\":").append(ec.getChargeId()).append(",");
                json.append("\"chargeType\":\"").append(escapeJson(ec.getChargeType())).append("\",");
                json.append("\"amount\":").append(ec.getAmount() != null ? ec.getAmount().toPlainString() : "0").append(",");
                json.append("\"description\":\"").append(escapeJson(ec.getDescription())).append("\",");
                json.append("\"createdAt\":\"").append(ec.getCreatedAt() != null ? ec.getCreatedAt().toString() : "").append("\"");
                json.append("}");
            }
        }
        json.append("],");

        json.append("\"settlement\":");
        BigDecimal initDep = (settlement != null && settlement.getInitialDeposit() != null)
                ? settlement.getInitialDeposit()
                : (booking.getDepositAmount() != null ? booking.getDepositAmount() : BigDecimal.ZERO);
        BigDecimal effDamage = (settlement != null && settlement.getDeductedDamage() != null && settlement.getDeductedDamage().compareTo(BigDecimal.ZERO) > 0)
                ? settlement.getDeductedDamage()
                : totalApprovedDamage;
        BigDecimal effCharges = BigDecimal.ZERO;
        if (settlement != null && settlement.getDeductedCharges() != null) {
            effCharges = settlement.getDeductedCharges();
        } else if (extraCharges != null) {
            for (com.swp391.acrs.model.ExtraCharge ec : extraCharges) {
                if (ec.getAmount() != null) effCharges = effCharges.add(ec.getAmount());
            }
        }
        BigDecimal totalDeductions = effDamage.add(effCharges);
        BigDecimal netRefund = totalDeductions.compareTo(initDep) <= 0 ? initDep.subtract(totalDeductions) : BigDecimal.ZERO;
        BigDecimal extraCompensationNeeded = totalDeductions.compareTo(initDep) > 0 ? totalDeductions.subtract(initDep) : BigDecimal.ZERO;

        json.append("{");
        json.append("\"initialDeposit\":").append(initDep.toPlainString()).append(",");
        json.append("\"deductedDamage\":").append(effDamage.toPlainString()).append(",");
        json.append("\"deductedCharges\":").append(effCharges.toPlainString()).append(",");
        json.append("\"deductedTrafficFine\":0,");
        json.append("\"refundAmount\":").append(netRefund.toPlainString()).append(",");
        json.append("\"holdFineAmount\":0,");
        json.append("\"refundPart1Amount\":").append(netRefund.toPlainString()).append(",");
        json.append("\"netRefund\":").append(netRefund.toPlainString()).append(",");
        json.append("\"extraCompensationNeeded\":").append(extraCompensationNeeded.toPlainString()).append(",");
        json.append("\"holdUntilDate\":\"\",");
        json.append("\"daysRemaining\":0,");
        json.append("\"trafficFineChecked\":true,");
        String sStatus = settlement != null ? settlement.getSettlementStatus() : "AutoSettled";
        json.append("\"settlementStatus\":\"").append(escapeJson(sStatus)).append("\",");
        String tDetails = settlement != null ? settlement.getTrafficFineDetails() : "";
        json.append("\"trafficFineDetails\":\"").append(escapeJson(tDetails)).append("\",");
        String bName = (settlement != null && settlement.getRefundBankName() != null) ? settlement.getRefundBankName() : "Vietcombank";
        json.append("\"refundBankName\":\"").append(escapeJson(bName)).append("\",");
        String aNum = (settlement != null && settlement.getRefundAccountNumber() != null) ? settlement.getRefundAccountNumber() : "";
        json.append("\"refundAccountNumber\":\"").append(escapeJson(aNum)).append("\",");
        String aHolder = (settlement != null && settlement.getRefundAccountHolder() != null) ? settlement.getRefundAccountHolder() : "";
        json.append("\"refundAccountHolder\":\"").append(escapeJson(aHolder)).append("\",");
        String tRef = (settlement != null && settlement.getRefundTransactionRef() != null) ? settlement.getRefundTransactionRef() : "";
        json.append("\"refundTransactionRef\":\"").append(escapeJson(tRef)).append("\"");
        json.append("}");

        json.append("}");
        response.getWriter().write(json.toString());
    }

    private void handleSettleTrafficFinePart2(HttpServletRequest request, HttpServletResponse response, User currentManager)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        int bookingId;
        try {
            bookingId = Integer.parseInt(request.getParameter("bookingId"));
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Mã booking không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/complete-contract?filter=holding");
            return;
        }

        Booking booking = bookingDAO.getBookingById(bookingId);
        DepositSettlement settlement = depositSettlementDAO.getByBookingId(bookingId);
        if (settlement == null) {
            session.setAttribute("errorMessage", "Không tìm thấy hồ sơ quyết toán cọc!");
            response.sendRedirect(request.getContextPath() + "/complete-contract?filter=holding");
            return;
        }

        if (booking == null || !"Completed".equalsIgnoreCase(booking.getBookingStatus())) {
            session.setAttribute("errorMessage", "Hợp đồng chưa hoàn tất Đợt 1 (Đóng hợp đồng). Không thể quyết toán phạt nguội Đợt 2!");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        if (!"HeldForTrafficFine".equalsIgnoreCase(settlement.getSettlementStatus())
                && !"HoldingForTrafficFine".equalsIgnoreCase(settlement.getSettlementStatus())) {
            session.setAttribute("errorMessage", "Hồ sơ không ở trạng thái giữ cọc phạt nguội Đợt 2!");
            response.sendRedirect(request.getContextPath() + "/complete-contract");
            return;
        }

        BigDecimal deductedFine = BigDecimal.ZERO;
        String fineParam = request.getParameter("deductedTrafficFine");
        if (fineParam != null && !fineParam.trim().isEmpty()) {
            try {
                deductedFine = new BigDecimal(fineParam.trim().replaceAll("[^0-9]", ""));
            } catch (Exception ignored) {}
        }

        String fineDetails = request.getParameter("trafficFineDetails");
        if (fineDetails == null || fineDetails.trim().isEmpty()) {
            fineDetails = (deductedFine.compareTo(BigDecimal.ZERO) > 0)
                    ? ("Khấu trừ vi phạm phạt nguội CSGT: " + deductedFine + " VNĐ.")
                    : "Đã tra cứu dữ liệu CSGT. Không phát hiện vi phạm giao thông.";
        }

        BigDecimal holdAmount = new BigDecimal("2000000");
        BigDecimal part2Refund = holdAmount.subtract(deductedFine);
        if (part2Refund.compareTo(BigDecimal.ZERO) < 0) {
            part2Refund = BigDecimal.ZERO;
        }

        // Tiếp nhận ảnh chứng từ chuyển tiền Đợt 2 (BR-75)
        String evidencePath = null;
        try {
            Part filePart = request.getPart("refundEvidenceFilePart2");
            if (filePart != null && filePart.getSize() > 0) {
                String realPath = request.getServletContext().getRealPath("");
                evidencePath = FileUploadUtil.saveFile(filePart, realPath, "refunds");
            }
        } catch (Exception ignored) {}

        String base64Evidence = request.getParameter("refundEvidenceBase64Part2");
        if (evidencePath == null && base64Evidence != null && !base64Evidence.trim().isEmpty()) {
            evidencePath = base64Evidence.trim();
        }

        if (part2Refund.compareTo(BigDecimal.ZERO) > 0 && evidencePath == null) {
            session.setAttribute("errorMessage", "Quy định BR-75: Bắt buộc đính kèm ảnh chứng từ / hóa đơn chuyển khoản hoàn cọc Đợt 2!");
            response.sendRedirect(request.getContextPath() + "/complete-contract?filter=holding");
            return;
        }

        boolean success = depositSettlementDAO.finalizeTrafficFineRefund(bookingId, currentManager.getUserId(),
                deductedFine, part2Refund, fineDetails, evidencePath);

        if (success) {
            String bCode = booking.getBookingCode();
            session.setAttribute("successMessage", "Đã hoàn tất rà soát phạt nguội & hoàn nốt tiền cọc Đợt 2 thành công cho hợp đồng " + bCode + "!");
        } else {
            session.setAttribute("errorMessage", "Có lỗi xảy ra khi lưu quyết toán hoàn cọc Đợt 2.");
        }
        response.sendRedirect(request.getContextPath() + "/complete-contract?filter=holding");
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
