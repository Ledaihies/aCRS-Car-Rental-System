-- Cập nhật check constraint cho InspectionImages.PhotoAngle để hỗ trợ đủ 7 góc ảnh bàn giao
USE CarRentalDB;
GO

DECLARE @constraintName NVARCHAR(200);
SELECT @constraintName = name 
FROM sys.check_constraints 
WHERE parent_object_id = OBJECT_ID('InspectionImages') AND definition LIKE '%PhotoAngle%';

IF @constraintName IS NOT NULL
BEGIN
    EXEC('ALTER TABLE [dbo].[InspectionImages] DROP CONSTRAINT [' + @constraintName + ']');
END
GO

ALTER TABLE [dbo].[InspectionImages] WITH CHECK ADD CHECK (
    [PhotoAngle] IN (N'DamageDetail', N'Interior', N'Dashboard', N'RightSide', N'LeftSide', N'Rear', N'Front', N'Undercarriage', N'Engine')
);
GO
