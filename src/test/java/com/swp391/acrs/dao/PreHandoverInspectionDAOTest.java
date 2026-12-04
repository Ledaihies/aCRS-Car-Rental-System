package com.swp391.acrs.dao;
import com.swp391.acrs.model.PreHandoverChecklist;
import org.junit.jupiter.api.Test;
import java.lang.reflect.Proxy;
import java.sql.*;
import java.math.BigDecimal;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;
class PreHandoverInspectionDAOTest {
 static class Database {
  boolean committed,rolledBack,failInsert,duplicate,unpaid;String status="Confirmed";List<String>writes=new ArrayList<>();
  Connection connection(){return(Connection)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{Connection.class},(p,m,a)->{switch(m.getName()){case "prepareStatement":return statement((String)a[0]);case "commit":committed=true;return null;case "rollback":rolledBack=true;return null;default:return null;}});}
  PreparedStatement statement(String sql){return(PreparedStatement)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{PreparedStatement.class},(p,m,a)->{switch(m.getName()){case "executeQuery":return rows(sql);case "getGeneratedKeys":return rows("KEY");case "executeUpdate":writes.add(sql);if(failInsert)throw new SQLException("Simulated failure");return 1;default:return null;}});}
  ResultSet rows(String sql){
   Map<String,Object> row=new LinkedHashMap<>();row.put("BookingId",1);row.put("PickupLocation","A");row.put("BookingStatus",status);row.put("VehicleId",2);row.put("VehicleStatus","Available");row.put("CurrentOdo",100);row.put("ExteriorCondition","PRECHECK/1|PASSED|old");
   row.put("RentalPaid",unpaid?BigDecimal.ZERO:BigDecimal.TEN);row.put("TotalAmount",BigDecimal.TEN);row.put("DepositPaid",BigDecimal.TEN);row.put("DepositAmount",BigDecimal.TEN);
   List<String> keys=new ArrayList<>(row.keySet());boolean exists=!sql.contains("TOP (1)")||duplicate;int[] index={0};
   ResultSetMetaData meta=(ResultSetMetaData)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSetMetaData.class},(p,m,a)->m.getName().equals("getColumnCount")?keys.size():m.getName().equals("getColumnLabel")?keys.get((Integer)a[0]-1):null);
   return(ResultSet)Proxy.newProxyInstance(getClass().getClassLoader(),new Class[]{ResultSet.class},(p,m,a)->{switch(m.getName()){case "next":return exists&&index[0]++==0;case "getMetaData":return meta;case "getInt":return a[0] instanceof Integer?99:row.get(a[0]);case "getObject":return row.get(keys.get((Integer)a[0]-1));case "getString":case "getBigDecimal":return row.get(a[0]);default:return null;}});
  }
  PreHandoverInspectionDAO dao(){return new PreHandoverInspectionDAO(){@Override public Connection getConnection(){return connection();}};}
 }
 PreHandoverChecklist draft(){var d=new PreHandoverChecklist(1,3);Map<String,String>v=new HashMap<>();for(String k:PreHandoverChecklist.ITEMS)v.put(k,"OK");v.put("odo","100");v.put("fuel","50");v.put("decision","PASSED");v.put("confirmed","on");d.update(v,0);return d;}
 @Test void storesOnlyReportAndNeverActivatesBookingOrVehicle()throws Exception{var db=new Database();assertEquals(99,db.dao().complete(draft(),Set.of("A"),false,2));assertTrue(db.committed);assertFalse(db.rolledBack);assertEquals(1,db.writes.size());assertTrue(db.writes.get(0).stripLeading().startsWith("INSERT INTO InspectionReports"));}
 @Test void failedInsertRollsBack(){var db=new Database();db.failInsert=true;assertThrows(SQLException.class,()->db.dao().complete(draft(),Set.of("A"),false,2));assertTrue(db.rolledBack);assertFalse(db.committed);}
 @Test void changedVehicleCannotUseOldDraft(){var db=new Database();assertThrows(IllegalArgumentException.class,()->db.dao().complete(draft(),Set.of("A"),false,5));assertEquals(0,db.writes.size());}
 @Test void duplicateReportIsRejectedBeforeInsert(){var db=new Database();db.duplicate=true;assertThrows(IllegalArgumentException.class,()->db.dao().complete(draft(),Set.of("A"),false,2));assertEquals(0,db.writes.size());assertTrue(db.rolledBack);}
 @Test void rechecksScopeAndPayment(){var db=new Database();assertThrows(SecurityException.class,()->db.dao().complete(draft(),Set.of("B"),false,2));db.unpaid=true;assertThrows(IllegalArgumentException.class,()->db.dao().complete(draft(),Set.of("A"),false,2));assertEquals(0,db.writes.size());}
 @Test void cancelledBookingIsRejected(){var db=new Database();db.status="Cancelled";assertThrows(IllegalArgumentException.class,()->db.dao().complete(draft(),Set.of("A"),false,2));assertEquals(0,db.writes.size());}
}
