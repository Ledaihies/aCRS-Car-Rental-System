USE [CarRentalDB];
GO
SET XACT_ABORT ON;
BEGIN TRAN;
DECLARE @HandoverId INT;
SELECT TOP 1 @HandoverId = BookingId FROM Bookings WHERE BookingCode = 'BK-HANDOVER-01';

DECLARE @ReturnId INT;
SELECT TOP 1 @ReturnId = BookingId FROM Bookings WHERE BookingCode = 'BK-RETURN-02';

-- Insert payments for BK-HANDOVER-01
INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, PayDate)
VALUES (@HandoverId, 'VNPAY1234', 'VNPAY', 'Full_Pay', 18000000, 'Success', GETDATE());

INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, PayDate)
VALUES (@HandoverId, 'VNPAY1235', 'VNPAY', 'Deposit_Pay', 15000000, 'Success', GETDATE());

-- Insert payments for BK-RETURN-02
INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, PayDate)
VALUES (@ReturnId, 'VNPAY9998', 'VNPAY', 'Full_Pay', 20000000, 'Success', GETDATE());

INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, PayDate)
VALUES (@ReturnId, 'VNPAY9999', 'VNPAY', 'Deposit_Pay', 15000000, 'Success', GETDATE());

COMMIT TRAN;