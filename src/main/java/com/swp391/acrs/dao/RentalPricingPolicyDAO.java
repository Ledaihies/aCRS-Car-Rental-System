package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * UC56/UC57 - Bảng giá theo mẫu xe (RentalPriceConfigs) và chính sách thuê (RentalPolicies).
 * Mỗi mẫu xe chỉ có tối đa một bảng giá Active (các truy vấn đặt xe của nhóm JOIN theo Status = 'Active');
 * khi đổi giá, bảng giá cũ chuyển Expired để giữ lịch sử.
 */
public class RentalPricingPolicyDAO extends DBContext {

    /** Mỗi mẫu xe kèm bảng giá Active hiện tại (có thể null) và chính sách đang áp dụng. */
    public List<Map<String, Object>> listModelPrices() throws Exception {
        String sql = "SELECT m.ModelId, m.ModelName, m.ModelYear, b.BrandName, m.PolicyId, p.PolicyName, "
                + "pc.PriceConfigId, pc.BasePriceDaily, pc.BasePriceHourly, pc.WeekendSurcharge, pc.HolidaySurcharge, "
                + "pc.EffectiveFrom, pc.EffectiveTo, "
                + "(SELECT COUNT(*) FROM Vehicles v WHERE v.ModelId = m.ModelId AND v.VehicleStatus <> 'Deleted') AS VehicleCount, "
                + "(SELECT COUNT(*) FROM RentalPriceConfigs h WHERE h.ModelId = m.ModelId AND h.Status <> 'Active') AS HistoryCount "
                + "FROM VehicleModels m JOIN CarBrands b ON b.BrandId = m.BrandId "
                + "LEFT JOIN RentalPolicies p ON p.PolicyId = m.PolicyId "
                + "OUTER APPLY (SELECT TOP 1 * FROM RentalPriceConfigs x WHERE x.ModelId = m.ModelId AND x.Status = 'Active' "
                + "ORDER BY x.EffectiveFrom DESC, x.PriceConfigId DESC) pc "
                + "ORDER BY b.BrandName, m.ModelName";
        return query(sql, List.of());
    }

    /** Lịch sử bảng giá đã hết hiệu lực của một mẫu xe (mới nhất trước). */
    public List<Map<String, Object>> priceHistory(int modelId) throws Exception {
        String sql = "SELECT TOP 10 PriceConfigId, BasePriceDaily, BasePriceHourly, WeekendSurcharge, HolidaySurcharge, "
                + "EffectiveFrom, EffectiveTo, Status FROM RentalPriceConfigs WHERE ModelId = ? AND Status <> 'Active' "
                + "ORDER BY EffectiveTo DESC, PriceConfigId DESC";
        return query(sql, List.of(modelId));
    }

    /** Chính sách thuê kèm số mẫu xe đang áp dụng. */
    public List<Map<String, Object>> listPolicies() throws Exception {
        String sql = "SELECT p.PolicyId, p.PolicyName, p.MinRentalHours, p.BufferHours, p.DepositAmount, p.LateFeePerHour, "
                + "p.CancellationRules, p.Status, p.CreatedAt, u.FullName AS CreatedByName, "
                + "(SELECT COUNT(*) FROM VehicleModels m WHERE m.PolicyId = p.PolicyId) AS ModelCount "
                + "FROM RentalPolicies p LEFT JOIN Users u ON u.UserId = p.CreatedByManagerId "
                + "ORDER BY CASE WHEN p.Status = 'Active' THEN 0 ELSE 1 END, p.PolicyName";
        return query(sql, List.of());
    }

