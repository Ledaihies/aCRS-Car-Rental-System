package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * Model chứa kết quả tìm kiếm hợp đồng đang hoạt động cho màn hình Nghiệm thu trả xe
 */
public class BookingSearchResult {
    private int bookingId;
    private String bookingCode;
    private String bookingStatus;
    private Date pickupDateTime;
    private Date returnDateTime;
    private Date actualPickupDateTime;
    private BigDecimal depositAmount;
    private BigDecimal rentalAmount;
    private int vehicleId;
    private String licensePlate;
    private String modelName;
    private String color;
    private int customerId;
    private String customerName;
    private String phoneNumber;
    private boolean overdue;
    private String overdueText;

    public BookingSearchResult() {}

    public int getBookingId() {
        return bookingId;
    }

    public void setBookingId(int bookingId) {
        this.bookingId = bookingId;
    }

    public String getBookingCode() {
        return bookingCode;
    }

    public void setBookingCode(String bookingCode) {
        this.bookingCode = bookingCode;
    }

    public String getBookingStatus() {
        return bookingStatus;
    }

    public void setBookingStatus(String bookingStatus) {
        this.bookingStatus = bookingStatus;
    }

    public Date getPickupDateTime() {
        return pickupDateTime;
    }

    public void setPickupDateTime(Date pickupDateTime) {
        this.pickupDateTime = pickupDateTime;
    }

    public Date getReturnDateTime() {
        return returnDateTime;
    }

    public void setReturnDateTime(Date returnDateTime) {
        this.returnDateTime = returnDateTime;
    }

    public Date getActualPickupDateTime() {
        return actualPickupDateTime;
    }

    public void setActualPickupDateTime(Date actualPickupDateTime) {
        this.actualPickupDateTime = actualPickupDateTime;
    }

    public BigDecimal getDepositAmount() {
        return depositAmount;
    }

    public void setDepositAmount(BigDecimal depositAmount) {
        this.depositAmount = depositAmount;
    }

    public BigDecimal getRentalAmount() {
        return rentalAmount;
    }

    public void setRentalAmount(BigDecimal rentalAmount) {
        this.rentalAmount = rentalAmount;
    }

    public int getVehicleId() {
        return vehicleId;
    }

    public void setVehicleId(int vehicleId) {
        this.vehicleId = vehicleId;
    }

    public String getLicensePlate() {
        return licensePlate;
    }

    public void setLicensePlate(String licensePlate) {
        this.licensePlate = licensePlate;
    }

    public String getModelName() {
        return modelName;
    }

    public void setModelName(String modelName) {
        this.modelName = modelName;
    }

    public String getColor() {
        return color;
    }

    public void setColor(String color) {
        this.color = color;
    }

    public int getCustomerId() {
        return customerId;
    }

    public void setCustomerId(int customerId) {
        this.customerId = customerId;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public void setPhoneNumber(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getCustomerPhone() {
        return phoneNumber;
    }

    public void setCustomerPhone(String customerPhone) {
        this.phoneNumber = customerPhone;
    }

    public String getCarName() {
        if (modelName != null && licensePlate != null) {
            return modelName + " (" + licensePlate + ")";
        }
        return modelName != null ? modelName : licensePlate;
    }

    public boolean isOverdue() {
        return overdue;
    }

    public void setOverdue(boolean overdue) {
        this.overdue = overdue;
    }

    public String getOverdueText() {
        return overdueText;
    }

    public void setOverdueText(String overdueText) {
        this.overdueText = overdueText;
    }
}
