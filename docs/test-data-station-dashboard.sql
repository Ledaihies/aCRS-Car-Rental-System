/*
  DỮ LIỆU THỬ CHO UC65 - STAFF STATION DASHBOARD (/staff/dashboard)
  Chạy SAU car_rental_db.sql và các migration trong docs/ (migration-iter2-*.sql).
  Mọi ngày giờ tính theo HÔM NAY lúc chạy script -> hôm nào cần test thì chạy lại.
  Chạy lại nhiều lần được: booking BK-DASH-%, xe 30A-659.%, khách dash.*@gmail.com sẽ bị xóa và tạo lại.

      sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\test-data-station-dashboard.sql

  Đăng nhập Staff: staff1@carrental.vn (chưa phân trạm -> thấy tất cả các bãi)

  CẦN BÀN GIAO (hiện trên dashboard):
    BK-DASH-01  Mỹ Đình    hôm nay 08:00   chưa lập phiếu kiểm tra xe
    BK-DASH-02  Mỹ Đình    hôm nay 15:00   đã có phiếu kiểm tra xe (PreHandover)
    BK-DASH-03  Hoàn Kiếm  hôm qua 10:00   khách chưa đến nhận -> nhãn "Trễ hẹn"
  CẦN NHẬN TRẢ (hiện trên dashboard, bấm "Nhận trả xe" sang module Trả xe):
    BK-DASH-05  Mỹ Đình    hạn trả hôm nay 17:00
    BK-DASH-06  Hoàn Kiếm  hạn trả hôm qua 18:00 -> nhãn "Quá hạn trả"
  XE NHÀN RỖI (hiện trên dashboard):
    30A-659.01  Mỹ Đình    không có lịch thuê -> "Chưa có lịch"
    30A-659.04  Hoàn Kiếm  có lịch thuê ngày mai (BK-DASH-04) -> hiện giờ nhận kế tiếp
  KHÔNG ĐƯỢC HIỆN (đối chứng):
    BK-DASH-04  nhận xe ngày mai                                  -> không nằm trong "Cần bàn giao"
    BK-DASH-07  đang thuê, hạn trả 2 ngày nữa                     -> không nằm trong "Cần nhận trả"
    BK-DASH-08  hạn trả hôm nay nhưng đã có biên bản trả xe       -> đang chờ Manager, không nằm trong "Cần nhận trả"
    30A-659.09  xe Maintenance                                     -> không phải xe nhàn rỗi
    30A-659.02 / .03 / .05..08 có booking trong hôm nay            -> không phải xe nhàn rỗi

  THỬ PHẠM VI TRẠM: bỏ comment khối 6 cuối file để chỉ phân staff1 vào bãi Mỹ Đình,
  rồi ĐĂNG XUẤT / ĐĂNG NHẬP LẠI (trạm được nạp lúc đăng nhập). Dashboard khi đó chỉ còn
  BK-DASH-01, 02, 05 và xe 30A-659.01.
*/
USE CarRentalDB;
GO

-- 1. Dọn dữ liệu của lần chạy trước
DECLARE @old TABLE (BookingId INT);
INSERT INTO @old SELECT BookingId FROM dbo.Bookings WHERE BookingCode LIKE 'BK-DASH-%';
-- DB từng chạy bản xác minh khách Iter2 (đã bỏ) còn bảng CustomerVerifications, không xóa theo booking -> dọn trước.
IF OBJECT_ID(N'dbo.CustomerVerifications') IS NOT NULL
    EXEC (N'DELETE FROM dbo.CustomerVerifications WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode LIKE ''BK-DASH-%'')');
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM @old); -- InspectionImages xóa theo (CASCADE)
DELETE FROM dbo.Bookings WHERE BookingId IN (SELECT BookingId FROM @old);          -- thanh toán, quyết toán, sự cố... xóa theo (CASCADE)
DELETE FROM dbo.Vehicles WHERE LicensePlate LIKE '30A-659.__';
DELETE FROM dbo.Users WHERE Email IN ('dash.cuong@gmail.com', 'dash.dung@gmail.com'); -- CustomerProfiles xóa theo (CASCADE)
GO

