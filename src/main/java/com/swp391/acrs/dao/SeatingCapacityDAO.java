package com.swp391.acrs.dao;

import com.swp391.acrs.model.SeatingCapacity;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class SeatingCapacityDAO {
    
    public List<SeatingCapacity> getAllCapacities() {
        List<SeatingCapacity> list = new ArrayList<>();
        String sql = "SELECT CapacityId, SeatCount FROM dbo.SeatingCapacities ORDER BY SeatCount ASC";
        try (Connection conn = new DBContext().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                SeatingCapacity sc = new SeatingCapacity();
                sc.setCapacityId(rs.getInt("CapacityId"));
                sc.setSeatCount(rs.getInt("SeatCount"));
                list.add(sc);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
