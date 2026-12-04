/*
 * Iter3 - Báo cáo ca cá nhân của Staff nộp cho Manager (BR-67, /staff/shift-report, /manager/shift-reports).
 * Staff không chọn ca: hệ thống tự lấy ca theo giờ (Ca 1 06-14, Ca 2 14-22, Ca 3 22-06) và chỉ tổng hợp
 * những việc chính staff đó đã làm (giao xe, nhận trả xe, thu tiền, quyết toán cọc, phụ phí, kiểm kê bãi, nhật ký khác).
 * Mỗi staff một báo cáo cho mỗi ca (UNIQUE StaffId + ShiftDate + ShiftNo); bị yêu cầu bổ sung thì nộp lại trên cùng dòng.
 *
 * Script chỉ TẠO MỚI bảng, không đụng dữ liệu cũ. An toàn khi chạy lại nhiều lần.
 *
 *   sqlcmd -S localhost,1433 -U sa -P <mat_khau> -C -d CarRentalDB -f 65001 -i docs\migration-iter3-staff-shift-reports.sql
 */
USE CarRentalDB;
GO

IF OBJECT_ID(N'dbo.StaffShiftReports', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StaffShiftReports (
        ReportId            INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_StaffShiftReports PRIMARY KEY,
        StaffId             INT            NOT NULL CONSTRAINT FK_StaffShiftReports_Staff REFERENCES dbo.Users(UserId),
        ShiftDate           DATE           NOT NULL,              -- ngày bắt đầu ca (ca 3 thuộc ngày bắt đầu lúc 22:00)
        ShiftNo             TINYINT        NOT NULL CONSTRAINT CK_StaffShiftReports_ShiftNo CHECK (ShiftNo BETWEEN 1 AND 3),
        HandoverCount       INT            NOT NULL CONSTRAINT DF_StaffShiftReports_Handover DEFAULT 0,
        ReturnCount         INT            NOT NULL CONSTRAINT DF_StaffShiftReports_Return DEFAULT 0,
        CollectedTotal      DECIMAL(14,2)  NOT NULL CONSTRAINT DF_StaffShiftReports_Collected DEFAULT 0, -- tiền thu: cọc + thu bù khi trả xe
        RefundTotal         DECIMAL(14,2)  NOT NULL CONSTRAINT DF_StaffShiftReports_Refund DEFAULT 0,    -- tiền hoàn cọc đã quyết toán
        ActivityCount       INT            NOT NULL CONSTRAINT DF_StaffShiftReports_Activity DEFAULT 0,  -- tổng số việc ghi nhận trong ca
        StaffNote           NVARCHAR(1000) NULL,
        Status              NVARCHAR(20)   NOT NULL CONSTRAINT CK_StaffShiftReports_Status CHECK (Status IN (N'Submitted', N'Approved', N'NeedsRevision')),
        SubmittedAt         DATETIME2      NOT NULL,
        ReviewedByManagerId INT            NULL CONSTRAINT FK_StaffShiftReports_Manager REFERENCES dbo.Users(UserId),
        ReviewedAt          DATETIME2      NULL,
        ManagerNote         NVARCHAR(1000) NULL,
        CONSTRAINT UQ_StaffShiftReports_StaffShift UNIQUE (StaffId, ShiftDate, ShiftNo)
    );
    CREATE INDEX IX_StaffShiftReports_Status ON dbo.StaffShiftReports (Status, ShiftDate DESC);
    PRINT N'Đã tạo bảng StaffShiftReports.';
END
GO
