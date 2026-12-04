-- ============================================================================
-- DỰ ÁN: HỆ THỐNG CHO THUÊ XE Ô TÔ TRỰC TUYẾN (aCRS - SWP391)
-- TÊN CSDL: CarRentalDB (SQL Server)
-- MÔ TẢ: Full SQL DDL Script (Gồm toàn bộ 28 bảng từ thiết kế gốc đến các bản
--        cập nhật Iteration 1, 2, 3 - Không bao gồm dữ liệu mẫu)
-- ============================================================================

USE [master];
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'CarRentalDB')
BEGIN
    CREATE DATABASE [CarRentalDB];
END
GO

USE [CarRentalDB];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- PHẦN 1: TẠO CẤU TRÚC CÁC BẢNG (28 TABLES)
-- ============================================================================

-- 1. Bảng Roles (Phân quyền người dùng: Admin, Manager, Staff, Customer)
CREATE TABLE [dbo].[Roles](
    [RoleId] [int] IDENTITY(1,1) NOT NULL,
    [RoleName] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](255) NULL,
    CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED ([RoleId] ASC),
    CONSTRAINT [UQ_Roles_RoleName] UNIQUE NONCLUSTERED ([RoleName] ASC)
);
GO

-- 2. Bảng Users (Tài khoản người dùng & Nhân sự, cập nhật thêm ca làm việc WorkShift)
CREATE TABLE [dbo].[Users](
    [UserId] [int] IDENTITY(1,1) NOT NULL,
    [RoleId] [int] NOT NULL,
    [FullName] [nvarchar](100) NOT NULL,
    [Email] [varchar](100) NOT NULL,
    [PhoneNumber] [varchar](20) NOT NULL,
    [PasswordHash] [varchar](255) NOT NULL,
    [GoogleId] [varchar](100) NULL,
    [IsEmailVerified] [bit] NOT NULL DEFAULT ((0)),
    [AccountStatus] [nvarchar](20) NOT NULL DEFAULT (N'Active'),
    [LockoutUntil] [datetime2](7) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    [WorkShift] [nvarchar](50) NOT NULL DEFAULT (N'Ca sáng'),
    CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED ([UserId] ASC),
    CONSTRAINT [UQ_Users_Email] UNIQUE NONCLUSTERED ([Email] ASC)
);
GO

-- 3. Bảng CustomerProfiles (Hồ sơ định danh khách hàng - CCCD)
CREATE TABLE [dbo].[CustomerProfiles](
    [CustomerId] [int] IDENTITY(1,1) NOT NULL,
    [UserId] [int] NOT NULL,
    [CitizenId] [varchar](20) NOT NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_CustomerProfiles] PRIMARY KEY CLUSTERED ([CustomerId] ASC),
    CONSTRAINT [UQ_CustomerProfiles_UserId] UNIQUE NONCLUSTERED ([UserId] ASC),
    CONSTRAINT [UQ_CustomerProfiles_CitizenId] UNIQUE NONCLUSTERED ([CitizenId] ASC)
);
GO

-- 4. Bảng AuditLogs (Nhật ký truy vết hoạt động hệ thống)
CREATE TABLE [dbo].[AuditLogs](
    [LogId] [int] IDENTITY(1,1) NOT NULL,
    [UserId] [int] NULL,
    [Action] [nvarchar](100) NOT NULL,
    [EntityName] [varchar](100) NOT NULL,
    [RecordId] [int] NULL,
    [IpAddress] [varchar](45) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_AuditLogs] PRIMARY KEY CLUSTERED ([LogId] ASC)
);
GO

-- 5. Bảng SystemConfigs (Cấu hình tham số vận hành hệ thống)
CREATE TABLE [dbo].[SystemConfigs](
    [ConfigKey] [varchar](50) NOT NULL,
    [UpdatedByUserId] [int] NULL,
    [ConfigValue] [nvarchar](500) NOT NULL,
    [Description] [nvarchar](255) NULL,
    [UpdatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_SystemConfigs] PRIMARY KEY CLUSTERED ([ConfigKey] ASC)
);
GO

-- 6. Bảng CarBrands (Hãng xe)
CREATE TABLE [dbo].[CarBrands](
    [BrandId] [int] IDENTITY(1,1) NOT NULL,
    [BrandName] [nvarchar](100) NOT NULL,
    [Country] [nvarchar](100) NOT NULL,
    [LogoUrl] [varchar](500) NULL,
    CONSTRAINT [PK_CarBrands] PRIMARY KEY CLUSTERED ([BrandId] ASC),
    CONSTRAINT [UQ_CarBrands_BrandName] UNIQUE NONCLUSTERED ([BrandName] ASC)
);
GO

-- 7. Bảng CarTypes (Kiểu dáng xe: Sedan, SUV, MPV, Crossover, Hatchback...)
CREATE TABLE [dbo].[CarTypes](
    [TypeId] [int] IDENTITY(1,1) NOT NULL,
    [TypeName] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](255) NULL,
    CONSTRAINT [PK_CarTypes] PRIMARY KEY CLUSTERED ([TypeId] ASC),
    CONSTRAINT [UQ_CarTypes_TypeName] UNIQUE NONCLUSTERED ([TypeName] ASC)
);
GO

-- 8. Bảng SeatingCapacities (Số chỗ ngồi)
CREATE TABLE [dbo].[SeatingCapacities](
    [CapacityId] [int] IDENTITY(1,1) NOT NULL,
    [SeatCount] [int] NOT NULL,
    CONSTRAINT [PK_SeatingCapacities] PRIMARY KEY CLUSTERED ([CapacityId] ASC),
    CONSTRAINT [UQ_SeatingCapacities_SeatCount] UNIQUE NONCLUSTERED ([SeatCount] ASC)
);
GO

