package com.swp391.acrs.controller;

import com.swp391.acrs.dao.HandoverEvidenceDAO;
import org.junit.jupiter.api.Test;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC30/UC33: xem lại biên bản & chứng từ; ảnh chỉ phục vụ khi khóa thuộc đúng booking. */
class HandoverEvidenceServletTest {
    static class StubDAO extends HandoverEvidenceDAO {
        Exception failure; Set<String> scope;
        @Override public Evidence load(int id,int staff,Set<String> s,boolean all) throws Exception {
            scope=s;
            if(failure!=null) throw failure;
            Map<String,Object> inspection=new HashMap<>(Map.of("CustomerSignature","handover/1/11111111-1111-1111-1111-111111111111.png"));
            Map<String,Object> docs=new HashMap<>(Map.of("ContractImageUrl","handover/1/22222222-2222-2222-2222-222222222222.jpg"));
            return new Evidence(new HashMap<>(Map.of("BookingId",1)),inspection,List.of(),docs,List.of());
        }
    }
    StubDAO dao=new StubDAO();

    FakeHttp get(FakeHttp http) throws Exception {
        HandoverEvidenceServlet s=FakeHttp.init(new HandoverEvidenceServlet(),Map.of("acrs.uploadDir",System.getProperty("java.io.tmpdir")));
        FakeHttp.inject(s,"evidence",dao);
        s.doGet(http.request(),http.response());
        return http;
    }

    @Test void guestIsRedirectedAndImageIsUnauthorized() throws Exception {
        FakeHttp page=new FakeHttp(); page.noSession=true;
        assertEquals("/aCRS/login",get(page).redirect);
        FakeHttp img=new FakeHttp(); img.noSession=true; img.servletPath="/staff/handover-evidence/image";
        assertEquals(401,get(img).status);
    }
    @Test void nonStaffIsForbidden() throws Exception {
        FakeHttp http=new FakeHttp(); http.session.put("user",FakeHttp.user(9,2)); http.params.put("bookingId","1");
        assertEquals(403,get(http).status); assertNull(http.attributes.get("booking"));
    }
    @Test void staffSeesEvidenceWithinScope() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        get(http);
        assertEquals(200,http.status); assertNotNull(http.attributes.get("inspection")); assertEquals(Set.of("A"),dao.scope);
        assertEquals("/WEB-INF/views/staff/handover-evidence.jsp",http.forwardedTo);
    }
    @Test void outOfScopeBookingIsForbidden() throws Exception {
        dao.failure=new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","1");
        assertEquals(403,get(http).status);
    }
    @Test void imageKeyNotBelongingToBookingIsNotServed() throws Exception {
        for(String key:Arrays.asList(null,"handover/2/33333333-3333-3333-3333-333333333333.jpg","../../etc/passwd","handover/1/11111111-1111-1111-1111-111111111111.png")) {
            FakeHttp http=new FakeHttp().loginStaff("A"); http.servletPath="/staff/handover-evidence/image";
            http.params.put("bookingId","1"); if(key!=null) http.params.put("key",key);
            get(http);
            assertEquals(404,http.status,String.valueOf(key)); // khóa lạ bị từ chối; khóa đúng nhưng file không tồn tại cũng 404
        }
    }
    @Test void printRouteUsesA4View() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.servletPath="/staff/handover-evidence/print"; http.params.put("bookingId","1");
        get(http);
        assertEquals(200,http.status); assertNotNull(http.attributes.get("printImages"));
        assertEquals("/WEB-INF/views/staff/handover-print.jsp",http.forwardedTo);
    }
    @Test void printIsStaffOnlyAndScoped() throws Exception {
        FakeHttp manager=new FakeHttp(); manager.session.put("user",FakeHttp.user(9,2)); manager.servletPath="/staff/handover-evidence/print"; manager.params.put("bookingId","1");
        assertEquals(403,get(manager).status); assertNull(manager.attributes.get("booking"));
        dao.failure=new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
        FakeHttp other=new FakeHttp().loginStaff("A"); other.servletPath="/staff/handover-evidence/print"; other.params.put("bookingId","1");
        assertEquals(403,get(other).status); assertNull(other.attributes.get("inspection"));
    }
    @Test void invalidBookingIdReturns400() throws Exception {
        FakeHttp http=new FakeHttp().loginStaff("A"); http.params.put("bookingId","x");
        assertEquals(400,get(http).status);
    }
}
