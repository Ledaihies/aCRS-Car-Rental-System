package com.swp391.acrs.util;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * UC56/UC57 - Quy tắc cấu hình bảng giá theo mẫu xe và chính sách thuê.
 * BR-65: giá thuê ngày không thấp hơn ngưỡng tối thiểu (mặc định 100.000đ, cấu hình MIN_DAILY_RENTAL_PRICE).
 * BR-66: tiền cọc, phí trễ giờ và quy định hủy phải được khai báo trong chính sách thuê.
 * BR-56: thời gian đệm giữa hai lượt thuê (mặc định 2 giờ).
 */
public final class PricingRules {

    public static final BigDecimal DEFAULT_MIN_DAILY = new BigDecimal("100000");
    private static final BigDecimal MAX_PRICE = new BigDecimal("100000000");
    private static final BigDecimal MAX_DEPOSIT = new BigDecimal("500000000");

    private PricingRules() {
    }

    /** Đọc số tiền VNĐ: chấp nhận "1.500.000", "1,500,000", "1500000"; không nhận số lẻ. */
    public static BigDecimal parseMoney(String raw, String label) {
        String digits = raw == null ? "" : raw.trim().replace(".", "").replace(",", "").replace(" ", "");
        if (!digits.matches("\\d{1,12}")) {
            throw new IllegalArgumentException(label + " phải là số tiền nguyên (VNĐ).");
        }
        return new BigDecimal(digits);
    }

    public static int parseInt(String raw, String label, int min, int max) {
        String s = raw == null ? "" : raw.trim();
        if (!s.matches("\\d{1,6}")) {
            throw new IllegalArgumentException(label + " phải là số nguyên.");
        }
        int v = Integer.parseInt(s);
        if (v < min || v > max) {
            throw new IllegalArgumentException(label + " phải từ " + min + " đến " + max + ".");
        }
        return v;
    }

    /** Kiểm tra một cấu hình giá. minDaily lấy từ SystemConfigs (BR-65). */
    public static void validatePrice(BigDecimal daily, BigDecimal hourly, BigDecimal weekend, BigDecimal holiday,
                                     BigDecimal minDaily, LocalDate effectiveTo, LocalDate today) {
        BigDecimal threshold = minDaily == null ? DEFAULT_MIN_DAILY : minDaily;
        if (daily.compareTo(threshold) < 0) {
            throw new IllegalArgumentException("Giá thuê ngày không được thấp hơn " + formatVnd(threshold) + " (BR-65).");
        }
        if (daily.compareTo(MAX_PRICE) > 0) {
            throw new IllegalArgumentException("Giá thuê ngày vượt quá giới hạn cho phép.");
        }
        if (hourly.signum() <= 0) {
            throw new IllegalArgumentException("Giá thuê giờ phải lớn hơn 0.");
        }
        if (hourly.compareTo(daily) > 0) {
            throw new IllegalArgumentException("Giá thuê giờ không được lớn hơn giá thuê ngày.");
        }
        if (weekend.compareTo(daily) > 0 || holiday.compareTo(daily) > 0) {
            throw new IllegalArgumentException("Phụ thu cuối tuần / ngày lễ không được vượt quá giá thuê ngày.");
        }
        if (effectiveTo == null || !effectiveTo.isAfter(today)) {
            throw new IllegalArgumentException("Ngày hết hiệu lực phải sau ngày hôm nay.");
        }
        if (effectiveTo.isAfter(today.plusYears(5))) {
            throw new IllegalArgumentException("Bảng giá chỉ được đặt hiệu lực tối đa 5 năm.");
        }
    }

    /** Chuẩn hóa tên chính sách (2-100 ký tự). */
    public static String policyName(String raw) {
        String name = raw == null ? "" : raw.trim().replaceAll("\\s+", " ");
        if (name.length() < 2 || name.length() > 100) {
            throw new IllegalArgumentException("Tên chính sách phải từ 2 đến 100 ký tự.");
        }
        return name;
    }

    /** BR-66: quy định hủy đơn bắt buộc, tối đa 1000 ký tự. */
    public static String cancellationRules(String raw) {
        String rules = raw == null ? "" : raw.trim();
        if (rules.length() < 10) {
            throw new IllegalArgumentException("Vui lòng mô tả quy định hủy đơn và hoàn cọc (tối thiểu 10 ký tự) (BR-66).");
        }
        if (rules.length() > 1000) {
            throw new IllegalArgumentException("Quy định hủy đơn tối đa 1000 ký tự.");
        }
        return rules;
    }

