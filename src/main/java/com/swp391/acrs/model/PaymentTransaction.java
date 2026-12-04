package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class PaymentTransaction {
    private int transactionId;
    private int bookingId;
    private String transactionRef;
    private String paymentMethod;
    private String transactionType;
    private BigDecimal amount;
    private String transactionStatus;
    private String bankCode;
    private Date payDate;

    public PaymentTransaction() {}

    public int getTransactionId() { return transactionId; }
    public void setTransactionId(int transactionId) { this.transactionId = transactionId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getTransactionRef() { return transactionRef; }
    public void setTransactionRef(String transactionRef) { this.transactionRef = transactionRef; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getTransactionType() { return transactionType; }
    public void setTransactionType(String transactionType) { this.transactionType = transactionType; }

    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }

    public String getTransactionStatus() { return transactionStatus; }
    public void setTransactionStatus(String transactionStatus) { this.transactionStatus = transactionStatus; }

    public String getBankCode() { return bankCode; }
    public void setBankCode(String bankCode) {
        if (bankCode != null && bankCode.trim().length() > 20) {
            this.bankCode = bankCode.trim().substring(0, 20);
        } else {
            this.bankCode = bankCode != null ? bankCode.trim() : null;
        }
    }

    public Date getPayDate() { return payDate; }
    public void setPayDate(Date payDate) { this.payDate = payDate; }

    private String bookingCode;
    private String vehicleName;
    private String bookingStatus;

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public String getVehicleName() { return vehicleName; }
    public void setVehicleName(String vehicleName) { this.vehicleName = vehicleName; }

    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String bookingStatus) { this.bookingStatus = bookingStatus; }
}
