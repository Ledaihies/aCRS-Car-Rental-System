package com.swp391.acrs.util;

/**
 * UC63 - Quy tắc kiểm tra dữ liệu danh mục (Hãng xe, Phân khúc, Số chỗ ngồi).
 * BR-72: Không được xóa danh mục đang được VehicleModels tham chiếu.
 */
public final class MasterDataRules {

    public static final int MIN_SEATS = 2;
    public static final int MAX_SEATS = 50;

    private MasterDataRules() {
    }

    public static String requireText(String value, String label, int maxLength) {
        String v = value == null ? "" : value.trim();
        if (v.isEmpty()) {
            throw new IllegalArgumentException(label + " không được để trống.");
        }
        if (v.length() > maxLength) {
            throw new IllegalArgumentException(label + " tối đa " + maxLength + " ký tự.");
        }
        return v;
    }

    public static String optionalText(String value, String label, int maxLength) {
        String v = value == null ? "" : value.trim();
        if (v.length() > maxLength) {
            throw new IllegalArgumentException(label + " tối đa " + maxLength + " ký tự.");
        }
        return v.isEmpty() ? null : v;
    }

    /** Logo có thể để trống; nếu nhập phải là URL http(s) hoặc đường dẫn nội bộ bắt đầu bằng "/". */
    public static String optionalLogoUrl(String value) {
        String v = optionalText(value, "Đường dẫn logo", 500);
        if (v != null && !(v.startsWith("https://") || v.startsWith("http://") || v.startsWith("/"))) {
            throw new IllegalArgumentException("Đường dẫn logo phải bắt đầu bằng http://, https:// hoặc /.");
        }
        return v;
    }

    public static int seatCount(String value) {
        int seats;
        try {
            seats = Integer.parseInt(value == null ? "" : value.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Số chỗ ngồi phải là số nguyên.");
        }
        if (seats < MIN_SEATS || seats > MAX_SEATS) {
            throw new IllegalArgumentException("Số chỗ ngồi phải từ " + MIN_SEATS + " đến " + MAX_SEATS + ".");
        }
        return seats;
    }

    /** BR-72: chặn xóa khi danh mục còn được mẫu xe sử dụng. */
    public static void ensureDeletable(String label, int usageCount) {
        if (usageCount > 0) {
            throw new IllegalStateException("Không thể xóa " + label + " vì đang được " + usageCount
                    + " mẫu xe sử dụng (BR-72).");
        }
    }
}
