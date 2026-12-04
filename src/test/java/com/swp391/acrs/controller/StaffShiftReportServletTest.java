package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.dao.StaffShiftReportDAO;
import com.swp391.acrs.model.ShiftWindow;
import org.junit.jupiter.api.Test;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** Báo cáo ca cá nhân: không chọn ca, chỉ việc của chính staff, nộp một lần, nộp lại khi Manager yêu cầu bổ sung. */
class StaffShiftReportServletTest {
    static final StaffShiftReportDAO.Activity BUSY=new StaffShiftReportDAO.Activity(List.of(Map.of()),List.of(),
            List.of(Map.of("Amount",new BigDecimal("500000"))),List.of(),List.of(),List.of(),List.of());

    static class StubDao extends StaffShiftReportDAO {
        final Map<ShiftWindow,Activity> activities=new HashMap<>();
        final Map<ShiftWindow,Submitted> reports=new HashMap<>();
        final Map<Integer,Submitted> byId=new HashMap<>();
        final List<ShiftWindow> loaded=new ArrayList<>();
        ShiftWindow submittedShift; String submittedNote; Exception failure; RuntimeException submitFailure;
        @Override public Activity activity(int staffId,ShiftWindow s) throws Exception {
            if(failure!=null) throw failure;
            assertEquals(3,staffId); loaded.add(s);
            return activities.getOrDefault(s,Activity.empty());
        }
        @Override public Submitted find(int staffId,ShiftWindow s) { return reports.get(s); }
        @Override public Submitted findById(int id) { return byId.get(id); }
        @Override public List<Submitted> revisionsFor(int staffId) { return List.of(); }
        @Override public void submit(int staffId,ShiftWindow s,Activity a,String note,Timestamp now) {
            if(submitFailure!=null) throw submitFailure;
            submittedShift=s; submittedNote=note;
        }
    }
    static class StubStaff extends BookingSearchDAO {
        boolean active=true;
        @Override public boolean isActiveStaff(int userId) { return active; }
    }
    static StaffShiftReportDAO.Submitted report(int id,int staffId,ShiftWindow s,String status) {
        return new StaffShiftReportDAO.Submitted(id,staffId,"Nguyễn Staff","s@x.vn",s.date(),s.shift(),1,0,BigDecimal.ZERO,BigDecimal.ZERO,1,
                null,status,Timestamp.valueOf("2026-10-26 13:00:00"),null,null,"NeedsRevision".equals(status)?"Thiếu giải trình":null);
    }

    StubDao dao=new StubDao(); StubStaff staff=new StubStaff();
    /** Giờ Việt Nam trong ngày 26/10/2026. */
    FakeHttp run(FakeHttp http,String time) throws Exception {
        StaffShiftReportServlet s=FakeHttp.init(new StaffShiftReportServlet(),Map.of());
        FakeHttp.inject(s,"dao",dao);
        FakeHttp.inject(s,"staffDao",staff);
        FakeHttp.inject(s,"clock",Clock.fixed(LocalDateTime.parse("2026-10-26T"+time).atZone(ZoneId.of("Asia/Ho_Chi_Minh")).toInstant(),ZoneId.of("Asia/Ho_Chi_Minh")));
        if("POST".equals(http.method)) s.doPost(http.request(),http.response()); else s.doGet(http.request(),http.response());
        return http;
    }
    static final ShiftWindow MORNING=new ShiftWindow(LocalDate.of(2026,10,26),1), AFTERNOON=new ShiftWindow(LocalDate.of(2026,10,26),2);
    static FakeHttp post(ShiftWindow s) {
        FakeHttp h=new FakeHttp().loginStaff("A"); h.method="POST"; h.session.put(StaffShiftReportServlet.CSRF,"tok");
        h.params.put("csrf","tok"); h.params.put("shiftKey",s.date()+"#"+s.shift()); h.params.put("note","Đã nộp két"); return h;
    }

