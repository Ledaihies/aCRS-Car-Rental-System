package com.swp391.acrs.controller;

import com.swp391.acrs.dao.StaffShiftReportDAO;
import com.swp391.acrs.model.ShiftWindow;
import org.junit.jupiter.api.Test;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** Manager quản lý báo cáo ca: chỉ Manager/Admin, lọc danh sách, xem chi tiết, duyệt / yêu cầu bổ sung có CSRF. */
class ManagerShiftReportServletTest {
    static final ShiftWindow SHIFT=new ShiftWindow(LocalDate.of(2026,10,26),1);
    static final StaffShiftReportDAO.Submitted REPORT=new StaffShiftReportDAO.Submitted(5,3,"Nguyễn Staff","s@x.vn",SHIFT.date(),1,2,1,
            new BigDecimal("900000"),BigDecimal.ZERO,4,"Đã nộp két","Submitted",Timestamp.valueOf("2026-10-26 14:05:00"),null,null,null);

    static class StubDao extends StaffShiftReportDAO {
        String listStatus; LocalDate listDate; ShiftWindow activityShift; Integer activityStaff;
        Integer reviewedId, reviewer; String decision, note; RuntimeException reviewFailure;
        @Override public List<Submitted> list(String status,LocalDate date) { listStatus=status; listDate=date; return List.of(REPORT); }
        @Override public int pendingCount() { return 1; }
        LocalDate countsDate; Integer nextPending=8;
        @Override public Map<String,Integer> statusCounts(LocalDate date) {
            countsDate=date; return Map.of("Submitted",1,"NeedsRevision",0,"Approved",3,"All",4);
        }
        @Override public Integer nextPendingId() { return nextPending; }
        @Override public Submitted findById(int id) { return id==5?REPORT:null; }
        @Override public Activity activity(int staffId,ShiftWindow s) { activityStaff=staffId; activityShift=s; return Activity.empty(); }
        @Override public void review(int id,int managerId,String d,String n,Timestamp now) {
            if(reviewFailure!=null) throw reviewFailure;
            reviewedId=id; reviewer=managerId; decision=d; note=n;
        }
    }
    StubDao dao=new StubDao();
    FakeHttp run(FakeHttp http) throws Exception {
        ManagerShiftReportServlet s=FakeHttp.init(new ManagerShiftReportServlet(),Map.of());
        FakeHttp.inject(s,"dao",dao);
        FakeHttp.inject(s,"clock",Clock.fixed(Instant.parse("2026-10-26T08:00:00Z"),ZoneId.of("Asia/Ho_Chi_Minh")));
        if("POST".equals(http.method)) s.doPost(http.request(),http.response()); else s.doGet(http.request(),http.response());
        return http;
    }
    static FakeHttp manager() { FakeHttp h=new FakeHttp(); h.session.put("user",FakeHttp.user(2,2)); return h; }
    static FakeHttp review(String decision) {
        FakeHttp h=manager(); h.method="POST"; h.session.put(ManagerShiftReportServlet.CSRF,"tok");
        h.params.put("csrf","tok"); h.params.put("id","5"); h.params.put("decision",decision); h.params.put("note","OK"); return h;
    }

