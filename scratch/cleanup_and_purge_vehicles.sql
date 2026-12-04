-- =========================================================================
-- CLEANUP & PURGE VEHICLES WITHOUT IMAGES & ESTABLISH CLEAN DEMO STATES
-- =========================================================================
SET NOCOUNT ON;
BEGIN TRANSACTION;

PRINT N'--> BƯỚC 1: XÓA CÁC BẢNG CON CỦA XE KHÔNG CÓ ẢNH VÀ DUMMY BOOKINGS...';

-- Danh sách ID xe không có ảnh
DECLARE @NoImgVehicles TABLE (VehicleId INT);
INSERT INTO @NoImgVehicles (VehicleId)
SELECT VehicleId FROM dbo.Vehicles
WHERE VehicleId NOT IN (SELECT VehicleId FROM dbo.VehicleImages);

-- Danh sách Booking gắn với xe không có ảnh
DECLARE @NoImgBookings TABLE (BookingId INT);
INSERT INTO @NoImgBookings (BookingId)
SELECT BookingId FROM dbo.Bookings
WHERE VehicleId IN (SELECT VehicleId FROM @NoImgVehicles)
   OR BookingCode LIKE 'BK-TEST-020%'
   OR BookingCode LIKE 'BK-DASH-%';

-- 1.1 Xóa InspectionImages
DELETE ii
FROM dbo.InspectionImages ii
JOIN dbo.InspectionReports ir ON ii.InspectionId = ir.InspectionId
WHERE ir.VehicleId IN (SELECT VehicleId FROM @NoImgVehicles)
   OR ir.BookingId IN (SELECT BookingId FROM @NoImgBookings);

-- 1.2 Xóa InspectionReports
DELETE FROM dbo.InspectionReports
WHERE VehicleId IN (SELECT VehicleId FROM @NoImgVehicles)
   OR BookingId IN (SELECT BookingId FROM @NoImgBookings);

-- 1.3 Xóa IncidentImages & IncidentDamageCases
DELETE ii
FROM dbo.IncidentImages ii
JOIN dbo.IncidentDamageCases idc ON ii.CaseId = idc.CaseId
WHERE idc.BookingId IN (SELECT BookingId FROM @NoImgBookings);

DELETE FROM dbo.IncidentDamageCases
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

-- 1.4 Xóa TripReviews & RentalExtensions & RentalContractEvidences
DELETE FROM dbo.TripReviews
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

DELETE FROM dbo.RentalExtensions
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

DELETE FROM dbo.RentalContractEvidences
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

-- 1.5 Xóa ExtraCharges, DepositSettlements, PaymentTransactions
DELETE FROM dbo.ExtraCharges
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

DELETE FROM dbo.DepositSettlements
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

DELETE FROM dbo.PaymentTransactions
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

-- 1.6 Xóa Bookings
DELETE FROM dbo.Bookings
WHERE BookingId IN (SELECT BookingId FROM @NoImgBookings);

-- 1.7 Xóa VehicleMaintenances & DailyLotInspections của xe không có ảnh
DELETE FROM dbo.VehicleMaintenances
WHERE VehicleId IN (SELECT VehicleId FROM @NoImgVehicles);

DELETE FROM dbo.DailyLotInspections
WHERE VehicleId IN (SELECT VehicleId FROM @NoImgVehicles);

-- 1.8 XÓA CHÍNH THỨC CÁC XE KHÔNG CÓ ẢNH
DELETE FROM dbo.Vehicles
WHERE VehicleId IN (SELECT VehicleId FROM @NoImgVehicles);

PRINT N'--> Đã xóa thành công toàn bộ xe không có ảnh và các dữ liệu rác liên quan.';

-- =========================================================================
PRINT N'--> BƯỚC 2: DỌN DẸP HỢP ĐỒNG TEST CŨ TRÊN CÁC XE CÒN LẠI...';

-- Đóng các booking test cũ đang treo trên xe 5, 7, 39 để xe sẵn sàng
UPDATE dbo.Bookings
SET BookingStatus = 'Cancelled'
WHERE BookingId = 11; -- BK-TEST-GIAO cũ

UPDATE dbo.Bookings
SET BookingStatus = 'Completed',
    ActualReturnDateTime = COALESCE(ActualReturnDateTime, ReturnDateTime)
WHERE BookingId IN (12, 20, 48); -- Các booking cũ trên xe 7, 5, 39

