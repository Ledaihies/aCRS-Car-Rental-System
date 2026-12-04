package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class BookingSettlementView {
    private Booking booking;
    private String vehicleName;
    private String vehicleModel;
    private String licensePlate;
    private String vehicleStatus;
    private String customerName;
    private String customerFullName;
    private String customerPhone;
    private boolean hasReturn;
    private int pendingDamageCount;
    private boolean isSettled;
    private String settlementStatus;
    private String rawSettlementStatus;
    private Date holdUntilDate;
    private boolean trafficFineChecked;
    private BigDecimal initialDeposit;
    private BigDecimal deductedDamage;
    private BigDecimal deductedCharges;
    private BigDecimal deductedTrafficFine;
    private BigDecimal refundAmount;
    private int daysRemaining;

    public BookingSettlementView() {}

    public Booking getBooking() { return booking; }
    public void setBooking(Booking booking) { this.booking = booking; }

    public String getVehicleName() { return vehicleName; }
    public void setVehicleName(String vehicleName) { this.vehicleName = vehicleName; }

    public String getVehicleModel() { return vehicleModel; }
    public void setVehicleModel(String vehicleModel) { this.vehicleModel = vehicleModel; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }
    public String getVehicleStatus() { return vehicleStatus; }
    public void setVehicleStatus(String vehicleStatus) { this.vehicleStatus = vehicleStatus; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerFullName() { return customerFullName; }
    public void setCustomerFullName(String customerFullName) { this.customerFullName = customerFullName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public boolean isHasReturn() { return hasReturn; }
    public boolean getHasReturn() { return hasReturn; }
    public void setHasReturn(boolean hasReturn) { this.hasReturn = hasReturn; }

    public int getPendingDamageCount() { return pendingDamageCount; }
    public void setPendingDamageCount(int pendingDamageCount) { this.pendingDamageCount = pendingDamageCount; }

    public boolean isSettled() { return isSettled; }
    public boolean getSettled() { return isSettled; }
    public void setSettled(boolean settled) { isSettled = settled; }

    public String getSettlementStatus() { return settlementStatus; }
    public void setSettlementStatus(String settlementStatus) { this.settlementStatus = settlementStatus; }

    public String getRawSettlementStatus() { return rawSettlementStatus; }
    public void setRawSettlementStatus(String rawSettlementStatus) { this.rawSettlementStatus = rawSettlementStatus; }

    public Date getHoldUntilDate() { return holdUntilDate; }
    public void setHoldUntilDate(Date holdUntilDate) { this.holdUntilDate = holdUntilDate; }

    public boolean isTrafficFineChecked() { return trafficFineChecked; }
    public void setTrafficFineChecked(boolean trafficFineChecked) { this.trafficFineChecked = trafficFineChecked; }

    public BigDecimal getInitialDeposit() { return initialDeposit; }
    public void setInitialDeposit(BigDecimal initialDeposit) { this.initialDeposit = initialDeposit; }

    public BigDecimal getDeductedDamage() { return deductedDamage; }
    public void setDeductedDamage(BigDecimal deductedDamage) { this.deductedDamage = deductedDamage; }

    public BigDecimal getDeductedCharges() { return deductedCharges; }
    public void setDeductedCharges(BigDecimal deductedCharges) { this.deductedCharges = deductedCharges; }

    public BigDecimal getDeductedTrafficFine() { return deductedTrafficFine; }
    public void setDeductedTrafficFine(BigDecimal deductedTrafficFine) { this.deductedTrafficFine = deductedTrafficFine; }

    public BigDecimal getRefundAmount() { return refundAmount; }
    public void setRefundAmount(BigDecimal refundAmount) { this.refundAmount = refundAmount; }

    public int getDaysRemaining() { return daysRemaining; }
    public void setDaysRemaining(int daysRemaining) { this.daysRemaining = daysRemaining; }

    public boolean isHoldingTrafficFine() {
        return booking != null 
            && "Completed".equalsIgnoreCase(booking.getBookingStatus())
            && ("HoldingForTrafficFine".equalsIgnoreCase(rawSettlementStatus) 
                || "HeldForTrafficFine".equalsIgnoreCase(rawSettlementStatus));
    }
    public boolean getHoldingTrafficFine() {
        return isHoldingTrafficFine();
    }

    public boolean isReadyToComplete() {
        return hasReturn && pendingDamageCount == 0 
            && booking != null && !"Completed".equalsIgnoreCase(booking.getBookingStatus());
    }
    public boolean getReadyToComplete() {
        return isReadyToComplete();
    }
}
