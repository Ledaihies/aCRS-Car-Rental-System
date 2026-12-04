/* ====================================================================================
 * HỆ THỐNG QUẢN LÝ THUÊ XE TỰ LÁI aCRS (SWP391)
 * SCRIPT CẬP NHẬT & CHUẨN HÓA TOÀN DIỆN DATABASE CUỐI CÙNG (FINAL RELEASE)
 * ====================================================================================
 * Các chuẩn hóa trọng yếu:
 *   1. BỎ HOÀN TOÀN tính năng và bảng TripReviews (Đánh giá chuyến đi).
 *   2. BỎ HOÀN TOÀN trạng thái 'Cleaning'. Xe sau khi khách trả nghiệm thu xong sẽ về thẳng 'Available'
 *      (trừ khi xe quá hạn đăng kiểm hoặc hư hại sẽ chuyển sang 'Maintenance').
 *   3. Chuẩn hóa 6 trạng thái xe duy nhất: Available, Reserved, Rented, Maintenance, Inactive, Deleted.
 *   4. Chuẩn hóa 100% Cashless (Không dùng tiền mặt): cập nhật các giao dịch CASH cũ sang VietQR MBBank.
 *   5. Xóa bỏ cột thừa InvoicePhotoUrl trong VehicleMaintenances (chuẩn hóa về InvoiceImageUrl).
 *   6. Đảm bảo đầy đủ các bảng và cột mới cho Báo cáo ca Staff, Tham số hệ thống, Hoàn cọc Napas 24/7.
 * 
 * Hướng dẫn thực thi:
 *   Cách 1 (SSMS): Mở SQL Server Management Studio -> New Query -> Dán toàn bộ file này -> Nhấn F5.
 *   Cách 2 (Terminal):
 *      sqlcmd -S localhost,1433 -U sa -P sa123456 -d CarRentalDB -f 65001 -i docs\migration-update-latest.sql
 * ==================================================================================== */

USE CarRentalDB;
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

PRINT N'----------------------------------------------------------------------';
PRINT N'==> BẮT ĐẦU CHUẨN HÓA TOÀN DIỆN CƠ SỞ DỮ LIỆU CarRentalDB (FINAL)...';
PRINT N'----------------------------------------------------------------------';
GO

-- ====================================================================
-- PHẦN 1: BỎ BẢNG TRIPREVIEWS & DỌN DẸP DỮ LIỆU/CỘT THỪA
-- ====================================================================

