package com.swp391.acrs.controller;

import com.swp391.acrs.dao.InspectionReportDAO;
import com.swp391.acrs.dao.PreHandoverInspectionDAO;
import com.swp391.acrs.model.HandoverPhotos;
import com.swp391.acrs.model.HandoverSubmission;
import com.swp391.acrs.model.Vehicle;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import java.nio.file.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC28-31 màn gộp kiểm tra + giao xe: phân quyền, CSRF, xác minh giấy tờ, ảnh hồ sơ và chuyển hướng. */
class VehicleHandoverServletTest {
    static final byte[] JPG={(byte)0xFF,(byte)0xD8,(byte)0xFF,(byte)0xE0,0};
    static final List<String> PHOTO_FIELDS=List.of(
            "photoCccd","photoGplx","photoDeposit","photoContract",
            "photoFront","photoRear","photoLeft","photoRight","photoInterior","photoUndercarriage","photoEngine"
    );

    static class StubInspections extends PreHandoverInspectionDAO {
        Map<String,Object> booking=readyBooking(); RuntimeException failure; Set<String> scope;
        @Override public Map<String,Object> load(int id,int staff,Set<String> s,boolean all) {
            scope=s;
            if(failure!=null) throw failure;
            return new LinkedHashMap<>(booking);
        }
    }
    static class StubHandovers extends InspectionReportDAO {
        HandoverSubmission submission; HandoverPhotos photos; Exception failure;
        @Override public int completeHandover(HandoverSubmission s,HandoverPhotos p,Set<String> l,boolean all) throws Exception {
            if(failure!=null) throw failure;
            submission=s; photos=p; return 7;
        }
        @Override public List<Vehicle> getAvailableVehiclesByModel(int modelId, int bookedVehicleId, java.util.Date pickupDate, java.util.Date returnDate) {
            Vehicle v=new Vehicle(); v.setVehicleId(bookedVehicleId); v.setModelId(modelId); v.setLicensePlate("51A-12345");
            return List.of(v);
        }
    }
    /** Không chạm DB: ghi lại giao dịch cọc được tạo để kiểm tra. */
    static class StubPayments extends com.swp391.acrs.dao.PaymentTransactionDAO {
        boolean depositPaid; List<com.swp391.acrs.model.PaymentTransaction> created=new ArrayList<>();
        @Override public boolean hasSuccessfulDeposit(int bookingId) { return depositPaid; }
        @Override public boolean createTransaction(com.swp391.acrs.model.PaymentTransaction pt) { created.add(pt); depositPaid=true; return true; }
    }
    static class StubSettlements extends com.swp391.acrs.dao.DepositSettlementDAO {
        @Override public com.swp391.acrs.model.DepositSettlement getByBookingId(int bookingId) { return null; }
        @Override public boolean saveOrUpdateSettlement(com.swp391.acrs.model.DepositSettlement s) { return true; }
    }
    static Map<String,Object> readyBooking() {
        Map<String,Object> b=new LinkedHashMap<>();
        b.put("BookingId",1); b.put("BookingCode","BK 001"); b.put("BookingStatus","Confirmed");
        b.put("VehicleId",2); b.put("ModelId",5); b.put("paid",true); b.put("ready",true);
        b.put("DepositAmount",5_000_000); b.put("DepositPaid",5_000_000); // đã đóng đủ cọc
        return b;
    }

    @TempDir Path uploads;
    StubInspections inspections=new StubInspections();
    StubHandovers handovers=new StubHandovers();
    StubPayments payments=new StubPayments();

    VehicleHandoverServlet servlet() throws Exception {
        VehicleHandoverServlet s=FakeHttp.init(new VehicleHandoverServlet(),Map.of("acrs.uploadDir",uploads.toString()));
        FakeHttp.inject(s,"inspections",inspections);
        FakeHttp.inject(s,"handovers",handovers);
        FakeHttp.inject(s,"paymentTransactionDAO",payments);
        FakeHttp.inject(s,"depositSettlementDAO",new StubSettlements());
        return s;
    }
    FakeHttp get(FakeHttp http) throws Exception { servlet().doGet(http.request(),http.response()); return http; }
    FakeHttp post(FakeHttp http) throws Exception { servlet().doPost(http.request(),http.response()); return http; }

