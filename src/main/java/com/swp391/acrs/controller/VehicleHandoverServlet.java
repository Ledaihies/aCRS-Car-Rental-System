package com.swp391.acrs.controller;

import com.swp391.acrs.dao.InspectionReportDAO;
import com.swp391.acrs.dao.PreHandoverInspectionDAO;
import com.swp391.acrs.model.HandoverPhotos;
import com.swp391.acrs.model.HandoverSubmission;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.UploadStorage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

/**
 * URL Mapping: /staff/handover
 * Chức năng: Bàn giao xe cho khách tại bãi: chụp ảnh CCCD, bằng lái, hợp đồng giấy đã ký, biên lai cọc VietQR, chuyển trạng thái xe & booking sang 'Rented'.
 * Phương thức: doGet (biểu mẫu giao xe), doPost (lưu chứng từ và hoàn tất giao xe).
 * DAO & Tables: InspectionReportDAO, PreHandoverInspectionDAO, DepositSettlementDAO -> Bảng RentalContractEvidences, InspectionReports, Bookings, Vehicles.
 */
@WebServlet(name="VehicleHandoverServlet",urlPatterns={"/staff/handover"})
@MultipartConfig(fileSizeThreshold=1024*1024,maxFileSize=5*1024*1024,maxRequestSize=64*1024*1024) // tối đa 11 ảnh × 5MB
public class VehicleHandoverServlet extends HttpServlet {
    private static final String VIEW="/WEB-INF/views/staff/vehicle-handover.jsp";
    private final PreHandoverInspectionDAO inspections=new PreHandoverInspectionDAO();
    private final InspectionReportDAO handovers=new InspectionReportDAO();
    private final com.swp391.acrs.dao.PaymentTransactionDAO paymentTransactionDAO = new com.swp391.acrs.dao.PaymentTransactionDAO();
    private final com.swp391.acrs.dao.DepositSettlementDAO depositSettlementDAO = new com.swp391.acrs.dao.DepositSettlementDAO();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException { handle(req,resp,false); }
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException { handle(req,resp,true); }

