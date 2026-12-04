package com.swp391.acrs.model;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Set;

/** Validated filters shared by the UC24 controller and DAO. */
public record BookingSearchCriteria(String keyword, String plate, String status, LocalDate from, LocalDate to, int page) {
    public static final int PAGE_SIZE = 20;
    public static final Set<String> STATUSES = Set.of("PendingPayment", "Confirmed", "InProgress", "Returned", "Completed", "Cancelled");

    public static BookingSearchCriteria parse(String keyword, String status, String from, String to, String page) {
        return parse(keyword, "", status, from, to, page);
    }

    public static BookingSearchCriteria parse(String keyword, String plate, String status, String from, String to, String page) {
        keyword = clean(keyword);
        plate = clean(plate);
        status = clean(status);
        if (keyword.length() > 100) throw new IllegalArgumentException("Từ khóa tối đa 100 ký tự.");
        if (plate.length() > 50) throw new IllegalArgumentException("Biển số xe tối đa 50 ký tự.");
        if (!status.isEmpty() && !STATUSES.contains(status)) throw new IllegalArgumentException("Trạng thái booking không hợp lệ.");
        LocalDate start = date(from), end = date(to);
        if (start != null && end != null && start.isAfter(end))
            throw new IllegalArgumentException("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc.");
        int number = 1;
        try { if (!clean(page).isEmpty()) number = Integer.parseInt(page); }
        catch (NumberFormatException e) { throw new IllegalArgumentException("Số trang không hợp lệ."); }
        if (number < 1 || number > 100000) throw new IllegalArgumentException("Số trang không hợp lệ.");
        return new BookingSearchCriteria(keyword, plate, status, start, end, number);
    }

    private static String clean(String value) { return value == null ? "" : value.trim(); }
    private static LocalDate date(String value) {
        if (clean(value).isEmpty()) return null;
        try {
            LocalDate result = LocalDate.parse(value);
            if (result.getYear() < 1 || result.getYear() > 9998) throw new DateTimeParseException("range", value, 0);
            return result;
        } catch (DateTimeParseException e) { throw new IllegalArgumentException("Ngày phải có định dạng yyyy-MM-dd hợp lệ."); }
    }

    public String likePattern() {
        return "%" + keyword.replace("!", "!!").replace("%", "!%").replace("_", "!_").replace("[", "![") + "%";
    }

    public String plateLikePattern() {
        return "%" + plate.replace("!", "!!").replace("%", "!%").replace("_", "!_").replace("[", "![") + "%";
    }
}
