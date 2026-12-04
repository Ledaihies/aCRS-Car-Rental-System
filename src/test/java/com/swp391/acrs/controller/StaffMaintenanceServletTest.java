package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleMaintenanceDAO;
import com.swp391.acrs.util.CsrfTokens;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

class StaffMaintenanceServletTest {

    private StaffMaintenanceServlet servlet;
    private MockMaintenanceDAO mockDao;

    static class MockMaintenanceDAO extends VehicleMaintenanceDAO {
        int autoVehicleId = -1;
        int autoNextDue = -1;
        int completedId = -1;
        int completedActualOdo = -1;
        BigDecimal completedCost = null;
        int completedNextDue = -1;
        boolean completeReturned = true;
        int startedId = -1;
        int deletedId = -1;

        @Override
        public List<Map<String, Object>> dueSoon(int thresholdKm) {
            Map<String, Object> map = new HashMap<>();
            map.put("VehicleId", 1);
            map.put("LicensePlate", "30A-123.45");
            map.put("CurrentOdo", 10050);
            map.put("NextDueOdo", 10000);
            map.put("RemainingKm", -50);
            return List.of(map);
        }

        @Override
        public Map<String, Number> summary() {
            Map<String, Number> m = new HashMap<>();
            m.put("Scheduled", 2);
            m.put("InProgress", 1);
            m.put("Overdue", 0);
            m.put("CostThisMonth", BigDecimal.valueOf(500000));
            m.put("Completed", 5);
            m.put("CostTotal", BigDecimal.valueOf(2500000));
            return m;
        }

        @Override
        public List<Map<String, Object>> list(String status, String keyword) {
            return Collections.emptyList();
        }

        @Override
        public List<Map<String, Object>> listVehicles() {
            return Collections.emptyList();
        }

        @Override
        public List<Map<String, Object>> inspectionDueSoon(int thresholdDays) {
            return Collections.emptyList();
        }

        int updatedInspectionVehicleId = -1;
        LocalDate updatedInspectionDate = null;
        BigDecimal updatedInspectionCost = null;

        @Override
        public boolean updateInspectionDate(int vehicleId, LocalDate newInspectionDate, BigDecimal cost, String note, Integer staffId, String invoiceImageUrl) {
            this.updatedInspectionVehicleId = vehicleId;
            this.updatedInspectionDate = newInspectionDate;
            this.updatedInspectionCost = cost;
            return true;
        }

        @Override
        public boolean updateInspectionDate(int vehicleId, LocalDate newInspectionDate, BigDecimal cost, String note, Integer staffId) {
            this.updatedInspectionVehicleId = vehicleId;
            this.updatedInspectionDate = newInspectionDate;
            this.updatedInspectionCost = cost;
            return true;
        }

        @Override
        public int startAutoMaintenance(int vehicleId, int targetNextDue) {
            this.autoVehicleId = vehicleId;
            this.autoNextDue = targetNextDue;
            return 0;
        }

        @Override
        public int start(int maintenanceId) {
            this.startedId = maintenanceId;
            return 0;
        }

        @Override
        public boolean complete(int maintenanceId, int actualOdo, BigDecimal cost, LocalDate serviceDate, int nextDueOdo) {
            return complete(maintenanceId, actualOdo, cost, BigDecimal.ZERO, serviceDate, nextDueOdo, null, null, null);
        }

        @Override
        public boolean complete(int maintenanceId, int actualOdo, BigDecimal cost, BigDecimal extraCost, LocalDate serviceDate, int nextDueOdo, Integer staffId) {
            return complete(maintenanceId, actualOdo, cost, extraCost, serviceDate, nextDueOdo, staffId, null, null);
        }

        @Override
        public boolean complete(int maintenanceId, int actualOdo, BigDecimal cost, BigDecimal extraCost, LocalDate serviceDate, int nextDueOdo, Integer staffId, String invoiceImageUrl, String notes) {
            this.completedId = maintenanceId;
            this.completedActualOdo = actualOdo;
            this.completedCost = cost;
            this.completedNextDue = nextDueOdo;
            return completeReturned;
        }

