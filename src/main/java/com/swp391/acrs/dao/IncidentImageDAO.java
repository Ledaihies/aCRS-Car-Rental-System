package com.swp391.acrs.dao;

import com.swp391.acrs.model.IncidentImage;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class IncidentImageDAO extends DBContext {
  //lưu thông tin ảnh vào csdl
    public boolean saveImage(int caseId, String photoUrl, String description) {
        String sql = "insert into IncidentImages (CaseId, PhotoUrl, Description) values (?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, caseId);
            ps.setString(2, photoUrl);
            ps.setString(3, description);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }


    //lấy ảnh theo sự cố
    public List<IncidentImage> getImagesByCaseId(int caseId) {
        List<IncidentImage> list = new ArrayList<>();
        String sql = "select * from IncidentImages where CaseId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, caseId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    IncidentImage img = new IncidentImage();
                    img.setImageId(rs.getInt("ImageId"));
                    img.setCaseId(rs.getInt("CaseId"));
                    img.setPhotoUrl(rs.getString("PhotoUrl"));
                    img.setDescription(rs.getString("Description"));
                    list.add(img);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
