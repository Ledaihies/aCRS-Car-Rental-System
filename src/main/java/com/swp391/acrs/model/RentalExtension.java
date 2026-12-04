package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class RentalExtension {
    private int extensionId;
    private int bookingId;
    private Date requestedReturnDateTime;
    private int extraHours;
    private BigDecimal extraAmount;
    private String status; // Pending, Approved, Rejected
    private Date requestedAt;
    private Integer reviewedByStaffId;
    private Date reviewedAt;
    private String customerNote;
    private String managerNote;

    // Display helpers for UI
    private String bookingCode;
    private String carName;
    private String licensePlate;
    private String customerName;
    private String customerPhone;
    private Date currentReturnDateTime;

    public RentalExtension() {}

    public int getExtensionId() { return extensionId; }
    public void setExtensionId(int extensionId) { this.extensionId = extensionId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public Date getRequestedReturnDateTime() { return requestedReturnDateTime; }
    public void setRequestedReturnDateTime(Date requestedReturnDateTime) { this.requestedReturnDateTime = requestedReturnDateTime; }

    public int getExtraHours() { return extraHours; }
    public void setExtraHours(int extraHours) { this.extraHours = extraHours; }

    public BigDecimal getExtraAmount() { return extraAmount; }
    public void setExtraAmount(BigDecimal extraAmount) { this.extraAmount = extraAmount; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Date getRequestedAt() { return requestedAt; }
    public void setRequestedAt(Date requestedAt) { this.requestedAt = requestedAt; }

    public Integer getReviewedByStaffId() { return reviewedByStaffId; }
    public void setReviewedByStaffId(Integer reviewedByStaffId) { this.reviewedByStaffId = reviewedByStaffId; }

    public Date getReviewedAt() { return reviewedAt; }
    public void setReviewedAt(Date reviewedAt) { this.reviewedAt = reviewedAt; }

    public String getCustomerNote() { return customerNote; }
    public void setCustomerNote(String customerNote) { this.customerNote = customerNote; }

    public String getManagerNote() { return managerNote; }
    public void setManagerNote(String managerNote) { this.managerNote = managerNote; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public Date getCurrentReturnDateTime() { return currentReturnDateTime; }
    public void setCurrentReturnDateTime(Date currentReturnDateTime) { this.currentReturnDateTime = currentReturnDateTime; }

    private Date pickupDateTime;
    private String bookingStatus;
    private String customerEmail;
    private String citizenId;
    private String carColor;
    private String vehicleStatus;

    public Date getPickupDateTime() { return pickupDateTime; }
    public void setPickupDateTime(Date pickupDateTime) { this.pickupDateTime = pickupDateTime; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }

    public String getCitizenId() { return citizenId; }
    public void setCitizenId(String citizenId) { this.citizenId = citizenId; }

    public String getCarColor() { return carColor; }
    public void setCarColor(String carColor) { this.carColor = carColor; }

    public String getVehicleStatus() { return vehicleStatus; }
    public void setVehicleStatus(String vehicleStatus) { this.vehicleStatus = vehicleStatus; }

    public Date getInitialReturnDateTime() {
        if (requestedReturnDateTime != null && extraHours > 0) {
            return new Date(requestedReturnDateTime.getTime() - ((long) extraHours * 3600 * 1000));
        }
        return currentReturnDateTime;
    }

    public Date getExtensionStartTime() {
        return getInitialReturnDateTime();
    }

    public boolean isCancellable() {
        if (!"Approved".equalsIgnoreCase(status) && !"Pending".equalsIgnoreCase(status)) {
            return false;
        }
        Date startTime = getInitialReturnDateTime();
        if (startTime == null) {
            return false;
        }
        return new Date().before(startTime);
    }

    public String getDurationDisplay() {
        if (extraHours >= 24 && extraHours % 24 == 0) {
            return (extraHours / 24) + " ngày";
        }
        return extraHours + " tiếng";
    }
}
