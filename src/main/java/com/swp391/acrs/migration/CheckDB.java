package com.swp391.acrs.migration;
import com.swp391.acrs.util.DBContext;
import java.sql.*;

public class CheckDB {
    public static void main(String[] args) {
        DBContext db = new DBContext();
        try (Connection con = db.getConnection(); Statement stmt = con.createStatement()) {
            ResultSet rs = stmt.executeQuery("SELECT IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'InspectionReports' AND COLUMN_NAME = 'BookingId'");
            if (rs.next()) {
                System.out.println("BookingId IS_NULLABLE: " + rs.getString(1));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}