-- 1.1. Xóa bỏ bảng TripReviews (Đã thống nhất bỏ tính năng này)
IF OBJECT_ID(N'dbo.TripReviews', N'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.TripReviews;
    PRINT N'[1/8] [XÓA BỎ] Đã DROP bảng TripReviews thành công.';
END
ELSE
BEGIN
    PRINT N'[1/8] [OK] Bảng TripReviews không tồn tại trong hệ thống.';
END
GO

-- 1.2. Xóa bỏ cột thừa InvoicePhotoUrl trong VehicleMaintenances (chuẩn hóa dùng InvoiceImageUrl)
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.VehicleMaintenances') AND name = N'InvoicePhotoUrl')
BEGIN
    IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.VehicleMaintenances') AND name = N'InvoiceImageUrl')
    BEGIN
        EXEC sp_executesql N'UPDATE dbo.VehicleMaintenances SET InvoiceImageUrl = InvoicePhotoUrl WHERE InvoiceImageUrl IS NULL AND InvoicePhotoUrl IS NOT NULL;';
    END
    ALTER TABLE dbo.VehicleMaintenances DROP COLUMN InvoicePhotoUrl;
    PRINT N'[2/8] [DỌN DẸP] Đã xóa cột thừa InvoicePhotoUrl (chuẩn hóa về InvoiceImageUrl).';
END
ELSE
BEGIN
    PRINT N'[2/8] [OK] Bảng VehicleMaintenances chuẩn chỉ (dùng InvoiceImageUrl).';
END
GO

-- 1.3. Chuẩn hóa 100% Cashless: Chuyển đổi các giao dịch cũ có phương thức CASH sang VietQR MBBank
IF EXISTS (SELECT 1 FROM dbo.PaymentTransactions WHERE PaymentMethod LIKE '%CASH%' OR PaymentMethod LIKE N'%tiền mặt%')
BEGIN
    UPDATE dbo.PaymentTransactions
    SET PaymentMethod = 'VietQR MBBank'
    WHERE PaymentMethod LIKE '%CASH%' OR PaymentMethod LIKE N'%tiền mặt%';
    PRINT N'[3/8] [CHUẨN HÓA] Đã chuyển đổi các bản ghi CASH cũ sang VietQR MBBank (100% Cashless).';
END
ELSE
BEGIN
    PRINT N'[3/8] [OK] Toàn bộ dữ liệu giao dịch thanh toán đã tuân thủ 100% Cashless.';
END
GO

-- ====================================================================
-- PHẦN 2: CHUẨN HÓA TRẠNG THÁI XE (BỎ TRẠNG THÁI 'Cleaning')
-- ====================================================================

-- 2.1. Đưa các xe đang ở trạng thái 'Cleaning' về thẳng 'Available'
IF EXISTS (SELECT 1 FROM dbo.Vehicles WHERE VehicleStatus = 'Cleaning')
BEGIN
    UPDATE dbo.Vehicles SET VehicleStatus = 'Available' WHERE VehicleStatus = 'Cleaning';
    PRINT N'[4/8] [ĐỒNG NHẤT XE] Đã chuyển các xe ở trạng thái Cleaning về Available.';
END
GO

-- 2.2. Cập nhật Check Constraint bảng Vehicles chỉ gồm 6 trạng thái chuẩn
DECLARE @vChkName SYSNAME, @vSql NVARCHAR(400);
DECLARE vchk_cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT cc.name
    FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.Vehicles') AND c.name = N'VehicleStatus';
OPEN vchk_cur;
FETCH NEXT FROM vchk_cur INTO @vChkName;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @vSql = N'ALTER TABLE dbo.Vehicles DROP CONSTRAINT ' + QUOTENAME(@vChkName) + N';';
    EXEC sp_executesql @vSql;
    FETCH NEXT FROM vchk_cur INTO @vChkName;
END
CLOSE vchk_cur; DEALLOCATE vchk_cur;

ALTER TABLE dbo.Vehicles WITH CHECK ADD CONSTRAINT CK_Vehicles_VehicleStatus
    CHECK (VehicleStatus IN (N'Available', N'Reserved', N'Rented', N'Maintenance', N'Inactive', N'Deleted'));
PRINT N'[4/8] [RÀNG BUỘC] Đã cập nhật CK_Vehicles_VehicleStatus chuẩn 6 trạng thái (Loại bỏ hoàn toàn Cleaning).';
GO

-- ====================================================================
-- PHẦN 3: BỔ SUNG CÁC CỘT NGHIỆP VỤ CÒN THIẾU
-- ====================================================================

-- 3.1. Vehicles: Bổ sung InspectionDate (Hạn đăng kiểm) + Index tối ưu tìm kiếm cảnh báo
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Vehicles') AND name = N'InspectionDate')
BEGIN
    ALTER TABLE dbo.Vehicles ADD InspectionDate DATE NULL;
    PRINT N'[5/8] [THÊM CỘT] Đã thêm InspectionDate vào Vehicles.';
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Vehicles') AND name = N'IX_Vehicles_InspectionDate')
BEGIN
    CREATE INDEX IX_Vehicles_InspectionDate ON dbo.Vehicles (InspectionDate);
    PRINT N'[5/8] [TỐI ƯU] Đã tạo index IX_Vehicles_InspectionDate.';
END
GO

-- 3.2. VehicleMaintenances: StaffId, ExtraCost, InvoiceImageUrl, Notes
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.VehicleMaintenances') AND name = N'StaffId')
    ALTER TABLE dbo.VehicleMaintenances ADD StaffId INT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.VehicleMaintenances') AND name = N'ExtraCost')
    ALTER TABLE dbo.VehicleMaintenances ADD ExtraCost DECIMAL(12, 2) NOT NULL DEFAULT 0.00;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.VehicleMaintenances') AND name = N'InvoiceImageUrl')
    ALTER TABLE dbo.VehicleMaintenances ADD InvoiceImageUrl NVARCHAR(500) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.VehicleMaintenances') AND name = N'Notes')
    ALTER TABLE dbo.VehicleMaintenances ADD Notes NVARCHAR(1000) NULL;
PRINT N'[5/8] [OK] Cột cho bảng VehicleMaintenances đã đầy đủ.';
GO

-- 3.3. Bookings: ActualReturnDateTime, RefundBankName
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Bookings') AND name = N'ActualReturnDateTime')
    ALTER TABLE dbo.Bookings ADD ActualReturnDateTime DATETIME2 NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Bookings') AND name = N'RefundBankName')
    ALTER TABLE dbo.Bookings ADD RefundBankName NVARCHAR(100) NULL;
PRINT N'[5/8] [OK] Cột cho bảng Bookings đã đầy đủ.';
GO

-- 3.4. RentalContractEvidences & DepositSettlements
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.RentalContractEvidences') AND name = N'DepositReceiptImageUrl')
    ALTER TABLE dbo.RentalContractEvidences ADD DepositReceiptImageUrl NVARCHAR(500) NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.DepositSettlements') AND name = N'RefundBankName')
    ALTER TABLE dbo.DepositSettlements ADD RefundBankName NVARCHAR(100) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.DepositSettlements') AND name = N'RefundAccountNumber')
    ALTER TABLE dbo.DepositSettlements ADD RefundAccountNumber VARCHAR(50) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.DepositSettlements') AND name = N'RefundAccountHolder')
    ALTER TABLE dbo.DepositSettlements ADD RefundAccountHolder NVARCHAR(150) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.DepositSettlements') AND name = N'RefundTransactionRef')
    ALTER TABLE dbo.DepositSettlements ADD RefundTransactionRef VARCHAR(100) NULL;

-- Cho phép HoldUntilDate là NULL (Hoàn cọc trực tiếp 100% ngay khi Manager đóng hợp đồng, không giữ cọc)
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'DepositSettlements' AND COLUMN_NAME = 'HoldUntilDate' AND IS_NULLABLE = 'NO')
BEGIN
    ALTER TABLE dbo.DepositSettlements ALTER COLUMN HoldUntilDate DATE NULL;
    PRINT N'[5/8] [CẬP NHẬT] Đã sửa cột HoldUntilDate thành NULLable (Hoàn cọc ngay khi đóng hợp đồng).';
