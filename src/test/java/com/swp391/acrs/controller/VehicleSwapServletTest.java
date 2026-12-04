package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleSwapDAO;
import com.swp391.acrs.model.VehicleSwapReason;
import org.junit.jupiter.api.Test;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC30 - Đổi xe tại bãi: chỉ Staff, có CSRF, lý do bắt buộc, thành công thì quay về màn giao xe. */
class VehicleSwapServletTest {
    static class StubDAO extends VehicleSwapDAO {
        String status="Confirmed"; Exception failure; List<Object> swapped;
        @Override public Map<String,Object> load(int id,int staff,Set<String> scope,boolean all) {
            return new HashMap<>(Map.of("BookingId",id,"BookingStatus",status,"VehicleId",2));
        }
        @Override public List<Map<String,Object>> candidates(int id) { return List.of(Map.of("VehicleId",4)); }
        @Override public void swap(int id,int staff,int oldV,int newV,VehicleSwapReason reason,Set<String> scope,boolean all,String ip) throws Exception {
            if(failure!=null) throw failure;
            swapped=List.of(id,staff,oldV,newV,reason,scope);
        }
    }
    StubDAO dao=new StubDAO();

    FakeHttp run(FakeHttp http,boolean post) throws Exception {
        VehicleSwapServlet s=FakeHttp.init(new VehicleSwapServlet(),Map.of());
        FakeHttp.inject(s,"swaps",dao);
        if(post) s.doPost(http.request(),http.response()); else s.doGet(http.request(),http.response());
        return http;
    }
    FakeHttp form() {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.session.put("handoverCsrf","t");
        http.params.putAll(Map.of("bookingId","1","csrf","t","currentVehicleId","2","newVehicleId","4","reason","VEHICLE_ISSUE"));
        return http;
    }

    @Test void guestIsRedirectedToLogin() throws Exception {
        FakeHttp http=new FakeHttp(); http.params.put("bookingId","1");
        assertEquals("/aCRS/login",run(http,false).redirect);
    }
    @Test void staffSeesCandidates() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        run(http,false);
        assertEquals(200,http.status); assertEquals(true,http.attributes.get("canSwap"));
        assertEquals(1,((List<?>)http.attributes.get("candidates")).size());
        assertEquals(VehicleSwapServlet.VIEW,http.forwardedTo);
    }
    @Test void handedOverBookingCannotSwap() throws Exception {
        dao.status="InProgress";
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        run(http,false);
        assertEquals(false,http.attributes.get("canSwap")); assertNull(http.attributes.get("candidates"));
    }
    @Test void nonStaffIsForbidden() throws Exception {
        FakeHttp http=form(); http.session.put("user",FakeHttp.user(9,2));
        assertEquals(403,run(http,true).status); assertNull(dao.swapped);
    }
    @Test void successfulSwapRedirectsToHandover() throws Exception {
        FakeHttp http=run(form(),true);
        assertEquals("/aCRS/staff/handover?bookingId=1&swapped=1",http.redirect);
        assertEquals(List.of(1,3,2,4,VehicleSwapReason.VEHICLE_ISSUE,Set.of("A")),dao.swapped);
    }
    @Test void wrongCsrfIsRejected() throws Exception {
        FakeHttp http=form(); http.params.put("csrf","other");
        assertEquals(403,run(http,true).status); assertNull(dao.swapped);
    }
    @Test void missingReasonOrVehicleKeepsForm() throws Exception {
        FakeHttp noReason=form(); noReason.params.remove("reason");
        run(noReason,true);
        assertEquals(400,noReason.status); assertNull(dao.swapped); assertNotNull(noReason.attributes.get("booking"));
        FakeHttp noVehicle=form(); noVehicle.params.remove("newVehicleId");
        assertEquals(400,run(noVehicle,true).status); assertEquals("Chọn xe thay thế.",noVehicle.attributes.get("error"));
    }
    @Test void businessRuleErrorIsShown() throws Exception {
        dao.failure=new IllegalArgumentException("Xe được chọn trùng lịch với booking khác.");
        FakeHttp http=run(form(),true);
        assertEquals(400,http.status); assertEquals("Xe được chọn trùng lịch với booking khác.",http.attributes.get("error"));
        assertNull(http.redirect);
    }
    @Test void databaseFailureReturns503() throws Exception {
        dao.failure=new java.sql.SQLException("down");
        assertEquals(503,run(form(),true).status);
    }
    @Test void invalidBookingIdReturns400() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","x");
        assertEquals(400,run(http,false).status);
    }
}
