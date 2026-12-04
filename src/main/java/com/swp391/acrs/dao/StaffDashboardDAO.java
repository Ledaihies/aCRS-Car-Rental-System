package com.swp391.acrs.dao;

import com.swp391.acrs.model.BookingDashboardDTO;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class StaffDashboardDAO extends DBContext {

    // Lấy danh sách booking (Chờ giao xe và đang thuê)
    public List<BookingDashboardDTO> getStaffDashboardBookings(String searchQuery) {
        List<BookingDashboardDTO> list = new ArrayList<>();
        String sql = "SELECT b.BookingId, b.BookingCode, u.FullName AS CustomerName, u.PhoneNumber AS CustomerPhone, " +
                     "CASE WHEN b.BookingStatus = 'Confirmed' THEN vm.ModelName ELSE vm.ModelName + ' (' + v.LicensePlate + ')' END AS CarName, " +
                     "b.PickupDateTime, b.ReturnDateTime, b.BookingStatus " +
                     "FROM Bookings b " +
                     "LEFT JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId " +
                     "JOIN Users u ON cp.UserId = u.UserId " +
                     "JOIN Vehicles v ON b.VehicleId = v.VehicleId " +
                     "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "WHERE b.BookingStatus IN ('Confirmed', 'InProgress') " +
                     "AND (b.BookingStatus != 'Confirmed' OR (v.VehicleStatus IN ('Available', 'Reserved') AND b.ReturnDateTime >= SYSDATETIME())) ";

        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            sql += "AND (b.BookingCode LIKE ? OR u.PhoneNumber LIKE ? OR u.FullName LIKE ?) ";
        }
        
        sql += "ORDER BY b.PickupDateTime ASC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
             
            if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                String likeQuery = "%" + searchQuery.trim() + "%";
                ps.setString(1, likeQuery);
                ps.setString(2, likeQuery);
                ps.setString(3, likeQuery);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BookingDashboardDTO dto = new BookingDashboardDTO();
                    dto.setBookingId(rs.getInt("BookingId"));
                    dto.setBookingCode(rs.getString("BookingCode"));
                    dto.setCustomerName(rs.getString("CustomerName"));
                    dto.setCustomerPhone(rs.getString("CustomerPhone"));
                    dto.setCarName(rs.getString("CarName"));
                    dto.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    dto.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    
                    String status = rs.getString("BookingStatus");
                    dto.setBookingStatus(status);
                    
                    // Format UI theo status
                    if ("Confirmed".equals(status)) {
                        dto.setStatusText("Chờ giao xe");
                        dto.setStatusColorClass("bg-yellow-100 text-yellow-700");
                        dto.setActionText("Làm thủ tục giao");
                    } else if ("InProgress".equals(status)) {
                        dto.setStatusText("Đang thuê (Active)");
                        dto.setStatusColorClass("bg-blue-100 text-blue-700");
                        dto.setActionText("Làm thủ tục trả");
                    } else {
                        dto.setStatusText(status);
                        dto.setStatusColorClass("bg-gray-100 text-gray-700");
                        dto.setActionText("Xem chi tiết");
                    }
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countXeChoGiaoHomNay() {
        // Đếm BookingStatus = Confirmed và PickupDateTime trong ngày hôm nay
        String sql = "SELECT COUNT(*) FROM Bookings WHERE BookingStatus = 'Confirmed' " +
                     "AND CAST(PickupDateTime AS DATE) = CAST(GETDATE() AS DATE)";
        return executeCount(sql);
    }

    public int countXeChoTraHomNay() {
        // Đếm BookingStatus = InProgress và ReturnDateTime trong ngày hôm nay mà chưa tạo biên bản trả xe
        String sql = "SELECT COUNT(*) FROM Bookings b WHERE b.BookingStatus = 'InProgress' " +
                     "AND CAST(b.ReturnDateTime AS DATE) = CAST(GETDATE() AS DATE) " +
                     "AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return')";
        return executeCount(sql);
    }

    public int countDaKiemTraHomNay() {
        //đếm số phiếu kiểm tra đã tạo hôm nay
        String sql = "SELECT COUNT(*) FROM InspectionReports WHERE CAST(CreatedAt AS DATE) = CAST(GETDATE() AS DATE)";
        return executeCount(sql);
    }

    private int executeCount(String sql) {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<BookingDashboardDTO> getPendingHandoverBookings() {
        return getBookingsByStatus("Confirmed");
    }

    public List<BookingDashboardDTO> getPendingReturnBookings() {
        return getBookingsByStatus("InProgress");
    }

    private List<BookingDashboardDTO> getBookingsByStatus(String statusFilter) {
        List<BookingDashboardDTO> list = new ArrayList<>();
        String sql = "SELECT b.BookingId, b.BookingCode, u.FullName AS CustomerName, u.PhoneNumber AS CustomerPhone, " +
                     "CASE WHEN b.BookingStatus = 'Confirmed' THEN vm.ModelName ELSE vm.ModelName + ' (' + v.LicensePlate + ')' END AS CarName, " +
                     "b.PickupDateTime, b.ReturnDateTime, b.BookingStatus " +
                     "FROM Bookings b " +
                     "LEFT JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId " +
                     "JOIN Users u ON cp.UserId = u.UserId " +
                     "JOIN Vehicles v ON b.VehicleId = v.VehicleId " +
                     "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                     "WHERE b.BookingStatus = ? " +
                     "AND (b.BookingStatus != 'Confirmed' OR v.VehicleStatus IN ('Available', 'Reserved')) ";
        if ("InProgress".equals(statusFilter)) {
            sql += "AND NOT EXISTS (SELECT 1 FROM InspectionReports ir WHERE ir.BookingId = b.BookingId AND ir.InspectionType = 'Return') ";
        }
        sql += "ORDER BY b.PickupDateTime ASC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
             
            ps.setString(1, statusFilter);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BookingDashboardDTO dto = new BookingDashboardDTO();
                    dto.setBookingId(rs.getInt("BookingId"));
                    dto.setBookingCode(rs.getString("BookingCode"));
                    dto.setCustomerName(rs.getString("CustomerName"));
                    dto.setCustomerPhone(rs.getString("CustomerPhone"));
                    dto.setCarName(rs.getString("CarName"));
                    dto.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    dto.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    
                    String status = rs.getString("BookingStatus");
                    dto.setBookingStatus(status);
                    
                    if ("Confirmed".equals(status)) {
                        dto.setStatusText("Chờ giao xe");
                        dto.setStatusColorClass("bg-yellow-100 text-yellow-700");
                        dto.setActionText("Làm thủ tục giao");
                    } else if ("InProgress".equals(status)) {
                        dto.setStatusText("Đang thuê (Active)");
                        dto.setStatusColorClass("bg-blue-100 text-blue-700");
                        dto.setActionText("Làm thủ tục trả");
                    }
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