    public static void validatePolicyMoney(BigDecimal deposit, BigDecimal lateFee) {
        if (deposit.compareTo(MAX_DEPOSIT) > 0) {
            throw new IllegalArgumentException("Tiền cọc vượt quá giới hạn cho phép.");
        }
        if (lateFee.compareTo(MAX_PRICE) > 0) {
            throw new IllegalArgumentException("Phí trễ giờ vượt quá giới hạn cho phép.");
        }
    }

    /** Ngưỡng giá ngày tối thiểu từ SystemConfigs; giá trị lỗi hoặc thấp hơn 100.000 thì dùng mặc định. */
    public static BigDecimal minDailyFromConfig(String configValue) {
        if (configValue == null || configValue.isBlank()) return DEFAULT_MIN_DAILY;
        try {
            BigDecimal v = parseMoney(configValue, "MIN_DAILY_RENTAL_PRICE");
            return v.compareTo(DEFAULT_MIN_DAILY) < 0 ? DEFAULT_MIN_DAILY : v;
        } catch (IllegalArgumentException e) {
            return DEFAULT_MIN_DAILY;
        }
    }

    static String formatVnd(BigDecimal v) {
        return String.format("%,d", v.longValue()).replace(',', '.') + "đ";
    }

    /**
     * BR-46: Tinh phu phi tra xe tre han (Late Return Fee) xu ly tai Backend.
     * - Quy tac: Qua bao nhieu tieng thi tinh bay nhieu tieng (lam tron len Math.ceil) nhan voi gia gio cau hinh (hourlyRate).
     *
     * @param scheduledEnd Thoi han hen tra xe theo hop dong
     * @param actualEnd    Thoi diem tra xe thuc te
     * @param hourlyRate   Gia thue gio cua xe (lay tu cau hinh BasePriceHourly hoac LateFeePerHour)
     * @return So tien phu phi tre han (VND)
     */
    public static BigDecimal calculateLateReturnFee(java.util.Date scheduledEnd, java.util.Date actualEnd, BigDecimal hourlyRate) {
        if (scheduledEnd == null || actualEnd == null) {
            return BigDecimal.ZERO;
        }
        long diffMillis = actualEnd.getTime() - scheduledEnd.getTime();
        if (diffMillis <= 0) {
            return BigDecimal.ZERO;
        }
        long diffMinutes = diffMillis / (60 * 1000);
        long hours = (diffMinutes + 59) / 60; // Qua bao nhieu tieng tinh bay nhieu tieng (lam tron len)
        BigDecimal rate = (hourlyRate != null && hourlyRate.compareTo(BigDecimal.ZERO) > 0) ? hourlyRate : new BigDecimal("100000");
        return rate.multiply(BigDecimal.valueOf(hours));
    }

    /**
     * Tinh so gio tra tre lam tron len (cu qua gio nao tinh gio do).
     */
    public static long calculateLateHours(java.util.Date scheduledEnd, java.util.Date actualEnd) {
        if (scheduledEnd == null || actualEnd == null) return 0;
        long diffMillis = actualEnd.getTime() - scheduledEnd.getTime();
        if (diffMillis <= 0) return 0;
        long diffMinutes = diffMillis / (60 * 1000);
        return (diffMinutes + 59) / 60;
    }

    /**
     * Sinh cau giai trinh chi tiet ve phu phi tre han de hien thi va luu log kiem toan.
     */
    public static String getLateReturnFeeNote(java.util.Date scheduledEnd, java.util.Date actualEnd, BigDecimal hourlyRate) {
        if (scheduledEnd == null || actualEnd == null) return "Trả đúng giờ (Không phụ thu)";
        long diffMillis = actualEnd.getTime() - scheduledEnd.getTime();
        if (diffMillis <= 0) return "Trả đúng giờ (Không phụ thu)";
        long diffMinutes = diffMillis / (60 * 1000);
        long hours = (diffMinutes + 59) / 60;
        BigDecimal rate = (hourlyRate != null && hourlyRate.compareTo(BigDecimal.ZERO) > 0) ? hourlyRate : new BigDecimal("100000");
        BigDecimal total = rate.multiply(BigDecimal.valueOf(hours));
        return "Quá hạn " + hours + " giờ x " + formatVnd(rate) + "/h = " + formatVnd(total);
    }
}
