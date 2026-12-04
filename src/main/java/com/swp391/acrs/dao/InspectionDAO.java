package com.swp391.acrs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

import com.swp391.acrs.model.InspectionReport;
import com.swp391.acrs.util.DBContext;

public class InspectionDAO extends DBContext {
    //biên bản giao xe lúc ban đầu
    public InspectionReport getPreHandoverInspectionByBookingId(int bookingId) {
        String sql = "select * from InspectionReports where BookingId = ? and InspectionType = 'PreHandover'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToReport(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    //biên bản nghiệm thu xe khi về bãi
    public InspectionReport getReturnInspectionByBookingId(int bookingId) {
        String sql = "select * from InspectionReports where BookingId = ? and InspectionType = 'Return'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToReport(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }


    //Tạo mới biên bản kiểm tra trả xe và trả về ID tự sinh để lưu tiếp bộ ảnh nghiệm thu.
    public int createReturnInspection(InspectionReport report) {
        String sql = "insert into InspectionReports (BookingId, VehicleId, StaffId, InspectionType, "
                   + "OdoReading, FuelPercent, ExteriorCondition, InteriorCondition, ExistingDamage, "
                   + "CustomerSignature, InspectedAt) "
                   + "values (?, ?, ?, 'Return', ?, ?, ?, ?, ?, ?, SYSDATETIME())";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, report.getBookingId());
            ps.setInt(2, report.getVehicleId());
            ps.setInt(3, report.getStaffId());
            ps.setInt(4, report.getOdoReading());
            ps.setInt(5, report.getFuelPercent());
            ps.setNString(6, report.getExteriorCondition());
            ps.setNString(7, report.getInteriorCondition());
            ps.setNString(8, report.getExistingDamage());
            ps.setNString(9, report.getCustomerSignature());

            int affectedRows = ps.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }


    //Kiểm tra chuyến xe đã được lập biên bản trả xe chưa (chốt chặn trước khi quyết toán cọc).
    public boolean hasReturnInspectionByBookingId(int bookingId) {
        String sql = "select count(*) from InspectionReports where BookingId = ? and InspectionType = 'Return'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private InspectionReport mapResultSetToReport(ResultSet rs) throws Exception {
        InspectionReport report = new InspectionReport();
        report.setInspectionId(rs.getInt("InspectionId"));
        report.setBookingId(rs.getInt("BookingId"));
        report.setVehicleId(rs.getInt("VehicleId"));
        report.setStaffId(rs.getInt("StaffId"));
        report.setInspectionType(rs.getString("InspectionType"));
        report.setOdoReading(rs.getInt("OdoReading"));
        report.setFuelPercent(rs.getInt("FuelPercent"));
        report.setExteriorCondition(rs.getString("ExteriorCondition"));
        report.setInteriorCondition(rs.getString("InteriorCondition"));
        report.setExistingDamage(rs.getString("ExistingDamage"));
        report.setCustomerSignature(rs.getString("CustomerSignature"));
        report.setInspectedAt(rs.getTimestamp("InspectedAt"));
        return report;
    }
}
