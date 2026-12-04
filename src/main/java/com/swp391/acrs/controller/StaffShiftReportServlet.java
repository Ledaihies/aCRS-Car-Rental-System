package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.dao.StaffShiftReportDAO;
import com.swp391.acrs.model.ShiftWindow;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.*;

/**
 * URL Mapping: /staff/shift-report
 * Chức năng: Lập biên bản bàn giao ca trực giữa nhân viên ca ngày và ca đêm (chốt số lượng xe còn trong bãi, tiền mặt thu cọc, sự cố tồn đọng).
 * Phương thức: doGet, doPost.
 * DAO & Tables: StaffShiftReportDAO.
 */


@WebServlet(name="StaffShiftReportServlet",urlPatterns={"/staff/shift-report","/staff/shift-report/print"})
public class StaffShiftReportServlet extends HttpServlet {
    static final String VIEW="/WEB-INF/views/staff/shift-report.jsp";
    static final String PRINT_VIEW="/WEB-INF/views/staff/shift-report-print.jsp";
    static final String CSRF="shiftReportCsrf";
    static final int GRACE_MINUTES=60;
    private static final SecureRandom RANDOM=new SecureRandom();
    private final StaffShiftReportDAO dao=new StaffShiftReportDAO();
    private final BookingSearchDAO staffDao=new BookingSearchDAO();
    private final Clock clock=Clock.systemDefaultZone();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException {
        headers(resp);
        User user=staff(req,resp);
        if(user==null) return;
        LocalDateTime now=LocalDateTime.now(clock);
        req.setAttribute("generatedAt",Timestamp.valueOf(now));
        try {
            if(!staffDao.isActiveStaff(user.getUserId())) {
                resp.setStatus(403); req.setAttribute("error","Tài khoản Staff không còn hoạt động. Vui lòng đăng nhập lại.");
            } else {
                Target t=target(user.getUserId(),req.getParameter("revise"),now);
                StaffShiftReportDAO.Activity activity=dao.activity(user.getUserId(),t.shift());
                req.setAttribute("shift",t.shift());
                req.setAttribute("shiftStart",Timestamp.valueOf(t.shift().start()));
                req.setAttribute("shiftEnd",Timestamp.valueOf(t.shift().end()));
                req.setAttribute("previousShiftGrace",t.grace());
                req.setAttribute("activity",activity);
                req.setAttribute("submitted",t.report());
                req.setAttribute("canSubmit",t.report()==null||t.report().needsRevision());
                req.setAttribute("revise",t.revise());
                req.setAttribute("revisions",dao.revisionsFor(user.getUserId()));
                req.setAttribute("csrf",csrf(req.getSession()));
            }
        } catch(SecurityException|IllegalArgumentException e) {
            resp.setStatus(e instanceof SecurityException?404:400); req.setAttribute("error",e.getMessage());
        } catch(Exception e) {
            log("Shift report failed",e);
            resp.setStatus(503); req.setAttribute("error","Không tải được báo cáo ca. Vui lòng thử lại hoặc kiểm tra kết nối database.");
        }
        boolean print=req.getServletPath()!=null&&req.getServletPath().endsWith("/print");
        req.getRequestDispatcher(print?PRINT_VIEW:VIEW).forward(req,resp);
    }

