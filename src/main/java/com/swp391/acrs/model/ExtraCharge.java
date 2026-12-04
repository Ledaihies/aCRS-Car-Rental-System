package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class ExtraCharge {
    private int chargeId;
    private int bookingId;
    private int recordedByStaffId;
    private String chargeType;
    private BigDecimal amount;
    private String description;
    private Date createdAt;

    public ExtraCharge() {}

    public int getChargeId() { return chargeId; }
    public void setChargeId(int chargeId) { this.chargeId = chargeId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public int getRecordedByStaffId() { return recordedByStaffId; }
    public void setRecordedByStaffId(int recordedByStaffId) { this.recordedByStaffId = recordedByStaffId; }

    public String getChargeType() { return chargeType; }
    public void setChargeType(String chargeType) { this.chargeType = chargeType; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }
}
