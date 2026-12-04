-- Migration: cho phép lưu ảnh CCCD + GPLX lúc giao xe mà chưa có ảnh hợp đồng.
-- Chạy một lần trên database đã tạo từ car_rental_db.sql bản cũ.
ALTER TABLE dbo.RentalContractEvidences ALTER COLUMN ContractImageUrl VARCHAR(500) NULL;
GO