    /** Nộp báo cáo: số liệu lấy lại từ dữ liệu hệ thống lúc nộp, staff chỉ thêm ghi chú. */
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException {
        headers(resp);
        User user=staff(req,resp);
        if(user==null) return;
        HttpSession session=req.getSession();
        Object token=session.getAttribute(CSRF);
        String back=req.getContextPath()+"/staff/shift-report";
        if(token==null||!token.equals(req.getParameter("csrf"))) {
            session.setAttribute("shiftReportError","Phiên làm việc đã hết hạn. Vui lòng tải lại trang và nộp lại.");
            resp.sendRedirect(back); return;
        }
        LocalDateTime now=LocalDateTime.now(clock);
        try {
            if(!staffDao.isActiveStaff(user.getUserId())) throw new SecurityException("Tài khoản Staff không còn hoạt động.");
            Target t=target(user.getUserId(),req.getParameter("revise"),now);
            // Ca trên màn hình phải trùng ca hệ thống xác định lúc nộp (tránh nộp nhầm khi trang mở qua giờ đổi ca).
            if(!(t.shift().date().toString()+"#"+t.shift().shift()).equals(req.getParameter("shiftKey")))
                throw new IllegalArgumentException("Ca trực đã thay đổi kể từ khi mở trang. Vui lòng xem lại báo cáo rồi nộp.");
            StaffShiftReportDAO.Activity activity=dao.activity(user.getUserId(),t.shift());
            dao.submit(user.getUserId(),t.shift(),activity,req.getParameter("note"),Timestamp.valueOf(now));
            session.setAttribute("shiftReportSuccess","Đã nộp báo cáo "+t.shift().label()+" ngày "+t.shift().date()+" cho Manager.");
        } catch(SecurityException|IllegalArgumentException|IllegalStateException e) {
            session.setAttribute("shiftReportError",e.getMessage());
        } catch(Exception e) {
            log("Shift report submit failed",e);
            session.setAttribute("shiftReportError","Chưa nộp được báo cáo. Vui lòng thử lại.");
        }
        resp.sendRedirect(back);
    }

    record Target(ShiftWindow shift,StaffShiftReportDAO.Submitted report,boolean grace,Integer revise) {}

    /** Ca của báo cáo do hệ thống xác định (không cho chọn). */
    Target target(int staffId,String revise,LocalDateTime now) throws Exception {
        if(revise!=null&&!revise.isBlank()) {
            int id;
            try { id=Integer.parseInt(revise.trim()); } catch(NumberFormatException e) { throw new IllegalArgumentException("Mã báo cáo không hợp lệ."); }
            StaffShiftReportDAO.Submitted r=dao.findById(id);
            if(r==null||r.staffId()!=staffId) throw new SecurityException("Không tìm thấy báo cáo của bạn.");
            if(!r.needsRevision()) throw new IllegalArgumentException("Báo cáo này không ở trạng thái cần bổ sung.");
            return new Target(r.shift(),r,false,id);
        }
        ShiftWindow current=ShiftWindow.at(now);
        if(now.isBefore(current.start().plusMinutes(GRACE_MINUTES))) {
            ShiftWindow previous=current.previous();
            StaffShiftReportDAO.Submitted prev=dao.find(staffId,previous);
            if(prev==null&&dao.activity(staffId,previous).total()>0) return new Target(previous,null,true,null);
        }
        return new Target(current,dao.find(staffId,current),false,null);
    }

    private User staff(HttpServletRequest req,HttpServletResponse resp) throws IOException,ServletException {
        HttpSession session=req.getSession(false);
        if(!((session==null?null:session.getAttribute("user")) instanceof User user)) { resp.sendRedirect(req.getContextPath()+"/login"); return null; }
        req.setAttribute("staffTitle","Báo cáo ca");
        req.setAttribute("staffName",user.getFullName());
        if(user.getRoleId()!=3) {
            resp.setStatus(403); req.setAttribute("error","Chỉ nhân viên Staff có quyền lập báo cáo ca.");
            req.getRequestDispatcher(VIEW).forward(req,resp);
            return null;
        }
        for(String key:List.of("shiftReportSuccess","shiftReportError")) {
            Object v=session.getAttribute(key);
            if(v!=null) { session.removeAttribute(key); req.setAttribute(key,v); }
        }
        return user;
    }

    private static String csrf(HttpSession session) {
        if(session.getAttribute(CSRF) instanceof String s) return s;
        byte[] b=new byte[24]; RANDOM.nextBytes(b);
        String t=Base64.getUrlEncoder().withoutPadding().encodeToString(b);
        session.setAttribute(CSRF,t);
        return t;
    }

    private static void headers(HttpServletResponse resp) {
        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Cache-Control","no-store");
        resp.setHeader("X-Content-Type-Options","nosniff");
        resp.setHeader("Referrer-Policy","same-origin");
    }
}
