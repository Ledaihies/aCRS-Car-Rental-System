/*
 * Iter2 - Khách hàng hủy yêu cầu gia hạn (RentalExtensionDAO đặt Status = 'Cancelled').
 * car_rental_db.sql bản mới đã cho phép 'Cancelled'; DB tạo từ bản cũ thì CHECK constraint của cột
 * RentalExtensions.Status chưa có giá trị này nên thao tác hủy gia hạn sẽ lỗi:
 *   The UPDATE statement conflicted with the CHECK constraint "CK__RentalExt__Statu__...".
 *
 * Script chỉ NỚI RỘNG danh sách giá trị hợp lệ, không xóa/sửa dữ liệu.
 * Constraint cũ do SQL Server tự đặt tên nên được tìm theo cột. An toàn khi chạy lại nhiều lần.
 *
 *   sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\migration-iter2-extension-cancelled.sql
 */
USE CarRentalDB;
GO

DECLARE @name SYSNAME, @sql NVARCHAR(400);
DECLARE old_checks CURSOR LOCAL FAST_FORWARD FOR
    SELECT cc.name
    FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.RentalExtensions') AND c.name = N'Status'
      AND cc.definition NOT LIKE N'%Cancelled%';
OPEN old_checks;
FETCH NEXT FROM old_checks INTO @name;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'ALTER TABLE dbo.RentalExtensions DROP CONSTRAINT ' + QUOTENAME(@name) + N';';
    EXEC sp_executesql @sql;
    PRINT N'Đã bỏ constraint cũ: ' + @name;
    FETCH NEXT FROM old_checks INTO @name;
END
CLOSE old_checks; DEALLOCATE old_checks;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.RentalExtensions') AND c.name = N'Status')
BEGIN
    ALTER TABLE dbo.RentalExtensions WITH CHECK ADD CONSTRAINT CK_RentalExtensions_Status
        CHECK (Status IN (N'Pending', N'Approved', N'Rejected', N'Cancelled'));
    PRINT N'Đã thêm CK_RentalExtensions_Status (có Cancelled).';
END
GO
