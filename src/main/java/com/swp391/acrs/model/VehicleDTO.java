package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class VehicleDTO {
    private int vehicleId;
    private int modelId;
    private String licensePlate;
    private String color;
    private int currentOdo;
    private int currentFuelPercent;
    private String vehicleStatus;
    private String parkingLocation;
    
    private Date inspectionDate;
    private String chassisNumber;
    private String engineNumber;
    
    // Model & Brand Details
    private String modelName;
    private int modelYear;
    private String transmission;
    private String fuelType;
    private String fuelConsumption;
    
    private int brandId;
    private String brandName;
    private String brandCountry;
    private String brandLogoUrl;
    
    private int typeId;
    private String typeName;
    
    private int capacityId;
    private int seatCount;
    
    // Pricing & Policy
    private int policyId;
    private BigDecimal basePriceDaily;
    private BigDecimal basePriceHourly;
    private BigDecimal weekendSurcharge;
    private BigDecimal holidaySurcharge;
    private BigDecimal depositAmount;
    private BigDecimal lateFeePerHour;
    private String cancellationRules;
    
    // Images
    private String primaryImageUrl;
    private List<String> galleryImages;

    public VehicleDTO() {}

    public int getPolicyId() { return policyId; }
    public void setPolicyId(int policyId) { this.policyId = policyId; }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public int getModelId() { return modelId; }
    public void setModelId(int modelId) { this.modelId = modelId; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    public int getCurrentOdo() { return currentOdo; }
    public void setCurrentOdo(int currentOdo) { this.currentOdo = currentOdo; }

    public int getCurrentFuelPercent() { return currentFuelPercent; }
    public void setCurrentFuelPercent(int currentFuelPercent) { this.currentFuelPercent = currentFuelPercent; }

    public String getVehicleStatus() { return vehicleStatus; }
    public void setVehicleStatus(String vehicleStatus) { this.vehicleStatus = vehicleStatus; }

    public String getParkingLocation() { return parkingLocation; }
    public void setParkingLocation(String parkingLocation) { this.parkingLocation = parkingLocation; }

        public String getVehicleName() {
        if (modelName != null && !modelName.isEmpty()) {
            return modelName + (modelYear > 0 ? " (" + modelYear + ")" : "");
        }
        return "Xe #" + vehicleId;
    }

    public String getModelName() { return modelName; }
    public void setModelName(String modelName) { this.modelName = modelName; }

    public int getModelYear() { return modelYear; }
    public void setModelYear(int modelYear) { this.modelYear = modelYear; }

    public String getTransmission() { return transmission; }
    public void setTransmission(String transmission) { this.transmission = transmission; }

    public String getFuelType() { return fuelType; }
    public void setFuelType(String fuelType) { this.fuelType = fuelType; }

    public String getFuelConsumption() { return fuelConsumption; }
    public void setFuelConsumption(String fuelConsumption) { this.fuelConsumption = fuelConsumption; }

    public int getBrandId() { return brandId; }
    public void setBrandId(int brandId) { this.brandId = brandId; }

    public String getBrandName() { return brandName; }
    public void setBrandName(String brandName) { this.brandName = brandName; }

    public String getBrandCountry() { return brandCountry; }
    public void setBrandCountry(String brandCountry) { this.brandCountry = brandCountry; }

    public String getBrandLogoUrl() { return brandLogoUrl; }
    public void setBrandLogoUrl(String brandLogoUrl) { this.brandLogoUrl = brandLogoUrl; }

    public int getTypeId() { return typeId; }
    public void setTypeId(int typeId) { this.typeId = typeId; }

    public String getTypeName() { return typeName; }
    public void setTypeName(String typeName) { this.typeName = typeName; }

    public int getCapacityId() { return capacityId; }
    public void setCapacityId(int capacityId) { this.capacityId = capacityId; }

    public int getSeatCount() { return seatCount; }
    public void setSeatCount(int seatCount) { this.seatCount = seatCount; }

    public BigDecimal getBasePriceDaily() { return basePriceDaily; }
    public void setBasePriceDaily(BigDecimal basePriceDaily) { this.basePriceDaily = basePriceDaily; }
    /** Overload tiện lợi cho code dùng rs.getDouble() */
    public void setBasePriceDaily(double v) { this.basePriceDaily = BigDecimal.valueOf(v); }

    public BigDecimal getBasePriceHourly() { return basePriceHourly; }
    public void setBasePriceHourly(BigDecimal basePriceHourly) { this.basePriceHourly = basePriceHourly; }

    public BigDecimal getWeekendSurcharge() { return weekendSurcharge; }
    public void setWeekendSurcharge(BigDecimal weekendSurcharge) { this.weekendSurcharge = weekendSurcharge; }

    public BigDecimal getHolidaySurcharge() { return holidaySurcharge; }
    public void setHolidaySurcharge(BigDecimal holidaySurcharge) { this.holidaySurcharge = holidaySurcharge; }

    public BigDecimal getDepositAmount() { return depositAmount; }
    public void setDepositAmount(BigDecimal depositAmount) { this.depositAmount = depositAmount; }

    public BigDecimal getLateFeePerHour() { return lateFeePerHour; }
    public void setLateFeePerHour(BigDecimal lateFeePerHour) { this.lateFeePerHour = lateFeePerHour; }

    public String getCancellationRules() { return cancellationRules; }
    public void setCancellationRules(String cancellationRules) { this.cancellationRules = cancellationRules; }

    public String getPrimaryImageUrl() { return primaryImageUrl; }
    public void setPrimaryImageUrl(String primaryImageUrl) { this.primaryImageUrl = primaryImageUrl; }

    public List<String> getGalleryImages() { return galleryImages; }
    public void setGalleryImages(List<String> galleryImages) { this.galleryImages = galleryImages; }

    public Date getInspectionDate() { return inspectionDate; }
    public void setInspectionDate(Date inspectionDate) { this.inspectionDate = inspectionDate; }

    public String getChassisNumber() { return chassisNumber; }
    public void setChassisNumber(String chassisNumber) { this.chassisNumber = chassisNumber; }

    public String getEngineNumber() { return engineNumber; }
    public void setEngineNumber(String engineNumber) { this.engineNumber = engineNumber; }

    private int daysInLot;
    private java.sql.Timestamp lastActiveDate;

    public int getDaysInLot() { return daysInLot; }
    public void setDaysInLot(int daysInLot) { this.daysInLot = daysInLot; }

    public java.sql.Timestamp getLastActiveDate() { return lastActiveDate; }
    public void setLastActiveDate(java.sql.Timestamp lastActiveDate) { this.lastActiveDate = lastActiveDate; }
}
