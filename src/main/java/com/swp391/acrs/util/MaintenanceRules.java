package com.swp391.acrs.util;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Set;

/**
 * Iter2 - Quy tắc nghiệp vụ quản lý bảo dưỡng xe (Manager).
 * - Bảo dưỡng định kỳ: lên lịch theo ngày + mốc ODO kế tiếp.
 * - Bảo dưỡng đột xuất: xe vào xưởng ngay, trạng thái xe chuyển sang Maintenance.
 * - BR-64: không được ghi đè trạng thái Rented/Reserved khi xe đang có hợp đồng.
 */
public final class MaintenanceRules {

    public static final String PERIODIC = "Định kỳ";
    public static final String URGENT = "Đột xuất";
    public static final Set<String> CATEGORIES = Set.of(PERIODIC, URGENT);

    /** Khoảng cách (km) còn lại tới mốc bảo dưỡng để đưa vào danh sách cảnh báo. */
    public static final int DUE_SOON_KM = 1000;
    public static final int DEFAULT_INTERVAL_KM = 10000;

    /** Chu kỳ bảo dưỡng định kỳ theo thời gian (6 tháng - kể cả khi chưa hết số km ODO). */
    public static final int MAINTENANCE_INTERVAL_MONTHS = 6;
    /** Số ngày cảnh báo trước khi đến hạn chu kỳ 6 tháng. */
    public static final int DUE_SOON_DAYS = 30;

    /** Tính mốc bảo dưỡng định kỳ tiếp theo theo chu kỳ 6 tháng sau ngày bảo dưỡng gần nhất. */
    public static LocalDate calculateNextDueDateByTime(LocalDate lastServiceDate) {
        if (lastServiceDate == null) return null;
        return lastServiceDate.plusMonths(MAINTENANCE_INTERVAL_MONTHS);
    }

    private static final int MAX_ODO = 2_000_000;
    private static final int MIN_INTERVAL_KM = 500;
    private static final int MAX_INTERVAL_KM = 50_000;
    private static final BigDecimal MAX_COST = new BigDecimal("1000000000");
    private static final int MAX_DESCRIPTION = 80;

    private MaintenanceRules() {
    }

    /** Ghép loại bảo dưỡng + mô tả thành giá trị cột MaintenanceType (tối đa 100 ký tự). */
    public static String buildType(String category, String description) {
        if (category == null || !CATEGORIES.contains(category)) {
            throw new IllegalArgumentException("Loại bảo dưỡng không hợp lệ.");
        }
        String d = description == null ? "" : description.trim().replaceAll("\\s+", " ");
        if (d.length() < 3 || d.length() > MAX_DESCRIPTION) {
            throw new IllegalArgumentException("Nội dung bảo dưỡng phải từ 3 đến " + MAX_DESCRIPTION + " ký tự.");
        }
        return category + ": " + d;
    }

    public static boolean isUrgent(String maintenanceType) {
        return maintenanceType != null && maintenanceType.startsWith(URGENT);
    }

    public static int parseOdo(String raw, String label) {
        int value = parseWholeNumber(raw, label);
        if (value > MAX_ODO) {
            throw new IllegalArgumentException(label + " không hợp lệ.");
        }
        return value;
    }

    public static int parseInterval(String raw) {
        int value = parseWholeNumber(raw, "Chu kỳ bảo dưỡng");
        if (value < MIN_INTERVAL_KM || value > MAX_INTERVAL_KM) {
            throw new IllegalArgumentException("Chu kỳ bảo dưỡng phải từ " + MIN_INTERVAL_KM + " đến " + MAX_INTERVAL_KM + " km.");
        }
        return value;
    }

