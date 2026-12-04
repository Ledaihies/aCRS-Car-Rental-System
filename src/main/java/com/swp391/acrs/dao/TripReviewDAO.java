package com.swp391.acrs.dao;

import com.swp391.acrs.model.TripReview;
import com.swp391.acrs.util.DBContext;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class TripReviewDAO extends DBContext {
    public TripReview getByBookingId(int bookingId) {
        String sql = "select * from TripReviews where BookingId = ?";
        try (Connection connection = getConnection(); PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, bookingId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    TripReview review = new TripReview();
                    review.setReviewId(resultSet.getInt("ReviewId"));
                    review.setBookingId(resultSet.getInt("BookingId"));
                    review.setCustomerId(resultSet.getInt("CustomerId"));
                    try {
                        review.setVehicleId(resultSet.getInt("VehicleId"));
                    } catch (Exception ignored) {
                    }
                    review.setRating(resultSet.getInt("Rating"));
                    review.setComment(resultSet.getString("Comment"));
                    review.setReviewDate(resultSet.getTimestamp("ReviewDate"));
                    return review;
                }
            }
        } catch (Exception exception) {
            exception.printStackTrace();
        }
        return null;
    }
}