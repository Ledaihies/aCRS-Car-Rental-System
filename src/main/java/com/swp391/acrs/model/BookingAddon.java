package com.swp391.acrs.model;

import java.math.BigDecimal;

public class BookingAddon {
    private int bookingAddonId;
    private int bookingId;
    private int addonId;
    private int quantity;
    private BigDecimal unitPrice;
    private BigDecimal subtotal;

    public int getBookingAddonId() {
        return bookingAddonId;
    }

    public void setBookingAddonId(int bookingAddonId) {
        this.bookingAddonId = bookingAddonId;
    }

    public int getBookingId() {
        return bookingId;
    }

    public void setBookingId(int bookingId) {
        this.bookingId = bookingId;
    }

    public int getAddonId() {
        return addonId;
    }

    public void setAddonId(int addonId) {
        this.addonId = addonId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getUnitPrice() {
        return unitPrice;
    }

    public void setUnitPrice(BigDecimal unitPrice) {
        this.unitPrice = unitPrice;
    }

    public BigDecimal getSubtotal() {
        return subtotal;
    }

    public void setSubtotal(BigDecimal subtotal) {
        this.subtotal = subtotal;
    }
}
