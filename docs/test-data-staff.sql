/*
  DỮ LIỆU THỬ CHO LUỒNG STAFF (tra cứu → kiểm tra + giao xe gộp một màn)
  Chỉ chạy trên database local SAU KHI đã chạy car_rental_db.sql. Không đưa vào file seed chung của nhóm.
  Chạy lại nhiều lần được: booking thử và xe thử cũ sẽ bị xóa và tạo lại.

  QUAN TRỌNG - BẢNG MÃ:
  File này chứa tiếng Việt (UTF-8). Khi nạp bằng sqlcmd phải thêm cờ -f 65001, ví dụ:
      sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\test-data-staff.sql
  Nếu quên -f 65001, tên địa điểm / màu xe sẽ bị lỗi font (mojibake).
  Đăng nhập bằng tài khoản Staff: staff1@carrental.vn / 123456
*/
USE CarRentalDB;
GO

-- 1. Xóa booking thử của lần chạy trước (kèm biên bản, ảnh, hồ sơ, thanh toán)
DECLARE @old TABLE (BookingId INT);
INSERT INTO @old SELECT BookingId FROM dbo.Bookings WHERE BookingCode IN ('BK-TEST-0101', 'BK-TEST-0102', 'BK-TEST-0103');
DELETE FROM dbo.InspectionImages WHERE InspectionId IN (SELECT InspectionId FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM @old));
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM @old);
DELETE FROM dbo.RentalContractEvidences WHERE BookingId IN (SELECT BookingId FROM @old);
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM @old);
DELETE FROM dbo.Bookings WHERE BookingId IN (SELECT BookingId FROM @old);
GO

-- 2. Xe thử để KIỂM TRA DROPDOWN "Chọn biển số xe thực tế giao".
--    Tạo thêm xe CÙNG MODEL, CÙNG BÃI với xe của booking thử, đang Available.
--    Xóa xe thử cũ trước (đã chắc chắn không còn booking thử tham chiếu ở bước 1).
DELETE FROM dbo.VehicleImages WHERE VehicleId IN (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate IN ('30K-111.11', '30G-222.22'));
DELETE FROM dbo.Vehicles WHERE LicensePlate IN ('30K-111.11', '30G-222.22');

INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation) VALUES
((SELECT ModelId FROM dbo.Vehicles WHERE LicensePlate = '30K-123.45'), '30K-111.11', N'Trắng Ngọc Trai', 9000,  100, N'Available', N'Bãi Xe Số 1 - Mỹ Đình'),
((SELECT ModelId FROM dbo.Vehicles WHERE LicensePlate = '30G-555.22'), '30G-222.22', N'Đỏ Pha Lê',      18000, 90,  N'Available', N'Bãi Xe Số 2 - Hoàn Kiếm');

-- Trả các xe của booking thử về trạng thái sẵn sàng
UPDATE dbo.Vehicles SET VehicleStatus = N'Available' WHERE LicensePlate IN ('30K-123.45', '30G-555.22');
GO

-- 3. Ba booking Confirmed, nhận xe hôm nay, đã thanh toán đủ tiền thuê + cọc
DECLARE @today DATETIME2 = DATEADD(HOUR, 17, CAST(CAST(SYSDATETIME() AS date) AS DATETIME2));
DECLARE @v1 INT = (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate = '30K-123.45');
DECLARE @v2 INT = (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate = '30G-555.22');

INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, PickupLocation, ReturnLocation,
                          DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus, PaymentHoldExpiresAt)
VALUES
('BK-TEST-0101', 1, @v1, 3, @today, DATEADD(DAY, 2, @today), N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình',
 0, 3000000.00, 8000000.00, 3000000.00, N'Confirmed', DATEADD(HOUR, -20, @today)),
('BK-TEST-0102', 2, @v2, 1, DATEADD(HOUR, 1, @today), DATEADD(DAY, 1, @today), N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm',
 0, 1200000.00, 5000000.00, 1200000.00, N'Confirmed', DATEADD(HOUR, -20, @today)),
('BK-TEST-0103', 1, @v1, 3, DATEADD(DAY, 3, @today), DATEADD(DAY, 5, @today), N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình',
 0, 3000000.00, 8000000.00, 3000000.00, N'Confirmed', DATEADD(HOUR, -20, @today));

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode)
SELECT b.BookingId, CONCAT('TEST_', b.BookingCode, '_', t.Kind), N'VNPay', t.Kind,
       CASE WHEN t.Kind = N'Deposit_Pay' THEN b.DepositAmount ELSE b.TotalAmount END, N'Success', 'NCB'
FROM dbo.Bookings b CROSS JOIN (VALUES (N'Deposit_Pay'), (N'Full_Pay')) t(Kind)
WHERE b.BookingCode IN ('BK-TEST-0101', 'BK-TEST-0102', 'BK-TEST-0103');
GO

SELECT BookingId, BookingCode, BookingStatus, PickupDateTime, PickupLocation FROM dbo.Bookings WHERE BookingCode LIKE 'BK-TEST-%' ORDER BY BookingId;
