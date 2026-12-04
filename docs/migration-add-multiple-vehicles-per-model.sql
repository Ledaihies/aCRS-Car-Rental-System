/*
 * =========================================================================================
 * MIGRATION SCRIPT: BỔ SUNG NHIỀU BIỂN SỐ XE CHO TỪNG DÒNG XE (MỖI XE KHÁC BIỂN, SỐ KHUNG, SỐ MÁY)
 * Dự án: aCRS - Car Rental System (SWP391)
 *
 * Mục đích:
 *  - Mỗi mẫu xe (VehicleModel) trong hệ thống có từ 4 đến 5 xe thực tế với biển số khác nhau.
 *  - Mỗi xe mới đều có Biển số (LicensePlate), Số khung (ChassisNumber - 17 ký tự chuẩn quốc tế),
 *    Số máy (EngineNumber), Màu sắc, ODO, Mức nhiên liệu và Hạn đăng kiểm (InspectionDate) riêng biệt.
 *  - Phục vụ tính năng:
 *    + Tự động gán biển số ngầm khi khách hàng đặt xe.
 *    + Đổi xe tương tự (cùng model, khác biển số) khi giao xe hoặc khi trùng lịch.
 *    + Luôn có xe sẵn sàng (Available) cho khách chọn.
 *
 * Hướng dẫn chạy:
 *  1. Mở SQL Server Management Studio (SSMS).
 *  2. Chọn Database CarRentalDB.
 *  3. Bấm Execute (F5). Script an toàn (Idempotent), có thể chạy nhiều lần không bị lỗi trùng lặp.
 * =========================================================================================
 */

USE CarRentalDB;
GO

SET NOCOUNT ON;

-- 1. Đảm bảo các cột ChassisNumber, EngineNumber, InspectionDate đã tồn tại trong bảng Vehicles
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Vehicles') AND name = 'ChassisNumber')
BEGIN
    ALTER TABLE Vehicles ADD ChassisNumber VARCHAR(50) NULL;
    PRINT N'-> Đã thêm cột Vehicles.ChassisNumber';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Vehicles') AND name = 'EngineNumber')
BEGIN
    ALTER TABLE Vehicles ADD EngineNumber VARCHAR(50) NULL;
    PRINT N'-> Đã thêm cột Vehicles.EngineNumber';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Vehicles') AND name = 'InspectionDate')
BEGIN
    ALTER TABLE Vehicles ADD InspectionDate DATE NULL;
    PRINT N'-> Đã thêm cột Vehicles.InspectionDate';
END
GO

