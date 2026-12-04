package com.swp391.acrs.util;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.function.UnaryOperator;

/**
 * UC64/UC65 - Danh mục tham số hệ thống được phép chỉnh sửa và quy tắc kiểm tra giá trị.
 * Chỉ các khóa khai báo ở đây mới được Admin cập nhật qua giao diện.
 */
public final class SystemConfigRules {

    public record Definition(String key, String label, String description, String unit,
                             String defaultValue, UnaryOperator<String> validator) {
    }

    private static final Map<String, Definition> DEFINITIONS = new LinkedHashMap<>();

    static {
        register(new Definition("BUFFER_HOURS_BETWEEN_RENTALS", "Thời gian đệm giữa hai lượt thuê",
                "Khoảng trống tối thiểu giữa hai booking của cùng một xe (BR-56).", "giờ", "2",
                v -> intRange(v, 0, 24)));
        register(new Definition("DEPOSIT_TRAFFIC_FINE_HOLD_DAYS", "Thời gian giữ cọc xét phạt nguội",
                "Số ngày giữ cọc sau khi trả xe để tra cứu phạt nguội (BR-53).", "ngày", "30",
                v -> intRange(v, 1, 90)));
        register(new Definition("HOLD_TIMEOUT_MINUTES", "Thời gian giữ chỗ chờ thanh toán",
                "Xe được giữ tạm cho booking chờ thanh toán trong khoảng thời gian này.", "phút", "15",
                v -> intRange(v, 5, 120)));
        register(new Definition("MIN_DAILY_RENTAL_PRICE", "Giá thuê ngày tối thiểu",
                "Ngưỡng tối thiểu khi Manager cấu hình giá thuê theo ngày (BR-65).", "VNĐ", "100000",
                v -> decimalMin(v, new BigDecimal("100000"))));
        register(new Definition("VNPay_TMN_CODE", "Mã website VNPay (TMN Code)",
                "Mã định danh merchant do VNPay cấp.", "", "CARRENT01",
                v -> alphanumeric(v, 32)));
    }

    private SystemConfigRules() {
    }

    private static void register(Definition d) {
        DEFINITIONS.put(d.key(), d);
    }

    public static Map<String, Definition> definitions() {
        return DEFINITIONS;
    }

    public static boolean isEditable(String key) {
        return key != null && DEFINITIONS.containsKey(key);
    }

    /** Trả về giá trị đã chuẩn hóa hoặc ném IllegalArgumentException kèm thông báo tiếng Việt. */
    public static String validate(String key, String value) {
        Definition d = DEFINITIONS.get(key);
        if (d == null) {
            throw new IllegalArgumentException("Tham số \"" + key + "\" không được phép chỉnh sửa.");
        }
        String v = value == null ? "" : value.trim();
        if (v.isEmpty()) {
            throw new IllegalArgumentException(d.label() + " không được để trống.");
        }
        try {
            return d.validator().apply(v);
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException(d.label() + ": " + e.getMessage());
        }
    }

    private static String intRange(String v, int min, int max) {
        int n;
        try {
            n = Integer.parseInt(v);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("phải là số nguyên.");
        }
        if (n < min || n > max) {
            throw new IllegalArgumentException("phải nằm trong khoảng " + min + " - " + max + ".");
        }
        return Integer.toString(n);
    }

    private static String decimalMin(String v, BigDecimal min) {
        String compact = v.replace(" ", "");
        // Chấp nhận số nguyên VNĐ: "150000" hoặc nhóm hàng nghìn "150.000" / "150,000"
        if (!compact.matches("\\d+") && !compact.matches("\\d{1,3}([.,]\\d{3})+")) {
            throw new IllegalArgumentException("phải là số tiền nguyên (VNĐ), ví dụ 150000 hoặc 150.000.");
        }
        BigDecimal n = new BigDecimal(compact.replace(".", "").replace(",", ""));
        if (n.compareTo(min) < 0) {
            throw new IllegalArgumentException("không được thấp hơn " + min.toPlainString() + ".");
        }
        return n.toPlainString();
    }

    private static String alphanumeric(String v, int maxLength) {
        if (v.length() > maxLength || !v.matches("[A-Za-z0-9]+")) {
            throw new IllegalArgumentException("chỉ gồm chữ và số, tối đa " + maxLength + " ký tự.");
        }
        return v;
    }
}