-- 2. Khách thử
INSERT INTO dbo.Users (RoleId, FullName, Email, PhoneNumber, PasswordHash, IsEmailVerified, AccountStatus) VALUES
(4, N'Lê Thử Cường', 'dash.cuong@gmail.com', '0911000651', '$2a$12$e8x5aN8qM5kM7r7/7oK8EeqUeU4O/eO9U5.1tV3iE8C3W5r8.8zW2', 1, N'Active'),
(4, N'Phạm Thử Dung', 'dash.dung@gmail.com', '0911000652', '$2a$12$e8x5aN8qM5kM7r7/7oK8EeqUeU4O/eO9U5.1tV3iE8C3W5r8.8zW2', 1, N'Active');
INSERT INTO dbo.CustomerProfiles (UserId, CitizenId)
SELECT UserId, CASE Email WHEN 'dash.cuong@gmail.com' THEN '079200000651' ELSE '079200000652' END
FROM dbo.Users WHERE Email IN ('dash.cuong@gmail.com', 'dash.dung@gmail.com');
GO

-- 3. Xe thử (biển 30A-659.xx)
DECLARE @vfe34 INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'VinFast VF e34');
DECLARE @vf8   INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'VinFast VF 8 Plus');
DECLARE @vios  INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'Toyota Vios G');
DECLARE @mazda INT = (SELECT ModelId FROM dbo.VehicleModels WHERE ModelName = N'Mazda 3 Premium');

INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation) VALUES
(@vfe34, '30A-659.01', N'Trắng',     12000, 95,  N'Available',   N'Bãi Xe Số 1 - Mỹ Đình'),   -- nhàn rỗi
(@vf8,   '30A-659.02', N'Đen',       8000,  100, N'Reserved',    N'Bãi Xe Số 1 - Mỹ Đình'),   -- BK-DASH-01
(@vios,  '30A-659.03', N'Bạc',       35000, 80,  N'Available',   N'Bãi Xe Số 1 - Mỹ Đình'),   -- BK-DASH-02
(@mazda, '30A-659.04', N'Đỏ',        21000, 90,  N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm'), -- BK-DASH-04 (ngày mai) -> nhàn rỗi hôm nay
(@vios,  '30A-659.05', N'Trắng',     47000, 70,  N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm'), -- BK-DASH-03 (trễ hẹn)
(@vfe34, '30A-659.06', N'Xanh',      18000, 60,  N'Rented',      N'Bãi Xe Số 1 - Mỹ Đình'),   -- BK-DASH-05
(@mazda, '30A-659.07', N'Xám',       29000, 55,  N'Rented',      N'Bãi Xe Số 2 - Hoàn Kiếm'), -- BK-DASH-06
(@vf8,   '30A-659.08', N'Trắng',     5000,  85,  N'Rented',      N'Bãi Xe Số 1 - Mỹ Đình'),   -- BK-DASH-07
(@vios,  '30A-659.09', N'Đen',       52000, 40,  N'Maintenance', N'Bãi Xe Số 2 - Hoàn Kiếm'), -- không nhàn rỗi
(@vfe34, '30A-659.10', N'Vàng',      23000, 75,  N'Rented',      N'Bãi Xe Số 2 - Hoàn Kiếm'); -- BK-DASH-08
GO

-- 4. Booking thử
DECLARE @d0 DATETIME2 = CAST(CAST(SYSDATETIME() AS date) AS DATETIME2); -- 00:00 hôm nay
DECLARE @cuong INT = (SELECT cp.CustomerId FROM dbo.CustomerProfiles cp JOIN dbo.Users u ON u.UserId = cp.UserId WHERE u.Email = 'dash.cuong@gmail.com');
DECLARE @dung  INT = (SELECT cp.CustomerId FROM dbo.CustomerProfiles cp JOIN dbo.Users u ON u.UserId = cp.UserId WHERE u.Email = 'dash.dung@gmail.com');

INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, ActualPickupDateTime,
                          PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus,
                          PaymentHoldExpiresAt, VehicleModelSnapshot, LicensePlateSnapshot)
SELECT x.Code, x.Cust, v.VehicleId, m.PolicyId, x.Pickup, x.Ret,
       CASE WHEN x.Status = N'InProgress' THEN x.Pickup END,
       v.ParkingLocation, v.ParkingLocation, 0, x.Rental, p.DepositAmount, x.Rental, x.Status,
       DATEADD(DAY, -3, @d0), m.ModelName, v.LicensePlate
FROM (VALUES
    ('BK-DASH-01', @cuong, '30A-659.02', DATEADD(HOUR,   8, @d0), DATEADD(HOUR,  8, DATEADD(DAY,  2, @d0)), 3200000.00, N'Confirmed'),
    ('BK-DASH-02', @dung,  '30A-659.03', DATEADD(HOUR,  15, @d0), DATEADD(HOUR, 15, DATEADD(DAY,  1, @d0)),  700000.00, N'Confirmed'),
    ('BK-DASH-03', @cuong, '30A-659.05', DATEADD(HOUR, -14, @d0), DATEADD(HOUR, 10, DATEADD(DAY,  1, @d0)), 1400000.00, N'Confirmed'),
    ('BK-DASH-04', @dung,  '30A-659.04', DATEADD(HOUR,  33, @d0), DATEADD(HOUR,  9, DATEADD(DAY,  3, @d0)), 1800000.00, N'Confirmed'),
    ('BK-DASH-05', @dung,  '30A-659.06', DATEADD(HOUR,   9, DATEADD(DAY, -2, @d0)), DATEADD(HOUR, 17, @d0), 1600000.00, N'InProgress'),
    ('BK-DASH-06', @cuong, '30A-659.07', DATEADD(HOUR,   8, DATEADD(DAY, -3, @d0)), DATEADD(HOUR, -6, @d0), 2700000.00, N'InProgress'),
    ('BK-DASH-07', @dung,  '30A-659.08', DATEADD(HOUR,  10, DATEADD(DAY, -1, @d0)), DATEADD(HOUR, 10, DATEADD(DAY, 2, @d0)), 4800000.00, N'InProgress'),
    ('BK-DASH-08', @cuong, '30A-659.10', DATEADD(HOUR,   8, DATEADD(DAY, -1, @d0)), DATEADD(HOUR,  8, @d0),  800000.00, N'InProgress')
) x(Code, Cust, Plate, Pickup, Ret, Rental, Status)
JOIN dbo.Vehicles v ON v.LicensePlate = x.Plate
JOIN dbo.VehicleModels m ON m.ModelId = v.ModelId
JOIN dbo.RentalPolicies p ON p.PolicyId = m.PolicyId;

-- Thanh toán đủ tiền thuê + cọc cho mọi booking thử
INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode)
SELECT b.BookingId, CONCAT('TEST_', b.BookingCode, '_', t.Kind), N'VNPay', t.Kind,
       CASE WHEN t.Kind = N'Deposit_Pay' THEN b.DepositAmount ELSE b.TotalAmount END, N'Success', 'NCB'
