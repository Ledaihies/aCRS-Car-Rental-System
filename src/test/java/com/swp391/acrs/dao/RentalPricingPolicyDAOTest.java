package com.swp391.acrs.dao;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import static org.junit.jupiter.api.Assertions.*;

/** UC56/UC57: đổi bảng giá giữ lịch sử, chặn ngưng chính sách đang dùng. */
class RentalPricingPolicyDAOTest {

    static class FakeDb {
        boolean modelExists = true;
        boolean policyActive = true;
        boolean duplicateName;
        int modelsUsingPolicy;
        boolean failInsert;
        boolean committed;
        boolean rolledBack;
        final List<String> updates = new ArrayList<>();

        RentalPricingPolicyDAO dao() {
            return new RentalPricingPolicyDAO() {
                @Override
                public Connection getConnection() {
                    return (Connection) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{Connection.class},
                            (p, m, a) -> switch (m.getName()) {
                                case "prepareStatement" -> statement((String) a[0]);
                                case "commit" -> { committed = true; yield null; }
                                case "rollback" -> { rolledBack = true; yield null; }
                                default -> null;
                            });
                }
            };
        }

        PreparedStatement statement(String sql) {
            Map<Integer, Object> params = new TreeMap<>();
            return (PreparedStatement) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{PreparedStatement.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "setString", "setInt", "setObject", "setBigDecimal", "setTimestamp" -> { params.put((Integer) a[0], a[1]); yield null; }
                        case "executeQuery" -> resultSet(sql);
                        case "executeUpdate" -> {
                            if (failInsert && sql.startsWith("INSERT INTO RentalPriceConfigs")) throw new java.sql.SQLException("boom");
                            updates.add(sql + " " + params.values());
                            yield 1;
                        }
                        default -> null;
                    });
        }

        ResultSet resultSet(String sql) {
            boolean has;
            int value = 0;
            if (sql.contains("FROM VehicleModels WITH")) {
                has = modelExists;
            } else if (sql.contains("FROM RentalPolicies WHERE PolicyId = ? AND Status = 'Active'")) {
                has = policyActive;
            } else if (sql.contains("FROM RentalPolicies WHERE PolicyName = ?")) {
                has = duplicateName;
            } else if (sql.contains("COUNT(*) FROM VehicleModels WHERE PolicyId")) {
                has = true;
                value = modelsUsingPolicy;
            } else {
                has = false;
            }
            boolean[] consumed = {false};
            int v = value;
            return (ResultSet) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{ResultSet.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "next" -> { boolean r = has && !consumed[0]; consumed[0] = true; yield r; }
                        case "getInt" -> v;
                        default -> null;
                    });
        }

        int indexOf(String fragment) {
            for (int i = 0; i < updates.size(); i++) if (updates.get(i).contains(fragment)) return i;
            return -1;
        }
    }

    private static final LocalDate TO = LocalDate.now().plusMonths(3);

    @Test
    void savePriceExpiresOldConfigBeforeInsertingNewActiveOne() throws Exception {
        FakeDb db = new FakeDb();
        db.dao().savePrice(4, new BigDecimal("900000"), new BigDecimal("150000"), BigDecimal.ZERO, BigDecimal.ZERO, TO, null);
        int expire = db.indexOf("SET Status = 'Expired'");
        int insert = db.indexOf("INSERT INTO RentalPriceConfigs");
        assertTrue(expire >= 0 && insert > expire, "Bảng giá cũ phải chuyển Expired trước khi thêm bảng mới");
        assertTrue(db.updates.get(insert).contains("900000"));
        assertEquals(-1, db.indexOf("UPDATE VehicleModels SET PolicyId"));
        assertTrue(db.committed);
        assertFalse(db.rolledBack);
    }

    @Test
    void savePriceCanSwitchModelPolicy() throws Exception {
        FakeDb db = new FakeDb();
        db.dao().savePrice(4, new BigDecimal("900000"), new BigDecimal("150000"), BigDecimal.ZERO, BigDecimal.ZERO, TO, 2);
        assertTrue(db.indexOf("UPDATE VehicleModels SET PolicyId") >= 0);
        assertTrue(db.committed);
    }

    @Test
    void savePriceWithInactivePolicyIsRejected() {
        FakeDb db = new FakeDb();
        db.policyActive = false;
        assertThrows(IllegalArgumentException.class, () -> db.dao().savePrice(4, new BigDecimal("900000"),
                new BigDecimal("150000"), BigDecimal.ZERO, BigDecimal.ZERO, TO, 3));
        assertTrue(db.rolledBack);
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void savePriceForUnknownModelIsRejected() {
        FakeDb db = new FakeDb();
        db.modelExists = false;
        assertThrows(IllegalArgumentException.class, () -> db.dao().savePrice(99, new BigDecimal("900000"),
                new BigDecimal("150000"), BigDecimal.ZERO, BigDecimal.ZERO, TO, null));
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void failedInsertRollsBackExpiry() {
        FakeDb db = new FakeDb();
        db.failInsert = true;
        assertThrows(java.sql.SQLException.class, () -> db.dao().savePrice(4, new BigDecimal("900000"),
                new BigDecimal("150000"), BigDecimal.ZERO, BigDecimal.ZERO, TO, null));
        assertTrue(db.rolledBack);
        assertFalse(db.committed);
    }

    @Test
    void duplicatePolicyNameIsRejected() {
        FakeDb db = new FakeDb();
        db.duplicateName = true;
        assertThrows(IllegalArgumentException.class, () -> db.dao().savePolicy(null, "Tiêu chuẩn", 4, 2,
                new BigDecimal("5000000"), new BigDecimal("100000"), "Hủy trước 24h hoàn 100% cọc.", 772));
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void newPolicyIsInsertedAsActiveWithCreator() throws Exception {
        FakeDb db = new FakeDb();
        db.dao().savePolicy(null, "Cuối tuần", 24, 2, new BigDecimal("5000000"), new BigDecimal("100000"),
                "Hủy trước 48h hoàn 100% cọc.", 772);
        assertEquals(1, db.updates.size());
        assertTrue(db.updates.get(0).startsWith("INSERT INTO RentalPolicies"));
        assertTrue(db.updates.get(0).contains("772"));
    }

    @Test
    void cannotDeactivatePolicyInUse() {
        FakeDb db = new FakeDb();
        db.modelsUsingPolicy = 2;
        IllegalStateException e = assertThrows(IllegalStateException.class, () -> db.dao().setPolicyStatus(1, false));
        assertTrue(e.getMessage().contains("2 mẫu xe"));
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void unusedPolicyCanBeDeactivatedAndReactivated() throws Exception {
        FakeDb db = new FakeDb();
        db.dao().setPolicyStatus(3, false);
        assertTrue(db.updates.get(0).contains("Inactive"));
        db.dao().setPolicyStatus(3, true);
        assertTrue(db.updates.get(1).contains("Active"));
    }
}
