USE CarRentalDB;
GO

-- 1. Bổ sung các cột thông số xe (Số khung, Số máy, Hạn đăng kiểm) vào bảng Vehicles
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Vehicles') AND name = 'ChassisNumber')
BEGIN
    ALTER TABLE Vehicles ADD ChassisNumber NVARCHAR(100) NULL;
    PRINT 'Added Vehicles.ChassisNumber';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Vehicles') AND name = 'EngineNumber')
BEGIN
    ALTER TABLE Vehicles ADD EngineNumber NVARCHAR(100) NULL;
    PRINT 'Added Vehicles.EngineNumber';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Vehicles') AND name = 'InspectionDate')
BEGIN
    ALTER TABLE Vehicles ADD InspectionDate DATE NULL;
    PRINT 'Added Vehicles.InspectionDate';
END
GO

-- 2. Cập nhật dữ liệu mẫu số khung, số máy, hạn đăng kiểm cho các xe hiện có
UPDATE Vehicles SET 
    ChassisNumber = 'VF8A2B1C3D4E5' + RIGHT('0000' + CAST(VehicleId * 7 AS VARCHAR), 4),
    EngineNumber = 'EM-VF8-' + RIGHT('00000' + CAST(VehicleId * 13 AS VARCHAR), 5),
    InspectionDate = DATEADD(MONTH, (VehicleId % 12) + 1, '2026-11-15')
WHERE ChassisNumber IS NULL OR EngineNumber IS NULL OR InspectionDate IS NULL;
PRINT 'Updated vehicle specs sample data.';
GO

-- 3. Bổ sung các cột xử lý khắc phục sự cố vào bảng IncidentDamageCases
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('IncidentDamageCases') AND name = 'ResolutionType')
BEGIN
    ALTER TABLE IncidentDamageCases ADD ResolutionType NVARCHAR(50) NULL;
    PRINT 'Added IncidentDamageCases.ResolutionType';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('IncidentDamageCases') AND name = 'ResolutionNote')
BEGIN
    ALTER TABLE IncidentDamageCases ADD ResolutionNote NVARCHAR(1000) NULL;
    PRINT 'Added IncidentDamageCases.ResolutionNote';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('IncidentDamageCases') AND name = 'RepairedPhotoUrl')
BEGIN
    ALTER TABLE IncidentDamageCases ADD RepairedPhotoUrl NVARCHAR(500) NULL;
    PRINT 'Added IncidentDamageCases.RepairedPhotoUrl';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('IncidentDamageCases') AND name = 'InvoicePhotoUrl')
BEGIN
    ALTER TABLE IncidentDamageCases ADD InvoicePhotoUrl NVARCHAR(500) NULL;
    PRINT 'Added IncidentDamageCases.InvoicePhotoUrl';
END
GO
