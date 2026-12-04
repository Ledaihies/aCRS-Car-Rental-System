package com.swp391.acrs.controller;

import com.swp391.acrs.dao.PreHandoverInspectionDAO;
import com.swp391.acrs.model.PreHandoverChecklist;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

/**
 * URL Mapping: /staff/pre-handover
 * Chức năng: Kiểm tra kỹ thuật xe trước khi giao cho khách (Pre-check): vệ sinh xe, mức xăng/pin, áp suất lốp, đủ điều kiện giao mới cho phép bàn giao.
 * Phương thức: doGet (danh sách xe chờ kiểm tra), doPost (lưu biên bản kiểm tra).
 * DAO & Tables: PreHandoverInspectionDAO -> Bảng Bookings, Vehicles.
 */

@WebServlet(name="PreHandoverInspectionServlet",urlPatterns="/staff/pre-handover")
public class PreHandoverInspectionServlet extends HttpServlet {
    private final PreHandoverInspectionDAO dao=new PreHandoverInspectionDAO();
    private static final String VIEW="/WEB-INF/views/staff/pre-handover-inspection.jsp";
    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{handle(req,resp,false);}
    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{handle(req,resp,true);}
    private void handle(HttpServletRequest req,HttpServletResponse resp,boolean post)throws ServletException,IOException {
        req.setCharacterEncoding("UTF-8");resp.setContentType("text/html;charset=UTF-8");resp.setHeader("Cache-Control","no-store");resp.setHeader("X-Content-Type-Options","nosniff");
        boolean preview="1".equals(req.getParameter("preview"));req.setAttribute("preview",preview);
        HttpSession session=req.getSession();
        if(session.getAttribute("precheckCsrf")==null)session.setAttribute("precheckCsrf",UUID.randomUUID().toString());
        Object principal=session.getAttribute("user");User user=principal instanceof User?(User)principal:null;
        req.setAttribute("staffName",preview?"Staff · Xem thử":user==null?"Staff":user.getFullName());
        try {
            if(!preview && (user==null||user.getRoleId()!=3)) {
                if(post)resp.setStatus(user==null?401:403);
                req.setAttribute("notice","Đăng nhập Staff và chọn booking từ màn tra cứu để kiểm tra xe thật. Bạn có thể dùng chế độ Xem thử giao diện bên dưới.");
            } else if(!preview && req.getParameter("bookingId")==null) {
                req.setAttribute("notice","Chọn một booking ở màn tra cứu để bắt đầu kiểm tra xe.");
            } else {
                int id=preview?0:Integer.parseInt(req.getParameter("bookingId"));if(!preview&&id<1)throw new IllegalArgumentException("Booking không hợp lệ.");
                int staff=preview?0:user.getUserId();Set<String> scope=scope(session);boolean all=Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
                Map<String,Object> booking=preview?demo():dao.load(id,staff,scope,all);req.setAttribute("booking",booking);
                String key="precheck."+(preview?"preview":staff+"."+id);
                synchronized(session) {
                    PreHandoverChecklist draft=(PreHandoverChecklist)session.getAttribute(key);
                    Map<String,Object> report=preview?null:dao.existing(id,((Number)booking.get("VehicleId")).intValue());
                    req.setAttribute("report",report);
                    if(post) {
                        if(!session.getAttribute("precheckCsrf").equals(req.getParameter("csrf")))throw new SecurityException("Phiên biểu mẫu đã hết hạn. Tải lại trang.");
                        String action=req.getParameter("action");
                        if(("reset".equals(action)&&preview)||"cancel".equals(action)){session.removeAttribute(key);session.removeAttribute(key+".vehicle");draft=null;}
                        else {
                            if(report!=null)throw new IllegalArgumentException("Phiếu đã được lưu trước đó. Hãy xem biên bản hiện có.");
                            PreHandoverInspectionDAO.requireEligible(booking);
                            if("start".equals(action)) {
                                if(!"on".equals(req.getParameter("eligibility")))throw new IllegalArgumentException("Xác nhận đã đối chiếu khách hàng và điều kiện thuê trước khi tạo phiếu.");
                                if(draft==null){draft=new PreHandoverChecklist(id,staff);session.setAttribute(key,draft);session.setAttribute(key+".vehicle",booking.get("VehicleId"));}
                            } else if("save".equals(action)||"complete".equals(action)) {
                                if(draft==null)throw new IllegalArgumentException("Phiên nháp đã hết hạn. Hãy tạo phiếu kiểm tra.");
                                if(!Objects.equals(session.getAttribute(key+".vehicle"),booking.get("VehicleId")))throw new IllegalArgumentException("Xe đã thay đổi. Hủy bản nháp và tạo phiếu mới.");
                                Map<String,String> input=new HashMap<>();req.getParameterMap().forEach((k,v)->input.put(k,v.length==0?"":v[0]));
                                String[] zones=req.getParameterValues("zone");input.put("zones",zones==null?"":String.join(",",new LinkedHashSet<>(Arrays.asList(zones))));
                                draft.update(input,Integer.parseInt(req.getParameter("revision")));
                                if("complete".equals(action)) {
                                    String result=draft.validateCompletion(((Number)booking.get("CurrentOdo")).intValue());
                                    if(preview)draft.finish(result);
                                    else {dao.complete(draft,scope,all,((Number)session.getAttribute(key+".vehicle")).intValue());session.removeAttribute(key);}
                                }
                            } else throw new IllegalArgumentException("Thao tác không hợp lệ.");
                        }
                        resp.sendRedirect(req.getContextPath()+"/staff/pre-handover?"+(preview?"preview=1":"bookingId="+id)+"&saved=1");return;
                    }
                    req.setAttribute("draft",draft);
                    req.setAttribute("draftValues",draft==null?Map.of():draft.getValues());
                }
                try{PreHandoverInspectionDAO.requireEligible(booking);req.setAttribute("eligible",true);}catch(IllegalArgumentException e){req.setAttribute("notice",e.getMessage());}
            }
        } catch(SecurityException e){resp.setStatus(403);req.setAttribute("error",e.getMessage());}
        catch(IllegalArgumentException e){resp.setStatus(400);req.setAttribute("error",e instanceof NumberFormatException?"Mã booking hoặc phiên bản phiếu không hợp lệ.":e.getMessage());}
        catch(Exception e){log("Pre-handover inspection failed",e);resp.setStatus(503);req.setAttribute("error","Chưa xử lý được phiếu. Dữ liệu chưa được xác nhận lưu; hãy tải lại để kiểm tra và thử lại.");}
        // Preserve session draft and user input after validation errors.
        if(req.getAttribute("booking")!=null && req.getAttribute("draft")==null) {
            Map<?,?> b=(Map<?,?>)req.getAttribute("booking");String key="precheck."+(preview?"preview":user.getUserId()+"."+b.get("BookingId"));
            PreHandoverChecklist d=(PreHandoverChecklist)session.getAttribute(key);req.setAttribute("draft",d);req.setAttribute("draftValues",d==null?Map.of():d.getValues());
        }
        req.getRequestDispatcher(VIEW).forward(req,resp);
    }
    private Set<String> scope(HttpSession session){Set<String> s=new LinkedHashSet<>();if(session.getAttribute("staffPickupLocations") instanceof Collection<?> items)for(Object i:items)if(i instanceof String x&&!x.isBlank())s.add(x);return s;}
    private Map<String,Object> demo(){Map<String,Object>b=new HashMap<>();b.put("BookingId",0);b.put("BookingCode","DEMO-001");b.put("FullName","Khách hàng mẫu");b.put("ModelName","Toyota Vios · Xe minh họa");b.put("LicensePlate","DEMO-01");b.put("VehicleId",0);b.put("CurrentOdo",15000);b.put("CurrentFuelPercent",75);b.put("BookingStatus","Confirmed");b.put("VehicleStatus","Available");b.put("PickupLocation","Bãi xe mẫu");b.put("paid",true);b.put("ready",true);return b;}
}
