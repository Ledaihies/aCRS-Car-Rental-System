USE [CarRentalDB];
GO
SET XACT_ABORT ON;
BEGIN TRAN;

-- 1. Lấy ra CustomerId
DECLARE @CustomerId INT;
SELECT TOP 1 @CustomerId = CustomerId FROM CustomerProfiles;

-- 2. Lấy ra Policy mặc định đầu tiên
DECLARE @PolicyId INT;
SELECT TOP 1 @PolicyId = PolicyId FROM RentalPolicies;

-- 3. Đảm bảo có ít nhất 2 xe Available để test
UPDATE Vehicles SET VehicleStatus = 'Available' WHERE VehicleStatus IN ('Reserved', 'Rented', 'Booked');

DECLARE @VehicleId_ForHandover INT;
DECLARE @VehicleId_ForReturn INT;

SELECT TOP 1 @VehicleId_ForHandover = VehicleId FROM Vehicles WHERE VehicleStatus = 'Available' ORDER BY VehicleId ASC;
SELECT TOP 1 @VehicleId_ForReturn = VehicleId FROM Vehicles WHERE VehicleStatus = 'Available' AND VehicleId != @VehicleId_ForHandover ORDER BY VehicleId DESC;

-- 4. Tạo dữ liệu 1: ĐƠN CHỜ GIAO XE (BookingStatus = 'Confirmed')
INSERT INTO Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, 
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, 
    BookingStatus, PaymentHoldExpiresAt, CreatedAt
) VALUES (
    'BK-HANDOVER-01', @CustomerId, @VehicleId_ForHandover, @PolicyId, DATEADD(day, 1, GETDATE()), DATEADD(day, 3, GETDATE()), 
    N'Tại cửa hàng', N'Tại cửa hàng', 0, 3000000, 15000000, 18000000, 
    'Confirmed', DATEADD(day, 5, GETDATE()), GETDATE()
);

-- Cập nhật xe này thành 'Reserved'
UPDATE Vehicles SET VehicleStatus = 'Reserved' WHERE VehicleId = @VehicleId_ForHandover;

-- 5. Tạo dữ liệu 2: ĐƠN ĐANG THUÊ, CHỜ TRẢ XE (BookingStatus = 'InProgress')
DECLARE @RentedBookingId INT;

INSERT INTO Bookings (
    BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, 
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, 
    BookingStatus, PaymentHoldExpiresAt, CreatedAt
) VALUES (
    'BK-RETURN-02', @CustomerId, @VehicleId_ForReturn, @PolicyId, DATEADD(day, -2, GETDATE()), DATEADD(day, 1, GETDATE()), 
    N'Tại cửa hàng', N'Tại cửa hàng', 0, 5000000, 15000000, 20000000, 
    'InProgress', DATEADD(day, 5, GETDATE()), DATEADD(day, -5, GETDATE())
);
SET @RentedBookingId = SCOPE_IDENTITY();

-- Cập nhật xe này thành 'Rented'
UPDATE Vehicles SET VehicleStatus = 'Rented' WHERE VehicleId = @VehicleId_ForReturn;

-- 6. Tạo dữ liệu 3: SỰ CỐ HƯ HỎNG CHỜ MANAGER DUYỆT (Gắn vào đơn InProgress)
INSERT INTO IncidentDamageCases (
    BookingId, IncidentType, Description, IncidentDateTime, 
    Status, EstimatedRepairCost, ApprovedRepairCost
) VALUES (
    @RentedBookingId, 'Collision', N'Khách hàng lùi xe làm móp cản sau và xước sơn.', GETDATE(), 
    'Pending', 2500000, 0
);

COMMIT TRAN;
PRINT N'✅ Đã tạo thành công dữ liệu DEMO: 1 đơn chờ giao (BK-HANDOVER-01), 1 đơn chờ trả (BK-RETURN-02) và 1 báo cáo sự cố!';
GO
