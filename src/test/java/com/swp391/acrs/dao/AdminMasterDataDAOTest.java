package com.swp391.acrs.dao;

import com.swp391.acrs.util.MasterDataRules;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/** UC63 / BR-72: danh mục đang được mẫu xe tham chiếu thì không được xóa. */
class AdminMasterDataDAOTest {

    /** Kết nối giả: mọi SELECT trả về một dòng với giá trị usage/exists cấu hình sẵn. */
    static class FakeDb {
        final List<String> executedUpdates = new ArrayList<>();
        int usage;
        boolean duplicateExists;
        int updateRows = 1;

        AdminMasterDataDAO dao() {
            return new AdminMasterDataDAO() {
                @Override
                public Connection getConnection() {
                    return (Connection) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{Connection.class},
                            (p, m, a) -> m.getName().equals("prepareStatement") ? statement((String) a[0]) : null);
                }
            };
        }

        PreparedStatement statement(String sql) {
            return (PreparedStatement) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{PreparedStatement.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "executeQuery" -> resultSet(sql);
                        case "executeUpdate" -> {
                            executedUpdates.add(sql);
                            yield updateRows;
                        }
                        default -> null;
                    });
        }

        ResultSet resultSet(String sql) {
            boolean isCount = sql.startsWith("SELECT COUNT(*)");
            boolean[] consumed = {false};
            return (ResultSet) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{ResultSet.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "next" -> {
                            boolean hasRow = !consumed[0] && (isCount || duplicateExists);
                            consumed[0] = true;
                            yield hasRow;
                        }
                        case "getInt" -> usage;
                        default -> null;
                    });
        }
    }

    @Test
    void deletingReferencedBrandIsBlockedAndNothingIsDeleted() {
        FakeDb db = new FakeDb();
        db.usage = 3;
        IllegalStateException e = assertThrows(IllegalStateException.class, () -> db.dao().deleteBrand(1));
        assertTrue(e.getMessage().contains("BR-72"));
        assertTrue(e.getMessage().contains("3"));
        assertTrue(db.executedUpdates.isEmpty());
    }

    @Test
    void deletingUnusedTypeExecutesDelete() throws Exception {
        FakeDb db = new FakeDb();
        db.usage = 0;
        db.dao().deleteType(4);
        assertEquals(1, db.executedUpdates.size());
        assertTrue(db.executedUpdates.get(0).startsWith("DELETE FROM CarTypes"));
    }

    @Test
    void deletingReferencedCapacityIsBlocked() {
        FakeDb db = new FakeDb();
        db.usage = 1;
        assertThrows(IllegalStateException.class, () -> db.dao().deleteCapacity(2));
        assertTrue(db.executedUpdates.isEmpty());
    }

    @Test
    void duplicateBrandNameIsRejectedBeforeInsert() {
        FakeDb db = new FakeDb();
        db.duplicateExists = true;
        assertThrows(IllegalArgumentException.class, () -> db.dao().saveBrand(null, "Toyota", "Nhật Bản", null));
        assertTrue(db.executedUpdates.isEmpty());
    }

    @Test
    void newBrandIsInsertedAndExistingBrandIsUpdated() throws Exception {
        FakeDb db = new FakeDb();
        db.dao().saveBrand(null, "Kia", "Hàn Quốc", null);
        db.dao().saveBrand(5, "Kia Motors", "Hàn Quốc", "https://cdn/kia.png");
        assertTrue(db.executedUpdates.get(0).startsWith("INSERT INTO CarBrands"));
        assertTrue(db.executedUpdates.get(1).startsWith("UPDATE CarBrands"));
    }

    @Test
    void updatingMissingRecordReportsNotFound() {
        FakeDb db = new FakeDb();
        db.updateRows = 0;
        assertThrows(IllegalArgumentException.class, () -> db.dao().saveType(99, "MPV", null));
    }

    @Test
    void masterDataInputRules() {
        assertEquals("Sedan", MasterDataRules.requireText("  Sedan ", "Tên", 50));
        assertThrows(IllegalArgumentException.class, () -> MasterDataRules.requireText(" ", "Tên", 50));
        assertThrows(IllegalArgumentException.class, () -> MasterDataRules.requireText("x".repeat(51), "Tên", 50));
        assertNull(MasterDataRules.optionalText("  ", "Mô tả", 255));
        assertEquals(7, MasterDataRules.seatCount("7"));
        assertThrows(IllegalArgumentException.class, () -> MasterDataRules.seatCount("1"));
        assertThrows(IllegalArgumentException.class, () -> MasterDataRules.seatCount("abc"));
        assertNull(MasterDataRules.optionalLogoUrl(""));
        assertEquals("/img/kia.png", MasterDataRules.optionalLogoUrl("/img/kia.png"));
        assertThrows(IllegalArgumentException.class, () -> MasterDataRules.optionalLogoUrl("javascript:alert(1)"));
    }
}
