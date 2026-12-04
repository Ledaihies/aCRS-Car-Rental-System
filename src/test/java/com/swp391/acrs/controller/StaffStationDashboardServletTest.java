package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.dao.StaffStationDashboardDAO;
import org.junit.jupiter.api.Test;
import java.sql.SQLException;
import java.time.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC65: quyền Staff, phạm vi trạm, ngày lọc, danh sách và lỗi tải dữ liệu trên bảng điều phối trạm. */
class StaffStationDashboardServletTest {
    static class StubDao extends StaffStationDashboardDAO {
        Exception failure; LocalDate day; Set<String> locations; Boolean all;
        @Override public Snapshot load(LocalDate d,Set<String> l,boolean a) throws Exception {
            if(failure!=null) throw failure;
            day=d; locations=l; all=a;
            return new Snapshot(
                    List.of(Map.of("BookingCode","BK1","Overdue",true),Map.of("BookingCode","BK2","Overdue",false)),
                    List.of(Map.of("BookingCode","BK3","Overdue",false)),
                    List.of(Map.of("LicensePlate","51A-12345")));
        }
    }
    static class StubStaff extends BookingSearchDAO {
        boolean active=true; com.swp391.acrs.model.BookingSearchCriteria criteria;
        @Override public boolean isActiveStaff(int userId) { return active; }
        @Override public Result search(com.swp391.acrs.model.BookingSearchCriteria f,Set<String> l,boolean a) {
            criteria=f;
            return new Result(List.of(Map.of("BookingCode","BK9")),1);
        }
    }

    StubDao dao=new StubDao(); StubStaff staff=new StubStaff();
    FakeHttp get(FakeHttp http) throws Exception {
        StaffStationDashboardServlet s=FakeHttp.init(new StaffStationDashboardServlet(),Map.of());
        FakeHttp.inject(s,"dao",dao);
        FakeHttp.inject(s,"staffDao",staff);
        FakeHttp.inject(s,"clock",Clock.fixed(Instant.parse("2026-10-15T03:00:00Z"),ZoneId.of("Asia/Ho_Chi_Minh")));
        s.doGet(http.request(),http.response());
        return http;
    }

    @Test void guestIsSentToLogin() throws Exception {
        FakeHttp http=new FakeHttp(); http.noSession=true;
        get(http);
        assertEquals("/aCRS/login",http.redirect);
        assertNull(http.forwardedTo); assertNull(dao.day);
    }
    @Test void nonStaffRoleIsForbidden() throws Exception {
        FakeHttp http=new FakeHttp(); http.session.put("user",FakeHttp.user(9,2));
        get(http);
        assertEquals(403,http.status); assertNull(dao.day);
        assertEquals(StaffStationDashboardServlet.VIEW,http.forwardedTo);
    }
    @Test void deactivatedStaffIsForbidden() throws Exception {
        staff.active=false;
        FakeHttp http=get(new FakeHttp().loginStaff("Bãi A"));
        assertEquals(403,http.status); assertNull(dao.day);
    }
    @Test void staffWithoutStationSeesNoticeAndNoQueryRuns() throws Exception {
        FakeHttp http=get(new FakeHttp().loginStaff(" "));
        assertEquals(200,http.status);
        assertNotNull(http.attributes.get("notice"));
        assertNull(http.attributes.get("loaded")); assertNull(dao.day);
    }
    @Test void loadsTodayForAssignedStations() throws Exception {
        FakeHttp http=get(new FakeHttp().loginStaff("Bãi A","Bãi B"));
        assertEquals(LocalDate.of(2026,10,15),dao.day);
        assertEquals(Set.of("Bãi A","Bãi B"),dao.locations); assertFalse(dao.all);
        assertEquals(true,http.attributes.get("loaded"));
        assertEquals("Bãi A · Bãi B",http.attributes.get("scopeLabel"));
        assertEquals(2,((List<?>)http.attributes.get("handovers")).size());
        assertEquals(1L,http.attributes.get("overdueHandovers"));
        assertEquals(0L,http.attributes.get("overdueReturns"));
        assertEquals(1,((List<?>)http.attributes.get("idleVehicles")).size());
        assertEquals("no-store",http.headers.get("Cache-Control"));
    }
    @Test void unassignedStaffSeesAllStations() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff(); http.session.put("staffAllLocations",Boolean.TRUE);
        get(http);
        assertTrue(dao.all);
        assertEquals("Tất cả trạm/bãi",http.attributes.get("scopeLabel"));
    }
    @Test void keywordSearchRunsOnDashboardAndOpensSearchTab() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("Bãi A"); http.params.put("q","BK9");
        get(http);
        assertEquals("BK9",staff.criteria.keyword());
        assertEquals(true,http.attributes.get("searched"));
        assertEquals(1,http.attributes.get("total"));
        assertNull(http.attributes.get("error"));
    }
    @Test void invalidFilterShowsMessageInsteadOfSilentEmptyList() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("Bãi A");
        http.params.put("from","2026-10-20"); http.params.put("to","2026-10-10");
        get(http);
        assertEquals("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc.",http.attributes.get("error"));
        assertEquals(true,http.attributes.get("searched"));
        assertEquals(List.of(),http.attributes.get("rows"));
        assertNull(staff.criteria);
        assertEquals(true,http.attributes.get("loaded")); // các tab điều phối vẫn hiển thị
    }
    @Test void databaseErrorShowsRetryableMessageWithEmptyLists() throws Exception {
        dao.failure=new SQLException("timeout");
        FakeHttp http=get(new FakeHttp().loginStaff("Bãi A"));
        assertEquals(503,http.status);
        assertNotNull(http.attributes.get("error"));
        assertEquals(true,http.attributes.get("retryable"));
        assertNull(http.attributes.get("loaded"));
        assertEquals(List.of(),http.attributes.get("handovers"));
        assertEquals(StaffStationDashboardServlet.VIEW,http.forwardedTo);
    }
}
