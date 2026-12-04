USE [master]
GO
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'CarRentalDB')
BEGIN
    CREATE DATABASE [CarRentalDB]
END
GO
ALTER DATABASE [CarRentalDB] SET COMPATIBILITY_LEVEL = 160
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [CarRentalDB].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [CarRentalDB] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [CarRentalDB] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [CarRentalDB] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [CarRentalDB] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [CarRentalDB] SET ARITHABORT OFF 
GO
ALTER DATABASE [CarRentalDB] SET AUTO_CLOSE ON 
GO
ALTER DATABASE [CarRentalDB] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [CarRentalDB] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [CarRentalDB] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [CarRentalDB] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [CarRentalDB] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [CarRentalDB] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [CarRentalDB] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [CarRentalDB] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [CarRentalDB] SET  ENABLE_BROKER 
GO
ALTER DATABASE [CarRentalDB] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [CarRentalDB] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [CarRentalDB] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [CarRentalDB] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [CarRentalDB] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [CarRentalDB] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [CarRentalDB] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [CarRentalDB] SET RECOVERY SIMPLE 
GO
ALTER DATABASE [CarRentalDB] SET  MULTI_USER 
GO
ALTER DATABASE [CarRentalDB] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [CarRentalDB] SET DB_CHAINING OFF 
GO
ALTER DATABASE [CarRentalDB] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [CarRentalDB] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [CarRentalDB] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [CarRentalDB] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
ALTER DATABASE [CarRentalDB] SET QUERY_STORE = ON
GO
ALTER DATABASE [CarRentalDB] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [CarRentalDB]
GO
/****** Object:  Table [dbo].[AuditLogs]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AuditLogs](
	[LogId] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NULL,
	[Action] [nvarchar](100) NOT NULL,
	[EntityName] [varchar](100) NOT NULL,
	[RecordId] [int] NULL,
	[IpAddress] [varchar](45) NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[LogId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Bookings]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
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
	[DeliveryFee] [decimal](12, 2) NOT NULL,
	[RentalAmount] [decimal](12, 2) NOT NULL,
	[DepositAmount] [decimal](12, 2) NOT NULL,
	[TotalAmount] [decimal](12, 2) NOT NULL,
	[BookingStatus] [nvarchar](30) NOT NULL,
	[PaymentHoldExpiresAt] [datetime2](7) NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[VehicleModelSnapshot] [nvarchar](150) NULL,
	[LicensePlateSnapshot] [varchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[BookingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BookingCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CarBrands]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CarBrands](
	[BrandId] [int] IDENTITY(1,1) NOT NULL,
	[BrandName] [nvarchar](100) NOT NULL,
	[Country] [nvarchar](100) NOT NULL,
	[LogoUrl] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[BrandId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BrandName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CarTypes]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CarTypes](
	[TypeId] [int] IDENTITY(1,1) NOT NULL,
	[TypeName] [nvarchar](50) NOT NULL,
	[Description] [nvarchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[TypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[TypeName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CustomerProfiles]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CustomerProfiles](
	[CustomerId] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[CitizenId] [varchar](20) NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[CustomerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[UserId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[CitizenId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DepositSettlements]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DepositSettlements](
	[SettlementId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[ProcessedByStaffId] [int] NOT NULL,
	[ApprovedByManagerId] [int] NULL,
	[InitialDeposit] [decimal](12, 2) NOT NULL,
	[DeductedCharges] [decimal](12, 2) NOT NULL,
	[DeductedDamage] [decimal](12, 2) NOT NULL,
	[DeductedTrafficFine] [decimal](12, 2) NOT NULL,
	[RefundAmount] [decimal](12, 2) NOT NULL,
	[HoldUntilDate] [date] NOT NULL,
	[TrafficFineChecked] [bit] NOT NULL,
	[TrafficFineDetails] [nvarchar](500) NULL,
	[SettlementStatus] [nvarchar](30) NOT NULL,
	[StaffSettledAt] [datetime2](7) NOT NULL,
	[ManagerRefundedAt] [datetime2](7) NULL,
	[RefundBankName] [nvarchar](100) NULL,
	[RefundAccountNumber] [varchar](50) NULL,
	[RefundAccountHolder] [nvarchar](100) NULL,
	[RefundTransactionRef] [varchar](100) NULL,
PRIMARY KEY CLUSTERED 
(
	[SettlementId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BookingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ExtraCharges]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ExtraCharges](
	[ChargeId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[RecordedByStaffId] [int] NOT NULL,
	[ChargeType] [nvarchar](50) NOT NULL,
	[Amount] [decimal](12, 2) NOT NULL,
	[Description] [nvarchar](500) NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ChargeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[IncidentDamageCases]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[IncidentDamageCases](
	[CaseId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[ApprovedByManagerId] [int] NULL,
	[IncidentType] [nvarchar](50) NOT NULL,
	[Description] [nvarchar](1000) NOT NULL,
	[IncidentDateTime] [datetime2](7) NOT NULL,
	[Status] [nvarchar](30) NOT NULL,
	[EstimatedRepairCost] [decimal](12, 2) NOT NULL,
	[ApprovedRepairCost] [decimal](12, 2) NOT NULL,
	[ManagerNote] [nvarchar](1000) NULL,
	[ResolutionType] [nvarchar](50) NULL,
	[ResolutionNote] [nvarchar](1000) NULL,
	[RepairedPhotoUrl] [nvarchar](500) NULL,
	[InvoicePhotoUrl] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[CaseId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[IncidentImages]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[IncidentImages](
	[ImageId] [int] IDENTITY(1,1) NOT NULL,
	[CaseId] [int] NOT NULL,
	[PhotoUrl] [varchar](500) NOT NULL,
	[Description] [nvarchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[ImageId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InspectionImages]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InspectionImages](
	[ImageId] [int] IDENTITY(1,1) NOT NULL,
	[InspectionId] [int] NOT NULL,
	[PhotoAngle] [nvarchar](50) NOT NULL,
	[ImageUrl] [varchar](500) NOT NULL,
	[Description] [nvarchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[ImageId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InspectionReports]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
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
	[InspectedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[InspectionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PaymentTransactions]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PaymentTransactions](
	[TransactionId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[TransactionRef] [varchar](100) NOT NULL,
	[PaymentMethod] [nvarchar](50) NOT NULL,
	[TransactionType] [nvarchar](50) NOT NULL,
	[Amount] [decimal](12, 2) NOT NULL,
	[TransactionStatus] [nvarchar](30) NOT NULL,
	[BankCode] [varchar](20) NULL,
	[PayDate] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[TransactionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[TransactionRef] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RentalContractEvidences]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RentalContractEvidences](
	[EvidenceId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[UploadedByStaffId] [int] NOT NULL,
	[ContractImageUrl] [varchar](500) NULL,
	[CitizenIdImageUrl] [varchar](500) NOT NULL,
	[LicenseImageUrl] [varchar](500) NOT NULL,
	[DepositReceiptImageUrl] [varchar](500) NULL,
	[UploadedAt] [datetime2](7) NOT NULL,
	[Notes] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[EvidenceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BookingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RentalExtensions]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RentalExtensions](
	[ExtensionId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[RequestedReturnDateTime] [datetime2](7) NOT NULL,
	[ExtraHours] [int] NOT NULL,
	[ExtraAmount] [decimal](12, 2) NOT NULL,
	[Status] [nvarchar](20) NOT NULL,
	[RequestedAt] [datetime2](7) NOT NULL,
	[ReviewedByStaffId] [int] NULL,
	[ReviewedAt] [datetime2](7) NULL,
	[CustomerNote] [nvarchar](500) NULL,
	[ManagerNote] [nvarchar](1000) NULL,
PRIMARY KEY CLUSTERED 
(
	[ExtensionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RentalPolicies]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RentalPolicies](
	[PolicyId] [int] IDENTITY(1,1) NOT NULL,
	[CreatedByManagerId] [int] NULL,
	[PolicyName] [nvarchar](100) NOT NULL,
	[MinRentalHours] [int] NOT NULL,
	[BufferHours] [int] NOT NULL,
	[DepositAmount] [decimal](12, 2) NOT NULL,
	[LateFeePerHour] [decimal](12, 2) NOT NULL,
	[CancellationRules] [nvarchar](1000) NULL,
	[Status] [nvarchar](20) NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PolicyId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RentalPriceConfigs]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RentalPriceConfigs](
	[PriceConfigId] [int] IDENTITY(1,1) NOT NULL,
	[ModelId] [int] NOT NULL,
	[BasePriceDaily] [decimal](12, 2) NOT NULL,
	[BasePriceHourly] [decimal](12, 2) NOT NULL,
	[WeekendSurcharge] [decimal](12, 2) NOT NULL,
	[HolidaySurcharge] [decimal](12, 2) NOT NULL,
	[EffectiveFrom] [datetime2](7) NOT NULL,
	[EffectiveTo] [datetime2](7) NOT NULL,
	[Status] [nvarchar](20) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PriceConfigId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Roles]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roles](
	[RoleId] [int] IDENTITY(1,1) NOT NULL,
	[RoleName] [nvarchar](50) NOT NULL,
	[Description] [nvarchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[RoleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[RoleName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SeatingCapacities]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SeatingCapacities](
	[CapacityId] [int] IDENTITY(1,1) NOT NULL,
	[SeatCount] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[CapacityId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[SeatCount] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SystemConfigs]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SystemConfigs](
	[ConfigKey] [varchar](50) NOT NULL,
	[UpdatedByUserId] [int] NULL,
	[ConfigValue] [nvarchar](500) NOT NULL,
	[Description] [nvarchar](255) NULL,
	[UpdatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ConfigKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TripReviews]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TripReviews](
	[ReviewId] [int] IDENTITY(1,1) NOT NULL,
	[BookingId] [int] NOT NULL,
	[CustomerId] [int] NOT NULL,
	[Rating] [int] NOT NULL,
	[Comment] [nvarchar](1000) NULL,
	[ReviewDate] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ReviewId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BookingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Users]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[UserId] [int] IDENTITY(1,1) NOT NULL,
	[RoleId] [int] NOT NULL,
	[FullName] [nvarchar](100) NOT NULL,
	[Email] [varchar](100) NOT NULL,
	[PhoneNumber] [varchar](20) NOT NULL,
	[PasswordHash] [varchar](255) NOT NULL,
	[GoogleId] [varchar](100) NULL,
	[IsEmailVerified] [bit] NOT NULL,
	[AccountStatus] [nvarchar](20) NOT NULL,
	[LockoutUntil] [datetime2](7) NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[WorkShift] [nvarchar](50) NULL DEFAULT (N'Ca sáng'),
PRIMARY KEY CLUSTERED 
(
	[UserId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[VehicleImages]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VehicleImages](
	[ImageId] [int] IDENTITY(1,1) NOT NULL,
	[VehicleId] [int] NOT NULL,
	[ImageUrl] [varchar](500) NOT NULL,
	[IsPrimary] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ImageId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[VehicleMaintenances]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VehicleMaintenances](
	[MaintenanceId] [int] IDENTITY(1,1) NOT NULL,
	[VehicleId] [int] NOT NULL,
	[MaintenanceType] [nvarchar](100) NOT NULL,
	[OdoAtService] [int] NOT NULL,
	[Cost] [decimal](12, 2) NOT NULL,
	[ServiceDate] [date] NOT NULL,
	[NextDueOdo] [int] NOT NULL,
	[Status] [nvarchar](30) NOT NULL,
	[StaffId] [int] NULL,
	[ExtraCost] [decimal](12, 2) NOT NULL DEFAULT ((0.00)),
	[InvoiceImageUrl] [nvarchar](500) NULL,
	[Notes] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaintenanceId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[VehicleModels]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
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
PRIMARY KEY CLUSTERED 
(
	[ModelId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Vehicles]    Script Date: 02/10/2026 4:50:21 CH ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Vehicles](
	[VehicleId] [int] IDENTITY(1,1) NOT NULL,
	[ModelId] [int] NOT NULL,
	[LicensePlate] [varchar](20) NOT NULL,
	[Color] [nvarchar](50) NOT NULL,
	[CurrentOdo] [int] NOT NULL,
	[CurrentFuelPercent] [int] NOT NULL,
	[VehicleStatus] [nvarchar](30) NOT NULL,
	[ParkingLocation] [nvarchar](100) NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[InspectionDate] [date] NULL,
	[ChassisNumber] [varchar](50) NULL,
	[EngineNumber] [varchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[VehicleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[LicensePlate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[AuditLogs] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Bookings] ADD  DEFAULT ((0.00)) FOR [DeliveryFee]
GO
ALTER TABLE [dbo].[Bookings] ADD  DEFAULT (N'PendingPayment') FOR [BookingStatus]
GO
ALTER TABLE [dbo].[Bookings] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[CustomerProfiles] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[DepositSettlements] ADD  DEFAULT ((0.00)) FOR [DeductedCharges]
GO
ALTER TABLE [dbo].[DepositSettlements] ADD  DEFAULT ((0.00)) FOR [DeductedDamage]
GO
ALTER TABLE [dbo].[DepositSettlements] ADD  DEFAULT ((0.00)) FOR [DeductedTrafficFine]
GO
ALTER TABLE [dbo].[DepositSettlements] ADD  DEFAULT ((0)) FOR [TrafficFineChecked]
GO
ALTER TABLE [dbo].[DepositSettlements] ADD  DEFAULT (N'HoldingForTrafficFine') FOR [SettlementStatus]
GO
ALTER TABLE [dbo].[DepositSettlements] ADD  DEFAULT (sysdatetime()) FOR [StaffSettledAt]
GO
ALTER TABLE [dbo].[ExtraCharges] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[IncidentDamageCases] ADD  DEFAULT (N'Pending') FOR [Status]
GO
ALTER TABLE [dbo].[IncidentDamageCases] ADD  DEFAULT ((0.00)) FOR [EstimatedRepairCost]
GO
ALTER TABLE [dbo].[IncidentDamageCases] ADD  DEFAULT ((0.00)) FOR [ApprovedRepairCost]
GO
ALTER TABLE [dbo].[InspectionReports] ADD  DEFAULT (sysdatetime()) FOR [InspectedAt]
GO
ALTER TABLE [dbo].[PaymentTransactions] ADD  DEFAULT (N'VNPay') FOR [PaymentMethod]
GO
ALTER TABLE [dbo].[PaymentTransactions] ADD  DEFAULT (N'Pending') FOR [TransactionStatus]
GO
ALTER TABLE [dbo].[PaymentTransactions] ADD  DEFAULT (sysdatetime()) FOR [PayDate]
GO
ALTER TABLE [dbo].[RentalContractEvidences] ADD  DEFAULT (sysdatetime()) FOR [UploadedAt]
GO
ALTER TABLE [dbo].[RentalExtensions] ADD  DEFAULT (N'Pending') FOR [Status]
GO
ALTER TABLE [dbo].[RentalExtensions] ADD  DEFAULT (sysdatetime()) FOR [RequestedAt]
GO
ALTER TABLE [dbo].[RentalPolicies] ADD  DEFAULT ((4)) FOR [MinRentalHours]
GO
ALTER TABLE [dbo].[RentalPolicies] ADD  DEFAULT ((2)) FOR [BufferHours]
GO
ALTER TABLE [dbo].[RentalPolicies] ADD  DEFAULT ((5000000.00)) FOR [DepositAmount]
GO
ALTER TABLE [dbo].[RentalPolicies] ADD  DEFAULT ((100000.00)) FOR [LateFeePerHour]
GO
ALTER TABLE [dbo].[RentalPolicies] ADD  DEFAULT (N'Active') FOR [Status]
GO
ALTER TABLE [dbo].[RentalPolicies] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[RentalPriceConfigs] ADD  DEFAULT ((0.00)) FOR [WeekendSurcharge]
GO
ALTER TABLE [dbo].[RentalPriceConfigs] ADD  DEFAULT ((0.00)) FOR [HolidaySurcharge]
GO
ALTER TABLE [dbo].[RentalPriceConfigs] ADD  DEFAULT (N'Active') FOR [Status]
GO
ALTER TABLE [dbo].[SystemConfigs] ADD  DEFAULT (sysdatetime()) FOR [UpdatedAt]
GO
ALTER TABLE [dbo].[TripReviews] ADD  DEFAULT (sysdatetime()) FOR [ReviewDate]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT ((0)) FOR [IsEmailVerified]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT (N'Active') FOR [AccountStatus]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[VehicleImages] ADD  DEFAULT ((0)) FOR [IsPrimary]
GO
ALTER TABLE [dbo].[VehicleMaintenances] ADD  DEFAULT ((0.00)) FOR [Cost]
GO
ALTER TABLE [dbo].[VehicleMaintenances] ADD  DEFAULT (N'Completed') FOR [Status]
GO
ALTER TABLE [dbo].[Vehicles] ADD  DEFAULT ((0)) FOR [CurrentOdo]
GO
ALTER TABLE [dbo].[Vehicles] ADD  DEFAULT ((100)) FOR [CurrentFuelPercent]
GO
ALTER TABLE [dbo].[Vehicles] ADD  DEFAULT (N'Available') FOR [VehicleStatus]
GO
ALTER TABLE [dbo].[Vehicles] ADD  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[AuditLogs]  WITH CHECK ADD  CONSTRAINT [FK_AuditLogs_Users] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([UserId])
ON DELETE SET NULL
GO
ALTER TABLE [dbo].[AuditLogs] CHECK CONSTRAINT [FK_AuditLogs_Users]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD  CONSTRAINT [FK_Bookings_Customer] FOREIGN KEY([CustomerId])
REFERENCES [dbo].[CustomerProfiles] ([CustomerId])
GO
ALTER TABLE [dbo].[Bookings] CHECK CONSTRAINT [FK_Bookings_Customer]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD  CONSTRAINT [FK_Bookings_Policy] FOREIGN KEY([PolicyId])
REFERENCES [dbo].[RentalPolicies] ([PolicyId])
GO
ALTER TABLE [dbo].[Bookings] CHECK CONSTRAINT [FK_Bookings_Policy]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD  CONSTRAINT [FK_Bookings_Vehicle] FOREIGN KEY([VehicleId])
REFERENCES [dbo].[Vehicles] ([VehicleId])
GO
ALTER TABLE [dbo].[Bookings] CHECK CONSTRAINT [FK_Bookings_Vehicle]
GO
ALTER TABLE [dbo].[CustomerProfiles]  WITH CHECK ADD  CONSTRAINT [FK_CustomerProfiles_Users] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([UserId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[CustomerProfiles] CHECK CONSTRAINT [FK_CustomerProfiles_Users]
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD  CONSTRAINT [FK_Settlements_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[DepositSettlements] CHECK CONSTRAINT [FK_Settlements_Bookings]
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD  CONSTRAINT [FK_Settlements_Manager] FOREIGN KEY([ApprovedByManagerId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[DepositSettlements] CHECK CONSTRAINT [FK_Settlements_Manager]
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD  CONSTRAINT [FK_Settlements_Staff] FOREIGN KEY([ProcessedByStaffId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[DepositSettlements] CHECK CONSTRAINT [FK_Settlements_Staff]
GO
ALTER TABLE [dbo].[ExtraCharges]  WITH CHECK ADD  CONSTRAINT [FK_Charges_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[ExtraCharges] CHECK CONSTRAINT [FK_Charges_Bookings]
GO
ALTER TABLE [dbo].[ExtraCharges]  WITH CHECK ADD  CONSTRAINT [FK_Charges_Staff] FOREIGN KEY([RecordedByStaffId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[ExtraCharges] CHECK CONSTRAINT [FK_Charges_Staff]
GO
ALTER TABLE [dbo].[IncidentDamageCases]  WITH CHECK ADD  CONSTRAINT [FK_Incidents_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[IncidentDamageCases] CHECK CONSTRAINT [FK_Incidents_Bookings]
GO
ALTER TABLE [dbo].[IncidentDamageCases]  WITH CHECK ADD  CONSTRAINT [FK_Incidents_Manager] FOREIGN KEY([ApprovedByManagerId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[IncidentDamageCases] CHECK CONSTRAINT [FK_Incidents_Manager]
GO
ALTER TABLE [dbo].[IncidentImages]  WITH CHECK ADD  CONSTRAINT [FK_IncidentImages_Cases] FOREIGN KEY([CaseId])
REFERENCES [dbo].[IncidentDamageCases] ([CaseId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[IncidentImages] CHECK CONSTRAINT [FK_IncidentImages_Cases]
GO
ALTER TABLE [dbo].[InspectionImages]  WITH CHECK ADD  CONSTRAINT [FK_InspImages_Inspections] FOREIGN KEY([InspectionId])
REFERENCES [dbo].[InspectionReports] ([InspectionId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[InspectionImages] CHECK CONSTRAINT [FK_InspImages_Inspections]
GO
ALTER TABLE [dbo].[InspectionReports]  WITH CHECK ADD  CONSTRAINT [FK_Inspections_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
GO
ALTER TABLE [dbo].[InspectionReports] CHECK CONSTRAINT [FK_Inspections_Bookings]
GO
ALTER TABLE [dbo].[InspectionReports]  WITH CHECK ADD  CONSTRAINT [FK_Inspections_Staff] FOREIGN KEY([StaffId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[InspectionReports] CHECK CONSTRAINT [FK_Inspections_Staff]
GO
ALTER TABLE [dbo].[InspectionReports]  WITH CHECK ADD  CONSTRAINT [FK_Inspections_Vehicles] FOREIGN KEY([VehicleId])
REFERENCES [dbo].[Vehicles] ([VehicleId])
GO
ALTER TABLE [dbo].[InspectionReports] CHECK CONSTRAINT [FK_Inspections_Vehicles]
GO
ALTER TABLE [dbo].[PaymentTransactions]  WITH CHECK ADD  CONSTRAINT [FK_Payments_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[PaymentTransactions] CHECK CONSTRAINT [FK_Payments_Bookings]
GO
ALTER TABLE [dbo].[RentalContractEvidences]  WITH CHECK ADD  CONSTRAINT [FK_ContractEvidences_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[RentalContractEvidences] CHECK CONSTRAINT [FK_ContractEvidences_Bookings]
GO
ALTER TABLE [dbo].[RentalContractEvidences]  WITH CHECK ADD  CONSTRAINT [FK_ContractEvidences_Staff] FOREIGN KEY([UploadedByStaffId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[RentalContractEvidences] CHECK CONSTRAINT [FK_ContractEvidences_Staff]
GO
ALTER TABLE [dbo].[RentalExtensions]  WITH CHECK ADD  CONSTRAINT [FK_Extensions_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[RentalExtensions] CHECK CONSTRAINT [FK_Extensions_Bookings]
GO
ALTER TABLE [dbo].[RentalExtensions]  WITH CHECK ADD  CONSTRAINT [FK_Extensions_Staff] FOREIGN KEY([ReviewedByStaffId])
REFERENCES [dbo].[Users] ([UserId])
GO
ALTER TABLE [dbo].[RentalExtensions] CHECK CONSTRAINT [FK_Extensions_Staff]
GO
ALTER TABLE [dbo].[RentalPolicies]  WITH CHECK ADD  CONSTRAINT [FK_RentalPolicies_Users] FOREIGN KEY([CreatedByManagerId])
REFERENCES [dbo].[Users] ([UserId])
ON DELETE SET NULL
GO
ALTER TABLE [dbo].[RentalPolicies] CHECK CONSTRAINT [FK_RentalPolicies_Users]
GO
ALTER TABLE [dbo].[RentalPriceConfigs]  WITH CHECK ADD  CONSTRAINT [FK_PriceConfigs_Models] FOREIGN KEY([ModelId])
REFERENCES [dbo].[VehicleModels] ([ModelId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[RentalPriceConfigs] CHECK CONSTRAINT [FK_PriceConfigs_Models]
GO
ALTER TABLE [dbo].[SystemConfigs]  WITH CHECK ADD  CONSTRAINT [FK_SystemConfigs_Users] FOREIGN KEY([UpdatedByUserId])
REFERENCES [dbo].[Users] ([UserId])
ON DELETE SET NULL
GO
ALTER TABLE [dbo].[SystemConfigs] CHECK CONSTRAINT [FK_SystemConfigs_Users]
GO
ALTER TABLE [dbo].[TripReviews]  WITH CHECK ADD  CONSTRAINT [FK_TripReviews_Bookings] FOREIGN KEY([BookingId])
REFERENCES [dbo].[Bookings] ([BookingId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[TripReviews] CHECK CONSTRAINT [FK_TripReviews_Bookings]
GO
ALTER TABLE [dbo].[TripReviews]  WITH CHECK ADD  CONSTRAINT [FK_TripReviews_Customer] FOREIGN KEY([CustomerId])
REFERENCES [dbo].[CustomerProfiles] ([CustomerId])
GO
ALTER TABLE [dbo].[TripReviews] CHECK CONSTRAINT [FK_TripReviews_Customer]
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD  CONSTRAINT [FK_Users_Roles] FOREIGN KEY([RoleId])
REFERENCES [dbo].[Roles] ([RoleId])
GO
ALTER TABLE [dbo].[Users] CHECK CONSTRAINT [FK_Users_Roles]
GO
ALTER TABLE [dbo].[VehicleImages]  WITH CHECK ADD  CONSTRAINT [FK_VehicleImages_Vehicles] FOREIGN KEY([VehicleId])
REFERENCES [dbo].[Vehicles] ([VehicleId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[VehicleImages] CHECK CONSTRAINT [FK_VehicleImages_Vehicles]
GO
ALTER TABLE [dbo].[VehicleMaintenances]  WITH CHECK ADD  CONSTRAINT [FK_Maintenances_Vehicles] FOREIGN KEY([VehicleId])
REFERENCES [dbo].[Vehicles] ([VehicleId])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[VehicleMaintenances] CHECK CONSTRAINT [FK_Maintenances_Vehicles]
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD  CONSTRAINT [FK_Models_Brands] FOREIGN KEY([BrandId])
REFERENCES [dbo].[CarBrands] ([BrandId])
GO
ALTER TABLE [dbo].[VehicleModels] CHECK CONSTRAINT [FK_Models_Brands]
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD  CONSTRAINT [FK_Models_Capacities] FOREIGN KEY([CapacityId])
REFERENCES [dbo].[SeatingCapacities] ([CapacityId])
GO
ALTER TABLE [dbo].[VehicleModels] CHECK CONSTRAINT [FK_Models_Capacities]
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD  CONSTRAINT [FK_Models_Policies] FOREIGN KEY([PolicyId])
REFERENCES [dbo].[RentalPolicies] ([PolicyId])
GO
ALTER TABLE [dbo].[VehicleModels] CHECK CONSTRAINT [FK_Models_Policies]
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD  CONSTRAINT [FK_Models_Types] FOREIGN KEY([TypeId])
REFERENCES [dbo].[CarTypes] ([TypeId])
GO
ALTER TABLE [dbo].[VehicleModels] CHECK CONSTRAINT [FK_Models_Types]
GO
ALTER TABLE [dbo].[Vehicles]  WITH CHECK ADD  CONSTRAINT [FK_Vehicles_Models] FOREIGN KEY([ModelId])
REFERENCES [dbo].[VehicleModels] ([ModelId])
GO
ALTER TABLE [dbo].[Vehicles] CHECK CONSTRAINT [FK_Vehicles_Models]
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD CHECK  (([BookingStatus]=N'Cancelled' OR [BookingStatus]=N'Completed' OR [BookingStatus]=N'InProgress' OR [BookingStatus]=N'Confirmed' OR [BookingStatus]=N'PendingPayment'))
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD CHECK  (([DeliveryFee]>=(0)))
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD CHECK  (([DepositAmount]>=(0)))
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD CHECK  (([RentalAmount]>=(0)))
GO
ALTER TABLE [dbo].[Bookings]  WITH CHECK ADD CHECK  (([TotalAmount]>=(0)))
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD CHECK  (([DeductedCharges]>=(0)))
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD CHECK  (([DeductedDamage]>=(0)))
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD CHECK  (([DeductedTrafficFine]>=(0)))
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD CHECK  (([InitialDeposit]>=(0)))
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD CHECK  (([RefundAmount]>=(0)))
GO
ALTER TABLE [dbo].[DepositSettlements]  WITH CHECK ADD CHECK  (([SettlementStatus]=N'RequiresAdditionalPayment' OR [SettlementStatus]=N'RefundedByManager' OR [SettlementStatus]=N'PendingManagerRefund' OR [SettlementStatus]=N'HoldingForTrafficFine' OR [SettlementStatus]=N'PendingStaffReview'))
GO
ALTER TABLE [dbo].[ExtraCharges]  WITH CHECK ADD CHECK  (([Amount]>(0)))
GO
ALTER TABLE [dbo].[ExtraCharges]  WITH CHECK ADD CHECK  (([ChargeType]=N'Other' OR [ChargeType]=N'SmokingViolationFee' OR [ChargeType]=N'CleaningFee' OR [ChargeType]=N'FuelShortageFee' OR [ChargeType]=N'LateReturnFee'))
GO
ALTER TABLE [dbo].[IncidentDamageCases]  WITH CHECK ADD CHECK  (([ApprovedRepairCost]>=(0)))
GO
ALTER TABLE [dbo].[IncidentDamageCases]  WITH CHECK ADD CHECK  (([EstimatedRepairCost]>=(0)))
GO
ALTER TABLE [dbo].[IncidentDamageCases]  WITH CHECK ADD CHECK  (([IncidentType]=N'Other' OR [IncidentType]=N'LostKey' OR [IncidentType]=N'MechanicalBreakdown' OR [IncidentType]=N'TirePuncture' OR [IncidentType]=N'Scratch' OR [IncidentType]=N'Collision'))
GO
ALTER TABLE [dbo].[IncidentDamageCases]  WITH CHECK ADD CHECK  (([Status]=N'Settled' OR [Status]=N'Rejected' OR [Status]=N'ManagerApproved' OR [Status]=N'Pending'))
GO
ALTER TABLE [dbo].[InspectionImages]  WITH CHECK ADD CHECK  (([PhotoAngle]=N'DamageDetail' OR [PhotoAngle]=N'Interior' OR [PhotoAngle]=N'Dashboard' OR [PhotoAngle]=N'RightSide' OR [PhotoAngle]=N'LeftSide' OR [PhotoAngle]=N'Rear' OR [PhotoAngle]=N'Front' OR [PhotoAngle]=N'Undercarriage' OR [PhotoAngle]=N'Engine'))
GO
ALTER TABLE [dbo].[InspectionReports]  WITH CHECK ADD CHECK  (([FuelPercent]>=(0) AND [FuelPercent]<=(100)))
GO
ALTER TABLE [dbo].[InspectionReports]  WITH CHECK ADD CHECK  (([InspectionType]=N'Return' OR [InspectionType]=N'PreHandover'))
GO
ALTER TABLE [dbo].[InspectionReports]  WITH CHECK ADD CHECK  (([OdoReading]>=(0)))
GO
ALTER TABLE [dbo].[PaymentTransactions]  WITH CHECK ADD CHECK  (([Amount]>(0)))
GO
ALTER TABLE [dbo].[PaymentTransactions]  WITH CHECK ADD CHECK  (([TransactionType]=N'Extra_Charge_Pay' OR [TransactionType]=N'Settlement_Refund' OR [TransactionType]=N'Full_Pay' OR [TransactionType]=N'Deposit_Pay'))
GO
ALTER TABLE [dbo].[PaymentTransactions]  WITH CHECK ADD CHECK  (([TransactionStatus]=N'Failed' OR [TransactionStatus]=N'Success' OR [TransactionStatus]=N'Pending'))
GO
ALTER TABLE [dbo].[RentalExtensions]  WITH CHECK ADD CHECK  (([ExtraHours]>(0)))
GO
ALTER TABLE [dbo].[RentalExtensions]  WITH CHECK ADD CHECK  (([ExtraAmount]>=(0)))
GO
ALTER TABLE [dbo].[RentalExtensions]  WITH CHECK ADD CHECK  (([Status]=N'Rejected' OR [Status]=N'Approved' OR [Status]=N'Pending' OR [Status]=N'Cancelled'))
GO
ALTER TABLE [dbo].[RentalPolicies]  WITH CHECK ADD CHECK  (([BufferHours]>=(0)))
GO
ALTER TABLE [dbo].[RentalPolicies]  WITH CHECK ADD CHECK  (([DepositAmount]>=(0)))
GO
ALTER TABLE [dbo].[RentalPolicies]  WITH CHECK ADD CHECK  (([LateFeePerHour]>=(0)))
GO
ALTER TABLE [dbo].[RentalPolicies]  WITH CHECK ADD CHECK  (([MinRentalHours]>=(1)))
GO
ALTER TABLE [dbo].[RentalPolicies]  WITH CHECK ADD CHECK  (([Status]=N'Inactive' OR [Status]=N'Active'))
GO
ALTER TABLE [dbo].[RentalPriceConfigs]  WITH CHECK ADD CHECK  (([BasePriceDaily]>(0)))
GO
ALTER TABLE [dbo].[RentalPriceConfigs]  WITH CHECK ADD CHECK  (([BasePriceHourly]>(0)))
GO
ALTER TABLE [dbo].[RentalPriceConfigs]  WITH CHECK ADD CHECK  (([HolidaySurcharge]>=(0)))
GO
ALTER TABLE [dbo].[RentalPriceConfigs]  WITH CHECK ADD CHECK  (([Status]=N'Disabled' OR [Status]=N'Expired' OR [Status]=N'Active'))
GO
ALTER TABLE [dbo].[RentalPriceConfigs]  WITH CHECK ADD CHECK  (([WeekendSurcharge]>=(0)))
GO
ALTER TABLE [dbo].[SeatingCapacities]  WITH CHECK ADD CHECK  (([SeatCount]>=(2) AND [SeatCount]<=(45)))
GO
ALTER TABLE [dbo].[TripReviews]  WITH CHECK ADD CHECK  (([Rating]>=(1) AND [Rating]<=(5)))
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD CHECK  (([AccountStatus]=N'Inactive' OR [AccountStatus]=N'Locked' OR [AccountStatus]=N'Active'))
GO
ALTER TABLE [dbo].[VehicleMaintenances]  WITH CHECK ADD CHECK  (([OdoAtService]>=(0)))
GO
ALTER TABLE [dbo].[VehicleMaintenances]  WITH CHECK ADD CHECK  (([Status]=N'Completed' OR [Status]=N'InProgress' OR [Status]=N'Scheduled'))
GO
ALTER TABLE [dbo].[VehicleMaintenances]  WITH CHECK ADD CHECK  (([Cost]>=(0)))
GO
ALTER TABLE [dbo].[VehicleMaintenances]  WITH CHECK ADD  CONSTRAINT [CHK_NextDueOdo] CHECK  (([NextDueOdo]>[OdoAtService]))
GO
ALTER TABLE [dbo].[VehicleMaintenances] CHECK CONSTRAINT [CHK_NextDueOdo]
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD CHECK  (([FuelType]=N'Hybrid' OR [FuelType]=N'Electric' OR [FuelType]=N'Diesel' OR [FuelType]=N'Gasoline'))
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD CHECK  (([ModelYear]>=(2000) AND [ModelYear]<=(2030)))
GO
ALTER TABLE [dbo].[VehicleModels]  WITH CHECK ADD CHECK  (([Transmission]=N'Manual' OR [Transmission]=N'Automatic'))
GO
ALTER TABLE [dbo].[Vehicles]  WITH CHECK ADD CHECK  (([CurrentOdo]>=(0)))
GO
ALTER TABLE [dbo].[Vehicles]  WITH CHECK ADD CHECK  (([CurrentFuelPercent]>=(0) AND [CurrentFuelPercent]<=(100)))
GO
ALTER TABLE [dbo].[Vehicles]  WITH CHECK ADD  CONSTRAINT [CK_Vehicles_VehicleStatus] CHECK  (([VehicleStatus]=N'Deleted' OR [VehicleStatus]=N'Inactive' OR [VehicleStatus]=N'Cleaning' OR [VehicleStatus]=N'Maintenance' OR [VehicleStatus]=N'Rented' OR [VehicleStatus]=N'Reserved' OR [VehicleStatus]=N'Available'))
GO
ALTER TABLE [dbo].[Vehicles] CHECK CONSTRAINT [CK_Vehicles_VehicleStatus]
GO
USE [master]
GO
ALTER DATABASE [CarRentalDB] SET  READ_WRITE 
GO

USE [CarRentalDB]
GO

-- ============================================================================
-- DỮ LIỆU MẪU ĐẶC TẢ THỰC TẾ (SEED DATA)
-- ============================================================================
PRINT N'==> Bắt đầu nạp dữ liệu mẫu (Seed Data)...';
GO

-- 1. ROLES
SET IDENTITY_INSERT dbo.Roles ON;
INSERT INTO dbo.Roles (RoleId, RoleName, Description) VALUES
(1, N'Admin', N'Quản trị viên toàn quyền cấu hình và quản trị tài khoản'),
(2, N'Manager', N'Quản lý đội xe, duyệt bồi thường và hoàn cọc sau 30 ngày'),
(3, N'Staff', N'Nhân viên bàn giao xe, nhận xe và chốt biên bản quyết toán'),
(4, N'Customer', N'Khách hàng thuê xe trực tuyến');
SET IDENTITY_INSERT dbo.Roles OFF;
GO

-- 2. USERS (Mật khẩu mặc định: 123456 - đã hash chuẩn BCrypt)
SET IDENTITY_INSERT dbo.Users ON;
INSERT INTO dbo.Users (UserId, RoleId, FullName, Email, PhoneNumber, PasswordHash, IsEmailVerified, AccountStatus) VALUES
(1, 1, N'Nguyễn Quản Trị (Admin)', 'admin@carrental.vn', '0901111222', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(2, 2, N'Trần Quản Lý (Manager)', 'manager@carrental.vn', '0903333444', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(3, 3, N'Lê Giao Ca Sáng (Staff 1)', 'staff1@carrental.vn', '0905555666', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(4, 3, N'Phạm Nhận Ca Tối (Staff 2)', 'staff2@carrental.vn', '0907777888', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(5, 4, N'Hoàng Khách Hàng', 'khachhang1@gmail.com', '0988123456', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(6, 4, N'Đỗ Minh Quân', 'quan.do@gmail.com', '0988987654', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(7, 4, N'Vũ Thu Thảo', 'thao.vu@gmail.com', '0912345678', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(8, 4, N'Bùi Gia Hưng', 'hung.bui@gmail.com', '0934567890', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(9, 4, N'Ngô Phương Linh', 'linh.ngo@gmail.com', '0945678901', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(10, 4, N'Trần Quốc Bảo', 'bao.tran@gmail.com', '0956789012', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(11, 4, N'Phạm Quỳnh Anh', 'quynhanh.pham@gmail.com', '0967890123', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active'),
(12, 4, N'Đặng Hoàng Nam', 'nam.dang@gmail.com', '0978901234', '$2a$12$9K/asiSPkiMOZH7JNyuG2.OEvLpkED7FJgSSk63hFU4y77q1MCWlS', 1, N'Active');
SET IDENTITY_INSERT dbo.Users OFF;
GO

-- 3. CUSTOMER PROFILES (CHỈ LƯU SỐ CCCD ĐỊNH DANH)
SET IDENTITY_INSERT dbo.CustomerProfiles ON;
INSERT INTO dbo.CustomerProfiles (CustomerId, UserId, CitizenId) VALUES
(1, 5, '001200001234'),
(2, 6, '001200005678'),
(3, 7, '001200009999'),
(4, 8, '001200008888'),
(5, 9, '001200007777'),
(6, 10, '001200006666'),
(7, 11, '001200005555'),
(8, 12, '001200004444');
SET IDENTITY_INSERT dbo.CustomerProfiles OFF;
GO

-- 4. SYSTEM CONFIGS
INSERT INTO dbo.SystemConfigs (ConfigKey, UpdatedByUserId, ConfigValue, Description) VALUES
('HOLD_TIMEOUT_MINUTES', 1, '15', N'Thời gian giữ chỗ xe chờ thanh toán VNPay (phút)'),
('BUFFER_HOURS_BETWEEN_RENTALS', 1, '2', N'Khoảng cách thời gian tối thiểu giữa 2 cuốc xe của cùng 1 xe (giờ)'),
('DEPOSIT_TRAFFIC_FINE_HOLD_DAYS', 1, '30', N'Thời gian giữ cọc kiểm tra phạt nguội giao thông trước khi hoàn (ngày)'),
('VNPay_TMN_CODE', 1, 'CARRENT01', N'Terminal ID kết nối cổng thanh toán VNPay Sandbox');
GO

-- 5. RENTAL POLICIES
SET IDENTITY_INSERT dbo.RentalPolicies ON;
INSERT INTO dbo.RentalPolicies (PolicyId, CreatedByManagerId, PolicyName, MinRentalHours, BufferHours, DepositAmount, LateFeePerHour, CancellationRules, Status) VALUES
(1, 2, N'Chính sách Tiêu Chuẩn (Sedan/Hatchback)', 4, 2, 5000000.00, 100000.00, N'Hủy trước 24h hoàn 100% cọc; Giữ cọc 30 ngày xét phạt nguội trước khi hoàn', N'Active'),
(2, 2, N'Chính sách Cao Cấp (SUV 7 chỗ)', 6, 2, 10000000.00, 200000.00, N'Hủy trước 48h hoàn 100% cọc; Giữ cọc 30 ngày xét phạt nguội trước khi hoàn', N'Active'),
(3, 2, N'Chính sách Xe Điện VinFast', 4, 2, 8000000.00, 150000.00, N'Cam kết trả xe mức pin >= 20%; Giữ cọc 30 ngày xét phạt nguội trước khi hoàn', N'Active'),
(4, 2, N'Chính sách Hạng Sang (Luxury Sedan)', 6, 3, 15000000.00, 300000.00, N'Hủy trước 48h hoàn 100% cọc; Giữ cọc 30 ngày xét phạt nguội trước khi hoàn', N'Active'),
(5, 2, N'Chính sách MPV Du Lịch Gia Đình', 4, 2, 6000000.00, 120000.00, N'Hủy trước 24h hoàn 100% cọc; Giữ cọc 30 ngày xét phạt nguội trước khi hoàn', N'Active');
SET IDENTITY_INSERT dbo.RentalPolicies OFF;
GO

-- 6. CAR BRANDS
SET IDENTITY_INSERT dbo.CarBrands ON;
INSERT INTO dbo.CarBrands (BrandId, BrandName, Country, LogoUrl) VALUES
(1, N'VinFast', N'Việt Nam', 'https://storage.carrental.vn/brands/vinfast.png'),
(2, N'Toyota', N'Nhật Bản', 'https://storage.carrental.vn/brands/toyota.png'),
(3, N'Mazda', N'Nhật Bản', 'https://storage.carrental.vn/brands/mazda.png'),
(4, N'Hyundai', N'Hàn Quốc', 'https://storage.carrental.vn/brands/hyundai.png'),
(5, N'Honda', N'Nhật Bản', 'https://storage.carrental.vn/brands/honda.png'),
(6, N'Ford', N'Mỹ', 'https://storage.carrental.vn/brands/ford.png'),
(7, N'Kia', N'Hàn Quốc', 'https://storage.carrental.vn/brands/kia.png'),
(8, N'Mitsubishi', N'Nhật Bản', 'https://storage.carrental.vn/brands/mitsubishi.png'),
(9, N'Mercedes-Benz', N'Đức', 'https://storage.carrental.vn/brands/mercedes.png'),
(10, N'BMW', N'Đức', 'https://storage.carrental.vn/brands/bmw.png');
SET IDENTITY_INSERT dbo.CarBrands OFF;
GO

-- 7. CAR TYPES
SET IDENTITY_INSERT dbo.CarTypes ON;
INSERT INTO dbo.CarTypes (TypeId, TypeName, Description) VALUES
(1, N'Sedan', N'Xe 4-5 chỗ gầm thấp đô thị lịch lãm'),
(2, N'SUV', N'Xe thể thao đa dụng gầm cao mạnh mẽ'),
(3, N'Crossover', N'Xe đa dụng cỡ nhỏ đô thị linh hoạt'),
(4, N'MPV', N'Xe đa dụng 7 chỗ du lịch tiện nghi'),
(5, N'Hatchback', N'Xe đô thị cỡ nhỏ tiết kiệm nhiên liệu'),
(6, N'Bán tải / Pickup', N'Xe bán tải việt dã địa hình chở đồ');
SET IDENTITY_INSERT dbo.CarTypes OFF;
GO

-- 8. SEATING CAPACITIES
SET IDENTITY_INSERT dbo.SeatingCapacities ON;
INSERT INTO dbo.SeatingCapacities (CapacityId, SeatCount) VALUES 
(1, 4), 
(2, 5), 
(3, 7), 
(4, 8);
SET IDENTITY_INSERT dbo.SeatingCapacities OFF;
GO

-- 9. VEHICLE MODELS
SET IDENTITY_INSERT dbo.VehicleModels ON;
INSERT INTO dbo.VehicleModels (ModelId, BrandId, TypeId, CapacityId, PolicyId, ModelName, ModelYear, Transmission, FuelType, FuelConsumption) VALUES
(1, 1, 3, 2, 3, N'VinFast VF e34', 2023, N'Automatic', N'Electric', N'18 kWh/100km'),
(2, 1, 2, 2, 3, N'VinFast VF 8 Plus', 2024, N'Automatic', N'Electric', N'22 kWh/100km'),
(3, 2, 1, 2, 1, N'Toyota Vios G', 2023, N'Automatic', N'Gasoline', N'5.8L/100km'),
(4, 3, 1, 2, 1, N'Mazda 3 Premium', 2023, N'Automatic', N'Gasoline', N'6.3L/100km'),
(5, 4, 1, 2, 1, N'Hyundai Accent AT', 2024, N'Automatic', N'Gasoline', N'5.6L/100km'),
(6, 5, 1, 2, 1, N'Honda City RS', 2023, N'Automatic', N'Gasoline', N'5.7L/100km'),
(7, 6, 2, 3, 2, N'Ford Everest Titanium', 2023, N'Automatic', N'Diesel', N'7.5L/100km'),
(8, 2, 2, 3, 2, N'Toyota Fortuner Legender', 2023, N'Automatic', N'Diesel', N'7.8L/100km'),
(9, 8, 4, 3, 5, N'Mitsubishi Xpander Premium', 2023, N'Automatic', N'Gasoline', N'6.9L/100km'),
(10, 7, 4, 3, 5, N'Kia Carnival Signature', 2024, N'Automatic', N'Diesel', N'7.2L/100km'),
(11, 1, 2, 3, 3, N'VinFast VF 9 Plus', 2024, N'Automatic', N'Electric', N'25 kWh/100km'),
(12, 9, 1, 2, 4, N'Mercedes-Benz C200 Avantgarde', 2023, N'Automatic', N'Gasoline', N'7.0L/100km'),
(13, 10, 1, 2, 4, N'BMW 320i Sport Line', 2023, N'Automatic', N'Gasoline', N'6.8L/100km');
SET IDENTITY_INSERT dbo.VehicleModels OFF;
GO

-- 10. RENTAL PRICE CONFIGS
SET IDENTITY_INSERT dbo.RentalPriceConfigs ON;
INSERT INTO dbo.RentalPriceConfigs (PriceConfigId, ModelId, BasePriceDaily, BasePriceHourly, WeekendSurcharge, HolidaySurcharge, EffectiveFrom, EffectiveTo, Status) VALUES
(1, 1, 800000.00, 100000.00, 100000.00, 200000.00, '2026-01-01', '2026-12-31', N'Active'),
(2, 2, 1600000.00, 200000.00, 200000.00, 400000.00, '2026-01-01', '2026-12-31', N'Active'),
(3, 3, 700000.00, 90000.00, 100000.00, 150000.00, '2026-01-01', '2026-12-31', N'Active'),
(4, 4, 900000.00, 120000.00, 150000.00, 250000.00, '2026-01-01', '2026-12-31', N'Active'),
(5, 5, 650000.00, 85000.00, 100000.00, 150000.00, '2026-01-01', '2026-12-31', N'Active'),
(6, 6, 750000.00, 95000.00, 100000.00, 180000.00, '2026-01-01', '2026-12-31', N'Active'),
(7, 7, 1500000.00, 190000.00, 200000.00, 350000.00, '2026-01-01', '2026-12-31', N'Active'),
(8, 8, 1400000.00, 180000.00, 200000.00, 350000.00, '2026-01-01', '2026-12-31', N'Active'),
(9, 9, 950000.00, 120000.00, 150000.00, 250000.00, '2026-01-01', '2026-12-31', N'Active'),
(10, 10, 1800000.00, 220000.00, 250000.00, 450000.00, '2026-01-01', '2026-12-31', N'Active'),
(11, 11, 2200000.00, 280000.00, 300000.00, 500000.00, '2026-01-01', '2026-12-31', N'Active'),
(12, 12, 2400000.00, 300000.00, 350000.00, 600000.00, '2026-01-01', '2026-12-31', N'Active'),
(13, 13, 2500000.00, 320000.00, 350000.00, 600000.00, '2026-01-01', '2026-12-31', N'Active');
SET IDENTITY_INSERT dbo.RentalPriceConfigs OFF;
GO

-- 11. VEHICLES (53 XE THỰC TẾ ĐẦY ĐỦ CÁC DÒNG XE, MỖI LOẠI CÓ 4-5 BIỂN SỐ VÀ SỐ KHUNG, SỐ MÁY KHÁC NHAU)
SET IDENTITY_INSERT dbo.Vehicles ON;
INSERT INTO dbo.Vehicles (VehicleId, ModelId, LicensePlate, Color, CurrentOdo, CurrentFuelPercent, VehicleStatus, ParkingLocation, InspectionDate, ChassisNumber, EngineNumber) VALUES
-- =================== NHÓM XE BAN ĐẦU (1 - 20) ===================
(1, 1, '30K-123.45', N'Trắng Ngọc Trai', 12500, 95, N'Available',   N'Bãi Xe Số 1 - Mỹ Đình', '2027-11-15', 'VNFE34A1B2C300001', 'EM-VFE34-00001'),
(2, 2, '30K-678.90', N'Xanh Biển Sâu',  8200,  80, N'Rented',      N'Bãi Xe Số 1 - Mỹ Đình', '2027-10-18', 'VNF8P1A2B3C400002', 'EM-VF8-00002'),
(3, 3, '30H-999.11', N'Bạc',            35000, 90, N'Rented',      N'Bãi Xe Số 2 - Hoàn Kiếm', '2027-09-12', 'RL4VGS3A4B5C00003', '2NR-FE-00003'),
(4, 4, '30G-555.22', N'Đỏ Pha Lê',      21000, 85, N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm', '2027-08-25', 'JM7M3P1A2B3C00004', 'PE-VPS-00004'),
(5, 6, '30H-222.11', N'Đỏ Ruby',        16200, 100, N'Available',  N'Bãi Xe Số 1 - Mỹ Đình', '2027-10-12', 'RLHCTR1A2B3C00005', 'L15ZF-00005'),
(6, 3, '30H-444.55', N'Trắng Ngọc',     18000, 95, N'Reserved',    N'Bãi Xe Số 2 - Hoàn Kiếm', '2027-11-20', 'RL4VGS3A4B5C00006', '2NR-FE-00006'),
(7, 8, '30H-888.33', N'Đen Huyền Bí',   28000, 85, N'Rented',      N'Bãi Xe Số 1 - Mỹ Đình', '2027-08-15', 'AHTFLS2A3B4C00007', '1GD-FTV-00007'),
(8, 9, '30G-666.88', N'Trắng Sứ',       24500, 95, N'Available',   N'Bãi Xe Số 3 - Cầu Giấy', '2027-10-05', 'MMBXP1A2B3C400008', '4A91-00008'),
(9, 1, '30K-456.78', N'Xanh Lam',       9800,  75, N'Rented',      N'Bãi Xe Số 1 - Mỹ Đình', '2028-02-15', 'VNFE34A1B2C300009', 'EM-VFE34-00009'),
(10, 3, '30H-555.44', N'Nâu Vàng',      31500, 85, N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm', '2028-03-05', 'RL4VGS3A4B5C00010', '2NR-FE-00010'),
(11, 5, '30K-333.99', N'Bạc Titan',     14300, 90, N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm', '2027-11-05', 'KMHACT2A3B4C00011', 'G4FL-00011'),
(12, 7, '30K-777.66', N'Xám Chì',       19400, 90, N'Reserved',    N'Bãi Xe Số 1 - Mỹ Đình', '2027-09-30', 'MNBEVT2A3B4C00012', 'YN2S-00012'),
(13, 4, '30G-777.22', N'Xám Titan',     26300, 80, N'Rented',      N'Bãi Xe Số 2 - Hoàn Kiếm', '2028-04-10', 'JM7M3P1A2B3C00013', 'PE-VPS-00013'),
(14, 10, '30E-888.77', N'Đen Ánh Kim',  18600, 100, N'Available',  N'Bãi Xe Số 1 - Mỹ Đình', '2027-09-22', 'KNACNV2A3B4C00014', 'D4HE-00014'),
(15, 9, '30E-222.33', N'Nâu Cà Phê',    38200, 90, N'Available',   N'Bãi Xe Số 3 - Cầu Giấy', '2028-02-18', 'MMBXP1A2B3C400015', '4A91-00015'),
(16, 11, '30K-999.88', N'Xanh Biển Sâu', 9200, 98, N'Available',   N'Bãi Xe Số 1 - Mỹ Đình', '2027-11-18', 'VNF9P1A2B3C400016', 'EM-VF9-00016'),
(17, 12, '30F-123.99', N'Trắng Ngọc Trai', 13200, 95, N'Reserved', N'Bãi Xe Số 2 - Hoàn Kiếm', '2027-08-20', 'WDDC20A1B2C300017', 'M264-00017'),
(18, 13, '30F-999.99', N'Xám Titan',    11500, 95, N'Available',   N'Bãi Xe Số 2 - Hoàn Kiếm', '2027-09-15', 'WBA320A1B2C300018', 'B48B20-00018'),
(19, 7, '30K-111.22', N'Đen Bóng',      40000, 70, N'Maintenance', N'Khu Kỹ Thuật - Bãi Xe Số 1', '2028-03-18', 'MNBEVT2A3B4C00019', 'YN2S-00019'),
(20, 5, '30K-000.11', N'Đỏ Mận',        45000, 60, N'Inactive',    N'Bãi Xe Số 2 - Hoàn Kiếm', '2028-01-30', 'KMHACT2A3B4C00020', 'G4FL-00020'),

-- =================== NHÓM XE BỔ SUNG: MỖI DÒNG XE NHIỀU BIỂN SỐ (21 - 53) ===================
-- Model 1: VinFast VF e34 (Thêm 2 xe -> Tổng 4 xe)
(21, 1, '30K-112.33', N'Xám Titan',     10500, 96, N'Available',   N'Bãi xe trung tâm', '2027-11-20', 'VNFE34A1B2C300021', 'EM-VFE34-00021'),
(22, 1, '30K-115.66', N'Đỏ Ruby',       8400,  92, N'Available',   N'Bãi xe trung tâm', '2028-02-15', 'VNFE34A1B2C300022', 'EM-VFE34-00022'),

-- Model 2: VinFast VF 8 Plus (Thêm 3 xe -> Tổng 4 xe)
(23, 2, '30K-688.12', N'Trắng Ngọc Trai', 6500, 98, N'Available',  N'Bãi xe trung tâm', '2027-10-18', 'VNF8P1A2B3C400023', 'EM-VF8-00023'),
(24, 2, '30K-689.77', N'Đen Ánh Kim',   11200, 90, N'Available',   N'Bãi xe trung tâm', '2028-01-20', 'VNF8P1A2B3C400024', 'EM-VF8-00024'),
(25, 2, '30K-690.88', N'Bạc Titan',     9300,  95, N'Available',   N'Bãi xe trung tâm', '2027-12-10', 'VNF8P1A2B3C400025', 'EM-VF8-00025'),

-- Model 3: Toyota Vios G (Thêm 2 xe -> Tổng 5 xe)
(26, 3, '30H-912.34', N'Đỏ Pha Lê',     15400, 95, N'Available',   N'Bãi xe trung tâm', '2027-09-12', 'RL4VGS3A4B5C00026', '2NR-FE-00026'),
(27, 3, '30H-915.78', N'Đen Ánh Kim',   22100, 90, N'Available',   N'Bãi xe trung tâm', '2028-03-05', 'RL4VGS3A4B5C00027', '2NR-FE-00027'),

-- Model 4: Mazda 3 Premium (Thêm 2 xe -> Tổng 4 xe)
(28, 4, '30G-512.88', N'Trắng Ngọc Trai', 17800, 95, N'Available', N'Bãi xe trung tâm', '2027-08-25', 'JM7M3P1A2B3C00028', 'PE-VPS-00028'),
(29, 4, '30G-516.99', N'Xanh Biển Sâu', 19500, 92, N'Available',   N'Bãi xe trung tâm', '2028-04-10', 'JM7M3P1A2B3C00029', 'PE-VPS-00029'),

-- Model 5: Hyundai Accent AT (Thêm 2 xe -> Tổng 4 xe)
(30, 5, '30K-341.22', N'Trắng Sứ',      12600, 96, N'Available',   N'Bãi xe trung tâm', '2027-11-05', 'KMHACT2A3B4C00030', 'G4FL-00030'),
(31, 5, '30K-345.88', N'Đen Ánh Kim',   16800, 90, N'Available',   N'Bãi xe trung tâm', '2028-01-30', 'KMHACT2A3B4C00031', 'G4FL-00031'),

-- Model 6: Honda City RS (Thêm 3 xe -> Tổng 4 xe)
(32, 6, '30H-231.55', N'Trắng Tinh Khôi', 14200, 95, N'Available', N'Bãi xe trung tâm', '2027-10-12', 'RLHCTR1A2B3C00032', 'L15ZF-00032'),
(33, 6, '30H-235.88', N'Xám Titan',     18100, 90, N'Available',   N'Bãi xe trung tâm', '2028-02-22', 'RLHCTR1A2B3C00033', 'L15ZF-00033'),
(34, 6, '30H-239.99', N'Đen Ánh Độc Tôn', 11900, 100, N'Available', N'Bãi xe trung tâm', '2027-12-28', 'RLHCTR1A2B3C00034', 'L15ZF-00034'),

-- Model 7: Ford Everest Titanium (Thêm 2 xe -> Tổng 4 xe)
(35, 7, '30K-781.33', N'Trắng Tuyết',   16500, 94, N'Available',   N'Bãi xe trung tâm', '2027-09-30', 'MNBEVT2A3B4C00035', 'YN2S-00035'),
(36, 7, '30K-785.66', N'Nâu Ánh Kim',   20400, 90, N'Available',   N'Bãi xe trung tâm', '2028-03-18', 'MNBEVT2A3B4C00036', 'YN2S-00036'),

-- Model 8: Toyota Fortuner Legender (Thêm 3 xe -> Tổng 4 xe)
(37, 8, '30H-891.22', N'Trắng Ngọc Trai', 21300, 92, N'Available', N'Bãi xe trung tâm', '2027-08-15', 'AHTFLS2A3B4C00037', '1GD-FTV-00037'),
(38, 8, '30H-895.55', N'Bạc',           25600, 95, N'Available',   N'Bãi xe trung tâm', '2028-01-14', 'AHTFLS2A3B4C00038', '1GD-FTV-00038'),
(39, 8, '30H-899.77', N'Xám Đồng',      17900, 90, N'Available',   N'Bãi xe trung tâm', '2027-11-26', 'AHTFLS2A3B4C00039', '1GD-FTV-00039'),

-- Model 9: Mitsubishi Xpander Premium (Thêm 2 xe -> Tổng 4 xe)
(40, 9, '30G-671.11', N'Bạc Ánh Kim',   19800, 95, N'Available',   N'Bãi xe trung tâm', '2027-10-05', 'MMBXP1A2B3C400040', '4A91-00040'),
(41, 9, '30G-675.44', N'Đen Huyền Bí',  23200, 90, N'Available',   N'Bãi xe trung tâm', '2028-02-18', 'MMBXP1A2B3C400041', '4A91-00041'),

-- Model 10: Kia Carnival Signature (Thêm 3 xe -> Tổng 4 xe)
(42, 10, '30E-891.33', N'Trắng Ngọc Trai', 13500, 98, N'Available', N'Bãi xe trung tâm', '2027-09-22', 'KNACNV2A3B4C00042', 'D4HE-00042'),
(43, 10, '30E-895.66', N'Xanh Biển Đậm', 17200, 92, N'Available', N'Bãi xe trung tâm', '2028-03-30', 'KNACNV2A3B4C00043', 'D4HE-00043'),
(44, 10, '30E-899.11', N'Xám Kim Loại', 15400, 95, N'Available',   N'Bãi xe trung tâm', '2027-12-14', 'KNACNV2A3B4C00044', 'D4HE-00044'),

-- Model 11: VinFast VF 9 Plus (Thêm 3 xe -> Tổng 4 xe)
(45, 11, '30K-981.22', N'Trắng Ngọc Trai', 7200, 96, N'Available', N'Bãi xe trung tâm', '2027-11-18', 'VNF9P1A2B3C400045', 'EM-VF9-00045'),
(46, 11, '30K-985.55', N'Đen Ánh Kim',  10400, 90, N'Available',   N'Bãi xe trung tâm', '2028-01-25', 'VNF9P1A2B3C400046', 'EM-VF9-00046'),
(47, 11, '30K-988.77', N'Xám Bạc',      8900,  94, N'Available',   N'Bãi xe trung tâm', '2027-10-28', 'VNF9P1A2B3C400047', 'EM-VF9-00047'),

-- Model 12: Mercedes-Benz C200 Avantgarde (Thêm 3 xe -> Tổng 4 xe)
(48, 12, '30F-131.22', N'Đen Obsidian', 12100, 95, N'Available',   N'Bãi xe trung tâm', '2027-08-20', 'WDDC20A1B2C300048', 'M264-00048'),
(49, 12, '30F-135.55', N'Xám Selenite', 14800, 92, N'Available',   N'Bãi xe trung tâm', '2028-02-14', 'WDDC20A1B2C300049', 'M264-00049'),
(50, 12, '30F-139.88', N'Xanh Cavansite', 11400, 98, N'Available', N'Bãi xe trung tâm', '2027-12-05', 'WDDC20A1B2C300050', 'M264-00050'),

-- Model 13: BMW 320i Sport Line (Thêm 3 xe -> Tổng 4 xe)
(51, 13, '30F-981.11', N'Trắng Alpine', 13200, 95, N'Available',   N'Bãi xe trung tâm', '2027-09-15', 'WBA320A1B2C300051', 'B48B20-00051'),
(52, 13, '30F-985.44', N'Đen Sapphire', 16700, 90, N'Available',   N'Bãi xe trung tâm', '2028-01-18', 'WBA320A1B2C300052', 'B48B20-00052'),
(53, 13, '30F-988.66', N'Xanh Phytonic', 10800, 96, N'Available',  N'Bãi xe trung tâm', '2027-11-22', 'WBA320A1B2C300053', 'B48B20-00053');
SET IDENTITY_INSERT dbo.Vehicles OFF;
GO

-- 12. VEHICLE IMAGES (ẢNH XE THỰC TẾ TRONG ASSETS/IMAGES/CARS/)
SET IDENTITY_INSERT dbo.VehicleImages ON;
INSERT INTO dbo.VehicleImages (ImageId, VehicleId, ImageUrl, IsPrimary) VALUES
-- Xe 1: VinFast VF e34
(1, 1, 'assets/images/cars/vfe34_1.png', 1),
(2, 1, 'assets/images/cars/vfe34_2.jpg', 0),
-- Xe 2: VinFast VF 8 Plus
(3, 2, 'assets/images/cars/vf8_1.jpg', 1),
(4, 2, 'assets/images/cars/vf8_2.jpg', 0),
-- Xe 3: Toyota Vios G
(5, 3, 'assets/images/cars/vios_1.jpg', 1),
(6, 3, 'assets/images/cars/vios_2.jpg', 0),
-- Xe 4: Mazda 3 Premium
(7, 4, 'assets/images/cars/mazda3_1.jpg', 1),
(8, 4, 'assets/images/cars/mazda3_2.jpg', 0),
-- Xe 5: Honda City RS
(9, 5, 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg', 1),
-- Xe 6: Toyota Vios G (Reserved)
(10, 6, 'assets/images/cars/vios_3.jpg', 1),
-- Xe 7: Toyota Fortuner Legender
(11, 7, 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg', 1),
-- Xe 8: Mitsubishi Xpander Premium
(12, 8, 'assets/images/cars/vehicle_9_0ba33138-2031-4850-9533-ee4c508cd793.jpg', 1),
-- Xe 9: VinFast VF e34 (Rented)
(13, 9, 'assets/images/cars/vfe34_3.jpg', 1),
-- Xe 10: Toyota Vios (Available)
(14, 10, 'assets/images/cars/vios_4.jpg', 1),
-- Xe 11: Hyundai Accent AT
(15, 11, 'assets/images/cars/vehicle_5_0cecec39-2e0c-44da-9658-86077769c6da.jpg', 1),
-- Xe 12: Ford Everest Titanium (Reserved)
(16, 12, 'assets/images/cars/vehicle_8_50116949-e0db-4270-8a2d-40e073c526b2.jpg', 1),
-- Xe 13: Mazda 3 Premium (Rented)
(17, 13, 'assets/images/cars/mazda3_3.jpg', 1),
-- Xe 14: Kia Carnival Signature
(18, 14, 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg', 1),
-- Xe 15: Mitsubishi Xpander (Available)
(19, 15, 'assets/images/cars/vehicle_9_6eceee1c-304f-42a9-ae36-0fc8da3cd69c.jpg', 1),
-- Xe 16: VinFast VF 9 Plus
(20, 16, 'assets/images/cars/vf8_3.jpg', 1),
-- Xe 17: Mercedes-Benz C200 (Reserved)
(21, 17, 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg', 1),
-- Xe 18: BMW 320i Sport Line
(22, 18, 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg', 1),
-- Xe 19: Ford Everest Titanium (Maintenance)
(23, 19, 'assets/images/cars/vehicle_8_efc80628-fb0f-4e2d-959b-8c98ebe88b01.jpg', 1),
-- Xe 20: Hyundai Accent (Inactive)
(24, 20, 'assets/images/cars/vehicle_5_1c232e0a-82a3-42ee-941b-26c051d4efdf.jpg', 1),

-- Ảnh xe cho các xe mới bổ sung (21 - 53)
(25, 21, 'assets/images/cars/vfe34_1.png', 1),
(26, 22, 'assets/images/cars/vfe34_2.jpg', 1),
(27, 23, 'assets/images/cars/vf8_1.jpg', 1),
(28, 24, 'assets/images/cars/vf8_2.jpg', 1),
(29, 25, 'assets/images/cars/vf8_3.jpg', 1),
(30, 26, 'assets/images/cars/vios_1.jpg', 1),
(31, 27, 'assets/images/cars/vios_2.jpg', 1),
(32, 28, 'assets/images/cars/mazda3_1.jpg', 1),
(33, 29, 'assets/images/cars/mazda3_2.jpg', 1),
(34, 30, 'assets/images/cars/vehicle_5_0cecec39-2e0c-44da-9658-86077769c6da.jpg', 1),
(35, 31, 'assets/images/cars/vehicle_5_1c232e0a-82a3-42ee-941b-26c051d4efdf.jpg', 1),
(36, 32, 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg', 1),
(37, 33, 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg', 1),
(38, 34, 'assets/images/cars/vehicle_10_1492a478-0473-43de-a7fc-aea512bdcfe1.jpg', 1),
(39, 35, 'assets/images/cars/vehicle_8_50116949-e0db-4270-8a2d-40e073c526b2.jpg', 1),
(40, 36, 'assets/images/cars/vehicle_8_efc80628-fb0f-4e2d-959b-8c98ebe88b01.jpg', 1),
(41, 37, 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg', 1),
(42, 38, 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg', 1),
(43, 39, 'assets/images/cars/vehicle_8_3f3cf3d3-c3ed-4cdd-827b-8bbe8b8fb5b4.jpg', 1),
(44, 40, 'assets/images/cars/vehicle_9_0ba33138-2031-4850-9533-ee4c508cd793.jpg', 1),
(45, 41, 'assets/images/cars/vehicle_9_6eceee1c-304f-42a9-ae36-0fc8da3cd69c.jpg', 1),
(46, 42, 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg', 1),
(47, 43, 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg', 1),
(48, 44, 'assets/images/cars/vehicle_9_0babf54f-b2c7-48a6-89c8-3ce60577ddce.jpg', 1),
(49, 45, 'assets/images/cars/vf8_3.jpg', 1),
(50, 46, 'assets/images/cars/vf8_1.jpg', 1),
(51, 47, 'assets/images/cars/vf8_2.jpg', 1),
(52, 48, 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg', 1),
(53, 49, 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg', 1),
(54, 50, 'assets/images/cars/vehicle_10_bfc32b21-2163206.jpg', 1),
(55, 51, 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg', 1),
(56, 52, 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg', 1),
(57, 53, 'assets/images/cars/vehicle_10_5ad276e7-f5f1-4b86-9872-a3bf0ef8e83e.jpg', 1);
SET IDENTITY_INSERT dbo.VehicleImages OFF;
GO

-- 13. VEHICLE MAINTENANCES
SET IDENTITY_INSERT dbo.VehicleMaintenances ON;
INSERT INTO dbo.VehicleMaintenances (MaintenanceId, VehicleId, MaintenanceType, OdoAtService, Cost, ExtraCost, ServiceDate, NextDueOdo, Status, StaffId) VALUES
(1, 19, N'Bảo dưỡng định kỳ 40.000 km, thay dầu máy, kiểm tra má phanh', 40000, 3500000.00, 0.00, '2026-10-02', 50000, N'InProgress', 3),
(2, 3, N'Bảo dưỡng cấp 30.000 km, đảo lốp, vệ sinh bướm ga', 30000, 1800000.00, 250000.00, '2026-09-15', 40000, N'Completed', 4);
SET IDENTITY_INSERT dbo.VehicleMaintenances OFF;
GO

-- Tự động bổ sung mốc bảo dưỡng hoàn tất cho các xe có ODO >= 10.000 km để NextDueOdo nâng lên mốc kế tiếp
INSERT INTO dbo.VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ExtraCost, ServiceDate, NextDueOdo, Status, StaffId, Notes)
SELECT 
    v.VehicleId,
    N'Bảo dưỡng định kỳ cấp 1 (Nghiệm thu vào đội xe)',
    (v.CurrentOdo / 10000) * 10000,
    1500000,
    0,
    DATEADD(DAY, -10, CAST(SYSDATETIME() AS DATE)),
    ((v.CurrentOdo / 10000) + 1) * 10000,
    'Completed',
    3,
    N'Đã hoàn tất bảo dưỡng kỹ thuật định kỳ trước khi đưa vào khai thác kinh doanh.'
FROM dbo.Vehicles v
WHERE v.CurrentOdo >= 10000
  AND NOT EXISTS (
      SELECT 1 FROM dbo.VehicleMaintenances vm 
      WHERE vm.VehicleId = v.VehicleId AND vm.Status = 'Completed' AND vm.NextDueOdo > v.CurrentOdo
  );
GO

-- 14. BOOKINGS (HỢP ĐỒNG THUÊ XE ĐẦY ĐỦ CÁC TRẠNG THÁI: PendingPayment, Confirmed, InProgress, Completed, Cancelled)
SET IDENTITY_INSERT dbo.Bookings ON;
INSERT INTO dbo.Bookings (
    BookingId, BookingCode, CustomerId, VehicleId, PolicyId, 
    PickupDateTime, ReturnDateTime, ActualPickupDateTime, ActualReturnDateTime, 
    PickupLocation, ReturnLocation, DeliveryFee, RentalAmount, DepositAmount, TotalAmount, 
    BookingStatus, PaymentHoldExpiresAt, CreatedAt
) VALUES
-- Đơn 1: Khách vừa đặt, đang chờ thanh toán VNPay 15 phút (PendingPayment)
(1, 'BK-PENDING-01', 1, 1, 3, '2026-10-05 08:00:00', '2026-10-07 18:00:00', NULL, NULL, N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 2400000.00, 8000000.00, 10400000.00, N'PendingPayment', '2026-10-03 10:00:00', '2026-10-03 09:15:00'),

-- Đơn 2: Khách đã cọc thành công, chuẩn bị nhận xe ngày mai (Confirmed / Reserved)
(2, 'BK-CONFIRM-01', 2, 6, 1, '2026-10-04 07:30:00', '2026-10-06 17:30:00', NULL, NULL, N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 1400000.00, 5000000.00, 6400000.00, N'Confirmed', '2026-10-02 14:30:00', '2026-10-02 14:15:00'),

-- Đơn 3: Khách đã cọc xe Ford Everest 7 chỗ du lịch (Confirmed)
(3, 'BK-CONFIRM-02', 3, 12, 2, '2026-10-05 06:00:00', '2026-10-08 20:00:00', NULL, NULL, N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 4500000.00, 10000000.00, 14500000.00, N'Confirmed', '2026-10-02 16:30:00', '2026-10-02 16:00:00'),

-- Đơn 4: Khách thuê xe Mercedes-Benz C200 hạng sang (Confirmed)
(4, 'BK-CONFIRM-03', 4, 17, 4, '2026-10-06 09:00:00', '2026-10-08 18:00:00', NULL, NULL, N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 4800000.00, 15000000.00, 19800000.00, N'Confirmed', '2026-10-03 08:30:00', '2026-10-03 08:10:00'),

-- Đơn 5: Đang thuê ngoài đường, CHỜ TRẢ XE ĐỂ STAFF TEST "NGHIỆM THU & THU HỒI XE" (InProgress)
(5, 'BK-RETURN-01', 1, 3, 1, '2026-10-01 08:00:00', '2026-10-03 18:00:00', '2026-10-01 08:15:00', NULL, N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 2100000.00, 5000000.00, 7100000.00, N'InProgress', '2026-10-01 08:30:00', '2026-09-30 14:00:00'),

-- Đơn 6: Đang thuê xe điện VinFast VF 8, CHỜ TRẢ XE ĐỂ STAFF TEST "NGHIỆM THU & THU HỒI XE" (InProgress)
(6, 'BK-RETURN-02', 2, 2, 3, '2026-10-01 09:00:00', '2026-10-03 17:00:00', '2026-10-01 09:10:00', NULL, N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 3200000.00, 8000000.00, 11200000.00, N'InProgress', '2026-10-01 09:30:00', '2026-09-30 16:30:00'),

-- Đơn 7: Đang thuê xe Fortuner, CHỜ TRẢ XE (InProgress - có va quẹt nhẹ chờ xử lý)
(7, 'BK-RETURN-03', 3, 7, 2, '2026-10-01 07:00:00', '2026-10-04 19:00:00', '2026-10-01 07:15:00', NULL, N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 4200000.00, 10000000.00, 14200000.00, N'InProgress', '2026-10-01 07:30:00', '2026-09-30 18:00:00'),

-- Đơn 8: Đang thuê xe VinFast VF e34 (InProgress)
(8, 'BK-RETURN-04', 4, 9, 3, '2026-10-02 08:30:00', '2026-10-04 18:30:00', '2026-10-02 08:45:00', NULL, N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 1600000.00, 8000000.00, 9600000.00, N'InProgress', '2026-10-02 09:00:00', '2026-10-01 10:00:00'),

-- Đơn 9: Đang thuê xe Mazda 3 Premium (InProgress)
(9, 'BK-RETURN-05', 5, 13, 1, '2026-10-02 10:00:00', '2026-10-05 10:00:00', '2026-10-02 10:15:00', NULL, N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 2700000.00, 5000000.00, 7700000.00, N'InProgress', '2026-10-02 10:30:00', '2026-10-01 15:30:00'),

-- Đơn 10: ĐÃ HOÀN TẤT TRỌN VẸN (Completed - Trả xe đúng hẹn, không sự cố, đã hoàn cọc)
(10, 'BK-DONE-01', 1, 1, 3, '2026-09-20 08:00:00', '2026-09-22 18:00:00', '2026-09-20 08:10:00', '2026-09-22 17:50:00', N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 1600000.00, 8000000.00, 9600000.00, N'Completed', '2026-09-20 08:30:00', '2026-09-19 10:00:00'),

-- Đơn 11: ĐÃ HOÀN TẤT CÓ XỬ LÝ PHÁT SINH (Completed - Trễ giờ + xước nhẹ, cấn trừ cọc và hoàn phần còn lại)
(11, 'BK-DONE-02', 2, 4, 1, '2026-09-25 09:00:00', '2026-09-27 15:00:00', '2026-09-25 09:15:00', '2026-09-27 17:00:00', N'Bãi Xe Số 2 - Hoàn Kiếm', N'Bãi Xe Số 2 - Hoàn Kiếm', 0.00, 1800000.00, 5000000.00, 6800000.00, N'Completed', '2026-09-25 09:30:00', '2026-09-24 11:20:00'),

-- Đơn 12: ĐÃ HỦY (Cancelled - Quá hạn 15 phút không cọc)
(12, 'BK-CANCEL-01', 6, 5, 1, '2026-09-28 08:00:00', '2026-09-30 18:00:00', NULL, NULL, N'Bãi Xe Số 1 - Mỹ Đình', N'Bãi Xe Số 1 - Mỹ Đình', 0.00, 1500000.00, 5000000.00, 6500000.00, N'Cancelled', '2026-09-27 10:15:00', '2026-09-27 10:00:00');
SET IDENTITY_INSERT dbo.Bookings OFF;
GO

-- 15. RENTAL CONTRACT EVIDENCES (HỒ SƠ BÀN GIAO: ẢNH HỢP ĐỒNG, CCCD, GPLX DO STAFF TẢI LÊN)
SET IDENTITY_INSERT dbo.RentalContractEvidences ON;
INSERT INTO dbo.RentalContractEvidences (EvidenceId, BookingId, UploadedByStaffId, ContractImageUrl, CitizenIdImageUrl, LicenseImageUrl, Notes) VALUES
(1, 5, 3, 'assets/images/contracts/contract_bk_05.jpg', 'assets/images/docs/cccd_user_5.jpg', 'assets/images/docs/gplx_user_5.jpg', N'Đã đối chiếu bản gốc CCCD và GPLX hạng B2 hợp lệ, khách ký đủ biên bản bàn giao xe'),
(2, 6, 3, 'assets/images/contracts/contract_bk_06.jpg', 'assets/images/docs/cccd_user_6.jpg', 'assets/images/docs/gplx_user_6.jpg', N'Khách nhận xe pin 100%, kiểm tra không trầy xước, hướng dẫn sử dụng sạc VinFast'),
(3, 7, 3, 'assets/images/contracts/contract_bk_07.jpg', 'assets/images/docs/cccd_user_7.jpg', 'assets/images/docs/gplx_user_7.jpg', N'Bàn giao xe Toyota Fortuner kèm 01 lốp dự phòng, kích nâng và bộ đồ nghề theo xe'),
(4, 8, 3, 'assets/images/contracts/contract_bk_08.jpg', 'assets/images/docs/cccd_user_8.jpg', 'assets/images/docs/gplx_user_8.jpg', N'Bàn giao xe VinFast VF e34 kèm thẻ sạc công cộng'),
(5, 9, 3, 'assets/images/contracts/contract_bk_09.jpg', 'assets/images/docs/cccd_user_9.jpg', 'assets/images/docs/gplx_user_9.jpg', N'Hồ sơ khách thuê Mazda 3 đầy đủ giấy tờ hợp lệ'),
(6, 10, 3, 'assets/images/contracts/contract_bk_10.jpg', 'assets/images/docs/cccd_user_5.jpg', 'assets/images/docs/gplx_user_5.jpg', N'Hồ sơ hoàn tất đợt thuê tháng 9'),
(7, 11, 4, 'assets/images/contracts/contract_bk_11.jpg', 'assets/images/docs/cccd_user_6.jpg', 'assets/images/docs/gplx_user_6.jpg', N'Hồ sơ giao xe ca tối');
SET IDENTITY_INSERT dbo.RentalContractEvidences OFF;
GO

-- 16. PAYMENT TRANSACTIONS (LỊCH SỬ GIAO DỊCH VNPAY: CỌC, TIỀN THUÊ, PHÁT SINH, HOÀN CỌC)
SET IDENTITY_INSERT dbo.PaymentTransactions ON;
INSERT INTO dbo.PaymentTransactions (TransactionId, BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) VALUES
-- Cọc đơn 2
(1, 2, 'VNP_20261002_001', N'VNPay', N'Deposit_Pay', 5000000.00, N'Success', 'NCB', '2026-10-02 14:20:00'),
-- Cọc đơn 3
(2, 3, 'VNP_20261002_002', N'VNPay', N'Deposit_Pay', 10000000.00, N'Success', 'VCB', '2026-10-02 16:15:00'),
-- Cọc đơn 4
(3, 4, 'VNP_20261003_001', N'VNPay', N'Deposit_Pay', 15000000.00, N'Success', 'TCB', '2026-10-03 08:20:00'),
-- Đơn 5 (Đang thuê): Cọc + Thanh toán tiền thuê
(4, 5, 'VNP_20260930_001', N'VNPay', N'Deposit_Pay', 5000000.00, N'Success', 'NCB', '2026-09-30 14:10:00'),
(5, 5, 'VNP_20261001_001', N'VNPay', N'Full_Pay', 2100000.00, N'Success', 'NCB', '2026-10-01 08:10:00'),
-- Đơn 6 (Đang thuê): Cọc + Thanh toán tiền thuê
(6, 6, 'VNP_20260930_002', N'VNPay', N'Deposit_Pay', 8000000.00, N'Success', 'VCB', '2026-09-30 16:40:00'),
(7, 6, 'VNP_20261001_002', N'VNPay', N'Full_Pay', 3200000.00, N'Success', 'VCB', '2026-10-01 09:05:00'),
-- Đơn 7, 8, 9 (Đang thuê): Cọc
(8, 7, 'VNP_20260930_003', N'VNPay', N'Deposit_Pay', 10000000.00, N'Success', 'MB', '2026-09-30 18:15:00'),
(9, 8, 'VNP_20261001_003', N'VNPay', N'Deposit_Pay', 8000000.00, N'Success', 'TCB', '2026-10-01 10:10:00'),
(10, 9, 'VNP_20261001_004', N'VNPay', N'Deposit_Pay', 5000000.00, N'Success', 'NCB', '2026-10-01 15:40:00'),
-- Đơn 10 (Completed): Cọc, Tiền thuê, Hoàn cọc thành công
(11, 10, 'VNP_20260919_001', N'VNPay', N'Deposit_Pay', 8000000.00, N'Success', 'VCB', '2026-09-19 10:15:00'),
(12, 10, 'VNP_20260920_001', N'VNPay', N'Full_Pay', 1600000.00, N'Success', 'VCB', '2026-09-20 08:05:00'),
(13, 10, 'VNP_REF_20260923_01', N'Banking', N'Settlement_Refund', 8000000.00, N'Success', 'VCB', '2026-09-23 10:00:00'),
-- Đơn 11 (Completed): Cọc, Tiền thuê, Hoàn cọc sau khấu trừ
(14, 11, 'VNP_20260924_001', N'VNPay', N'Deposit_Pay', 5000000.00, N'Success', 'TCB', '2026-09-24 11:30:00'),
(15, 11, 'VNP_REF_20260928_01', N'Banking', N'Settlement_Refund', 3810000.00, N'Success', 'TCB', '2026-09-28 15:00:00');
SET IDENTITY_INSERT dbo.PaymentTransactions OFF;
GO

-- 17. INSPECTION REPORTS (BIÊN BẢN KIỂM TRA XE LÚC BÀN GIAO & THU HỒI XE)
SET IDENTITY_INSERT dbo.InspectionReports ON;
INSERT INTO dbo.InspectionReports (
    InspectionId, BookingId, VehicleId, StaffId, InspectionType, 
    OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, ExistingDamage, CustomerSignature, InspectedAt
) VALUES
-- Biên bản bàn giao lúc lấy xe (PreHandover) cho các đơn đang thuê
(1, 5, 3, 3, N'PreHandover', 34650, 95, N'Sơn nguyên bản bóng đẹp, không trầy xước', N'Nội thất sạch sẽ, thảm lót sàn đầy đủ', N'Không có hư hỏng trước đó', 'signature_user_5.png', '2026-10-01 08:15:00'),
(2, 6, 2, 3, N'PreHandover', 8100, 100, N'Xe sạch bóng, đèn còi camera 360 hoạt động hoàn hảo', N'Ghế da sạch, mùi xe mới thơm mát', N'Không có hư hỏng', 'signature_user_6.png', '2026-10-01 09:10:00'),
(3, 7, 7, 3, N'PreHandover', 27600, 90, N'Ngoại thất sạch, lốp xe gai dày đạt chuẩn', N'Nội thất 7 chỗ sạch sẽ', N'Xước dăm rất nhẹ ở mép dưới ba đờ sốc trước', 'signature_user_7.png', '2026-10-01 07:15:00'),
(4, 8, 9, 3, N'PreHandover', 9600, 90, N'Xe điện sạc đầy 90%, lốp đạt chuẩn áp suất', N'Màn hình cảm ứng trung tâm mượt mà', N'Không có hư hỏng', 'signature_user_8.png', '2026-10-02 08:45:00'),
(5, 9, 13, 3, N'PreHandover', 26000, 95, N'Sơn đỏ pha lê nguyên vẹn không vết xước', N'Khoang lái sạch sẽ thơm tho', N'Không có hư hỏng', 'signature_user_9.png', '2026-10-02 10:15:00'),

-- Biên bản bàn giao & thu hồi xe của đơn 10 (Completed)
(6, 10, 1, 3, N'PreHandover', 12100, 100, N'Xe mới xuất sắc', N'Nội thất sạch sẽ', N'Không có hư hỏng', 'signature_user_5.png', '2026-09-20 08:10:00'),
(7, 10, 1, 4, N'Return', 12500, 95, N'Xe hoàn trả nguyên vẹn, không va quẹt trầy xước', N'Nội thất sạch sẽ, không mùi lạ', N'Không phát sinh hư hỏng', 'signature_user_5_return.png', '2026-09-22 17:50:00'),

-- Biên bản bàn giao & thu hồi xe của đơn 11 (Completed - có phát sinh xước cản và trễ giờ)
(8, 11, 4, 3, N'PreHandover', 20500, 95, N'Ngoại thất bóng bẩy', N'Nội thất ghế bọc da cao cấp sạch', N'Không có hư hỏng', 'signature_user_6.png', '2026-09-25 09:15:00'),
(9, 11, 4, 4, N'Return', 21000, 85, N'Có vết xước dài 15cm ở cản trước bên phụ do va quẹt nhẹ vỉa hè', N'Sàn xe dính nhiều bùn đất cát', N'Vết xước mới ở cản trước góc phụ', 'signature_user_6_return.png', '2026-09-27 17:00:00');
SET IDENTITY_INSERT dbo.InspectionReports OFF;
GO

-- 18. INSPECTION IMAGES (ẢNH BIÊN BẢN CÁC GÓC: Front, Rear, LeftSide, RightSide, Dashboard, Interior, DamageDetail)
SET IDENTITY_INSERT dbo.InspectionImages ON;
INSERT INTO dbo.InspectionImages (ImageId, InspectionId, PhotoAngle, ImageUrl, Description) VALUES
(1, 1, N'Front', 'assets/images/inspections/insp_1_front.jpg', N'Góc trước xe Toyota Vios'),
(2, 1, N'Rear', 'assets/images/inspections/insp_1_rear.jpg', N'Góc đuôi xe Toyota Vios'),
(3, 1, N'Dashboard', 'assets/images/inspections/insp_1_dash.jpg', N'Đồng hồ táp-lô ODO 34,650 km, xăng 95%'),
(4, 2, N'Front', 'assets/images/inspections/insp_2_front.jpg', N'Góc trước VinFast VF 8'),
(5, 2, N'Dashboard', 'assets/images/inspections/insp_2_dash.jpg', N'Màn hình pin 100%, ODO 8,100 km'),
(6, 7, N'Front', 'assets/images/inspections/insp_7_front.jpg', N'Đầu xe nghiệm thu lúc trả'),
(7, 7, N'Dashboard', 'assets/images/inspections/insp_7_dash.jpg', N'Đồng hồ lúc nhận xe về ODO 12,500 km, pin 95%'),
(8, 9, N'DamageDetail', 'assets/images/inspections/insp_9_damage.jpg', N'Chụp cận cảnh vết trầy xước cản trước bên phụ dài 15cm'),
(9, 9, N'Dashboard', 'assets/images/inspections/insp_9_dash.jpg', N'Đồng hồ táp-lô lúc trả xe ODO 21,000 km, xăng 85%');
SET IDENTITY_INSERT dbo.InspectionImages OFF;
GO

-- 19. EXTRA CHARGES (PHỤ PHÍ PHÁT SINH KHI TRẢ XE)
SET IDENTITY_INSERT dbo.ExtraCharges ON;
INSERT INTO dbo.ExtraCharges (ChargeId, BookingId, RecordedByStaffId, ChargeType, Amount, Description) VALUES
(1, 11, 4, N'LateReturnFee', 240000.00, N'Phụ phí trễ giờ giao xe: Trả trễ 2 tiếng so với hợp đồng (120,000đ/giờ)'),
(2, 11, 4, N'CleaningFee', 150000.00, N'Phụ phí rửa xe nội ngoại thất do xe dính nhiều bùn đất cát sau chuyến đi');
SET IDENTITY_INSERT dbo.ExtraCharges OFF;
GO

-- 20. INCIDENT DAMAGE CASES (HỒ SƠ BỒI THƯỜNG SỰ CỐ & DUYỆT CỦA QUẢN LÝ)
SET IDENTITY_INSERT dbo.IncidentDamageCases ON;
INSERT INTO dbo.IncidentDamageCases (
    CaseId, BookingId, ApprovedByManagerId, IncidentType, Description, 
    IncidentDateTime, Status, EstimatedRepairCost, ApprovedRepairCost, ManagerNote
) VALUES
-- Case 1: Đã duyệt bồi thường và thanh toán cấn trừ cọc xong (Settled)
(1, 11, 2, N'Scratch', N'Vết xước dài 15cm ở cản trước bên phụ do khách cọ quẹt vỉa hè lúc lùi xe', '2026-09-27 16:30:00', N'Settled', 1000000.00, 800000.00, N'Manager duyệt chi phí sơn dặm cản trước tại gara đối tác 800,000đ, cấn trừ vào cọc khách hàng'),

-- Case 2: Đang chờ Quản lý duyệt bồi thường (Pending)
(2, 7, NULL, N'Collision', N'Khách báo va quẹt nhẹ gương chiếu hậu bên lái bị nứt ốp ngoài', '2026-10-02 15:00:00', N'Pending', 1200000.00, 0.00, N'Chờ xưởng báo giá thay ốp gương chính hãng để Quản lý duyệt');
SET IDENTITY_INSERT dbo.IncidentDamageCases OFF;
GO

-- 21. INCIDENT IMAGES
SET IDENTITY_INSERT dbo.IncidentImages ON;
INSERT INTO dbo.IncidentImages (ImageId, CaseId, PhotoUrl, Description) VALUES
(1, 1, 'assets/images/incidents/case_1_scratch.jpg', N'Hiện trường vết xước cản trước xe Mazda 3'),
(2, 2, 'assets/images/incidents/case_2_mirror.jpg', N'Hiện trường nứt ốp gương xe Fortuner');
SET IDENTITY_INSERT dbo.IncidentImages OFF;
GO

-- 22. DEPOSIT SETTLEMENTS (QUYẾT TOÁN HOÀN TIỀN CỌC THEO QUY CHUẨN 30 NGÀY PHẠT NGUỘI)
SET IDENTITY_INSERT dbo.DepositSettlements ON;
INSERT INTO dbo.DepositSettlements (
    SettlementId, BookingId, ProcessedByStaffId, ApprovedByManagerId, 
    InitialDeposit, DeductedCharges, DeductedDamage, DeductedTrafficFine, RefundAmount, 
    HoldUntilDate, TrafficFineChecked, TrafficFineDetails, SettlementStatus, StaffSettledAt, ManagerRefundedAt
) VALUES
-- Settlement 1: Đã hoàn 100% cọc (RefundedByManager)
(1, 10, 4, 2, 8000000.00, 0.00, 0.00, 0.00, 8000000.00, '2026-09-23', 1, N'Đã tra cứu Cổng Dịch vụ công Quốc gia & CSGT: Không vi phạm giao thông', N'RefundedByManager', '2026-09-22 18:00:00', '2026-09-23 10:00:00'),

-- Settlement 2: Đã hoàn cọc sau khi trừ phụ phí và bồi thường (RefundedByManager)
(2, 11, 4, 2, 5000000.00, 390000.00, 800000.00, 0.00, 3810000.00, '2026-09-28', 1, N'Không vi phạm phạt nguội; Trừ trễ giờ + dọn vệ sinh 390k; Trừ bồi thường sơn cản 800k; Hoàn lại 3,810,000đ', N'RefundedByManager', '2026-09-27 17:30:00', '2026-09-28 15:00:00'),

-- Settlement 3: Đang giữ cọc kiểm tra phạt nguội 30 ngày (HoldingForTrafficFine)
(3, 8, 3, NULL, 8000000.00, 0.00, 0.00, 0.00, 8000000.00, '2026-11-04', 0, N'Hệ thống đang hẹn ngày 2026-11-04 tự động tra cứu phạt nguội trước khi Manager giải ngân hoàn cọc', N'HoldingForTrafficFine', '2026-10-02 09:00:00', NULL);
SET IDENTITY_INSERT dbo.DepositSettlements OFF;
GO

-- 23. RENTAL EXTENSIONS (YÊU CẦU GIA HẠN THUÊ XE)
SET IDENTITY_INSERT dbo.RentalExtensions ON;
INSERT INTO dbo.RentalExtensions (ExtensionId, BookingId, RequestedReturnDateTime, ExtraHours, ExtraAmount, Status, RequestedAt, ReviewedByStaffId, ReviewedAt) VALUES
(1, 5, '2026-10-03 22:00:00', 4, 400000.00, N'Approved', '2026-10-02 14:00:00', 3, '2026-10-02 14:30:00'),
(2, 6, '2026-10-03 23:00:00', 6, 1200000.00, N'Pending', '2026-10-03 08:00:00', NULL, NULL);
SET IDENTITY_INSERT dbo.RentalExtensions OFF;
GO

-- 24. TRIP REVIEWS (ĐÁNH GIÁ CHUYẾN ĐI & PHẢN HỒI KHÁCH HÀNG HIỂN THỊ TRANG CHỦ)
SET IDENTITY_INSERT dbo.TripReviews ON;
INSERT INTO dbo.TripReviews (ReviewId, BookingId, CustomerId, VehicleId, Rating, Comment, ReviewDate) VALUES
(1, 10, 1, 1, 5, N'Xe VinFast VF e34 đi rất êm và bốc, khoang lái rộng rãi, chi phí sạc pin cực kỳ tiết kiệm. Nhân viên hỗ trợ giao xe nhanh và rất nhiệt tình!', '2026-09-23 14:30:00'),
(2, 11, 2, 4, 4, N'Xe Mazda 3 lái đầm chắc, nội thất sang trọng sạch sẽ. Quy trình quyết toán cọc và bồi thường rất minh bạch rõ ràng, sẽ tiếp tục ủng hộ!', '2026-09-28 16:00:00'),
(3, 5, 1, 3, 5, N'Toyota Vios tiết kiệm xăng, máy lạnh mát sâu, đi gia đình rất yên tâm. Thủ tục nhận xe chỉ mất 5 phút!', '2026-10-02 18:00:00');
SET IDENTITY_INSERT dbo.TripReviews OFF;
GO

PRINT N'============================================================================';
PRINT N'==> CHÚC MỪNG: CSDL CarRentalDB ĐÃ ĐƯỢC CẬP NHẬT HOÀN TOÀN CHUẨN XÁC!';
PRINT N'==> ĐÃ NẠP TOÀN BỘ DỮ LIỆU MẪU ĐẦY ĐỦ CÁC TRẠNG THÁI VÀ NGHIỆP VỤ THỰC TẾ!';
PRINT N'============================================================================';
GO

-- BỔ SUNG CỘT CHO BẢNG VEHICLES NẾU CHƯA TỒN TẠI (DÀNH CHO DATABASE HIỆN HỮU)
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Vehicles]') AND name = 'InspectionDate')
BEGIN
    ALTER TABLE [dbo].[Vehicles] ADD [InspectionDate] DATE NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Vehicles]') AND name = 'ChassisNumber')
BEGIN
    ALTER TABLE [dbo].[Vehicles] ADD [ChassisNumber] VARCHAR(50) NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[Vehicles]') AND name = 'EngineNumber')
BEGIN
    ALTER TABLE [dbo].[Vehicles] ADD [EngineNumber] VARCHAR(50) NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[RentalContractEvidences]') AND name = 'DepositReceiptImageUrl')
BEGIN
    ALTER TABLE [dbo].[RentalContractEvidences] ADD [DepositReceiptImageUrl] VARCHAR(500) NULL;
END
GO
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[DepositSettlements]') AND name = 'RefundBankName')
BEGIN
    ALTER TABLE [dbo].[DepositSettlements]
    ADD 
        [RefundBankName] NVARCHAR(100) NULL,
        [RefundAccountNumber] VARCHAR(50) NULL,
        [RefundAccountHolder] NVARCHAR(100) NULL,
        [RefundTransactionRef] VARCHAR(100) NULL;
END
GO

-- 13. DAILY LOT INSPECTIONS (KIỂM KÊ XE TẠI BÃI CUỐI NGÀY)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'DailyLotInspections')
BEGIN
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
    PRIMARY KEY CLUSTERED 
    (
        [InspectionId] ASC
    ) ON [PRIMARY],
    CONSTRAINT [FK_DailyLotInspections_Vehicles] FOREIGN KEY([VehicleId]) REFERENCES [dbo].[Vehicles] ([VehicleId]),
    CONSTRAINT [FK_DailyLotInspections_Users] FOREIGN KEY([StaffId]) REFERENCES [dbo].[Users] ([UserId])
    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY];
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'DailyLotInspectionImages')
BEGIN
    CREATE TABLE [dbo].[DailyLotInspectionImages](
        [ImageId] [int] IDENTITY(1,1) NOT NULL,
        [InspectionId] [int] NOT NULL,
        [ImageUrl] [nvarchar](500) NOT NULL,
    PRIMARY KEY CLUSTERED 
    (
        [ImageId] ASC
    ) ON [PRIMARY],
    CONSTRAINT [FK_DailyLotInspectionImages_DailyLotInspections] FOREIGN KEY([InspectionId]) REFERENCES [dbo].[DailyLotInspections] ([InspectionId]) ON DELETE CASCADE
    ) ON [PRIMARY];
END
GO

-- 14. STAFF STATION ASSIGNMENTS (PHÂN CÔNG TRẠM/BÃI XE CHO STAFF - BR-67)
-- StationName khớp với Vehicles.ParkingLocation / Bookings.PickupLocation.
-- Staff chưa có dòng nào trong bảng này được xem như phụ trách tất cả các bãi.
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'StaffStationAssignments')
BEGIN
    CREATE TABLE [dbo].[StaffStationAssignments](
        [AssignmentId] [int] IDENTITY(1,1) NOT NULL,
        [StaffUserId] [int] NOT NULL,
        [StationName] [nvarchar](100) NOT NULL,
        [AssignedByManagerId] [int] NULL,
        [AssignedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
    PRIMARY KEY CLUSTERED
    (
        [AssignmentId] ASC
    ) ON [PRIMARY],
    CONSTRAINT [UQ_StaffStationAssignments] UNIQUE ([StaffUserId], [StationName]),
    CONSTRAINT [FK_StaffStationAssignments_Staff] FOREIGN KEY([StaffUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_StaffStationAssignments_Manager] FOREIGN KEY([AssignedByManagerId]) REFERENCES [dbo].[Users] ([UserId])
    ) ON [PRIMARY];
END
GO

PRINT N'============================================================================';
PRINT N'==> CHÚC MỪNG: CSDL CarRentalDB ĐÃ ĐƯỢC CẬP NHẬT HOÀN TOÀN CHUẨN XÁC!';
PRINT N'============================================================================';
GO

