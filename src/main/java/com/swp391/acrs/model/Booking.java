package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class Booking {
    private int bookingId;
    private String bookingCode;
    private int customerId;
    private int vehicleId;
    private int policyId;
    private Date pickupDateTime;
    private Date returnDateTime;
    private Date actualPickupDateTime;
    private Date actualReturnDateTime;
    private String pickupLocation;
    private String returnLocation;
    private BigDecimal deliveryFee;
    private BigDecimal rentalAmount;
    private BigDecimal addonAmount;
    private BigDecimal depositAmount;
    private BigDecimal totalAmount;
    private String bookingStatus;
    private Date paymentHoldExpiresAt;
    private Date createdAt;

    public Booking() {
    }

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

    public int getCustomerId() {
        return customerId;
    }

    public void setCustomerId(int customerId) {
        this.customerId = customerId;
    }

    public int getVehicleId() {
        return vehicleId;
    }

    public void setVehicleId(int vehicleId) {
        this.vehicleId = vehicleId;
    }

    public int getPolicyId() {
        return policyId;
    }

    public void setPolicyId(int policyId) {
        this.policyId = policyId;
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

    public Date getActualReturnDateTime() {
        return actualReturnDateTime;
    }

    public void setActualReturnDateTime(Date actualReturnDateTime) {
        this.actualReturnDateTime = actualReturnDateTime;
    }

    public String getPickupLocation() {
        return pickupLocation;
    }

    public void setPickupLocation(String pickupLocation) {
        this.pickupLocation = pickupLocation;
    }

    public String getReturnLocation() {
        return returnLocation;
    }

    public void setReturnLocation(String returnLocation) {
        this.returnLocation = returnLocation;
    }

    public BigDecimal getDeliveryFee() {
        return deliveryFee;
    }

    public void setDeliveryFee(BigDecimal deliveryFee) {
        this.deliveryFee = deliveryFee;
    }

    public BigDecimal getRentalAmount() {
        return rentalAmount;
    }

    public void setRentalAmount(BigDecimal rentalAmount) {
        this.rentalAmount = rentalAmount;
    }

    public BigDecimal getAddonAmount() {
        return addonAmount;
    }

    public void setAddonAmount(BigDecimal addonAmount) {
        this.addonAmount = addonAmount;
    }

    public BigDecimal getDepositAmount() {
        return depositAmount;
    }

    public void setDepositAmount(BigDecimal depositAmount) {
        this.depositAmount = depositAmount;
    }

    public BigDecimal getTotalAmount() {
        return totalAmount;
    }

    public void setTotalAmount(BigDecimal totalAmount) {
        this.totalAmount = totalAmount;
    }

    public String getBookingStatus() {
        return bookingStatus;
    }

    public void setBookingStatus(String bookingStatus) {
        this.bookingStatus = bookingStatus;
    }

    public Date getPaymentHoldExpiresAt() {
        return paymentHoldExpiresAt;
    }

    public void setPaymentHoldExpiresAt(Date paymentHoldExpiresAt) {
        this.paymentHoldExpiresAt = paymentHoldExpiresAt;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }
}
