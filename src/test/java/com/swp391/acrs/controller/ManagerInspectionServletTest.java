package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleMaintenanceDAO;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

class ManagerInspectionServletTest {

    private ManagerInspectionServlet servlet;
    private MockInspectionDAO mockDao;

    static class MockInspectionDAO extends VehicleMaintenanceDAO {
        String lastFilter;
        String lastKeyword;
        int lastHistoryVehicleId = -1;

        @Override
        public Map<String, Object> inspectionSummary() {
            Map<String, Object> map = new HashMap<>();
            map.put("TotalVehicles", 10);
            map.put("ValidCount", 7);
            map.put("DueSoonCount", 2);
            map.put("OverdueCount", 1);
            map.put("TotalCost", BigDecimal.valueOf(1500000));
            map.put("CostThisMonth", BigDecimal.valueOf(350000));
            return map;
        }

        @Override
        public List<Map<String, Object>> inspectionDueSoon(int thresholdDays) {
            Map<String, Object> map = new HashMap<>();
            map.put("VehicleId", 1);
            map.put("LicensePlate", "30H-999.11");
            map.put("RemainingDays", 14);
            return List.of(map);
        }

        @Override
        public List<Map<String, Object>> listFleetInspections(String filter, String keyword) {
            this.lastFilter = filter;
            this.lastKeyword = keyword;
            Map<String, Object> map = new HashMap<>();
            map.put("VehicleId", 1);
            map.put("LicensePlate", "30H-999.11");
            map.put("RemainingDays", 14);
            return List.of(map);
        }

        @Override
        public List<Map<String, Object>> listInspectionRecords(String keyword) {
            Map<String, Object> map = new HashMap<>();
            map.put("MaintenanceId", 100);
            map.put("VehicleId", 1);
            map.put("LicensePlate", "30H-999.11");
            map.put("Cost", BigDecimal.valueOf(350000));
            return List.of(map);
        }

        @Override
        public Map<String, Object> getVehicleMaintenanceHistory(int vehicleId) {
            this.lastHistoryVehicleId = vehicleId;
            Map<String, Object> data = new HashMap<>();
            Map<String, Object> v = new HashMap<>();
            v.put("VehicleId", vehicleId);
            v.put("LicensePlate", "30H-999.11");
            v.put("ModelName", "Toyota Vios");
            data.put("vehicle", v);
            data.put("history", List.of());
            return data;
        }
    }

    @BeforeEach
    void setUp() {
        mockDao = new MockInspectionDAO();
        servlet = new ManagerInspectionServlet(mockDao);
    }

    @Test
    void doGet_forwardsToManagerInspectionsJsp_withSummaryAndLists() throws Exception {
        FakeHttp http = new FakeHttp();
        http.params.put("filter", "dueSoon");
        http.params.put("q", "30H");

        servlet.doGet(http.request(), http.response());

        assertEquals("/views/manager/manager-inspections.jsp", http.forwardedTo);
        assertEquals("inspections", http.attributes.get("managerPage"));
        assertEquals("dueSoon", http.attributes.get("filter"));
        assertEquals("30H", http.attributes.get("q"));
        assertEquals("dueSoon", mockDao.lastFilter);
        assertEquals("30H", mockDao.lastKeyword);

        assertNotNull(http.attributes.get("summary"));
        assertNotNull(http.attributes.get("inspectionDue"));
        assertNotNull(http.attributes.get("fleetInspections"));
        assertNotNull(http.attributes.get("inspectionRecords"));
    }

    @Test
    void doGet_invalidFilter_defaultsToAll() throws Exception {
        FakeHttp http = new FakeHttp();
        http.params.put("filter", "unknown_filter_hack");

        servlet.doGet(http.request(), http.response());

        assertEquals("/views/manager/manager-inspections.jsp", http.forwardedTo);
        assertEquals("all", http.attributes.get("filter"));
        assertEquals("all", mockDao.lastFilter);
    }

    @Test
    void doGet_historyAction_returnsVehicleHistoryJson() throws Exception {
        FakeHttp http = new FakeHttp();
        http.params.put("action", "history");
        http.params.put("vehicleId", "42");

        servlet.doGet(http.request(), http.response());

        assertEquals(42, mockDao.lastHistoryVehicleId);
        String json = http.responseBody();
        assertTrue(json.contains("\"success\":true"));
        assertTrue(json.contains("\"LicensePlate\":\"30H-999.11\""));
    }

    @Test
    void doPost_redirectsToManagerInspections_withoutAllowingOperations() throws Exception {
        FakeHttp http = new FakeHttp();

        servlet.doPost(http.request(), http.response());

        assertEquals("/aCRS/manager/inspections", http.redirect);
    }
}
