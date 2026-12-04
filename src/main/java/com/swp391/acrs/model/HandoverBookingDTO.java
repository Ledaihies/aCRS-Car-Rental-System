package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * DTO chứa thông tin tổng hợp cho màn hình Pre-Handover Inspection
 * Bao gồm: Booking + Customer + Vehicle + VehicleModel
 */
public class HandoverBookingDTO {
    // Booking info
    private int bookingId;
    private String bookingCode;
    private Date pickupDateTime;
    private Date returnDateTime;
    private BigDecimal depositAmount;
    private String bookingStatus;

    // Customer info
    private int customerId;
    private String customerName;
    private String customerPhone;
    private String customerEmail;
    private String citizenId;

    // Vehicle info
    private int vehicleId;
    private String licensePlate;
    private String color;
    private int currentOdo;
    private int currentFuelPercent;
    private String vehicleStatus;

    // Vehicle Model info
    private int modelId;
    private String modelName;
    private int modelYear;
    private String brandName;
    private String typeName;

    public HandoverBookingDTO() {}

    // Booking getters/setters
    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public Date getPickupDateTime() { return pickupDateTime; }
    public void setPickupDateTime(Date pickupDateTime) { this.pickupDateTime = pickupDateTime; }

    public Date getReturnDateTime() { return returnDateTime; }
    public void setReturnDateTime(Date returnDateTime) { this.returnDateTime = returnDateTime; }

    public BigDecimal getDepositAmount() { return depositAmount; }
    public void setDepositAmount(BigDecimal depositAmount) { this.depositAmount = depositAmount; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

    // Customer getters/setters
    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }

    public String getCitizenId() { return citizenId; }
    public void setCitizenId(String citizenId) { this.citizenId = citizenId; }

    // Vehicle getters/setters
    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    public int getCurrentOdo() { return currentOdo; }
    public void setCurrentOdo(int currentOdo) { this.currentOdo = currentOdo; }

    public int getCurrentFuelPercent() { return currentFuelPercent; }
    public void setCurrentFuelPercent(int currentFuelPercent) { this.currentFuelPercent = currentFuelPercent; }

    public String getVehicleStatus() { return vehicleStatus; }
    public void setVehicleStatus(String vehicleStatus) { this.vehicleStatus = vehicleStatus; }

    // Vehicle Model getters/setters
    public int getModelId() { return modelId; }
    public void setModelId(int modelId) { this.modelId = modelId; }

    public String getModelName() { return modelName; }
    public void setModelName(String modelName) { this.modelName = modelName; }

    public int getModelYear() { return modelYear; }
    public void setModelYear(int modelYear) { this.modelYear = modelYear; }

    public String getBrandName() { return brandName; }
    public void setBrandName(String brandName) { this.brandName = brandName; }

    public String getTypeName() { return typeName; }
    public void setTypeName(String typeName) { this.typeName = typeName; }

    /**
     * Trả về tên xe đầy đủ: [Hãng] [Model] [Năm]
     */
    public String getFullVehicleName() {
        return brandName + " " + modelName + " " + modelYear;
    }
}
