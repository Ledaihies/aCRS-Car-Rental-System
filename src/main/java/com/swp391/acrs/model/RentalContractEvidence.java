package com.swp391.acrs.model;

import java.util.Date;

public class RentalContractEvidence {
    private int evidenceId;
    private int bookingId;
    private int uploadedByStaffId;
    private String contractImageUrl;
    private String citizenIdImageUrl;
    private String licenseImageUrl;
    private Date uploadedAt;
    private String notes;

    public RentalContractEvidence() {}

    public int getEvidenceId() { return evidenceId; }
    public void setEvidenceId(int evidenceId) { this.evidenceId = evidenceId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public int getUploadedByStaffId() { return uploadedByStaffId; }
    public void setUploadedByStaffId(int uploadedByStaffId) { this.uploadedByStaffId = uploadedByStaffId; }

    public String getContractImageUrl() { return contractImageUrl; }
    public void setContractImageUrl(String contractImageUrl) { this.contractImageUrl = contractImageUrl; }

    public String getCitizenIdImageUrl() { return citizenIdImageUrl; }
    public void setCitizenIdImageUrl(String citizenIdImageUrl) { this.citizenIdImageUrl = citizenIdImageUrl; }

    public String getLicenseImageUrl() { return licenseImageUrl; }
    public void setLicenseImageUrl(String licenseImageUrl) { this.licenseImageUrl = licenseImageUrl; }

    public Date getUploadedAt() { return uploadedAt; }
    public void setUploadedAt(Date uploadedAt) { this.uploadedAt = uploadedAt; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}
