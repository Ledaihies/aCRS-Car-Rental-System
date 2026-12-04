package com.swp391.acrs.controller;

import com.swp391.acrs.dao.RentalPricingPolicyDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * URL Mapping: /policy-faq, /terms
 * Chức năng: Hiển thị các trang chính sách thuê xe, quy định cọc và bồi thường sự cố, bộ câu hỏi thường gặp FAQ cho khách.
 * Phương thức: doGet.
 */
@WebServlet(name = "PolicyFaqServlet", urlPatterns = {"/policies", "/faq", "/rental-policy"})
public class PolicyFaqServlet extends HttpServlet {

    private final RentalPricingPolicyDAO policyDAO = new RentalPricingPolicyDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Map<String, Object>> policies = policyDAO.listPolicies();
            request.setAttribute("policies", policies);
        } catch (Exception e) {
            // Không chặn trang nếu lỗi query db
            request.setAttribute("policiesError", e.getMessage());
        }

        request.getRequestDispatcher("/policy-faq.jsp").forward(request, response);
    }
}
