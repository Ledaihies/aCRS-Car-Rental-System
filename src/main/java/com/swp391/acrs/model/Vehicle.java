package com.swp391.acrs.model;

import java.util.Date;

public class Vehicle {
    private int vehicleId;
    private int modelId;
    private String modelName;
    private Integer modelYear;
    private String licensePlate;
    private String color;
    private int currentOdo;
    private int currentFuelPercent;
    private String vehicleStatus; // Available, Reserved, Rented, Maintenance, Inactive
    private String parkingLocation;
    private Date createdAt;
    
    private Date inspectionDate;
    private String chassisNumber;
    private String engineNumber;

    public Vehicle() {}

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public int getModelId() { return modelId; }
    public void setModelId(int modelId) { this.modelId = modelId; }

    public String getModelName() { return modelName; }
    public void setModelName(String modelName) { this.modelName = modelName; }

    public Integer getModelYear() { return modelYear; }
    public void setModelYear(Integer modelYear) { this.modelYear = modelYear; }

    public String getVehicleName() {
        if (modelName != null && !modelName.isEmpty()) {
            return modelName + (modelYear != null ? " (" + modelYear + ")" : "");
        }
        return "Xe #" + vehicleId;
    }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getPlateNumber() { return licensePlate; } // Alias for JSP
    public void setPlateNumber(String plateNumber) { this.licensePlate = plateNumber; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    public int getCurrentOdo() { return currentOdo; }
    public void setCurrentOdo(int currentOdo) { this.currentOdo = currentOdo; }

    public int getCurrentFuelPercent() { return currentFuelPercent; }
    public void setCurrentFuelPercent(int currentFuelPercent) { this.currentFuelPercent = currentFuelPercent; }

    public String getVehicleStatus() { return vehicleStatus; }
    public void setVehicleStatus(String vehicleStatus) { this.vehicleStatus = vehicleStatus; }

    public String getStatus() { return vehicleStatus; } // Alias for JSP
    public void setStatus(String status) { this.vehicleStatus = status; }

    public String getParkingLocation() { return parkingLocation; }
    public void setParkingLocation(String parkingLocation) { this.parkingLocation = parkingLocation; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    public Date getInspectionDate() { return inspectionDate; }
    public void setInspectionDate(Date inspectionDate) { this.inspectionDate = inspectionDate; }

    public String getChassisNumber() { return chassisNumber; }
    public void setChassisNumber(String chassisNumber) { this.chassisNumber = chassisNumber; }

    public String getEngineNumber() { return engineNumber; }
    public void setEngineNumber(String engineNumber) { this.engineNumber = engineNumber; }
}
