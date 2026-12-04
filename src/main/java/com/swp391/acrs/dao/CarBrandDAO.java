package com.swp391.acrs.dao;

import com.swp391.acrs.model.CarBrand;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class CarBrandDAO {
    
    public List<CarBrand> getAllBrands() {
        List<CarBrand> list = new ArrayList<>();
        String sql = "SELECT BrandId, BrandName, Country, LogoUrl FROM dbo.CarBrands ORDER BY BrandName ASC";
        try (Connection conn = new DBContext().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                CarBrand b = new CarBrand();
                b.setBrandId(rs.getInt("BrandId"));
                b.setBrandName(rs.getString("BrandName"));
                b.setCountry(rs.getString("Country"));
                b.setLogoUrl(rs.getString("LogoUrl"));
                list.add(b);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
