/*
 * Iter2 - Snapshot thông tin xe trên Booking (dùng bởi /staff/bookings - BookingSearchDAO
 * và trang hợp đồng admin - AdminContractDAO). Thiếu 2 cột này thì /staff/bookings trả 503.
 * Chạy script này một lần trên DB đã tạo từ car_rental_db.sql cũ. An toàn khi chạy lại.
 *
 * Snapshot được ghi trực tiếp bởi BookingDAO.createBooking và khi Staff đổi xe lúc giao
 * (InspectionReportDAO). KHÔNG dùng trigger: bảng Bookings có trigger sẽ làm câu
 * INSERT ... OUTPUT INSERTED.BookingId (không có INTO) của BookingDAO bị lỗi.
 */
IF COL_LENGTH('dbo.Bookings', 'VehicleModelSnapshot') IS NULL
    ALTER TABLE dbo.Bookings ADD VehicleModelSnapshot NVARCHAR(150) NULL;
GO

IF COL_LENGTH('dbo.Bookings', 'LicensePlateSnapshot') IS NULL
    ALTER TABLE dbo.Bookings ADD LicensePlateSnapshot VARCHAR(50) NULL;
GO

-- Gỡ trigger cũ nếu đã từng chạy MigrateDB.java (trigger này làm hỏng chức năng đặt xe).
DROP TRIGGER IF EXISTS dbo.trg_SnapshotVehicleOnBooking;
GO

-- Điền snapshot cho các booking đã có.
UPDATE b
SET b.VehicleModelSnapshot = vm.ModelName,
    b.LicensePlateSnapshot = v.LicensePlate
FROM dbo.Bookings b
JOIN dbo.Vehicles v ON b.VehicleId = v.VehicleId
JOIN dbo.VehicleModels vm ON v.ModelId = vm.ModelId
WHERE b.VehicleModelSnapshot IS NULL OR b.LicensePlateSnapshot IS NULL;
GO
