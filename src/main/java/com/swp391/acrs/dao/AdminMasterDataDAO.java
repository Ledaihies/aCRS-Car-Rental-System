package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import com.swp391.acrs.util.MasterDataRules;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * UC63 - Quản lý danh mục: Hãng xe (CarBrands), Phân khúc (CarTypes), Số chỗ ngồi (SeatingCapacities).
 * Mỗi bản ghi trả về kèm "UsageCount" = số VehicleModels đang tham chiếu, phục vụ BR-72.
 */
public class AdminMasterDataDAO extends DBContext {

    // ------------------------------------------------------------------ Danh sách

    public List<Map<String, Object>> listBrands() throws Exception {
        return query("SELECT b.BrandId, b.BrandName, b.Country, b.LogoUrl, "
                + "(SELECT COUNT(*) FROM VehicleModels m WHERE m.BrandId = b.BrandId) AS UsageCount "
                + "FROM CarBrands b ORDER BY b.BrandName");
    }

    public List<Map<String, Object>> listTypes() throws Exception {
        return query("SELECT t.TypeId, t.TypeName, t.Description, "
                + "(SELECT COUNT(*) FROM VehicleModels m WHERE m.TypeId = t.TypeId) AS UsageCount "
                + "FROM CarTypes t ORDER BY t.TypeName");
    }

    public List<Map<String, Object>> listCapacities() throws Exception {
        return query("SELECT s.CapacityId, s.SeatCount, "
                + "(SELECT COUNT(*) FROM VehicleModels m WHERE m.CapacityId = s.CapacityId) AS UsageCount "
                + "FROM SeatingCapacities s ORDER BY s.SeatCount");
    }

    // ------------------------------------------------------------------ Hãng xe

    public void saveBrand(Integer id, String name, String country, String logoUrl) throws Exception {
        try (Connection conn = getConnection()) {
            ensureUnique(conn, "SELECT 1 FROM CarBrands WHERE BrandName = ? AND BrandId <> ?", name, id,
                    "Hãng xe \"" + name + "\" đã tồn tại.");
            String sql = id == null
                    ? "INSERT INTO CarBrands (BrandName, Country, LogoUrl) VALUES (?, ?, ?)"
                    : "UPDATE CarBrands SET BrandName = ?, Country = ?, LogoUrl = ? WHERE BrandId = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name);
                ps.setString(2, country);
                ps.setString(3, logoUrl);
                if (id != null) ps.setInt(4, id);
                requireAffected(ps.executeUpdate());
            }
        }
    }

    public void deleteBrand(int id) throws Exception {
        delete("SELECT COUNT(*) FROM VehicleModels WHERE BrandId = ?", "DELETE FROM CarBrands WHERE BrandId = ?", id, "hãng xe");
    }

    // ------------------------------------------------------------------ Phân khúc

    public void saveType(Integer id, String name, String description) throws Exception {
        try (Connection conn = getConnection()) {
            ensureUnique(conn, "SELECT 1 FROM CarTypes WHERE TypeName = ? AND TypeId <> ?", name, id,
                    "Phân khúc \"" + name + "\" đã tồn tại.");
            String sql = id == null
                    ? "INSERT INTO CarTypes (TypeName, Description) VALUES (?, ?)"
                    : "UPDATE CarTypes SET TypeName = ?, Description = ? WHERE TypeId = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name);
                ps.setString(2, description);
                if (id != null) ps.setInt(3, id);
                requireAffected(ps.executeUpdate());
            }
        }
    }

    public void deleteType(int id) throws Exception {
        delete("SELECT COUNT(*) FROM VehicleModels WHERE TypeId = ?", "DELETE FROM CarTypes WHERE TypeId = ?", id, "phân khúc");
    }

    // ------------------------------------------------------------------ Số chỗ ngồi

    public void saveCapacity(Integer id, int seatCount) throws Exception {
        try (Connection conn = getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT 1 FROM SeatingCapacities WHERE SeatCount = ? AND CapacityId <> ?")) {
                ps.setInt(1, seatCount);
                ps.setInt(2, id == null ? -1 : id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) throw new IllegalArgumentException("Số chỗ " + seatCount + " đã tồn tại.");
                }
            }
            String sql = id == null
                    ? "INSERT INTO SeatingCapacities (SeatCount) VALUES (?)"
                    : "UPDATE SeatingCapacities SET SeatCount = ? WHERE CapacityId = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, seatCount);
                if (id != null) ps.setInt(2, id);
                requireAffected(ps.executeUpdate());
            }
        }
    }

    public void deleteCapacity(int id) throws Exception {
        delete("SELECT COUNT(*) FROM VehicleModels WHERE CapacityId = ?", "DELETE FROM SeatingCapacities WHERE CapacityId = ?", id, "số chỗ ngồi");
    }

    // ------------------------------------------------------------------ Helpers

    /** Kiểm tra tham chiếu (BR-72) rồi mới xóa, trong cùng một kết nối. */
    private void delete(String usageSql, String deleteSql, int id, String label) throws Exception {
        try (Connection conn = getConnection()) {
            int usage;
            try (PreparedStatement ps = conn.prepareStatement(usageSql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    usage = rs.next() ? rs.getInt(1) : 0;
                }
            }
            MasterDataRules.ensureDeletable(label, usage);
            try (PreparedStatement ps = conn.prepareStatement(deleteSql)) {
                ps.setInt(1, id);
                requireAffected(ps.executeUpdate());
            }
        }
    }

    private static void ensureUnique(Connection conn, String sql, String name, Integer id, String message) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setInt(2, id == null ? -1 : id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) throw new IllegalArgumentException(message);
            }
        }
    }

    private static void requireAffected(int rows) {
        if (rows == 0) throw new IllegalArgumentException("Không tìm thấy bản ghi cần cập nhật.");
    }

    private List<Map<String, Object>> query(String sql) throws Exception {
        List<Map<String, Object>> rows = new ArrayList<>();
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            int cols = rs.getMetaData().getColumnCount();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                for (int i = 1; i <= cols; i++) {
                    row.put(rs.getMetaData().getColumnLabel(i), rs.getObject(i));
                }
                rows.add(row);
            }
        }
        return rows;
    }
}
