package com.swp391.acrs.migration;
import com.swp391.acrs.util.DBContext;
import java.sql.*;

public class DeleteCorrupted {
    public static void main(String[] args) {
        DBContext db = new DBContext();
        try (Connection con = db.getConnection(); Statement stmt = con.createStatement()) {
            int deletedImages = stmt.executeUpdate("DELETE FROM DailyLotInspectionImages");
            int deletedReports = stmt.executeUpdate("DELETE FROM DailyLotInspections");
            System.out.println("Deleted " + deletedImages + " images and " + deletedReports + " reports.");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}