END
PRINT N'[5/8] [OK] Cột hồ sơ chứng từ và hoàn cọc tự động Napas 24/7 đã sẵn sàng.';
GO

-- ====================================================================
-- PHẦN 4: TẠO CÁC BẢNG QUẢN LÝ MỚI
-- ====================================================================

-- 4.1. Bảng Báo cáo ca cá nhân Staff nộp Manager (StaffShiftReports)
IF OBJECT_ID(N'dbo.StaffShiftReports', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StaffShiftReports (
        ReportId            INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_StaffShiftReports PRIMARY KEY,
        StaffId             INT            NOT NULL CONSTRAINT FK_StaffShiftReports_Staff REFERENCES dbo.Users(UserId),
        ShiftDate           DATE           NOT NULL,
        ShiftNo             TINYINT        NOT NULL CONSTRAINT CK_StaffShiftReports_ShiftNo CHECK (ShiftNo BETWEEN 1 AND 3),
        HandoverCount       INT            NOT NULL CONSTRAINT DF_StaffShiftReports_Handover DEFAULT 0,
        ReturnCount         INT            NOT NULL CONSTRAINT DF_StaffShiftReports_Return DEFAULT 0,
        CollectedTotal      DECIMAL(14,2)  NOT NULL CONSTRAINT DF_StaffShiftReports_Collected DEFAULT 0,
        RefundTotal         DECIMAL(14,2)  NOT NULL CONSTRAINT DF_StaffShiftReports_Refund DEFAULT 0,
        ActivityCount       INT            NOT NULL CONSTRAINT DF_StaffShiftReports_Activity DEFAULT 0,
        StaffNote           NVARCHAR(1000) NULL,
        Status              NVARCHAR(20)   NOT NULL CONSTRAINT CK_StaffShiftReports_Status CHECK (Status IN (N'Submitted', N'Approved', N'NeedsRevision')),
        SubmittedAt         DATETIME2      NOT NULL,
        ReviewedByManagerId INT            NULL CONSTRAINT FK_StaffShiftReports_Manager REFERENCES dbo.Users(UserId),
        ReviewedAt          DATETIME2      NULL,
        ManagerNote         NVARCHAR(1000) NULL,
        CONSTRAINT UQ_StaffShiftReports_StaffShift UNIQUE (StaffId, ShiftDate, ShiftNo)
    );
    CREATE INDEX IX_StaffShiftReports_Status ON dbo.StaffShiftReports (Status, ShiftDate DESC);
    PRINT N'[6/8] [TẠO BẢNG] Đã tạo bảng StaffShiftReports thành công.';
END
ELSE
BEGIN
    PRINT N'[6/8] [OK] Bảng StaffShiftReports đã tồn tại.';
END
GO

-- 4.2. Bảng Cấu hình tham số hệ thống (SystemConfigs)
IF OBJECT_ID(N'dbo.SystemConfigs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SystemConfigs (
        ConfigKey           VARCHAR(50)    NOT NULL CONSTRAINT PK_SystemConfigs PRIMARY KEY,
        ConfigValue         NVARCHAR(MAX)  NOT NULL,
        Description         NVARCHAR(255)  NULL,
        UpdatedAt           DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
        UpdatedByUserId     INT            NULL
    );
    INSERT INTO dbo.SystemConfigs (ConfigKey, ConfigValue, Description)
    VALUES
        ('HOLD_TIMEOUT_MINUTES', '15', N'Thời gian giữ chỗ xe chờ thanh toán (phút)'),
        ('BUFFER_HOURS_BETWEEN_RENTALS', '2', N'Khoảng cách thời gian tối thiểu giữa 2 cuốc xe của cùng 1 xe (giờ)'),
        ('IdleAlertDays', '7', N'Số ngày xe lưu bãi chưa hoạt động để kích hoạt cảnh báo chăm sóc'),
        ('UrgentAlertDays', '14', N'Số ngày xe lưu bãi cảnh báo khẩn cấp (ắc quy, lốp)'),
        ('MaintenanceIntervalKm', '10000', N'Chu kỳ bảo dưỡng định kỳ tiêu chuẩn theo ODO (km)'),
        ('InspectionAlertDays', '30', N'Số ngày hệ thống tự động cảnh báo trước khi hết hạn đăng kiểm xe');
    PRINT N'[6/8] [TẠO BẢNG] Đã tạo bảng SystemConfigs thành công.';
END
ELSE
BEGIN
    PRINT N'[6/8] [OK] Bảng SystemConfigs đã tồn tại.';
END
GO

-- Xóa bỏ cấu hình giữ cọc phạt nguội (Hoàn cọc ngay khi Manager đóng hợp đồng)
DELETE FROM dbo.SystemConfigs WHERE ConfigKey = 'DEPOSIT_TRAFFIC_FINE_HOLD_DAYS';
PRINT N'[6/8] [DỌN DẸP] Đã loại bỏ tham số DEPOSIT_TRAFFIC_FINE_HOLD_DAYS trong SystemConfigs.';
GO

-- ====================================================================
-- PHẦN 5: CẬP NHẬT RÀNG BUỘC RENTALEXTENSIONS CHO PHÉP 'Cancelled'
-- ====================================================================
DECLARE @chkName SYSNAME, @sql NVARCHAR(400);
DECLARE chk_cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT cc.name
    FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.RentalExtensions') AND c.name = N'Status'
      AND cc.definition NOT LIKE N'%Cancelled%';
OPEN chk_cur;
FETCH NEXT FROM chk_cur INTO @chkName;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'ALTER TABLE dbo.RentalExtensions DROP CONSTRAINT ' + QUOTENAME(@chkName) + N';';
    EXEC sp_executesql @sql;
    FETCH NEXT FROM chk_cur INTO @chkName;
END
CLOSE chk_cur; DEALLOCATE chk_cur;

IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints cc
    JOIN sys.columns c ON c.object_id = cc.parent_object_id AND c.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.RentalExtensions') AND c.name = N'Status')
BEGIN
    ALTER TABLE dbo.RentalExtensions WITH CHECK ADD CONSTRAINT CK_RentalExtensions_Status
        CHECK (Status IN (N'Pending', N'Approved', N'Rejected', N'Cancelled'));
    PRINT N'[7/8] [RÀNG BUỘC] Đã cập nhật CK_RentalExtensions_Status cho phép Cancelled.';
END
GO

-- ====================================================================
-- PHẦN 6: THIẾT LẬP DỮ LIỆU MẪU ĐĂNG KIỂM XE ĐỂ PHỤC VỤ TEST
-- ====================================================================
UPDATE dbo.Vehicles SET InspectionDate = '2026-11-02' WHERE LicensePlate = '30H-999.11' AND (InspectionDate IS NULL OR InspectionDate < '2026-01-01');
UPDATE dbo.Vehicles SET InspectionDate = '2026-11-15' WHERE LicensePlate = '29AC-71195' AND (InspectionDate IS NULL OR InspectionDate < '2026-01-01');
UPDATE dbo.Vehicles SET InspectionDate = '2026-11-20' WHERE LicensePlate = '30K-678.90' AND (InspectionDate IS NULL OR InspectionDate < '2026-01-01');
UPDATE dbo.Vehicles SET InspectionDate = '2027-05-10' WHERE LicensePlate = '30G-555.22' AND InspectionDate IS NULL;
UPDATE dbo.Vehicles SET InspectionDate = '2027-08-15' WHERE LicensePlate = '30K-123.45' AND InspectionDate IS NULL;
PRINT N'[8/8] [DỮ LIỆU MẪU] Đã bảo đảm dữ liệu mốc đăng kiểm xe.';
GO

-- ====================================================================
-- PHẦN 7: ĐỒNG BỘ MÃ HÓA TIẾNG VIỆT (NVARCHAR) & KHẮC PHỤC LỖI PHÔNG CHỮ
-- ====================================================================
ALTER TABLE dbo.InspectionReports ALTER COLUMN CustomerSignature NVARCHAR(500) NULL;
ALTER TABLE dbo.PaymentTransactions ALTER COLUMN BankCode NVARCHAR(50) NULL;
ALTER TABLE dbo.Users ALTER COLUMN PhoneNumber NVARCHAR(50) NULL;
ALTER TABLE dbo.Bookings ALTER COLUMN LicensePlateSnapshot NVARCHAR(50) NULL;
ALTER TABLE dbo.AuditLogs ALTER COLUMN EntityName NVARCHAR(100) NULL;
ALTER TABLE dbo.DepositSettlements ALTER COLUMN RefundAccountNumber NVARCHAR(50) NULL;
ALTER TABLE dbo.DepositSettlements ALTER COLUMN RefundTransactionRef NVARCHAR(100) NULL;
ALTER TABLE dbo.CarBrands ALTER COLUMN LogoUrl NVARCHAR(500) NULL;
ALTER TABLE dbo.IncidentImages ALTER COLUMN PhotoUrl NVARCHAR(500) NULL;
ALTER TABLE dbo.InspectionImages ALTER COLUMN ImageUrl NVARCHAR(500) NULL;
ALTER TABLE dbo.VehicleImages ALTER COLUMN ImageUrl NVARCHAR(500) NULL;
ALTER TABLE dbo.RentalContractEvidences ALTER COLUMN ContractImageUrl NVARCHAR(500) NULL;
ALTER TABLE dbo.RentalContractEvidences ALTER COLUMN CitizenIdImageUrl NVARCHAR(500) NULL;
ALTER TABLE dbo.RentalContractEvidences ALTER COLUMN LicenseImageUrl NVARCHAR(500) NULL;
GO

UPDATE dbo.InspectionReports SET CustomerSignature = N'Nguyễn Văn Khách' WHERE CustomerSignature LIKE N'Nguy?n%';
UPDATE dbo.InspectionReports SET CustomerSignature = N'Đã xác nhận nghiệm thu trả xe' WHERE CustomerSignature LIKE N'%?%';
UPDATE dbo.PaymentTransactions SET BankCode = N'Hệ thống trạm' WHERE BankCode LIKE N'%?%';
UPDATE dbo.Users SET PhoneNumber = N'Chưa cập nhật' WHERE PhoneNumber LIKE N'%?%';
DELETE FROM dbo.SystemConfigs WHERE ConfigKey = 'BUFFER_HOURS_BETWEEN_RENTALS';
GO

PRINT N'----------------------------------------------------------------------';
PRINT N'==> HOÀN TẤT: CƠ SỞ DỮ LIỆU ĐÃ CHUẨN CHỈ 100% THEO PHIÊN BẢN FINAL!';
PRINT N'----------------------------------------------------------------------';
GO
