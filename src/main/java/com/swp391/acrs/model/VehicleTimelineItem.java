package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class VehicleTimelineItem {
    private int vehicleId;
    private String modelName;
    private String brandName;
    private String licensePlate;
    private String color;
    private int currentOdo;
    private int currentFuelPercent;
    private String vehicleStatus;
    private String primaryImageUrl;
    private List<TimelineBooking> bookings = new ArrayList<>();

    public static class TimelineBooking {
        private int bookingId;
        private String bookingCode;
        private String customerName;
        private String customerPhone;
        private Timestamp pickupDateTime;
        private Timestamp returnDateTime;
        private Timestamp actualReturnDateTime;
        private Timestamp effectiveReturnDateTime;
        private String bookingStatus;
        private BigDecimal totalAmount;
        private BigDecimal depositAmount;
        private boolean extended;
        private int extraHours;
        private BigDecimal extraAmount;
        private Timestamp extendedReturnDateTime;
        private String customerNote;
        private String managerNote;

        public boolean isOverdue() {
            if (!"InProgress".equalsIgnoreCase(bookingStatus) || actualReturnDateTime != null) {
                return false;
            }
            Timestamp scheduledEnd = (extendedReturnDateTime != null) ? extendedReturnDateTime : returnDateTime;
            if (scheduledEnd == null) return false;
            return LocalDate.now().isAfter(scheduledEnd.toLocalDateTime().toLocalDate());
        }

        public boolean isOverdueOnDate(LocalDate date) {
            if (!"InProgress".equalsIgnoreCase(bookingStatus) || actualReturnDateTime != null) {
                return false;
            }
            Timestamp scheduledEnd = (extendedReturnDateTime != null) ? extendedReturnDateTime : returnDateTime;
            if (scheduledEnd == null) return false;
            return date.isAfter(scheduledEnd.toLocalDateTime().toLocalDate());
        }

        public int getOverdueDays() {
            if (!isOverdue()) return 0;
            Timestamp scheduledEnd = (extendedReturnDateTime != null) ? extendedReturnDateTime : returnDateTime;
            LocalDate scheduledEndDate = scheduledEnd.toLocalDateTime().toLocalDate();
            return (int) java.time.temporal.ChronoUnit.DAYS.between(scheduledEndDate, LocalDate.now());
        }

        public boolean isActiveOnDate(LocalDate date) {
            LocalDate pickup = pickupDateTime.toLocalDateTime().toLocalDate();
            LocalDate today = LocalDate.now();
            Timestamp effectiveEnd = (extendedReturnDateTime != null) ? extendedReturnDateTime : returnDateTime;
            if (actualReturnDateTime != null && "Completed".equalsIgnoreCase(bookingStatus)) {
                effectiveEnd = actualReturnDateTime;
            } else if ("InProgress".equalsIgnoreCase(bookingStatus) && actualReturnDateTime == null) {
                // If unreturned, this booking actively occupies the vehicle up to today!
                if (effectiveEnd.toLocalDateTime().toLocalDate().isBefore(today)) {
                    effectiveEnd = Timestamp.valueOf(today.atTime(23, 59, 59));
                }
            }
            LocalDate returnDate = effectiveEnd.toLocalDateTime().toLocalDate();
            return !date.isBefore(pickup) && !date.isAfter(returnDate);
        }

        public boolean isStartOnDate(LocalDate date) {
            LocalDate pickup = pickupDateTime.toLocalDateTime().toLocalDate();
            return date.isEqual(pickup);
        }

        public boolean isEndOnDate(LocalDate date) {
            Timestamp effectiveEnd = (extendedReturnDateTime != null) ? extendedReturnDateTime : returnDateTime;
            if (actualReturnDateTime != null && "Completed".equalsIgnoreCase(bookingStatus)) {
                effectiveEnd = actualReturnDateTime;
            }
            LocalDate returnDate = effectiveEnd.toLocalDateTime().toLocalDate();
            return date.isEqual(returnDate);
        }

        public String getTimeCategory() {
            if (isOverdue()) {
                return "overdue";
            }
            LocalDate today = LocalDate.now();
            LocalDate pickup = pickupDateTime.toLocalDateTime().toLocalDate();
            Timestamp effectiveEnd = (extendedReturnDateTime != null) ? extendedReturnDateTime : returnDateTime;
            if (actualReturnDateTime != null && "Completed".equalsIgnoreCase(bookingStatus)) {
                effectiveEnd = actualReturnDateTime;
            }
            LocalDate returnDate = effectiveEnd.toLocalDateTime().toLocalDate();

            if ("Completed".equalsIgnoreCase(bookingStatus) || returnDate.isBefore(today)) {
                return "past";
            } else if (!today.isBefore(pickup) && !today.isAfter(returnDate)) {
                return "current";
            } else {
                return "future";
            }
        }

        public int getBookingId() { return bookingId; }
        public void setBookingId(int bookingId) { this.bookingId = bookingId; }

        public String getBookingCode() { return bookingCode; }
        public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

        public String getCustomerName() { return customerName; }
        public void setCustomerName(String customerName) { this.customerName = customerName; }

        public String getCustomerPhone() { return customerPhone; }
        public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

        public Timestamp getPickupDateTime() { return pickupDateTime; }
        public void setPickupDateTime(Timestamp pickupDateTime) { this.pickupDateTime = pickupDateTime; }

        public Timestamp getReturnDateTime() { return returnDateTime; }
        public void setReturnDateTime(Timestamp returnDateTime) { this.returnDateTime = returnDateTime; }

        public Timestamp getActualReturnDateTime() { return actualReturnDateTime; }
        public void setActualReturnDateTime(Timestamp actualReturnDateTime) { this.actualReturnDateTime = actualReturnDateTime; }

        public Timestamp getEffectiveReturnDateTime() { return effectiveReturnDateTime; }
        public void setEffectiveReturnDateTime(Timestamp effectiveReturnDateTime) { this.effectiveReturnDateTime = effectiveReturnDateTime; }

        public String getBookingStatus() { return bookingStatus; }
        public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }

        public BigDecimal getTotalAmount() { return totalAmount; }
        public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }

        public BigDecimal getDepositAmount() { return depositAmount; }
        public void setDepositAmount(BigDecimal depositAmount) { this.depositAmount = depositAmount; }

        public boolean isExtended() { return extended; }
        public void setExtended(boolean extended) { this.extended = extended; }

        public int getExtraHours() { return extraHours; }
        public void setExtraHours(int extraHours) { this.extraHours = extraHours; }

        public BigDecimal getExtraAmount() { return extraAmount; }
        public void setExtraAmount(BigDecimal extraAmount) { this.extraAmount = extraAmount; }

        public Timestamp getExtendedReturnDateTime() { return extendedReturnDateTime; }
        public void setExtendedReturnDateTime(Timestamp extendedReturnDateTime) { this.extendedReturnDateTime = extendedReturnDateTime; }

        public String getCustomerNote() { return customerNote; }
        public void setCustomerNote(String customerNote) { this.customerNote = customerNote; }

        public String getManagerNote() { return managerNote; }
        public void setManagerNote(String managerNote) { this.managerNote = managerNote; }
    }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public String getModelName() { return modelName; }
    public void setModelName(String modelName) { this.modelName = modelName; }

    public String getBrandName() { return brandName; }
    public void setBrandName(String brandName) { this.brandName = brandName; }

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

    public String getPrimaryImageUrl() { return primaryImageUrl; }
    public void setPrimaryImageUrl(String primaryImageUrl) { this.primaryImageUrl = primaryImageUrl; }

    public List<TimelineBooking> getBookings() { return bookings; }
    public void setBookings(List<TimelineBooking> bookings) { this.bookings = bookings; }
    public void addBooking(TimelineBooking booking) { this.bookings.add(booking); }

    public TimelineBooking getBookingOnDate(LocalDate date) {
        for (TimelineBooking b : bookings) {
            if (b.isActiveOnDate(date)) {
                return b;
            }
        }
        return null;
    }

    public List<TimelineBooking> getBookingsOnDate(LocalDate date) {
        List<TimelineBooking> list = new ArrayList<>();
        for (TimelineBooking b : bookings) {
            if (b.isActiveOnDate(date)) {
                list.add(b);
            }
        }
        return list;
    }

    public boolean hasActiveOrOverdueRental() {
        if ("Rented".equalsIgnoreCase(vehicleStatus)) return true;
        for (TimelineBooking b : bookings) {
            if ("InProgress".equalsIgnoreCase(b.getBookingStatus()) && b.getActualReturnDateTime() == null) {
                return true;
            }
        }
        return false;
    }

    public boolean isCurrentlyOverdue() {
        for (TimelineBooking b : bookings) {
            if (b.isOverdue()) return true;
        }
        return false;
    }
}
