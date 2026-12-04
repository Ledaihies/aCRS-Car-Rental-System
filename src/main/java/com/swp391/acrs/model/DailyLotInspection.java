package com.swp391.acrs.model;
import java.util.Date;

public class DailyLotInspection {
    private int inspectionId;
    private int vehicleId;
    private int staffId;
    private int odoReading;
    private int fuelPercent;
    private String exteriorCondition;
    private String interiorCondition;
    private String issuesNoted;
    private Date inspectedAt;

    private String vehicleName;
    private String licensePlate;
    private String staffName;
    private String vehicleStatus;
    private int maintenanceId;
    private String maintenanceType;

    // Getters and setters
    public int getInspectionId() { return inspectionId; }
    public void setInspectionId(int inspectionId) { this.inspectionId = inspectionId; }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public int getStaffId() { return staffId; }
    public void setStaffId(int staffId) { this.staffId = staffId; }

    public int getOdoReading() { return odoReading; }
    public void setOdoReading(int odoReading) { this.odoReading = odoReading; }

    public int getFuelPercent() { return fuelPercent; }
    public void setFuelPercent(int fuelPercent) { this.fuelPercent = fuelPercent; }

    public String getExteriorCondition() { return exteriorCondition; }
    public void setExteriorCondition(String exteriorCondition) { this.exteriorCondition = exteriorCondition; }

    public String getInteriorCondition() { return interiorCondition; }
    public void setInteriorCondition(String interiorCondition) { this.interiorCondition = interiorCondition; }

    public String getIssuesNoted() { return issuesNoted; }
    public void setIssuesNoted(String issuesNoted) { this.issuesNoted = issuesNoted; }

    public Date getInspectedAt() { return inspectedAt; }
    public void setInspectedAt(Date inspectedAt) { this.inspectedAt = inspectedAt; }

    public String getVehicleName() { return vehicleName; }
    public void setVehicleName(String vehicleName) { this.vehicleName = vehicleName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getStaffName() { return staffName; }
    public void setStaffName(String staffName) { this.staffName = staffName; }

    public String getVehicleStatus() { return vehicleStatus; }
    public void setVehicleStatus(String vehicleStatus) { this.vehicleStatus = vehicleStatus; }

    public int getMaintenanceId() { return maintenanceId; }
    public void setMaintenanceId(int maintenanceId) { this.maintenanceId = maintenanceId; }

    public String getMaintenanceType() { return maintenanceType; }
    public void setMaintenanceType(String maintenanceType) { this.maintenanceType = maintenanceType; }
}
