/*
 * ============================================================================
 * SCRIPT NẠP DỮ LIỆU DEMO BẢO VỆ ITER 2 - VŨ ĐỨC LỰC (HE186800)
 * ============================================================================
 * Mục đích:
 * 1. Đảm bảo có sẵn 1 xe sắp đến hạn bảo dưỡng (<= 500 km) để hiển thị trên Dashboard & Quản lý bảo dưỡng.
 * 2. Đảm bảo có dữ liệu phân công trạm cho Staff (BR-67).
 * 3. Đảm bảo biểu đồ doanh thu 6 tháng trên Dashboard có đầy đủ số liệu đẹp mắt.
 * 4. Tạo sẵn dữ liệu chuẩn bị cho các ca demo thành công và chặn lỗi nghiệp vụ (BR-64, BR-71, BR-72).
 *
 * Cách chạy:
 *   sqlcmd -S localhost,1433 -U sa -P 123456 -C -d CarRentalDB -f 65001 -i docs\seed-demo-iter2.sql
 * Hoặc mở file này trong SQL Server Management Studio (SSMS) và nhấn F5 (Execute).
 * ============================================================================
 */

USE CarRentalDB;
GO

PRINT N'==> Bắt đầu nạp dữ liệu chuẩn bị demo Iter 2...';
GO

-- 1. TẠO DỮ LIỆU XE SẮP ĐẾN HẠN BẢO DƯỠNG (<= 500 KM)
-- Xe 4 (Mazda 3, 30G-555.22, CurrentOdo = 21000): Tạo lịch bảo dưỡng đã hoàn thành với NextDueOdo = 21200 km (còn 200 km)
IF NOT EXISTS (SELECT 1 FROM dbo.VehicleMaintenances WHERE VehicleId = 4 AND Status = 'Completed')
BEGIN
    INSERT INTO dbo.VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status)
    VALUES (4, N'Bảo dưỡng định kỳ 15.000 km (thay dầu, lọc gió động cơ)', 15000, 1500000.00, '2026-08-10', 21200, N'Completed');
    PRINT N'[1/5] Đã tạo lịch bảo dưỡng cũ cho xe 30G-555.22 (Còn 200 km tới hạn).';
END
ELSE
BEGIN
    UPDATE dbo.VehicleMaintenances 
    SET NextDueOdo = 21200 
    WHERE MaintenanceId = (SELECT TOP 1 MaintenanceId FROM dbo.VehicleMaintenances WHERE VehicleId = 4 AND Status = 'Completed');
    PRINT N'[1/5] Đã cập nhật NextDueOdo = 21200 cho xe 30G-555.22.';
END
GO

-- Đảm bảo xe 4 ở trạng thái Available để sẵn sàng lên lịch bảo dưỡng
UPDATE dbo.Vehicles SET VehicleStatus = N'Available', CurrentOdo = 21000 WHERE VehicleId = 4;
GO

-- 1B. TẠO DỮ LIỆU XE ĐẾN HẠN BẢO DƯỠNG THEO CHU KỲ 6 THÁNG (KỂ CẢ KHI CHƯA HẾT SỐ KM ODO)
-- Xe 30K-678.90 (VinFast VF 8 Plus, VehicleId = 2, CurrentOdo = 8200 km, NextDueOdo = 13200 km - Còn 5000 km ODO)
-- Lần bảo dưỡng trước hoàn tất: 2026-05-15 (Gần 6 tháng trước) -> Mốc 6 tháng tiếp theo: 2026-11-15 (Còn 10 ngày)
IF NOT EXISTS (SELECT 1 FROM dbo.VehicleMaintenances WHERE VehicleId = 2 AND Status = 'Completed')
BEGIN
    INSERT INTO dbo.VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status)
    VALUES (2, N'Định kỳ: Thay dầu cầu, kiểm tra pin và cập nhật phần mềm', 8200, 2200000.00, '2026-05-15', 13200, N'Completed');
    PRINT N'[1B/5] Đã tạo lịch sử bảo dưỡng 6 tháng trước cho xe 30K-678.90 (Mốc 6T: 15/11/2026, còn 10 ngày).';
END
ELSE
BEGIN
    UPDATE dbo.VehicleMaintenances 
    SET ServiceDate = '2026-05-15', NextDueOdo = 13200, OdoAtService = 8200
    WHERE MaintenanceId = (SELECT TOP 1 MaintenanceId FROM dbo.VehicleMaintenances WHERE VehicleId = 2 AND Status = 'Completed');
    PRINT N'[1B/5] Đã cập nhật mốc 6 tháng cho xe 30K-678.90.';
END
GO

-- 2. PHÂN CÔNG TRẠM BÃI XE CHO STAFF (BR-67)
-- Staff 1 (UserId 3): Bãi Xe Số 1 - Mỹ Đình (Ca sáng)
-- Staff 2 (UserId 4): Bãi Xe Số 2 - Hoàn Kiếm (Ca tối)
IF NOT EXISTS (SELECT 1 FROM dbo.StaffStationAssignments WHERE StaffUserId = 3 AND StationName = N'Bãi Xe Số 1 - Mỹ Đình')
BEGIN
    INSERT INTO dbo.StaffStationAssignments (StaffUserId, StationName, AssignedByManagerId)
    VALUES (3, N'Bãi Xe Số 1 - Mỹ Đình', 2);
    PRINT N'[2/5] Đã phân công Staff 1 phụ trách Bãi Xe Số 1 - Mỹ Đình.';
END

