package com.swp391.acrs.controller;

import com.swp391.acrs.dao.StaffShiftReportDAO;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;

/**
 * URL Mapping: /manager/shift-reports
 * Chức năng: Quản lý xem và phê duyệt báo cáo giao ca hàng ngày của nhân viên tại các trạm xe.
 * Phương thức: doGet.
 * DAO & Tables: StaffShiftReportDAO.
 */
@WebServlet(name="ManagerShiftReportServlet",urlPatterns="/manager/shift-reports")
public class ManagerShiftReportServlet extends HttpServlet {
    static final String VIEW="/views/manager/shift-reports.jsp";
    static final String CSRF="managerShiftReportCsrf";
    /** Bộ lọc danh sách Manager đang xem (query string), để quay lại đúng chỗ sau khi xem chi tiết / duyệt. */
    static final String LIST_FILTER="managerShiftReportFilter";
    private static final SecureRandom RANDOM=new SecureRandom();
    private static final DateTimeFormatter DAY=DateTimeFormatter.ofPattern("dd/MM");
    private final StaffShiftReportDAO dao=new StaffShiftReportDAO();
    private final Clock clock=Clock.systemDefaultZone();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException {
        headers(resp);
        User user=manager(req,resp);
        if(user==null) return;
        HttpSession session=req.getSession();
        String id=req.getParameter("id");
        req.setAttribute("backUrl",listUrl(req,session));
        try {
            req.setAttribute("pendingCount",dao.pendingCount());
            req.setAttribute("csrf",csrf(session));
            if(id!=null&&!id.isBlank()) {
                StaffShiftReportDAO.Submitted report=dao.findById(parseId(id));
                if(report==null) throw new SecurityException("Không tìm thấy báo cáo ca.");
                req.setAttribute("report",report);
                req.setAttribute("activity",dao.activity(report.staffId(),report.shift()));
            } else {
                String status=req.getParameter("status")==null?"":req.getParameter("status").trim();
                if(!status.isEmpty()&&!StaffShiftReportDAO.STATUSES.contains(status)) throw new IllegalArgumentException("Trạng thái không hợp lệ.");
                LocalDate date=parseDate(req.getParameter("date"));
                session.setAttribute(LIST_FILTER,query(status,date));
                req.setAttribute("backUrl",listUrl(req,session));
                req.setAttribute("statusFilter",status);
                req.setAttribute("dateFilter",date==null?"":date.toString());
                req.setAttribute("counts",dao.statusCounts(date));
                req.setAttribute("reports",dao.list(status,date));
            }
        } catch(SecurityException|IllegalArgumentException e) {
            resp.setStatus(e instanceof SecurityException?404:400); req.setAttribute("error",e.getMessage());
        } catch(Exception e) {
            log("Manager shift reports failed",e);
            resp.setStatus(503); req.setAttribute("error","Không tải được báo cáo ca. Vui lòng thử lại hoặc kiểm tra kết nối database.");
        }
        req.getRequestDispatcher(VIEW).forward(req,resp);
    }

    /** Duyệt / yêu cầu bổ sung. Thành công → về danh sách đang xem (báo cáo vẫn nằm trong danh sách, đổi nhãn); lỗi → ở lại chi tiết. */
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException {
        headers(resp);
        User user=manager(req,resp);
        if(user==null) return;
        HttpSession session=req.getSession();
        String id=req.getParameter("id");
        String detail=req.getContextPath()+"/manager/shift-reports"+(id!=null&&id.matches("\\d{1,9}")?"?id="+id:"");
        Object token=session.getAttribute(CSRF);
        if(token==null||!token.equals(req.getParameter("csrf"))) {
            session.setAttribute("errorMessage","Phiên làm việc đã hết hạn. Vui lòng tải lại trang.");
            resp.sendRedirect(detail); return;
        }
        try {
            int reportId=parseId(id);
            StaffShiftReportDAO.Submitted report=dao.findById(reportId);
            if(report==null) throw new IllegalArgumentException("Không tìm thấy báo cáo ca.");
            String decision=req.getParameter("decision");
            dao.review(reportId,user.getUserId(),decision,req.getParameter("note"),Timestamp.valueOf(LocalDateTime.now(clock)));
            String who=report.staffName()+" – Ca "+report.shiftNo()+" "+report.shiftDate().format(DAY);
            session.setAttribute("successMessage",("Approved".equals(decision)?"Đã duyệt báo cáo của ":"Đã gửi yêu cầu bổ sung cho ")+who+".");
            Integer next=dao.nextPendingId();
            if(next!=null) session.setAttribute("nextPendingId",next);
            resp.sendRedirect(listUrl(req,session));
        } catch(IllegalArgumentException|IllegalStateException e) {
            session.setAttribute("errorMessage",e.getMessage());
            resp.sendRedirect(detail);
        } catch(Exception e) {
            log("Manager shift report review failed",e);
            session.setAttribute("errorMessage","Chưa lưu được quyết định. Vui lòng thử lại.");
            resp.sendRedirect(detail);
        }
    }

    /** Manager (RoleId 2) hoặc Admin (1), giống các màn Manager khác. */
    private User manager(HttpServletRequest req,HttpServletResponse resp) throws IOException,ServletException {
        HttpSession session=req.getSession(false);
        if(!((session==null?null:session.getAttribute("user")) instanceof User user)) { resp.sendRedirect(req.getContextPath()+"/login"); return null; }
        if(user.getRoleId()!=2&&user.getRoleId()!=1) {
            resp.setStatus(403); req.setAttribute("error","Chỉ Manager được quản lý báo cáo ca.");
            req.getRequestDispatcher(VIEW).forward(req,resp);
            return null;
        }
        for(String key:List.of("successMessage","errorMessage","nextPendingId")) {
            Object v=session.getAttribute(key);
            if(v!=null) { session.removeAttribute(key); req.setAttribute(key,v); }
        }
        return user;
    }

    private static String listUrl(HttpServletRequest req,HttpSession session) {
        Object filter=session.getAttribute(LIST_FILTER);
        return req.getContextPath()+"/manager/shift-reports"+(filter instanceof String s?s:"");
    }

    private static String query(String status,LocalDate date) {
        List<String> parts=new ArrayList<>();
        if(!status.isEmpty()) parts.add("status="+URLEncoder.encode(status,StandardCharsets.UTF_8));
        if(date!=null) parts.add("date="+date);
        return parts.isEmpty()?"":"?"+String.join("&",parts);
    }

    private static int parseId(String v) {
        try { int id=Integer.parseInt(v==null?"":v.trim()); if(id<1) throw new NumberFormatException(); return id; }
        catch(NumberFormatException e) { throw new IllegalArgumentException("Mã báo cáo không hợp lệ."); }
    }

    private static LocalDate parseDate(String v) {
        if(v==null||v.isBlank()) return null;
        try { return LocalDate.parse(v.trim()); } catch(DateTimeParseException e) { throw new IllegalArgumentException("Ngày phải có định dạng yyyy-MM-dd."); }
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