    private void handle(HttpServletRequest req,HttpServletResponse resp,boolean post) throws ServletException,IOException {
        req.setCharacterEncoding("UTF-8");resp.setContentType("text/html;charset=UTF-8");resp.setHeader("Cache-Control","no-store");resp.setHeader("X-Content-Type-Options","nosniff");
        HttpSession session=req.getSession();
        if(session.getAttribute("handoverCsrf")==null) session.setAttribute("handoverCsrf",UUID.randomUUID().toString());
        new com.swp391.acrs.dao.BookingDAO().syncOverdueBookingsAndVehicles();
        User user=session.getAttribute("user") instanceof User u?u:null;
        req.setAttribute("staffName",user==null?"Staff":user.getFullName());
        try {
            if(post) requireParsableUpload(req);
            if(user==null||user.getRoleId()!=3) {
                if(post) resp.setStatus(user==null?401:403);
                req.setAttribute("notice","Đăng nhập Staff và chọn booking từ màn tra cứu để bàn giao xe.");
            } else if(req.getParameter("bookingId")==null) {
                req.setAttribute("notice","Chọn một booking đã xác nhận để bắt đầu giao xe.");
                com.swp391.acrs.dao.StaffDashboardDAO staffDAO = new com.swp391.acrs.dao.StaffDashboardDAO();
                req.setAttribute("pendingBookings", staffDAO.getPendingHandoverBookings());
            } else {
                int id=Integer.parseInt(req.getParameter("bookingId"));
                if(id<1) throw new NumberFormatException();
                Set<String> scope=scope(session);boolean all=Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
                Map<String,Object> booking=inspections.load(id,user.getUserId(),scope,all);
                req.setAttribute("booking",booking);

                boolean depositPaid = paymentTransactionDAO.hasSuccessfulDeposit(id);
                if (!depositPaid && booking != null) {
                    Object dpObj = booking.get("DepositPaid");
                    Object daObj = booking.get("DepositAmount");
                    if (dpObj instanceof Number dp && daObj instanceof Number da && da.doubleValue() > 0) {
                        depositPaid = dp.doubleValue() >= da.doubleValue();
                    }
                }
                // Chỉ đọc trạng thái cọc qua GET. Ghi nhận cọc (confirm_deposit / confirm_deposit_ajax) chỉ xử lý ở nhánh POST bên dưới, có kiểm tra CSRF.
                if (!post && "check_deposit_status".equals(req.getParameter("action"))) {
                    resp.setContentType("application/json;charset=UTF-8");
                    resp.getWriter().write("{\"paid\":" + depositPaid + "}");
                    return;
                }
                req.setAttribute("depositPaid", depositPaid);

                String stepParam = req.getParameter("step");
                if (!depositPaid) {
                    // Chưa nộp tiền cọc: BẮT BUỘC ở Bước 1, không cho phép vào Bước 2
                    stepParam = "deposit";
                } else if (stepParam == null || stepParam.isBlank()) {
                    // Đã nộp tiền cọc: mặc định hiển thị Bước 2 (nhưng vẫn có thể bấm lùi lại Bước 1)
                    stepParam = "handover";
                }
                req.setAttribute("currentStep", stepParam);

                com.swp391.acrs.model.DepositSettlement existingSettlement = depositSettlementDAO.getByBookingId(id);
                req.setAttribute("settlement", existingSettlement);

                if(post) {
                    if(!Objects.equals(session.getAttribute("handoverCsrf"),req.getParameter("csrf"))) throw new SecurityException("Phiên biểu mẫu đã hết hạn. Tải lại trang.");
                    String action = req.getParameter("action");

                    // BƯỚC 1: XÁC NHẬN THU CỌC TỰ ĐỘNG CHUYỂN SANG THỦ TỤC GIAO XE (Hỗ trợ cả POST thường lẫn AJAX)
                    if ("confirm_deposit".equals(action) || "confirm_deposit_ajax".equals(action)) {
                        String refundBankName = req.getParameter("refundBankName");
                        String refundAccountNumber = req.getParameter("refundAccountNumber");
                        String refundAccountHolder = req.getParameter("refundAccountHolder");

                        if (!paymentTransactionDAO.hasSuccessfulDeposit(id)) {
                            Object depObj = booking.get("DepositAmount");
                            java.math.BigDecimal dep = depObj != null ? new java.math.BigDecimal(depObj.toString()) : java.math.BigDecimal.ZERO;
                            String bCode = Objects.toString(booking.get("BookingCode"), "" + id);

                            com.swp391.acrs.model.PaymentTransaction pt = new com.swp391.acrs.model.PaymentTransaction();
                            pt.setBookingId(id);
                            pt.setTransactionRef("VQR_DEP_" + bCode + "_" + System.currentTimeMillis());
                            pt.setPaymentMethod("VietQR MBBank");
                            pt.setTransactionType("Deposit_Pay"); // cùng loại với cọc VietQR trong InspectionReportDAO.completeHandover
                            pt.setAmount(dep);
                            pt.setTransactionStatus("Success");
                            pt.setBankCode("MBBank");
                            pt.setPayDate(new java.util.Date());
                            paymentTransactionDAO.createTransaction(pt);
                        }

                        com.swp391.acrs.model.DepositSettlement ds = existingSettlement;
                        if (ds == null) {
                            ds = new com.swp391.acrs.model.DepositSettlement();
                            ds.setBookingId(id);
                            ds.setProcessedByStaffId(user.getUserId());
                            Object depObj = booking.get("DepositAmount");
                            java.math.BigDecimal dep = depObj != null ? new java.math.BigDecimal(depObj.toString()) : java.math.BigDecimal.ZERO;
                            ds.setInitialDeposit(dep);
                            ds.setDeductedCharges(java.math.BigDecimal.ZERO);
                            ds.setDeductedDamage(java.math.BigDecimal.ZERO);
                            ds.setDeductedTrafficFine(java.math.BigDecimal.ZERO);
                            ds.setRefundAmount(dep);
                            ds.setSettlementStatus("StaffSettled");
                        }
                        if (refundBankName != null && !refundBankName.isBlank()) ds.setRefundBankName(refundBankName.trim());
                        if (refundAccountNumber != null && !refundAccountNumber.isBlank()) ds.setRefundAccountNumber(refundAccountNumber.trim());
                        if (refundAccountHolder != null && !refundAccountHolder.isBlank()) ds.setRefundAccountHolder(refundAccountHolder.trim());
                        depositSettlementDAO.saveOrUpdateSettlement(ds);

                        if ("confirm_deposit_ajax".equals(action)) {
                            resp.setContentType("application/json;charset=UTF-8");
                            resp.getWriter().write("{\"success\":true}");
                            return;
                        }

                        // Tự động nhảy sang trang thủ tục giao xe
                        resp.sendRedirect(req.getContextPath() + "/staff/handover?bookingId=" + id + "&step=handover&depositSuccess=1");
                        return;
                    }

                    // BƯỚC 2: THỦ TỤC BÀN GIAO XE & KÍCH HOẠT HỢP ĐỒNG
                    if (!depositPaid) {
                        throw new IllegalArgumentException("Khách hàng chưa hoàn tất nộp tiền cọc. Vui lòng thanh toán cọc ở Bước 1 trước khi tiến hành thủ tục giao xe.");
                    }
                    // Staff phải xác nhận đã đối chiếu giấy tờ gốc và người nhận xe đúng là khách hàng trên booking.
                    if(!"on".equals(req.getParameter("identityConfirmed")))
                        throw new IllegalArgumentException("Xác nhận đã kiểm tra giấy tờ gốc và người nhận xe đúng là khách hàng trên booking.");
                    for(String item:List.of("verifyCccd","verifyGplx","verifyEngineChassis","photoTaken","customerAgreedTerms"))
                        if(!"on".equals(req.getParameter(item))) throw new IllegalArgumentException("Hoàn tất kiểm tra giấy tờ, số khung máy, xác nhận điều khoản và chụp ảnh hồ sơ trước khi giao xe.");
                    // Mục 8 trong biên bản gộp cả chìa khóa và giấy tờ vào một xác nhận (giống bản mẫu).
                    boolean keysAndDocs="on".equals(req.getParameter("keysAndDocs"));
                    HandoverSubmission submission=new HandoverSubmission(
                            // Luôn giao đúng xe đang gán cho booking. Muốn giao xe khác thì đổi trước ở màn Đổi xe (/staff/vehicle-swap),
                            // nơi ghi lý do và cập nhật xe cũ/xe mới trong một giao dịch; form này không nhận vehicleId nữa.
                            id, user.getUserId(), ((Number)booking.get("VehicleId")).intValue(),
                            parseInt(req.getParameter("odo"),"Số Km (ODO)"), parseInt(req.getParameter("fuel"),"Mức nhiên liệu"),
                            "on".equals(req.getParameter("exteriorOk")), "on".equals(req.getParameter("interiorOk")),
                            "on".equals(req.getParameter("lightsOk")), "on".equals(req.getParameter("tiresOk")),
                            keysAndDocs, keysAndDocs,
                            req.getParameter("notes"));
                    try {
                        submission.validate(); // kiểm tra trước để không lưu ảnh thừa khi form sai
                        HandoverPhotos photos=savePhotos(req,id);
                        handovers.completeHandover(submission,photos,scope,all);
                        try {
                            String refundBankName = req.getParameter("refundBankName");
                            String refundAccountNumber = req.getParameter("refundAccountNumber");
                            String refundAccountHolder = req.getParameter("refundAccountHolder");
                            com.swp391.acrs.model.DepositSettlement ds = depositSettlementDAO.getByBookingId(id);
                            if (ds == null) {
                                ds = new com.swp391.acrs.model.DepositSettlement();
                                ds.setBookingId(id);
                                ds.setProcessedByStaffId(user.getUserId());
                                Object depObj = booking.get("DepositAmount");
                                java.math.BigDecimal dep = depObj != null ? new java.math.BigDecimal(depObj.toString()) : java.math.BigDecimal.ZERO;
                                ds.setInitialDeposit(dep);
                                ds.setDeductedCharges(java.math.BigDecimal.ZERO);
                                ds.setDeductedDamage(java.math.BigDecimal.ZERO);
                                ds.setDeductedTrafficFine(java.math.BigDecimal.ZERO);
                                ds.setRefundAmount(dep);
                                ds.setSettlementStatus("StaffSettled");
                            }
                            if (refundBankName != null && !refundBankName.isBlank()) ds.setRefundBankName(refundBankName.trim());
                            if (refundAccountNumber != null && !refundAccountNumber.isBlank()) ds.setRefundAccountNumber(refundAccountNumber.trim());
                            if (refundAccountHolder != null && !refundAccountHolder.isBlank()) ds.setRefundAccountHolder(refundAccountHolder.trim());
                            depositSettlementDAO.saveOrUpdateSettlement(ds);
                        } catch (Exception ex) {
                            log("Warning: could not save initial deposit settlement bank info", ex);
                        }
                    } catch(Exception e) { deletePhotos(req); throw e; }
                    // Quay về màn tra cứu, lọc sẵn booking vừa giao (đã sang "Đang thuê") và hiện thông báo một lần.
                    String code=Objects.toString(booking.get("BookingCode"),"");
                    session.setAttribute("handoverSuccess",code);
                    resp.sendRedirect(req.getContextPath()+"/staff/bookings?q="+java.net.URLEncoder.encode(code,java.nio.charset.StandardCharsets.UTF_8));return;
                }
            }
        } catch(SecurityException e){resp.setStatus(403);req.setAttribute("error",e.getMessage());}
        catch(NumberFormatException e){resp.setStatus(400);req.setAttribute("error","Mã booking không hợp lệ.");}
        catch(IllegalArgumentException e){resp.setStatus(400);req.setAttribute("error",e.getMessage());}
        catch(Exception e){log("Vehicle handover failed",e);resp.setStatus(503);req.setAttribute("error","Chưa bàn giao được xe. Dữ liệu chưa được lưu; hãy tải lại trang và thử lại.");}
        try { loadState(req); }
        catch(IllegalArgumentException e){ if(req.getAttribute("error")==null) req.setAttribute("error",e.getMessage()); }
        catch(Exception e){ log("Vehicle handover view failed",e); if(req.getAttribute("error")==null) req.setAttribute("error","Chưa tải được dữ liệu bàn giao."); }
        req.getRequestDispatcher(VIEW).forward(req,resp);
    }

