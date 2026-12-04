package com.swp391.acrs.controller;

import com.swp391.acrs.dao.AdminMasterDataDAO;
import com.swp391.acrs.util.CsrfTokens;
import com.swp391.acrs.util.MasterDataRules;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Set;

/**
 * URL Mapping: /admin/master-data
 * Chức năng: Quản lý danh mục dữ liệu gốc (Master Data): Hãng xe (CarBrands), Phân khúc dòng xe (CarTypes), Số chỗ ngồi (SeatingCapacities).
 * Phương thức: doGet, doPost.
 * DAO & Tables: MasterDataDAO -> Bảng CarBrands, CarTypes, SeatingCapacities.
 */
@WebServlet(name = "AdminMasterDataServlet", urlPatterns = {"/admin/master-data"})
public class AdminMasterDataServlet extends HttpServlet {

    private static final Set<String> TABS = Set.of("brands", "types", "capacities");
    private static final String FLASH = "adminMasterFlash_";

    private final AdminMasterDataDAO dao;

    public AdminMasterDataServlet() {
        this(new AdminMasterDataDAO());
    }

    AdminMasterDataServlet(AdminMasterDataDAO dao) {
        this.dao = dao;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        String tab = req.getParameter("tab");
        req.setAttribute("tab", isTab(tab) ? tab : "brands");
        req.setAttribute("csrf", CsrfTokens.token(session));
        for (String type : new String[]{"notice", "error"}) {
            Object v = session.getAttribute(FLASH + type);
            if (v != null) {
                req.setAttribute(type, v);
                session.removeAttribute(FLASH + type);
            }
        }
        try {
            req.setAttribute("brands", dao.listBrands());
            req.setAttribute("types", dao.listTypes());
            req.setAttribute("capacities", dao.listCapacities());
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Không tải được dữ liệu danh mục. Vui lòng thử lại sau.");
        }
        req.getRequestDispatcher("/views/admin-master-data.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        String entity = req.getParameter("entity");
        boolean validEntity = isTab(entity);
        String tab = validEntity ? entity : "brands";
        String back = req.getContextPath() + "/admin/master-data?tab=" + tab;

        if (!validEntity) {
            session.setAttribute(FLASH + "error", "Danh mục không hợp lệ.");
            resp.sendRedirect(back);
            return;
        }

        if (!CsrfTokens.isValid(session, req.getParameter(CsrfTokens.PARAM))) {
            session.setAttribute(FLASH + "error", "Phiên biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
            resp.sendRedirect(back);
            return;
        }

        String action = req.getParameter("action");
        Integer id = parseId(req.getParameter("id"));
        try {
            boolean delete = "delete".equals(action);
            if (!delete && !"save".equals(action)) throw new IllegalArgumentException("Thao tác không hợp lệ.");
            if (delete && id == null) throw new IllegalArgumentException("Không tìm thấy bản ghi cần xóa.");

            switch (tab) {
                case "brands" -> {
                    if (delete) dao.deleteBrand(id);
                    else dao.saveBrand(id,
                            MasterDataRules.requireText(req.getParameter("brandName"), "Tên hãng", 100),
                            MasterDataRules.requireText(req.getParameter("country"), "Quốc gia", 100),
                            MasterDataRules.optionalLogoUrl(req.getParameter("logoUrl")));
                }
                case "types" -> {
                    if (delete) dao.deleteType(id);
                    else dao.saveType(id,
                            MasterDataRules.requireText(req.getParameter("typeName"), "Tên phân khúc", 50),
                            MasterDataRules.optionalText(req.getParameter("description"), "Mô tả", 255));
                }
                default -> {
                    if (delete) dao.deleteCapacity(id);
                    else dao.saveCapacity(id, MasterDataRules.seatCount(req.getParameter("seatCount")));
                }
            }
            session.setAttribute(FLASH + "notice", delete ? "Đã xóa bản ghi." : (id == null ? "Đã thêm mới." : "Đã cập nhật."));
        } catch (IllegalArgumentException | IllegalStateException e) {
            session.setAttribute(FLASH + "error", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute(FLASH + "error", "Có lỗi xảy ra khi lưu dữ liệu. Vui lòng thử lại.");
        }
        resp.sendRedirect(back);
    }

    private static boolean isTab(String s) {
        // Set.of(...).contains(null) ném NullPointerException
        return s != null && TABS.contains(s);
    }

    private static Integer parseId(String s) {
        try {
            return s == null || s.isBlank() ? null : Integer.valueOf(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
