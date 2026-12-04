package com.swp391.acrs.dao;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import static org.junit.jupiter.api.Assertions.*;

/**
 * UC53 / BR-63 & BR-78: Unit Test cho logic Xóa mềm (Soft Delete) và Toàn vẹn đội xe (Fleet Integrity Guard).
 */
class VehicleSoftDeleteDAOTest {

    static class FakeDb {
        boolean hasActiveBookingOrMaint = false;
        boolean failUpdate = false;
        final List<String> executedStatements = new ArrayList<>();

        VehicleDAO dao() {
            return new VehicleDAO() {
                @Override
                public Connection getConnection() {
                    return (Connection) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{Connection.class},
                            (p, m, a) -> switch (m.getName()) {
                                case "prepareStatement" -> statement((String) a[0]);
                                case "close" -> null;
                                default -> null;
                            });
                }
            };
        }

        PreparedStatement statement(String sql) {
            Map<Integer, Object> params = new TreeMap<>();
            return (PreparedStatement) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{PreparedStatement.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "setString", "setInt", "setObject", "setBigDecimal" -> {
                            params.put((Integer) a[0], a[1]);
                            yield null;
                        }
                        case "executeQuery" -> resultSet(sql);
                        case "executeUpdate" -> {
                            if (failUpdate) throw new java.sql.SQLException("DB error");
                            executedStatements.add(sql + " " + params.values());
                            yield 1;
                        }
                        case "close" -> null;
                        default -> null;
                    });
        }

        ResultSet resultSet(String sql) {
            return (ResultSet) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{ResultSet.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "next" -> hasActiveBookingOrMaint;
                        case "getInt" -> 1;
                        case "close" -> null;
                        default -> null;
                    });
        }
    }

    @Test
    @DisplayName("BR-78: hasActiveDependencies trả về true khi có booking/bảo dưỡng đang diễn ra")
    void hasActiveDependencies_ReturnsTrueWhenDependenciesExist() {
        FakeDb db = new FakeDb();
        db.hasActiveBookingOrMaint = true;
        VehicleDAO dao = db.dao();

        assertTrue(dao.hasActiveDependencies(10));
    }

    @Test
    @DisplayName("BR-78: hasActiveDependencies trả về false khi xe hoàn toàn rảnh")
    void hasActiveDependencies_ReturnsFalseWhenNoDependencies() {
        FakeDb db = new FakeDb();
        db.hasActiveBookingOrMaint = false;
        VehicleDAO dao = db.dao();

        assertFalse(dao.hasActiveDependencies(10));
    }

    @Test
    @DisplayName("BR-78: softDeleteVehicle ném ngoại lệ chặn thao tác khi xe có ràng buộc hoạt động")
    void softDeleteVehicle_ThrowsExceptionWhenDependenciesExist() {
        FakeDb db = new FakeDb();
        db.hasActiveBookingOrMaint = true;
        VehicleDAO dao = db.dao();

        Exception ex = assertThrows(Exception.class, () -> dao.softDeleteVehicle(15));
        assertTrue(ex.getMessage().contains("BR-78"));
        assertTrue(db.executedStatements.isEmpty(), "Không được phép thực thi UPDATE khi vi phạm BR-78");
    }

    @Test
    @DisplayName("BR-63: softDeleteVehicle cập nhật Status = 'Inactive' khi xe hợp lệ")
    void softDeleteVehicle_UpdatesStatusToInactive() throws Exception {
        FakeDb db = new FakeDb();
        db.hasActiveBookingOrMaint = false;
        VehicleDAO dao = db.dao();

        boolean result = dao.softDeleteVehicle(20);
        assertTrue(result);
        assertEquals(1, db.executedStatements.size());
        assertTrue(db.executedStatements.get(0).contains("UPDATE Vehicles SET VehicleStatus = 'Inactive' WHERE VehicleId = ?"));
        assertTrue(db.executedStatements.get(0).contains("20"));
    }

    @Test
    @DisplayName("UC53: reactivateVehicle cập nhật Status = 'Available' cho xe Inactive")
    void reactivateVehicle_UpdatesStatusToAvailable() throws Exception {
        FakeDb db = new FakeDb();
        VehicleDAO dao = db.dao();

        boolean result = dao.reactivateVehicle(25);
        assertTrue(result);
        assertEquals(1, db.executedStatements.size());
        assertTrue(db.executedStatements.get(0).contains("UPDATE Vehicles SET VehicleStatus = 'Available' WHERE VehicleId = ? AND VehicleStatus = 'Inactive'"));
        assertTrue(db.executedStatements.get(0).contains("25"));
    }

    @Test
    @DisplayName("BR-63: deleteVehicle định tuyến sang softDeleteVehicle, không xóa cứng CSDL")
    void deleteVehicle_CallsSoftDelete() throws Exception {
        FakeDb db = new FakeDb();
        db.hasActiveBookingOrMaint = false;
        VehicleDAO dao = db.dao();

        boolean result = dao.deleteVehicle(30);
        assertTrue(result);
        assertEquals(1, db.executedStatements.size());
        assertFalse(db.executedStatements.get(0).startsWith("DELETE FROM Vehicles"), "Không được chạy lệnh DELETE vật lý!");
        assertTrue(db.executedStatements.get(0).contains("UPDATE Vehicles SET VehicleStatus = 'Inactive'"));
    }
}

