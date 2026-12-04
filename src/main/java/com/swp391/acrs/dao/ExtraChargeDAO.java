package com.swp391.acrs.dao;

import com.swp391.acrs.model.ExtraCharge;
import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO quản lý bảng ExtraCharges phục vụ UC35 (Tính phụ phí trả xe)
 * Database Table: ExtraCharges (ChargeId, BookingId, RecordedByStaffId, ChargeType, Amount, Description, CreatedAt)
 * Enum ChargeType: 'LateReturnFee', 'FuelShortageFee', 'CleaningFee', 'SmokingViolationFee', 'Other'
 */
public class ExtraChargeDAO extends DBContext {

    /**
     * Lưu một khoản phụ thu vào bảng ExtraCharges
     */
    public boolean insertExtraCharge(ExtraCharge charge) {
        String sql = "INSERT INTO ExtraCharges (BookingId, RecordedByStaffId, ChargeType, Amount, Description, CreatedAt) "
                   + "VALUES (?, ?, ?, ?, ?, SYSDATETIME())";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, charge.getBookingId());
            ps.setInt(2, charge.getRecordedByStaffId());
            ps.setString(3, charge.getChargeType());
            ps.setBigDecimal(4, charge.getAmount() != null ? charge.getAmount() : BigDecimal.ZERO);
            ps.setString(5, charge.getDescription());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Lưu danh sách các khoản phụ thu phát sinh trong phiên nghiệm thu trả xe
     */
    public boolean saveExtraCharges(List<ExtraCharge> charges) {
        if (charges == null || charges.isEmpty()) {
            return true;
        }
        String sql = "INSERT INTO ExtraCharges (BookingId, RecordedByStaffId, ChargeType, Amount, Description, CreatedAt) "
                   + "VALUES (?, ?, ?, ?, ?, SYSDATETIME())";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            con.setAutoCommit(false);
            for (ExtraCharge c : charges) {
                if (c.getAmount() == null || c.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
                    continue;
                }
                ps.setInt(1, c.getBookingId());
                ps.setInt(2, c.getRecordedByStaffId());
                ps.setString(3, c.getChargeType());
                ps.setBigDecimal(4, c.getAmount());
                ps.setString(5, c.getDescription());
                ps.addBatch();
            }
            ps.executeBatch();
            con.commit();
            con.setAutoCommit(true);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Lấy toàn bộ các khoản phụ thu theo BookingId
     */
    public List<ExtraCharge> getExtraChargesByBookingId(int bookingId) {
        List<ExtraCharge> list = new ArrayList<>();
        String sql = "SELECT * FROM ExtraCharges WHERE BookingId = ? ORDER BY ChargeId ASC";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ExtraCharge c = new ExtraCharge();
                    c.setChargeId(rs.getInt("ChargeId"));
                    c.setBookingId(rs.getInt("BookingId"));
                    c.setRecordedByStaffId(rs.getInt("RecordedByStaffId"));
                    c.setChargeType(rs.getString("ChargeType"));
                    c.setAmount(rs.getBigDecimal("Amount"));
                    c.setDescription(rs.getString("Description"));
                    c.setCreatedAt(rs.getTimestamp("CreatedAt"));
                    list.add(c);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Tính tổng các khoản phụ thu của một booking
     */
    public BigDecimal getTotalExtraCharges(int bookingId) {
        String sql = "SELECT SUM(Amount) FROM ExtraCharges WHERE BookingId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    BigDecimal total = rs.getBigDecimal(1);
                    return total != null ? total : BigDecimal.ZERO;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return BigDecimal.ZERO;
    }

    /**
     * Xóa các khoản phụ thu cũ nếu cần ghi đè trong phiên nghiệm thu
     */
    public boolean deleteExtraChargesByBookingId(int bookingId) {
        String sql = "DELETE FROM ExtraCharges WHERE BookingId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
