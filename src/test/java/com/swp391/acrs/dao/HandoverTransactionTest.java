package com.swp391.acrs.dao;

import com.swp391.acrs.model.HandoverPhotos;
import com.swp391.acrs.model.HandoverSubmission;
import org.junit.jupiter.api.Test;
import java.lang.reflect.Proxy;
import java.sql.*;
import java.math.BigDecimal;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;

/** JDBC doubles exercise transaction control without changing a real database. */
class HandoverTransactionTest {
    static class Database {
        boolean committed, rolledBack, failBookingUpdate, unpaid, notFound;
        String status="Confirmed", vehicleStatus="Reserved";
        BigDecimal depositPaid=BigDecimal.TEN;
        List<String> writes=new ArrayList<>();
        Connection connection() {
            return (Connection) Proxy.newProxyInstance(getClass().getClassLoader(), new Class[]{Connection.class}, (p,m,a)-> {
                switch(m.getName()) {
                    case "prepareStatement": return statement((String)a[0]);
                    case "commit": committed=true; return null;
                    case "rollback": rolledBack=true; return null;
                    default: return null;
                }
            });
        }
        PreparedStatement statement(String sql) {
            return (PreparedStatement) Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{PreparedStatement.class},(p,m,a)-> {
                switch(m.getName()) {
                    case "executeQuery": return rows(sql);
                    case "executeUpdate":
                        writes.add(sql.strip());
                        if(failBookingUpdate && sql.strip().startsWith("UPDATE Bookings SET BookingStatus")) throw new SQLException("Simulated failure");
                        return 1;
                    case "getGeneratedKeys": return keys();
                    default: return null;
                }
            });
        }
        ResultSet keys() {
            boolean[] first={true};
            return (ResultSet) Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(p,m,a)-> {
                if(m.getName().equals("next")) return first[0] && !(first[0]=false);
                if(m.getName().equals("getInt")) return 7;
                return null;
            });
        }
        ResultSet rows(String sql) {
            boolean exists=true;
            if(sql.contains("FROM Bookings b")) exists=!notFound;
            if(sql.contains("SELECT 1 FROM Bookings WHERE VehicleId")) exists=false; // không trùng lịch
            Map<String,Object> row=new HashMap<>();
            row.put("PickupLocation","A");row.put("BookingStatus",status);row.put("VehicleId",2);
            row.put("RentalPaid",unpaid?BigDecimal.ZERO:BigDecimal.TEN);row.put("TotalAmount",BigDecimal.TEN);
            row.put("DepositPaid",depositPaid);row.put("DepositAmount",BigDecimal.TEN);
            row.put("PickupDateTime",Timestamp.valueOf("2026-09-28 10:00:00"));row.put("ReturnDateTime",Timestamp.valueOf("2026-09-29 10:00:00"));
            row.put("ModelId",5);row.put("ParkingLocation","Lot-A");row.put("VehicleStatus",vehicleStatus);row.put("CurrentOdo",100);
            boolean available=exists;int[] index={0};
            return (ResultSet) Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(p,m,a)-> {
                if(m.getName().equals("next")) return available && index[0]++==0;
                if(m.getName().startsWith("get")) return row.get(a[0]);
                return null;
            });
        }
        InspectionReportDAO dao() { return new InspectionReportDAO() { @Override public Connection getConnection() { return connection(); } }; }
        long writesStartingWith(String prefix) { return writes.stream().filter(w->w.startsWith(prefix)).count(); }
    }

    static HandoverSubmission submission() { return submission(150); }
    static HandoverSubmission submission(int odo) {
        return new HandoverSubmission(1,3,2,odo,80,true,true,true,true,true,true,"");
    }

    @Test void createsInspectionThenActivatesBooking() throws Exception {
        Database db=new Database();
        assertEquals(7,db.dao().completeHandover(submission(),Set.of("A"),false));
        assertTrue(db.committed);assertFalse(db.rolledBack);
        assertEquals(1,db.writesStartingWith("INSERT INTO InspectionReports"));
        assertEquals(1,db.writesStartingWith("UPDATE Vehicles SET VehicleStatus='Rented'"));
        assertTrue(db.writes.get(db.writes.size()-1).startsWith("UPDATE Bookings SET BookingStatus='InProgress'"));
    }
    @Test void rejectsBookingNotFoundOrOutOfScope() {
        Database missing=new Database();missing.notFound=true;
        assertThrows(IllegalArgumentException.class,()->missing.dao().completeHandover(submission(),Set.of("A"),false));
        assertTrue(missing.writes.isEmpty());assertTrue(missing.rolledBack);
        Database scope=new Database();
        assertThrows(IllegalArgumentException.class,()->scope.dao().completeHandover(submission(),Set.of("B"),false));
        assertTrue(scope.writes.isEmpty());
    }
    @Test void rejectsUnpaidOrNotConfirmed() {
        Database unpaid=new Database();unpaid.unpaid=true;
        assertThrows(IllegalArgumentException.class,()->unpaid.dao().completeHandover(submission(),Set.of("A"),false));
        Database wrongStatus=new Database();wrongStatus.status="InProgress";
        assertThrows(IllegalArgumentException.class,()->wrongStatus.dao().completeHandover(submission(),Set.of("A"),false));
        assertTrue(unpaid.writes.isEmpty()&&wrongStatus.writes.isEmpty());
    }
    @Test void rejectsVehicleNotReadyOrOdoTooLow() {
        Database busy=new Database();busy.vehicleStatus="Maintenance";
        assertThrows(IllegalArgumentException.class,()->busy.dao().completeHandover(submission(),Set.of("A"),false));
        Database lowOdo=new Database();
        assertThrows(IllegalArgumentException.class,()->lowOdo.dao().completeHandover(submission(50),Set.of("A"),false));
        assertTrue(busy.writes.isEmpty()&&lowOdo.writes.isEmpty());
    }
    @Test void rejectsInvalidSubmissionBeforeOpeningTransaction() {
        Database db=new Database();
        HandoverSubmission bad=new HandoverSubmission(1,3,2,150,80,false,true,true,true,true,true,"");
        assertThrows(IllegalArgumentException.class,()->db.dao().completeHandover(bad,Set.of("A"),false));
        assertTrue(db.writes.isEmpty());assertFalse(db.committed);
    }
    @Test void rollsBackWhenFinalWriteFails() {
        Database db=new Database();db.failBookingUpdate=true;
        assertThrows(SQLException.class,()->db.dao().completeHandover(submission(),Set.of("A"),false));
        assertTrue(db.rolledBack);assertFalse(db.committed);
    }
    @Test void recordsVietQRDepositShortfallOnceInsideTransaction() throws Exception {
        Database db=new Database(); db.depositPaid=new BigDecimal("4");
        db.dao().completeHandover(submission(),Set.of("A"),false);
        assertTrue(db.committed);
        assertEquals(1,db.writesStartingWith("INSERT INTO PaymentTransactions"));
        assertEquals("VQR-DEP-1",InspectionReportDAO.depositRef(1));
    }
    @Test void noDepositRecordWhenAlreadyCovered() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(submission(),Set.of("A"),false);
        assertEquals(0,db.writesStartingWith("INSERT INTO PaymentTransactions"));
    }
    @Test void secondSubmitAfterActivationCreatesNothing() {
        Database db=new Database(); db.status="InProgress"; db.depositPaid=BigDecimal.ZERO;
        assertThrows(IllegalArgumentException.class,()->db.dao().completeHandover(submission(),Set.of("A"),false));
        assertTrue(db.writes.isEmpty()); // không biên bản, không thu cọc trùng
    }
    static HandoverPhotos photos() {
        Map<String,String> vehicle=new HashMap<>();
        for(String angle:HandoverPhotos.VEHICLE_ANGLES) vehicle.put(angle,"uploads/handovers/"+angle+".jpg");
        return new HandoverPhotos("uploads/handovers/cccd.jpg", "uploads/handovers/gplx.jpg", "d.jpg", "k.jpg", "s.png", vehicle);
    }
    @Test void savesPhotosInsideHandoverTransaction() throws Exception {
        Database db=new Database();
        db.dao().completeHandover(submission(),photos(),Set.of("A"),false);
        assertTrue(db.committed);
        assertEquals(7,db.writesStartingWith("INSERT INTO InspectionImages"));
        assertEquals(1,db.writesStartingWith("UPDATE RentalContractEvidences"));
    }
    @Test void rejectsMissingPhotosBeforeOpeningTransaction() {
        Database db=new Database();
        HandoverPhotos noCccd=new HandoverPhotos(null, "g.jpg", "d.jpg", "k.jpg", "s.png", photos().vehicleImages());
        assertThrows(IllegalArgumentException.class,()->db.dao().completeHandover(submission(),noCccd,Set.of("A"),false));
        HandoverPhotos noInterior=new HandoverPhotos("c.jpg", "g.jpg", "d.jpg", "k.jpg", "s.png", Map.of("Front","f.jpg"));
        assertThrows(IllegalArgumentException.class,()->db.dao().completeHandover(submission(),noInterior,Set.of("A"),false));
        assertTrue(db.writes.isEmpty());assertFalse(db.committed);
    }
}
