package com.swp391.acrs.dao;

import com.swp391.acrs.model.InspectionImage;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class InspectionImageDAO extends DBContext {

    public boolean saveImage(int inspectionId, String photoAngle, String imageUrl, String description) {
        String sql = "insert into InspectionImages (InspectionId, PhotoAngle, ImageUrl, Description) values (?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, inspectionId);
            ps.setString(2, photoAngle);
            ps.setString(3, imageUrl);
            ps.setString(4, description);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<InspectionImage> getImagesByInspectionId(int inspectionId) {
        List<InspectionImage> list = new ArrayList<>();
        String sql = "select * from InspectionImages where InspectionId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, inspectionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    InspectionImage img = new InspectionImage();
                    img.setImageId(rs.getInt("ImageId"));
                    img.setInspectionId(rs.getInt("InspectionId"));
                    img.setPhotoAngle(rs.getString("PhotoAngle"));
                    img.setImageUrl(rs.getString("ImageUrl"));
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
