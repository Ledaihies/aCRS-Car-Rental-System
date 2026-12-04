package com.swp391.acrs.model;

import java.util.Date;

public class CustomerProfile {
    private int customerId;
    private int userId;
    private String citizenId;
    private String address;
    private String dateOfBirth;
    private String driverLicenseNumber;
    private String driverLicenseExpiryDate;
    private String driverLicenseFrontUrl;
    private String driverLicenseBackUrl;
    private Date createdAt;

    public CustomerProfile() {
    }

    public int getCustomerId() {
        return customerId;
    }

    public void setCustomerId(int customerId) {
        this.customerId = customerId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getCitizenId() {
        return citizenId;
    }

    public void setCitizenId(String citizenId) {
        this.citizenId = citizenId;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getDateOfBirth() {
        return dateOfBirth;
    }

    public void setDateOfBirth(String dateOfBirth) {
        this.dateOfBirth = dateOfBirth;
    }

    public String getDriverLicenseNumber() {
        return driverLicenseNumber;
    }

    public void setDriverLicenseNumber(String driverLicenseNumber) {
        this.driverLicenseNumber = driverLicenseNumber;
    }

    public String getDriverLicenseExpiryDate() {
        return driverLicenseExpiryDate;
    }

    public void setDriverLicenseExpiryDate(String driverLicenseExpiryDate) {
        this.driverLicenseExpiryDate = driverLicenseExpiryDate;
    }

    public String getDriverLicenseFrontUrl() {
        return driverLicenseFrontUrl;
    }

    public void setDriverLicenseFrontUrl(String driverLicenseFrontUrl) {
        this.driverLicenseFrontUrl = driverLicenseFrontUrl;
    }

    public String getDriverLicenseBackUrl() {
        return driverLicenseBackUrl;
    }

    public void setDriverLicenseBackUrl(String driverLicenseBackUrl) {
        this.driverLicenseBackUrl = driverLicenseBackUrl;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }
}
