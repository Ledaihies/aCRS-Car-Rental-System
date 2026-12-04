-- =========================================================================
-- SEED CLEAN DEMO BOOKINGS & IDLE FLEET DATA
-- =========================================================================
SET NOCOUNT ON;
BEGIN TRANSACTION;

-- Lấy ID của 4 xe mới
DECLARE @VF34_Id INT = (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate = '30K-123.45');
DECLARE @VF8_Id INT  = (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate = '30K-678.90');
DECLARE @Vios_Id INT = (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate = '30H-999.11');
DECLARE @Mazda_Id INT = (SELECT VehicleId FROM dbo.Vehicles WHERE LicensePlate = '30G-555.22');

PRINT N'ID xe VF e34: ' + CAST(@VF34_Id AS NVARCHAR(10));
PRINT N'ID xe VF 8: ' + CAST(@VF8_Id AS NVARCHAR(10));
PRINT N'ID xe Vios: ' + CAST(@Vios_Id AS NVARCHAR(10));
PRINT N'ID xe Mazda 3: ' + CAST(@Mazda_Id AS NVARCHAR(10));

-- =========================================================================
-- 1. BOOKING GIAO XE: BK-TEST-GIAOXE (Confirmed)
-- =========================================================================
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-GIAOXE');
DELETE FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-GIAOXE';

INSERT INTO dbo.Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId,
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime,
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount,
    BookingStatus, PaymentHoldExpiresAt, CreatedAt, VehicleModelSnapshot, LicensePlateSnapshot
) VALUES (
    'BK-TEST-GIAOXE', 4, @Vios_Id, 1,
    DATEADD(hour, 1, SYSDATETIME()), DATEADD(day, 2, SYSDATETIME()), NULL, NULL,
    N'Bãi xe trung tâm', N'Bãi xe trung tâm', 0, 1600000, 5000000, 6600000,
    'Confirmed', DATEADD(hour, 24, SYSDATETIME()), SYSDATETIME(), N'Toyota Vios G', '30H-999.11'
);
DECLARE @BkGiao INT = SCOPE_IDENTITY();

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate)
VALUES
(@BkGiao, 'TXN-RENTAL-GIAO', 'VietQR', 'Full_Pay', 1600000, 'Success', 'MB', SYSDATETIME()),
(@BkGiao, 'TXN-DEPOSIT-GIAO', 'VietQR', 'Deposit_Pay', 5000000, 'Success', 'MB', SYSDATETIME());

-- Cập nhật trạng thái xe Vios về Available
UPDATE dbo.Vehicles SET VehicleStatus = 'Available' WHERE VehicleId = @Vios_Id;

-- =========================================================================
-- 2. BOOKING TRẢ XE: BK-TEST-TRAXE (InProgress)
-- =========================================================================
DELETE FROM dbo.InspectionImages WHERE InspectionId IN (SELECT InspectionId FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE'));
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE');
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE');
DELETE FROM dbo.DepositSettlements WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE');
DELETE FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-TRAXE';

INSERT INTO dbo.Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId,
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime,
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount,
    BookingStatus, PaymentHoldExpiresAt, CreatedAt, VehicleModelSnapshot, LicensePlateSnapshot
) VALUES (
    'BK-TEST-TRAXE', 4, @VF8_Id, 3,
    DATEADD(day, -2, SYSDATETIME()), DATEADD(hour, 2, SYSDATETIME()), DATEADD(day, -2, SYSDATETIME()), NULL,
    N'Bãi xe trung tâm', N'Bãi xe trung tâm', 0, 3000000, 10000000, 13000000,
    'InProgress', DATEADD(hour, 24, SYSDATETIME()), DATEADD(day, -2, SYSDATETIME()), N'VinFast VF 8 Plus', '30K-678.90'
);
DECLARE @BkTra INT = SCOPE_IDENTITY();

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate)
VALUES
(@BkTra, 'TXN-RENTAL-TRA', 'VietQR', 'Full_Pay', 3000000, 'Success', 'MB', DATEADD(day, -2, SYSDATETIME())),
(@BkTra, 'TXN-DEPOSIT-TRA', 'VietQR', 'Deposit_Pay', 10000000, 'Success', 'MB', DATEADD(day, -2, SYSDATETIME()));

INSERT INTO dbo.InspectionReports (BookingId, VehicleId, StaffId, InspectionType, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, InspectedAt)
VALUES (@BkTra, @VF8_Id, 3, 'PreHandover', 12100, 100, N'Xe nguyên bản, sạch bóng, không vết xước', N'Nội thất sạch sẽ', DATEADD(day, -2, SYSDATETIME()));

