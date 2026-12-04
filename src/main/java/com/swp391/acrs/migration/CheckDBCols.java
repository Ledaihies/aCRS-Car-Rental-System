package com.swp391.acrs.migration;
import com.swp391.acrs.util.DBContext;
import java.sql.*;

public class CheckDBCols {
    public static void main(String[] args) {
        DBContext db = new DBContext();
        try (Connection con = db.getConnection(); Statement stmt = con.createStatement()) {
            ResultSet rs = stmt.executeQuery("SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Users'");
            while (rs.next()) {
                System.out.println(rs.getString(1));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}