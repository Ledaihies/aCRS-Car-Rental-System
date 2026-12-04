/*
 * Iter2 - UC30/UC33 Chứng từ giao xe (VehicleHandoverServlet / HandoverEvidenceServlet).
 * Màn giao xe lưu ảnh biên lai thu cọc vào RentalContractEvidences.DepositReceiptImageUrl.
 * car_rental_db.sql bản mới đã có cột này; DB tạo từ bản cũ thì thiếu và màn giao xe sẽ lỗi khi lưu.
 *
 * Các cột khác dùng cho chức năng này đã có sẵn trong schema gốc, không cần thay đổi:
 *   - RentalContractEvidences.ContractImageUrl  (ảnh hợp đồng đã ký)
 *   - InspectionReports.CustomerSignature       (khóa ảnh PNG chữ ký khách)
 *   - PaymentTransactions (Deposit_Pay, PaymentMethod = N'Cash', TransactionRef = 'CASH-DEP-<BookingId>')
 *
 * Chỉ THÊM cột (cho phép NULL), không xóa/sửa dữ liệu cũ. An toàn khi chạy lại nhiều lần.
 */
IF COL_LENGTH('dbo.RentalContractEvidences', 'DepositReceiptImageUrl') IS NULL
    ALTER TABLE dbo.RentalContractEvidences ADD DepositReceiptImageUrl VARCHAR(500) NULL;
GO
