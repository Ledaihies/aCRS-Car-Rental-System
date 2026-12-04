package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.model.BookingSearchCriteria;
import org.junit.jupiter.api.Test;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC24: phân quyền, phạm vi địa điểm và thông báo giao xe thành công trên màn tra cứu booking. */
class BookingSearchServletTest {
    static class StubDao extends BookingSearchDAO {
        boolean active=true; Exception failure;
        BookingSearchCriteria criteria; Set<String> locations; Boolean all;
        int total=45;
        @Override public boolean isActiveStaff(int userId) { return active; }
        @Override public Map<String,Integer> todayStats(Set<String> l,boolean a) throws Exception {
            if(failure!=null) throw failure;
            return Map.of("pickups",2,"returns",1,"inspected",0);
        }
        @Override public Result search(BookingSearchCriteria f,Set<String> l,boolean a) {
            criteria=f; locations=l; all=a;
            return new Result(List.of(Map.of("BookingCode","BK001")),total);
        }
    }

    StubDao dao=new StubDao();
    BookingSearchServlet servlet() throws Exception {
        BookingSearchServlet s=FakeHttp.init(new BookingSearchServlet(),Map.of());
        FakeHttp.inject(s,"dao",dao);
        return s;
    }
    FakeHttp get(FakeHttp http) throws Exception { servlet().doGet(http.request(),http.response()); return http; }

    @Test void guestSeesLoginNoticeAndNoQueryIsRun() throws Exception {
        FakeHttp http=new FakeHttp(); http.noSession=true;
        get(http);
        assertNotNull(http.attributes.get("notice"));
        assertNull(dao.criteria);
        assertEquals("/WEB-INF/views/staff/booking-search.jsp",http.forwardedTo);
        assertEquals("no-store",http.headers.get("Cache-Control"));
    }
    @Test void nonStaffRoleIsForbidden() throws Exception {
        FakeHttp http=new FakeHttp(); http.session.put("user",FakeHttp.user(9,2));
        get(http);
        assertEquals(403,http.status); assertNull(dao.criteria);
    }
    @Test void deactivatedStaffIsForbidden() throws Exception {
        dao.active=false;
        FakeHttp http=get(new FakeHttp().loginStaff("A"));
        assertEquals(403,http.status); assertNull(dao.criteria);
    }
    @Test void staffWithoutLocationScopeCannotSearch() throws Exception {
        FakeHttp http=get(new FakeHttp().loginStaff("  "));
        assertEquals(200,http.status);
        assertNull(http.attributes.get("canSearch"));
        assertNull(dao.criteria);
    }
    @Test void searchUsesSessionScopeAndComputesPages() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A","B");
        http.params.put("q","BK001"); http.params.put("status","Confirmed"); http.params.put("page","2");
        get(http);
        assertEquals(Set.of("A","B"),dao.locations); assertFalse(dao.all);
        assertEquals("BK001",dao.criteria.keyword()); assertEquals("Confirmed",dao.criteria.status());
        assertEquals(true,http.attributes.get("canSearch"));
        assertEquals(45,http.attributes.get("total"));
        assertEquals(2,http.attributes.get("page"));
        assertEquals(3,http.attributes.get("pages")); // 45 booking / 20 mỗi trang
        assertEquals("A · B",http.attributes.get("scopeLabel"));
        assertNotNull(http.attributes.get("stats"));
    }
    @Test void allLocationsFlagSearchesEverywhere() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff(); http.session.put("staffAllLocations",Boolean.TRUE);
        get(http);
        assertTrue(dao.all);
        assertEquals("Tất cả địa điểm được cấp quyền",http.attributes.get("scopeLabel"));
    }
    @Test void emptyResultStillHasOnePage() throws Exception {
        dao.total=0;
        FakeHttp http=get(new FakeHttp().loginStaff("A"));
        assertEquals(1,http.attributes.get("pages"));
    }
    @Test void invalidFilterReturns400() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("status","Paid");
        get(http);
        assertEquals(400,http.status); assertNotNull(http.attributes.get("error")); assertNull(dao.criteria);
    }
    @Test void databaseFailureReturns503() throws Exception {
        dao.failure=new java.sql.SQLException("down");
        FakeHttp http=get(new FakeHttp().loginStaff("A"));
        assertEquals(503,http.status); assertNotNull(http.attributes.get("error"));
    }
    @Test void handoverSuccessMessageIsShownOnlyOnce() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.session.put("handoverSuccess","BK001");
        get(http);
        assertEquals("BK001",http.attributes.get("handoverSuccess"));
        assertFalse(http.session.containsKey("handoverSuccess"));
        http.attributes.clear();
        get(http);
        assertNull(http.attributes.get("handoverSuccess"));
    }
}
