package com.swp391.acrs.migration;

import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

public class UpdateVehicleSpecs {
    public static void main(String[] args) {
        DBContext db = new DBContext();
        try (Connection conn = db.getConnection()) {
            System.out.println("Connected to Database!");

            // 1. Get all vehicles
            List<Integer> vehicleIds = new ArrayList<>();
            List<String> plates = new ArrayList<>();
            try (Statement st = conn.createStatement();
                 ResultSet rs = st.executeQuery("SELECT VehicleId, LicensePlate FROM Vehicles ORDER BY VehicleId ASC")) {
                while (rs.next()) {
                    vehicleIds.add(rs.getInt("VehicleId"));
                    plates.add(rs.getString("LicensePlate"));
                }
            }

            System.out.println("Found " + vehicleIds.size() + " vehicles.");

            // Mẫu số khung (VIN - 17 ký tự tiêu chuẩn quốc tế) và số máy riêng biệt cho từng xe
            String[] chassisPrefixes = {
                "VF8A2B1C3D4E5",
                "VF9F6G7H8J9K1",
                "VF5L2M3N4P5R6",
                "VF6S7T8U9V1W2",
                "WBA3A5C50DF23",
                "WDD2050401F88",
                "JTEBU5JR9K501",
                "KMHD84LF7JU29",
                "1FMCU0G92KUC4",
                "SALWR2V44KA88",
                "WP0AB2A99LS10",
                "WAUZZZ4G8EN05"
            };

            String[] enginePrefixes = {
                "EM-VF8-98",
                "EM-VF9-10",
                "EM-VF5-44",
                "EM-VF6-77",
                "B48B20O1-",
                "M264-920-",
                "2GR-FKS-8",
                "G4FJ-902-",
                "EB-20T-66",
                "AJ133-77-",
                "DGR-400-1",
                "EA888-33-"
            };

            // Ngày đăng kiểm khác nhau (từ tháng 05/2026 đến tháng 12/2027)
            String[] inspectionDates = {
                "2026-11-15",
                "2026-12-20",
                "2027-01-10",
                "2027-03-25",
                "2027-05-18",
                "2027-07-30",
                "2027-08-22",
                "2027-10-05",
                "2027-11-28",
                "2027-12-15",
                "2028-01-20",
                "2028-02-14"
            };

            String updateSql = "UPDATE Vehicles SET ChassisNumber = ?, EngineNumber = ?, InspectionDate = ? WHERE VehicleId = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                for (int i = 0; i < vehicleIds.size(); i++) {
                    int vId = vehicleIds.get(i);
                    String plate = plates.get(i);
                    
                    // Format chassis: prefix + 4 digits
                    String chassis = (i < chassisPrefixes.length ? chassisPrefixes[i] : "VIN" + (1000 + i)) + String.format("%04d", 1000 + vId * 7);
                    // Format engine: prefix + 5 digits
                    String engine = (i < enginePrefixes.length ? enginePrefixes[i] : "ENG" + vId) + String.format("%05d", 20000 + vId * 13);
                    // Format date
                    String dateStr = i < inspectionDates.length ? inspectionDates[i] : "2027-06-15";

                    ps.setString(1, chassis);
                    ps.setString(2, engine);
                    ps.setDate(3, java.sql.Date.valueOf(dateStr));
                    ps.setInt(4, vId);

                    ps.executeUpdate();
                    System.out.println("Updated VehicleId=" + vId + " (" + plate + ") -> Chassis=" + chassis + ", Engine=" + engine + ", InspectionDate=" + dateStr);
                }
            }

            System.out.println("ALL VEHICLES UPDATED SUCCESSFULLY!");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
