package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminContractDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Map;
/**
 * URL Mapping: /admin/contracts, /admin/contract/detail
 * Chức năng: Quản lý danh sách và hồ sơ chi tiết toàn bộ hợp đồng thuê xe toàn hệ thống: xem biên bản bàn giao, chữ ký số, ảnh hợp đồng gốc, hóa đơn thanh toán.
 * Phương thức: doGet.
 * DAO & Tables: AdminContractDAO, BookingDAO -> Bảng Bookings, RentalContractEvidences, Users, Vehicles.
 */
@WebServlet(name = "AdminContractDetailServlet", urlPatterns = {"/admin/contract/detail", "/admin/contracts/detail"})
public class AdminContractDetailServlet extends HttpServlet {

    private final AdminContractDAO dao = new AdminContractDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/admin/contracts");
            return;
        }
        
        try {
            int bookingId = Integer.parseInt(idParam);
            Map<String, Object> detail = dao.getContractDetail(bookingId);
            
            if (detail == null) {
                response.sendError(404, "Không tìm thấy hợp đồng");
                return;
            }
            
            request.setAttribute("contract", detail);
            request.getRequestDispatcher("/views/admin-contract-detail.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendError(400, "ID Hợp đồng không hợp lệ");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "Lỗi khi lấy dữ liệu chi tiết hợp đồng");
        }
    }
}
