package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

public class AdminContractDAO extends DBContext {

    public Map<String, Object> getContractDetail(int bookingId) throws Exception {
        Map<String, Object> detail = new HashMap<>();
        
        // 1. lấy các thông tin của hợp đồng thuê xe
        String sqlBooking = "SELECT b.*, COALESCE(b.LicensePlateSnapshot, v.LicensePlate) AS LicensePlate, " +
                            "COALESCE(b.VehicleModelSnapshot, vm.ModelName) AS ModelName, " +
                            "v.ChassisNumber, v.EngineNumber, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.ParkingLocation, " +
                            "u.FullName AS CustomerName, u.PhoneNumber, cp.CitizenId " +
                            "FROM Bookings b " +
                            "JOIN Vehicles v ON b.VehicleId = v.VehicleId " +
                            "JOIN VehicleModels vm ON v.ModelId = vm.ModelId " +
                            "JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId " +
                            "JOIN Users u ON cp.UserId = u.UserId " +
                            "WHERE b.BookingId = ?";
                            
        try (Connection conn = getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlBooking)) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) {
                            detail.put(md.getColumnLabel(i), rs.getObject(i));
                        }
                    } else {
                        return null; // Not found
                    }
                }
            }

            // 2. lấy toàn bộ lịch sử các giao dịch thanh toán thành công
            List<Map<String, Object>> payments = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM PaymentTransactions WHERE BookingId = ? AND TransactionStatus = 'Success' ORDER BY PayDate ASC")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> pay = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) pay.put(md.getColumnLabel(i), rs.getObject(i));
                        payments.add(pay);
                    }
                }
            }
            detail.put("Payments", payments);
            
            // tính tổng số tiền thuê xe mà khách hàng thực tế đã trả
            java.math.BigDecimal totalPaid = java.math.BigDecimal.ZERO;
            for (Map<String, Object> p : payments) {
                if ("Full_Pay".equals(p.get("TransactionType")) || "Rental_Pay".equals(p.get("TransactionType"))) {
                    totalPaid = totalPaid.add((java.math.BigDecimal) p.get("Amount"));
                }
            }
            detail.put("TotalPaid", totalPaid);

            // lấy hồ sơ chứng từ điện tử đính kèm hợp đồng
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT e.*, u.FullName AS UploadedByName " +
                    "FROM RentalContractEvidences e " +
                    "LEFT JOIN Users u ON e.UploadedByStaffId = u.UserId " +
                    "WHERE e.BookingId = ?")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        detail.put("ContractImageUrl", rs.getString("ContractImageUrl"));
                        detail.put("CitizenIdImageUrl", rs.getString("CitizenIdImageUrl"));
                        detail.put("LicenseImageUrl", rs.getString("LicenseImageUrl"));
                        detail.put("DepositReceiptImageUrl", rs.getString("DepositReceiptImageUrl"));
                        detail.put("EvidenceUploadedAt", rs.getTimestamp("UploadedAt"));
                        detail.put("EvidenceUploadedByName", rs.getString("UploadedByName"));
                    }
                }
            }

            // lấy Biên bản kiểm tra tình trạng xe lúc bàn giao
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT TOP 1 r.*, u.FullName AS StaffName " +
                    "FROM InspectionReports r LEFT JOIN Users u ON r.StaffId = u.UserId " +
                    "WHERE r.BookingId = ? AND r.InspectionType IN ('PreHandover', 'Handover') " +
                    "ORDER BY r.InspectionId DESC")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> preHandover = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) preHandover.put(md.getColumnLabel(i), rs.getObject(i));
                        
                        // Lấy bộ ảnh chụp các góc xung quanh xe lúc giao
                        preHandover.put("images", getInspectionImages(conn, rs.getInt("InspectionId")));
                        detail.put("PreHandover", preHandover);
                    }
                }
            }

            // lấy Biên bản kiểm tra xe lúc KHÁCH TRẢ XE
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT TOP 1 r.*, u.FullName AS StaffName " +
                    "FROM InspectionReports r LEFT JOIN Users u ON r.StaffId = u.UserId " +
                    "WHERE r.BookingId = ? AND r.InspectionType = 'Return' " +
                    "ORDER BY r.InspectionId DESC")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> ret = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) ret.put(md.getColumnLabel(i), rs.getObject(i));
                        
                        ret.put("images", getInspectionImages(conn, rs.getInt("InspectionId")));
                        detail.put("ReturnReport", ret);
                    }
                }
            }

            // tự động tính toán mức tiêu hao thực tế của chuyến đi
            if (detail.get("PreHandover") instanceof Map<?, ?> pre && detail.get("ReturnReport") instanceof Map<?, ?> ret) {
                Object preOdoObj = pre.get("OdoReading");
                Object retOdoObj = ret.get("OdoReading");
                if (preOdoObj instanceof Number preOdo && retOdoObj instanceof Number retOdo) {
                    detail.put("KmDriven", Math.max(0, retOdo.intValue() - preOdo.intValue()));
                }
                Object preFuelObj = pre.get("FuelPercent");
                Object retFuelObj = ret.get("FuelPercent");
                if (preFuelObj instanceof Number preFuel && retFuelObj instanceof Number retFuel) {
                    detail.put("FuelDiff", retFuel.intValue() - preFuel.intValue());
                }
            }

            // truy vấn toàn bộ Biên bản Quyết toán & Hoàn cọc (Deposit Settlement)
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT ds.*, uStaff.FullName AS StaffName, uMgr.FullName AS ManagerName " +
                    "FROM DepositSettlements ds " +
                    "LEFT JOIN Users uStaff ON ds.ProcessedByStaffId = uStaff.UserId " +
                    "LEFT JOIN Users uMgr ON ds.ApprovedByManagerId = uMgr.UserId " +
                    "WHERE ds.BookingId = ?")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> set = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) set.put(md.getColumnLabel(i), rs.getObject(i));
                        detail.put("Settlement", set);
                    }
                }
            }

            // truy vấn toàn bộ các vụ sự cố / tổn thất hư hại xe (Incident Damage Cases) xảy ra trong suốt thời gian khách thuê xe theo hợp đồng
            List<Map<String, Object>> damages = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT d.*, uMgr.FullName AS ApprovedByManagerName " +
                    "FROM IncidentDamageCases d " +
                    "LEFT JOIN Users uMgr ON d.ApprovedByManagerId = uMgr.UserId " +
                    "WHERE d.BookingId = ? " +
                    "ORDER BY d.IncidentDateTime DESC")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> d = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) d.put(md.getColumnLabel(i), rs.getObject(i));
                        
                        // Load images for this incident case
                        int caseId = rs.getInt("CaseId");
                        d.put("images", getIncidentImages(conn, caseId));
                        damages.add(d);
                    }
                }
            }
            detail.put("Damages", damages);

            // truy vấn toàn bộ danh sách các khoản PHỤ PHÍ PHÁT SINH (Extra Charges) của chuyến đi
            List<Map<String, Object>> extraCharges = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT ec.*, u.FullName AS StaffName " +
                    "FROM ExtraCharges ec LEFT JOIN Users u ON ec.RecordedByStaffId = u.UserId " +
                    "WHERE ec.BookingId = ? ORDER BY ec.CreatedAt ASC")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> ec = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) ec.put(md.getColumnLabel(i), rs.getObject(i));
                        extraCharges.add(ec);
                    }
                }
            }
            detail.put("ExtraCharges", extraCharges);

            // truy vấn toàn bộ lịch sử các lần GIA HẠN THUÊ XE (Rental Extensions)
            List<Map<String, Object>> extensions = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT re.*, u.FullName AS StaffName " +
                    "FROM RentalExtensions re LEFT JOIN Users u ON re.ReviewedByStaffId = u.UserId " +
                    "WHERE re.BookingId = ? ORDER BY re.RequestedAt ASC")) {
                ps.setInt(1, bookingId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> ext = new HashMap<>();
                        ResultSetMetaData md = rs.getMetaData();
                        for (int i = 1; i <= md.getColumnCount(); i++) ext.put(md.getColumnLabel(i), rs.getObject(i));
                        extensions.add(ext);
                    }
                }
            }
            detail.put("Extensions", extensions);

            // xác định chữ ký số / bằng chứng ký kết hợp đồng của khách hàng
            String customerSignature = null;
            String signatureType = null;
            if (detail.get("ContractImageUrl") != null && !detail.get("ContractImageUrl").toString().isBlank()) {
                customerSignature = detail.get("ContractImageUrl").toString();
                signatureType = "ContractEvidence";
            } else if (detail.get("PreHandover") instanceof Map<?, ?> pre && pre.get("CustomerSignature") != null && !pre.get("CustomerSignature").toString().isBlank()) {
                customerSignature = pre.get("CustomerSignature").toString();
                signatureType = "PreHandover";
            } else if (detail.get("ReturnReport") instanceof Map<?, ?> ret && ret.get("CustomerSignature") != null && !ret.get("CustomerSignature").toString().isBlank()) {
                customerSignature = ret.get("CustomerSignature").toString();
                signatureType = "Return";
            }
            detail.put("CustomerSignature", customerSignature);
            detail.put("SignatureType", signatureType);
        }
        return detail;
    }



    //lấy toàn bộ danh sách ảnh (ảnh hiện trường va chạm, vết nứt/xước, ảnh sửa chữa xe hoặc ảnh hóa đơn gara) của một vụ sự cố cụ thể (caseId) từ bảng IncidentImages
    private List<Map<String, String>> getIncidentImages(Connection conn, int caseId) throws SQLException {
        List<Map<String, String>> images = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement("SELECT PhotoUrl, Description FROM IncidentImages WHERE CaseId = ?")) {
            ps.setInt(1, caseId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> img = new HashMap<>();
                    img.put("url", rs.getString("PhotoUrl"));
                    img.put("description", rs.getString("Description"));
                    images.add(img);
                }
            }
        }
        return images;
    }


    //truy vấn toàn bộ bộ ảnh chụp ngoại quan các góc xe (đầu xe, đuôi xe, sườn trái, sườn phải, nóc xe, nội thất, đồng hồ ODO...) của một biên bản kiểm định cụ thể (inspectionId) từ bảng InspectionImages.
    private List<Map<String, String>> getInspectionImages(Connection conn, int inspectionId) throws SQLException {
        List<Map<String, String>> images = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement("SELECT PhotoAngle, ImageUrl FROM InspectionImages WHERE InspectionId = ?")) {
            ps.setInt(1, inspectionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> img = new HashMap<>();
                    img.put("angle", rs.getString("PhotoAngle"));
                    img.put("url", rs.getString("ImageUrl"));
                    images.add(img);
                }
            }
        }
        return images;
    }
}
