package com.swp391.acrs.model;

public class VehicleModel {
    private int modelId;
    private int brandId;
    private int typeId;
    private int capacityId;
    private int policyId;
    private String modelName;
    private int modelYear;
    private String transmission;
    private String fuelType;
    private String fuelConsumption;

    public VehicleModel() {}

    public int getModelId() { return modelId; }
    public void setModelId(int modelId) { this.modelId = modelId; }

    public int getBrandId() { return brandId; }
    public void setBrandId(int brandId) { this.brandId = brandId; }

    public int getTypeId() { return typeId; }
    public void setTypeId(int typeId) { this.typeId = typeId; }

    public int getCapacityId() { return capacityId; }
    public void setCapacityId(int capacityId) { this.capacityId = capacityId; }

    public int getPolicyId() { return policyId; }
    public void setPolicyId(int policyId) { this.policyId = policyId; }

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
}
