package com.swp391.acrs.controller;

import com.swp391.acrs.dao.*;
import com.swp391.acrs.model.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit Test kiểm thử nhanh quy trình Nghiệm thu trả xe (UC33, UC34, UC35)
 * Kiểm thử Controller, Business Rules (BR-43, BR-44, BR-INSPECTION-01, BR-46, BR-53, BR-05)
 */
class ReturnInspectionServletTest {

    private ReturnInspectionServlet servlet;
    private StubBookingDAO stubBookingDAO;
    private StubInspectionDAO stubInspectionDAO;
    private StubVehicleDAO stubVehicleDAO;
    private StubExtraChargeDAO stubExtraChargeDAO;
    private StubDepositSettlementDAO stubSettlementDAO;
    private StubCustomerProfileDAO stubCustomerProfileDAO;
    private StubIncidentDamageDAO stubIncidentDamageDAO;
    private StubIncidentImageDAO stubIncidentImageDAO;
    private StubRentalExtensionDAO stubRentalExtensionDAO;
    private StubPaymentTransactionDAO stubPaymentTransactionDAO;
    private StubInspectionImageDAO stubInspectionImageDAO;

    static class StubIncidentDamageDAO extends IncidentDamageDAO {
        IncidentDamageCase createdCase;

        @Override
        public List<IncidentDamageCase> getCasesByBookingId(int bookingId) {
            return Collections.emptyList();
        }
        @Override
        public boolean hasApprovedDamage(int bookingId) {
            return false;
        }
        @Override
        public int createDamageCase(IncidentDamageCase damageCase) {
            this.createdCase = damageCase;
            return 88;
        }
    }

    static class StubIncidentImageDAO extends IncidentImageDAO {
        @Override
        public List<IncidentImage> getImagesByCaseId(int caseId) {
            return Collections.emptyList();
        }
        @Override
        public boolean saveImage(int caseId, String imageUrl, String caption) {
            return true;
        }
    }

    static class StubRentalExtensionDAO extends RentalExtensionDAO {
        @Override
        public BigDecimal getApprovedExtensionFeeByBookingId(int bookingId) {
            return BigDecimal.ZERO;
        }
        @Override
        public List<RentalExtension> getApprovedExtensionsByBookingId(int bookingId) {
            return Collections.emptyList();
        }
    }

    static class StubPaymentTransactionDAO extends PaymentTransactionDAO {
        @Override
        public BigDecimal getExtraCompensationPaid(int bookingId) {
            return BigDecimal.ZERO;
        }
        @Override
        public boolean createTransaction(PaymentTransaction pt) {
            return true;
        }
    }

    static class StubInspectionImageDAO extends InspectionImageDAO {
        @Override
        public List<InspectionImage> getImagesByInspectionId(int inspectionId) {
            return Collections.emptyList();
        }
        @Override
        public boolean saveImage(int inspectionId, String photoAngle, String imageUrl, String caption) {
            return true;
        }
    }

    static class StubBookingDAO extends BookingDAO {
        Booking booking;
        List<BookingSearchResult> searchResults = new ArrayList<>();

        @Override
        public Booking getBookingById(int id) {
            return booking;
        }

        @Override
        public Booking getBookingByCode(String code) {
            return (booking != null && booking.getBookingCode().equals(code)) ? booking : null;
        }

        @Override
        public List<BookingSearchResult> searchActiveBookingsForReturn(String keyword) {
            if (keyword == null || keyword.isEmpty()) {
                return searchResults;
            }
            List<BookingSearchResult> res = new ArrayList<>();
            for (BookingSearchResult r : searchResults) {
                if (r.getBookingCode().contains(keyword) || r.getLicensePlate().contains(keyword)) {
                    res.add(r);
                }
            }
            return res;
        }

        @Override
        public List<Booking> getEligibleReturnBookings() {
            return Collections.emptyList();
        }

        @Override
        public List<Booking> getRecentReturnedBookings(int limit) {
            return Collections.emptyList();
        }

