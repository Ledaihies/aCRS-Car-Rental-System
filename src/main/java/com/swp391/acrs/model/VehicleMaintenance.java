package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class VehicleMaintenance {
    private int maintenanceId;
    private int vehicleId;
    private String maintenanceType;
    private int odoAtService;
    private BigDecimal cost;
    private Date serviceDate;
    private int nextDueOdo;
    private String status;

    public VehicleMaintenance() {}

    public int getMaintenanceId() { return maintenanceId; }
    public void setMaintenanceId(int maintenanceId) { this.maintenanceId = maintenanceId; }

    public int getVehicleId() { return vehicleId; }
    public void setVehicleId(int vehicleId) { this.vehicleId = vehicleId; }

    public String getMaintenanceType() { return maintenanceType; }
    public void setMaintenanceType(String maintenanceType) { this.maintenanceType = maintenanceType; }

    public int getOdoAtService() { return odoAtService; }
    public void setOdoAtService(int odoAtService) { this.odoAtService = odoAtService; }

    public BigDecimal getCost() { return cost; }
    public void setCost(BigDecimal cost) { this.cost = cost; }

    public Date getServiceDate() { return serviceDate; }
    public void setServiceDate(Date serviceDate) { this.serviceDate = serviceDate; }

    public int getNextDueOdo() { return nextDueOdo; }
    public void setNextDueOdo(int nextDueOdo) { this.nextDueOdo = nextDueOdo; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
