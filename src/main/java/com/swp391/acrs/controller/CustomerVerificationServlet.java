package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.model.User;
import com.swp391.acrs.util.DBContext;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

/**
 * URL Mapping: /customer/verification
 * Chức năng: Khách hàng tải ảnh hồ sơ định danh (CCCD, Bằng lái xe GPLX) để hệ thống xác minh điều kiện thuê xe.
 * Phương thức: doGet (xem tình trạng hồ sơ), doPost (tải ảnh chứng từ).
 * DAO & Tables: CustomerProfileDAO -> Bảng CustomerProfiles.
 */
@WebServlet(name="CustomerVerificationServlet", urlPatterns="/staff/verification")
public class CustomerVerificationServlet extends HttpServlet {
    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        resp.setHeader("Referrer-Policy", "same-origin");
        resp.setHeader("X-Content-Type-Options", "nosniff");
        HttpSession session=req.getSession(false);
        Object principal=session==null?null:session.getAttribute("user");
        if (!(principal instanceof User user)) {
            req.setAttribute("notice", "Đăng nhập Staff và chọn booking từ màn tra cứu để đối chiếu thông tin khách hàng.");
        } else if (user.getRoleId()!=3) {
            resp.setStatus(403); req.setAttribute("error", "Chỉ Staff có quyền xác minh thông tin khách hàng.");
        } else {
            req.setAttribute("staffName", user.getFullName());
            try {
                if (!new BookingSearchDAO().isActiveStaff(user.getUserId())) {
                    resp.setStatus(403); req.setAttribute("error", "Tài khoản Staff không còn hoạt động.");
                } else if (req.getParameter("bookingId")==null) {
                    req.setAttribute("notice", "Chọn một booking từ màn tra cứu để bắt đầu xác minh.");
                } else {
                    int id=Integer.parseInt(req.getParameter("bookingId"));
                    if (id<1) throw new NumberFormatException();
                    Set<String> locations=new LinkedHashSet<>();
                    if (session.getAttribute("staffPickupLocations") instanceof Collection<?> items)
                        for (Object item:items) if (item instanceof String s && !s.isBlank()) locations.add(s);
                    boolean all=Boolean.TRUE.equals(session.getAttribute("staffAllLocations"));
                    if (!all && locations.isEmpty()) {
                        resp.setStatus(403); req.setAttribute("error", "Tài khoản chưa được phân quyền địa điểm.");
                    } else {
                        String sql="""
                            SELECT b.BookingId,b.BookingCode,b.BookingStatus,b.PickupDateTime,b.ReturnDateTime,
                                   u.FullName,u.PhoneNumber,cp.CitizenId,m.ModelName,v.LicensePlate
                            FROM dbo.Bookings b JOIN dbo.CustomerProfiles cp ON cp.CustomerId=b.CustomerId
                            JOIN dbo.Users u ON u.UserId=cp.UserId JOIN dbo.Vehicles v ON v.VehicleId=b.VehicleId
                            JOIN dbo.VehicleModels m ON m.ModelId=v.ModelId WHERE b.BookingId=?
                            """;
                        if (!all) sql+=" AND b.PickupLocation IN ("+String.join(",",Collections.nCopies(locations.size(),"?"))+")";
                        try(Connection c=new DBContext().getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
                            ps.setQueryTimeout(15); ps.setInt(1,id); int index=2;
                            if (!all) for(String location:locations) ps.setString(index++,location);
                            try(ResultSet r=ps.executeQuery()) {
                                if (!r.next()) { resp.setStatus(404); req.setAttribute("error", "Không tìm thấy booking trong phạm vi được cấp quyền."); }
                                else {
                                    Map<String,Object> booking=new HashMap<>();
                                    for(int i=1;i<=r.getMetaData().getColumnCount();i++) booking.put(r.getMetaData().getColumnLabel(i),r.getObject(i));
                                    req.setAttribute("booking",booking);
                                    req.setAttribute("returnDate",r.getTimestamp("ReturnDateTime").toLocalDateTime().toLocalDate().toString());
                                    boolean eligible="Confirmed".equals(r.getString("BookingStatus"));
                                    req.setAttribute("canVerify",eligible);
                                    if (!eligible) req.setAttribute("notice","Chỉ booking đã xác nhận (Confirmed) được thực hiện xác minh trước nhận xe.");
                                }
                            }
                        }
                    }
                }
            } catch(NumberFormatException e) {
                resp.setStatus(400); req.setAttribute("error","Mã định danh booking không hợp lệ.");
            } catch(Exception e) {
                log("UC26 data load failed",e); resp.setStatus(503);
                req.setAttribute("error","Chưa tải được thông tin. Vui lòng thử lại hoặc kiểm tra kết nối database.");
            }
        }
        req.getRequestDispatcher("/WEB-INF/views/staff/customer-verification.jsp").forward(req,resp);
    }
}
