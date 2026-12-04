package com.swp391.acrs.dao;

import com.swp391.acrs.model.PreHandoverChecklist;
import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

/** UC28-30 only. Never activates a booking or changes vehicle status. */
public class PreHandoverInspectionDAO extends DBContext {
    public Map<String,Object> load(int id,int staff,Set<String> scope,boolean all) throws Exception {
        try(Connection c=getConnection()){return load(c,id,staff,scope,all,false);}
    }
    private Map<String,Object> load(Connection c,int id,int staff,Set<String> scope,boolean all,boolean lock) throws Exception {
        try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM Users WHERE UserId=? AND RoleId=3 AND AccountStatus='Active' AND (LockoutUntil IS NULL OR LockoutUntil<=SYSDATETIME())")) {
            p.setInt(1,staff);p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()){if(!r.next())throw new SecurityException("Tài khoản Staff không còn hoạt động.");}
        }
        String hint=lock?" WITH (UPDLOCK,HOLDLOCK) ":" ";
        String sql="""
            SELECT b.BookingId,b.BookingCode,b.BookingStatus,b.VehicleId,b.PickupLocation,b.PickupDateTime,b.ReturnDateTime,
                b.TotalAmount,b.DepositAmount,v.LicensePlate,v.CurrentOdo,v.CurrentFuelPercent,v.VehicleStatus,v.ModelId,v.ParkingLocation,
                m.ModelName,u.FullName,u.PhoneNumber,cp.CitizenId,COALESCE(pay.RentalPaid,0) RentalPaid,COALESCE(pay.DepositPaid,0) DepositPaid
            FROM Bookings b
            """+hint+" JOIN Vehicles v "+hint+" ON v.VehicleId=b.VehicleId "+"""
            JOIN VehicleModels m ON m.ModelId=v.ModelId JOIN CustomerProfiles cp ON cp.CustomerId=b.CustomerId
            JOIN Users u ON u.UserId=cp.UserId
            OUTER APPLY (SELECT SUM(CASE WHEN TransactionType IN ('Full_Pay', 'RENTAL_PAYMENT') THEN Amount ELSE 0 END) RentalPaid,
               SUM(CASE WHEN TransactionType IN ('Deposit_Pay', 'DEPOSIT_PAYMENT') THEN Amount WHEN TransactionType IN ('Settlement_Refund', 'DEPOSIT_REFUND', 'REFUND') THEN -Amount ELSE 0 END) DepositPaid
               FROM PaymentTransactions WHERE BookingId=b.BookingId AND TransactionStatus='Success') pay WHERE b.BookingId=?
            """;
        try(PreparedStatement p=c.prepareStatement(sql)) {
            p.setInt(1,id);p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) {
                if(!r.next()||(!all&&!scope.contains(r.getString("PickupLocation"))))throw new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
                Map<String,Object> b=new LinkedHashMap<>();for(int i=1;i<=r.getMetaData().getColumnCount();i++)b.put(r.getMetaData().getColumnLabel(i),r.getObject(i));
                b.put("paid", r.getBigDecimal("RentalPaid").compareTo(r.getBigDecimal("TotalAmount")) >= 0);
                b.put("ready",Set.of("Available","Reserved").contains(r.getString("VehicleStatus")));
                return b;
            }
        }
    }
    public static void requireEligible(Map<String,Object> b) {
        if(!"Confirmed".equals(b.get("BookingStatus")))throw new IllegalArgumentException("Chỉ tạo phiếu cho booking đã xác nhận (Confirmed).");
        if(!Boolean.TRUE.equals(b.get("paid")))throw new IllegalArgumentException("Booking chưa thanh toán đủ tiền thuê.");
        if(!Boolean.TRUE.equals(b.get("ready")))throw new IllegalArgumentException("Xe chưa sẵn sàng hoặc đang bảo dưỡng. Liên hệ người phụ trách để đổi xe trước khi kiểm tra.");
        Object retDateObj = b.get("ReturnDateTime");
        if (retDateObj instanceof java.util.Date rd && rd.before(new java.util.Date())) {
            throw new IllegalArgumentException("Đơn đặt xe đã quá hạn ngày trả mà khách không đến nhận xe (No-show). Xe đã được giải phóng về trạng thái Sẵn sàng để cho thuê.");
        }
    }
    /** Biên bản mới nhất của booking cho đúng xe đang phân bổ; khi đổi xe, xe mới được kiểm tra lại. */
    public Map<String,Object> existing(int id,int vehicleId) throws Exception {try(Connection c=getConnection()){return existing(c,id,vehicleId);}}
    private Map<String,Object> existing(Connection c,int id,int vehicleId) throws SQLException {
        try(PreparedStatement p=c.prepareStatement("SELECT TOP (1) * FROM InspectionReports WHERE BookingId=? AND VehicleId=? AND InspectionType='PreHandover' ORDER BY InspectionId DESC")) {
            p.setInt(1,id);p.setInt(2,vehicleId);p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) {
                if(!r.next())return null;
                Map<String,Object> report=new LinkedHashMap<>();for(int i=1;i<=r.getMetaData().getColumnCount();i++)report.put(r.getMetaData().getColumnLabel(i),r.getObject(i));
                String exterior=r.getString("ExteriorCondition");
                report.put("outcome",PreHandoverChecklist.storedOutcome(exterior));
                report.put("displayExterior",exterior!=null&&exterior.startsWith("PRECHECK/1|")&&exterior.contains("\n")?exterior.substring(exterior.indexOf('\n')+1):exterior);
                return report;
            }
        }
    }
    public int complete(PreHandoverChecklist draft,Set<String> scope,boolean all,int expectedVehicle) throws Exception {
        try(Connection c=getConnection()) {
            c.setTransactionIsolation(Connection.TRANSACTION_SERIALIZABLE);c.setAutoCommit(false);
            try {
                Map<String,Object> b=load(c,draft.getBookingId(),draft.getStaffId(),scope,all,true);requireEligible(b);
                if(((Number)b.get("VehicleId")).intValue()!=expectedVehicle)throw new IllegalArgumentException("Booking đã đổi xe. Tạo lại phiếu cho xe mới.");
                if(existing(c,draft.getBookingId(),expectedVehicle)!=null)throw new IllegalArgumentException("Booking đã có biên bản kiểm tra. Không thể lưu trùng.");
                String result=draft.validateCompletion(((Number)b.get("CurrentOdo")).intValue());
                try(PreparedStatement p=c.prepareStatement("""
                    INSERT INTO InspectionReports(BookingId,VehicleId,StaffId,InspectionType,OdoReading,FuelPercent,ExteriorCondition,InteriorCondition,ExistingDamage,InspectedAt)
                    VALUES(?,?,?,'PreHandover',?,?,?,?,?,SYSDATETIME())
                    """,Statement.RETURN_GENERATED_KEYS)) {
                    p.setQueryTimeout(15);p.setInt(1,draft.getBookingId());p.setInt(2,expectedVehicle);p.setInt(3,draft.getStaffId());
                    p.setInt(4,draft.number("odo"));p.setInt(5,draft.number("fuel"));p.setString(6,draft.exteriorText(result));p.setString(7,draft.interiorText());p.setString(8,draft.getValues().get("damage"));
                    if(p.executeUpdate()!=1)throw new SQLException("Inspection was not inserted");
                    try(ResultSet keys=p.getGeneratedKeys()){if(!keys.next())throw new SQLException("Missing inspection ID");int id=keys.getInt(1);c.commit();return id;}
                }
            } catch(Exception e){try{c.rollback();}catch(SQLException rollback){e.addSuppressed(rollback);}throw e;}
        }
    }
}
