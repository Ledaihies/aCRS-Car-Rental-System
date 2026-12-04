package com.swp391.acrs.util;

import org.junit.jupiter.api.Test;
import java.time.LocalDate;
import java.time.LocalDateTime;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Kiểm thử quy tắc an toàn kỹ thuật phương tiện:
 * 1. Không cho phép thuê xe nếu thời gian kết thúc chuyến đi trùng hoặc vượt quá hạn đăng kiểm.
 * 2. Không cho phép gia hạn nếu thời gian trả xe mới trùng hoặc vượt quá hạn đăng kiểm.
 */
class InspectionConflictRulesTest {

    public static boolean isRentalAllowedWithInspection(LocalDate inspectionDate, LocalDateTime returnDateTime) {
        if (inspectionDate == null) return true;
        LocalDate returnDate = returnDateTime.toLocalDate();
        return inspectionDate.isAfter(returnDate);
    }

    public static boolean isExtensionAllowedWithInspection(LocalDate inspectionDate, LocalDateTime requestedReturnDateTime) {
        if (inspectionDate == null) return true;
        LocalDate reqReturnDate = requestedReturnDateTime.toLocalDate();
        return inspectionDate.isAfter(reqReturnDate);
    }

    @Test
    void rentalEndingBeforeInspectionIsAllowed() {
        LocalDate inspectionDate = LocalDate.of(2027, 5, 20);
        LocalDateTime returnTime = LocalDateTime.of(2027, 5, 18, 12, 0);
        assertTrue(isRentalAllowedWithInspection(inspectionDate, returnTime),
                "Chuyến thuê kết thúc trước ngày hết hạn đăng kiểm phải hợp lệ.");
    }

    @Test
    void rentalEndingOnOrAfterInspectionIsRejected() {
        LocalDate inspectionDate = LocalDate.of(2027, 5, 20);
        LocalDateTime sameDay = LocalDateTime.of(2027, 5, 20, 18, 0);
        LocalDateTime afterDay = LocalDateTime.of(2027, 5, 21, 8, 0);

        assertFalse(isRentalAllowedWithInspection(inspectionDate, sameDay),
                "Thuê xe trả đúng ngày hết hạn đăng kiểm phải bị chặn.");
        assertFalse(isRentalAllowedWithInspection(inspectionDate, afterDay),
                "Thuê xe trả sau ngày hết hạn đăng kiểm phải bị chặn.");
    }

    @Test
    void extensionExceedingInspectionDateIsRejected() {
        LocalDate inspectionDate = LocalDate.of(2026, 12, 1);
        LocalDateTime requestedReturn = LocalDateTime.of(2026, 12, 1, 10, 0);

        assertFalse(isExtensionAllowedWithInspection(inspectionDate, requestedReturn),
                "Gia hạn trùng hoặc vượt quá ngày hết hạn đăng kiểm phải bị từ chối.");
    }

    @Test
    void extensionBeforeInspectionDateIsAllowed() {
        LocalDate inspectionDate = LocalDate.of(2026, 12, 1);
        LocalDateTime requestedReturn = LocalDateTime.of(2026, 11, 29, 20, 0);

        assertTrue(isExtensionAllowedWithInspection(inspectionDate, requestedReturn),
                "Gia hạn kết thúc an toàn trước ngày hết hạn đăng kiểm được chấp thuận.");
    }
}
