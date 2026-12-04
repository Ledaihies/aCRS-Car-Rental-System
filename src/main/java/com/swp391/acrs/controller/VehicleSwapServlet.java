package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleSwapDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.model.VehicleSwapReason;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

/**
 * URL Mapping: /manager/vehicle-swap
 * Chức năng: Đổi xe thay thế (Vehicle Swap) cho khách hàng trong trường hợp xe khách đang đặt gặp sự cố đột xuất hoặc không đủ điều kiện bàn giao.
 * Phương thức: doGet, doPost.
 * DAO & Tables: VehicleDAO, BookingDAO -> Bảng Bookings, Vehicles.
 */
@WebServlet(name="VehicleSwapServlet",urlPatterns="/staff/vehicle-swap")
public class VehicleSwapServlet extends HttpServlet {
    static final String VIEW="/WEB-INF/views/staff/vehicle-swap.jsp";
    private final VehicleSwapDAO swaps=new VehicleSwapDAO();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException { handle(req,resp,false); }
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp) throws ServletException,IOException { handle(req,resp,true); }

    private void handle(HttpServletRequest req,HttpServletResponse resp,boolean post) throws ServletException,IOException {
        req.setCharacterEncoding("UTF-8");resp.setContentType("text/html;charset=UTF-8");resp.setHeader("Cache-Control","no-store");resp.setHeader("X-Content-Type-Options","nosniff");
        HttpSession session=req.getSession();
        // Dùng chung token với màn giao xe vì hai màn mở qua lại trong cùng một phiên.
        if(session.getAttribute("handoverCsrf")==null) session.setAttribute("handoverCsrf",UUID.randomUUID().toString());
        User user=session.getAttribute("user") instanceof User u?u:null;
        if(user==null) { resp.sendRedirect(req.getContextPath()+"/login"); return; }
        req.setAttribute("staffName",user.getFullName());
        req.setAttribute("reasons",VehicleSwapReason.values());
        int id=0;
        try {
            if(user.getRoleId()!=3) throw new SecurityException("Chỉ Staff được đổi xe tại bãi.");
            id=Integer.parseInt(Objects.toString(req.getParameter("bookingId"),"").trim());
            if(id<1) throw new NumberFormatException();
            Set<String> scope=scope(session); boolean all=Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
            if(post) {
                if(!Objects.equals(session.getAttribute("handoverCsrf"),req.getParameter("csrf"))) throw new SecurityException("Phiên biểu mẫu đã hết hạn. Tải lại trang.");
                VehicleSwapReason reason=VehicleSwapReason.parse(req.getParameter("reason"));
                swaps.swap(id,user.getUserId(),parseId(req.getParameter("currentVehicleId")),parseId(req.getParameter("newVehicleId")),
                        reason,scope,all,req.getRemoteAddr());
                resp.sendRedirect(req.getContextPath()+"/staff/handover?bookingId="+id+"&swapped=1"); return;
            }
            load(req,id,user,scope,all);
        } catch(SecurityException e){resp.setStatus(403);req.setAttribute("error",e.getMessage());}
        catch(NumberFormatException e){resp.setStatus(400);req.setAttribute("error","Mã booking hoặc xe không hợp lệ.");}
        catch(IllegalArgumentException e){
            resp.setStatus(400);req.setAttribute("error",e.getMessage());
            // Giữ màn hình để staff chọn lại; bỏ qua nếu không tải lại được dữ liệu.
            if(id>0) try { load(req,id,user,scope(session),Boolean.TRUE.equals(session.getAttribute("staffAllLocations"))); } catch(Exception ignored) { }
        }
        catch(Exception e){log("Vehicle swap failed",e);resp.setStatus(503);req.setAttribute("error","Chưa đổi được xe. Dữ liệu chưa thay đổi; hãy tải lại trang và thử lại.");}
        req.getRequestDispatcher(VIEW).forward(req,resp);
    }

    private void load(HttpServletRequest req,int id,User user,Set<String> scope,boolean all) throws Exception {
        Map<String,Object> booking=swaps.load(id,user.getUserId(),scope,all);
        req.setAttribute("booking",booking);
        boolean eligible="Confirmed".equals(booking.get("BookingStatus"));
        req.setAttribute("canSwap",eligible);
        if(eligible) req.setAttribute("candidates",swaps.candidates(id));
        else req.setAttribute("notice","Chỉ đổi xe cho booking đã xác nhận (Confirmed) và chưa giao xe.");
    }

    private static int parseId(String value) {
        try { int v=Integer.parseInt(value==null?"":value.trim()); if(v<1) throw new NumberFormatException(); return v; }
        catch(NumberFormatException e) { throw new IllegalArgumentException("Chọn xe thay thế."); }
    }

    private Set<String> scope(HttpSession session){Set<String> s=new LinkedHashSet<>();if(session.getAttribute("staffPickupLocations") instanceof Collection<?> items)for(Object i:items)if(i instanceof String x&&!x.isBlank())s.add(x);return s;}
}