        @Override
        public boolean deleteScheduled(int maintenanceId) {
            this.deletedId = maintenanceId;
            return true;
        }
    }

    @BeforeEach
    void setUp() {
        mockDao = new MockMaintenanceDAO();
        servlet = new StaffMaintenanceServlet(mockDao);
    }

    @Test
    void doGet_redirectsIfNoUser() throws Exception {
        FakeHttp http = new FakeHttp();
        servlet.doGet(http.request(), http.response());
        assertEquals("/aCRS/login", http.redirect);
    }

    @Test
    void doGet_forwardsToStaffMaintenanceViewWhenLoggedIn() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        servlet.doGet(http.request(), http.response());
        assertEquals("/WEB-INF/views/staff/staff-maintenance.jsp", http.forwardedTo);
        assertEquals("maintenance", http.attributes.get("staffPage"));
        assertNotNull(http.attributes.get("dueSoon"));
        assertNotNull(http.attributes.get("summary"));
    }

    @Test
    void doPost_startAuto_triggersAutoMaintenance() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        String token = CsrfTokens.token(http.request().getSession());
        http.params.put(CsrfTokens.PARAM, token);
        http.params.put("action", "startAuto");
        http.params.put("vehicleId", "42");
        http.params.put("nextDueOdo", "20000");

        servlet.doPost(http.request(), http.response());

        assertEquals(42, mockDao.autoVehicleId);
        assertEquals(20000, mockDao.autoNextDue);
        assertTrue(http.redirect.contains("/staff/maintenance"));
    }

    @Test
    void doPost_complete_performsStaffTechnicalAcceptance() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        String token = CsrfTokens.token(http.request().getSession());
        http.params.put(CsrfTokens.PARAM, token);
        http.params.put("action", "complete");
        http.params.put("maintenanceId", "99");
        http.params.put("actualOdo", "20500");
        http.params.put("nextDueOdo", "30500");
        http.params.put("cost", "1250000");
        http.params.put("serviceDate", "2026-11-05");

        servlet.doPost(http.request(), http.response());

        assertEquals(99, mockDao.completedId);
        assertEquals(20500, mockDao.completedActualOdo);
        assertEquals(new BigDecimal("1250000"), mockDao.completedCost);
        assertEquals(30500, mockDao.completedNextDue);
        assertTrue(http.redirect.contains("/staff/maintenance"));
        String flashNotice = (String) http.session.get("staffMaintenanceFlash_notice");
        assertNotNull(flashNotice);
        assertTrue(flashNotice.contains("Nhân viên bãi đã nghiệm thu kỹ thuật thành công"));
    }

    @Test
    void doPost_delete_cancelsScheduledMaintenance() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        String token = CsrfTokens.token(http.request().getSession());
        http.params.put(CsrfTokens.PARAM, token);
        http.params.put("action", "delete");
        http.params.put("maintenanceId", "15");

        servlet.doPost(http.request(), http.response());

        assertEquals(15, mockDao.deletedId);
    }

    @Test
    void doPost_updateInspection_updatesVehicleInspectionDate() throws Exception {
        FakeHttp http = new FakeHttp().loginStaff();
        String token = CsrfTokens.token(http.request().getSession());
        http.params.put(CsrfTokens.PARAM, token);
        http.params.put("action", "updateInspection");
        http.params.put("vehicleId", "44");
        http.params.put("newInspectionDate", LocalDate.now().plusMonths(12).toString());
        http.params.put("cost", "340000");
        http.params.put("note", "Trung tâm đăng kiểm 29-03V");

        servlet.doPost(http.request(), http.response());

        assertEquals(44, mockDao.updatedInspectionVehicleId);
        assertEquals(LocalDate.now().plusMonths(12), mockDao.updatedInspectionDate);
        assertEquals(new BigDecimal("340000"), mockDao.updatedInspectionCost);
        assertTrue(http.redirect.contains("/staff/maintenance"));
        String flashNotice = (String) http.session.get("staffMaintenanceFlash_notice");
        assertNotNull(flashNotice);
        assertTrue(flashNotice.contains("Đã cập nhật hạn đăng kiểm mới"));
    }
}
