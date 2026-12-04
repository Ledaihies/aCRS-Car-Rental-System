package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class IncidentDamageCase {
    private int caseId;
    private int bookingId;
    private String bookingCode;
    private Integer approvedByManagerId;
    private String incidentType;
    private String description;
    private Date incidentDateTime;
    private String status;
    private BigDecimal estimatedRepairCost;
    private BigDecimal approvedRepairCost;
    private String managerNote;
    private List<IncidentImage> images;

    // UC39: Customer Incident & Resolution Fields
    private String resolutionType;
    private String resolutionNote;
    private String repairedPhotoUrl;
    private String invoicePhotoUrl;

    // Display helper fields
    private String carName;
    private String licensePlate;
    private String customerName;
    private String customerPhone;

    public IncidentDamageCase() {}

    public List<IncidentImage> getImages() { return images; }
    public void setImages(List<IncidentImage> images) { this.images = images; }

    public int getCaseId() { return caseId; }
    public void setCaseId(int caseId) { this.caseId = caseId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }

    public Integer getApprovedByManagerId() { return approvedByManagerId; }
    public void setApprovedByManagerId(Integer approvedByManagerId) { this.approvedByManagerId = approvedByManagerId; }

    public String getIncidentType() { return incidentType; }
    public void setIncidentType(String incidentType) { this.incidentType = incidentType; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Date getIncidentDateTime() { return incidentDateTime; }
    public void setIncidentDateTime(Date incidentDateTime) { this.incidentDateTime = incidentDateTime; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public BigDecimal getEstimatedRepairCost() { return estimatedRepairCost; }
    public void setEstimatedRepairCost(BigDecimal estimatedRepairCost) { this.estimatedRepairCost = estimatedRepairCost; }

    public BigDecimal getApprovedRepairCost() { return approvedRepairCost; }
    public void setApprovedRepairCost(BigDecimal approvedRepairCost) { this.approvedRepairCost = approvedRepairCost; }

    public String getManagerNote() { return managerNote; }
    public void setManagerNote(String managerNote) { this.managerNote = managerNote; }

    public String getResolutionType() { return resolutionType; }
    public void setResolutionType(String resolutionType) { this.resolutionType = resolutionType; }

    public String getResolutionNote() { return resolutionNote; }
    public void setResolutionNote(String resolutionNote) { this.resolutionNote = resolutionNote; }

    public String getRepairedPhotoUrl() { return repairedPhotoUrl; }
    public void setRepairedPhotoUrl(String repairedPhotoUrl) { this.repairedPhotoUrl = repairedPhotoUrl; }

    public String getInvoicePhotoUrl() { return invoicePhotoUrl; }
    public void setInvoicePhotoUrl(String invoicePhotoUrl) { this.invoicePhotoUrl = invoicePhotoUrl; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }
}