IF NOT EXISTS (SELECT 1 FROM dbo.StaffStationAssignments WHERE StaffUserId = 4 AND StationName = N'Bãi Xe Số 2 - Hoàn Kiếm')
BEGIN
    INSERT INTO dbo.StaffStationAssignments (StaffUserId, StationName, AssignedByManagerId)
    VALUES (4, N'Bãi Xe Số 2 - Hoàn Kiếm', 2);
    PRINT N'[2/5] Đã phân công Staff 2 phụ trách Bãi Xe Số 2 - Hoàn Kiếm.';
END
GO

-- Cập nhật ca làm việc chuẩn cho 2 nhân viên
UPDATE dbo.Users SET WorkShift = N'Ca sáng' WHERE UserId = 3;
UPDATE dbo.Users SET WorkShift = N'Ca tối' WHERE UserId = 4;
GO

-- 3. BỔ SUNG DOANH THU CÁC THÁNG CHO BIỂU ĐỒ 6 THÁNG DASHBOARD
-- Tháng 6, 7, 8 năm 2026 nếu chưa có đơn hoàn tất thì thêm đơn mẫu
IF NOT EXISTS (SELECT 1 FROM dbo.Bookings WHERE BookingStatus = 'Completed' AND MONTH(PickupDateTime) = 6 AND YEAR(PickupDateTime) = 2026)
BEGIN
    INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime, PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus, PaymentHoldExpiresAt, CreatedAt)
    VALUES ('BK-HIST-06', 1, 1, 3, '2026-06-10 08:00:00', '2026-06-13 18:00:00', '2026-06-10 08:10:00', '2026-06-13 17:50:00', N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 3200000.00, 8000000.00, 11200000.00, N'Completed', '2026-06-08 10:15:00', '2026-06-08 10:00:00');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Bookings WHERE BookingStatus = 'Completed' AND MONTH(PickupDateTime) = 7 AND YEAR(PickupDateTime) = 2026)
BEGIN
    INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime, PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus, PaymentHoldExpiresAt, CreatedAt)
    VALUES ('BK-HIST-07', 2, 4, 1, '2026-07-15 09:00:00', '2026-07-18 18:00:00', '2026-07-15 09:10:00', '2026-07-18 18:00:00', N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 4500000.00, 5000000.00, 9500000.00, N'Completed', '2026-07-12 14:15:00', '2026-07-12 14:00:00');
END

IF NOT EXISTS (SELECT 1 FROM dbo.Bookings WHERE BookingStatus = 'Completed' AND MONTH(PickupDateTime) = 8 AND YEAR(PickupDateTime) = 2026)
BEGIN
    INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime, PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus, PaymentHoldExpiresAt, CreatedAt)
    VALUES ('BK-HIST-08', 1, 3, 2, '2026-08-20 07:00:00', '2026-08-24 19:00:00', '2026-08-20 07:15:00', '2026-08-24 18:30:00', N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 6000000.00, 10000000.00, 16000000.00, N'Completed', '2026-08-18 09:15:00', '2026-08-18 09:00:00');
END

-- Đơn hoàn tất tháng 10 và tháng 11 năm 2026
IF NOT EXISTS (SELECT 1 FROM dbo.Bookings WHERE BookingStatus = 'Completed' AND MONTH(PickupDateTime) = 10 AND YEAR(PickupDateTime) = 2026)
BEGIN
    INSERT INTO dbo.Bookings (BookingCode, CustomerId, VehicleId, PolicyId, PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime, PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, BookingStatus, PaymentHoldExpiresAt, CreatedAt)
    VALUES ('BK-HIST-10', 2, 5, 1, '2026-10-15 08:00:00', '2026-10-18 17:00:00', '2026-10-15 08:15:00', '2026-10-18 16:50:00', N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 5200000.00, 5000000.00, 10200000.00, N'Completed', '2026-10-12 11:15:00', '2026-10-12 11:00:00');
END

PRINT N'[3/5] Đã bổ sung dữ liệu doanh thu các tháng cho biểu đồ Dashboard 6 tháng.';
GO

-- 4. DỌN SẠCH TÀI KHOẢN TEST TRƯỚC ĐÓ (NẾU CÓ) ĐỂ SẴN SÀNG CHO BUỔI DEMO TẠO MỚI
DELETE FROM dbo.StaffStationAssignments WHERE StaffUserId IN (SELECT UserId FROM dbo.Users WHERE Email = 'an.nguyen@carrental.vn');
DELETE FROM dbo.Users WHERE Email = 'an.nguyen@carrental.vn';
PRINT N'[4/5] Đã dọn sạch tài khoản test an.nguyen@carrental.vn để sẵn sàng demo tạo mới.';
GO

-- 5. DỌN SẠCH HÃNG XE TEST TRƯỚC ĐÓ ĐỂ SẴN SÀNG CHO BUỔI DEMO TẠO MỚI & XÓA
DELETE FROM dbo.CarBrands WHERE BrandName = N'Tesla';
PRINT N'[5/5] Đã dọn sạch hãng xe Tesla để sẵn sàng demo thêm mới & xóa.';
GO

PRINT N'============================================================================';
PRINT N'==> CHÚC MỪNG: ĐÃ NẠP DỮ LIỆU DEMO THÀNH CÔNG!';
PRINT N'==> XE 30G-555.22 (Mazda 3) ĐÃ SẴN SÀNG CẢNH BÁO BẢO DƯỠNG (CÒN 200 KM).';
PRINT N'==> STAFF 1 & 2 ĐÃ ĐƯỢC PHÂN TRẠM BÃI XE SỐ 1 VÀ 2.';
PRINT N'==> BIỂU ĐỒ DOANH THU ĐÃ ĐẦY ĐỦ 6 THÁNG.';
PRINT N'============================================================================';
GO

