package com.swp391.acrs.model;

import org.junit.jupiter.api.Test;
import java.time.*;
import static org.junit.jupiter.api.Assertions.*;

/** BR-67: 3 ca trực 06-14, 14-22, 22-06; ca 3 kéo sang sáng hôm sau. */
class ShiftWindowTest {
    static LocalDateTime at(String time) { return LocalDateTime.parse("2026-10-26T"+time); }

    @Test void windowsFollowBr67() {
        ShiftWindow s1=new ShiftWindow(LocalDate.of(2026,10,26),1), s3=new ShiftWindow(LocalDate.of(2026,10,26),3);
        assertEquals(at("06:00"),s1.start()); assertEquals(at("14:00"),s1.end());
        assertEquals(at("22:00"),s3.start()); assertEquals(LocalDateTime.parse("2026-10-27T06:00"),s3.end());
        assertEquals("Ca 3 (22:00 - 06:00)",s3.label());
    }
    @Test void currentShiftAtBoundaries() {
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,25),3),ShiftWindow.at(at("05:59")));
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,26),1),ShiftWindow.at(at("06:00")));
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,26),2),ShiftWindow.at(at("14:00")));
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,26),3),ShiftWindow.at(at("22:00")));
    }
    @Test void previousAndNextCrossDays() {
        ShiftWindow s1=new ShiftWindow(LocalDate.of(2026,10,26),1);
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,25),3),s1.previous());
        assertEquals(s1,new ShiftWindow(LocalDate.of(2026,10,25),3).next());
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,26),2),s1.next());
    }
    @Test void parseDefaultsToCurrentShiftAndRejectsBadInput() {
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,26),2),ShiftWindow.parse(null," ",at("15:30")));
        assertEquals(new ShiftWindow(LocalDate.of(2026,10,24),3),ShiftWindow.parse("2026-10-24","3",at("15:30")));
        assertThrows(IllegalArgumentException.class,()->ShiftWindow.parse("26/10/2026","1",at("15:30")));
        assertThrows(IllegalArgumentException.class,()->ShiftWindow.parse("2026-10-26","4",at("15:30")));
        assertThrows(IllegalArgumentException.class,()->ShiftWindow.parse("2026-10-26","x",at("15:30")));
        IllegalArgumentException future=assertThrows(IllegalArgumentException.class,()->ShiftWindow.parse("2026-10-26","3",at("15:30")));
        assertEquals("Ca trực này chưa bắt đầu.",future.getMessage());
    }
}
