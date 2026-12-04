package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingDAO;
import com.swp391.acrs.dao.CustomerProfileDAO;
import com.swp391.acrs.dao.DepositSettlementDAO;
import com.swp391.acrs.dao.ExtraChargeDAO;
import com.swp391.acrs.dao.InspectionDAO;
import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.Booking;
import com.swp391.acrs.model.CustomerProfile;
import com.swp391.acrs.model.DepositSettlement;
import com.swp391.acrs.model.ExtraCharge;
import com.swp391.acrs.model.InspectionReport;
import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.VehicleDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * URL Mapping: /invoice, /admin/invoice
 * Chức năng: Xuất và hiển thị hóa đơn thanh toán điện tử cho khách hàng và nhân viên đối soát.
 * Phương thức: doGet.
 * DAO & Tables: BookingDAO, PaymentTransactionDAO -> Bảng Bookings, PaymentTransactions, Users, Vehicles.
 */


@WebServlet(name = "InvoiceServlet", urlPatterns = {"/invoice", "/booking-invoice"})
public class InvoiceServlet extends HttpServlet {

    private final BookingDAO bookingDAO = new BookingDAO();
    private final VehicleDAO vehicleDAO = new VehicleDAO();
    private final CustomerProfileDAO customerProfileDAO = new CustomerProfileDAO();
    private final DepositSettlementDAO depositSettlementDAO = new DepositSettlementDAO();
    private final ExtraChargeDAO extraChargeDAO = new ExtraChargeDAO();
    private final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();
    private final InspectionDAO inspectionDAO = new InspectionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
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

        // Fetch vehicle & user details
        VehicleDTO vehicle = vehicleDAO.getVehicleDetailsById(booking.getVehicleId());
        User customerUser = customerProfileDAO.getUserByCustomerId(booking.getCustomerId());

        // Nếu là khách hàng (RoleId == 4), chỉ được phép xem hóa đơn của chính mình
        if (user.getRoleId() == 4 && (customerUser == null || customerUser.getUserId() != user.getUserId())) {
            response.sendRedirect(request.getContextPath() + "/my-bookings");
            return;
        }

        CustomerProfile customerProfile = null;
        if (customerUser != null) {
            customerProfile = customerProfileDAO.getCustomerProfileByUserId(customerUser.getUserId());
        }

        DepositSettlement depositSettlement = depositSettlementDAO.getByBookingId(booking.getBookingId());
        List<ExtraCharge> extraCharges = extraChargeDAO.getExtraChargesByBookingId(booking.getBookingId());
        List<PaymentTransaction> transactions = paymentTransactionDAO.getTransactionsByBookingId(booking.getBookingId());
        InspectionReport pickupInspection = inspectionDAO.getPreHandoverInspectionByBookingId(booking.getBookingId());
        InspectionReport returnInspection = inspectionDAO.getReturnInspectionByBookingId(booking.getBookingId());
        com.swp391.acrs.dao.RentalExtensionDAO rentalExtensionDAO = new com.swp391.acrs.dao.RentalExtensionDAO();
        List<com.swp391.acrs.model.RentalExtension> approvedExtensions = rentalExtensionDAO.getApprovedExtensionsByBookingId(booking.getBookingId());
        BigDecimal approvedExtensionFee = rentalExtensionDAO.getApprovedExtensionFeeByBookingId(booking.getBookingId());

        // Calculate rental days
        long days = 1;
        if (booking.getPickupDateTime() != null && booking.getReturnDateTime() != null) {
            long diffMillis = booking.getReturnDateTime().getTime() - booking.getPickupDateTime().getTime();
            days = Math.max(1, (long) Math.ceil(diffMillis / (1000.0 * 60 * 60 * 24)));
        }

        // Bóc tách khoản mục chịu thuế GTGT (dịch vụ) và khoản mục phi thương mại/phi thuế (bồi thường, phạt vi phạm)
        List<ExtraCharge> taxableExtraCharges = new ArrayList<>();
        List<ExtraCharge> nonTaxableCharges = new ArrayList<>();
        BigDecimal taxableExtraTotal = BigDecimal.ZERO;
        BigDecimal nonTaxableExtraTotal = BigDecimal.ZERO;

        if (extraCharges != null) {
            for (ExtraCharge ec : extraCharges) {
                String type = ec.getChargeType() != null ? ec.getChargeType().toUpperCase() : "";
                String desc = ec.getDescription() != null ? ec.getDescription().toLowerCase() : "";
                if (type.contains("DAMAGE") || desc.contains("hư hại") || desc.contains("bồi thường") || desc.contains("trầy xước")
                        || type.contains("FINE") || type.contains("TRAFFIC") || desc.contains("phạt")) {
                    nonTaxableCharges.add(ec);
                    if (ec.getAmount() != null) {
                        nonTaxableExtraTotal = nonTaxableExtraTotal.add(ec.getAmount());
                    }
                } else {
                    taxableExtraCharges.add(ec);
                    if (ec.getAmount() != null) {
                        taxableExtraTotal = taxableExtraTotal.add(ec.getAmount());
                    }
                }
            }
        }

