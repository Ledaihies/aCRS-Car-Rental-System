package com.swp391.acrs.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBContext {

    // CẤU HÌNH THÔNG TIN DATABASE TẠI ĐÂY
    private final String serverName = "localhost";
    private final String dbName = "CarRentalDB"; // Thay bằng tên database thực tế của nhóm
    private final String portNumber = "1433";
    private final String userID = "sa"; // Thay bằng tài khoản sa của bạn
    private final String password = "sa123456"; // Thay bằng mật khẩu sa của bạn

    public Connection getConnection() throws Exception {
        String url = "jdbc:sqlserver://" + serverName + ":" + portNumber + ";databaseName=" + dbName
                + ";encrypt=true;trustServerCertificate=true;sendStringParametersAsUnicode=true;useUnicode=true;characterEncoding=UTF-8;";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(url, userID, password);
    }

    // Test thử kết nối
    public static void main(String[] args) {
        try {
            DBContext db = new DBContext();
            Connection conn = db.getConnection();
            if (conn != null) {
                System.out.println("Kết nối Database thành công!");
                conn.close();
            }
        } catch (Exception ex) {
            System.out.println("Lỗi kết nối: " + ex.getMessage());
        }
    }
}