    public static BigDecimal parseCost(String raw) {
        String digits = raw == null ? "" : raw.trim().replace(".", "").replace(",", "").replace(" ", "");
        if (digits.isEmpty()) return BigDecimal.ZERO;
        if (!digits.matches("\\d{1,13}")) {
            throw new IllegalArgumentException("Chi phí phải là số tiền hợp lệ (VNĐ).");
        }
        BigDecimal cost = new BigDecimal(digits);
        if (cost.compareTo(MAX_COST) > 0) {
            throw new IllegalArgumentException("Chi phí vượt quá giới hạn cho phép.");
        }
        return cost;
    }

    public static LocalDate parseDate(String raw, String label) {
        try {
            return LocalDate.parse(raw == null ? "" : raw.trim());
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException(label + " không hợp lệ.");
        }
    }

    /** Lịch định kỳ: ngày dự kiến không được ở quá khứ. */
    public static void validatePlannedDate(LocalDate planned, LocalDate today) {
        if (planned.isBefore(today)) {
            throw new IllegalArgumentException("Ngày bảo dưỡng dự kiến không được ở quá khứ.");
        }
        if (planned.isAfter(today.plusYears(1))) {
            throw new IllegalArgumentException("Chỉ được lên lịch trong vòng 12 tháng tới.");
        }
    }

    /** BR-64: chỉ đưa xe vào bảo dưỡng khi xe không đang được thuê/giữ chỗ và vẫn còn hoạt động. */
    public static void ensureCanStart(String vehicleStatus, boolean hasActiveContract) {
        if (hasActiveContract || "Rented".equals(vehicleStatus)) {
            throw new IllegalStateException("Xe đang có hợp đồng thuê, chưa thể đưa vào bảo dưỡng (BR-64).");
        }
        if ("Reserved".equals(vehicleStatus)) {
            throw new IllegalStateException("Xe đang được giữ chỗ cho khách, chưa thể đưa vào bảo dưỡng (BR-64).");
        }
        if (!"Available".equals(vehicleStatus) && !"Maintenance".equals(vehicleStatus)) {
            throw new IllegalStateException("Xe đang ở trạng thái " + vehicleStatus + ", không thể đưa vào bảo dưỡng.");
        }
    }

    /** Nghiệm thu: ODO thực tế không giảm, mốc kế tiếp lớn hơn ODO thực tế, ngày dịch vụ không ở tương lai. */
    public static void validateCompletion(int currentOdo, int actualOdo, int nextDueOdo, LocalDate serviceDate, LocalDate today) {
        if (actualOdo < currentOdo) {
            throw new IllegalArgumentException("ODO thực tế không được nhỏ hơn ODO hiện tại của xe (" + currentOdo + " km).");
        }
        if (nextDueOdo <= actualOdo) {
            throw new IllegalArgumentException("Mốc ODO bảo dưỡng kế tiếp phải lớn hơn ODO thực tế.");
        }
        if (nextDueOdo - actualOdo > MAX_INTERVAL_KM) {
            throw new IllegalArgumentException("Mốc ODO kế tiếp không được cách ODO thực tế quá " + MAX_INTERVAL_KM + " km.");
        }
        if (serviceDate.isAfter(today)) {
            throw new IllegalArgumentException("Ngày hoàn tất bảo dưỡng không được ở tương lai.");
        }
    }

    /**
     * Mốc ODO kế tiếp cho lịch đột xuất: giữ nguyên mốc định kỳ cũ nếu còn phía trước,
     * ngược lại lấy ODO hiện tại + chu kỳ mặc định.
     */
    public static int urgentNextDue(int currentOdo, Integer lastCompletedDue) {
        if (lastCompletedDue != null && lastCompletedDue > currentOdo) return lastCompletedDue;
        return currentOdo + DEFAULT_INTERVAL_KM;
    }

    private static int parseWholeNumber(String raw, String label) {
        String digits = raw == null ? "" : raw.trim().replace(".", "").replace(",", "").replace(" ", "");
        if (!digits.matches("\\d{1,9}")) {
            throw new IllegalArgumentException(label + " phải là số nguyên không âm.");
        }
        return Integer.parseInt(digits);
    }
}
