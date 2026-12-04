package com.swp391.acrs.model;

import java.math.BigDecimal;

public class AddonService {
    private int addonId;
    private String addonName;
    private String addonType;
    private BigDecimal priceDaily;
    private String status;

    public int getAddonId() {
        return addonId;
    }

    public void setAddonId(int addonId) {
        this.addonId = addonId;
    }

    public String getAddonName() {
        return addonName;
    }

    public void setAddonName(String addonName) {
        this.addonName = addonName;
    }

    public String getAddonType() {
        return addonType;
    }

    public void setAddonType(String addonType) {
        this.addonType = addonType;
    }

    public BigDecimal getPriceDaily() {
        return priceDaily;
    }

    public void setPriceDaily(BigDecimal priceDaily) {
        this.priceDaily = priceDaily;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
