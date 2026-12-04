package com.swp391.acrs.model;

/**
 * Model DTO đại diện cho thông tin tài khoản người dùng lấy từ Google OAuth 2.0 UserInfo API
 * (Thuần Java chuẩn, không phụ thuộc bất kỳ thư viện bên ngoài nào)
 */
public class GoogleAccount {

    private String id; // Google Unique User ID (sub)
    private String email;
    private String name;
    private String givenName;
    private String familyName;
    private String picture;
    private boolean emailVerified;

    public GoogleAccount() {}

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getGivenName() {
        return givenName;
    }

    public void setGivenName(String givenName) {
        this.givenName = givenName;
    }

    public String getFamilyName() {
        return familyName;
    }

    public void setFamilyName(String familyName) {
        this.familyName = familyName;
    }

    public String getPicture() {
        return picture;
    }

    public void setPicture(String picture) {
        this.picture = picture;
    }

    public boolean isEmailVerified() {
        return emailVerified;
    }

    public void setEmailVerified(boolean emailVerified) {
        this.emailVerified = emailVerified;
    }

    @Override
    public String toString() {
        return "GoogleAccount{" +
                "id='" + id + '\'' +
                ", email='" + email + '\'' +
                ", name='" + name + '\'' +
                ", emailVerified=" + emailVerified +
                '}';
    }
}
