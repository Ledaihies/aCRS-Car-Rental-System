package com.swp391.acrs.model;

import java.math.BigDecimal;
import java.util.Date;

public class RentalPriceConfig {
    private int priceConfigId;
    private int modelId;
    private BigDecimal basePriceDaily;
    private BigDecimal basePriceHourly;
    private BigDecimal weekendSurcharge;
    private BigDecimal holidaySurcharge;
    private Date effectiveFrom;
    private Date effectiveTo;
    private String status;

    public RentalPriceConfig() {}

    public int getPriceConfigId() { return priceConfigId; }
    public void setPriceConfigId(int priceConfigId) { this.priceConfigId = priceConfigId; }

    public int getModelId() { return modelId; }
    public void setModelId(int modelId) { this.modelId = modelId; }

    public BigDecimal getBasePriceDaily() { return basePriceDaily; }
    public void setBasePriceDaily(BigDecimal basePriceDaily) { this.basePriceDaily = basePriceDaily; }

    public BigDecimal getBasePriceHourly() { return basePriceHourly; }
    public void setBasePriceHourly(BigDecimal basePriceHourly) { this.basePriceHourly = basePriceHourly; }

    public BigDecimal getWeekendSurcharge() { return weekendSurcharge; }
    public void setWeekendSurcharge(BigDecimal weekendSurcharge) { this.weekendSurcharge = weekendSurcharge; }

    public BigDecimal getHolidaySurcharge() { return holidaySurcharge; }
    public void setHolidaySurcharge(BigDecimal holidaySurcharge) { this.holidaySurcharge = holidaySurcharge; }

    public Date getEffectiveFrom() { return effectiveFrom; }
    public void setEffectiveFrom(Date effectiveFrom) { this.effectiveFrom = effectiveFrom; }

    public Date getEffectiveTo() { return effectiveTo; }
    public void setEffectiveTo(Date effectiveTo) { this.effectiveTo = effectiveTo; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