FROM dbo.Bookings b CROSS JOIN (VALUES (N'Deposit_Pay'), (N'Full_Pay')) t(Kind)
WHERE b.BookingCode LIKE 'BK-DASH-%';
GO

-- 5. Biên bản kiểm tra: PreHandover cho 02 (đã kiểm tra trước khi giao) và các đơn đang thuê; Return cho 08 (đã nhận trả)
DECLARE @staff INT = (SELECT UserId FROM dbo.Users WHERE Email = 'staff1@carrental.vn');
INSERT INTO dbo.InspectionReports (BookingId, VehicleId, StaffId, InspectionType, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, ExistingDamage, InspectedAt)
SELECT b.BookingId, b.VehicleId, @staff, t.Kind, v.CurrentOdo, v.CurrentFuelPercent, N'Bình thường', N'Sạch sẽ', N'Không',
       CASE WHEN t.Kind = N'Return' THEN DATEADD(HOUR, -1, SYSDATETIME()) WHEN b.BookingStatus = N'Confirmed' THEN DATEADD(HOUR, -1, SYSDATETIME()) ELSE b.PickupDateTime END
FROM dbo.Bookings b
JOIN dbo.Vehicles v ON v.VehicleId = b.VehicleId
JOIN (VALUES ('BK-DASH-02', N'PreHandover'), ('BK-DASH-05', N'PreHandover'), ('BK-DASH-06', N'PreHandover'),
             ('BK-DASH-07', N'PreHandover'), ('BK-DASH-08', N'PreHandover'), ('BK-DASH-08', N'Return')) t(Code, Kind)
  ON t.Code = b.BookingCode;
GO

-- 6. (Tùy chọn) Thử phạm vi trạm: chỉ phân staff1 vào bãi Mỹ Đình. Muốn bỏ phân công thì chạy dòng DELETE.
-- DELETE FROM dbo.StaffStationAssignments WHERE StaffUserId = (SELECT UserId FROM dbo.Users WHERE Email = 'staff1@carrental.vn');
-- INSERT INTO dbo.StaffStationAssignments (StaffUserId, StationName)
-- SELECT UserId, N'Bãi Xe Số 1 - Mỹ Đình' FROM dbo.Users WHERE Email = 'staff1@carrental.vn';
-- GO

SELECT b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.PickupLocation, v.LicensePlate, v.VehicleStatus,
       (SELECT STRING_AGG(InspectionType, ',') FROM dbo.InspectionReports ir WHERE ir.BookingId = b.BookingId) AS Inspections
FROM dbo.Bookings b JOIN dbo.Vehicles v ON v.VehicleId = b.VehicleId
WHERE b.BookingCode LIKE 'BK-DASH-%' ORDER BY b.BookingCode;
