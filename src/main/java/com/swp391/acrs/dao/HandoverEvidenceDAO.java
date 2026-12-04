package com.swp391.acrs.dao;

import com.swp391.acrs.util.DBContext;
import java.sql.*;
import java.util.*;

/** UC30/UC33: đọc lại biên bản giao xe, chữ ký, chứng từ và giao dịch cọc của một booking. Chỉ đọc. */
public class HandoverEvidenceDAO extends DBContext {
    /** Các góc ngoài xe in trên biên bản A4 (UC30-32). */
    public static final List<String> PRINT_ANGLES=List.of("Front","Rear","LeftSide","RightSide");

    /** Kết quả: booking, biên bản giao xe mới nhất, ảnh xe, hồ sơ chứng từ, giao dịch cọc và tập khóa ảnh hợp lệ. */
    public record Evidence(Map<String,Object> booking, Map<String,Object> inspection, List<Map<String,Object>> vehicleImages,
                           Map<String,Object> documents, List<Map<String,Object>> deposits) {
        /** Các khóa ảnh thuộc booking này; chỉ những khóa này mới được phục vụ qua servlet ảnh. */
        public Set<String> imageKeys() {
            Set<String> keys=new HashSet<>();
            if(inspection!=null) add(keys,inspection.get("CustomerSignature"));
            for(Map<String,Object> i:vehicleImages) add(keys,i.get("ImageUrl"));
            if(documents!=null) for(String col:List.of("CitizenIdImageUrl","LicenseImageUrl","DepositReceiptImageUrl","ContractImageUrl")) add(keys,documents.get(col));
            return keys;
        }
        /** Ảnh 4 góc ngoài xe theo thứ tự in; góc nào chưa có ảnh thì không có trong map. */
        public Map<String,String> printImages() {
            Map<String,String> byAngle=new HashMap<>();
            for(Map<String,Object> i:vehicleImages)
                if(i.get("ImageUrl") instanceof String s && !s.isBlank()) byAngle.put(String.valueOf(i.get("PhotoAngle")),s.trim());
            Map<String,String> result=new LinkedHashMap<>();
            for(String angle:PRINT_ANGLES) if(byAngle.containsKey(angle)) result.put(angle,byAngle.get(angle));
            return result;
        }
        private static void add(Set<String> keys,Object v){ if(v instanceof String s && !s.isBlank()) keys.add(s.trim()); }
    }

    public Evidence load(int bookingId,int staff,Set<String> scope,boolean all) throws Exception {
        try(Connection c=getConnection()) {
            try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM Users WHERE UserId=? AND RoleId IN (1, 2, 3) AND AccountStatus='Active' AND (LockoutUntil IS NULL OR LockoutUntil<=SYSDATETIME())")) {
                p.setInt(1,staff); p.setQueryTimeout(15);
                try(ResultSet r=p.executeQuery()) { if(!r.next()) throw new SecurityException("Tài khoản không có quyền truy cập hoặc không còn hoạt động."); }
            }
            List<Map<String,Object>> booking=rows(c,"""
                SELECT b.BookingId,b.BookingCode,b.BookingStatus,b.PickupLocation,b.ReturnLocation,b.PickupDateTime,b.ReturnDateTime,b.ActualPickupDateTime,
                       b.DepositAmount,u.FullName,u.PhoneNumber,u.Email,cp.CitizenId,v.Color,
                       COALESCE(b.VehicleModelSnapshot,m.ModelName) ModelName,COALESCE(b.LicensePlateSnapshot,v.LicensePlate) LicensePlate
                FROM Bookings b JOIN CustomerProfiles cp ON cp.CustomerId=b.CustomerId JOIN Users u ON u.UserId=cp.UserId
                JOIN Vehicles v ON v.VehicleId=b.VehicleId JOIN VehicleModels m ON m.ModelId=v.ModelId
                WHERE b.BookingId=?
                """,bookingId);
            if(booking.isEmpty()||(!all&&!scope.contains(booking.get(0).get("PickupLocation"))))
                throw new SecurityException("Không tìm thấy booking trong phạm vi được cấp quyền.");
            List<Map<String,Object>> inspection=rows(c,"""
                SELECT TOP (1) ir.InspectionId,ir.OdoReading,ir.FuelPercent,ir.ExistingDamage,ir.CustomerSignature,ir.InspectedAt,
                       ir.ExteriorCondition,ir.InteriorCondition,
                       su.FullName StaffName,v.LicensePlate InspectedPlate
                FROM InspectionReports ir JOIN Vehicles v ON v.VehicleId=ir.VehicleId LEFT JOIN Users su ON su.UserId=ir.StaffId
                WHERE ir.BookingId=? AND ir.InspectionType='PreHandover' ORDER BY ir.InspectionId DESC
                """,bookingId);
            Map<String,Object> report=inspection.isEmpty()?null:inspection.get(0);
            if(report!=null) report.put("ExteriorDisplay",conditionText(report.get("ExteriorCondition")));
            List<Map<String,Object>> images=report==null?List.of():rows(c,
                "SELECT PhotoAngle,ImageUrl FROM InspectionImages WHERE InspectionId=? ORDER BY ImageId",report.get("InspectionId"));
            List<Map<String,Object>> documents=rows(c,"""
                SELECT e.CitizenIdImageUrl,e.LicenseImageUrl,e.DepositReceiptImageUrl,e.ContractImageUrl,e.UploadedAt,su.FullName UploadedBy
                FROM RentalContractEvidences e LEFT JOIN Users su ON su.UserId=e.UploadedByStaffId WHERE e.BookingId=?
                """,bookingId);
            List<Map<String,Object>> deposits=rows(c,"""
                SELECT TransactionRef,PaymentMethod,Amount,PayDate FROM PaymentTransactions
                WHERE BookingId=? AND TransactionType IN ('Deposit_Pay', 'DEPOSIT_PAYMENT') AND TransactionStatus IN ('Success', 'Completed') ORDER BY PayDate
                """,bookingId);
            return new Evidence(booking.get(0),report,images,documents.isEmpty()?null:documents.get(0),deposits);
        }
    }

    /** Bỏ dòng mã "PRECHECK/1|PASSED|..." ở đầu ExteriorCondition, gộp các dòng mô tả còn lại thành một dòng để in. */
    static String conditionText(Object stored) {
        if(!(stored instanceof String s)) return null;
        String text=s.trim();
        if(text.startsWith("PRECHECK/")) { int line=text.indexOf('\n'); text=line<0?"":text.substring(line+1).trim(); }
        return String.join(" · ",text.split("\\s*\\R\\s*"));
    }

    private static List<Map<String,Object>> rows(Connection c,String sql,Object arg) throws SQLException {
        try(PreparedStatement p=c.prepareStatement(sql)) {
            p.setObject(1,arg); p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) {
                List<Map<String,Object>> list=new ArrayList<>();
                while(r.next()) {
                    Map<String,Object> row=new LinkedHashMap<>();
                    for(int i=1;i<=r.getMetaData().getColumnCount();i++) row.put(r.getMetaData().getColumnLabel(i),r.getObject(i));
                    list.add(row);
                }
                return list;
            }
        }
    }
}
