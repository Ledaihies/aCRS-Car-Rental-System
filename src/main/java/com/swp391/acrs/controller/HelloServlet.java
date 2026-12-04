package com.swp391.acrs.controller;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "HelloServlet", value = "/hello")
public class HelloServlet extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        response.setContentType("text/html");

        // Gửi thử thông báo ra màn hình
        PrintWriter out = response.getWriter();
        out.println("<html><body>");
        out.println("<h1>Chào mừng bạn đến với aCRS - Car Rental Booking!</h1>");
        out.println("</body></html>");
    }
}
