package com.swp391.acrs.model;

/**
 * Lý do đổi xe tại bãi trước khi giao (UC30). Quyết định trạng thái của xe cũ sau khi đổi:
 * xe gặp sự cố → Maintenance; khách không đồng ý nhận → trả về Available.
 */
public enum VehicleSwapReason {
    VEHICLE_ISSUE("Xe gặp sự cố"),
    CUSTOMER_REFUSED("Khách không đồng ý nhận xe");

    private final String label;

    VehicleSwapReason(String label) { this.label = label; }

    public String getLabel() { return label; }

    /** Đọc lý do từ form; ném IllegalArgumentException với thông báo cho Staff nếu thiếu hoặc sai. */
    public static VehicleSwapReason parse(String value) {
        if (value == null || value.isBlank()) throw new IllegalArgumentException("Chọn lý do đổi xe.");
        try { return valueOf(value.trim()); }
        catch (IllegalArgumentException e) { throw new IllegalArgumentException("Lý do đổi xe không hợp lệ."); }
    }
}