    /** Xác định màn hiển thị: đã giao xe, sẵn sàng giao, hoặc lý do chưa thể giao. */
    @SuppressWarnings("unchecked") // "booking" luôn được DAO tạo dưới dạng Map<String,Object>
    private void loadState(HttpServletRequest req) throws Exception {
        if(!(req.getAttribute("booking") instanceof Map<?,?> booking)) return;
        String status=Objects.toString(booking.get("BookingStatus"),"");
        if("InProgress".equals(status)||"Completed".equals(status)) { req.setAttribute("handedOver",true); return; }
        List<String> blockers=new ArrayList<>();
        try { PreHandoverInspectionDAO.requireEligible((Map<String,Object>)booking); } catch(IllegalArgumentException e){ blockers.add(e.getMessage()); }
        req.setAttribute("blockers",blockers);
        req.setAttribute("canHandover",blockers.isEmpty());
    }

    private int parseInt(String value,String label) {
        try { return Integer.parseInt(value==null?"":value.trim()); }
        catch(NumberFormatException e){ throw new IllegalArgumentException(label+" phải là số nguyên."); }
    }

    /** Field ảnh trên form → góc chụp lưu trong InspectionImages. */
    private static final Map<String,String> VEHICLE_PHOTO_FIELDS=Map.of(
            "photoFront","Front",
            "photoRear","Rear",
            "photoLeft","LeftSide",
            "photoRight","RightSide",
            "photoInterior","Interior",
            "photoUndercarriage","Undercarriage",
            "photoEngine","Engine"
    );

