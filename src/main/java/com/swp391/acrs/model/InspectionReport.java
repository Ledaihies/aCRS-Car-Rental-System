package com.swp391.acrs.model;

import java.util.Date;

public class InspectionReport {
    private int inspectionId;
    private int bookingId;
    private int vehicleId;
    private int staffId;
    private String inspectionType; // PreHandover, Return
    private int odoReading;
    private int fuelPercent;
    private String exteriorCondition;
    private String interiorCondition;
    private String existingDamage;
    private String customerSignature;
    private Date inspectedAt;

    public InspectionReport() {}

    public int getInspectionId() { return inspectionId; }
    public void setInspectionId(int inspectionId) { this.inspectionId = inspectionId; }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public int getStaffId() { return staffId; }
    public void setStaffId(int staffId) { this.staffId = staffId; }

    public String getInspectionType() { return inspectionType; }
    public void setInspectionType(String inspectionType) { this.inspectionType = inspectionType; }

    public int getOdoReading() { return odoReading; }
    public void setOdoReading(int odoReading) { this.odoReading = odoReading; }

    public int getFuelPercent() { return fuelPercent; }
    public void setFuelPercent(int fuelPercent) { this.fuelPercent = fuelPercent; }

    public String getExteriorCondition() { return exteriorCondition; }
    public void setExteriorCondition(String exteriorCondition) { this.exteriorCondition = exteriorCondition; }

    public String getInteriorCondition() { return interiorCondition; }
    public void setInteriorCondition(String interiorCondition) { this.interiorCondition = interiorCondition; }

    public String getExistingDamage() { return existingDamage; }
    public void setExistingDamage(String existingDamage) { this.existingDamage = existingDamage; }

    public String getCustomerSignature() { return customerSignature; }
    public void setCustomerSignature(String customerSignature) { this.customerSignature = customerSignature; }

    public Date getInspectedAt() { return inspectedAt; }
    public void setInspectedAt(Date inspectedAt) { this.inspectedAt = inspectedAt; }
}