    /** Form hợp lệ đầy đủ: đã đăng nhập, đúng CSRF, đã xác minh giấy tờ, tick checklist, đủ ảnh (gồm ảnh hợp đồng đã ký). */
    static FakeHttp validForm() {
        FakeHttp http=new FakeHttp().loginStaff("A");
        http.session.put("handoverCsrf","token");
        http.params.putAll(Map.of("bookingId","1","csrf","token","odo","150","fuel","80"));
        for(String box:List.of("identityConfirmed","verifyCccd","verifyGplx","verifyEngineChassis","photoTaken","customerAgreedTerms","exteriorOk","interiorOk","lightsOk","tiresOk","keysAndDocs"))
            http.params.put(box,"on");
        for(String field:PHOTO_FIELDS) http.parts.put(field,JPG);
        return http;
    }
    long savedFiles() throws Exception {
        if(!Files.exists(uploads)) return 0;
        try(var files=Files.walk(uploads)) { return files.filter(Files::isRegularFile).count(); }
    }

    // ---- Phân quyền & tham số ----
    @Test void guestGetShowsNoticeAndCreatesCsrfToken() throws Exception {
        FakeHttp http=get(new FakeHttp());
        assertEquals(200,http.status);
        assertNotNull(http.attributes.get("notice"));
        assertNotNull(http.session.get("handoverCsrf"));
        assertEquals("/WEB-INF/views/staff/vehicle-handover.jsp",http.forwardedTo);
    }
    @Test void guestPostIsUnauthorizedAndCustomerPostIsForbidden() throws Exception {
        assertEquals(401,post(new FakeHttp()).status);
        FakeHttp customer=new FakeHttp(); customer.session.put("user",FakeHttp.user(9,2));
        assertEquals(403,post(customer).status);
        assertNull(handovers.submission);
    }
    @Test void missingBookingIdAsksToChooseBooking() throws Exception {
        FakeHttp http=get(new FakeHttp().loginStaff("A"));
        assertNotNull(http.attributes.get("notice")); assertNull(http.attributes.get("booking"));
    }
    @Test void invalidBookingIdReturns400() throws Exception {
        for(String id:List.of("abc","0","-3")) {
            FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId",id);
            assertEquals(400,get(http).status,id);
        }
    }
    @Test void bookingOutsideScopeIsForbidden() throws Exception {
        inspections.failure=new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        get(http);
        assertEquals(403,http.status); assertEquals(Set.of("A"),inspections.scope);
    }

