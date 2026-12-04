package com.swp391.acrs.dao;

import com.swp391.acrs.model.VehicleSwapReason;
import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

/**
 * UC30 - Đổi xe tại bãi trước khi giao: xe đã gán gặp sự cố hoặc khách không đồng ý nhận.
 * Chỉ đổi sang xe cùng model, cùng bãi, đang Available và không trùng lịch. Mọi thay đổi
 * (booking, xe cũ, xe mới, nhật ký) nằm trong một transaction; lỗi ở bất kỳ bước nào thì hoàn tác toàn bộ.
 */
public class VehicleSwapDAO extends DBContext {

    /** Booking và xe đang gán, kiểm tra Staff còn hoạt động và booking thuộc phạm vi trạm. */
    public Map<String,Object> load(int bookingId,int staffId,Set<String> scope,boolean all) throws Exception {
        try(Connection c=getConnection()) {
            requireActiveStaff(c,staffId);
            try(PreparedStatement p=c.prepareStatement("""
                SELECT b.BookingId,b.BookingCode,b.BookingStatus,b.PickupLocation,b.PickupDateTime,b.ReturnDateTime,b.VehicleId,
                       u.FullName,u.PhoneNumber,v.ModelId,m.ModelName,v.LicensePlate,v.Color,v.VehicleStatus,v.ParkingLocation,
                       v.CurrentOdo,v.CurrentFuelPercent
                FROM Bookings b JOIN CustomerProfiles cp ON cp.CustomerId=b.CustomerId JOIN Users u ON u.UserId=cp.UserId
                JOIN Vehicles v ON v.VehicleId=b.VehicleId JOIN VehicleModels m ON m.ModelId=v.ModelId
                WHERE b.BookingId=?
                """)) {
                p.setInt(1,bookingId); p.setQueryTimeout(15);
                try(ResultSet r=p.executeQuery()) {
                    if(!r.next()||(!all&&!scope.contains(r.getString("PickupLocation"))))
                        throw new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
                    Map<String,Object> b=new LinkedHashMap<>();
                    for(int i=1;i<=r.getMetaData().getColumnCount();i++) b.put(r.getMetaData().getColumnLabel(i),r.getObject(i));
                    return b;
                }
            }
        }
    }

    /** Xe có thể đổi sang: cùng model & bãi với xe đang gán, Available, không trùng lịch / lịch đăng kiểm trong thời gian thuê. */
    public List<Map<String,Object>> candidates(int bookingId) throws Exception {
        try(Connection c=getConnection(); PreparedStatement p=c.prepareStatement("""
            SELECT n.VehicleId,n.LicensePlate,n.Color,n.CurrentOdo,n.CurrentFuelPercent
            FROM Bookings b JOIN Vehicles o ON o.VehicleId=b.VehicleId
            JOIN Vehicles n ON n.ModelId=o.ModelId AND n.ParkingLocation=o.ParkingLocation AND n.VehicleId<>o.VehicleId
            WHERE b.BookingId=? AND n.VehicleStatus='Available'
              AND (n.InspectionDate IS NULL OR n.InspectionDate > CAST(b.ReturnDateTime AS DATE))
              AND NOT EXISTS (SELECT 1 FROM Bookings x WHERE x.VehicleId=n.VehicleId AND x.BookingId<>b.BookingId
                  AND x.ActualReturnDateTime IS NULL
                  AND (x.BookingStatus='InProgress'
                    OR ((x.BookingStatus='Confirmed' OR (x.BookingStatus='PendingPayment' AND x.PaymentHoldExpiresAt>SYSDATETIME()))
                        AND x.PickupDateTime<b.ReturnDateTime AND x.ReturnDateTime>b.PickupDateTime)))
            ORDER BY n.LicensePlate
            """)) {
            p.setInt(1,bookingId); p.setQueryTimeout(15);
            List<Map<String,Object>> list=new ArrayList<>();
            try(ResultSet r=p.executeQuery()) {
                while(r.next()) {
                    Map<String,Object> v=new LinkedHashMap<>();
                    for(int i=1;i<=r.getMetaData().getColumnCount();i++) v.put(r.getMetaData().getColumnLabel(i),r.getObject(i));
                    list.add(v);
                }
            }
            return list;
        }
    }