        // 1. Doanh thu dịch vụ chịu thuế GTGT (Theo Nghị định 123/2020/NĐ-CP & Thông tư 78/2021/TT-BTC)
        BigDecimal rentalAmountPreTax = booking.getRentalAmount() != null ? booking.getRentalAmount() : BigDecimal.ZERO;
        BigDecimal deliveryFeePreTax = booking.getDeliveryFee() != null ? booking.getDeliveryFee() : BigDecimal.ZERO;
        BigDecimal subtotalServices = rentalAmountPreTax.add(deliveryFeePreTax).add(taxableExtraTotal);
        BigDecimal vatRate = new BigDecimal("0.10"); // Thuế suất GTGT 10%
        BigDecimal vatAmount = subtotalServices.multiply(vatRate);
        BigDecimal totalInvoiceAmount = subtotalServices.add(vatAmount);
        String totalInvoiceWords = toVietnameseWords(totalInvoiceAmount.longValue());

        // Định danh Hóa đơn điện tử chuẩn Nghị định 123/2020/NĐ-CP & Thông tư 78/2021/TT-BTC
        String invoiceFormNo = "1"; // Mẫu số 1: Hóa đơn GTGT
        String invoiceSerial = "1C26TAA"; // 1: HĐ GTGT, C: Có mã CQT, 26: Năm 2026, T: Doanh nghiệp, AA: Ký hiệu
        String invoiceNumber = String.format("%08d", booking.getBookingId());

        // Mã của cơ quan thuế (Chuỗi mã băm định dạng chuẩn Tổng cục Thuế)
        String hashSeed = (booking.getBookingCode() != null ? booking.getBookingCode() : "BK") + "-" + booking.getBookingId() + "-GDT-2026";
        String hexHash = Integer.toHexString(hashSeed.hashCode()).toUpperCase();
        while (hexHash.length() < 24) {
            hexHash = hexHash + Integer.toHexString((hexHash + booking.getBookingId()).hashCode()).toUpperCase();
        }
        if (hexHash.length() > 24) {
            hexHash = hexHash.substring(0, 24);
        }
        String taxAuthorityCode = "0026E1C26TAA" + hexHash;

        // Thời điểm lập hóa đơn và Thời điểm ký số
        Date invoiceIssueDate = booking.getActualReturnDateTime() != null
                ? booking.getActualReturnDateTime()
                : (booking.getReturnDateTime() != null ? booking.getReturnDateTime() : (booking.getCreatedAt() != null ? booking.getCreatedAt() : new Date()));
        Date invoiceSignedDate = new Date(invoiceIssueDate.getTime() + 135_000L); // Ký số sau thời điểm lập 2 phút 15 giây

        // 2. Các khoản ngoài doanh thu VAT (Tiền đặt cọc thế chân và Bồi thường tài sản)
        BigDecimal initialDeposit = (depositSettlement != null && depositSettlement.getInitialDeposit() != null)
                ? depositSettlement.getInitialDeposit()
                : (booking.getDepositAmount() != null ? booking.getDepositAmount() : BigDecimal.ZERO);
        BigDecimal refundAmount = (depositSettlement != null && depositSettlement.getRefundAmount() != null)
                ? depositSettlement.getRefundAmount()
                : initialDeposit;

        BigDecimal deductedCharges = (depositSettlement != null && depositSettlement.getDeductedCharges() != null)
                ? depositSettlement.getDeductedCharges() : BigDecimal.ZERO;
        BigDecimal deductedDamage = (depositSettlement != null && depositSettlement.getDeductedDamage() != null)
                ? depositSettlement.getDeductedDamage() : BigDecimal.ZERO;
        BigDecimal deductedTrafficFine = (depositSettlement != null && depositSettlement.getDeductedTrafficFine() != null)
                ? depositSettlement.getDeductedTrafficFine() : BigDecimal.ZERO;

        BigDecimal totalDeducted = deductedCharges.add(deductedDamage).add(deductedTrafficFine);
        BigDecimal netCustomerCost = totalInvoiceAmount.add(deductedDamage).add(deductedTrafficFine);

        BigDecimal extraPaidAmount = paymentTransactionDAO.getExtraCompensationPaid(booking.getBookingId());
        PaymentTransaction extraPaymentTx = paymentTransactionDAO.getExtraCompensationTransaction(booking.getBookingId());

        String netCostInWords = toVietnameseWords(netCustomerCost.longValue());