-- Khôi phục trạng thái xe 5, 7, 39 về Available
UPDATE dbo.Vehicles
SET VehicleStatus = 'Available'
WHERE VehicleId IN (5, 7, 39);

-- =========================================================================
PRINT N'--> BƯỚC 3: TẠO 4 XE CHUẨN ĐẦY ĐỦ ẢNH THẬT CHO MODEL 1, 2, 3, 4...';

-- Xóa nếu trước đó đã có plate trùng
DELETE FROM dbo.VehicleImages WHERE VehicleId IN (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate IN ('30K-123.45', '30K-678.90', '30H-999.11', '30G-555.22'));
DELETE FROM dbo.Vehicles WHERE LicensePlate IN ('30K-123.45', '30K-678.90', '30H-999.11', '30G-555.22');

-- Xe Model 1: VinFast VF e34
INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation, CreatedAt, InspectionDate, ChassisNumber, EngineNumber)
VALUES (1, '30K-123.45', N'Xanh dương', 8500, 95, 'Cleaning', N'Bãi xe trung tâm', '2026-09-01', '2026-10-01', 'VF34-2023-00123', 'ENG-VF34-9901');
DECLARE @VF34_Id INT = SCOPE_IDENTITY();

INSERT INTO dbo.VehicleImages (VehicleId, ImageUrl, IsPrimary) VALUES
(@VF34_Id, '/assets/images/cars/vfe34_1.png', 1),
(@VF34_Id, '/assets/images/cars/vfe34_2.jpg', 0),
(@VF34_Id, '/assets/images/cars/vfe34_3.jpg', 0),
(@VF34_Id, '/assets/images/cars/vfe34_4.jpg', 0);

-- Xe Model 2: VinFast VF 8 Plus
INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation, CreatedAt, InspectionDate, ChassisNumber, EngineNumber)
VALUES (2, '30K-678.90', N'Đỏ', 12450, 85, 'Rented', N'Bãi xe trung tâm', '2026-09-01', '2026-10-01', 'VF8-2024-00678', 'ENG-VF8-8812');
DECLARE @VF8_Id INT = SCOPE_IDENTITY();

INSERT INTO dbo.VehicleImages (VehicleId, ImageUrl, IsPrimary) VALUES
(@VF8_Id, '/assets/images/cars/vf8_1.jpg', 1),
(@VF8_Id, '/assets/images/cars/vf8_2.jpg', 0),
(@VF8_Id, '/assets/images/cars/vf8_3.jpg', 0);

-- Xe Model 3: Toyota Vios G
INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation, CreatedAt, InspectionDate, ChassisNumber, EngineNumber)
VALUES (3, '30H-999.11', N'Bạc', 9200, 100, 'Available', N'Bãi xe trung tâm', '2026-09-01', '2026-10-01', 'VIOS-2023-00999', 'ENG-VIOS-7734');
DECLARE @Vios_Id INT = SCOPE_IDENTITY();

INSERT INTO dbo.VehicleImages (VehicleId, ImageUrl, IsPrimary) VALUES
(@Vios_Id, '/assets/images/cars/vios_1.jpg', 1),
(@Vios_Id, '/assets/images/cars/vios_2.jpg', 0),
(@Vios_Id, '/assets/images/cars/vios_3.jpg', 0),
(@Vios_Id, '/assets/images/cars/vios_4.jpg', 0);

-- Xe Model 4: Mazda 3 Premium (ODO 20.500 km để test bảo dưỡng chu kỳ 10.000 km)
INSERT INTO dbo.Vehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation, CreatedAt, InspectionDate, ChassisNumber, EngineNumber)
VALUES (4, '30G-555.22', N'Đỏ Pha Lê', 20500, 90, 'Available', N'Bãi xe trung tâm', '2026-09-01', '2026-10-01', 'MZ3-2023-00555', 'ENG-MZ3-4421');
DECLARE @Mazda_Id INT = SCOPE_IDENTITY();

INSERT INTO dbo.VehicleImages (VehicleId, ImageUrl, IsPrimary) VALUES
(@Mazda_Id, '/assets/images/cars/mazda3_1.jpg', 1),
(@Mazda_Id, '/assets/images/cars/mazda3_2.jpg', 0),
(@Mazda_Id, '/assets/images/cars/mazda3_3.jpg', 0),
(@Mazda_Id, '/assets/images/cars/mazda3_4.jpg', 0);

PRINT N'--> Đã tạo 4 xe chuẩn với 15 bức ảnh sắc nét trên ổ đĩa.';