-- 9. Bảng RentalPolicies (Chính sách cho thuê & Đặt cọc)
CREATE TABLE [dbo].[RentalPolicies](
    [PolicyId] [int] IDENTITY(1,1) NOT NULL,
    [CreatedByManagerId] [int] NULL,
    [PolicyName] [nvarchar](100) NOT NULL,
    [MinRentalHours] [int] NOT NULL DEFAULT ((4)),
    [BufferHours] [int] NOT NULL DEFAULT ((2)),
    [DepositAmount] [decimal](12, 2) NOT NULL DEFAULT ((5000000.00)),
    [LateFeePerHour] [decimal](12, 2) NOT NULL DEFAULT ((100000.00)),
    [CancellationRules] [nvarchar](1000) NULL,
    [Status] [nvarchar](20) NOT NULL DEFAULT (N'Active'),
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_RentalPolicies] PRIMARY KEY CLUSTERED ([PolicyId] ASC)
);
GO

-- 10. Bảng VehicleModels (Mẫu xe / Dòng xe)
CREATE TABLE [dbo].[VehicleModels](
    [ModelId] [int] IDENTITY(1,1) NOT NULL,
    [BrandId] [int] NOT NULL,
    [TypeId] [int] NOT NULL,
    [CapacityId] [int] NOT NULL,
    [PolicyId] [int] NOT NULL,
    [ModelName] [nvarchar](100) NOT NULL,
    [ModelYear] [int] NOT NULL,
    [Transmission] [nvarchar](20) NOT NULL,
    [FuelType] [nvarchar](20) NOT NULL,
    [FuelConsumption] [nvarchar](50) NULL,
    CONSTRAINT [PK_VehicleModels] PRIMARY KEY CLUSTERED ([ModelId] ASC)
);
GO

-- 11. Bảng RentalPriceConfigs (Cấu hình bảng giá thuê theo dòng xe)
CREATE TABLE [dbo].[RentalPriceConfigs](
    [PriceConfigId] [int] IDENTITY(1,1) NOT NULL,
    [ModelId] [int] NOT NULL,
    [BasePriceDaily] [decimal](12, 2) NOT NULL,
    [BasePriceHourly] [decimal](12, 2) NOT NULL,
    [WeekendSurcharge] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [HolidaySurcharge] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [EffectiveFrom] [datetime2](7) NOT NULL,
    [EffectiveTo] [datetime2](7) NOT NULL,
    [Status] [nvarchar](20) NOT NULL DEFAULT (N'Active'),
    CONSTRAINT [PK_RentalPriceConfigs] PRIMARY KEY CLUSTERED ([PriceConfigId] ASC)
);
GO

-- 12. Bảng Vehicles (Phương tiện thực tế - cập nhật thêm hạn đăng kiểm, số khung, số máy)
CREATE TABLE [dbo].[Vehicles](
    [VehicleId] [int] IDENTITY(1,1) NOT NULL,
    [ModelId] [int] NOT NULL,
    [LicensePlate] [varchar](20) NOT NULL,
    [Color] [nvarchar](50) NOT NULL,
    [CurrentOdo] [int] NOT NULL DEFAULT ((0)),
    [CurrentFuelPercent] [int] NOT NULL DEFAULT ((100)),
    [VehicleStatus] [nvarchar](30) NOT NULL DEFAULT (N'Available'),
    [ParkingLocation] [nvarchar](100) NOT NULL DEFAULT (N'Bãi xe trung tâm'),
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    [InspectionDate] [date] NULL,
    [ChassisNumber] [varchar](50) NULL,
    [EngineNumber] [varchar](50) NULL,
    CONSTRAINT [PK_Vehicles] PRIMARY KEY CLUSTERED ([VehicleId] ASC),
    CONSTRAINT [UQ_Vehicles_LicensePlate] UNIQUE NONCLUSTERED ([LicensePlate] ASC)
);
GO

-- 13. Bảng VehicleImages (Hình ảnh thực tế của từng xe)
CREATE TABLE [dbo].[VehicleImages](
    [ImageId] [int] IDENTITY(1,1) NOT NULL,
    [VehicleId] [int] NOT NULL,
    [ImageUrl] [varchar](500) NOT NULL,
    [IsPrimary] [bit] NOT NULL DEFAULT ((0)),
    CONSTRAINT [PK_VehicleImages] PRIMARY KEY CLUSTERED ([ImageId] ASC)
);
GO

-- 14. Bảng VehicleMaintenances (Lịch sử và kế hoạch bảo dưỡng định kỳ)
CREATE TABLE [dbo].[VehicleMaintenances](
    [MaintenanceId] [int] IDENTITY(1,1) NOT NULL,
    [VehicleId] [int] NOT NULL,
    [MaintenanceType] [nvarchar](100) NOT NULL,
    [OdoAtService] [int] NOT NULL,
    [Cost] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [ServiceDate] [date] NOT NULL,
    [NextDueOdo] [int] NOT NULL,
    [Status] [nvarchar](30) NOT NULL DEFAULT (N'Completed'),
    CONSTRAINT [PK_VehicleMaintenances] PRIMARY KEY CLUSTERED ([MaintenanceId] ASC)
);
GO

-- 15. Bảng StaffStationAssignments (Phân công trạm/bãi xe cho nhân viên Staff)
CREATE TABLE [dbo].[StaffStationAssignments](
    [AssignmentId] [int] IDENTITY(1,1) NOT NULL,
    [StaffUserId] [int] NOT NULL,
    [StationName] [nvarchar](100) NOT NULL,
    [AssignedByManagerId] [int] NULL,
    [AssignedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_StaffStationAssignments] PRIMARY KEY CLUSTERED ([AssignmentId] ASC),
    CONSTRAINT [UQ_StaffStationAssignments] UNIQUE NONCLUSTERED ([StaffUserId] ASC, [StationName] ASC)
);
GO