    /**
     * Đổi xe trong một transaction.
     * @param expectedOldVehicle xe staff thấy trên màn hình; khác xe hiện tại nghĩa là booking đã bị đổi bởi người khác
     */
    public void swap(int bookingId,int staffId,int expectedOldVehicle,int newVehicle,VehicleSwapReason reason,
                     Set<String> scope,boolean all,String ip) throws Exception {
        if(bookingId<1||expectedOldVehicle<1||newVehicle<1||reason==null) throw new IllegalArgumentException("Dữ liệu đổi xe không hợp lệ.");
        if(newVehicle==expectedOldVehicle) throw new IllegalArgumentException("Chọn một xe khác với xe đang gán.");
        try(Connection c=getConnection()) {
            c.setTransactionIsolation(Connection.TRANSACTION_SERIALIZABLE);
            c.setAutoCommit(false);
            try {
                requireActiveStaff(c,staffId);
                int oldModel; String oldLocation,oldStatus,oldPlate; Timestamp pickup,returned;
                try(PreparedStatement p=c.prepareStatement("""
                    SELECT b.BookingStatus,b.PickupLocation,b.VehicleId,b.PickupDateTime,b.ReturnDateTime,
                           v.ModelId,v.ParkingLocation,v.VehicleStatus,v.LicensePlate
                    FROM Bookings b WITH (UPDLOCK,HOLDLOCK) JOIN Vehicles v WITH (UPDLOCK,HOLDLOCK) ON v.VehicleId=b.VehicleId
                    WHERE b.BookingId=?
                    """)) {
                    p.setInt(1,bookingId); p.setQueryTimeout(15);
                    try(ResultSet r=p.executeQuery()) {
                        if(!r.next()||(!all&&!scope.contains(r.getString("PickupLocation"))))
                            throw new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
                        if(!"Confirmed".equals(r.getString("BookingStatus")))
                            throw new IllegalArgumentException("Chỉ đổi xe cho booking đã xác nhận (Confirmed) và chưa giao xe.");
                        if(r.getInt("VehicleId")!=expectedOldVehicle)
                            throw new IllegalArgumentException("Booking vừa được đổi xe bởi người khác. Tải lại trang để xem xe hiện tại.");
                        oldModel=r.getInt("ModelId"); oldLocation=r.getString("ParkingLocation"); oldStatus=r.getString("VehicleStatus");
                        oldPlate=r.getString("LicensePlate"); pickup=r.getTimestamp("PickupDateTime"); returned=r.getTimestamp("ReturnDateTime");
                    }
                }
                String newPlate;
                try(PreparedStatement p=c.prepareStatement("SELECT ModelId,ParkingLocation,VehicleStatus,LicensePlate,InspectionDate FROM Vehicles WITH (UPDLOCK,HOLDLOCK) WHERE VehicleId=?")) {
                    p.setInt(1,newVehicle); p.setQueryTimeout(15);
                    try(ResultSet r=p.executeQuery()) {
                        if(!r.next()) throw new IllegalArgumentException("Xe được chọn không tồn tại.");
                        if(r.getInt("ModelId")!=oldModel) throw new IllegalArgumentException("Chỉ được đổi sang xe cùng loại (model) với xe đã đặt.");
                        if(!Objects.equals(r.getString("ParkingLocation"),oldLocation)) throw new IllegalArgumentException("Xe được chọn không cùng bãi với xe đang gán.");
                        if(!"Available".equals(r.getString("VehicleStatus"))) throw new IllegalArgumentException("Xe được chọn không còn sẵn sàng.");
                        java.sql.Date inspection=r.getDate("InspectionDate");
                        if(inspection!=null && !inspection.toLocalDate().isBefore(pickup.toLocalDateTime().toLocalDate())
                                && !inspection.toLocalDate().isAfter(returned.toLocalDateTime().toLocalDate()))
                            throw new IllegalArgumentException("Xe được chọn có lịch đăng kiểm trong thời gian thuê.");
                        newPlate=r.getString("LicensePlate");
                    }
                }
                try(PreparedStatement p=c.prepareStatement("""
                    SELECT 1 FROM Bookings WHERE VehicleId=? AND BookingId<>?
                    AND ActualReturnDateTime IS NULL
                    AND (BookingStatus='InProgress'
                      OR ((BookingStatus='Confirmed' OR (BookingStatus='PendingPayment' AND PaymentHoldExpiresAt>SYSDATETIME()))
                          AND PickupDateTime<? AND ReturnDateTime>?))
                    """)) {
                    p.setInt(1,newVehicle);p.setInt(2,bookingId);p.setTimestamp(3,returned);p.setTimestamp(4,pickup);p.setQueryTimeout(15);
                    try(ResultSet r=p.executeQuery()) { if(r.next()) throw new IllegalArgumentException("Xe được chọn trùng lịch với booking khác."); }
                }
                // 1. Booking chuyển sang xe mới, cập nhật snapshot model/biển số.
                try(PreparedStatement p=c.prepareStatement("UPDATE Bookings SET VehicleId=v.VehicleId, VehicleModelSnapshot=vm.ModelName, LicensePlateSnapshot=v.LicensePlate "
                        + "FROM Vehicles v JOIN VehicleModels vm ON vm.ModelId=v.ModelId WHERE v.VehicleId=? AND Bookings.BookingId=? AND Bookings.VehicleId=? AND Bookings.BookingStatus='Confirmed'")) {
                    p.setInt(1,newVehicle);p.setInt(2,bookingId);p.setInt(3,expectedOldVehicle);p.setQueryTimeout(15);
                    if(p.executeUpdate()!=1) throw new SQLException("Booking vehicle update failed");
                }
                // 2. Xe cũ: sự cố → Maintenance; khách từ chối → trả giữ chỗ về Available. Xe đang Rented/khác thì giữ nguyên.
                String oldSql=reason==VehicleSwapReason.VEHICLE_ISSUE
                        ?"UPDATE Vehicles SET VehicleStatus='Maintenance' WHERE VehicleId=? AND VehicleStatus IN ('Available','Reserved')"
                        :"UPDATE Vehicles SET VehicleStatus='Available' WHERE VehicleId=? AND VehicleStatus='Reserved'";
                try(PreparedStatement p=c.prepareStatement(oldSql)) { p.setInt(1,expectedOldVehicle);p.setQueryTimeout(15);p.executeUpdate(); }
                // 3. Xe mới nhận lại trạng thái giữ chỗ nếu xe cũ đang được giữ cho booking này.
                if("Reserved".equals(oldStatus))
                    try(PreparedStatement p=c.prepareStatement("UPDATE Vehicles SET VehicleStatus='Reserved' WHERE VehicleId=? AND VehicleStatus='Available'")) {
                        p.setInt(1,newVehicle);p.setQueryTimeout(15);
                        if(p.executeUpdate()!=1) throw new SQLException("New vehicle reserve failed");
                    }
                // 4. Nhật ký: ai đổi, từ xe nào sang xe nào, vì sao.
                try(PreparedStatement p=c.prepareStatement("INSERT INTO AuditLogs(UserId,Action,EntityName,RecordId,IpAddress) VALUES(?,?,'Bookings',?,?)")) {
                    p.setInt(1,staffId);p.setString(2,auditAction(oldPlate,newPlate,reason));p.setInt(3,bookingId);
                    p.setString(4,ip==null?null:ip.length()>45?ip.substring(0,45):ip);p.setQueryTimeout(15);
                    if(p.executeUpdate()!=1) throw new SQLException("Audit insert failed");
                }
                c.commit();
            } catch(Exception e) { try { c.rollback(); } catch(SQLException rollback) { e.addSuppressed(rollback); } throw e; }
        }
    }

    /** Nội dung cột AuditLogs.Action (tối đa 100 ký tự). */
    public static String auditAction(String oldPlate,String newPlate,VehicleSwapReason reason) {
        String text="Đổi xe "+oldPlate+" -> "+newPlate+" ("+reason.getLabel()+")";
        return text.length()>100?text.substring(0,100):text;
    }

    private static void requireActiveStaff(Connection c,int staffId) throws SQLException {
        try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM Users WHERE UserId=? AND RoleId=3 AND AccountStatus='Active' AND (LockoutUntil IS NULL OR LockoutUntil<=SYSDATETIME())")) {
            p.setInt(1,staffId); p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) { if(!r.next()) throw new SecurityException("Tài khoản Staff không còn hoạt động."); }
        }
    }
}
