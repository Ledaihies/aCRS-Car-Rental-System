package com.swp391.acrs.dao;

import com.swp391.acrs.model.CustomerBookingOption;
import com.swp391.acrs.model.IncidentDamageCase;
import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class IncidentDamageDAO extends DBContext {

    //khách thêm mới một sự cố
    public int createCustomerReport(IncidentDamageCase c) {
        String sql = "insert into IncidentDamageCases (BookingId, IncidentType, "
                + "Description, IncidentDateTime, Status, ResolutionType, ResolutionNote) "
                + "values (?, ?, ?, SYSDATETIME(), 'Pending', ?, ?)";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, c.getBookingId());
            ps.setNString(2, c.getIncidentType());
            ps.setNString(3, c.getDescription());
            ps.setNString(4, c.getResolutionType());
            ps.setNString(5, c.getResolutionNote());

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

    //khách bổ sung minh chứng tự giải quyết
    public boolean updateSelfResolutionProof(int caseId, String note, String repairedPhotoUrl, String invoicePhotoUrl) {
        String sql = "update IncidentDamageCases set "
                + "ResolutionNote = coalesce(?, ResolutionNote), "
                + "RepairedPhotoUrl = coalesce(?, RepairedPhotoUrl), "
                + "InvoicePhotoUrl = coalesce(?, InvoicePhotoUrl) "
                + "where CaseId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, note);
            ps.setString(2, repairedPhotoUrl);
            ps.setString(3, invoicePhotoUrl);
            ps.setInt(4, caseId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // danh sách xe đang lưu thông
    public List<CustomerBookingOption> getCustomerActiveBookings(int customerId) {
        List<CustomerBookingOption> list = new ArrayList<>();
        if (customerId <= 0) {
            return list;
        }
        String sql = "select b.BookingId, b.BookingCode, b.BookingStatus, "
                + "coalesce(vm.ModelName, N'Xe thuê') as VehicleName, "
                + "coalesce(v.LicensePlate, N'Chưa gắn biển') as LicensePlate "
                + "from Bookings b "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where b.CustomerId = ? "
                + "and b.BookingStatus = 'InProgress' "
                + "and b.ActualReturnDateTime is null "
                + "and not exists (select 1 from InspectionReports ir where ir.BookingId = b.BookingId and ir.InspectionType = 'Return') "
                + "order by b.BookingId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new CustomerBookingOption(
                            rs.getInt("BookingId"),
                            rs.getString("BookingCode"),
                            rs.getString("BookingStatus"),
                            rs.getString("VehicleName"),
                            rs.getString("LicensePlate")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy toàn bộ lịch sử các vụ sự cố của riêng khách hàng đó để hiển thị trên trang
    public List<IncidentDamageCase> getCustomerCases(int customerId) {
        List<IncidentDamageCase> list = new ArrayList<>();
        if (customerId <= 0) {
            return list;
        }
        String sql = "select c.*, b.BookingCode, "
                + "vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where b.CustomerId = ? "
                + "order by c.CaseId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToCase(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Kiểm tra hồ sơ sự cố có thuộc về khách hàng đang đăng nhập hay không
    public boolean isCaseOwnedByCustomer(int caseId, int customerId) {
        if (caseId <= 0 || customerId <= 0) {
            return false;
        }
        String sql = "SELECT 1 FROM IncidentDamageCases c "
                + "JOIN Bookings b ON c.BookingId = b.BookingId "
                + "WHERE c.CaseId = ? AND b.CustomerId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, caseId);
            ps.setInt(2, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
// dành cho staff, manager
    //tạo hồ sơ thiệt hại xe
    public int createDamageCase(IncidentDamageCase c) {
        String sql = "insert into IncidentDamageCases (BookingId, IncidentType, "
                + "Description, IncidentDateTime, Status, EstimatedRepairCost, ApprovedRepairCost) "
                + "values (?, ?, ?, SYSDATETIME(), 'Pending', ?, ?)";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, c.getBookingId());
            ps.setString(2, c.getIncidentType());
            ps.setString(3, c.getDescription());
            BigDecimal staffCost = c.getEstimatedRepairCost() != null ? c.getEstimatedRepairCost() : BigDecimal.ZERO;
            ps.setBigDecimal(4, staffCost);
            ps.setBigDecimal(5, staffCost);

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

    public boolean reviewDecision(int caseId, int managerId, BigDecimal approvedCost, String newStatus,
            String managerNote) {
        String sql = "update IncidentDamageCases set ApprovedByManagerId = ?, "
                + "ApprovedRepairCost = CASE WHEN ? = 'Rejected' THEN 0 WHEN ? IS NOT NULL AND ? > 0 THEN ? ELSE COALESCE(NULLIF(ApprovedRepairCost, 0), EstimatedRepairCost, 0) END, "
                + "Status = ?, ManagerNote = ? where CaseId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, managerId);
            ps.setString(2, newStatus);
            ps.setBigDecimal(3, approvedCost);
            ps.setBigDecimal(4, approvedCost);
            ps.setBigDecimal(5, approvedCost);
            ps.setString(6, newStatus);
            ps.setString(7, managerNote);
            ps.setInt(8, caseId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean reviewPendingDecision(int caseId, int managerId, BigDecimal approvedCost, String newStatus,
            String managerNote) {
        String sql = "update IncidentDamageCases set ApprovedByManagerId = ?, "
                + "ApprovedRepairCost = CASE WHEN ? = 'Rejected' THEN 0 WHEN ? IS NOT NULL AND ? > 0 THEN ? ELSE COALESCE(NULLIF(ApprovedRepairCost, 0), EstimatedRepairCost, 0) END, "
                + "Status = ?, ManagerNote = ? where CaseId = ? and Status = 'Pending'";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, managerId);
            ps.setString(2, newStatus);
            ps.setBigDecimal(3, approvedCost);
            ps.setBigDecimal(4, approvedCost);
            ps.setBigDecimal(5, approvedCost);
            ps.setString(6, newStatus);
            ps.setString(7, managerNote);
            ps.setInt(8, caseId);
            return ps.executeUpdate() == 1;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    public boolean reviewAndEscalateDamage(int caseId, int managerId, BigDecimal approvedCost, String newStatus,
            String managerNote, String resolutionType, String resolutionNote, String invoicePhotoUrl, String repairedPhotoUrl) {
        String sql = "UPDATE IncidentDamageCases SET ApprovedByManagerId = ?, "
                + "ApprovedRepairCost = CASE WHEN ? = 'Rejected' THEN 0 WHEN ? IS NOT NULL AND ? > 0 THEN ? ELSE COALESCE(NULLIF(ApprovedRepairCost, 0), EstimatedRepairCost, 0) END, "
                + "Status = ?, ManagerNote = ?, "
                + "ResolutionType = COALESCE(?, ResolutionType), "
                + "ResolutionNote = COALESCE(?, ResolutionNote), "
                + "InvoicePhotoUrl = COALESCE(?, InvoicePhotoUrl), "
                + "RepairedPhotoUrl = COALESCE(?, RepairedPhotoUrl) "
                + "WHERE CaseId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, managerId);
            ps.setString(2, newStatus);
            ps.setBigDecimal(3, approvedCost);
            ps.setBigDecimal(4, approvedCost);
            ps.setBigDecimal(5, approvedCost);
            ps.setString(6, newStatus);
            ps.setNString(7, managerNote);
            ps.setNString(8, (resolutionType != null && !resolutionType.trim().isEmpty()) ? resolutionType.trim() : null);
            ps.setNString(9, (resolutionNote != null && !resolutionNote.trim().isEmpty()) ? resolutionNote.trim() : null);
            ps.setString(10, (invoicePhotoUrl != null && !invoicePhotoUrl.trim().isEmpty()) ? invoicePhotoUrl.trim() : null);
            ps.setString(11, (repairedPhotoUrl != null && !repairedPhotoUrl.trim().isEmpty()) ? repairedPhotoUrl.trim() : null);
            ps.setInt(12, caseId);
            boolean ok = ps.executeUpdate() > 0;
            if (ok) {
                String syncSql = "UPDATE ds SET "
                        + "ds.DeductedDamage = ISNULL((SELECT SUM(ApprovedRepairCost) FROM IncidentDamageCases WHERE BookingId = ds.BookingId AND Status IN ('ManagerApproved', 'Settled')), 0), "
                        + "ds.RefundAmount = CASE WHEN ds.InitialDeposit - ISNULL((SELECT SUM(ApprovedRepairCost) FROM IncidentDamageCases WHERE BookingId = ds.BookingId AND Status IN ('ManagerApproved', 'Settled')), 0) - ISNULL(ds.DeductedCharges, 0) > 0 "
                        + "                  THEN ds.InitialDeposit - ISNULL((SELECT SUM(ApprovedRepairCost) FROM IncidentDamageCases WHERE BookingId = ds.BookingId AND Status IN ('ManagerApproved', 'Settled')), 0) - ISNULL(ds.DeductedCharges, 0) "
                        + "                  ELSE 0 END "
                        + "FROM DepositSettlements ds "
                        + "JOIN IncidentDamageCases idc ON idc.BookingId = ds.BookingId "
                        + "WHERE idc.CaseId = ?";
                try (PreparedStatement psSync = con.prepareStatement(syncSql)) {
                    psSync.setInt(1, caseId);
                    psSync.executeUpdate();
                } catch (Exception ignored) {}
            }
            return ok;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

//Nhân viên bàn giao xe lúc nhận xe về ghi nhận tiền khấu hao hao mòn/trầy xước trực tiếp
    public boolean updateStaffDepreciation(int bookingId, BigDecimal staffDepreciation, String staffNote) {
        String sql = "update IncidentDamageCases set "
                + "ApprovedRepairCost = ?, "
                + "ResolutionNote = case when ? is not null and ? <> '' then "
                + "  coalesce(ResolutionNote + ' | ', '') + N'Staff khấu hao: ' + ? "
                + "  else ResolutionNote end "
                + "where BookingId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBigDecimal(1, staffDepreciation != null ? staffDepreciation : BigDecimal.ZERO);
            ps.setNString(2, staffNote);
            ps.setNString(3, staffNote);
            ps.setNString(4, staffNote);
            ps.setInt(5, bookingId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
// truy vấn chi tiết 1 vụ sự cố theo id
    public IncidentDamageCase getCaseById(int caseId) {
        String sql = "select c.*, b.BookingCode, "
                + "vm.ModelName as CarName, v.LicensePlate, "
                + "coalesce(u.FullName, N'Khách hàng') as CustomerName, u.PhoneNumber as CustomerPhone "
                + "from IncidentDamageCases c "
                + "left join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "left join CustomerProfiles cp on b.CustomerId = cp.CustomerId "
                + "left join Users u on cp.UserId = u.UserId "
                + "where c.CaseId = ?";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, caseId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCase(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
//toàn bộ các sự cố phát sinh của 1 hợp đồng
    public List<IncidentDamageCase> getCasesByBookingId(int bookingId) {
        List<IncidentDamageCase> list = new ArrayList<>();
        String sql = "select c.*, b.BookingCode, vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "left join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where c.BookingId = ? order by c.IncidentDateTime desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToCase(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countPendingCases(int bookingId) {
        String sql = "select count(*) from IncidentDamageCases where BookingId = ? and Status = 'Pending'";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public boolean hasApprovedDamage(int bookingId) {
        String sql = "select count(*) from IncidentDamageCases where BookingId = ? and Status in ('ManagerApproved', 'Settled')";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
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

    public List<IncidentDamageCase> getAllCases() {
        List<IncidentDamageCase> list = new ArrayList<>();
        String sql = "select c.*, b.BookingCode, vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "left join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "order by c.CaseId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSetToCase(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<IncidentDamageCase> getCasesByStatus(String status) {
        List<IncidentDamageCase> list = new ArrayList<>();
        String sql = "select c.*, b.BookingCode, vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "left join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId "
                + "where c.Status = ? order by c.CaseId desc";
        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToCase(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<IncidentDamageCase> searchCases(String status, String bookingCode) {
        List<IncidentDamageCase> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("select c.*, b.BookingCode, vm.ModelName as CarName, v.LicensePlate "
                + "from IncidentDamageCases c "
                + "left join Bookings b on c.BookingId = b.BookingId "
                + "left join Vehicles v on b.VehicleId = v.VehicleId "
                + "left join VehicleModels vm on v.ModelId = vm.ModelId where 1=1 ");
        List<Object> params = new ArrayList<>();

        if (status != null && !status.trim().isEmpty() && !"all".equalsIgnoreCase(status.trim())) {
            sql.append("and c.Status = ? ");
            params.add(status.trim());
        }

        if (bookingCode != null && !bookingCode.trim().isEmpty()) {
            sql.append("and (b.BookingCode like ? or cast(c.BookingId as varchar) = ?) ");
            params.add("%" + bookingCode.trim() + "%");
            params.add(bookingCode.trim());
        }

        sql.append("order by c.CaseId desc");

        try (Connection con = getConnection();
                PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToCase(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private IncidentDamageCase mapResultSetToCase(ResultSet rs) throws Exception {
        IncidentDamageCase c = new IncidentDamageCase();
        c.setCaseId(rs.getInt("CaseId"));
        c.setBookingId(rs.getInt("BookingId"));
        int approvedBy = rs.getInt("ApprovedByManagerId");
        c.setApprovedByManagerId(rs.wasNull() ? null : approvedBy);
        c.setIncidentType(rs.getString("IncidentType"));
        c.setDescription(rs.getString("Description"));
        c.setIncidentDateTime(rs.getTimestamp("IncidentDateTime"));
        c.setStatus(rs.getString("Status"));
        c.setEstimatedRepairCost(rs.getBigDecimal("EstimatedRepairCost"));
        c.setApprovedRepairCost(rs.getBigDecimal("ApprovedRepairCost"));
        c.setManagerNote(rs.getString("ManagerNote"));
        try {
            c.setBookingCode(rs.getString("BookingCode"));
        } catch (Exception ignored) {
        }
        try {
            c.setResolutionType(rs.getString("ResolutionType"));
        } catch (Exception ignored) {
        }
        try {
            c.setResolutionNote(rs.getString("ResolutionNote"));
        } catch (Exception ignored) {
        }
        try {
            c.setRepairedPhotoUrl(rs.getString("RepairedPhotoUrl"));
        } catch (Exception ignored) {
        }
        try {
            c.setInvoicePhotoUrl(rs.getString("InvoicePhotoUrl"));
        } catch (Exception ignored) {
        }
        try {
            c.setCarName(rs.getString("CarName"));
        } catch (Exception ignored) {
        }
        try {
            c.setLicensePlate(rs.getString("LicensePlate"));
        } catch (Exception ignored) {
        }
        try {
            c.setCustomerName(rs.getString("CustomerName"));
        } catch (Exception ignored) {
        }
        try {
            c.setCustomerPhone(rs.getString("CustomerPhone"));
        } catch (Exception ignored) {
        }
        return c;
    }
}