    // ---- Trạng thái màn hình khi GET ----
    @Test void readyBookingCanBeHandedOverWithoutVehicleDropdown() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        get(http);
        assertEquals(true,http.attributes.get("canHandover"));
        assertEquals(List.of(),http.attributes.get("blockers"));
        assertNull(http.attributes.get("availableVehicles")); // chọn xe khác nằm ở màn Đổi xe
    }
    @Test void unpaidBookingShowsBlockerInsteadOfVehicles() throws Exception {
        inspections.booking.put("paid",false);
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        get(http);
        assertEquals(false,http.attributes.get("canHandover"));
        assertEquals(1,((List<?>)http.attributes.get("blockers")).size());
        assertNull(http.attributes.get("availableVehicles"));
    }
    @Test void bookingAlreadyInProgressIsShownAsHandedOver() throws Exception {
        inspections.booking.put("BookingStatus","InProgress");
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        get(http);
        assertEquals(true,http.attributes.get("handedOver")); assertNull(http.attributes.get("canHandover"));
    }

    // ---- POST giao xe ----
    @Test void successfulHandoverSavesPhotosAndRedirectsToSearch() throws Exception {
        FakeHttp http=post(validForm());
        assertEquals("/aCRS/staff/bookings?q=BK+001",http.redirect);
        assertEquals("BK 001",http.session.get("handoverSuccess"));
        assertNull(http.forwardedTo);
        HandoverSubmission s=handovers.submission;
        assertEquals(1,s.bookingId()); assertEquals(3,s.staffId()); assertEquals(2,s.vehicleId());
        assertEquals(150,s.odo()); assertEquals(80,s.fuel()); assertTrue(s.keysHanded()&&s.docsHanded());
        assertEquals(11,savedFiles()); // 11 ảnh, không còn file chữ ký canvas
        assertEquals(Set.copyOf(HandoverPhotos.VEHICLE_ANGLES),handovers.photos.vehicleImages().keySet());
        assertTrue(handovers.photos.citizenIdImage().startsWith("handover/1/"));
        assertTrue(handovers.photos.contractImage().startsWith("handover/1/"));
        // Chữ ký xác nhận của khách chính là ảnh hợp đồng đã ký
        assertEquals(handovers.photos.contractImage(),handovers.photos.signatureImage());
    }
    @Test void canvasSignatureFromOldClientIsIgnored() throws Exception {
        FakeHttp http=validForm();
        http.params.put("signatureData","data:image/png;base64,không-hợp-lệ");
        post(http);
        assertEquals("/aCRS/staff/bookings?q=BK+001",http.redirect);
        assertEquals(11,savedFiles());
        assertEquals(handovers.photos.contractImage(),handovers.photos.signatureImage());
    }
    @Test void signedContractPhotoIsRequired() throws Exception {
        FakeHttp http=validForm(); http.parts.remove("photoContract");
        post(http);
        assertEquals(400,http.status); assertNull(handovers.submission); assertEquals(0,savedFiles());
    }
    @Test void handoverAlwaysUsesVehicleAssignedToBooking() throws Exception {
        // Đổi xe chỉ làm ở màn Đổi xe; vehicleId gửi kèm form giao xe (form cũ / sửa tay) bị bỏ qua.
        FakeHttp http=validForm(); http.params.put("vehicleId"," 4 ");
        post(http);
        assertEquals(2,handovers.submission.vehicleId());
        FakeHttp junk=validForm(); junk.params.put("vehicleId","x");
        post(junk);
        assertEquals("/aCRS/staff/bookings?q=BK+001",junk.redirect);
        assertEquals(2,handovers.submission.vehicleId());
    }
    @Test void wrongCsrfIsForbidden() throws Exception {
        FakeHttp http=validForm(); http.params.put("csrf","stolen");
        post(http);
        assertEquals(403,http.status); assertNull(http.redirect); assertNull(handovers.submission);
        assertEquals(0,savedFiles());
    }
    @Test void identityAndDocumentChecksAreRequired() throws Exception {
        for(String box:List.of("identityConfirmed","verifyCccd","verifyGplx","photoTaken")) {
            FakeHttp http=validForm(); http.params.remove(box);
            post(http);
            assertEquals(400,http.status,box); assertNotNull(http.attributes.get("error"),box);
        }
        assertNull(handovers.submission); assertEquals(0,savedFiles());
    }
    @Test void failedChecklistIsRejectedBeforeSavingPhotos() throws Exception {
        FakeHttp http=validForm(); http.params.remove("tiresOk");
        post(http);
        assertEquals(400,http.status); assertNull(handovers.submission); assertEquals(0,savedFiles());
    }
    @Test void keysAndDocsMustBeConfirmed() throws Exception {
        FakeHttp http=validForm(); http.params.remove("keysAndDocs");
        assertEquals(400,post(http).status);
        assertNull(handovers.submission);
    }
    @Test void nonNumericOdoIsRejected() throws Exception {
        FakeHttp http=validForm(); http.params.put("odo","15k");
        post(http);
        assertEquals(400,http.status);
        assertTrue(((String)http.attributes.get("error")).contains("ODO"));
    }
    @Test void missingPhotoRejectsAndCleansUpSavedPhotos() throws Exception {
        FakeHttp http=validForm(); http.parts.remove("photoInterior");
        post(http);
        assertEquals(400,http.status); assertNull(handovers.submission);
        assertEquals(0,savedFiles()); // ảnh CCCD/GPLX/4 góc đã ghi phải bị xóa
    }
    @Test void nonImageUploadIsRejected() throws Exception {
        FakeHttp http=validForm(); http.parts.put("photoGplx","<svg/>".getBytes());
        post(http);
        assertEquals(400,http.status);
        assertTrue(((String)http.attributes.get("error")).startsWith("Ảnh Bằng lái xe"));
        assertEquals(0,savedFiles());
    }
    @Test void oversizedUploadGivesClearError() throws Exception {
        FakeHttp http=validForm(); http.oversizedUpload=true;
        post(http);
        assertEquals(400,http.status);
        assertTrue(((String)http.attributes.get("error")).contains("5MB"));
    }
    @Test void businessRuleFailureFromDaoDeletesPhotos() throws Exception {
        handovers.failure=new IllegalArgumentException("Xe đang phục vụ hoặc trùng lịch booking khác.");
        FakeHttp http=post(validForm());
        assertEquals(400,http.status);
        assertEquals("Xe đang phục vụ hoặc trùng lịch booking khác.",http.attributes.get("error"));
        assertEquals(0,savedFiles());
        assertFalse(http.session.containsKey("handoverSuccess"));
    }
    // ---- Bước 1: thu cọc ----
    static FakeHttp unpaidBooking(VehicleHandoverServletTest t) {
        t.inspections.booking.put("DepositPaid",0);
        FakeHttp http=new FakeHttp().loginStaff("A");
        http.session.put("handoverCsrf","token");
        http.params.put("bookingId","1");
        return http;
    }
    @Test void verifyDepositParamNoLongerBypassesDeposit() throws Exception {
        FakeHttp http=validForm(); inspections.booking.put("DepositPaid",0);
        post(http);
        assertEquals(400,http.status); assertNull(handovers.submission); assertEquals(0,savedFiles());
        http=validForm(); http.params.put("verifyDeposit","on");
        post(http);
        assertEquals(400,http.status); assertNull(handovers.submission);
    }
    @Test void getCannotRecordDeposit() throws Exception {
        FakeHttp http=unpaidBooking(this); http.params.put("action","confirm_deposit_ajax");
        get(http);
        assertTrue(payments.created.isEmpty()); // GET không được ghi giao dịch cọc
        assertEquals(false,http.attributes.get("depositPaid"));
    }
    @Test void ajaxDepositPostWithoutCsrfIsForbidden() throws Exception {
        FakeHttp http=unpaidBooking(this); http.params.put("action","confirm_deposit_ajax"); http.params.put("csrf","stolen");
        post(http);
        assertEquals(403,http.status); assertTrue(payments.created.isEmpty());
    }
    @Test void ajaxDepositPostWithCsrfRecordsDepositOnce() throws Exception {
        FakeHttp http=unpaidBooking(this); http.params.put("action","confirm_deposit_ajax"); http.params.put("csrf","token");
        post(http);
        assertEquals(1,payments.created.size());
        assertEquals("Deposit_Pay",payments.created.get(0).getTransactionType());
        post(http); // gửi lại: đã có cọc thì không ghi thêm
        assertEquals(1,payments.created.size());
    }
    @Test void invalidDepositReceiptIsReportedNotIgnored() throws Exception {
        FakeHttp http=validForm(); http.parts.put("photoDeposit","<svg/>".getBytes());
        post(http);
        assertEquals(400,http.status); assertNull(handovers.submission); assertEquals(0,savedFiles());
        assertTrue(((String)http.attributes.get("error")).startsWith("Ảnh biên lai thu cọc"));
    }
    @Test void missingDepositReceiptFallsBackToCashless() throws Exception {
        FakeHttp http=validForm(); http.parts.remove("photoDeposit");
        post(http);
        assertEquals("CASHLESS_VIETQR",handovers.photos.depositReceiptImage());
    }
    @Test void databaseFailureReturns503AndDeletesPhotos() throws Exception {
        handovers.failure=new java.sql.SQLException("Simulated failure");
        FakeHttp http=post(validForm());
        assertEquals(503,http.status); assertNull(http.redirect);
        assertEquals(0,savedFiles());
    }
}
