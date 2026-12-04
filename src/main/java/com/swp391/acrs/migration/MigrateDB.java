package com.swp391.acrs.migration;

import com.swp391.acrs.util.DBContext;
import java.sql.Connection;
import java.sql.Statement;

public class MigrateDB {
    public static void main(String[] args) {
        DBContext db = new DBContext();
        try (Connection con = db.getConnection(); Statement stmt = con.createStatement()) {
            
            // Add snapshot columns if they don't exist
            try {
                stmt.execute("ALTER TABLE Bookings ADD VehicleModelSnapshot NVARCHAR(150)");
                System.out.println("Added VehicleModelSnapshot");
            } catch (Exception e) { System.out.println("VehicleModelSnapshot already exists or error: " + e.getMessage()); }
            
            try {
                stmt.execute("ALTER TABLE Bookings ADD LicensePlateSnapshot VARCHAR(50)");
                System.out.println("Added LicensePlateSnapshot");
            } catch (Exception e) { System.out.println("LicensePlateSnapshot already exists or error: " + e.getMessage()); }

            // Backfill existing
            stmt.execute("UPDATE b SET b.VehicleModelSnapshot = vm.ModelName, b.LicensePlateSnapshot = v.LicensePlate FROM Bookings b JOIN Vehicles v ON b.VehicleId = v.VehicleId JOIN VehicleModels vm ON v.ModelId = vm.ModelId WHERE b.VehicleModelSnapshot IS NULL");
            System.out.println("Backfilled existing bookings");

            // Không dùng trigger: Bookings có trigger sẽ làm câu INSERT ... OUTPUT INSERTED.BookingId
            // (không có INTO) trong BookingDAO.createBooking bị lỗi. Snapshot được ghi trực tiếp bởi
            // BookingDAO / InspectionReportDAO. Xem docs/migration-iter2-booking-vehicle-snapshot.sql.
            try {
                stmt.execute("DROP TRIGGER IF EXISTS trg_SnapshotVehicleOnBooking");
                System.out.println("Removed trigger trg_SnapshotVehicleOnBooking (if existed)");
            } catch (Exception e) { System.out.println("Drop trigger error: " + e.getMessage()); }

            // Bổ sung các cột ngân hàng nhận hoàn cọc cho DepositSettlements (100% Cashless / Fintech Payout)
            try {
                stmt.execute("ALTER TABLE DepositSettlements ADD RefundBankName NVARCHAR(100) NULL");
                System.out.println("Added RefundBankName to DepositSettlements");
            } catch (Exception e) { System.out.println("RefundBankName already exists or error: " + e.getMessage()); }

            try {
                stmt.execute("ALTER TABLE DepositSettlements ADD RefundAccountNumber VARCHAR(50) NULL");
                System.out.println("Added RefundAccountNumber to DepositSettlements");
            } catch (Exception e) { System.out.println("RefundAccountNumber already exists or error: " + e.getMessage()); }

            try {
                stmt.execute("ALTER TABLE DepositSettlements ADD RefundAccountHolder NVARCHAR(100) NULL");
                System.out.println("Added RefundAccountHolder to DepositSettlements");
            } catch (Exception e) { System.out.println("RefundAccountHolder already exists or error: " + e.getMessage()); }

            try {
                stmt.execute("ALTER TABLE DepositSettlements ADD RefundTransactionRef VARCHAR(100) NULL");
                System.out.println("Added RefundTransactionRef to DepositSettlements");
            } catch (Exception e) { System.out.println("RefundTransactionRef already exists or error: " + e.getMessage()); }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}