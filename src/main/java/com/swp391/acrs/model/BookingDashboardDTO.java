package com.swp391.acrs.model;

import java.util.Date;

public class BookingDashboardDTO {
    private int bookingId;
    private String bookingCode;
    private String customerName;
    private String customerPhone;
    private String carName;
    private Date pickupDateTime;
    private Date returnDateTime;
    private String bookingStatus;
    
    // Extra fields to match UI text and styles
    private String statusText;
    private String statusColorClass;
    private String actionText;
    
    public BookingDashboardDTO() {}

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public Date getPickupDateTime() { return pickupDateTime; }
    public void setPickupDateTime(Date pickupDateTime) { this.pickupDateTime = pickupDateTime; }

    public Date getReturnDateTime() { return returnDateTime; }
    public void setReturnDateTime(Date returnDateTime) { this.returnDateTime = returnDateTime; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

    public String getStatusText() { return statusText; }
    public void setStatusText(String statusText) { this.statusText = statusText; }

    public String getStatusColorClass() { return statusColorClass; }
    public void setStatusColorClass(String statusColorClass) { this.statusColorClass = statusColorClass; }

    public String getActionText() { return actionText; }
    public void setActionText(String actionText) { this.actionText = actionText; }
}
