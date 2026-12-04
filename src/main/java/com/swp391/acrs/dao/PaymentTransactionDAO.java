package com.swp391.acrs.dao;

import com.swp391.acrs.model.PaymentTransaction;
import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class PaymentTransactionDAO extends DBContext {

    public boolean createTransaction(PaymentTransaction pt) {
        String sql = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, pt.getBookingId());
            ps.setString(2, pt.getTransactionRef());
            ps.setString(3, pt.getPaymentMethod() != null ? pt.getPaymentMethod() : "VNPay");
            ps.setString(4, pt.getTransactionType() != null ? pt.getTransactionType() : "RENTAL_PAYMENT");
            ps.setBigDecimal(5, pt.getAmount());
            ps.setString(6, pt.getTransactionStatus() != null ? pt.getTransactionStatus() : "Success");
            String bankCode = pt.getBankCode();
            if (bankCode != null && bankCode.trim().length() > 20) {
                bankCode = bankCode.trim().substring(0, 20);
            }
            ps.setString(7, bankCode != null ? bankCode.trim() : null);
            ps.setTimestamp(8, pt.getPayDate() != null ? new Timestamp(pt.getPayDate().getTime()) : new Timestamp(System.currentTimeMillis()));
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<PaymentTransaction> getTransactionsByBookingId(int bookingId) {
        List<PaymentTransaction> list = new ArrayList<>();
        String sql = "SELECT * FROM PaymentTransactions WHERE BookingId = ? ORDER BY PayDate DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToTransaction(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public PaymentTransaction getTransactionByRef(String transactionRef) {
        String sql = "SELECT * FROM PaymentTransactions WHERE TransactionRef = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, transactionRef);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToTransaction(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean hasSuccessfulDeposit(int bookingId) {
        String sql = "SELECT 1 FROM PaymentTransactions WHERE BookingId = ? AND TransactionType IN ('DEPOSIT_PAYMENT', 'Deposit_Pay') AND TransactionStatus = 'Success'";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public BigDecimal getExtraCompensationPaid(int bookingId) {
        String sql = "SELECT SUM(Amount) FROM PaymentTransactions WHERE BookingId = ? "
                   + "AND TransactionType IN ('Extra_Charge_Pay', 'EXTRA_COMPENSATION', 'COMPENSATION_PAYMENT') "
                   + "AND (TransactionRef NOT LIKE 'EXT-%' OR TransactionRef IS NULL) "
                   + "AND TransactionStatus = 'Success'";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    BigDecimal val = rs.getBigDecimal(1);
                    return val != null ? val : BigDecimal.ZERO;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return BigDecimal.ZERO;
    }

    public PaymentTransaction getExtraCompensationTransaction(int bookingId) {
        String sql = "SELECT TOP 1 * FROM PaymentTransactions WHERE BookingId = ? "
                   + "AND TransactionType IN ('Extra_Charge_Pay', 'EXTRA_COMPENSATION', 'COMPENSATION_PAYMENT') "
                   + "AND (TransactionRef NOT LIKE 'EXT-%' OR TransactionRef IS NULL) "
                   + "AND TransactionStatus = 'Success' ORDER BY PayDate DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToTransaction(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<PaymentTransaction> getAllTransactions() {
        List<PaymentTransaction> list = new ArrayList<>();
        String sql = "SELECT pt.*, b.BookingCode, vm.ModelName, cb.BrandName, b.BookingStatus " +
                     "FROM PaymentTransactions pt " +
                     "LEFT JOIN Bookings b ON pt.BookingId = b.BookingId " +
                     "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId " +
                     "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "LEFT JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
                     "ORDER BY pt.PayDate DESC, pt.TransactionId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                PaymentTransaction pt = mapResultSetToTransaction(rs);
                pt.setBookingCode(rs.getString("BookingCode"));
                String brand = rs.getString("BrandName");
                String model = rs.getString("ModelName");
                pt.setVehicleName((brand != null ? brand + " " : "") + (model != null ? model : ""));
                pt.setBookingStatus(rs.getString("BookingStatus"));
                list.add(pt);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean updateTransactionStatus(String transactionRef, String status) {
        String sql = "UPDATE PaymentTransactions SET TransactionStatus = ? WHERE TransactionRef = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, transactionRef);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

        public List<PaymentTransaction> getTransactionsByCustomerId(int customerId) {
        List<PaymentTransaction> list = new ArrayList<>();
        syncMissingTransactionsForCustomer(customerId);

        String sql = "SELECT pt.*, b.BookingCode, vm.ModelName, cb.BrandName, b.BookingStatus " +
                     "FROM PaymentTransactions pt " +
                     "JOIN Bookings b ON pt.BookingId = b.BookingId " +
                     "LEFT JOIN Vehicles v ON b.VehicleId = v.VehicleId " +
                     "LEFT JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "LEFT JOIN CarBrands cb ON vm.BrandId = cb.BrandId " +
                     "WHERE b.CustomerId = ? " +
                     "ORDER BY pt.PayDate DESC, pt.TransactionId DESC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    PaymentTransaction pt = mapResultSetToTransaction(rs);
                    pt.setBookingCode(rs.getString("BookingCode"));
                    String brand = rs.getString("BrandName");
                    String model = rs.getString("ModelName");
                    pt.setVehicleName((brand != null ? brand + " " : "") + (model != null ? model : ""));
                    pt.setBookingStatus(rs.getString("BookingStatus"));
                    list.add(pt);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public void syncMissingTransactionsForCustomer(int customerId) {
        if (customerId <= 0) return;

        // 1. Tiền thuê xe (Full_Pay) cho đơn đã xác nhận/đang thuê/hoàn thành
        String sqlRental = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) " +
                "SELECT b.BookingId, " +
                "       'VNP_' + b.BookingCode + '_' + CAST(DATEDIFF(s, '1970-01-01', b.CreatedAt) AS VARCHAR), " +
                "       'VNPay', 'Full_Pay', b.TotalAmount, 'Success', 'NCB', b.CreatedAt " +
                "FROM Bookings b " +
                "WHERE b.CustomerId = ? AND b.BookingStatus IN ('Confirmed', 'InProgress', 'Completed') " +
                "  AND NOT EXISTS (SELECT 1 FROM PaymentTransactions pt WHERE pt.BookingId = b.BookingId AND pt.TransactionType IN ('Full_Pay', 'RENTAL_PAYMENT'))";

        // 2. Tiền cọc xe (Deposit_Pay) khi nhận xe tại trạm
        String sqlDeposit = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) " +
                "SELECT b.BookingId, " +
                "       'VQR_DEP_' + b.BookingCode + '_' + CAST(b.BookingId AS VARCHAR), " +
                "       'VietQR MBBank', 'Deposit_Pay', ISNULL(ds.InitialDeposit, b.DepositAmount), 'Success', 'MBBank', " +
                "       ISNULL(b.ActualPickupDateTime, b.PickupDateTime) " +
                "FROM Bookings b " +
                "LEFT JOIN DepositSettlements ds ON ds.BookingId = b.BookingId " +
                "WHERE b.CustomerId = ? " +
                "  AND (b.BookingStatus IN ('InProgress', 'Completed') OR (ds.InitialDeposit IS NOT NULL AND ds.InitialDeposit > 0)) " +
                "  AND ISNULL(ds.InitialDeposit, b.DepositAmount) > 0 " +
                "  AND NOT EXISTS (SELECT 1 FROM PaymentTransactions pt WHERE pt.BookingId = b.BookingId AND pt.TransactionType IN ('Deposit_Pay', 'DEPOSIT_PAYMENT'))";

        // 3. Tiền khấu trừ / Phụ phí / Hư hại (Extra_Charge_Pay)
        String sqlDeduction = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) " +
                "SELECT b.BookingId, " +
                "       'DED_' + b.BookingCode + '_' + CAST(ds.SettlementId AS VARCHAR), " +
                "       N'Khấu trừ cọc / Phụ phí xe', 'Extra_Charge_Pay', " +
                "       (ISNULL(ds.DeductedCharges, 0) + ISNULL(ds.DeductedDamage, 0)), 'Success', N'Hệ thống trạm', " +
                "       ISNULL(ds.StaffSettledAt, ISNULL(b.ActualReturnDateTime, SYSDATETIME())) " +
                "FROM Bookings b " +
                "JOIN DepositSettlements ds ON ds.BookingId = b.BookingId " +
                "WHERE b.CustomerId = ? " +
                "  AND (ISNULL(ds.DeductedCharges, 0) + ISNULL(ds.DeductedDamage, 0)) > 0 " +
                "  AND NOT EXISTS (SELECT 1 FROM PaymentTransactions pt WHERE pt.BookingId = b.BookingId AND pt.TransactionType IN ('Extra_Charge_Pay', 'EXTRA_COMPENSATION', 'COMPENSATION_PAYMENT'))";

        // 4. Tiền hoàn cọc (Settlement_Refund) qua Napas 24/7
        String sqlRefund = "INSERT INTO PaymentTransactions (BookingId, TransactionRef, PaymentMethod, TransactionType, Amount, TransactionStatus, BankCode, PayDate) " +
                "SELECT b.BookingId, " +
                "       ISNULL(ds.RefundTransactionRef, 'VNP_PAYOUT_' + b.BookingCode + '_' + CAST(ds.SettlementId AS VARCHAR)), " +
                "       'VNPay Payout / Napas 247', 'Settlement_Refund', ds.RefundAmount, 'Success', " +
                "       ISNULL(ds.RefundBankName, 'Napas247'), " +
                "       ISNULL(ds.ManagerRefundedAt, ISNULL(ds.StaffSettledAt, SYSDATETIME())) " +
                "FROM Bookings b " +
                "JOIN DepositSettlements ds ON ds.BookingId = b.BookingId " +
                "WHERE b.CustomerId = ? AND ds.RefundAmount > 0 " +
                "  AND ds.SettlementStatus IN ('Completed', 'RefundedByManager', 'Refunded') " +
                "  AND NOT EXISTS (SELECT 1 FROM PaymentTransactions pt WHERE pt.BookingId = b.BookingId AND pt.TransactionType IN ('Settlement_Refund', 'DEPOSIT_REFUND', 'REFUND'))";

        try (Connection con = getConnection()) {
            try (PreparedStatement ps1 = con.prepareStatement(sqlRental)) {
                ps1.setInt(1, customerId);
                ps1.executeUpdate();
            }
            try (PreparedStatement ps2 = con.prepareStatement(sqlDeposit)) {
                ps2.setInt(1, customerId);
                ps2.executeUpdate();
            }
            try (PreparedStatement ps3 = con.prepareStatement(sqlDeduction)) {
                ps3.setInt(1, customerId);
                ps3.executeUpdate();
            }
            try (PreparedStatement ps4 = con.prepareStatement(sqlRefund)) {
                ps4.setInt(1, customerId);
                ps4.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private PaymentTransaction mapResultSetToTransaction(ResultSet rs) throws Exception {
        PaymentTransaction pt = new PaymentTransaction();
        pt.setTransactionId(rs.getInt("TransactionId"));
        pt.setBookingId(rs.getInt("BookingId"));
        pt.setTransactionRef(rs.getString("TransactionRef"));
        pt.setPaymentMethod(rs.getString("PaymentMethod"));
        pt.setTransactionType(rs.getString("TransactionType"));
        pt.setAmount(rs.getBigDecimal("Amount"));
        pt.setTransactionStatus(rs.getString("TransactionStatus"));
        pt.setBankCode(rs.getString("BankCode"));
        pt.setPayDate(rs.getTimestamp("PayDate"));
        return pt;
    }
}
