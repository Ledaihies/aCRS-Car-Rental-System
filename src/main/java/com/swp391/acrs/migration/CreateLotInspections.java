package com.swp391.acrs.migration;
import com.swp391.acrs.util.DBContext;
import java.sql.*;

public class CreateLotInspections {
    public static void main(String[] args) {
        DBContext db = new DBContext();
        try (Connection con = db.getConnection(); Statement stmt = con.createStatement()) {
            String sql1 = "CREATE TABLE DailyLotInspections (" +
                          "InspectionId INT IDENTITY(1,1) PRIMARY KEY, " +
                          "VehicleId INT NOT NULL FOREIGN KEY REFERENCES Vehicles(VehicleId), " +
                          "StaffId INT NOT NULL FOREIGN KEY REFERENCES Users(UserId), " +
                          "OdoReading INT NOT NULL, " +
                          "FuelPercent INT NOT NULL, " +
                          "ExteriorCondition NVARCHAR(MAX), " +
                          "InteriorCondition NVARCHAR(MAX), " +
                          "IssuesNoted NVARCHAR(MAX), " +
                          "InspectedAt DATETIME DEFAULT SYSDATETIME()" +
                          ")";
            stmt.execute(sql1);
            System.out.println("Table DailyLotInspections created.");
            
            String sql2 = "CREATE TABLE DailyLotInspectionImages (" +
                          "ImageId INT IDENTITY(1,1) PRIMARY KEY, " +
                          "InspectionId INT NOT NULL FOREIGN KEY REFERENCES DailyLotInspections(InspectionId), " +
                          "ImageUrl NVARCHAR(500) NOT NULL" +
                          ")";
            stmt.execute(sql2);
            System.out.println("Table DailyLotInspectionImages created.");
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}