        @Override
        public boolean updateActualReturnTime(int bookingId) {
            return true;
        }
    }

    static class StubInspectionDAO extends InspectionDAO {
        InspectionReport preHandover;
        InspectionReport returnInspection;
        boolean hasReturn = false;

        @Override
        public InspectionReport getPreHandoverInspectionByBookingId(int bookingId) {
            return preHandover;
        }

        @Override
        public boolean hasReturnInspectionByBookingId(int bookingId) {
            return hasReturn;
        }

        @Override
        public InspectionReport getReturnInspectionByBookingId(int bookingId) {
            return returnInspection;
        }

        @Override
        public int createReturnInspection(InspectionReport report) {
            this.returnInspection = report;
            this.hasReturn = true;
            return 99;
        }
    }

    static class StubVehicleDAO extends VehicleDAO {
        Vehicle vehicle;
        int updatedOdo;
        int updatedFuel;
        String updatedStatus;

        @Override
        public Vehicle getVehicleEntityById(int id) {
            return vehicle;
        }

        @Override
        public boolean updateOdoAndFuel(int vehicleId, int odo, int fuelPercent) {
            this.updatedOdo = odo;
            this.updatedFuel = fuelPercent;
            return true;
        }

        @Override
        public boolean updateVehicleStatus(int vehicleId, String status) {
            this.updatedStatus = status;
            return true;
        }
    }

    static class StubExtraChargeDAO extends ExtraChargeDAO {
        List<ExtraCharge> savedCharges = new ArrayList<>();

        @Override
        public boolean deleteExtraChargesByBookingId(int bookingId) {
            savedCharges.clear();
            return true;
        }

        @Override
        public boolean saveExtraCharges(List<ExtraCharge> charges) {
            if (charges != null) {
                savedCharges.addAll(charges);
            }
            return true;
        }

        @Override
        public List<ExtraCharge> getExtraChargesByBookingId(int bookingId) {
            return savedCharges;
        }
    }

    static class StubDepositSettlementDAO extends DepositSettlementDAO {
        DepositSettlement savedSettlement;

        @Override
        public DepositSettlement getByBookingId(int bookingId) {
            return savedSettlement;
        }

        @Override
        public boolean saveOrUpdateSettlement(DepositSettlement settlement) {
            this.savedSettlement = settlement;
            return true;
        }
    }

    static class StubCustomerProfileDAO extends CustomerProfileDAO {
        @Override
        public User getUserByCustomerId(int customerId) {
            User u = new User();
            u.setUserId(10);
            u.setFullName("Nguyễn Văn Khách");
            u.setPhoneNumber("0912345678");
            return u;
        }
    }

