package com.swp391.acrs.controller;

import com.swp391.acrs.dao.HandoverEvidenceDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.UploadStorage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.nio.file.*;
import java.util.*;

/**
 * URL Mapping: /staff/evidence, /evidence
 * Chức năng: Xem và trích xuất toàn bộ hồ sơ bằng chứng bàn giao của cuốc xe (ảnh 4 góc xe, chữ ký số, ảnh hợp đồng giấy, CCCD, GPLX).
 * Phương thức: doGet.
 * DAO & Tables: HandoverEvidenceDAO -> Bảng RentalContractEvidences, InspectionReports, InspectionImages.
 */


@WebServlet(name="HandoverEvidenceServlet", urlPatterns={"/staff/handover-evidence","/staff/handover-evidence/image","/staff/handover-evidence/print","/manager/handover-evidence/image"})
public class HandoverEvidenceServlet extends HttpServlet {
    private static final String VIEW="/WEB-INF/views/staff/handover-evidence.jsp";
    private static final String PRINT_VIEW="/WEB-INF/views/staff/handover-print.jsp";
    private final HandoverEvidenceDAO evidence=new HandoverEvidenceDAO();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException {
        boolean image=(req.getServletPath()!=null&&req.getServletPath().endsWith("/image")) || (req.getRequestURI()!=null&&req.getRequestURI().contains("/handover-evidence/image"));
        resp.setHeader("Cache-Control","no-store");
        resp.setHeader("X-Content-Type-Options","nosniff");
        resp.setHeader("Referrer-Policy","same-origin");
        HttpSession session=req.getSession(false);
        Object principal=session==null?null:session.getAttribute("user");
        if(!(principal instanceof User user)) {
            if(image) { resp.sendError(401); return; }
            resp.sendRedirect(req.getContextPath()+"/login"); return;
        }
        if(!image && user.getRoleId()!=3) { resp.setStatus(403); req.setAttribute("error","Chỉ Staff được xem chứng từ giao xe."); forward(req,resp,user); return; }
        if(image && user.getRoleId()!=3 && user.getRoleId()!=1 && user.getRoleId()!=2) { resp.sendError(403); return; }
        try {
            int id=Integer.parseInt(Objects.toString(req.getParameter("bookingId"),"").trim());
            if(id<1) throw new NumberFormatException();
            Set<String> scope=new LinkedHashSet<>();
            if(session.getAttribute("staffPickupLocations") instanceof Collection<?> items)
                for(Object i:items) if(i instanceof String s&&!s.isBlank()) scope.add(s);
            boolean all=user.getRoleId()==1 || user.getRoleId()==2 || Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
            HandoverEvidenceDAO.Evidence data=evidence.load(id,user.getUserId(),scope,all);
            if(image) { serveImage(req,resp,data); return; }
            req.setAttribute("booking",data.booking());
            req.setAttribute("inspection",data.inspection());
            req.setAttribute("vehicleImages",data.vehicleImages());
            req.setAttribute("documents",data.documents());
            req.setAttribute("deposits",data.deposits());
            req.setAttribute("printImages",data.printImages());
            if(data.inspection()==null) req.setAttribute("notice","Booking chưa được giao xe nên chưa có biên bản và chứng từ.");
        } catch(NumberFormatException e) {
            if(image){resp.sendError(400);return;}
            resp.setStatus(400); req.setAttribute("error","Mã booking không hợp lệ.");
        } catch(SecurityException e) {
            if(image){resp.sendError(403);return;}
            resp.setStatus(403); req.setAttribute("error",e.getMessage());
        } catch(Exception e) {
            log("Handover evidence failed",e);
            if(image){resp.sendError(503);return;}
            resp.setStatus(503); req.setAttribute("error","Chưa tải được chứng từ giao xe. Vui lòng thử lại.");
        }
        forward(req,resp,user);
    }

    private void forward(HttpServletRequest req,HttpServletResponse resp,User user) throws ServletException,IOException {
        resp.setContentType("text/html;charset=UTF-8");
        req.setAttribute("staffName",user.getFullName());
        boolean print=req.getServletPath()!=null&&req.getServletPath().endsWith("/print");
        req.getRequestDispatcher(print?PRINT_VIEW:VIEW).forward(req,resp);
    }

    /** Không tin khóa client gửi: phải nằm trong danh sách khóa của booking và hợp lệ theo UploadStorage. */
    private void serveImage(HttpServletRequest req,HttpServletResponse resp,HandoverEvidenceDAO.Evidence data) throws IOException {
        String key=req.getParameter("key");
        if(key!=null) key=key.trim();
        Path path=key!=null&&data.imageKeys().contains(key)?storage().resolve(key):null;
        if(path==null||!Files.isRegularFile(path)) { resp.sendError(404); return; }
        resp.setContentType(key.endsWith(".png")?"image/png":"image/jpeg");
        resp.setHeader("Content-Disposition","inline");
        resp.setContentLengthLong(Files.size(path));
        Files.copy(path,resp.getOutputStream());
    }

    private UploadStorage storage() { return new UploadStorage(getServletContext().getInitParameter("acrs.uploadDir")); }
}