-- =========================================================================
PRINT N'--> BƯỚC 4: THIẾT LẬP 3 KỊCH BẢN TEST CHUẨN SẠCH CHO USER...';

-- 4.1 TEST GIAO XE: Booking 'BK-TEST-GIAOXE' trạng thái Confirmed trên Toyota Vios G (30H-999.11)
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-GIAOXE');
DELETE FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-GIAOXE';

INSERT INTO dbo.Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId,
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime,
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount,
    BookingStatus, CreatedAt, VehicleModelSnapshot, LicensePlateSnapshot
) VALUES (
    'BK-TEST-GIAOXE', 4, @Vios_Id, 1,
    DATEADD(hour, 1, SYSDATETIME()), DATEADD(day, 2, SYSDATETIME()), NULL, NULL,
    N'Bãi xe trung tâm', N'Bãi xe trung tâm', 0, 1600000, 5000000, 6600000,
    'Confirmed', SYSDATETIME(), N'Toyota Vios G', '30H-999.11'
);
DECLARE @BkGiao INT = SCOPE_IDENTITY();

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate)
VALUES
(@BkGiao, 'TXN-RENTAL-GIAO', 'VietQR', 'RentalPayment', 1600000, 'Success', 'MB', SYSDATETIME()),
(@BkGiao, 'TXN-DEPOSIT-GIAO', 'VietQR', 'DepositPayment', 5000000, 'Success', 'MB', SYSDATETIME());

-- 4.2 TEST TRẢ XE: Booking 'BK-TEST-TRAXE' trạng thái InProgress trên VinFast VF 8 Plus (30K-678.90)
DELETE FROM dbo.InspectionImages WHERE InspectionId IN (SELECT InspectionId FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE'));
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE');
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE');
DELETE FROM dbo.DepositSettlements WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE');
DELETE FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE';

INSERT INTO dbo.Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId,
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime,
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount,
    BookingStatus, CreatedAt, VehicleModelSnapshot, LicensePlateSnapshot
) VALUES (
    'BK-TEST-TRAXE', 4, @VF8_Id, 3,
    DATEADD(day, -2, SYSDATETIME()), DATEADD(hour, 2, SYSDATETIME()), DATEADD(day, -2, SYSDATETIME()), NULL,
    N'Bãi xe trung tâm', N'Bãi xe trung tâm', 0, 3000000, 10000000, 13000000,
    'InProgress', DATEADD(day, -2, SYSDATETIME()), N'VinFast VF 8 Plus', '30K-678.90'
);
DECLARE @BkTra INT = SCOPE_IDENTITY();

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate)
VALUES
(@BkTra, 'TXN-RENTAL-TRA', 'VietQR', 'RentalPayment', 3000000, 'Success', 'MB', DATEADD(day, -2, SYSDATETIME())),
(@BkTra, 'TXN-DEPOSIT-TRA', 'VietQR', 'DepositPayment', 10000000, 'Success', 'MB', DATEADD(day, -2, SYSDATETIME()));

-- Biên bản giao xe lúc nhận xe
INSERT INTO dbo.InspectionReports (BookingId, VehicleId, StaffId, InspectionType, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, InspectedAt)
VALUES (@BkTra, @VF8_Id, 3, 'PreHandover', 12100, 100, N'Xe nguyên bản, sạch bóng, không vết xước', N'Nội thất sạch sẽ', DATEADD(day, -2, SYSDATETIME()));

-- 4.3 TEST QUYẾT TOÁN CỌC & HOÀN TIỀN CỦA QUẢN LÝ: Booking 'BK-TEST-QUYETTOAN' trên VinFast VF e34 (30K-123.45)
DELETE FROM dbo.InspectionImages WHERE InspectionId IN (SELECT InspectionId FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN'));
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN');
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN');
DELETE FROM dbo.DepositSettlements WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN');
DELETE FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN';

INSERT INTO dbo.Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId,
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime,
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount,
    BookingStatus, CreatedAt, VehicleModelSnapshot, LicensePlateSnapshot
) VALUES (
    'BK-TEST-QUYETTOAN', 4, @VF34_Id, 3,
    DATEADD(day, -3, SYSDATETIME()), DATEADD(day, -1, SYSDATETIME()), DATEADD(day, -3, SYSDATETIME()), DATEADD(day, -1, SYSDATETIME()),
    N'Bãi xe trung tâm', N'Bãi xe trung tâm', 0, 1800000, 5000000, 6800000,
    'InProgress', DATEADD(day, -3, SYSDATETIME()), N'VinFast VF e34', '30K-123.45'
);
DECLARE @BkQuyetToan INT = SCOPE_IDENTITY();

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate)
VALUES
(@BkQuyetToan, 'TXN-RENTAL-QT', 'VietQR', 'RentalPayment', 1800000, 'Success', 'MB', DATEADD(day, -3, SYSDATETIME())),
(@BkQuyetToan, 'TXN-DEPOSIT-QT', 'VietQR', 'DepositPayment', 5000000, 'Success', 'MB', DATEADD(day, -3, SYSDATETIME()));

