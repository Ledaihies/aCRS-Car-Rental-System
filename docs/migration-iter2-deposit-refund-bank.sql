-- =========================================================================
-- MIGRATION SCRIPT - ITERATION 2
-- Mục đích: Bổ sung thông tin tài khoản ngân hàng nhận hoàn cọc cho khách hàng
-- Hệ thống hỗ trợ 100% không dùng tiền mặt (Cashless) & Tự động hoàn cọc sau 24h
-- =========================================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('DepositSettlements') AND name = 'RefundBankName')
BEGIN
    ALTER TABLE [dbo].[DepositSettlements]
    ADD 
        [RefundBankName] NVARCHAR(100) NULL,        -- Tên ngân hàng nhận hoàn cọc (VD: Vietcombank, MBBank)
        [RefundAccountNumber] VARCHAR(50) NULL,     -- Số tài khoản ngân hàng nhận hoàn cọc
        [RefundAccountHolder] NVARCHAR(100) NULL,   -- Họ tên chủ tài khoản
        [RefundTransactionRef] VARCHAR(100) NULL;   -- Mã giao dịch hoàn tiền tự động qua cổng thanh toán VNPay
    PRINT 'Da bo sung thanh cong cac cot hoan coc ngan hang vao bang DepositSettlements.';
END
ELSE
BEGIN
    PRINT 'Cac cot hoan coc ngan hang da ton tai trong bang DepositSettlements.';
END
GO
