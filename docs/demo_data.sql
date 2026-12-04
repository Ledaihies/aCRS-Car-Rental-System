-- ============================================================================
-- SCRIPT TẠO DỮ LIỆU DEMO: GIAO XE, TRẢ XE, SỰ CỐ, QUYẾT TOÁN
-- ============================================================================

USE CarRentalDB;
GO

-- 1. Lấy thông tin ID ngẫu nhiên đang có sẵn trong DB để liên kết
DECLARE @BookingId INT = (SELECT TOP 1 BookingId FROM Bookings ORDER BY CreatedAt DESC);
DECLARE @VehicleId INT = (SELECT TOP 1 VehicleId FROM Bookings WHERE BookingId = @BookingId);
DECLARE @StaffId INT = (SELECT TOP 1 UserId FROM Users WHERE RoleId = (SELECT TOP 1 RoleId FROM Roles WHERE RoleName = 'STAFF'));
DECLARE @ManagerId INT = (SELECT TOP 1 UserId FROM Users WHERE RoleId = (SELECT TOP 1 RoleId FROM Roles WHERE RoleName = 'MANAGER'));

-- Kiểm tra xem có Booking nào chưa
IF @BookingId IS NULL
BEGIN
    PRINT N'Lỗi: Chưa có Booking (Đơn đặt xe) nào trong hệ thống! Vui lòng tạo 1 booking trước.';
    RETURN;
END

-- 2. Thêm dữ liệu Biên bản GIAO XE (DELIVERY)
INSERT INTO InspectionReports (BookingId, VehicleId, StaffId, InspectionType, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, ExistingDamage, CustomerSignature, InspectedAt)
VALUES (@BookingId, @VehicleId, @StaffId, 'PreHandover', 15000, 100, N'Xe sạch, tình trạng tốt', N'Nội thất sạch sẽ, không mùi', N'Không có vết xước', 'signed_delivery.png', GETDATE());
PRINT N'Đã thêm dữ liệu Giao Xe (PreHandover)';

-- 3. Thêm dữ liệu Biên bản TRẢ XE (RETURN)
INSERT INTO InspectionReports (BookingId, VehicleId, StaffId, InspectionType, OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, ExistingDamage, CustomerSignature, InspectedAt)
VALUES (@BookingId, @VehicleId, @StaffId, 'Return', 15300, 80, N'Bụi bẩn nhẹ', N'Bình thường', N'Trầy xước nhẹ ở cản trước (phát sinh mới)', 'signed_return.png', DATEADD(hour, 48, GETDATE()));
PRINT N'Đã thêm dữ liệu Trả Xe (Return)';

-- 4. Thêm dữ liệu SỰ CỐ (INCIDENT)
INSERT INTO IncidentDamageCases (BookingId, ApprovedByManagerId, IncidentType, Description, IncidentDateTime, Status, EstimatedRepairCost, ApprovedRepairCost, ManagerNote)
VALUES (@BookingId, @ManagerId, 'Scratch', N'Khách hàng báo quẹt nhẹ cản trước khi de xe', DATEADD(hour, 24, GETDATE()), 'ManagerApproved', 500000.00, 450000.00, N'Quản lý đã duyệt phí đền bù 450,000 VNĐ');
PRINT N'Đã thêm dữ liệu Sự cố (INCIDENT)';

-- 5. Thêm dữ liệu QUYẾT TOÁN HỢP ĐỒNG (SETTLEMENT)
-- Giả sử cọc ban đầu là 5,000,000 VNĐ. Khấu trừ 450,000 VNĐ do sự cố. Trả lại 4,550,000 VNĐ.
INSERT INTO DepositSettlements (BookingId, ProcessedByStaffId, ApprovedByManagerId, InitialDeposit, DeductedCharges, DeductedDamage, DeductedTrafficFine, RefundAmount, HoldUntilDate, TrafficFineChecked, TrafficFineDetails, SettlementStatus, StaffSettledAt, ManagerRefundedAt)
VALUES (@BookingId, @StaffId, @ManagerId, 5000000.00, 0, 450000.00, 0, 4550000.00, DATEADD(day, 30, GETDATE()), 0, NULL, 'RefundedByManager', DATEADD(hour, 49, GETDATE()), DATEADD(hour, 50, GETDATE()));
PRINT N'Đã thêm dữ liệu Quyết toán hợp đồng (SETTLEMENT)';
GO
