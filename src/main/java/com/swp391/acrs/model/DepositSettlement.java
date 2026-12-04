package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class DepositSettlement {
    private int settlementId;
    private int bookingId;
    private int processedByStaffId;
    private Integer approvedByManagerId;
    private BigDecimal initialDeposit;
    private BigDecimal deductedCharges;
    private BigDecimal deductedDamage;
    private BigDecimal deductedTrafficFine;
    private BigDecimal refundAmount;
    private Date holdUntilDate;
    private boolean trafficFineChecked;
    private String trafficFineDetails;
    private String settlementStatus;
    private Date staffSettledAt;
    private Date managerRefundedAt;

    // Các trường Fintech hoàn cọc tự động qua ngân hàng (100% Cashless)
    private String refundBankName;
    private String refundAccountNumber;
    private String refundAccountHolder;
    private String refundTransactionRef;

    public DepositSettlement() {}

    public int getSettlementId() { return settlementId; }
    public void setSettlementId(int settlementId) { this.settlementId = settlementId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public int getProcessedByStaffId() { return processedByStaffId; }
    public void setProcessedByStaffId(int processedByStaffId) { this.processedByStaffId = processedByStaffId; }

    public Integer getApprovedByManagerId() { return approvedByManagerId; }
    public void setApprovedByManagerId(Integer approvedByManagerId) { this.approvedByManagerId = approvedByManagerId; }

    public BigDecimal getInitialDeposit() { return initialDeposit; }
    public void setInitialDeposit(BigDecimal initialDeposit) { this.initialDeposit = initialDeposit; }

    public BigDecimal getDeductedCharges() { return deductedCharges; }
    public void setDeductedCharges(BigDecimal deductedCharges) { this.deductedCharges = deductedCharges; }

    public BigDecimal getDeductedDamage() { return deductedDamage; }
    public void setDeductedDamage(BigDecimal deductedDamage) { this.deductedDamage = deductedDamage; }

    public BigDecimal getDeductedTrafficFine() { return deductedTrafficFine; }
    public void setDeductedTrafficFine(BigDecimal deductedTrafficFine) { this.deductedTrafficFine = deductedTrafficFine; }

    public BigDecimal getRefundAmount() { return refundAmount; }
    public void setRefundAmount(BigDecimal refundAmount) { this.refundAmount = refundAmount; }

    public Date getHoldUntilDate() { return holdUntilDate; }
    public void setHoldUntilDate(Date holdUntilDate) { this.holdUntilDate = holdUntilDate; }

    public boolean isTrafficFineChecked() { return trafficFineChecked; }
    public void setTrafficFineChecked(boolean trafficFineChecked) { this.trafficFineChecked = trafficFineChecked; }

    public String getTrafficFineDetails() { return trafficFineDetails; }
    public void setTrafficFineDetails(String trafficFineDetails) { this.trafficFineDetails = trafficFineDetails; }

    public String getSettlementStatus() { return settlementStatus; }
    public void setSettlementStatus(String settlementStatus) { this.settlementStatus = settlementStatus; }

    public Date getStaffSettledAt() { return staffSettledAt; }
    public void setStaffSettledAt(Date staffSettledAt) { this.staffSettledAt = staffSettledAt; }

    public Date getManagerRefundedAt() { return managerRefundedAt; }
    public void setManagerRefundedAt(Date managerRefundedAt) { this.managerRefundedAt = managerRefundedAt; }

    public String getRefundBankName() { return refundBankName; }
    public void setRefundBankName(String refundBankName) { this.refundBankName = refundBankName; }

    public String getRefundAccountNumber() { return refundAccountNumber; }
    public void setRefundAccountNumber(String refundAccountNumber) { this.refundAccountNumber = refundAccountNumber; }

    public String getRefundAccountHolder() { return refundAccountHolder; }
    public void setRefundAccountHolder(String refundAccountHolder) { this.refundAccountHolder = refundAccountHolder; }

    public String getRefundTransactionRef() { return refundTransactionRef; }
    public void setRefundTransactionRef(String refundTransactionRef) { this.refundTransactionRef = refundTransactionRef; }
}