-- Cập nhật xe VF 8 về Rented
UPDATE dbo.Vehicles SET VehicleStatus = 'Rented' WHERE VehicleId = @VF8_Id;

-- =========================================================================
-- 3. BOOKING QUYẾT TOÁN CỌC (MANAGER): BK-TEST-QUYETTOAN (StaffSettled)
-- =========================================================================
DELETE FROM dbo.InspectionImages WHERE InspectionId IN (SELECT InspectionId FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN'));
DELETE FROM dbo.InspectionReports WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN');
DELETE FROM dbo.PaymentTransactions WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN');
DELETE FROM dbo.DepositSettlements WHERE BookingId IN (SELECT BookingId FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN');
DELETE FROM dbo.Bookings WHERE BookingCode = 'BK-TEST-QUYETTOAN';

INSERT INTO dbo.Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId,
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime,
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount,
    BookingStatus, PaymentHoldExpiresAt, CreatedAt, VehicleModelSnapshot, LicensePlateSnapshot
) VALUES (
    'BK-TEST-QUYETTOAN', 4, @VF34_Id, 3,
    DATEADD(day, -3, SYSDATETIME()), DATEADD(day, -1, SYSDATETIME()), DATEADD(day, -3, SYSDATETIME()), DATEADD(day, -1, SYSDATETIME()),
    N'Bãi xe trung tâm', N'Bãi xe trung tâm', 0, 1800000, 5000000, 6800000,
    'InProgress', DATEADD(hour, 24, SYSDATETIME()), DATEADD(day, -3, SYSDATETIME()), N'VinFast VF e34', '30K-123.45'
);
DECLARE @BkQuyetToan INT = SCOPE_IDENTITY();

INSERT INTO dbo.PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate)
VALUES
(@BkQuyetToan, 'TXN-RENTAL-QT', 'VietQR', 'Full_Pay', 1800000, 'Success', 'MB', DATEADD(day, -3, SYSDATETIME())),
(@BkQuyetToan, 'TXN-DEPOSIT-QT', 'VietQR', 'Deposit_Pay', 5000000, 'Success', 'MB', DATEADD(day, -3, SYSDATETIME()));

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

-- Xe VF e34 đang trong giai đoạn dọn rửa Cleaning
UPDATE dbo.Vehicles SET VehicleStatus = 'Cleaning' WHERE VehicleId = @VF34_Id;

-- =========================================================================
-- 4. DỮ LIỆU CHĂM SÓC XE LƯU BÃI (IDLE FLEET CARE)
-- =========================================================================
DELETE FROM dbo.DailyLotInspectionImages;
DELETE FROM dbo.DailyLotInspections;

-- Fortuner 30M-55555: 8 ngày chưa kiểm tra (Cần kiểm tra >= 7 ngày)
INSERT INTO dbo.DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt)
VALUES (9, 3, 0, 100, N'Bình thường', N'Sạch sẽ', N'Lưu bãi định kỳ', DATEADD(day, -8, SYSDATETIME()));

-- Camry HEV 30H-24953: 15 ngày chưa kiểm tra (Khẩn cấp > 14 ngày)
INSERT INTO dbo.DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt)
VALUES (13, 3, 0, 100, N'Bám bụi', N'Sạch sẽ', N'Lưu bãi lâu ngày, cần nổ máy sạc bình 12V', DATEADD(day, -15, SYSDATETIME()));

-- Các xe Available khác: vừa chăm sóc 6 tiếng trước (Mới về bãi < 7 ngày)
INSERT INTO dbo.DailyLotInspections (VehicleId, StaffId, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, IssuesNoted, InspectedAt)
SELECT v.VehicleId, 3, v.CurrentOdo, v.CurrentFuelPercent, N'Tốt', N'Sạch', N'Xe sẵn sàng phục vụ', DATEADD(hour, -6, SYSDATETIME())
FROM dbo.Vehicles v
WHERE v.VehicleId NOT IN (9, 13) AND v.VehicleStatus = 'Available';

-- Phân công bãi xe cho Staff 2
IF NOT EXISTS (SELECT 1 FROM dbo.StaffStationAssignments WHERE StaffUserId = 4)
BEGIN
    INSERT INTO dbo.StaffStationAssignments (StaffUserId, StationName, AssignedByManagerId, AssignedAt)
    VALUES (4, N'Bãi xe trung tâm', 2, SYSDATETIME());
END

COMMIT TRANSACTION;
PRINT N'--> KHỞI TẠO CÁC KỊCH BẢN TEST THÀNH CÔNG RỰC RỠ 100%!';
