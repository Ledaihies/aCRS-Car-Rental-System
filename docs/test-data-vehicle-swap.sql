/*
 * Dữ liệu test đổi xe khi giao (UC31/32, /staff/handover).
 * Thêm xe cùng model, cùng bãi với xe đã gán của các booking Confirmed để dropdown "Biển số xe thực tế giao" có lựa chọn.
 *   - BK-DASH-02 (Toyota Vios G): bãi của xe đã gán chưa có Vios nào khác đang rảnh -> thêm 30A-999.01, 30A-999.02.
 *   - BK-DASH-01 (VinFast VF 8 Plus, xe đang Reserved): đã có sẵn xe cùng model; dùng để demo nhả xe cũ Reserved -> Available.
 * ModelId và ParkingLocation lấy từ xe của booking nên không lệch dấu tiếng Việt. Chạy lại nhiều lần không thêm trùng.
 *
 * Yêu cầu: đã chạy docs/migration-vehicle-specs-and-incident-resolution.sql (cột Vehicles.InspectionDate).
 *   sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\test-data-vehicle-swap.sql
 */
USE CarRentalDB;
GO

INSERT INTO Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation)
SELECT v.ModelId, x.Plate, x.Color, v.CurrentOdo, 100, N'Available', v.ParkingLocation
FROM Bookings b
JOIN Vehicles v ON v.VehicleId = b.VehicleId
CROSS JOIN (VALUES ('30A-999.01', N'Trắng'), ('30A-999.02', N'Đen')) x(Plate, Color)
WHERE b.BookingCode = 'BK-DASH-02'
  AND NOT EXISTS (SELECT 1 FROM Vehicles e WHERE e.LicensePlate = x.Plate);
GO

-- Kiểm tra: các xe có thể chọn khi giao BK-DASH-02
SELECT v.VehicleId, v.LicensePlate, v.Color, v.VehicleStatus, v.ParkingLocation
FROM Bookings b
JOIN Vehicles bv ON bv.VehicleId = b.VehicleId
JOIN Vehicles v ON v.ModelId = bv.ModelId AND v.ParkingLocation = bv.ParkingLocation AND v.VehicleId <> bv.VehicleId
WHERE b.BookingCode = 'BK-DASH-02' AND v.VehicleStatus = N'Available';
GO