    @BeforeEach
    void setUp() throws Exception {
        servlet = new ReturnInspectionServlet();

        stubBookingDAO = new StubBookingDAO();
        stubInspectionDAO = new StubInspectionDAO();
        stubVehicleDAO = new StubVehicleDAO();
        stubExtraChargeDAO = new StubExtraChargeDAO();
        stubSettlementDAO = new StubDepositSettlementDAO();
        stubCustomerProfileDAO = new StubCustomerProfileDAO();
        stubIncidentDamageDAO = new StubIncidentDamageDAO();
        stubIncidentImageDAO = new StubIncidentImageDAO();
        stubRentalExtensionDAO = new StubRentalExtensionDAO();
        stubPaymentTransactionDAO = new StubPaymentTransactionDAO();
        stubInspectionImageDAO = new StubInspectionImageDAO();

        FakeHttp.inject(servlet, "bookingDAO", stubBookingDAO);
        FakeHttp.inject(servlet, "inspectionDAO", stubInspectionDAO);
        FakeHttp.inject(servlet, "vehicleDAO", stubVehicleDAO);
        FakeHttp.inject(servlet, "extraChargeDAO", stubExtraChargeDAO);
        FakeHttp.inject(servlet, "depositSettlementDAO", stubSettlementDAO);
        FakeHttp.inject(servlet, "customerProfileDAO", stubCustomerProfileDAO);
        FakeHttp.inject(servlet, "incidentDamageDAO", stubIncidentDamageDAO);
        FakeHttp.inject(servlet, "incidentImageDAO", stubIncidentImageDAO);
        FakeHttp.inject(servlet, "rentalExtensionDAO", stubRentalExtensionDAO);
        FakeHttp.inject(servlet, "paymentTransactionDAO", stubPaymentTransactionDAO);
        FakeHttp.inject(servlet, "inspectionImageDAO", stubInspectionImageDAO);

        // Chuẩn bị booking mẫu
        Booking b = new Booking();
        b.setBookingId(101);
        b.setBookingCode("BK-TEST-001");
        b.setBookingStatus("InProgress");
        b.setVehicleId(202);
        b.setCustomerId(10);
        b.setRentalAmount(new BigDecimal("1000000"));
        b.setDepositAmount(new BigDecimal("5000000"));
        // Hẹn trả 2 tiếng trước để test cảnh báo quá hạn
        long twoHoursAgo = System.currentTimeMillis() - (2L * 60 * 60 * 1000);
        b.setReturnDateTime(new Date(twoHoursAgo));
        stubBookingDAO.booking = b;

        // Chuẩn bị biên bản nhận PreHandover
        InspectionReport pre = new InspectionReport();
        pre.setInspectionId(50);
        pre.setBookingId(101);
        pre.setOdoReading(10000);
        pre.setFuelPercent(100);
        pre.setInspectionType("PreHandover");
        stubInspectionDAO.preHandover = pre;

        // Chuẩn bị xe
        Vehicle v = new Vehicle();
        v.setVehicleId(202);
        v.setLicensePlate("30A-999.88");
        v.setModelName("VinFast VF8");
        v.setCurrentOdo(10000);
        v.setCurrentFuelPercent(100);
        v.setVehicleStatus("Rented");
        stubVehicleDAO.vehicle = v;
    }

    @Test
    void testGuestRedirectsToLogin() throws Exception {
        FakeHttp http = new FakeHttp(); // Chưa login
        servlet.doGet(http.request(), http.response());
        assertTrue(http.redirect != null && http.redirect.contains("/login"), "Chưa đăng nhập phải redirect về /login");
    }

    @Test
    void testStaffSearchAndDetectOverdue() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        http.params.put("bookingCode", "BK-TEST-001");

        servlet.doGet(http.request(), http.response());

