/*
 * Iter2 - Luồng gia hạn thuê xe (CustomerExtensionServlet / ManagerExtensionServlet).
 * RentalExtensionDAO ghi ghi chú của khách hàng (CustomerNote) và của Manager (ManagerNote)
 * vào bảng RentalExtensions. Chạy script này một lần trên DB đã tạo từ car_rental_db.sql cũ.
 * Script an toàn khi chạy lại nhiều lần.
 */
IF COL_LENGTH('dbo.RentalExtensions', 'CustomerNote') IS NULL
    ALTER TABLE dbo.RentalExtensions ADD CustomerNote NVARCHAR(500) NULL;
GO

IF COL_LENGTH('dbo.RentalExtensions', 'ManagerNote') IS NULL
    ALTER TABLE dbo.RentalExtensions ADD ManagerNote NVARCHAR(1000) NULL;
GO
