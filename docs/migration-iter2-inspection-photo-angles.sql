/*
 * Iter2 - UC31 Giao xe (VehicleHandoverServlet): màn giao xe lưu 7 ảnh xe vào InspectionImages,
 * gồm cả góc 'Undercarriage' (gầm xe) và 'Engine' (khoang máy).
 * car_rental_db.sql bản mới (từ commit 20d8b28) đã cho phép 2 giá trị này; DB tạo từ bản cũ thì CHECK constraint
 * của cột PhotoAngle chưa có, nên bấm "Xác nhận & Giao xe" bị lỗi 503:
 *   The INSERT statement conflicted with the CHECK constraint "CK__Inspectio__Photo__...".
 *
 * Script chỉ NỚI RỘNG danh sách giá trị hợp lệ (bản mới chứa đủ các giá trị cũ), không xóa/sửa dữ liệu.
 * Constraint cũ do SQL Server tự đặt tên nên được tìm theo cột. An toàn khi chạy lại nhiều lần.
 *
 *   sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\migration-iter2-inspection-photo-angles.sql
 */
USE CarRentalDB;
GO

DECLARE @name SYSNAME, @sql NVARCHAR(400);
DECLARE old_checks CURSOR LOCAL FAST_FORWARD FOR
    SELECT cc.name
    FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.InspectionImages') AND c.name = N'PhotoAngle'
      AND (cc.definition NOT LIKE N'%Undercarriage%' OR cc.definition NOT LIKE N'%Engine%');
OPEN old_checks;
FETCH NEXT FROM old_checks INTO @name;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'ALTER TABLE dbo.InspectionImages DROP CONSTRAINT ' + QUOTENAME(@name) + N';';
    EXEC sp_executesql @sql;
    PRINT N'Đã bỏ constraint cũ: ' + @name;
    FETCH NEXT FROM old_checks INTO @name;
END
CLOSE old_checks; DEALLOCATE old_checks;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.InspectionImages') AND c.name = N'PhotoAngle')
BEGIN
    ALTER TABLE dbo.InspectionImages WITH CHECK ADD CONSTRAINT CK_InspectionImages_PhotoAngle CHECK (PhotoAngle IN
        (N'Front', N'Rear', N'LeftSide', N'RightSide', N'Interior', N'Dashboard', N'DamageDetail', N'Undercarriage', N'Engine'));
    PRINT N'Đã thêm CK_InspectionImages_PhotoAngle (có Undercarriage, Engine).';
END
GO