-- 16. Bảng DailyLotInspections (Kiểm kê xe tại bãi hằng ngày của Staff)
CREATE TABLE [dbo].[DailyLotInspections](
    [InspectionId] [int] IDENTITY(1,1) NOT NULL,
    [VehicleId] [int] NOT NULL,
    [StaffId] [int] NOT NULL,
    [OdoReading] [int] NOT NULL,
    [FuelPercent] [int] NOT NULL,
    [ExteriorCondition] [nvarchar](max) NULL,
    [InteriorCondition] [nvarchar](max) NULL,
    [IssuesNoted] [nvarchar](max) NULL,
    [InspectedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_DailyLotInspections] PRIMARY KEY CLUSTERED ([InspectionId] ASC)
);
GO

-- 17. Bảng DailyLotInspectionImages (Ảnh minh chứng kiểm kê xe tại bãi)
CREATE TABLE [dbo].[DailyLotInspectionImages](
    [ImageId] [int] IDENTITY(1,1) NOT NULL,
    [InspectionId] [int] NOT NULL,
    [ImageUrl] [nvarchar](500) NOT NULL,
    CONSTRAINT [PK_DailyLotInspectionImages] PRIMARY KEY CLUSTERED ([ImageId] ASC)
);
GO

-- 18. Bảng Bookings (Đơn đặt xe & Hợp đồng thuê xe - cập nhật Snapshot thông tin xe)
CREATE TABLE [dbo].[Bookings](
    [BookingId] [int] IDENTITY(1,1) NOT NULL,
    [BookingCode] [varchar](20) NOT NULL,
    [CustomerId] [int] NOT NULL,
    [VehicleId] [int] NOT NULL,
    [PolicyId] [int] NOT NULL,
    [PickupDateTime] [datetime2](7) NOT NULL,
    [ReturnDateTime] [datetime2](7) NOT NULL,
    [ActualPickupDateTime] [datetime2](7) NULL,
    [ActualReturnDateTime] [datetime2](7) NULL,
    [PickupLocation] [nvarchar](200) NOT NULL,
    [ReturnLocation] [nvarchar](200) NOT NULL,
    [DeliveryFee] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [RentalAmount] [decimal](12, 2) NOT NULL,
    [DepositAmount] [decimal](12, 2) NOT NULL,
    [TotalAmount] [decimal](12, 2) NOT NULL,
    [BookingStatus] [nvarchar](30) NOT NULL DEFAULT (N'PendingPayment'),
    [PaymentHoldExpiresAt] [datetime2](7) NOT NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    [VehicleModelSnapshot] [nvarchar](150) NULL,
    [LicensePlateSnapshot] [varchar](50) NULL,
    CONSTRAINT [PK_Bookings] PRIMARY KEY CLUSTERED ([BookingId] ASC),
    CONSTRAINT [UQ_Bookings_BookingCode] UNIQUE NONCLUSTERED ([BookingCode] ASC)
);
GO