    /** Ảnh vượt giới hạn khiến Tomcat bỏ qua toàn bộ form; báo lỗi rõ ràng thay vì "phiên hết hạn". */
    private void requireParsableUpload(HttpServletRequest req) throws IOException,ServletException {
        String type=req.getContentType();
        if(type==null||!type.toLowerCase(Locale.ROOT).startsWith("multipart/")) return;
        try { req.getParts(); }
        catch(IllegalStateException e){ throw new IllegalArgumentException("Ảnh tải lên quá lớn (tối đa 5MB mỗi ảnh). Chọn ảnh nhỏ hơn và thử lại."); }
    }

    /**
     * Lưu ảnh chứng từ và ảnh xe vào handover/{bookingId}/ (ngoài webapp) và trả về khóa để ghi DB.
     * Không còn ký điện tử trên màn hình: chữ ký của khách là chữ ký trên hợp đồng giấy, nên ảnh hợp đồng
     * đã ký được dùng làm chữ ký xác nhận (InspectionReports.CustomerSignature).
     */
    private HandoverPhotos savePhotos(HttpServletRequest req,int bookingId) throws IOException,ServletException {
        List<String> saved=new ArrayList<>();
        req.setAttribute("handoverSavedPhotos",saved);
        String folder="handover/"+bookingId;
        String cccd=savePhoto(req,"photoCccd","ảnh CCCD",folder,saved);
        String gplx=savePhoto(req,"photoGplx","ảnh Bằng lái xe (GPLX)",folder,saved);
        // Cọc đã thu qua VietQR ở Bước 1 thì không cần biên lai giấy. Nếu Staff có tải biên lai lên
        // mà file lỗi (sai định dạng, quá lớn) thì báo lỗi, không lặng lẽ bỏ qua.
        String deposit = "CASHLESS_VIETQR";
        Part depPart = req.getPart("photoDeposit");
        if (depPart != null && depPart.getSize() > 0)
            deposit = savePhoto(req,"photoDeposit","ảnh biên lai thu cọc",folder,saved);
        String contract=savePhoto(req,"photoContract","ảnh hợp đồng đã ký",folder,saved);
        Map<String,String> vehicle=new LinkedHashMap<>();
        for(Map.Entry<String,String> f:VEHICLE_PHOTO_FIELDS.entrySet())
            vehicle.put(f.getValue(),savePhoto(req,f.getKey(),"ảnh xe (các góc)",folder,saved));
        return new HandoverPhotos(cccd,gplx,deposit,contract,contract,vehicle);
    }

