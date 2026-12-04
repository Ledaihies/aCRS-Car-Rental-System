package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;

public class RentalExtensionBookingOption {
    private int bookingId;
    private int vehicleId;
    private String bookingCode;
    private String bookingStatus;
    private String carName;
    private String licensePlate;
    private Date pickupDateTime;
    private Date returnDateTime;
    private BigDecimal rentalAmount;
    private BigDecimal dailyRate;
    private BigDecimal pricePerHour;
    private BigDecimal pricePerDay;
    private boolean hasPendingExtension;
    private Date nextBookingPickup;
    private Date inspectionDate;

    public RentalExtensionBookingOption() {}

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public Date getPickupDateTime() { return pickupDateTime; }
    public void setPickupDateTime(Date pickupDateTime) { this.pickupDateTime = pickupDateTime; }

    public Date getReturnDateTime() { return returnDateTime; }
    public void setReturnDateTime(Date returnDateTime) { this.returnDateTime = returnDateTime; }

    public BigDecimal getRentalAmount() { return rentalAmount; }
    public void setRentalAmount(BigDecimal rentalAmount) {
        this.rentalAmount = rentalAmount;
        calculateDailyRate();
    }

    public BigDecimal getDailyRate() { return dailyRate; }
    public void setDailyRate(BigDecimal dailyRate) { this.dailyRate = dailyRate; }

    public BigDecimal getPricePerHour() { return pricePerHour; }
    public void setPricePerHour(BigDecimal pricePerHour) { this.pricePerHour = pricePerHour; }

    public BigDecimal getPricePerDay() { return pricePerDay; }
    public void setPricePerDay(BigDecimal pricePerDay) { this.pricePerDay = pricePerDay; }

    public boolean isHasPendingExtension() { return hasPendingExtension; }
    public void setHasPendingExtension(boolean hasPendingExtension) { this.hasPendingExtension = hasPendingExtension; }

    public Date getInspectionDate() { return inspectionDate; }
    public void setInspectionDate(Date inspectionDate) { this.inspectionDate = inspectionDate; }

    public Date getNextBookingPickup() { return nextBookingPickup; }
    public void setNextBookingPickup(Date nextBookingPickup) { this.nextBookingPickup = nextBookingPickup; }

    public void calculateDailyRate() {
        if (pickupDateTime != null && returnDateTime != null && rentalAmount != null && rentalAmount.compareTo(BigDecimal.ZERO) > 0) {
            long diffMillis = returnDateTime.getTime() - pickupDateTime.getTime();
            long hours = diffMillis / (1000 * 60 * 60);
            double days = Math.max(1.0, Math.ceil(hours / 24.0));
            this.dailyRate = rentalAmount.divide(BigDecimal.valueOf(days), 0, RoundingMode.HALF_UP);
        } else if (rentalAmount != null) {
            this.dailyRate = rentalAmount;
        } else {
            this.dailyRate = new BigDecimal("800000"); // Mặc định nếu không xác định
        }
        if (this.pricePerDay == null) {
            this.pricePerDay = this.dailyRate;
        }
        if (this.pricePerHour == null && this.pricePerDay != null) {
            this.pricePerHour = this.pricePerDay.divide(BigDecimal.valueOf(10), 0, RoundingMode.HALF_UP);
        }
    }
}
