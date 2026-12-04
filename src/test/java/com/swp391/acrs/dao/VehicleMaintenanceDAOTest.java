package com.swp391.acrs.dao;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

/** Iter2: luồng đổi trạng thái xe khi bảo dưỡng (Scheduled -> InProgress -> Completed, BR-64). */
class VehicleMaintenanceDAOTest {

    /** CSDL giả: định tuyến theo câu SQL, ghi lại các câu UPDATE/INSERT cùng tham số. */
    static class FakeDb {
        String vehicleStatus = "Available";
        int currentOdo = 15000;
        String jobStatus = "Scheduled";
        int jobOdo = 14000;
        int jobNextDue = 19000;
        boolean activeContract;
        boolean otherInProgress;
        boolean openJob;
        Integer lastDue;
        int upcoming;
        boolean committed;
        boolean rolledBack;
        final List<String> updates = new ArrayList<>();

        VehicleMaintenanceDAO dao() {
            return new VehicleMaintenanceDAO() {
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
            Map<Integer, Object> params = new HashMap<>();
            return (PreparedStatement) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{PreparedStatement.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "setString", "setInt", "setObject", "setBigDecimal", "setDate" -> { params.put((Integer) a[0], a[1]); yield null; }
                        case "executeQuery" -> resultSet(sql);
                        case "executeUpdate" -> { updates.add(sql + " " + params.values()); yield 1; }
                        default -> null;
                    });
        }

        ResultSet resultSet(String sql) {
            Map<String, Object> row = new HashMap<>();
            boolean has;
            if (sql.contains("FROM Vehicles WITH")) {
                has = true;
                row.put("CurrentOdo", currentOdo);
                row.put("VehicleStatus", vehicleStatus);
            } else if (sql.contains("FROM VehicleMaintenances WITH")) {
                has = true;
                row.put("VehicleId", 7);
                row.put("Status", jobStatus);
                row.put("OdoAtService", jobOdo);
                row.put("NextDueOdo", jobNextDue);
            } else if (sql.contains("BookingStatus = 'InProgress'")) {
                has = activeContract;
            } else if (sql.contains("COUNT(*) FROM Bookings")) {
                has = true;
                row.put("1", upcoming);
            } else if (sql.contains("SELECT TOP 1 NextDueOdo")) {
                has = lastDue != null;
                row.put("1", lastDue);
            } else if (sql.contains("MaintenanceId <> ?")) {
                has = otherInProgress;
            } else if (sql.contains("Status IN ('Scheduled', 'InProgress')")) {
                has = openJob;
            } else {
                has = false;
            }
            boolean[] consumed = {false};
            return (ResultSet) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{ResultSet.class},
                    (p, m, a) -> switch (m.getName()) {
                        case "next" -> { boolean r = has && !consumed[0]; consumed[0] = true; yield r; }
                        case "getInt" -> { Object v = a[0] instanceof Integer i ? row.get(String.valueOf(i)) : row.get(a[0]); yield v == null ? 0 : v; }
                        case "getString" -> row.get(a[0]);
                        default -> null;
                    });
        }

        boolean updated(String fragment, String value) {
            return updates.stream().anyMatch(u -> u.contains(fragment) && u.contains(value));
        }
    }

    @Test
    void cannotStartMaintenanceOnRentedVehicle() {
        FakeDb db = new FakeDb();
        db.vehicleStatus = "Rented";
        IllegalStateException e = assertThrows(IllegalStateException.class, () -> db.dao().start(1));
        assertTrue(e.getMessage().contains("BR-64"));
        assertTrue(db.rolledBack);
        assertFalse(db.committed);
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void cannotStartWhenBookingInProgress() {
        FakeDb db = new FakeDb();
        db.activeContract = true;
        assertThrows(IllegalStateException.class, () -> db.dao().start(1));
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void startMovesJobToInProgressAndVehicleToMaintenance() throws Exception {
        FakeDb db = new FakeDb();
        db.upcoming = 2;
        assertEquals(2, db.dao().start(1));
        assertTrue(db.committed);
        assertTrue(db.updated("SET Status = 'InProgress'", "20000"), "Mốc kế tiếp = ODO hiện tại + chu kỳ 5000");
        assertTrue(db.updated("UPDATE Vehicles SET VehicleStatus", "Maintenance"));
    }

    @Test
    void onlyScheduledJobCanBeStarted() {
        FakeDb db = new FakeDb();
        db.jobStatus = "Completed";
        assertThrows(IllegalStateException.class, () -> db.dao().start(1));
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void completingLastJobReleasesVehicle() throws Exception {
        FakeDb db = new FakeDb();
        db.jobStatus = "InProgress";
        db.vehicleStatus = "Maintenance";
        assertTrue(db.dao().complete(1, 15050, new BigDecimal("850000"), LocalDate.now(), 20050));
        assertTrue(db.committed);
        assertTrue(db.updated("SET Status = 'Completed'", "850000"));
        assertTrue(db.updated("UPDATE Vehicles SET CurrentOdo", "15050"));
        assertTrue(db.updated("UPDATE Vehicles SET VehicleStatus", "Available"));
    }

    @Test
    void vehicleStaysInMaintenanceWhileAnotherJobIsOpen() throws Exception {
        FakeDb db = new FakeDb();
        db.jobStatus = "InProgress";
        db.vehicleStatus = "Maintenance";
        db.otherInProgress = true;
        assertFalse(db.dao().complete(1, 15000, BigDecimal.ZERO, LocalDate.now(), 20000));
        assertFalse(db.updated("UPDATE Vehicles SET VehicleStatus", "Available"));
    }

    @Test
    void completionWithLowerOdoIsRolledBack() {
        FakeDb db = new FakeDb();
        db.jobStatus = "InProgress";
        db.vehicleStatus = "Maintenance";
        assertThrows(IllegalArgumentException.class,
                () -> db.dao().complete(1, 14000, BigDecimal.ZERO, LocalDate.now(), 19000));
        assertTrue(db.rolledBack);
        assertTrue(db.updates.isEmpty());
    }

    @Test
    void urgentJobStartsImmediatelyAndKeepsPeriodicMilestone() throws Exception {
        FakeDb db = new FakeDb();
        db.lastDue = 17000;
        db.dao().startUrgent(7, "Đột xuất: Thay lốp");
        assertTrue(db.updated("INSERT INTO VehicleMaintenances", "InProgress"));
        assertTrue(db.updated("INSERT INTO VehicleMaintenances", "17000"));
        assertTrue(db.updated("UPDATE Vehicles SET VehicleStatus", "Maintenance"));
        assertTrue(db.committed);
    }

    @Test
    void cannotScheduleWhenVehicleAlreadyHasOpenJob() {
        FakeDb db = new FakeDb();
        db.openJob = true;
        assertThrows(IllegalStateException.class,
                () -> db.dao().schedule(7, "Định kỳ: Thay dầu", LocalDate.now(), 5000));
        assertTrue(db.updates.isEmpty());
    }
}
