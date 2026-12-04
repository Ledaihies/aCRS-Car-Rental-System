-- Migration Iter2: Cột WorkShift (Ca làm việc: Ca sáng / Ca tối / Ca đêm) cho bảng Users (UC58).
-- Chạy một lần trên database đã tạo từ car_rental_db.sql bản cũ. An toàn khi chạy lại nhiều lần.
IF COL_LENGTH('dbo.Users', 'WorkShift') IS NULL
BEGIN
    ALTER TABLE dbo.Users ADD WorkShift NVARCHAR(50) NULL CONSTRAINT DF_Users_WorkShift DEFAULT N'Ca sáng';
    PRINT 'Đã thêm cột WorkShift vào bảng Users.';
END
GO

IF COL_LENGTH('dbo.Users', 'WorkShift') IS NOT NULL
BEGIN
    EXEC sp_executesql N'UPDATE dbo.Users SET WorkShift = N''Ca sáng'' WHERE WorkShift IS NULL;';
    EXEC sp_executesql N'UPDATE dbo.Users SET WorkShift = N''Ca tối'' WHERE Email = ''staff2@carrental.vn'' AND WorkShift = N''Ca sáng'';';
    PRINT 'Đã cập nhật dữ liệu mặc định cho WorkShift.';
END
GO
