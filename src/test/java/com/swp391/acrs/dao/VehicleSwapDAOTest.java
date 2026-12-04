package com.swp391.acrs.dao;

import com.swp391.acrs.model.VehicleSwapReason;
import org.junit.jupiter.api.Test;
import java.lang.reflect.Proxy;
import java.sql.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** UC30 - Đổi xe tại bãi: cùng model/bãi, xe cũ đổi trạng thái theo lý do, lỗi ở bất kỳ bước nào thì hoàn tác toàn bộ. */
class VehicleSwapDAOTest {
    static class Database {
        boolean committed, rolledBack, staffActive=true, scheduleConflict, newVehicleExists=true;
        String bookingStatus="Confirmed", oldStatus="Reserved";
        int currentVehicle=2, reserveRows=1, auditRows=1;
        Map<String,Object> target=new HashMap<>(Map.of("ModelId",5,"ParkingLocation","Lot-A","VehicleStatus","Available","LicensePlate","51A-999.99"));
        final List<String> writes=new ArrayList<>();
        final Map<String,List<Object>> bound=new LinkedHashMap<>();

        Connection connection() {
            return (Connection)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{Connection.class},(p,m,a)-> switch(m.getName()) {
                case "prepareStatement" -> statement(((String)a[0]).strip());
                case "commit" -> { committed=true; yield null; }
                case "rollback" -> { rolledBack=true; yield null; }
                default -> null;
            });
        }
        PreparedStatement statement(String sql) {
            List<Object> args=new ArrayList<>(); bound.put(sql,args);
            return (PreparedStatement)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{PreparedStatement.class},(p,m,a)-> switch(m.getName()) {
                case "setInt", "setString", "setTimestamp" -> { args.add(a[1]); yield null; }
                case "executeQuery" -> query(sql);
                case "executeUpdate" -> {
                    writes.add(sql);
                    if(sql.startsWith("UPDATE Vehicles SET VehicleStatus='Reserved'")) yield reserveRows;
                    if(sql.startsWith("INSERT INTO AuditLogs")) yield auditRows;
                    yield 1;
                }
                default -> null;
            });
        }
        ResultSet query(String sql) {
            if(sql.startsWith("SELECT 1 FROM Users")) return result(staffActive,Map.of());
            if(sql.startsWith("SELECT 1 FROM Bookings WHERE VehicleId")) return result(scheduleConflict,Map.of());
            if(sql.startsWith("SELECT ModelId,ParkingLocation")) return result(newVehicleExists,target);
            Map<String,Object> booking=new HashMap<>();
            booking.put("BookingStatus",bookingStatus); booking.put("PickupLocation","A"); booking.put("VehicleId",currentVehicle);
            booking.put("PickupDateTime",Timestamp.valueOf("2026-11-05 09:00:00")); booking.put("ReturnDateTime",Timestamp.valueOf("2026-11-07 09:00:00"));
            booking.put("ModelId",5); booking.put("ParkingLocation","Lot-A"); booking.put("VehicleStatus",oldStatus); booking.put("LicensePlate","51A-111.11");
            return result(true,booking);
        }
        ResultSet result(boolean exists,Map<String,Object> row) {
            int[] index={0};
            return (ResultSet)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(p,m,a)-> {
                if(m.getName().equals("next")) return exists&&index[0]++==0;
                if(m.getName().startsWith("get")) return row.get(a[0]);
                return null;
            });
        }
        VehicleSwapDAO dao() { return new VehicleSwapDAO() { @Override public Connection getConnection() { return connection(); } }; }
        List<Object> args(String prefix) {
            return bound.entrySet().stream().filter(e->e.getKey().startsWith(prefix)).findFirst().orElseThrow().getValue();
        }
        boolean wrote(String prefix) { return writes.stream().anyMatch(w->w.startsWith(prefix)); }
    }

    static void swap(Database db,VehicleSwapReason reason) throws Exception {
        db.dao().swap(1,3,2,4,reason,Set.of("A"),false,"127.0.0.1");
    }
    static void assertRejected(Database db,String message) {
        Exception e=assertThrows(Exception.class,()->swap(db,VehicleSwapReason.VEHICLE_ISSUE));
        assertTrue(e.getMessage().contains(message),e.getMessage());
        assertTrue(db.writes.isEmpty()); assertTrue(db.rolledBack); assertFalse(db.committed);
    }

    @Test void vehicleIssueMovesOldCarToMaintenanceAndReservesNewOne() throws Exception {
        Database db=new Database();
        swap(db,VehicleSwapReason.VEHICLE_ISSUE);
        assertTrue(db.committed); assertFalse(db.rolledBack);
        assertEquals(List.of(4,1,2),db.args("UPDATE Bookings SET VehicleId"));
        assertEquals(List.of(2),db.args("UPDATE Vehicles SET VehicleStatus='Maintenance'"));
        assertEquals(List.of(4),db.args("UPDATE Vehicles SET VehicleStatus='Reserved'"));
        List<Object> audit=db.args("INSERT INTO AuditLogs");
        assertEquals(3,audit.get(0)); assertEquals("Đổi xe 51A-111.11 -> 51A-999.99 (Xe gặp sự cố)",audit.get(1)); assertEquals(1,audit.get(2));
    }
    @Test void customerRefusalReleasesOldCar() throws Exception {
        Database db=new Database();
        swap(db,VehicleSwapReason.CUSTOMER_REFUSED);
        assertTrue(db.committed);
        assertEquals(List.of(2),db.args("UPDATE Vehicles SET VehicleStatus='Available'"));
        assertFalse(db.wrote("UPDATE Vehicles SET VehicleStatus='Maintenance'"));
    }
    @Test void oldCarNotReservedDoesNotReserveNewCar() throws Exception {
        Database db=new Database(); db.oldStatus="Available";
        swap(db,VehicleSwapReason.CUSTOMER_REFUSED);
        assertTrue(db.committed); assertFalse(db.wrote("UPDATE Vehicles SET VehicleStatus='Reserved'"));
    }
    @Test void onlySameModelSameLotAvailableCar() {
        Database model=new Database(); model.target.put("ModelId",6); assertRejected(model,"cùng loại");
        Database lot=new Database(); lot.target.put("ParkingLocation","Lot-B"); assertRejected(lot,"cùng bãi");
        Database busy=new Database(); busy.target.put("VehicleStatus","Maintenance"); assertRejected(busy,"không còn sẵn sàng");
        Database missing=new Database(); missing.newVehicleExists=false; assertRejected(missing,"không tồn tại");
    }
    @Test void inspectionDuringRentalIsRejected() {
        Database db=new Database(); db.target.put("InspectionDate",java.sql.Date.valueOf("2026-11-06"));
        assertRejected(db,"đăng kiểm");
    }
    @Test void scheduleConflictIsRejected() {
        Database db=new Database(); db.scheduleConflict=true; assertRejected(db,"trùng lịch");
    }
    @Test void onlyConfirmedBookingNotYetHandedOver() {
        Database db=new Database(); db.bookingStatus="InProgress"; assertRejected(db,"Confirmed");
    }
    @Test void staleFormIsRejected() {
        Database db=new Database(); db.currentVehicle=9; assertRejected(db,"vừa được đổi xe");
    }
    @Test void outOfScopeAndInactiveStaffAreRejected() {
        Database inactive=new Database(); inactive.staffActive=false; assertRejected(inactive,"không còn hoạt động");
        Database db=new Database();
        assertThrows(SecurityException.class,()->db.dao().swap(1,3,2,4,VehicleSwapReason.VEHICLE_ISSUE,Set.of("B"),false,null));
        assertTrue(db.writes.isEmpty()); assertTrue(db.rolledBack);
    }
    @Test void failureAfterWritesRollsBackEverything() {
        Database reserve=new Database(); reserve.reserveRows=0;
        assertThrows(SQLException.class,()->swap(reserve,VehicleSwapReason.VEHICLE_ISSUE));
        assertTrue(reserve.rolledBack); assertFalse(reserve.committed);
        Database audit=new Database(); audit.auditRows=0;
        assertThrows(SQLException.class,()->swap(audit,VehicleSwapReason.VEHICLE_ISSUE));
        assertTrue(audit.rolledBack); assertFalse(audit.committed);
    }
    @Test void sameVehicleOrMissingReasonIsRejectedBeforeDatabase() {
        Database db=new Database();
        assertThrows(IllegalArgumentException.class,()->db.dao().swap(1,3,2,2,VehicleSwapReason.VEHICLE_ISSUE,Set.of("A"),false,null));
        assertThrows(IllegalArgumentException.class,()->db.dao().swap(1,3,2,4,null,Set.of("A"),false,null));
        assertTrue(db.bound.isEmpty());
        assertThrows(IllegalArgumentException.class,()->VehicleSwapReason.parse("OTHER"));
        assertThrows(IllegalArgumentException.class,()->VehicleSwapReason.parse(" "));
        assertEquals(VehicleSwapReason.CUSTOMER_REFUSED,VehicleSwapReason.parse(" CUSTOMER_REFUSED "));
    }
    @Test void auditActionFitsColumn() {
        assertTrue(VehicleSwapDAO.auditAction("X".repeat(60),"Y".repeat(60),VehicleSwapReason.VEHICLE_ISSUE).length()<=100);
    }
}
