package com.swp391.acrs.controller;

import com.swp391.acrs.dao.BookingSearchDAO;
import com.swp391.acrs.model.BookingSearchCriteria;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.Collections;
import java.util.Map;

/**
 * URL Mapping: /admin/contracts, /admin/contract/detail
 * Chức năng: Quản lý danh sách và hồ sơ chi tiết toàn bộ hợp đồng thuê xe toàn hệ thống: xem biên bản bàn giao, chữ ký số, ảnh hợp đồng gốc, hóa đơn thanh toán.
 * Phương thức: doGet.
 * DAO & Tables: AdminContractDAO, BookingDAO -> Bảng Bookings, RentalContractEvidences, Users, Vehicles.
 */


@WebServlet(name = "AdminContractManagementServlet", urlPatterns = {"/admin/contracts"})
public class AdminContractManagementServlet extends HttpServlet {

    private final BookingSearchDAO searchDAO = new BookingSearchDAO();

    @Override
    //lọc, phân trang , điều hướng
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        String q = request.getParameter("q");
        String plate = request.getParameter("plate");  //lọc biển số
        String status = request.getParameter("status");  //lọc trạng thái
        String from = request.getParameter("from");      //lọc ngày bắt đầu
        String to = request.getParameter("to");           //lọc ngày kết thúc
        String pageStr = request.getParameter("page");
        

        if ("export".equals(action)) {
            exportCsv(request, response, q, plate, status, from, to);
            return;
        }

        try {
            BookingSearchCriteria criteria = BookingSearchCriteria.parse(q, plate, status, from, to, pageStr);
            BookingSearchDAO.Result res = searchDAO.search(criteria, Collections.emptySet(), true, true); // true = all locations

            request.setAttribute("criteria", criteria);
            request.setAttribute("results", res.rows());
            request.setAttribute("totalItems", res.total());
            request.setAttribute("totalPages", (int) Math.ceil((double) res.total() / BookingSearchCriteria.PAGE_SIZE));
            
            request.getRequestDispatcher("/views/admin-contracts.jsp").forward(request, response);
            
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("/views/admin-contracts.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "Lỗi truy xuất dữ liệu hợp đồng");
        }
    }

    private void exportCsv(HttpServletRequest request, HttpServletResponse response, String q, String plate, String status, String from, String to) throws IOException {
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"contracts.csv\"");
        
        try (PrintWriter out = response.getWriter()) {
            // Write BOM for Excel UTF-8 support
            out.write('\ufeff');
            out.println("Mã Hợp Đồng,Khách Hàng,SĐT,Xe Đặt,Biển Số,Ngày Nhận,Ngày Trả,Trạng Thái,Chữ Ký Khách,Tổng Tiền,Tiền Cọc");
            
            BookingSearchCriteria criteria = BookingSearchCriteria.parse(q, plate, status, from, to, "1");
            // Fetch up to 10000 records for export
            BookingSearchDAO.Result res = searchDAO.search(new BookingSearchCriteria(criteria.keyword(), criteria.plate(), criteria.status(), criteria.from(), criteria.to(), 1), Collections.emptySet(), true, true);
            
            for (Map<String, Object> row : res.rows()) {
                out.printf("\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\"\n",
                        row.get("BookingCode"),
                        row.get("FullName"),
                        row.get("PhoneNumber"),
                        row.get("ModelName"),
                        row.get("LicensePlate"),
                        row.get("PickupDateTime"),
                        row.get("ReturnDateTime"),
                        row.get("BookingStatus"),
                        row.get("SignatureStatus") != null ? row.get("SignatureStatus") : "Chưa ký",
                        row.get("TotalAmount"),
                        row.get("DepositAmount")
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}