package com.swp391.acrs.model;

import org.junit.jupiter.api.Test;
import java.time.LocalDate;
import static org.junit.jupiter.api.Assertions.*;

class BookingSearchCriteriaTest {
    @Test void emptyFiltersUseFirstPage() {
        var f = BookingSearchCriteria.parse(null, null, null, null, null);
        assertEquals("", f.keyword()); assertEquals(1, f.page()); assertNull(f.from());
    }
    @Test void supportsVietnameseAndInclusiveDateRange() {
        var f = BookingSearchCriteria.parse("  Nguyễn Văn A  ", "Confirmed", "2026-09-25", "2026-09-25", "2");
        assertEquals("Nguyễn Văn A", f.keyword()); assertEquals(LocalDate.of(2026,9,25), f.to()); assertEquals(2,f.page());
    }
    @Test void sqlWildcardsAreSearchedLiterally() {
        var f = BookingSearchCriteria.parse("%!_[", "", "", "", "1");
        assertEquals("%!%!!!_![%", f.likePattern());
    }
    @Test void invalidFiltersAreRejected() {
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("", "Paid", "", "", "1"));
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("", "", "2026-09-28", "2026-09-25", "1"));
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("", "", "2026-02-30", "", "1"));
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("", "", "", "9999-12-31", "1"));
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("", "", "", "", "-1"));
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("", "", "", "", "2147483647"));
        assertThrows(IllegalArgumentException.class, () -> BookingSearchCriteria.parse("x".repeat(101), "", "", "", "1"));
    }
}
