package com.swp391.acrs.model;

import java.util.Date;

public class User {
    private int userId;
    private int roleId;
    private String fullName;
    private String email;
    private String phoneNumber;
    private String passwordHash;
    private String googleId;
    private boolean isEmailVerified;
    private String accountStatus; // Active, Locked, Inactive
    private Date lockoutUntil;
    private Date createdAt;
    private String workShift; // Ca sáng, Ca tối

    public User() {
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getRoleId() {
        return roleId;
    }

    public void setRoleId(int roleId) {
        this.roleId = roleId;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public void setPhoneNumber(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getGoogleId() {
        return googleId;
    }

    public void setGoogleId(String googleId) {
        this.googleId = googleId;
    }

    public boolean isEmailVerified() {
        return isEmailVerified;
    }

    public void setEmailVerified(boolean emailVerified) {
        isEmailVerified = emailVerified;
    }

    public String getAccountStatus() {
        return accountStatus;
    }

    public void setAccountStatus(String accountStatus) {
        this.accountStatus = accountStatus;
    }

    public Date getLockoutUntil() {
        return lockoutUntil;
    }

    public void setLockoutUntil(Date lockoutUntil) {
        this.lockoutUntil = lockoutUntil;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public String getWorkShift() {
        return (workShift == null || workShift.isBlank()) ? "Ca sáng" : workShift;
    }

    public void setWorkShift(String workShift) {
        this.workShift = workShift;
    }
}