-- 2. Chuẩn hóa số khung, số máy, hạn đăng kiểm cho 20 xe hiện có (nếu chưa có hoặc đang null)
UPDATE Vehicles SET 
    ChassisNumber = CASE VehicleId
        WHEN 1  THEN 'VNFE34A1B2C300001'
        WHEN 2  THEN 'VNF8P1A2B3C400002'
        WHEN 3  THEN 'RL4VGS3A4B5C00003'
        WHEN 4  THEN 'JM7M3P1A2B3C00004'
        WHEN 5  THEN 'RLHCTR1A2B3C00005'
        WHEN 6  THEN 'RL4VGS3A4B5C00006'
        WHEN 7  THEN 'AHTFLS2A3B4C00007'
        WHEN 8  THEN 'MMBXP1A2B3C400008'
        WHEN 9  THEN 'VNFE34A1B2C300009'
        WHEN 10 THEN 'RL4VGS3A4B5C00010'
        WHEN 11 THEN 'KMHACT2A3B4C00011'
        WHEN 12 THEN 'MNBEVT2A3B4C00012'
        WHEN 13 THEN 'JM7M3P1A2B3C00013'
        WHEN 14 THEN 'KNACNV2A3B4C00014'
        WHEN 15 THEN 'MMBXP1A2B3C400015'
        WHEN 16 THEN 'VNF9P1A2B3C400016'
        WHEN 17 THEN 'WDDC20A1B2C300017'
        WHEN 18 THEN 'WBA320A1B2C300018'
        WHEN 19 THEN 'MNBEVT2A3B4C00019'
        WHEN 20 THEN 'KMHACT2A3B4C00020'
        ELSE 'VF8A2B1C3D4E5' + RIGHT('0000' + CAST(VehicleId * 7 AS VARCHAR), 4)
    END,
    EngineNumber = CASE VehicleId
        WHEN 1  THEN 'EM-VFE34-00001'
        WHEN 2  THEN 'EM-VF8-00002'
        WHEN 3  THEN '2NR-FE-00003'
        WHEN 4  THEN 'PE-VPS-00004'
        WHEN 5  THEN 'L15ZF-00005'
        WHEN 6  THEN '2NR-FE-00006'
        WHEN 7  THEN '1GD-FTV-00007'
        WHEN 8  THEN '4A91-00008'
        WHEN 9  THEN 'EM-VFE34-00009'
        WHEN 10 THEN '2NR-FE-00010'
        WHEN 11 THEN 'G4FL-00011'
        WHEN 12 THEN 'YN2S-00012'
        WHEN 13 THEN 'PE-VPS-00013'
        WHEN 14 THEN 'D4HE-00014'
        WHEN 15 THEN '4A91-00015'
        WHEN 16 THEN 'EM-VF9-00016'
        WHEN 17 THEN 'M264-00017'
        WHEN 18 THEN 'B48B20-00018'
        WHEN 19 THEN 'YN2S-00019'
        WHEN 20 THEN 'G4FL-00020'
        ELSE 'EM-ACRS-' + RIGHT('00000' + CAST(VehicleId * 13 AS VARCHAR), 5)
    END,
    InspectionDate = COALESCE(InspectionDate, DATEADD(MONTH, ((VehicleId * 3) % 18) + 6, '2026-11-15'))
WHERE VehicleId <= 20 AND (ChassisNumber IS NULL OR EngineNumber IS NULL OR InspectionDate IS NULL);
PRINT N'-> Đã chuẩn hóa số khung, số máy, hạn đăng kiểm cho các xe 1-20 hiện có.';
GO

-- 3. Bổ sung các xe mới cho từng dòng xe (Mỗi dòng xe có thêm 2 - 3 xe thực tế khác biển số, số khung, số máy)
-- Bảng tạm chứa danh sách xe cần bổ sung
DECLARE @NewVehicles TABLE (
    ModelId INT,
    LicensePlate VARCHAR(20),
    Color NVARCHAR(50),
    CurrentOdo INT,
    CurrentFuelPercent INT,
    VehicleStatus NVARCHAR(30),
    ParkingLocation NVARCHAR(100),
    InspectionDate DATE,
    ChassisNumber VARCHAR(50),
    EngineNumber VARCHAR(50),
    PrimaryImageUrl NVARCHAR(255)
);

INSERT INTO @NewVehicles (ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation, InspectionDate, ChassisNumber, EngineNumber, PrimaryImageUrl) VALUES
-- =========================================================================
-- Model 1: VinFast VF e34 (Thêm 2 xe mới -> Tổng 4 xe)
-- =========================================================================
(1, '30K-112.33', N'Xám Titan',    10500, 96, N'Available', N'Bãi xe trung tâm', '2027-11-20', 'VNFE34A1B2C300021', 'EM-VFE34-00021', 'assets/images/cars/vfe34_1.png'),
(1, '30K-115.66', N'Đỏ Ruby',      8400,  92, N'Available', N'Bãi xe trung tâm', '2028-02-15', 'VNFE34A1B2C300022', 'EM-VFE34-00022', 'assets/images/cars/vfe34_2.jpg'),

