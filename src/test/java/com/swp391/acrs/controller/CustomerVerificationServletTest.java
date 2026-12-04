package com.swp391.acrs.controller;

import org.junit.jupiter.api.Test;
import java.util.Map;
import static org.junit.jupiter.api.Assertions.*;

/** UC26: các nhánh phân quyền chạy trước khi servlet chạm tới database. */
class CustomerVerificationServletTest {
    FakeHttp get(FakeHttp http) throws Exception {
        FakeHttp.init(new CustomerVerificationServlet(),Map.of()).doGet(http.request(),http.response());
        return http;
    }

    @Test void guestSeesLoginNotice() throws Exception {
        FakeHttp http=new FakeHttp(); http.noSession=true;
        get(http);
        assertEquals(200,http.status);
        assertNotNull(http.attributes.get("notice")); assertNull(http.attributes.get("booking"));
        assertEquals("/WEB-INF/views/staff/customer-verification.jsp",http.forwardedTo);
        assertEquals("nosniff",http.headers.get("X-Content-Type-Options"));
    }
    @Test void nonStaffIsForbidden() throws Exception {
        for(int role:new int[]{1,2,4}) {
            FakeHttp http=new FakeHttp(); http.session.put("user",FakeHttp.user(9,role));
            get(http);
            assertEquals(403,http.status,"role "+role); assertNull(http.attributes.get("booking"));
        }
    }
}
