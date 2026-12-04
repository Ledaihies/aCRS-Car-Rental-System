package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * DTO hiển thị danh sách đơn đặt xe / chuyến đi của khách hàng
 * UC17 - View Booking History
 */
public class CustomerBookingView {
    private int bookingId;
    private String bookingCode;
    private String bookingStatus;
    private Date pickupDateTime;
    private Date returnDateTime;
    private Date actualPickupDateTime;
    private Date actualReturnDateTime;
    private String pickupLocation;
    private String returnLocation;
    private BigDecimal rentalAmount;
    private BigDecimal depositAmount;
    private BigDecimal totalAmount;
    private Date createdAt;
    private Date paymentHoldExpiresAt;

    private int vehicleId;
    private String modelName;
    private String brandName;
    private String typeName;
    private int seatCount;
    private String licensePlate;
    private String primaryImageUrl;

    private String paymentStatus;

    public CustomerBookingView() {}

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

    public Date getPickupDateTime() { return pickupDateTime; }
    public void setPickupDateTime(Date pickupDateTime) { this.pickupDateTime = pickupDateTime; }

    public Date getReturnDateTime() { return returnDateTime; }
    public void setReturnDateTime(Date returnDateTime) { this.returnDateTime = returnDateTime; }

    public Date getActualPickupDateTime() { return actualPickupDateTime; }
    public void setActualPickupDateTime(Date actualPickupDateTime) { this.actualPickupDateTime = actualPickupDateTime; }

    public Date getActualReturnDateTime() { return actualReturnDateTime; }
    public void setActualReturnDateTime(Date actualReturnDateTime) { this.actualReturnDateTime = actualReturnDateTime; }

    public String getPickupLocation() { return pickupLocation; }
    public void setPickupLocation(String pickupLocation) { this.pickupLocation = pickupLocation; }

    public String getReturnLocation() { return returnLocation; }
    public void setReturnLocation(String returnLocation) { this.returnLocation = returnLocation; }

    public BigDecimal getRentalAmount() { return rentalAmount; }
    public void setRentalAmount(BigDecimal rentalAmount) { this.rentalAmount = rentalAmount; }

    public BigDecimal getDepositAmount() { return depositAmount; }
    public void setDepositAmount(BigDecimal depositAmount) { this.depositAmount = depositAmount; }

    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    public Date getPaymentHoldExpiresAt() { return paymentHoldExpiresAt; }
    public void setPaymentHoldExpiresAt(Date paymentHoldExpiresAt) { this.paymentHoldExpiresAt = paymentHoldExpiresAt; }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public String getModelName() { return modelName; }
    public void setModelName(String modelName) { this.modelName = modelName; }

    public String getBrandName() { return brandName; }
    public void setBrandName(String brandName) { this.brandName = brandName; }

    public String getTypeName() { return typeName; }
    public void setTypeName(String typeName) { this.typeName = typeName; }

    public int getSeatCount() { return seatCount; }
    public void setSeatCount(int seatCount) { this.seatCount = seatCount; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getPrimaryImageUrl() { return primaryImageUrl; }
    public void setPrimaryImageUrl(String primaryImageUrl) { this.primaryImageUrl = primaryImageUrl; }

    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public String getStatusBadgeClass() {
        if ("PendingPayment".equalsIgnoreCase(bookingStatus)) return "status-pending";
        if ("Confirmed".equalsIgnoreCase(bookingStatus)) return "status-confirmed";
        if ("InProgress".equalsIgnoreCase(bookingStatus)) {
            if (actualReturnDateTime != null) {
                return "status-completed";
            }
            return "status-inprogress";
        }
        if ("Completed".equalsIgnoreCase(bookingStatus)) return "status-completed";
        if ("Cancelled".equalsIgnoreCase(bookingStatus)) return "status-cancelled";
        return "status-pending";
    }

    public String getStatusDisplayText() {
        if ("PendingPayment".equalsIgnoreCase(bookingStatus)) return "Chờ thanh toán (15p)";
        if ("Confirmed".equalsIgnoreCase(bookingStatus)) {
            Date now = new Date();
            if (returnDateTime != null && returnDateTime.before(now)) {
                return "Quá hạn nhận xe (Đã hủy)";
            }
            if (pickupDateTime != null && !pickupDateTime.after(now)) {
                return "Đặt trước (Chờ nhận)";
            }
            return "Đặt trước";
        }
        if ("InProgress".equalsIgnoreCase(bookingStatus)) {
            if (actualReturnDateTime != null) {
                return "Đã trả xe";
            }
            return "Đang thuê";
        }
        if ("Completed".equalsIgnoreCase(bookingStatus)) return "Đã hoàn thành";
        if ("Cancelled".equalsIgnoreCase(bookingStatus)) {
            Date now = new Date();
            if (returnDateTime != null && returnDateTime.before(now) && actualPickupDateTime == null) {
                return "Đã hủy (Quá hạn nhận)";
            }
            return "Đã hủy";
        }
        return bookingStatus;
    }

    public boolean isCanCancel() {
        if ("PendingPayment".equalsIgnoreCase(bookingStatus)) return true;
        if ("Confirmed".equalsIgnoreCase(bookingStatus)) {
            return pickupDateTime != null && pickupDateTime.after(new Date());
        }
        return false;
    }
}
