package com.swp391.acrs.dao;

import com.swp391.acrs.model.SystemConfig;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * UC64/UC65 - Đọc và cập nhật bảng SystemConfigs.
 */
public class SystemConfigDAO extends DBContext {

    /** Toàn bộ tham số hiện có, khóa = ConfigKey. */
    public Map<String, SystemConfig> findAll() throws Exception {
        Map<String, SystemConfig> result = new LinkedHashMap<>();
        String sql = "SELECT c.ConfigKey, c.ConfigValue, c.Description, c.UpdatedByUserId, c.UpdatedAt "
                + "FROM SystemConfigs c ORDER BY c.ConfigKey";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                SystemConfig c = new SystemConfig();
                c.setConfigKey(rs.getString("ConfigKey"));
                c.setConfigValue(rs.getString("ConfigValue"));
                c.setDescription(rs.getString("Description"));
                int updatedBy = rs.getInt("UpdatedByUserId");
                c.setUpdatedByUserId(rs.wasNull() ? null : updatedBy);
                c.setUpdatedAt(rs.getTimestamp("UpdatedAt"));
                result.put(c.getConfigKey(), c);
            }
        }
        return result;
    }

    /** Giá trị của một tham số, hoặc defaultValue nếu chưa cấu hình / lỗi kết nối. */
    public String getValue(String key, String defaultValue) {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT ConfigValue FROM SystemConfigs WHERE ConfigKey = ?")) {
            ps.setString(1, key);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString(1) : defaultValue;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return defaultValue;
        }
    }

    /** Thêm mới hoặc cập nhật một tham số, ghi nhận người sửa và thời điểm sửa. */
    public void upsert(String key, String value, String description, int updatedByUserId) throws Exception {
        String sql = "MERGE SystemConfigs AS t USING (SELECT ? AS ConfigKey) AS s ON t.ConfigKey = s.ConfigKey "
                + "WHEN MATCHED THEN UPDATE SET ConfigValue = ?, UpdatedByUserId = ?, UpdatedAt = SYSDATETIME() "
                + "WHEN NOT MATCHED THEN INSERT (ConfigKey, ConfigValue, Description, UpdatedByUserId, UpdatedAt) "
                + "VALUES (?, ?, ?, ?, SYSDATETIME());";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, key);
            ps.setString(2, value);
            ps.setInt(3, updatedByUserId);
            ps.setString(4, key);
            ps.setString(5, value);
            ps.setString(6, description);
            ps.setInt(7, updatedByUserId);
            ps.executeUpdate();
        }
    }
}
