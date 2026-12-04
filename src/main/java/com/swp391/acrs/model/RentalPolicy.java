package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class RentalPolicy {
    private int policyId;
    private Integer createdByManagerId;
    private String policyName;
    private int minRentalHours;
    private int bufferHours;
    private BigDecimal depositAmount;
    private BigDecimal lateFeePerHour;
    private String cancellationRules;
    private String status; // Active, Inactive
    private Date createdAt;

    public RentalPolicy() {}

    public int getPolicyId() { return policyId; }
    public void setPolicyId(int policyId) { this.policyId = policyId; }

    public Integer getCreatedByManagerId() { return createdByManagerId; }
    public void setCreatedByManagerId(Integer createdByManagerId) { this.createdByManagerId = createdByManagerId; }

    public String getPolicyName() { return policyName; }
    public void setPolicyName(String policyName) { this.policyName = policyName; }

    public int getMinRentalHours() { return minRentalHours; }
    public void setMinRentalHours(int minRentalHours) { this.minRentalHours = minRentalHours; }

    public int getBufferHours() { return bufferHours; }
    public void setBufferHours(int bufferHours) { this.bufferHours = bufferHours; }

    public BigDecimal getDepositAmount() { return depositAmount; }
    public void setDepositAmount(BigDecimal depositAmount) { this.depositAmount = depositAmount; }

    public BigDecimal getLateFeePerHour() { return lateFeePerHour; }
    public void setLateFeePerHour(BigDecimal lateFeePerHour) { this.lateFeePerHour = lateFeePerHour; }

    public String getCancellationRules() { return cancellationRules; }
    public void setCancellationRules(String cancellationRules) { this.cancellationRules = cancellationRules; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }
}