    private String savePhoto(HttpServletRequest req,String field,String label,String folder,List<String> saved) throws IOException,ServletException {
        Part part=req.getPart(field);
        if(part==null||part.getSize()==0) throw new IllegalArgumentException("Thiếu "+label+".");
        try(var in=part.getInputStream()) {
            String key=storage().saveImage(in,folder); // kiểm tra chữ ký JPG/PNG và giới hạn 5MB
            saved.add(key);
            return key;
        } catch(IllegalArgumentException e) { throw new IllegalArgumentException(label.substring(0,1).toUpperCase()+label.substring(1)+": "+e.getMessage()); }
    }

    /** Giao xe thất bại thì xóa ảnh đã ghi ra đĩa để không để lại file mồ côi. */
    private void deletePhotos(HttpServletRequest req) {
        if(!(req.getAttribute("handoverSavedPhotos") instanceof List<?> saved)) return;
        List<String> keys=new ArrayList<>();
        for(Object k:saved) if(k instanceof String s) keys.add(s);
        storage().deleteQuietly(keys);
    }

    private UploadStorage storage() { return new UploadStorage(getServletContext().getInitParameter("acrs.uploadDir")); }

    private Set<String> scope(HttpSession session){Set<String> s=new LinkedHashSet<>();if(session.getAttribute("staffPickupLocations") instanceof Collection<?> items)for(Object i:items)if(i instanceof String x&&!x.isBlank())s.add(x);return s;}
}
