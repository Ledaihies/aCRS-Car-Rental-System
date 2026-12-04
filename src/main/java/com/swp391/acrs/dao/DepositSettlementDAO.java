package com.swp391.acrs.dao;

import com.swp391.acrs.model.DepositSettlement;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class DepositSettlementDAO extends DBContext {

    // bien ban thanh toan tien coc
    public DepositSettlement getByBookingId(int bookingId) {
        String sql = "select * from DepositSettlements where BookingId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    DepositSettlement s = new DepositSettlement();
                    s.setSettlementId(rs.getInt("SettlementId"));
                    s.setBookingId(rs.getInt("BookingId"));
                    s.setProcessedByStaffId(rs.getInt("ProcessedByStaffId"));
                    int approvedBy = rs.getInt("ApprovedByManagerId");
                    s.setApprovedByManagerId(rs.wasNull() ? null : approvedBy);
                    s.setInitialDeposit(rs.getBigDecimal("InitialDeposit"));
                    s.setDeductedCharges(rs.getBigDecimal("DeductedCharges"));
                    s.setDeductedDamage(rs.getBigDecimal("DeductedDamage"));
                    s.setDeductedTrafficFine(rs.getBigDecimal("DeductedTrafficFine"));
                    s.setRefundAmount(rs.getBigDecimal("RefundAmount"));
                    s.setHoldUntilDate(rs.getDate("HoldUntilDate"));
                    s.setTrafficFineChecked(rs.getBoolean("TrafficFineChecked"));
                    s.setTrafficFineDetails(rs.getString("TrafficFineDetails"));
                    s.setSettlementStatus(rs.getString("SettlementStatus"));
                    s.setStaffSettledAt(rs.getTimestamp("StaffSettledAt"));
                    s.setManagerRefundedAt(rs.getTimestamp("ManagerRefundedAt"));
                    try {
                        s.setRefundBankName(rs.getString("RefundBankName"));
                        s.setRefundAccountNumber(rs.getString("RefundAccountNumber"));
                        s.setRefundAccountHolder(rs.getString("RefundAccountHolder"));
                        s.setRefundTransactionRef(rs.getString("RefundTransactionRef"));
                    } catch (Exception ignored) {}
                    return s;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean isSettlementFinished(int bookingId) {
        String sql = "select SettlementStatus from DepositSettlements where BookingId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String status = rs.getString("SettlementStatus");
                    return "RefundedByManager".equalsIgnoreCase(status)
                        || "Completed".equalsIgnoreCase(status)
                        || "HeldForTrafficFine".equalsIgnoreCase(status);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Hoàn tất quyết toán cọc Đợt 2 (Bảo lưu phạt nguội) sau khi Manager tra cứu dữ liệu CSGT.
     */
    public boolean finalizeTrafficFineRefund(int bookingId, int managerId, java.math.BigDecimal trafficFineDeduction,
                                             java.math.BigDecimal additionalRefund, String fineDetails, String evidenceUrl) {
        String fetchSql = "SELECT RefundAmount, TrafficFineDetails FROM DepositSettlements WHERE BookingId = ?";
        String updateSql = "UPDATE DepositSettlements SET ApprovedByManagerId = ?, "
                         + "DeductedTrafficFine = ?, "
                         + "RefundAmount = ?, "
                         + "TrafficFineChecked = 1, "
                         + "TrafficFineDetails = ?, "
                         + "SettlementStatus = 'RefundedByManager', "
                         + "ManagerRefundedAt = SYSDATETIME() "
                         + "WHERE BookingId = ?";
        try (Connection con = getConnection()) {
            java.math.BigDecimal currentRefund = java.math.BigDecimal.ZERO;
            String oldDetails = "";
            try (PreparedStatement psFetch = con.prepareStatement(fetchSql)) {
                psFetch.setInt(1, bookingId);
                try (ResultSet rs = psFetch.executeQuery()) {
                    if (rs.next()) {
                        java.math.BigDecimal cr = rs.getBigDecimal("RefundAmount");
                        if (cr != null) currentRefund = cr;
                        String od = rs.getString("TrafficFineDetails");
                        if (od != null) oldDetails = od;
                    }
                }
            }

            java.math.BigDecimal totalRefund = currentRefund.add(additionalRefund != null ? additionalRefund : java.math.BigDecimal.ZERO);
            String mergedDetails = (oldDetails.isEmpty() ? "" : oldDetails + " | ") 
                                 + "Đợt 2 (Phạt nguội): " + (fineDetails != null ? fineDetails : "Đã rà soát CSGT.")
                                 + " [Hoàn thêm Đợt 2: " + (additionalRefund != null ? additionalRefund.toPlainString() : "0") + " VNĐ]";
            if (evidenceUrl != null && !evidenceUrl.trim().isEmpty()) {
                mergedDetails += " [Ảnh chứng từ Đợt 2: " + evidenceUrl.trim() + "]";
            }

            try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                ps.setInt(1, managerId);
                ps.setBigDecimal(2, trafficFineDeduction != null ? trafficFineDeduction : java.math.BigDecimal.ZERO);
                ps.setBigDecimal(3, totalRefund);
                ps.setString(4, mergedDetails);
                ps.setInt(5, bookingId);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean saveOrUpdateSettlement(DepositSettlement s) {
        String checkSql = "SELECT COUNT(*) FROM DepositSettlements WHERE BookingId = ?";
        String insertSql = "INSERT INTO DepositSettlements (BookingId, ProcessedByStaffId, ApprovedByManagerId, "
                         + "InitialDeposit, DeductedCharges, DeductedDamage, DeductedTrafficFine, RefundAmount, "
                         + "HoldUntilDate, TrafficFineChecked, TrafficFineDetails, SettlementStatus, StaffSettledAt, ManagerRefundedAt, "
                         + "RefundBankName, RefundAccountNumber, RefundAccountHolder, RefundTransactionRef) "
                         + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, SYSDATETIME(), ?, ?, ?, ?, ?)";
        String updateSql = "UPDATE DepositSettlements SET ProcessedByStaffId = ?, ApprovedByManagerId = ?, "
                         + "InitialDeposit = ?, DeductedCharges = ?, DeductedDamage = ?, DeductedTrafficFine = ?, "
                         + "RefundAmount = ?, HoldUntilDate = ?, TrafficFineChecked = ?, TrafficFineDetails = ?, "
                         + "SettlementStatus = ?, ManagerRefundedAt = ?, RefundBankName = ?, RefundAccountNumber = ?, "
                         + "RefundAccountHolder = ?, RefundTransactionRef = ? WHERE BookingId = ?";
        try (Connection con = getConnection()) {
            boolean exists = false;
            try (PreparedStatement ps = con.prepareStatement(checkSql)) {
                ps.setInt(1, s.getBookingId());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        exists = rs.getInt(1) > 0;
                    }
                }
            }
            if (exists) {
                try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                    ps.setInt(1, s.getProcessedByStaffId());
                    if (s.getApprovedByManagerId() != null) {
                        ps.setInt(2, s.getApprovedByManagerId());
                    } else {
                        ps.setNull(2, java.sql.Types.INTEGER);
                    }
                    ps.setBigDecimal(3, s.getInitialDeposit());
                    ps.setBigDecimal(4, s.getDeductedCharges());
                    ps.setBigDecimal(5, s.getDeductedDamage());
                    ps.setBigDecimal(6, s.getDeductedTrafficFine());
                    ps.setBigDecimal(7, s.getRefundAmount());
                    ps.setDate(8, s.getHoldUntilDate() != null ? new java.sql.Date(s.getHoldUntilDate().getTime()) : new java.sql.Date(System.currentTimeMillis()));
                    ps.setBoolean(9, s.isTrafficFineChecked());
                    ps.setString(10, s.getTrafficFineDetails());
                    ps.setString(11, s.getSettlementStatus());
                    if (s.getManagerRefundedAt() != null) {
                        ps.setTimestamp(12, new java.sql.Timestamp(s.getManagerRefundedAt().getTime()));
                    } else {
                        ps.setNull(12, java.sql.Types.TIMESTAMP);
                    }
                    ps.setString(13, s.getRefundBankName());
                    ps.setString(14, s.getRefundAccountNumber());
                    ps.setString(15, s.getRefundAccountHolder());
                    ps.setString(16, s.getRefundTransactionRef());
                    ps.setInt(17, s.getBookingId());
                    return ps.executeUpdate() > 0;
                }
            } else {
                try (PreparedStatement ps = con.prepareStatement(insertSql)) {
                    ps.setInt(1, s.getBookingId());
                    ps.setInt(2, s.getProcessedByStaffId());
                    if (s.getApprovedByManagerId() != null) {
                        ps.setInt(3, s.getApprovedByManagerId());
                    } else {
                        ps.setNull(3, java.sql.Types.INTEGER);
                    }
                    ps.setBigDecimal(4, s.getInitialDeposit());
                    ps.setBigDecimal(5, s.getDeductedCharges());
                    ps.setBigDecimal(6, s.getDeductedDamage());
                    ps.setBigDecimal(7, s.getDeductedTrafficFine());
                    ps.setBigDecimal(8, s.getRefundAmount());
                    ps.setDate(9, s.getHoldUntilDate() != null ? new java.sql.Date(s.getHoldUntilDate().getTime()) : new java.sql.Date(System.currentTimeMillis()));
                    ps.setBoolean(10, s.isTrafficFineChecked());
                    ps.setString(11, s.getTrafficFineDetails());
                    ps.setString(12, s.getSettlementStatus());
                    if (s.getManagerRefundedAt() != null) {
                        ps.setTimestamp(13, new java.sql.Timestamp(s.getManagerRefundedAt().getTime()));
                    } else {
                        ps.setNull(13, java.sql.Types.TIMESTAMP);
                    }
                    ps.setString(14, s.getRefundBankName());
                    ps.setString(15, s.getRefundAccountNumber());
                    ps.setString(16, s.getRefundAccountHolder());
                    ps.setString(17, s.getRefundTransactionRef());
                    return ps.executeUpdate() > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
