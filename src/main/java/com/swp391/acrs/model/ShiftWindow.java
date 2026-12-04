package com.swp391.acrs.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;

/**
 * Khung giờ một ca trực theo BR-67: Ca 1 06:00-14:00, Ca 2 14:00-22:00, Ca 3 22:00-06:00 (sáng hôm sau).
 * Ca 3 thuộc ngày bắt đầu: ca 3 ngày 26 chạy từ 22:00 ngày 26 đến 06:00 ngày 27.
 *
 * @param date  ngày bắt đầu ca
 * @param shift số ca 1-3
 */
public record ShiftWindow(LocalDate date, int shift) {
    private static final LocalTime[] STARTS = {LocalTime.of(6, 0), LocalTime.of(14, 0), LocalTime.of(22, 0)};

    public ShiftWindow {
        if (date == null) throw new IllegalArgumentException("Ngày ca trực không hợp lệ.");
        if (shift < 1 || shift > 3) throw new IllegalArgumentException("Ca trực phải là 1, 2 hoặc 3.");
    }

    public LocalDateTime start() { return date.atTime(STARTS[shift - 1]); }

    public LocalDateTime end() { return start().plusHours(8); }

    public String label() {
        return "Ca " + shift + " (" + STARTS[shift - 1] + " - " + STARTS[shift % 3] + ")";
    }

    /** Ca đang diễn ra tại thời điểm {@code now}; từ 00:00 đến 06:00 vẫn là ca 3 của ngày hôm trước. */
    public static ShiftWindow at(LocalDateTime now) {
        LocalTime t = now.toLocalTime();
        if (t.isBefore(STARTS[0])) return new ShiftWindow(now.toLocalDate().minusDays(1), 3);
        if (t.isBefore(STARTS[1])) return new ShiftWindow(now.toLocalDate(), 1);
        if (t.isBefore(STARTS[2])) return new ShiftWindow(now.toLocalDate(), 2);
        return new ShiftWindow(now.toLocalDate(), 3);
    }

    /** Ca liền trước (ca 1 lùi về ca 3 ngày hôm trước). */
    public ShiftWindow previous() {
        return shift == 1 ? new ShiftWindow(date.minusDays(1), 3) : new ShiftWindow(date, shift - 1);
    }

    /** Ca liền sau (ca 3 sang ca 1 ngày hôm sau). */
    public ShiftWindow next() {
        return shift == 3 ? new ShiftWindow(date.plusDays(1), 1) : new ShiftWindow(date, shift + 1);
    }

    /** Đọc ca từ form; để trống cả hai thì lấy ca hiện tại. Không cho xem ca chưa bắt đầu. */
    public static ShiftWindow parse(String date, String shift, LocalDateTime now) {
        boolean noDate = date == null || date.isBlank(), noShift = shift == null || shift.isBlank();
        if (noDate && noShift) return at(now);
        ShiftWindow current = at(now);
        LocalDate day;
        try { day = noDate ? current.date() : LocalDate.parse(date.trim()); }
        catch (DateTimeParseException e) { throw new IllegalArgumentException("Ngày phải có định dạng yyyy-MM-dd hợp lệ."); }
        int number;
        try { number = noShift ? 1 : Integer.parseInt(shift.trim()); }
        catch (NumberFormatException e) { throw new IllegalArgumentException("Ca trực phải là 1, 2 hoặc 3."); }
        ShiftWindow w = new ShiftWindow(day, number);
        if (w.start().isAfter(now)) throw new IllegalArgumentException("Ca trực này chưa bắt đầu.");
        return w;
    }
}
