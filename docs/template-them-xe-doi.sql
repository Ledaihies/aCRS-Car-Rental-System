/*
 * FORM MẪU: thêm 1 xe cùng model, cùng bãi với xe của một booking để test đổi xe khi giao (/staff/handover).
 * Cách dùng: chỉ sửa 5 dòng trong phần "ĐIỀN VÀO ĐÂY" rồi bấm Execute (F5) trong SSMS.
 * Script tự kiểm tra; sai điều kiện thì báo lỗi và KHÔNG thêm gì.
 */
USE CarRentalDB;
GO

-- ===================== ĐIỀN VÀO ĐÂY =====================
DECLARE @BookingCode VARCHAR(30)  = 'BK-DASH-04';   -- mã booking Confirmed định giao
DECLARE @BienSo      VARCHAR(20)  = '30A-888.01';   -- biển số mới, chưa có trong bảng Vehicles
DECLARE @MauXe       NVARCHAR(50) = N'Xanh';        -- màu xe (nhớ chữ N)
DECLARE @XangPhanTram INT         = 100;            -- 0..100
DECLARE @OdoCongThem INT          = 0;              -- ODO xe mới = ODO xe đã gán + số này
-- ========================================================

DECLARE @ModelId INT, @BaiXe NVARCHAR(100), @Odo INT, @TrangThaiBooking NVARCHAR(30);

SELECT @ModelId = v.ModelId, @BaiXe = v.ParkingLocation, @Odo = v.CurrentOdo, @TrangThaiBooking = b.BookingStatus
FROM Bookings b JOIN Vehicles v ON v.VehicleId = b.VehicleId
WHERE b.BookingCode = @BookingCode;

-- Kiểm tra trước khi thêm
IF @ModelId IS NULL
    BEGIN RAISERROR(N'Không tìm thấy booking %s.', 16, 1, @BookingCode); RETURN; END
IF @TrangThaiBooking <> N'Confirmed'
    BEGIN RAISERROR(N'Booking đang ở trạng thái %s, chỉ booking Confirmed mới giao xe được.', 16, 1, @TrangThaiBooking); RETURN; END
IF EXISTS (SELECT 1 FROM Vehicles WHERE LicensePlate = @BienSo)
    BEGIN RAISERROR(N'Biển số %s đã tồn tại. Đổi biển số khác.', 16, 1, @BienSo); RETURN; END
IF @XangPhanTram NOT BETWEEN 0 AND 100 OR @OdoCongThem < 0
    BEGIN RAISERROR(N'Xăng phải 0..100 và ODO cộng thêm không âm.', 16, 1); RETURN; END

-- Thêm xe
INSERT INTO Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation,
                      ChassisNumber, EngineNumber, InspectionDate)
VALUES (@ModelId, @BienSo, @MauXe, @Odo + @OdoCongThem, @XangPhanTram, N'Available', @BaiXe,
        'TEST-CH-' + REPLACE(REPLACE(@BienSo, '-', ''), '.', ''), 'TEST-EN-' + REPLACE(REPLACE(@BienSo, '-', ''), '.', ''), NULL);

PRINT N'Đã thêm xe ' + @BienSo + N' cho booking ' + @BookingCode;

-- Kết quả: danh sách xe sẽ hiện trong dropdown đổi xe của booking (cùng điều kiện với code)
DECLARE @XeDaGan INT, @Nhan DATETIME2, @Tra DATETIME2;
SELECT @XeDaGan = VehicleId, @Nhan = PickupDateTime, @Tra = ReturnDateTime FROM Bookings WHERE BookingCode = @BookingCode;

SELECT v.VehicleId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.ParkingLocation
FROM Vehicles v
WHERE v.ModelId = @ModelId AND v.VehicleStatus = 'Available' AND v.VehicleId <> @XeDaGan
  AND v.ParkingLocation = @BaiXe
  AND (v.InspectionDate IS NULL OR CAST(v.InspectionDate AS DATE) NOT BETWEEN CAST(@Nhan AS DATE) AND CAST(@Tra AS DATE))
  AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.ActualReturnDateTime IS NULL
        AND (b.BookingStatus = 'InProgress'
          OR ((b.BookingStatus = 'Confirmed' OR (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME()))
              AND b.PickupDateTime < @Tra AND b.ReturnDateTime > @Nhan)))
ORDER BY v.LicensePlate;
GO