-- 19. Bảng RentalContractEvidences (Hồ sơ pháp lý lúc bàn giao: CCCD, GPLX, Hợp đồng, Biên lai cọc)
CREATE TABLE [dbo].[RentalContractEvidences](
    [EvidenceId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [UploadedByStaffId] [int] NOT NULL,
    [ContractImageUrl] [varchar](500) NULL,
    [CitizenIdImageUrl] [varchar](500) NOT NULL,
    [LicenseImageUrl] [varchar](500) NOT NULL,
    [DepositReceiptImageUrl] [nvarchar](500) NULL,
    [UploadedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    [Notes] [nvarchar](500) NULL,
    CONSTRAINT [PK_RentalContractEvidences] PRIMARY KEY CLUSTERED ([EvidenceId] ASC),
    CONSTRAINT [UQ_RentalContractEvidences_BookingId] UNIQUE NONCLUSTERED ([BookingId] ASC)
);
GO

-- 20. Bảng PaymentTransactions (Lịch sử giao dịch tài chính: VNPay, VietQR, Napas 24/7 Payout)
CREATE TABLE [dbo].[PaymentTransactions](
    [TransactionId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [TransactionRef] [varchar](100) NOT NULL,
    [PaymentMethod] [nvarchar](50) NOT NULL DEFAULT (N'VNPay'),
    [TransactionType] [nvarchar](50) NOT NULL,
    [Amount] [decimal](12, 2) NOT NULL,
    [TransactionStatus] [nvarchar](30) NOT NULL DEFAULT (N'Pending'),
    [BankCode] [varchar](20) NULL,
    [PayDate] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_PaymentTransactions] PRIMARY KEY CLUSTERED ([TransactionId] ASC),
    CONSTRAINT [UQ_PaymentTransactions_TransactionRef] UNIQUE NONCLUSTERED ([TransactionRef] ASC)
);
GO

-- 21. Bảng InspectionReports (Biên bản kiểm tra xe lúc Bàn giao PreHandover & Thu hồi Return)
CREATE TABLE [dbo].[InspectionReports](
    [InspectionId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [VehicleId] [int] NOT NULL,
    [StaffId] [int] NOT NULL,
    [InspectionType] [nvarchar](30) NOT NULL,
    [OdoReading] [int] NOT NULL,
    [FuelPercent] [int] NOT NULL,
    [ExteriorCondition] [nvarchar](1000) NULL,
    [InteriorCondition] [nvarchar](1000) NULL,
    [ExistingDamage] [nvarchar](1000) NULL,
    [CustomerSignature] [varchar](500) NULL,
    [InspectedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_InspectionReports] PRIMARY KEY CLUSTERED ([InspectionId] ASC)
);
GO

-- 22. Bảng InspectionImages (Hình ảnh đa góc độ của biên bản bàn giao / thu hồi xe)
CREATE TABLE [dbo].[InspectionImages](
    [ImageId] [int] IDENTITY(1,1) NOT NULL,
    [InspectionId] [int] NOT NULL,
    [PhotoAngle] [nvarchar](50) NOT NULL,
    [ImageUrl] [varchar](500) NOT NULL,
    [Description] [nvarchar](255) NULL,
    CONSTRAINT [PK_InspectionImages] PRIMARY KEY CLUSTERED ([ImageId] ASC)
);
GO

-- 23. Bảng ExtraCharges (Phụ phí phát sinh khi thu hồi xe: Trễ giờ, Vệ sinh, Hút thuốc...)
CREATE TABLE [dbo].[ExtraCharges](
    [ChargeId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [RecordedByStaffId] [int] NOT NULL,
    [ChargeType] [nvarchar](50) NOT NULL,
    [Amount] [decimal](12, 2) NOT NULL,
    [Description] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_ExtraCharges] PRIMARY KEY CLUSTERED ([ChargeId] ASC)
);
GO

-- 24. Bảng IncidentDamageCases (Hồ sơ sự cố, hư hại & hướng xử lý SelfResolved / ManagerAssisted)
CREATE TABLE [dbo].[IncidentDamageCases](
    [CaseId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [ApprovedByManagerId] [int] NULL,
    [IncidentType] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](1000) NOT NULL,
    [IncidentDateTime] [datetime2](7) NOT NULL,
    [Status] [nvarchar](30) NOT NULL DEFAULT (N'Pending'),
    [EstimatedRepairCost] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [ApprovedRepairCost] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [ManagerNote] [nvarchar](1000) NULL,
    [ResolutionType] [nvarchar](50) NULL,
    [ResolutionNote] [nvarchar](1000) NULL,
    [RepairedPhotoUrl] [nvarchar](500) NULL,
    [InvoicePhotoUrl] [nvarchar](500) NULL,
    CONSTRAINT [PK_IncidentDamageCases] PRIMARY KEY CLUSTERED ([CaseId] ASC)
);
GO

-- 25. Bảng IncidentImages (Hình ảnh hiện trường sự cố)
CREATE TABLE [dbo].[IncidentImages](
    [ImageId] [int] IDENTITY(1,1) NOT NULL,
    [CaseId] [int] NOT NULL,
    [PhotoUrl] [varchar](500) NOT NULL,
    [Description] [nvarchar](255) NULL,
    CONSTRAINT [PK_IncidentImages] PRIMARY KEY CLUSTERED ([ImageId] ASC)
);
GO

-- 26. Bảng DepositSettlements (Quyết toán & Hoàn trả tiền cọc tự động qua Napas 24/7)
CREATE TABLE [dbo].[DepositSettlements](
    [SettlementId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [ProcessedByStaffId] [int] NOT NULL,
    [ApprovedByManagerId] [int] NULL,
    [InitialDeposit] [decimal](12, 2) NOT NULL,
    [DeductedCharges] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [DeductedDamage] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [DeductedTrafficFine] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
    [RefundAmount] [decimal](12, 2) NOT NULL,
    [HoldUntilDate] [date] NOT NULL,
    [TrafficFineChecked] [bit] NOT NULL DEFAULT ((0)),
    [TrafficFineDetails] [nvarchar](500) NULL,
    [SettlementStatus] [nvarchar](30) NOT NULL DEFAULT (N'HoldingForTrafficFine'),
    [StaffSettledAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    [ManagerRefundedAt] [datetime2](7) NULL,
    [RefundBankName] [nvarchar](100) NULL,
    [RefundAccountNumber] [varchar](50) NULL,
    [RefundAccountHolder] [nvarchar](100) NULL,
    [RefundTransactionRef] [varchar](100) NULL,
    CONSTRAINT [PK_DepositSettlements] PRIMARY KEY CLUSTERED ([SettlementId] ASC),
    CONSTRAINT [UQ_DepositSettlements_BookingId] UNIQUE NONCLUSTERED ([BookingId] ASC)
);
GO

-- 27. Bảng RentalExtensions (Yêu cầu gia hạn thời gian thuê xe)
CREATE TABLE [dbo].[RentalExtensions](
    [ExtensionId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [RequestedReturnDateTime] [datetime2](7) NOT NULL,
    [ExtraHours] [int] NOT NULL,
    [ExtraAmount] [decimal](12, 2) NOT NULL,
    [Status] [nvarchar](20) NOT NULL DEFAULT (N'Pending'),
    [RequestedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    [ReviewedByStaffId] [int] NULL,
    [ReviewedAt] [datetime2](7) NULL,
    [CustomerNote] [nvarchar](500) NULL,
    [ManagerNote] [nvarchar](500) NULL,
    CONSTRAINT [PK_RentalExtensions] PRIMARY KEY CLUSTERED ([ExtensionId] ASC)
);
GO

-- 28. Bảng TripReviews (Đánh giá & Nhận xét của khách hàng sau chuyến đi)
CREATE TABLE [dbo].[TripReviews](
    [ReviewId] [int] IDENTITY(1,1) NOT NULL,
    [BookingId] [int] NOT NULL,
    [CustomerId] [int] NOT NULL,
    [Rating] [int] NOT NULL,
    [Comment] [nvarchar](1000) NULL,
    [ReviewDate] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_TripReviews] PRIMARY KEY CLUSTERED ([ReviewId] ASC),
    CONSTRAINT [UQ_TripReviews_BookingId] UNIQUE NONCLUSTERED ([BookingId] ASC)
);
GO

-- ============================================================================
-- PHẦN 2: RÀNG BUỘC KHÓA NGOẠI (FOREIGN KEY CONSTRAINTS - 40 FKs)
-- ============================================================================

-- Users & Profiles
ALTER TABLE [dbo].[Users] WITH CHECK ADD CONSTRAINT [FK_Users_Roles]
    FOREIGN KEY([RoleId]) REFERENCES [dbo].[Roles] ([RoleId]);
GO

ALTER TABLE [dbo].[CustomerProfiles] WITH CHECK ADD CONSTRAINT [FK_CustomerProfiles_Users]
    FOREIGN KEY([UserId]) REFERENCES [dbo].[Users] ([UserId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[AuditLogs] WITH CHECK ADD CONSTRAINT [FK_AuditLogs_Users]
    FOREIGN KEY([UserId]) REFERENCES [dbo].[Users] ([UserId]) ON DELETE SET NULL;
GO

ALTER TABLE [dbo].[SystemConfigs] WITH CHECK ADD CONSTRAINT [FK_SystemConfigs_Users]
    FOREIGN KEY([UpdatedByUserId]) REFERENCES [dbo].[Users] ([UserId]) ON DELETE SET NULL;
GO

-- Policies, Models & Vehicles
ALTER TABLE [dbo].[RentalPolicies] WITH CHECK ADD CONSTRAINT [FK_RentalPolicies_Users]
    FOREIGN KEY([CreatedByManagerId]) REFERENCES [dbo].[Users] ([UserId]) ON DELETE SET NULL;
GO

ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [FK_Models_Brands]
    FOREIGN KEY([BrandId]) REFERENCES [dbo].[CarBrands] ([BrandId]);
GO

ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [FK_Models_Types]
    FOREIGN KEY([TypeId]) REFERENCES [dbo].[CarTypes] ([TypeId]);
GO

ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [FK_Models_Capacities]
    FOREIGN KEY([CapacityId]) REFERENCES [dbo].[SeatingCapacities] ([CapacityId]);
GO

ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [FK_Models_Policies]
    FOREIGN KEY([PolicyId]) REFERENCES [dbo].[RentalPolicies] ([PolicyId]);
GO

ALTER TABLE [dbo].[RentalPriceConfigs] WITH CHECK ADD CONSTRAINT [FK_PriceConfigs_Models]
    FOREIGN KEY([ModelId]) REFERENCES [dbo].[VehicleModels] ([ModelId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[Vehicles] WITH CHECK ADD CONSTRAINT [FK_Vehicles_Models]
    FOREIGN KEY([ModelId]) REFERENCES [dbo].[VehicleModels] ([ModelId]);
GO

ALTER TABLE [dbo].[VehicleImages] WITH CHECK ADD CONSTRAINT [FK_VehicleImages_Vehicles]
    FOREIGN KEY([VehicleId]) REFERENCES [dbo].[Vehicles] ([VehicleId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[VehicleMaintenances] WITH CHECK ADD CONSTRAINT [FK_Maintenances_Vehicles]
    FOREIGN KEY([VehicleId]) REFERENCES [dbo].[Vehicles] ([VehicleId]) ON DELETE CASCADE;
GO

-- Staff Station Assignments & Daily Lot Inspections
ALTER TABLE [dbo].[StaffStationAssignments] WITH CHECK ADD CONSTRAINT [FK_StaffStationAssignments_Staff]
    FOREIGN KEY([StaffUserId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[StaffStationAssignments] WITH CHECK ADD CONSTRAINT [FK_StaffStationAssignments_Manager]
    FOREIGN KEY([AssignedByManagerId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[DailyLotInspections] WITH CHECK ADD CONSTRAINT [FK_DailyLotInspections_Vehicles]
    FOREIGN KEY([VehicleId]) REFERENCES [dbo].[Vehicles] ([VehicleId]);
GO

ALTER TABLE [dbo].[DailyLotInspections] WITH CHECK ADD CONSTRAINT [FK_DailyLotInspections_Users]
    FOREIGN KEY([StaffId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[DailyLotInspectionImages] WITH CHECK ADD CONSTRAINT [FK_DailyLotInspectionImages_DailyLotInspections]
    FOREIGN KEY([InspectionId]) REFERENCES [dbo].[DailyLotInspections] ([InspectionId]) ON DELETE CASCADE;
GO

-- Bookings & Related Operations
ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [FK_Bookings_Customer]
    FOREIGN KEY([CustomerId]) REFERENCES [dbo].[CustomerProfiles] ([CustomerId]);
GO

ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [FK_Bookings_Vehicle]
    FOREIGN KEY([VehicleId]) REFERENCES [dbo].[Vehicles] ([VehicleId]);
GO

ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [FK_Bookings_Policy]
    FOREIGN KEY([PolicyId]) REFERENCES [dbo].[RentalPolicies] ([PolicyId]);
GO

ALTER TABLE [dbo].[RentalContractEvidences] WITH CHECK ADD CONSTRAINT [FK_ContractEvidences_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[RentalContractEvidences] WITH CHECK ADD CONSTRAINT [FK_ContractEvidences_Staff]
    FOREIGN KEY([UploadedByStaffId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[PaymentTransactions] WITH CHECK ADD CONSTRAINT [FK_Payments_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[InspectionReports] WITH CHECK ADD CONSTRAINT [FK_Inspections_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]);
GO

ALTER TABLE [dbo].[InspectionReports] WITH CHECK ADD CONSTRAINT [FK_Inspections_Vehicles]
    FOREIGN KEY([VehicleId]) REFERENCES [dbo].[Vehicles] ([VehicleId]);
GO

ALTER TABLE [dbo].[InspectionReports] WITH CHECK ADD CONSTRAINT [FK_Inspections_Staff]
    FOREIGN KEY([StaffId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[InspectionImages] WITH CHECK ADD CONSTRAINT [FK_InspImages_Inspections]
    FOREIGN KEY([InspectionId]) REFERENCES [dbo].[InspectionReports] ([InspectionId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[ExtraCharges] WITH CHECK ADD CONSTRAINT [FK_Charges_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[ExtraCharges] WITH CHECK ADD CONSTRAINT [FK_Charges_Staff]
    FOREIGN KEY([RecordedByStaffId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[IncidentDamageCases] WITH CHECK ADD CONSTRAINT [FK_Incidents_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[IncidentDamageCases] WITH CHECK ADD CONSTRAINT [FK_Incidents_Manager]
    FOREIGN KEY([ApprovedByManagerId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[IncidentImages] WITH CHECK ADD CONSTRAINT [FK_IncidentImages_Cases]
    FOREIGN KEY([CaseId]) REFERENCES [dbo].[IncidentDamageCases] ([CaseId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [FK_Settlements_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [FK_Settlements_Staff]
    FOREIGN KEY([ProcessedByStaffId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [FK_Settlements_Manager]
    FOREIGN KEY([ApprovedByManagerId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[RentalExtensions] WITH CHECK ADD CONSTRAINT [FK_Extensions_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[RentalExtensions] WITH CHECK ADD CONSTRAINT [FK_Extensions_Staff]
    FOREIGN KEY([ReviewedByStaffId]) REFERENCES [dbo].[Users] ([UserId]);
GO

ALTER TABLE [dbo].[TripReviews] WITH CHECK ADD CONSTRAINT [FK_TripReviews_Bookings]
    FOREIGN KEY([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]) ON DELETE CASCADE;
GO

ALTER TABLE [dbo].[TripReviews] WITH CHECK ADD CONSTRAINT [FK_TripReviews_Customer]
    FOREIGN KEY([CustomerId]) REFERENCES [dbo].[CustomerProfiles] ([CustomerId]);
GO

-- ============================================================================
-- PHẦN 3: RÀNG BUỘC KIỂM TRA DỮ LIỆU (CHECK CONSTRAINTS - 50 CHECKs)
-- ============================================================================

-- Users
ALTER TABLE [dbo].[Users] WITH CHECK ADD CONSTRAINT [CK_Users_AccountStatus]
    CHECK ([AccountStatus]=N'Inactive' OR [AccountStatus]=N'Locked' OR [AccountStatus]=N'Active');
GO

-- SeatingCapacities
ALTER TABLE [dbo].[SeatingCapacities] WITH CHECK ADD CONSTRAINT [CK_SeatingCapacities_SeatCount]
    CHECK ([SeatCount]>=(2) AND [SeatCount]<=(45));
GO

-- RentalPolicies
ALTER TABLE [dbo].[RentalPolicies] WITH CHECK ADD CONSTRAINT [CK_RentalPolicies_MinRentalHours] CHECK ([MinRentalHours]>=(1));
ALTER TABLE [dbo].[RentalPolicies] WITH CHECK ADD CONSTRAINT [CK_RentalPolicies_BufferHours] CHECK ([BufferHours]>=(0));
ALTER TABLE [dbo].[RentalPolicies] WITH CHECK ADD CONSTRAINT [CK_RentalPolicies_DepositAmount] CHECK ([DepositAmount]>=(0));
ALTER TABLE [dbo].[RentalPolicies] WITH CHECK ADD CONSTRAINT [CK_RentalPolicies_LateFeePerHour] CHECK ([LateFeePerHour]>=(0));
ALTER TABLE [dbo].[RentalPolicies] WITH CHECK ADD CONSTRAINT [CK_RentalPolicies_Status]
    CHECK ([Status]=N'Inactive' OR [Status]=N'Active');
GO

-- VehicleModels
ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [CK_VehicleModels_ModelYear]
    CHECK ([ModelYear]>=(2000) AND [ModelYear]<=(2030));
ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [CK_VehicleModels_Transmission]
    CHECK ([Transmission]=N'Manual' OR [Transmission]=N'Automatic');
ALTER TABLE [dbo].[VehicleModels] WITH CHECK ADD CONSTRAINT [CK_VehicleModels_FuelType]
    CHECK ([FuelType]=N'Hybrid' OR [FuelType]=N'Electric' OR [FuelType]=N'Diesel' OR [FuelType]=N'Gasoline');
GO

-- RentalPriceConfigs
ALTER TABLE [dbo].[RentalPriceConfigs] WITH CHECK ADD CONSTRAINT [CK_RentalPriceConfigs_BasePriceDaily] CHECK ([BasePriceDaily]>(0));
ALTER TABLE [dbo].[RentalPriceConfigs] WITH CHECK ADD CONSTRAINT [CK_RentalPriceConfigs_BasePriceHourly] CHECK ([BasePriceHourly]>(0));
ALTER TABLE [dbo].[RentalPriceConfigs] WITH CHECK ADD CONSTRAINT [CK_RentalPriceConfigs_WeekendSurcharge] CHECK ([WeekendSurcharge]>=(0));
ALTER TABLE [dbo].[RentalPriceConfigs] WITH CHECK ADD CONSTRAINT [CK_RentalPriceConfigs_HolidaySurcharge] CHECK ([HolidaySurcharge]>=(0));
ALTER TABLE [dbo].[RentalPriceConfigs] WITH CHECK ADD CONSTRAINT [CK_RentalPriceConfigs_Status]
    CHECK ([Status]=N'Disabled' OR [Status]=N'Expired' OR [Status]=N'Active');
GO

-- Vehicles (Đã cập nhật thêm trạng thái Deleted)
ALTER TABLE [dbo].[Vehicles] WITH CHECK ADD CONSTRAINT [CK_Vehicles_CurrentOdo] CHECK ([CurrentOdo]>=(0));
ALTER TABLE [dbo].[Vehicles] WITH CHECK ADD CONSTRAINT [CK_Vehicles_CurrentFuelPercent] CHECK ([CurrentFuelPercent]>=(0) AND [CurrentFuelPercent]<=(100));
ALTER TABLE [dbo].[Vehicles] WITH CHECK ADD CONSTRAINT [CK_Vehicles_VehicleStatus]
    CHECK ([VehicleStatus]=N'Deleted' OR [VehicleStatus]=N'Inactive' OR [VehicleStatus]=N'Cleaning'
        OR [VehicleStatus]=N'Maintenance' OR [VehicleStatus]=N'Rented' OR [VehicleStatus]=N'Reserved'
        OR [VehicleStatus]=N'Available');
GO

-- VehicleMaintenances
ALTER TABLE [dbo].[VehicleMaintenances] WITH CHECK ADD CONSTRAINT [CK_VehicleMaintenances_OdoAtService] CHECK ([OdoAtService]>=(0));
ALTER TABLE [dbo].[VehicleMaintenances] WITH CHECK ADD CONSTRAINT [CK_VehicleMaintenances_Cost] CHECK ([Cost]>=(0));
ALTER TABLE [dbo].[VehicleMaintenances] WITH CHECK ADD CONSTRAINT [CHK_NextDueOdo] CHECK ([NextDueOdo]>[OdoAtService]);
ALTER TABLE [dbo].[VehicleMaintenances] WITH CHECK ADD CONSTRAINT [CK_VehicleMaintenances_Status]
    CHECK ([Status]=N'Completed' OR [Status]=N'InProgress' OR [Status]=N'Scheduled');
GO

-- Bookings
ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [CK_Bookings_DeliveryFee] CHECK ([DeliveryFee]>=(0));
ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [CK_Bookings_RentalAmount] CHECK ([RentalAmount]>=(0));
ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [CK_Bookings_DepositAmount] CHECK ([DepositAmount]>=(0));
ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [CK_Bookings_TotalAmount] CHECK ([TotalAmount]>=(0));
ALTER TABLE [dbo].[Bookings] WITH CHECK ADD CONSTRAINT [CK_Bookings_BookingStatus]
    CHECK ([BookingStatus]=N'Cancelled' OR [BookingStatus]=N'Completed' OR [BookingStatus]=N'InProgress'
        OR [BookingStatus]=N'Confirmed' OR [BookingStatus]=N'PendingPayment');
GO

-- PaymentTransactions (Đã cập nhật đầy đủ các loại giao dịch thuê xe, đặt cọc, phụ phí, bồi thường và hoàn cọc Napas 24/7)
ALTER TABLE [dbo].[PaymentTransactions] WITH CHECK ADD CONSTRAINT [CK_PaymentTransactions_Amount] CHECK ([Amount]>(0));
ALTER TABLE [dbo].[PaymentTransactions] WITH CHECK ADD CONSTRAINT [CK_PaymentTransactions_Status]
    CHECK ([TransactionStatus]=N'Failed' OR [TransactionStatus]=N'Success' OR [TransactionStatus]=N'Pending');
ALTER TABLE [dbo].[PaymentTransactions] WITH CHECK ADD CONSTRAINT [CK_PaymentTransactions_TransactionType]
    CHECK ([TransactionType]=N'Full_Pay' OR [TransactionType]=N'RENTAL_PAYMENT'
        OR [TransactionType]=N'Deposit_Pay' OR [TransactionType]=N'DEPOSIT_PAYMENT'
        OR [TransactionType]=N'Extra_Charge_Pay' OR [TransactionType]=N'EXTRA_COMPENSATION'
        OR [TransactionType]=N'COMPENSATION_PAYMENT' OR [TransactionType]=N'Settlement_Refund'
        OR [TransactionType]=N'DEPOSIT_REFUND' OR [TransactionType]=N'REFUND');
GO

-- InspectionReports & InspectionImages (Đã cập nhật thêm góc chụp Undercarriage & Engine)
ALTER TABLE [dbo].[InspectionReports] WITH CHECK ADD CONSTRAINT [CK_InspectionReports_OdoReading] CHECK ([OdoReading]>=(0));
ALTER TABLE [dbo].[InspectionReports] WITH CHECK ADD CONSTRAINT [CK_InspectionReports_FuelPercent] CHECK ([FuelPercent]>=(0) AND [FuelPercent]<=(100));
ALTER TABLE [dbo].[InspectionReports] WITH CHECK ADD CONSTRAINT [CK_InspectionReports_InspectionType]
    CHECK ([InspectionType]=N'Return' OR [InspectionType]=N'PreHandover');
ALTER TABLE [dbo].[InspectionImages] WITH CHECK ADD CONSTRAINT [CK_InspectionImages_PhotoAngle]
    CHECK ([PhotoAngle]=N'Engine' OR [PhotoAngle]=N'Undercarriage' OR [PhotoAngle]=N'DamageDetail'
        OR [PhotoAngle]=N'Dashboard' OR [PhotoAngle]=N'Interior' OR [PhotoAngle]=N'RightSide'
        OR [PhotoAngle]=N'LeftSide' OR [PhotoAngle]=N'Rear' OR [PhotoAngle]=N'Front');
GO

-- ExtraCharges
ALTER TABLE [dbo].[ExtraCharges] WITH CHECK ADD CONSTRAINT [CK_ExtraCharges_Amount] CHECK ([Amount]>(0));
ALTER TABLE [dbo].[ExtraCharges] WITH CHECK ADD CONSTRAINT [CK_ExtraCharges_ChargeType]
    CHECK ([ChargeType]=N'Other' OR [ChargeType]=N'SmokingViolationFee' OR [ChargeType]=N'CleaningFee'
        OR [ChargeType]=N'FuelShortageFee' OR [ChargeType]=N'LateReturnFee');
GO

-- IncidentDamageCases
ALTER TABLE [dbo].[IncidentDamageCases] WITH CHECK ADD CONSTRAINT [CK_IncidentDamageCases_EstimatedRepairCost] CHECK ([EstimatedRepairCost]>=(0));
ALTER TABLE [dbo].[IncidentDamageCases] WITH CHECK ADD CONSTRAINT [CK_IncidentDamageCases_ApprovedRepairCost] CHECK ([ApprovedRepairCost]>=(0));
ALTER TABLE [dbo].[IncidentDamageCases] WITH CHECK ADD CONSTRAINT [CK_IncidentDamageCases_IncidentType]
    CHECK ([IncidentType]=N'Other' OR [IncidentType]=N'LostKey' OR [IncidentType]=N'MechanicalBreakdown'
        OR [IncidentType]=N'TirePuncture' OR [IncidentType]=N'Scratch' OR [IncidentType]=N'Collision');
ALTER TABLE [dbo].[IncidentDamageCases] WITH CHECK ADD CONSTRAINT [CK_IncidentDamageCases_Status]
    CHECK ([Status]=N'Settled' OR [Status]=N'Rejected' OR [Status]=N'ManagerApproved' OR [Status]=N'Pending');
GO

-- DepositSettlements (Đã cập nhật đầy đủ trạng thái StaffSettled, Completed, RefundedByManager...)
ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [CK_DepositSettlements_InitialDeposit] CHECK ([InitialDeposit]>=(0));
ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [CK_DepositSettlements_DeductedCharges] CHECK ([DeductedCharges]>=(0));
ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [CK_DepositSettlements_DeductedDamage] CHECK ([DeductedDamage]>=(0));
ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [CK_DepositSettlements_DeductedTrafficFine] CHECK ([DeductedTrafficFine]>=(0));
ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [CK_DepositSettlements_RefundAmount] CHECK ([RefundAmount]>=(0));
ALTER TABLE [dbo].[DepositSettlements] WITH CHECK ADD CONSTRAINT [CK_DepositSettlements_Status]
    CHECK ([SettlementStatus]=N'Completed' OR [SettlementStatus]=N'StaffSettled'
        OR [SettlementStatus]=N'PendingStaffReview' OR [SettlementStatus]=N'HoldingForTrafficFine'
        OR [SettlementStatus]=N'PendingManagerRefund' OR [SettlementStatus]=N'RefundedByManager'
        OR [SettlementStatus]=N'RequiresAdditionalPayment');
GO

-- RentalExtensions (Đã cập nhật thêm trạng thái Cancelled cho phép khách hủy gia hạn trước giờ hiệu lực)
ALTER TABLE [dbo].[RentalExtensions] WITH CHECK ADD CONSTRAINT [CK_RentalExtensions_ExtraHours] CHECK ([ExtraHours]>(0));
ALTER TABLE [dbo].[RentalExtensions] WITH CHECK ADD CONSTRAINT [CK_RentalExtensions_ExtraAmount] CHECK ([ExtraAmount]>=(0));
ALTER TABLE [dbo].[RentalExtensions] WITH CHECK ADD CONSTRAINT [CK_RentalExtensions_Status]
    CHECK ([Status]=N'Cancelled' OR [Status]=N'Rejected' OR [Status]=N'Approved' OR [Status]=N'Pending');
GO

-- TripReviews
ALTER TABLE [dbo].[TripReviews] WITH CHECK ADD CONSTRAINT [CK_TripReviews_Rating]
    CHECK ([Rating]>=(1) AND [Rating]<=(5));
GO

PRINT N'============================================================================';
PRINT N'==> KHỞI TẠO CẤU TRÚC CSDL CarRentalDB (28 BẢNG) THÀNH CÔNG!';
PRINT N'============================================================================';
GO

-- ============================================================================
-- PHẦN 4: LỊCH SỬ CẬP NHẬT / MIGRATION TỪ THIẾT KẾ GỐC ĐẾN HIỆN TẠI
-- (Viết dạng Idempotent IF NOT EXISTS để có thể chạy độc lập hoặc nâng cấp DB cũ)
-- ============================================================================

-- 4.1. Cập nhật bảng Users: Bổ sung ca làm việc (WorkShift) cho Staff
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Users]') AND name = 'WorkShift')
BEGIN
    ALTER TABLE [dbo].[Users] ADD [WorkShift] [nvarchar](50) NOT NULL DEFAULT (N'Ca sáng');
END
GO

-- 4.2. Cập nhật bảng Vehicles: Bổ sung hạn đăng kiểm, số khung, số máy & trạng thái Deleted
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Vehicles]') AND name = 'InspectionDate')
BEGIN
    ALTER TABLE [dbo].[Vehicles] ADD [InspectionDate] [date] NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Vehicles]') AND name = 'ChassisNumber')
BEGIN
    ALTER TABLE [dbo].[Vehicles] ADD [ChassisNumber] [varchar](50) NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Vehicles]') AND name = 'EngineNumber')
BEGIN
    ALTER TABLE [dbo].[Vehicles] ADD [EngineNumber] [varchar](50) NULL;
END
GO

-- 4.3. Cập nhật bảng Bookings: Bổ sung Snapshot tên mẫu xe và biển số tại thời điểm đặt
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Bookings]') AND name = 'VehicleModelSnapshot')
BEGIN
    ALTER TABLE [dbo].[Bookings] ADD [VehicleModelSnapshot] [nvarchar](150) NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Bookings]') AND name = 'LicensePlateSnapshot')
BEGIN
    ALTER TABLE [dbo].[Bookings] ADD [LicensePlateSnapshot] [varchar](50) NULL;
END
GO

-- 4.4. Cập nhật bảng RentalContractEvidences: Bổ sung ảnh biên lai thu cọc tại trạm
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[RentalContractEvidences]') AND name = 'DepositReceiptImageUrl')
BEGIN
    ALTER TABLE [dbo].[RentalContractEvidences] ADD [DepositReceiptImageUrl] [nvarchar](500) NULL;
END
GO

-- 4.5. Cập nhật bảng IncidentDamageCases: Bổ sung hướng xử lý sự cố (Khách tự khắc phục / Cứu hộ Manager)
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[IncidentDamageCases]') AND name = 'ResolutionType')
BEGIN
    ALTER TABLE [dbo].[IncidentDamageCases] ADD
        [ResolutionType] [nvarchar](50) NULL,
        [ResolutionNote] [nvarchar](1000) NULL,
        [RepairedPhotoUrl] [nvarchar](500) NULL,
        [InvoicePhotoUrl] [nvarchar](500) NULL;
END
GO

-- 4.6. Cập nhật bảng DepositSettlements: Bổ sung thông tin tài khoản nhận hoàn cọc tự động Napas 24/7
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[DepositSettlements]') AND name = 'RefundBankName')
BEGIN
    ALTER TABLE [dbo].[DepositSettlements] ADD
        [RefundBankName] [nvarchar](100) NULL,
        [RefundAccountNumber] [varchar](50) NULL,
        [RefundAccountHolder] [nvarchar](100) NULL,
        [RefundTransactionRef] [varchar](100) NULL;
END
GO

-- 4.7. Cập nhật bảng RentalExtensions: Bổ sung ghi chú của khách hàng và phản hồi của nhân viên/quản lý
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[RentalExtensions]') AND name = 'CustomerNote')
BEGIN
    ALTER TABLE [dbo].[RentalExtensions] ADD
        [CustomerNote] [nvarchar](500) NULL,
        [ManagerNote] [nvarchar](500) NULL;
END
GO