INSERT INTO dbo.InspectionReports (BookingId, VehicleId, StaffId, InspectionType, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, InspectedAt)
VALUES
(@BkQuyetToan, @VF34_Id, 3, 'PreHandover', 8000, 100, N'Xe sạch đẹp', N'Nội thất tốt', DATEADD(day, -3, SYSDATETIME())),
(@BkQuyetToan, @VF34_Id, 3, 'Return', 8500, 95, N'Xe trả đạt chuẩn kiểm tra', N'Sạch sẽ, bàn giao đủ phụ kiện', DATEADD(day, -1, SYSDATETIME()));

INSERT INTO dbo.DepositSettlements (
    BookingId, ProcessedByStaffId, ApprovedByManagerId, InitialDeposit, DeductedCharges, DeductedDamage, DeductedTrafficFine, RefundAmount,
    HoldUntilDate, TrafficFineChecked, TrafficFineDetails, SettlementStatus, StaffSettledAt
) VALUES (
    @BkQuyetToan, 3, NULL, 5000000, 0, 0, 0, 5000000,
    SYSDATETIME(), 1, N'Xe trả kiểm tra đạt chuẩn. Staff đã nghiệm thu trả xe, chờ Quản lý duyệt hoàn cọc.', 'StaffSettled', DATEADD(day, -1, SYSDATETIME())
);

PRINT N'--> Đã thiết lập 3 kịch bản: Giao xe, Trả xe và Quyết toán cọc.';

-- =========================================================================
PRINT N'--> BƯỚC 5: PHÂN CÔNG BÃI XE CHO TOÀN BỘ STAFF (STAFF 1, 2, 3)...';
IF NOT EXISTS (SELECT 1 FROM dbo.StaffStationAssignments WHERE StaffUserId = 4)
BEGIN
    INSERT INTO dbo.StaffStationAssignments (StaffUserId, StationName, AssignedByManagerId, AssignedAt)
    VALUES (4, N'Bãi xe trung tâm', 2, SYSDATETIME());
END

-- =========================================================================
PRINT N'--> BƯỚC 6: THIẾT LẬP DỮ LIỆU CHĂM SÓC XE LƯU BÃI (IDLE FLEET CARE)...';
DELETE FROM dbo.DailyLotInspections WHERE InspectedAt >= DATEADD(day, -30, SYSDATETIME());

-- Fortuner 30M-55555: 8 ngày chưa kiểm tra (Cần kiểm tra >= 7 ngày)
INSERT INTO dbo.DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt)
VALUES (9, 3, 0, 100, N'Bình thường', N'Sạch sẽ', N'Lưu bãi định kỳ', DATEADD(day, -8, SYSDATETIME()));

-- Camry HEV 30H-24953: 15 ngày chưa kiểm tra (Khẩn cấp > 14 ngày)
INSERT INTO dbo.DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt)
VALUES (13, 3, 0, 100, N'Bám bụi', N'Sạch sẽ', N'Lưu bãi lâu ngày, cần nổ máy sạc bình 12V', DATEADD(day, -15, SYSDATETIME()));

-- Tất cả các xe Available khác: vừa kiểm tra 6 tiếng trước (Mới về bãi < 7 ngày)
INSERT INTO dbo.DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt)
SELECT v.VehicleId, 3, v.CurrentOdo, v.CurrentFuelPercent, N'Tốt', N'Sạch', N'Xe sẵn sàng phục vụ', DATEADD(hour, -6, SYSDATETIME())
FROM dbo.Vehicles v
WHERE v.VehicleId NOT IN (9, 13) AND v.VehicleStatus = 'Available';

-- =========================================================================
COMMIT TRANSACTION;
PRINT N'--> TOÀN BỘ DỮ LIỆU ĐÃ ĐƯỢC LÀM SẠCH VÀ CHUẨN HÓA THÀNH CÔNG 100%!';
