package com.swp391.acrs.controller;

import com.swp391.acrs.dao.VehicleDAO;
import com.swp391.acrs.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.*;
import java.util.*;

/**
 * URL Mapping: /vehicle-image, /image
 * Chức năng: Stream đọc và trả về file ảnh an toàn (ảnh xe, ảnh CCCD, ảnh hóa đơn, ảnh hiện trường sự cố) lưu trữ trong thư mục bảo mật ngoài webapp.
 * Phương thức: doGet.
 */
@MultipartConfig(maxFileSize = 10 * 1024 * 1024, maxRequestSize = 50 * 1024 * 1024)
@WebServlet(name = "VehicleImageServlet", urlPatterns = {"/manager/vehicles/images"})
public class VehicleImageServlet extends HttpServlet {

    private final VehicleDAO vehicleDAO = new VehicleDAO();

    private boolean isManager(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return false;
        User user = (User) session.getAttribute("user");
        return user != null && user.getRoleId() == 2;
    }

    // ==========================================================
    // GET ?vehicleId=X  → trả về JSON mảng ảnh
    // ==========================================================
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isManager(req)) { resp.sendError(403); return; }

        String vehicleIdStr = req.getParameter("vehicleId");
        if (vehicleIdStr == null) { resp.sendError(400, "Thiếu vehicleId"); return; }

        try {
            int vehicleId = Integer.parseInt(vehicleIdStr);
            List<Map<String, Object>> images = vehicleDAO.getVehicleImages(vehicleId);

            resp.setContentType("application/json; charset=UTF-8");
            PrintWriter out = resp.getWriter();
            out.print("[");
            for (int i = 0; i < images.size(); i++) {
                Map<String, Object> img = images.get(i);
                if (i > 0) out.print(",");
                out.print("{\"id\":" + img.get("id") +
                         ",\"url\":\"" + escapeJson(img.get("url").toString()) + "\"" +
                         ",\"isPrimary\":" + img.get("isPrimary") + "}");
            }
            out.print("]");
        } catch (Exception e) {
            resp.sendError(500, e.getMessage());
        }
    }

    // ==========================================================
    // DELETE ?imageId=X  → xóa ảnh
    // ==========================================================
    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isManager(req)) { resp.sendError(403); return; }

        String imageIdStr = req.getParameter("imageId");
        if (imageIdStr == null) { resp.sendError(400); return; }

        try {
            int imageId = Integer.parseInt(imageIdStr);
            boolean deleted = vehicleDAO.deleteVehicleImage(imageId);
            if (deleted) {
                resp.setStatus(200);
            } else {
                resp.sendError(404, "Không tìm thấy ảnh.");
            }
        } catch (Exception e) {
            resp.sendError(500, e.getMessage());
        }
    }

    private String escapeJson(String s) {
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
