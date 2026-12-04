package com.swp391.acrs.util;

import com.swp391.acrs.dao.PaymentTransactionDAO;
import com.swp391.acrs.model.PaymentTransaction;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Random;

/**
 * Dịch vụ Fintech: Tự động hoàn cọc qua cổng chi trả điện tử VNPay Payout / Napas 24/7
 * Mô phỏng giải pháp 100% không dùng tiền mặt (Cashless Payment & Automated Deposit Refund)
 */
public class FintechPayoutService {

    private static final PaymentTransactionDAO paymentTransactionDAO = new PaymentTransactionDAO();

    public static class PayoutResult {
        private final boolean success;
        private final String transactionRef;
        private final BigDecimal amount;
        private final String bankName;
        private final String accountNumber;
        private final String accountHolder;
        private final String message;

        public PayoutResult(boolean success, String transactionRef, BigDecimal amount,
                            String bankName, String accountNumber, String accountHolder, String message) {
            this.success = success;
            this.transactionRef = transactionRef;
            this.amount = amount;
            this.bankName = bankName;
            this.accountNumber = accountNumber;
            this.accountHolder = accountHolder;
            this.message = message;
        }

        public boolean isSuccess() { return success; }
        public String getTransactionRef() { return transactionRef; }
        public BigDecimal getAmount() { return amount; }
        public String getBankName() { return bankName; }
        public String getAccountNumber() { return accountNumber; }
        public String getAccountHolder() { return accountHolder; }
        public String getMessage() { return message; }
    }

    /**
     * Kích hoạt lệnh hoàn cọc điện tử tự động bắn tiền về tài khoản ngân hàng của khách
     */
    public static PayoutResult processAutoRefund(int bookingId, BigDecimal refundAmount,
                                                String bankName, String accountNumber, String accountHolder) {
        if (refundAmount == null || refundAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return new PayoutResult(false, null, BigDecimal.ZERO, bankName, accountNumber, accountHolder,
                    "Số tiền hoàn cọc phải lớn hơn 0 VNĐ.");
        }

        String safeBank = (bankName != null && !bankName.trim().isEmpty()) ? bankName.trim() : "Vietcombank";
        String safeAcc = (accountNumber != null && !accountNumber.trim().isEmpty()) ? accountNumber.trim() : "190368889999";
        String safeHolder = (accountHolder != null && !accountHolder.trim().isEmpty()) ? accountHolder.trim() : "KHACH HANG";

        // Sinh mã giao dịch điện tử chuẩn Fintech VNPay Payout
        String timeStamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        int randomSuffix = 1000 + new Random().nextInt(9000);
        String payoutTxnRef = "VNP_PAYOUT_" + timeStamp + "_" + randomSuffix;

        // Lưu vào bảng PaymentTransactions
        PaymentTransaction pt = new PaymentTransaction();
        pt.setBookingId(bookingId);
        pt.setTransactionRef(payoutTxnRef);
        pt.setPaymentMethod("VNPay Payout / Napas 247");
        pt.setTransactionType("Settlement_Refund");
        pt.setAmount(refundAmount);
        pt.setTransactionStatus("Success");
        pt.setBankCode(toBankCode(safeBank));
        pt.setPayDate(new Date());

        boolean saved = paymentTransactionDAO.createTransaction(pt);
        if (saved) {
            String msg = "Giao dịch chi hộ hoàn cọc qua VNPay Payout Napas 24/7 thành công! " +
                    "Mã GD: " + payoutTxnRef + " | Số tiền: " + refundAmount.toPlainString() + " ₫ | " +
                    "Đến STK: " + safeAcc + " (" + safeBank + " - " + safeHolder + ")";
            return new PayoutResult(true, payoutTxnRef, refundAmount, safeBank, safeAcc, safeHolder, msg);
        } else {
            return new PayoutResult(false, null, refundAmount, safeBank, safeAcc, safeHolder,
                    "Lỗi khi lưu vết giao dịch hoàn cọc điện tử vào hệ thống.");
        }
    }

    /**
     * Chuẩn hóa tên ngân hàng thành mã BankCode ngắn gọn (<= 20 ký tự) cho bảng PaymentTransactions (cột BankCode varchar(20))
     */
    public static String toBankCode(String bankName) {
        if (bankName == null || bankName.trim().isEmpty()) {
            return "VCB";
        }
        String normalized = bankName.trim().toLowerCase();
        if (normalized.contains("ngoại thương") || normalized.contains("vietcombank") || normalized.contains("vcb")) {
            return "VCB";
        } else if (normalized.contains("kỹ thương") || normalized.contains("techcombank") || normalized.contains("tcb")) {
            return "TCB";
        } else if (normalized.contains("quân đội") || normalized.contains("mbbank") || normalized.contains("mb")) {
            return "MB";
        } else if (normalized.contains("công thương") || normalized.contains("vietinbank") || normalized.contains("ctg")) {
            return "CTG";
        } else if (normalized.contains("đầu tư") || normalized.contains("bidv")) {
            return "BIDV";
        } else if (normalized.contains("nông nghiệp") || normalized.contains("agribank")) {
            return "AGRIBANK";
        } else if (normalized.contains("thịnh vượng") || normalized.contains("vpbank") || normalized.contains("vpb")) {
            return "VPB";
        } else if (normalized.contains("á châu") || normalized.contains("acb")) {
            return "ACB";
        } else if (normalized.contains("tiên phong") || normalized.contains("tpbank") || normalized.contains("tpb")) {
            return "TPB";
        } else if (normalized.contains("sài gòn thương tín") || normalized.contains("sacombank") || normalized.contains("stb")) {
            return "STB";
        } else if (normalized.contains("hàng hải") || normalized.contains("msb")) {
            return "MSB";
        } else if (normalized.contains("phát triển") || normalized.contains("hdbank") || normalized.contains("hdb")) {
            return "HDB";
        } else if (normalized.contains("quốc tế") || normalized.contains("vib")) {
            return "VIB";
        } else if (normalized.contains("shb")) {
            return "SHB";
        } else if (normalized.contains("ocb")) {
            return "OCB";
        }

        String plain = stripDiacritics(bankName).replaceAll("[^a-zA-Z0-9]", "").toUpperCase();
        if (plain.isEmpty()) {
            plain = "BANK";
        }
        return plain.length() > 20 ? plain.substring(0, 20) : plain;
    }

    private static String stripDiacritics(String src) {
        if (src == null) return "";
        String nfd = java.text.Normalizer.normalize(src, java.text.Normalizer.Form.NFD);
        return nfd.replaceAll("\\p{InCombiningDiacriticalMarks}+", "").replace("đ", "d").replace("Đ", "D");
    }
}
