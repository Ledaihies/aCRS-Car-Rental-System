package com.swp391.acrs.dao;

import com.swp391.acrs.model.CarType;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class CarTypeDAO {
    
    public List<CarType> getAllTypes() {
        List<CarType> list = new ArrayList<>();
        String sql = "SELECT TypeId, TypeName, Description FROM dbo.CarTypes ORDER BY TypeName ASC";
        try (Connection conn = new DBContext().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                CarType t = new CarType();
                t.setTypeId(rs.getInt("TypeId"));
                t.setTypeName(rs.getString("TypeName"));
                t.setDescription(rs.getString("Description"));
                list.add(t);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