        assertEquals("/views/staff-return.jsp", http.forwardedTo);
        assertEquals(true, http.attributes.get("isOverdue"), "Hợp đồng trễ hạn phải được phát hiện isOverdue = true (BR-46/BR-43)");
        assertNotNull(http.attributes.get("overdueDuration"), "Phải có chuỗi thời gian quá hạn hiển thị cho Staff");
        assertNotNull(http.attributes.get("backendLateFee"), "Phải có tiền phạt trễ hạn tính toán từ Backend (BR-46)");
        assertTrue(((BigDecimal) http.attributes.get("backendLateFee")).compareTo(BigDecimal.ZERO) > 0, "Quá hạn 2 tiếng phải tính phí trễ > 0");
        assertEquals("BK-TEST-001", ((Booking) http.attributes.get("booking")).getBookingCode());
    }

    @Test
    void testReturnValidation_OdoSmallerThanPreHandover_AutoTriggersDamageAndMaintenance() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        http.params.put("bookingId", "101");
        http.params.put("vehicleId", "202");
        http.params.put("odoReading", "9500"); // ODO lúc trả (9500) < ODO lúc nhận (10000) -> Tự động kích hoạt tổn thất can thiệp táp-lô
        http.params.put("fuelPercent", "90");
        http.params.put("customerSignature", "Nguyễn Văn Khách");

        servlet.doPost(http.request(), http.response());

        // Kiểm tra không bị lỗi chặn form mà tự động chuyển sang luồng bảo dưỡng và tạo hồ sơ tổn thất
        assertEquals("Maintenance", stubVehicleDAO.updatedStatus, "Xe có ODO trả nhỏ hơn lúc nhận phải tự động chuyển sang Maintenance");
        assertNotNull(stubIncidentDamageDAO.createdCase, "Phải tự động tạo hồ sơ sự cố khi ODO trả < ODO bàn giao");
        assertTrue(stubIncidentDamageDAO.createdCase.getDescription().contains("Số Km ODO khi trả (9500 Km) thấp hơn ODO lúc bàn giao (10000 Km)"), 
                "Mô tả tổn thất phải chứa ghi chú ODO trả thấp hơn lúc bàn giao");
        assertEquals("Số Km ODO khi trả (9500 Km) thấp hơn ODO lúc bàn giao (10000 Km)", stubInspectionDAO.returnInspection.getInteriorCondition(), 
                "InteriorCondition phải được ghi nhận đúng nội dung ghi chú ODO");
    }

    @Test
    void testReturnSuccess_NormalWithoutDamage_ShouldSaveExtraChargesAndSetAvailable() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        http.params.put("bookingId", "101");
        http.params.put("vehicleId", "202");
        http.params.put("odoReading", "10250"); // Đã đi 250 km
        http.params.put("fuelPercent", "80");   // Thiếu 20% xăng
        http.params.put("customerSignature", "Nguyễn Văn Khách");
        http.params.put("hasDamage", "false");

        // Nhập chi tiết phụ phí UC35
        http.params.put("lateFee", "200000");         // Phí trễ hạn
        http.params.put("fuelShortageFee", "300000"); // Phí bù 20% xăng x 15k
        http.params.put("tollFee", "50000");          // Phí VETC
        http.params.put("cleaningFee", "150000");     // Phí vệ sinh bùn đất
        http.params.put("smokingFee", "0");

        servlet.doPost(http.request(), http.response());

        // 1. Kiểm tra lưu ExtraCharges
        assertFalse(stubExtraChargeDAO.savedCharges.isEmpty(), "Phải lưu danh mục các khoản phụ phí vào ExtraCharges");
        assertEquals(4, stubExtraChargeDAO.savedCharges.size(), "Có 4 khoản phụ phí > 0 phải được lưu");

        // 2. Kiểm tra tổng phụ phí = 200k + 300k + 50k + 150k = 700.000 VNĐ
        DepositSettlement settlement = stubSettlementDAO.savedSettlement;
        assertNotNull(settlement);
        assertEquals(new BigDecimal("700000"), settlement.getDeductedCharges(), "Tổng khấu trừ phụ phí phải bằng 700.000 VNĐ");

        // 3. Kiểm tra hoàn cọc = 5.000.000 - 700.000 = 4.300.000 VNĐ
        assertEquals(new BigDecimal("4300000"), settlement.getRefundAmount(), "Số tiền hoàn cọc phải chính xác");

        // 4. Kiểm tra trạng thái cọc ban đầu sau khi Staff nghiệm thu là StaffSettled
        assertEquals("StaffSettled", settlement.getSettlementStatus(), "Trạng thái quyết toán ban đầu phải là StaffSettled");
        assertNotNull(settlement.getHoldUntilDate(), "Phải có ngày giữ cọc HoldUntilDate 30 ngày");

        // 5. Kiểm tra xe chuyển sang trạng thái Làm sạch (Cleaning) theo BR-05
        assertEquals("Available", stubVehicleDAO.updatedStatus, "Xe trả không hư hại phải chuyển sang trạng thái Sẵn sàng (Available)");

        // 6. Kiểm tra ODO và Xăng xe được cập nhật
        assertEquals(10250, stubVehicleDAO.updatedOdo);
        assertEquals(80, stubVehicleDAO.updatedFuel);
    }
}
