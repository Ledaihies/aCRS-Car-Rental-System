package com.swp391.acrs.controller;

import org.junit.jupiter.api.Test;
import java.util.Map;
import static org.junit.jupiter.api.Assertions.*;

/** Link cũ /staff-dashboard phải mở cùng màn tra cứu booking với các trang Staff khác. */
class StaffDashboardServletTest {
    FakeHttp get(FakeHttp http) throws Exception {
        FakeHttp.init(new StaffDashboardServlet(),Map.of()).doGet(http.request(),http.response());
        return http;
    }

    @Test void redirectsToUnifiedBookingSearch() throws Exception {
        FakeHttp http=get(new FakeHttp().loginStaff("A"));
        assertEquals("/aCRS/staff/bookings",http.redirect);
        assertNull(http.forwardedTo);
    }
    @Test void keepsOldSearchKeyword() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("search"," Nguyễn Văn A ");
        get(http);
        assertEquals("/aCRS/staff/bookings?q=Nguy%E1%BB%85n+V%C4%83n+A",http.redirect);
    }
    @Test void blankSearchIsDropped() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("search","  ");
        assertEquals("/aCRS/staff/bookings",get(http).redirect);
    }
}
