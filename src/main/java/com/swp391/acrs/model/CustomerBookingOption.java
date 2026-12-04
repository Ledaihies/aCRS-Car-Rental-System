package com.swp391.acrs.model;

public class CustomerBookingOption {
    private int bookingId;
    private String bookingCode;
    private String bookingStatus;
    private String vehicleName;
    private String licensePlate;

    public CustomerBookingOption() {}

    public CustomerBookingOption(int bookingId, String bookingCode, String bookingStatus, String vehicleName, String licensePlate) {
        this.bookingId = bookingId;
        this.bookingCode = bookingCode;
        this.bookingStatus = bookingStatus;
        this.vehicleName = vehicleName;
        this.licensePlate = licensePlate;
    }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

    public String getVehicleName() { return vehicleName; }
    public void setVehicleName(String vehicleName) { this.vehicleName = vehicleName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getDisplayText() {
        String statusText = "InProgress".equalsIgnoreCase(bookingStatus) ? "Đang thuê" : ("Confirmed".equalsIgnoreCase(bookingStatus) ? "Đã xác nhận" : bookingStatus);
        String name = (vehicleName != null && !vehicleName.trim().isEmpty()) ? vehicleName : "Xe thuê";
        String plate = (licensePlate != null && !licensePlate.trim().isEmpty()) ? licensePlate : "Chưa gắn biển";
        return statusText + ": " + name + " (" + plate + " - " + bookingCode + ")";
    }
}