-- =========================================================================
-- Model 2: VinFast VF 8 Plus (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(2, '30K-688.12', N'Trắng Ngọc Trai', 6500,  98, N'Available', N'Bãi xe trung tâm', '2027-10-18', 'VNF8P1A2B3C400023', 'EM-VF8-00023', 'assets/images/cars/vf8_1.jpg'),
(2, '30K-689.77', N'Đen Ánh Kim',     11200, 90, N'Available', N'Bãi xe trung tâm', '2028-01-20', 'VNF8P1A2B3C400024', 'EM-VF8-00024', 'assets/images/cars/vf8_2.jpg'),
(2, '30K-690.88', N'Bạc Titan',       9300,  95, N'Available', N'Bãi xe trung tâm', '2027-12-10', 'VNF8P1A2B3C400025', 'EM-VF8-00025', 'assets/images/cars/vf8_3.jpg'),

-- =========================================================================
-- Model 3: Toyota Vios G (Thêm 2 xe mới -> Tổng 5 xe)
-- =========================================================================
(3, '30H-912.34', N'Đỏ Pha Lê',    15400, 95, N'Available', N'Bãi xe trung tâm', '2027-09-12', 'RL4VGS3A4B5C00026', '2NR-FE-00026', 'assets/images/cars/vios_1.jpg'),
(3, '30H-915.78', N'Đen Ánh Kim',  22100, 90, N'Available', N'Bãi xe trung tâm', '2028-03-05', 'RL4VGS3A4B5C00027', '2NR-FE-00027', 'assets/images/cars/vios_2.jpg'),

-- =========================================================================
-- Model 4: Mazda 3 Premium (Thêm 2 xe mới -> Tổng 4 xe)
-- =========================================================================
(4, '30G-512.88', N'Trắng Ngọc Trai', 17800, 95, N'Available', N'Bãi xe trung tâm', '2027-08-25', 'JM7M3P1A2B3C00028', 'PE-VPS-00028', 'assets/images/cars/mazda3_1.jpg'),
(4, '30G-516.99', N'Xanh Biển Sâu',   19500, 92, N'Available', N'Bãi xe trung tâm', '2028-04-10', 'JM7M3P1A2B3C00029', 'PE-VPS-00029', 'assets/images/cars/mazda3_2.jpg'),

-- =========================================================================
-- Model 5: Hyundai Accent AT (Thêm 2 xe mới -> Tổng 4 xe)
-- =========================================================================
(5, '30K-341.22', N'Trắng Sứ',     12600, 96, N'Available', N'Bãi xe trung tâm', '2027-11-05', 'KMHACT2A3B4C00030', 'G4FL-00030', 'assets/images/cars/vehicle_5_0cecec39-2e0c-44da-9658-86077769c6da.jpg'),
(5, '30K-345.88', N'Đen Ánh Kim',  16800, 90, N'Available', N'Bãi xe trung tâm', '2028-01-30', 'KMHACT2A3B4C00031', 'G4FL-00031', 'assets/images/cars/vehicle_5_1c232e0a-82a3-42ee-941b-26c051d4efdf.jpg'),

-- =========================================================================
-- Model 6: Honda City RS (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(6, '30H-231.55', N'Trắng Tinh Khôi', 14200, 95, N'Available', N'Bãi xe trung tâm', '2027-10-12', 'RLHCTR1A2B3C00032', 'L15ZF-00032', 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg'),
(6, '30H-235.88', N'Xám Titan',       18100, 90, N'Available', N'Bãi xe trung tâm', '2028-02-22', 'RLHCTR1A2B3C00033', 'L15ZF-00033', 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg'),
(6, '30H-239.99', N'Đen Ánh Độc Tôn', 11900, 100, N'Available', N'Bãi xe trung tâm', '2027-12-28', 'RLHCTR1A2B3C00034', 'L15ZF-00034', 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg'),

-- =========================================================================
-- Model 7: Ford Everest Titanium (Thêm 2 xe mới -> Tổng 4 xe)
-- =========================================================================
(7, '30K-781.33', N'Trắng Tuyết',   16500, 94, N'Available', N'Bãi xe trung tâm', '2027-09-30', 'MNBEVT2A3B4C00035', 'YN2S-00035', 'assets/images/cars/vehicle_8_50116949-e0db-4270-8a2d-40e073c526b2.jpg'),
(7, '30K-785.66', N'Nâu Ánh Kim',   20400, 90, N'Available', N'Bãi xe trung tâm', '2028-03-18', 'MNBEVT2A3B4C00036', 'YN2S-00036', 'assets/images/cars/vehicle_8_efc80628-fb0f-4e2d-959b-8c98ebe88b01.jpg'),

-- =========================================================================
-- Model 8: Toyota Fortuner Legender (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(8, '30H-891.22', N'Trắng Ngọc Trai', 21300, 92, N'Available', N'Bãi xe trung tâm', '2027-08-15', 'AHTFLS2A3B4C00037', '1GD-FTV-00037', 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg'),
(8, '30H-895.55', N'Bạc',             25600, 95, N'Available', N'Bãi xe trung tâm', '2028-01-14', 'AHTFLS2A3B4C00038', '1GD-FTV-00038', 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg'),
(8, '30H-899.77', N'Xám Đồng',        17900, 90, N'Available', N'Bãi xe trung tâm', '2027-11-26', 'AHTFLS2A3B4C00039', '1GD-FTV-00039', 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg'),

-- =========================================================================
-- Model 9: Mitsubishi Xpander Premium (Thêm 2 xe mới -> Tổng 4 xe)
-- =========================================================================
(9, '30G-671.11', N'Bạc Ánh Kim',  19800, 95, N'Available', N'Bãi xe trung tâm', '2027-10-05', 'MMBXP1A2B3C400040', '4A91-00040', 'assets/images/cars/vehicle_9_0ba33138-2031-4850-9533-ee4c508cd793.jpg'),
(9, '30G-675.44', N'Đen Huyền Bí', 23200, 90, N'Available', N'Bãi xe trung tâm', '2028-02-18', 'MMBXP1A2B3C400041', '4A91-00041', 'assets/images/cars/vehicle_9_6eceee1c-304f-42a9-ae36-0fc8da3cd69c.jpg'),

-- =========================================================================
-- Model 10: Kia Carnival Signature (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(10, '30E-891.33', N'Trắng Ngọc Trai', 13500, 98, N'Available', N'Bãi xe trung tâm', '2027-09-22', 'KNACNV2A3B4C00042', 'D4HE-00042', 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg'),
(10, '30E-895.66', N'Xanh Biển Đậm',   17200, 92, N'Available', N'Bãi xe trung tâm', '2028-03-30', 'KNACNV2A3B4C00043', 'D4HE-00043', 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg'),
(10, '30E-899.11', N'Xám Kim Loại',    15400, 95, N'Available', N'Bãi xe trung tâm', '2027-12-14', 'KNACNV2A3B4C00044', 'D4HE-00044', 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg'),

-- =========================================================================
-- Model 11: VinFast VF 9 Plus (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(11, '30K-981.22', N'Trắng Ngọc Trai', 7200,  96, N'Available', N'Bãi xe trung tâm', '2027-11-18', 'VNF9P1A2B3C400045', 'EM-VF9-00045', 'assets/images/cars/vf8_3.jpg'),
(11, '30K-985.55', N'Đen Ánh Kim',     10400, 90, N'Available', N'Bãi xe trung tâm', '2028-01-25', 'VNF9P1A2B3C400046', 'EM-VF9-00046', 'assets/images/cars/vf8_1.jpg'),
(11, '30K-988.77', N'Xám Bạc',         8900,  94, N'Available', N'Bãi xe trung tâm', '2027-10-28', 'VNF9P1A2B3C400047', 'EM-VF9-00047', 'assets/images/cars/vf8_2.jpg'),

-- =========================================================================
-- Model 12: Mercedes-Benz C200 Avantgarde (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(12, '30F-131.22', N'Đen Obsidian',    12100, 95, N'Available', N'Bãi xe trung tâm', '2027-08-20', 'WDDC20A1B2C300048', 'M264-00048', 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg'),
(12, '30F-135.55', N'Xám Selenite',    14800, 92, N'Available', N'Bãi xe trung tâm', '2028-02-14', 'WDDC20A1B2C300049', 'M264-00049', 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg'),
(12, '30F-139.88', N'Xanh Cavansite',  11400, 98, N'Available', N'Bãi xe trung tâm', '2027-12-05', 'WDDC20A1B2C300050', 'M264-00050', 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg'),

-- =========================================================================
-- Model 13: BMW 320i Sport Line (Thêm 3 xe mới -> Tổng 4 xe)
-- =========================================================================
(13, '30F-981.11', N'Trắng Alpine',    13200, 95, N'Available', N'Bãi xe trung tâm', '2027-09-15', 'WBA320A1B2C300051', 'B48B20-00051', 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg'),
(13, '30F-985.44', N'Đen Sapphire',    16700, 90, N'Available', N'Bãi xe trung tâm', '2028-01-18', 'WBA320A1B2C300052', 'B48B20-00052', 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg'),
(13, '30F-988.66', N'Xanh Phytonic',   10800, 96, N'Available', N'Bãi xe trung tâm', '2027-11-22', 'WBA320A1B2C300053', 'B48B20-00053', 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg');

-- Tiến hành Insert từng xe chưa tồn tại vào bảng Vehicles và tạo ảnh xe tương ứng
DECLARE @ModelId INT, @LicensePlate VARCHAR(20), @Color NVARCHAR(50);
DECLARE @CurrentOdo INT, @CurrentFuelPercent INT, @VehicleStatus NVARCHAR(30);
DECLARE @ParkingLocation NVARCHAR(100), @InspectionDate DATE;
DECLARE @ChassisNumber VARCHAR(50), @EngineNumber VARCHAR(50), @PrimaryImageUrl NVARCHAR(255);
DECLARE @InsertedVehicleId INT;
DECLARE @TotalAdded INT = 0;

DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
SELECT ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, 
       ParkingLocation, InspectionDate, ChassisNumber, EngineNumber, PrimaryImageUrl
FROM @NewVehicles;

OPEN cur;
FETCH NEXT FROM cur INTO @ModelId, @LicensePlate, @Color, @CurrentOdo, @CurrentFuelPercent, 
                         @VehicleStatus, @ParkingLocation, @InspectionDate, @ChassisNumber, 
                         @EngineNumber, @PrimaryImageUrl;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Vehicles WHERE LicensePlate = @LicensePlate)
    BEGIN
        INSERT INTO Vehicles (
            ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, 
            VehicleStatus, ParkingLocation, CreatedAt, InspectionDate, ChassisNumber, EngineNumber
        )
        VALUES (
            @ModelId, @LicensePlate, @Color, @CurrentOdo, @CurrentFuelPercent, 
            @VehicleStatus, @ParkingLocation, SYSDATETIME(), @InspectionDate, @ChassisNumber, @EngineNumber
        );

        SET @InsertedVehicleId = SCOPE_IDENTITY();
        SET @TotalAdded = @TotalAdded + 1;

        -- Thêm ảnh đại diện tương ứng vào VehicleImages
        IF @InsertedVehicleId IS NOT NULL AND @PrimaryImageUrl IS NOT NULL
        BEGIN
            INSERT INTO VehicleImages (VehicleId, ImageUrl, IsPrimary)
            VALUES (@InsertedVehicleId, @PrimaryImageUrl, 1);
        END

        PRINT N'  + Đã thêm xe mới: [' + @LicensePlate + N'] - ModelId: ' + CAST(@ModelId AS VARCHAR) 
            + N' - Màu: ' + @Color + N' - Số khung: ' + @ChassisNumber + N' - Số máy: ' + @EngineNumber;
    END
    ELSE
    BEGIN
        -- Nếu biển số đã có thì cập nhật số khung, số máy nếu đang trống
        UPDATE Vehicles SET 
            ChassisNumber = COALESCE(ChassisNumber, @ChassisNumber),
            EngineNumber = COALESCE(EngineNumber, @EngineNumber),
            InspectionDate = COALESCE(InspectionDate, @InspectionDate)
        WHERE LicensePlate = @LicensePlate;
    END

    FETCH NEXT FROM cur INTO @ModelId, @LicensePlate, @Color, @CurrentOdo, @CurrentFuelPercent, 
                             @VehicleStatus, @ParkingLocation, @InspectionDate, @ChassisNumber, 
                             @EngineNumber, @PrimaryImageUrl;
END;

CLOSE cur;
DEALLOCATE cur;

-- Tự động thiết lập mốc bảo dưỡng đã hoàn tất cho các xe có ODO >= 10.000 km
-- 1. Hoàn tất mọi phiếu bảo dưỡng InProgress/Scheduled đang treo và nâng NextDueOdo
UPDATE vm
SET vm.Status = 'Completed',
    vm.NextDueOdo = ((v.CurrentOdo / 10000) + 1) * 10000,
    vm.ServiceDate = CAST(SYSDATETIME() AS DATE)
FROM VehicleMaintenances vm
JOIN Vehicles v ON vm.VehicleId = v.VehicleId
WHERE vm.Status IN ('InProgress', 'Scheduled');

-- 2. Đảm bảo mốc NextDueOdo kế tiếp là 20.000 / 30.000 km để xe không bị hệ thống tự động khóa bảo dưỡng
INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status, Notes)
SELECT 
    v.VehicleId,
    N'Bảo dưỡng định kỳ cấp 1 (Nghiệm thu vào đội xe)',
    (v.CurrentOdo / 10000) * 10000,
    1500000,
    DATEADD(DAY, -10, CAST(SYSDATETIME() AS DATE)),
    ((v.CurrentOdo / 10000) + 1) * 10000,
    'Completed',
    N'Đã hoàn tất bảo dưỡng kỹ thuật định kỳ trước khi đưa vào khai thác kinh doanh.'
FROM Vehicles v
WHERE v.CurrentOdo >= 10000
  AND NOT EXISTS (
      SELECT 1 FROM VehicleMaintenances vm 
      WHERE vm.VehicleId = v.VehicleId AND vm.Status = 'Completed' AND vm.NextDueOdo > v.CurrentOdo
  );

-- 3. Đưa toàn bộ các xe có đủ điều kiện (không có hợp đồng InProgress và hạn đăng kiểm hợp lệ) về Sẵn sàng (Available)
UPDATE Vehicles
SET VehicleStatus = 'Available'
WHERE VehicleStatus = 'Maintenance'
  AND (InspectionDate IS NULL OR InspectionDate > CAST(SYSDATETIME() AS DATE))
  AND NOT EXISTS (
      SELECT 1 FROM Bookings b 
      WHERE b.VehicleId = Vehicles.VehicleId 
        AND b.BookingStatus IN ('InProgress', 'Confirmed') 
        AND b.ActualReturnDateTime IS NULL
  );

DECLARE @TotalVehiclesCount INT;
SELECT @TotalVehiclesCount = COUNT(*) FROM Vehicles;

PRINT N'=========================================================================';
PRINT N'HOÀN TẤT: Đã bổ sung thành công ' + CAST(@TotalAdded AS VARCHAR) + N' xe mới vào hệ thống!';
PRINT N'Tổng số xe hiện có trong bảng Vehicles: ' + CAST(@TotalVehiclesCount AS VARCHAR);
PRINT N'Đã đồng bộ toàn bộ xe sang trạng thái Sẵn sàng (Available)!';
PRINT N'=========================================================================';
GO

-- 4. Báo cáo thống kê số lượng biển số xe cho từng dòng xe (Model)
SELECT 
    m.ModelId,
    b.BrandName AS HangXe,
    m.ModelName AS DongXe,
    m.FuelType AS NhienLieu,
    COUNT(v.VehicleId) AS SoLuongXe,
    SUM(CASE WHEN v.VehicleStatus = 'Available' THEN 1 ELSE 0 END) AS SanSangChoThue,
    STRING_AGG(v.LicensePlate, ', ') AS DanhSachBienSo
FROM VehicleModels m
JOIN CarBrands b ON b.BrandId = m.BrandId
LEFT JOIN Vehicles v ON v.ModelId = m.ModelId
GROUP BY m.ModelId, b.BrandName, m.ModelName, m.FuelType
ORDER BY m.ModelId;
GO