    @Test void guestIsSentToLogin() throws Exception {
        FakeHttp h=new FakeHttp(); h.noSession=true;
        assertEquals("/aCRS/login",run(h,"10:00").redirect); assertTrue(dao.loaded.isEmpty());
    }
    @Test void nonStaffIsForbidden() throws Exception {
        FakeHttp h=new FakeHttp(); h.session.put("user",FakeHttp.user(9,2));
        assertEquals(403,run(h,"10:00").status); assertTrue(dao.loaded.isEmpty());
    }
    @Test void inactiveStaffIsForbidden() throws Exception {
        staff.active=false;
        assertEquals(403,run(new FakeHttp().loginStaff("A"),"10:00").status); assertTrue(dao.loaded.isEmpty());
    }
    @Test void shiftIsChosenBySystemNotByRequest() throws Exception {
        FakeHttp h=new FakeHttp().loginStaff("A"); h.params.put("date","2026-10-20"); h.params.put("shift","3");
        run(h,"10:00");
        assertEquals(MORNING,h.attributes.get("shift")); // tham số date/shift bị bỏ qua
        assertEquals(true,h.attributes.get("canSubmit"));
        assertEquals(StaffShiftReportServlet.VIEW,h.forwardedTo);
        assertNotNull(h.attributes.get("csrf"));
    }
    @Test void earlyInNewShiftUnsubmittedPreviousShiftIsShownFirst() throws Exception {
        dao.activities.put(MORNING,BUSY);
        FakeHttp h=run(new FakeHttp().loginStaff("A"),"14:30");
        assertEquals(MORNING,h.attributes.get("shift")); assertEquals(true,h.attributes.get("previousShiftGrace"));
        assertSame(BUSY,h.attributes.get("activity"));
    }
    @Test void afterGraceOrWhenPreviousSubmittedCurrentShiftIsShown() throws Exception {
        dao.activities.put(MORNING,BUSY);
        assertEquals(AFTERNOON,run(new FakeHttp().loginStaff("A"),"15:30").attributes.get("shift"));
        dao.reports.put(MORNING,report(1,3,MORNING,"Submitted"));
        assertEquals(AFTERNOON,run(new FakeHttp().loginStaff("A"),"14:30").attributes.get("shift"));
        dao.activities.clear(); dao.reports.clear();
        assertEquals(AFTERNOON,run(new FakeHttp().loginStaff("A"),"14:30").attributes.get("shift")); // ca trước không có việc
    }
    @Test void submittedShiftCannotBeSubmittedAgain() throws Exception {
        dao.reports.put(MORNING,report(1,3,MORNING,"Submitted"));
        FakeHttp h=run(new FakeHttp().loginStaff("A"),"10:00");
        assertEquals(false,h.attributes.get("canSubmit"));
        assertNotNull(h.attributes.get("submitted"));
    }
    @Test void submitUsesSystemShiftAndNote() throws Exception {
        FakeHttp h=run(post(MORNING),"10:00");
        assertEquals(MORNING,dao.submittedShift); assertEquals("Đã nộp két",dao.submittedNote);
        assertEquals("/aCRS/staff/shift-report",h.redirect);
        assertTrue(((String)h.session.get("shiftReportSuccess")).contains("Đã nộp báo cáo"));
    }
    @Test void submitRejectedWhenShiftChangedSincePageOpened() throws Exception {
        FakeHttp h=run(post(MORNING),"16:00");
        assertNull(dao.submittedShift);
        assertTrue(((String)h.session.get("shiftReportError")).contains("Ca trực đã thay đổi"));
    }
    @Test void submitRequiresCsrf() throws Exception {
        FakeHttp h=post(MORNING); h.params.put("csrf","stolen");
        run(h,"10:00");
        assertNull(dao.submittedShift); assertNotNull(h.session.get("shiftReportError"));
    }
    @Test void duplicateSubmitShowsMessage() throws Exception {
        dao.submitFailure=new IllegalStateException("Báo cáo ca này đã được nộp, đang chờ Manager duyệt.");
        FakeHttp h=run(post(MORNING),"10:00");
        assertEquals("Báo cáo ca này đã được nộp, đang chờ Manager duyệt.",h.session.get("shiftReportError"));
    }
    @Test void revisionRequestedReportCanBeResubmittedAnyTime() throws Exception {
        ShiftWindow old=new ShiftWindow(LocalDate.of(2026,10,24),3);
        dao.byId.put(9,report(9,3,old,"NeedsRevision"));
        FakeHttp view=new FakeHttp().loginStaff("A"); view.params.put("revise","9");
        run(view,"10:00");
        assertEquals(old,view.attributes.get("shift")); assertEquals(true,view.attributes.get("canSubmit")); assertEquals(9,view.attributes.get("revise"));
        FakeHttp h=post(old); h.params.put("revise","9");
        run(h,"10:00");
        assertEquals(old,dao.submittedShift);
    }
    @Test void cannotReviseSomeoneElsesOrNonRevisionReport() throws Exception {
        dao.byId.put(9,report(9,99,MORNING,"NeedsRevision"));
        dao.byId.put(10,report(10,3,MORNING,"Approved"));
        FakeHttp other=new FakeHttp().loginStaff("A"); other.params.put("revise","9");
        assertEquals(404,run(other,"10:00").status);
        FakeHttp approved=new FakeHttp().loginStaff("A"); approved.params.put("revise","10");
        assertEquals(400,run(approved,"10:00").status);
    }
    @Test void printUsesA4View() throws Exception {
        FakeHttp h=new FakeHttp().loginStaff("A"); h.servletPath="/staff/shift-report/print";
        run(h,"10:00");
        assertEquals(StaffShiftReportServlet.PRINT_VIEW,h.forwardedTo); assertEquals(MORNING,h.attributes.get("shift"));
    }
    @Test void databaseFailureReturns503() throws Exception {
        dao.failure=new SQLException("down");
        FakeHttp h=run(new FakeHttp().loginStaff("A"),"10:00");
        assertEquals(503,h.status); assertNull(h.attributes.get("activity"));
    }
}
