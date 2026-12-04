package com.swp391.acrs.dao;

import com.swp391.acrs.model.HandoverPhotos;
import com.swp391.acrs.model.HandoverSubmission;
import org.junit.jupiter.api.Test;
import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** Giao xe khi staff đổi sang biển số khác cùng model, kiểm tra trùng lịch và lưu hồ sơ ảnh. */
class HandoverReassignmentTest {
    static class Database {
        boolean committed, rolledBack, staffActive=true, scheduleConflict;
        String bookedVehicleStatus="Reserved";
        int evidenceRowsUpdated=1;
        Map<String,Object> target=new HashMap<>(Map.of("ModelId",5,"ParkingLocation","Lot-A","VehicleStatus","Available","CurrentOdo",120));
        boolean targetExists=true;
        final List<String> writes=new ArrayList<>();
        final Map<String,List<Object>> bound=new LinkedHashMap<>();

        Connection connection() {
            return (Connection)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{Connection.class},(p,m,a)-> {
                switch(m.getName()) {
                    case "prepareStatement": return statement(((String)a[0]).strip());
                    case "commit": committed=true; return null;
                    case "rollback": rolledBack=true; return null;
                    default: return null;
                }
            });
        }
        PreparedStatement statement(String sql) {
            List<Object> args=new ArrayList<>(); bound.put(sql,args);
            return (PreparedStatement)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{PreparedStatement.class},(p,m,a)-> {
                switch(m.getName()) {
                    case "setInt": case "setString": case "setTimestamp": args.add(a[1]); return null;
                    case "executeQuery": return query(sql);
                    case "executeUpdate":
                        writes.add(sql);
                        return sql.startsWith("UPDATE RentalContractEvidences") ? evidenceRowsUpdated : 1;
                    case "getGeneratedKeys": return result(true,Map.of());
                    default: return null;
                }
            });
        }
        ResultSet query(String sql) {
            if(sql.startsWith("SELECT 1 FROM Users")) return result(staffActive,Map.of());
            if(sql.startsWith("SELECT 1 FROM Bookings WHERE VehicleId")) return result(scheduleConflict,Map.of());
            if(sql.startsWith("SELECT ModelId,ParkingLocation")) return result(targetExists,target);
            Map<String,Object> booking=new HashMap<>();
            booking.put("BookingStatus","Confirmed"); booking.put("PickupLocation","A"); booking.put("VehicleId",2);
            booking.put("TotalAmount",BigDecimal.TEN); booking.put("DepositAmount",BigDecimal.TEN);
            booking.put("RentalPaid",BigDecimal.TEN); booking.put("DepositPaid",BigDecimal.TEN);
            booking.put("PickupDateTime",Timestamp.valueOf("2026-10-05 09:00:00")); booking.put("ReturnDateTime",Timestamp.valueOf("2026-10-07 09:00:00"));
            booking.put("ModelId",5); booking.put("ParkingLocation","Lot-A"); booking.put("VehicleStatus",bookedVehicleStatus); booking.put("CurrentOdo",100);
            return result(true,booking);
        }
        ResultSet result(boolean exists,Map<String,Object> row) {
            int[] index={0};
            return (ResultSet)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(p,m,a)-> {
                if(m.getName().equals("next")) return exists&&index[0]++==0;
                if(m.getName().equals("getInt")&&a[0] instanceof Integer) return 7; // khóa sinh tự động
                if(m.getName().startsWith("get")) return row.get(a[0]);
                return null;
            });
        }
        InspectionReportDAO dao() { return new InspectionReportDAO() { @Override public Connection getConnection() { return connection(); } }; }
        long writes(String prefix) { return writes.stream().filter(w->w.startsWith(prefix)).count(); }
        List<Object> args(String prefix) {
            return bound.entrySet().stream().filter(e->e.getKey().startsWith(prefix)).findFirst().orElseThrow().getValue();
        }
    }

    static HandoverSubmission toVehicle(int vehicleId,int odo) {
        return new HandoverSubmission(1,3,vehicleId,odo,80,true,true,true,true,true,true," trầy cản trước ");
    }
    static HandoverPhotos photos() {
        Map<String,String> vehicle=new HashMap<>();
        for(String angle:HandoverPhotos.VEHICLE_ANGLES) vehicle.put(angle,"handover/1/"+angle+".jpg");
        return new HandoverPhotos("handover/1/cccd.jpg", "handover/1/gplx.jpg", "d.jpg", "k.jpg", "s.png", vehicle);
    }
    static void assertRejected(Database db,HandoverSubmission s,String message) {
        IllegalArgumentException e=assertThrows(IllegalArgumentException.class,()->db.dao().completeHandover(s,Set.of("A"),false));
        assertTrue(e.getMessage().contains(message),e.getMessage());
        assertTrue(db.writes.isEmpty()); assertTrue(db.rolledBack); assertFalse(db.committed);
    }

    @Test void reassignsToAnotherVehicleAndReleasesReservedOne() throws Exception {
        Database db=new Database();
        assertEquals(7,db.dao().completeHandover(toVehicle(4,150),Set.of("A"),false));
        assertTrue(db.committed);
        assertEquals(List.of(4,1),db.args("UPDATE Bookings SET VehicleId"));
        assertEquals(List.of(2),db.args("UPDATE Vehicles SET VehicleStatus='Available'"));
        assertEquals(List.of(150,80,4),db.args("UPDATE Vehicles SET VehicleStatus='Rented'"));
        assertEquals(4,db.args("INSERT INTO InspectionReports").get(1)); // biên bản ghi cho xe thực tế giao
        assertEquals("trầy cản trước",db.args("INSERT INTO InspectionReports").get(7));
    }
    @Test void signatureAndContractAreAttachedToNewInspectionOfActualVehicle() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(toVehicle(4,150),photos(),Set.of("A"),false);
        List<Object> report=db.args("INSERT INTO InspectionReports");
        assertEquals(4,report.get(1)); assertEquals("s.png",report.get(8)); // chữ ký thuộc biên bản của xe mới, không dùng lại biên bản xe cũ
        assertEquals(List.of("handover/1/cccd.jpg","handover/1/gplx.jpg","d.jpg","k.jpg",3,1),db.args("UPDATE RentalContractEvidences"));
    }
    @Test void conflictCheckIncludesActivePaymentHolds() {
        Database db=new Database(); db.scheduleConflict=true;
        assertRejected(db,toVehicle(4,150),"trùng lịch");
        String sql=db.bound.keySet().stream().filter(s->s.startsWith("SELECT 1 FROM Bookings WHERE VehicleId")).findFirst().orElseThrow();
        assertTrue(sql.contains("PendingPayment") && sql.contains("PaymentHoldExpiresAt>SYSDATETIME()"));
    }
    @Test void availableBookedVehicleIsNotReleasedOnReassign() throws Exception {
        Database db=new Database(); db.bookedVehicleStatus="Available";
        db.dao().completeHandover(toVehicle(4,150),Set.of("A"),false);
        assertEquals(0,db.writes("UPDATE Vehicles SET VehicleStatus='Available'"));
        assertEquals(1,db.writes("UPDATE Bookings SET VehicleId"));
    }
    @Test void sameVehicleDoesNotReassign() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(toVehicle(2,100),Set.of("A"),false);
        assertEquals(0,db.writes("UPDATE Bookings SET VehicleId"));
        assertEquals(0,db.writes("UPDATE Vehicles SET VehicleStatus='Available'"));
        assertTrue(db.committed);
    }
    @Test void allLocationsBypassesScopeCheck() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(toVehicle(2,100),Set.of(),true);
        assertTrue(db.committed);
    }
    @Test void rejectsUnknownTargetVehicle() {
        Database db=new Database(); db.targetExists=false;
        assertRejected(db,toVehicle(4,150),"không tồn tại");
    }
    @Test void rejectsTargetOfDifferentModel() {
        Database db=new Database(); db.target.put("ModelId",6);
        assertRejected(db,toVehicle(4,150),"cùng loại");
    }
    @Test void rejectsTargetInAnotherLot() {
        Database db=new Database(); db.target.put("ParkingLocation","Lot-B");
        assertRejected(db,toVehicle(4,150),"cùng bãi");
    }
    @Test void rejectsTargetNotAvailable() {
        Database db=new Database(); db.target.put("VehicleStatus","Reserved");
        assertRejected(db,toVehicle(4,150),"không còn sẵn sàng");
    }
    @Test void rejectsOdoBelowTargetVehicle() {
        assertRejected(new Database(),toVehicle(4,119),"Số Km");
    }
    @Test void rejectsScheduleConflict() {
        Database db=new Database(); db.scheduleConflict=true;
        assertRejected(db,toVehicle(4,150),"trùng lịch");
        List<Object> args=db.args("SELECT 1 FROM Bookings WHERE VehicleId");
        assertEquals(4,args.get(0)); assertEquals(1,args.get(1)); // kiểm tra trên xe thực tế giao, trừ chính booking này
    }
    @Test void rejectsInactiveStaff() {
        Database db=new Database(); db.staffActive=false;
        assertRejected(db,toVehicle(2,100),"Staff");
    }
    @Test void insertsContractEvidenceWhenNoRowExists() throws Exception {
        Database db=new Database(); db.evidenceRowsUpdated=0;
        db.dao().completeHandover(toVehicle(2,100),photos(),Set.of("A"),false);
        assertEquals(1,db.writes("INSERT INTO RentalContractEvidences"));
        assertEquals(List.of(1,3,"handover/1/cccd.jpg","handover/1/gplx.jpg","d.jpg","k.jpg"),db.args("INSERT INTO RentalContractEvidences"));
        assertTrue(db.committed);
    }
    @Test void updatesExistingContractEvidenceWithoutInsert() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(toVehicle(2,100),photos(),Set.of("A"),false);
        assertEquals(0,db.writes("INSERT INTO RentalContractEvidences"));
        assertEquals(List.of("handover/1/cccd.jpg","handover/1/gplx.jpg","d.jpg","k.jpg",3,1),db.args("UPDATE RentalContractEvidences"));
    }
    @Test void vehiclePhotosAreLinkedToNewInspection() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(toVehicle(2,100),photos(),Set.of("A"),false);
        List<Object> args=db.args("INSERT INTO InspectionImages"); // cùng một PreparedStatement cho 7 ảnh
        assertEquals(28,args.size());
        for(int i=0;i<7;i++) {
            String angle=HandoverPhotos.VEHICLE_ANGLES.get(i);
            assertEquals(List.of(7,angle,"handover/1/"+angle+".jpg","Ảnh giao xe"),args.subList(i*4,i*4+4));
        }
    }
}