    @Test void guestIsSentToLoginAndStaffIsForbidden() throws Exception {
        FakeHttp guest=new FakeHttp(); guest.noSession=true;
        assertEquals("/aCRS/login",run(guest).redirect);
        FakeHttp staff=new FakeHttp().loginStaff("A");
        assertEquals(403,run(staff).status); assertNull(dao.listStatus);
    }
    @Test void listDefaultsToAllReportsWithTabCounts() throws Exception {
        FakeHttp h=run(manager());
        assertEquals("",dao.listStatus); assertNull(dao.listDate); // mặc định tất cả (chờ duyệt xếp đầu trong DAO)
        assertEquals(List.of(REPORT),h.attributes.get("reports")); assertEquals(1,h.attributes.get("pendingCount"));
        assertEquals(4,((Map<?,?>)h.attributes.get("counts")).get("All"));
        assertEquals(ManagerShiftReportServlet.VIEW,h.forwardedTo);
    }
    @Test void listFiltersByStatusAndDateAndRemembersFilter() throws Exception {
        FakeHttp h=manager(); h.params.put("status","Approved"); h.params.put("date","2026-10-26");
        run(h);
        assertEquals("Approved",dao.listStatus); assertEquals(LocalDate.of(2026,10,26),dao.listDate);
        assertEquals(LocalDate.of(2026,10,26),dao.countsDate);
        assertEquals("?status=Approved&date=2026-10-26",h.session.get(ManagerShiftReportServlet.LIST_FILTER));
        assertEquals("/aCRS/manager/shift-reports?status=Approved&date=2026-10-26",h.attributes.get("backUrl"));
        FakeHttp bad=manager(); bad.params.put("status","Deleted");
        assertEquals(400,run(bad).status);
        FakeHttp badDate=manager(); badDate.params.put("date","26/10");
        assertEquals(400,run(badDate).status);
    }
    @Test void detailReloadsActivityOfThatStaffAndShift() throws Exception {
        FakeHttp h=manager(); h.params.put("id","5");
        run(h);
        assertSame(REPORT,h.attributes.get("report"));
        assertEquals(3,dao.activityStaff); assertEquals(SHIFT,dao.activityShift);
        FakeHttp missing=manager(); missing.params.put("id","6");
        assertEquals(404,run(missing).status);
    }
    @Test void approveReturnsToListBeingViewedWithNextPendingShortcut() throws Exception {
        FakeHttp h=review("Approved"); h.session.put(ManagerShiftReportServlet.LIST_FILTER,"?status=Submitted");
        run(h);
        assertEquals(5,dao.reviewedId); assertEquals(2,dao.reviewer); assertEquals("Approved",dao.decision);
        assertEquals("/aCRS/manager/shift-reports?status=Submitted",h.redirect);
        assertEquals("Đã duyệt báo cáo của Nguyễn Staff – Ca 1 26/10.",h.session.get("successMessage"));
        assertEquals(8,h.session.get("nextPendingId"));
    }
    @Test void approveWithoutSavedFilterGoesToFullListAndNoShortcutWhenNothingLeft() throws Exception {
        dao.nextPending=null;
        FakeHttp h=run(review("NeedsRevision"));
        assertEquals("/aCRS/manager/shift-reports",h.redirect);
        assertEquals("Đã gửi yêu cầu bổ sung cho Nguyễn Staff – Ca 1 26/10.",h.session.get("successMessage"));
        assertNull(h.session.get("nextPendingId"));
    }
    @Test void flashMessagesAreShownOnceOnList() throws Exception {
        FakeHttp h=manager(); h.session.put("successMessage","Đã duyệt"); h.session.put("nextPendingId",8);
        run(h);
        assertEquals("Đã duyệt",h.attributes.get("successMessage")); assertEquals(8,h.attributes.get("nextPendingId"));
        assertNull(h.session.get("successMessage")); assertNull(h.session.get("nextPendingId"));
    }
    @Test void reviewWithoutCsrfOrByStaffIsRejected() throws Exception {
        FakeHttp stolen=review("Approved"); stolen.params.put("csrf","x");
        run(stolen);
        assertNull(dao.reviewedId); assertNotNull(stolen.session.get("errorMessage"));
        FakeHttp staff=new FakeHttp().loginStaff("A"); staff.method="POST"; staff.params.put("id","5"); staff.params.put("decision","Approved");
        assertEquals(403,run(staff).status); assertNull(dao.reviewedId);
    }
    @Test void reviewErrorsAreShown() throws Exception {
        dao.reviewFailure=new IllegalStateException("Báo cáo không còn ở trạng thái chờ duyệt (có thể đã được xử lý).");
        FakeHttp h=run(review("NeedsRevision"));
        assertTrue(((String)h.session.get("errorMessage")).contains("không còn ở trạng thái chờ duyệt"));
        assertEquals("/aCRS/manager/shift-reports?id=5",h.redirect); // lỗi thì ở lại chi tiết để sửa ghi chú
    }
}