    /**
     * Áp dụng bảng giá mới cho mẫu xe ngay lập tức: bảng giá Active cũ chuyển Expired (EffectiveTo = hiện tại),
     * thêm bảng giá Active mới; đồng thời cập nhật chính sách áp dụng cho mẫu xe nếu được chọn.
     */
    public void savePrice(int modelId, BigDecimal daily, BigDecimal hourly, BigDecimal weekend, BigDecimal holiday,
                          LocalDate effectiveTo, Integer policyId) throws Exception {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT 1 FROM VehicleModels WITH (UPDLOCK, ROWLOCK) WHERE ModelId = ?")) {
                    ps.setInt(1, modelId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) throw new IllegalArgumentException("Không tìm thấy mẫu xe.");
                    }
                }
                if (policyId != null) {
                    ensureActivePolicy(conn, policyId);
                    try (PreparedStatement ps = conn.prepareStatement("UPDATE VehicleModels SET PolicyId = ? WHERE ModelId = ?")) {
                        ps.setInt(1, policyId);
                        ps.setInt(2, modelId);
                        ps.executeUpdate();
                    }
                }
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE RentalPriceConfigs SET Status = 'Expired', EffectiveTo = SYSDATETIME() "
                                + "WHERE ModelId = ? AND Status = 'Active'")) {
                    ps.setInt(1, modelId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO RentalPriceConfigs (ModelId, BasePriceDaily, BasePriceHourly, WeekendSurcharge, "
                                + "HolidaySurcharge, EffectiveFrom, EffectiveTo, Status) VALUES (?, ?, ?, ?, ?, SYSDATETIME(), ?, 'Active')")) {
                    ps.setInt(1, modelId);
                    ps.setBigDecimal(2, daily);
                    ps.setBigDecimal(3, hourly);
                    ps.setBigDecimal(4, weekend);
                    ps.setBigDecimal(5, holiday);
                    ps.setTimestamp(6, Timestamp.valueOf(effectiveTo.atTime(23, 59, 59)));
                    ps.executeUpdate();
                }
                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /** Tạo mới (policyId == null) hoặc cập nhật chính sách thuê. */
    public void savePolicy(Integer policyId, String name, int minHours, int bufferHours, BigDecimal deposit,
                           BigDecimal lateFee, String cancellationRules, int managerId) throws Exception {
        try (Connection conn = getConnection()) {
            String dupSql = policyId == null
                    ? "SELECT 1 FROM RentalPolicies WHERE PolicyName = ?"
                    : "SELECT 1 FROM RentalPolicies WHERE PolicyName = ? AND PolicyId <> ?";
            try (PreparedStatement ps = conn.prepareStatement(dupSql)) {
                ps.setString(1, name);
                if (policyId != null) ps.setInt(2, policyId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) throw new IllegalArgumentException("Tên chính sách đã tồn tại.");
                }
            }
            String sql = policyId == null
                    ? "INSERT INTO RentalPolicies (PolicyName, MinRentalHours, BufferHours, DepositAmount, LateFeePerHour, "
                    + "CancellationRules, CreatedByManagerId, Status) VALUES (?, ?, ?, ?, ?, ?, ?, 'Active')"
                    : "UPDATE RentalPolicies SET PolicyName = ?, MinRentalHours = ?, BufferHours = ?, DepositAmount = ?, "
                    + "LateFeePerHour = ?, CancellationRules = ? WHERE PolicyId = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name);
                ps.setInt(2, minHours);
                ps.setInt(3, bufferHours);
                ps.setBigDecimal(4, deposit);
                ps.setBigDecimal(5, lateFee);
                ps.setString(6, cancellationRules);
                ps.setInt(7, policyId == null ? managerId : policyId);
                if (ps.executeUpdate() == 0) throw new IllegalArgumentException("Không tìm thấy chính sách cần cập nhật.");
            }
        }
    }

    /** Bật / tắt chính sách. Không được tắt chính sách đang được mẫu xe áp dụng. */
    public void setPolicyStatus(int policyId, boolean active) throws Exception {
        try (Connection conn = getConnection()) {
            if (!active) {
                try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM VehicleModels WHERE PolicyId = ?")) {
                    ps.setInt(1, policyId);
                    try (ResultSet rs = ps.executeQuery()) {
                        int used = rs.next() ? rs.getInt(1) : 0;
                        if (used > 0) {
                            throw new IllegalStateException("Chính sách đang được " + used
                                    + " mẫu xe áp dụng. Hãy chuyển các mẫu xe sang chính sách khác trước khi ngưng.");
                        }
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement("UPDATE RentalPolicies SET Status = ? WHERE PolicyId = ?")) {
                ps.setString(1, active ? "Active" : "Inactive");
                ps.setInt(2, policyId);
                if (ps.executeUpdate() == 0) throw new IllegalArgumentException("Không tìm thấy chính sách.");
            }
        }
    }

    private void ensureActivePolicy(Connection conn, int policyId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement("SELECT 1 FROM RentalPolicies WHERE PolicyId = ? AND Status = 'Active'")) {
            ps.setInt(1, policyId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) throw new IllegalArgumentException("Chính sách được chọn không tồn tại hoặc đã ngưng.");
            }
        }
    }

    private List<Map<String, Object>> query(String sql, List<Object> args) throws Exception {
        List<Map<String, Object>> rows = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < args.size(); i++) ps.setObject(i + 1, args.get(i));
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData md = rs.getMetaData();
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int c = 1; c <= md.getColumnCount(); c++) row.put(md.getColumnLabel(c), rs.getObject(c));
                    rows.add(row);
                }
            }
        }
        return rows;
    }
}