        request.setAttribute("booking", booking);
        request.setAttribute("vehicle", vehicle);
        request.setAttribute("customerUser", customerUser);
        request.setAttribute("customerProfile", customerProfile);
        request.setAttribute("depositSettlement", depositSettlement);
        request.setAttribute("extraCharges", extraCharges);
        request.setAttribute("taxableExtraCharges", taxableExtraCharges);
        request.setAttribute("nonTaxableCharges", nonTaxableCharges);
        request.setAttribute("paymentTransactions", transactions);
        request.setAttribute("pickupInspection", pickupInspection);
        request.setAttribute("returnInspection", returnInspection);
        request.setAttribute("rentalDays", days);

        // Hóa đơn GTGT
        request.setAttribute("invoiceFormNo", invoiceFormNo);
        request.setAttribute("invoiceSerial", invoiceSerial);
        request.setAttribute("invoiceNumber", invoiceNumber);
        request.setAttribute("taxAuthorityCode", taxAuthorityCode);
        request.setAttribute("invoiceIssueDate", invoiceIssueDate);
        request.setAttribute("invoiceSignedDate", invoiceSignedDate);
        request.setAttribute("rentalAmountPreTax", rentalAmountPreTax);
        request.setAttribute("deliveryFeePreTax", deliveryFeePreTax);
        request.setAttribute("taxableExtraTotal", taxableExtraTotal);
        request.setAttribute("subtotalServices", subtotalServices);
        request.setAttribute("vatAmount", vatAmount);
        request.setAttribute("totalInvoiceAmount", totalInvoiceAmount);
        request.setAttribute("totalInvoiceWords", totalInvoiceWords);

        // Đơn vị cung cấp giải pháp HĐĐT
        request.setAttribute("solutionProvider", "Tập đoàn Công nghiệp - Viễn thông Quân đội (Viettel S-Invoice)");
        request.setAttribute("providerTaxId", "0100109106");
        request.setAttribute("solutionWebsite", "https://sinvoice.viettel.vn");
        request.setAttribute("gdtPortal", "https://hoadondientu.gdt.gov.vn");

        // Dữ liệu phụ lục cọc & bồi thường
        request.setAttribute("initialDeposit", initialDeposit);
        request.setAttribute("refundAmount", refundAmount);
        request.setAttribute("deductedCharges", deductedCharges);
        request.setAttribute("deductedDamage", deductedDamage);
        request.setAttribute("deductedTrafficFine", deductedTrafficFine);
        request.setAttribute("totalDeducted", totalDeducted);
        request.setAttribute("netCustomerCost", netCustomerCost);
        request.setAttribute("netCostInWords", netCostInWords);
        request.setAttribute("extraPaidAmount", extraPaidAmount);
        request.setAttribute("extraPaymentTx", extraPaymentTx);
        request.setAttribute("approvedExtensions", approvedExtensions);
        request.setAttribute("approvedExtensionFee", approvedExtensionFee);

        request.getRequestDispatcher("/invoice.jsp").forward(request, response);
    }

    private static final String[] DIGITS = {
            "không", "một", "hai", "ba", "bốn", "năm", "sáu", "bảy", "tám", "chín"
    };

    private String toVietnameseWords(long number) {
        if (number <= 0) return "Không đồng chẵn.";
        StringBuilder sb = new StringBuilder();
        long billions = number / 1_000_000_000;
        long millions = (number % 1_000_000_000) / 1_000_000;
        long thousands = (number % 1_000_000) / 1_000;
        long units = number % 1_000;

        if (billions > 0) {
            sb.append(readThreeDigits(billions, true)).append(" tỷ ");
        }
        if (millions > 0) {
            sb.append(readThreeDigits(millions, sb.length() == 0)).append(" triệu ");
        }
        if (thousands > 0) {
            sb.append(readThreeDigits(thousands, sb.length() == 0)).append(" nghìn ");
        }
        if (units > 0) {
            sb.append(readThreeDigits(units, sb.length() == 0)).append(" ");
        }

        String res = sb.toString().trim().replaceAll("\\s+", " ") + " đồng chẵn.";
        return Character.toUpperCase(res.charAt(0)) + res.substring(1);
    }

    private String readThreeDigits(long n, boolean isHighestGroup) {
        long hundreds = n / 100;
        long tens = (n % 100) / 10;
        long ones = n % 10;

        StringBuilder sb = new StringBuilder();
        if (hundreds > 0 || !isHighestGroup) {
            sb.append(DIGITS[(int) hundreds]).append(" trăm ");
        }

        if (tens > 1) {
            sb.append(DIGITS[(int) tens]).append(" mươi ");
            if (ones == 1) sb.append("mốt");
            else if (ones == 5) sb.append("lăm");
            else if (ones > 0) sb.append(DIGITS[(int) ones]);
        } else if (tens == 1) {
            sb.append("mười ");
            if (ones == 5) sb.append("lăm");
            else if (ones > 0) sb.append(DIGITS[(int) ones]);
        } else {
            if (ones > 0) {
                if (hundreds > 0 || !isHighestGroup) {
                    sb.append("lẻ ");
                }
                sb.append(DIGITS[(int) ones]);
            }
        }
        return sb.toString().trim();
    }
}
