/*
  DỮ LIỆU THỬ BỔ SUNG CHO MÀN GIAO XE (Staff)
  Chạy SAU car_rental_db.sql (có thể chạy cùng hoặc không cùng docs/test-data-staff.sql - hai file không đụng nhau).
  Chạy lại nhiều lần được: booking / xe / khách thử của file này sẽ bị xóa và tạo lại.

      sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\test-data-handover-extra.sql

  Đăng nhập Staff: staff1@carrental.vn

  GIAO ĐƯỢC (mỗi booking một xe riêng, giao xong cái này không chặn cái khác):
    BK-TEST-0201  VF e34    Mỹ Đình    hôm nay 09:00  khách mới Nguyễn Thử An
    BK-TEST-0202  VF 8 Plus Mỹ Đình    hôm nay 14:00  khách mới Trần Thử Bình
    BK-TEST-0203  Vios      Hoàn Kiếm  hôm nay 10:00  xe đang Reserved (luồng giữ xe)
    BK-TEST-0204  Mazda 3   Hoàn Kiếm  ngày mai 08:00
    BK-TEST-0205  Vios      Hoàn Kiếm  hôm nay 16:00  có xe Vios dự phòng 30A-209.99 cùng bãi -> thử đổi xe
  KHÔNG GIAO ĐƯỢC (thử thông báo lỗi):
    BK-TEST-0206  chưa thanh toán tiền cọc        -> "chưa thanh toán đủ tiền thuê và tiền cọc"
    BK-TEST-0207  xe đang Maintenance             -> "Xe chưa sẵn sàng hoặc đang bảo dưỡng"
    BK-TEST-0208  booking PendingPayment          -> "Chỉ tạo phiếu cho booking đã xác nhận"
*/
USE CarRentalDB;
GO

-- 1. Dọn dữ liệu của lần chạy trước
DECLARE @old TABLE (BookingId INT);
INSERT INTO @old SELECT BookingId FROM dbo.Bookings WHERE BookingCode LIKE 'BK-TEST-02__';
DELETE FROM dbo.InspectionImages WHERE InspectionId IN (SELECT InspectionId FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM @old));
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM @old);
DELETE FROM dbo.RentalContractEvidences WHERE BookingId IN (SELECT BookingId FROM @old);
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM @old);
DELETE FROM dbo.Bookings WHERE BookingId IN (SELECT BookingId FROM @old);

DELETE FROM dbo.VehicleImages WHERE VehicleId IN (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate LIKE '30A-20_.__');
DELETE FROM dbo.Vehicles WHERE LicensePlate LIKE '30A-20_.__';

DELETE FROM dbo.Users WHERE Email IN ('test.an@gmail.com', 'test.binh@gmail.com'); -- CustomerProfiles xóa theo (CASCADE)
GO

-- 2. Hai khách thử (để thử đối chiếu Tên / SĐT / CCCD khác nhau)
INSERT INTO dbo.Users (RoleId, FullName, Email, PhoneNumber, PasswordHash, IsEmailVerified, AccountStatus) VALUES
(4, N'Nguyễn Thử An',   'test.an@gmail.com',   '0911000201', '$2a$12$e8x5aN8qM5kM7r7/7oK8EeqUeU4O/eO9U5.1tV3iE8C3W5r8.8zW2', 1, N'Active'),
(4, N'Trần Thử Bình',   'test.binh@gmail.com', '0911000202', '$2a$12$e8x5aN8qM5kM7r7/7oK8EeqUeU4O/eO9U5.1tV3iE8C3W5r8.8zW2', 1, N'Active');
INSERT INTO dbo.CustomerProfiles (UserId, CitizenId)
SELECT UserId, CASE Email WHEN 'test.an@gmail.com' THEN '079200000201' ELSE '079200000202' END
FROM dbo.Users WHERE Email IN ('test.an@gmail.com', 'test.binh@gmail.com');
GO

-- 3. Xe thử riêng cho file này (biển 30A-20x.xx)
DECLARE @vfe34 INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'VinFast VF e34');
DECLARE @vf8   INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'VinFast VF 8 Plus');
DECLARE @vios  INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'Toyota Vios G');
DECLARE @mazda INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'Mazda 3 Premium');

INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation) VALUES
(@vfe34, '30A-201.01', N'Trắng Ngọc Trai', 15200, 88,  N'Available',   N'Bãi Xe Số 1 - Mỹ Đình'),
(@vf8,   '30A-202.02', N'Xanh Biển Sâu',   6400,  100, N'Available',   N'Bãi Xe Số 1 - Mỹ Đình'),
(@vios,  '30A-203.03', N'Bạc',             41000, 75,  N'Reserved',    N'Bãi Xe Số 2 - Hoàn Kiếm'),
(@mazda, '30A-204.04', N'Đỏ Pha Lê',       27500, 90,  N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm'),
(@vios,  '30A-205.05', N'Trắng',           52300, 60,  N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm'),
(@vios,  '30A-209.99', N'Đen',             18800, 100, N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm'), -- xe dự phòng, không gắn booking
(@mazda, '30A-206.06', N'Xám',             33000, 80,  N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm'),
(@vfe34, '30A-207.07', N'Vàng',            22000, 50,  N'Maintenance', N'Bãi Xe Số 1 - Mỹ Đình'),
(@vf8,   '30A-208.08', N'Trắng',           9100,  100, N'Available',   N'Bãi Xe Số 1 - Mỹ Đình');
GO

-- 4. Booking thử
DECLARE @d0 DATETIME2 = CAST(CAST(SYSDATETIME() AS date) AS DATETIME2); -- 00:00 hôm nay
DECLARE @an   INT = (SELECT cp.CustomerId FROM dbo.CustomerProfiles cp JOIN dbo.Users u ON u.UserId = cp.UserId WHERE u.Email = 'test.an@gmail.com');
DECLARE @binh INT = (SELECT cp.CustomerId FROM dbo.CustomerProfiles cp JOIN dbo.Users u ON u.UserId = cp.UserId WHERE u.Email = 'test.binh@gmail.com');
DECLARE @k1   INT = (SELECT cp.CustomerId FROM dbo.CustomerProfiles cp JOIN dbo.Users u ON u.UserId = cp.UserId WHERE u.Email = 'khachhang1@gmail.com');
DECLARE @k2   INT = (SELECT cp.CustomerId FROM dbo.CustomerProfiles cp JOIN dbo.Users u ON u.UserId = cp.UserId WHERE u.Email = 'quan.do@gmail.com');

INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, PickupLocation, ReturnLocation,
                          DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus, PaymentHoldExpiresAt)
SELECT x.Code, x.Cust, v.VehicleId, m.PolicyId, x.Pickup, x.Ret, v.ParkingLocation, v.ParkingLocation,
       0, x.Rental, p.DepositAmount, x.Rental, x.Status, DATEADD(HOUR, -20, @d0)
FROM (VALUES
    ('BK-TEST-0201', @an,   '30A-201.01', DATEADD(HOUR,  9, @d0), DATEADD(HOUR,  9, DATEADD(DAY, 2, @d0)), 1600000.00, N'Confirmed'),
    ('BK-TEST-0202', @binh, '30A-202.02', DATEADD(HOUR, 14, @d0), DATEADD(HOUR, 14, DATEADD(DAY, 3, @d0)), 4800000.00, N'Confirmed'),
    ('BK-TEST-0203', @k1,   '30A-203.03', DATEADD(HOUR, 10, @d0), DATEADD(HOUR, 18, DATEADD(DAY, 1, @d0)), 1400000.00, N'Confirmed'),
    ('BK-TEST-0204', @k2,   '30A-204.04', DATEADD(HOUR, 32, @d0), DATEADD(HOUR, 32, DATEADD(DAY, 2, @d0)), 1800000.00, N'Confirmed'),
    ('BK-TEST-0205', @an,   '30A-205.05', DATEADD(HOUR, 16, @d0), DATEADD(HOUR, 16, DATEADD(DAY, 1, @d0)),  700000.00, N'Confirmed'),
    ('BK-TEST-0206', @binh, '30A-206.06', DATEADD(HOUR, 11, @d0), DATEADD(HOUR, 11, DATEADD(DAY, 1, @d0)),  900000.00, N'Confirmed'),
    ('BK-TEST-0207', @k1,   '30A-207.07', DATEADD(HOUR, 13, @d0), DATEADD(HOUR, 13, DATEADD(DAY, 1, @d0)),  800000.00, N'Confirmed'),
    ('BK-TEST-0208', @k2,   '30A-208.08', DATEADD(HOUR, 15, @d0), DATEADD(HOUR, 15, DATEADD(DAY, 2, @d0)), 3200000.00, N'PendingPayment')
) x(Code, Cust, Plate, Pickup, Ret, Rental, Status)
JOIN dbo.Vehicles v ON v.LicensePlate = x.Plate
JOIN dbo.VehicleModels m ON m.ModelId = v.ModelId
JOIN dbo.RentalPolicies p ON p.PolicyId = m.PolicyId;

-- Thanh toán đủ tiền thuê + cọc cho 0201-0205 và 0207; 0206 chỉ trả tiền thuê; 0208 chưa trả gì
INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode)
SELECT b.BookingId, CONCAT('TEST_', b.BookingCode, '_', t.Kind), N'VNPay', t.Kind,
       CASE WHEN t.Kind = N'Deposit_Pay' THEN b.DepositAmount ELSE b.TotalAmount END, N'Success', 'NCB'
FROM dbo.Bookings b CROSS JOIN (VALUES (N'Deposit_Pay'), (N'Full_Pay')) t(Kind)
WHERE b.BookingCode IN ('BK-TEST-0201', 'BK-TEST-0202', 'BK-TEST-0203', 'BK-TEST-0204', 'BK-TEST-0205', 'BK-TEST-0207')
   OR (b.BookingCode = 'BK-TEST-0206' AND t.Kind = N'Full_Pay');
GO

SELECT b.BookingId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.PickupLocation, v.LicensePlate, v.VehicleStatus
FROM dbo.Bookings b JOIN dbo.Vehicles v ON v.VehicleId = b.VehicleId
WHERE b.BookingCode LIKE 'BK-TEST-02__' ORDER BY b.BookingCode;
