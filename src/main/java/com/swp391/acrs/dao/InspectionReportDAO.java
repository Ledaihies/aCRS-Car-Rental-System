package com.swp391.acrs.dao;

import com.swp391.acrs.model.HandoverBookingDTO;
import com.swp391.acrs.model.HandoverPhotos;
import com.swp391.acrs.model.HandoverSubmission;
import com.swp391.acrs.model.Vehicle;
import com.swp391.acrs.util.DBContext;

import java.sql.*;
import java.util.*;

public class InspectionReportDAO extends DBContext {

    /**
     * Lấy thông tin Booking + Customer + Vehicle để hiển thị trên form Pre-Handover
     * @param bookingId ID của booking
     * @return HandoverBookingDTO chứa thông tin tổng hợp
     */
    public HandoverBookingDTO getHandoverBookingInfo(int bookingId) {
        String sql = """
            SELECT
                b.BookingId, b.BookingCode, b.PickupDateTime, b.ReturnDateTime,
                b.DepositAmount, b.BookingStatus,
                cp.CustomerId, u.FullName AS CustomerName, u.PhoneNumber AS CustomerPhone,
                u.Email AS CustomerEmail, cp.CitizenId,
                v.VehicleId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus,
                vm.ModelId, vm.ModelName, vm.ModelYear,
                cb.BrandName, ct.TypeName
            FROM Bookings b
            INNER JOIN CustomerProfiles cp ON b.CustomerId = cp.CustomerId
            INNER JOIN Users u ON cp.UserId = u.UserId
            INNER JOIN Vehicles v ON b.VehicleId = v.VehicleId
            INNER JOIN VehicleModels vm ON v.ModelId = vm.ModelId
            INNER JOIN CarBrands cb ON vm.BrandId = cb.BrandId
            INNER JOIN CarTypes ct ON vm.TypeId = ct.TypeId
            WHERE b.BookingId = ?
            """;

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, bookingId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    HandoverBookingDTO dto = new HandoverBookingDTO();
                    // Booking
                    dto.setBookingId(rs.getInt("BookingId"));
                    dto.setBookingCode(rs.getString("BookingCode"));
                    dto.setPickupDateTime(rs.getTimestamp("PickupDateTime"));
                    dto.setReturnDateTime(rs.getTimestamp("ReturnDateTime"));
                    dto.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                    dto.setBookingStatus(rs.getString("BookingStatus"));
                    // Customer
                    dto.setCustomerId(rs.getInt("CustomerId"));
                    dto.setCustomerName(rs.getString("CustomerName"));
                    dto.setCustomerPhone(rs.getString("CustomerPhone"));
                    dto.setCustomerEmail(rs.getString("CustomerEmail"));
                    dto.setCitizenId(rs.getString("CitizenId"));
                    // Vehicle
                    dto.setVehicleId(rs.getInt("VehicleId"));
                    dto.setLicensePlate(rs.getString("LicensePlate"));
                    dto.setColor(rs.getString("Color"));
                    dto.setCurrentOdo(rs.getInt("CurrentOdo"));
                    dto.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    dto.setVehicleStatus(rs.getString("VehicleStatus"));
                    // Vehicle Model
                    dto.setModelId(rs.getInt("ModelId"));
                    dto.setModelName(rs.getString("ModelName"));
                    dto.setModelYear(rs.getInt("ModelYear"));
                    dto.setBrandName(rs.getString("BrandName"));
                    dto.setTypeName(rs.getString("TypeName"));

                    return dto;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Lỗi khi lấy thông tin Handover Booking: " + e.getMessage());
        }
        return null;
    }

    /**
     * Lấy danh sách xe cùng Model đang Available để Staff chọn biển số thực tế giao
     * @param modelId ID của model xe
     * @return Danh sách Vehicle cùng model, cùng bãi, đang Available và không trùng lịch booking khác
     *         (cùng điều kiện chống trùng lịch với completeHandover, để xe hiện ra là giao được)
     */
    public List<Vehicle> getAvailableVehiclesByModel(int modelId, int bookedVehicleId, java.util.Date pickupDate, java.util.Date returnDate) throws Exception {
        List<Vehicle> list = new ArrayList<>();
        String sql = """
            SELECT v.VehicleId, v.ModelId, v.LicensePlate, v.Color, v.CurrentOdo, v.CurrentFuelPercent, v.VehicleStatus, v.ParkingLocation
            FROM Vehicles v
            WHERE v.ModelId = ? AND v.VehicleStatus = 'Available' AND v.ParkingLocation = (SELECT ParkingLocation FROM Vehicles WHERE VehicleId=?)
              AND (v.InspectionDate IS NULL OR CAST(v.InspectionDate AS DATE) > CAST(? AS DATE))
              AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.ActualReturnDateTime IS NULL
                  AND (b.BookingStatus = 'InProgress'
                    OR ((b.BookingStatus = 'Confirmed' OR (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME()))
                        AND b.PickupDateTime < ? AND b.ReturnDateTime > ?)))
            ORDER BY v.LicensePlate
            """;

        // Không nuốt lỗi: query lỗi (vd. DB thiếu cột InspectionDate) phải báo ra màn thay vì dropdown trống.
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, modelId);
            ps.setInt(2, bookedVehicleId);
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(5, new java.sql.Timestamp(pickupDate.getTime()));

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Vehicle v = new Vehicle();
                    v.setVehicleId(rs.getInt("VehicleId"));
                    v.setModelId(rs.getInt("ModelId"));
                    v.setLicensePlate(rs.getString("LicensePlate"));
                    v.setColor(rs.getString("Color"));
                    v.setCurrentOdo(rs.getInt("CurrentOdo"));
                    v.setCurrentFuelPercent(rs.getInt("CurrentFuelPercent"));
                    v.setVehicleStatus(rs.getString("VehicleStatus"));
                    v.setParkingLocation(rs.getString("ParkingLocation"));
                    list.add(v);
                }
            }
        }
        return list;
    }

    /**
     * Kiểm tra booking đã có PreHandover inspection chưa
     * @param bookingId ID booking
     * @return true nếu đã có
     */
    public boolean hasPreHandoverInspection(int bookingId) {
        String sql = "SELECT COUNT(*) FROM InspectionReports WHERE BookingId = ? AND InspectionType = 'PreHandover'";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, bookingId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean canAccessBooking(int id, Set<String> locations, boolean all) throws Exception {
        try (Connection c=getConnection(); PreparedStatement p=c.prepareStatement(
                "SELECT PickupLocation FROM Bookings WHERE BookingId=?")) {
            p.setInt(1,id); p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) { return r.next() && (all || locations.contains(r.getString(1))); }
        }
    }

    public boolean hasEvidence(int id) throws Exception {
        try(Connection c=getConnection()) { return hasEvidence(c,id); }
    }
    private boolean hasEvidence(Connection c,int id) throws SQLException {
        try(PreparedStatement p=c.prepareStatement("""
            SELECT 1 FROM RentalContractEvidences WHERE BookingId=?
            AND NULLIF(LTRIM(RTRIM(ContractImageUrl)),'') IS NOT NULL
            AND NULLIF(LTRIM(RTRIM(CitizenIdImageUrl)),'') IS NOT NULL
            AND NULLIF(LTRIM(RTRIM(LicenseImageUrl)),'') IS NOT NULL
            """)) {
            p.setInt(1,id); p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) { return r.next(); }
        }
    }

    public static void validateReadings(int bookingId,int vehicleId,int odo,int fuel,String damage) {
        if(bookingId<1 || vehicleId<1 || odo<0 || fuel<0 || fuel>100)
            throw new IllegalArgumentException("Booking, xe, ODO hoặc mức nhiên liệu không hợp lệ.");
        if(damage!=null && damage.length()>1000)
            throw new IllegalArgumentException("Ghi chú tối đa 1000 ký tự.");
    }

    /**
     * MÀN GỘP: kiểm tra + bàn giao xe trong một transaction.
     * Tạo mới biên bản PreHandover từ dữ liệu staff nhập (ODO, nhiên liệu, tình trạng), cho phép đổi sang
     * xe cùng model đang sẵn sàng tại bãi, cập nhật xe sang Rented và kích hoạt booking.
     * @return InspectionId của biên bản vừa tạo
     */
    public int completeHandover(HandoverSubmission s,Set<String> locations,boolean all) throws Exception {
        return completeHandover(s,null,locations,all);
    }

    /** Như trên, kèm ảnh CCCD/GPLX và 5 góc xe được ghi trong cùng transaction. */
    public int completeHandover(HandoverSubmission s,HandoverPhotos photos,Set<String> locations,boolean all) throws Exception {
        s.validate();
        if(photos!=null) photos.validate();
        try(Connection c=getConnection()) {
            c.setTransactionIsolation(Connection.TRANSACTION_SERIALIZABLE);
            c.setAutoCommit(false);
            try {
                try(PreparedStatement p=c.prepareStatement("""
                    SELECT 1 FROM Users WHERE UserId=? AND RoleId=3 AND AccountStatus='Active'
                    AND (LockoutUntil IS NULL OR LockoutUntil<=SYSDATETIME())
                    """)) {
                    p.setInt(1,s.staffId()); p.setQueryTimeout(15);
                    try(ResultSet r=p.executeQuery()) { if(!r.next()) throw new IllegalArgumentException("Staff không còn hoạt động."); }
                }
                int bookedVehicle, bookedModel, bookedOdo; String bookedLocation, bookedVehicleStatus; Timestamp pickup, returned;
                java.math.BigDecimal depositDue;
                try(PreparedStatement p=c.prepareStatement("""
                    SELECT b.BookingStatus,b.PickupLocation,b.VehicleId,b.TotalAmount,b.DepositAmount,
                      b.PickupDateTime,b.ReturnDateTime,v.ModelId,v.ParkingLocation,v.VehicleStatus,v.CurrentOdo,
                      COALESCE(pay.RentalPaid,0) RentalPaid,COALESCE(pay.DepositPaid,0) DepositPaid
                    FROM Bookings b WITH (UPDLOCK,HOLDLOCK)
                    JOIN Vehicles v WITH (UPDLOCK,HOLDLOCK) ON v.VehicleId=b.VehicleId
                    OUTER APPLY (SELECT
                      SUM(CASE WHEN TransactionType IN ('Full_Pay', 'RENTAL_PAYMENT') THEN Amount ELSE 0 END) RentalPaid,
                      SUM(CASE WHEN TransactionType IN ('Deposit_Pay', 'DEPOSIT_PAYMENT') THEN Amount WHEN TransactionType IN ('Settlement_Refund', 'DEPOSIT_REFUND', 'REFUND') THEN -Amount ELSE 0 END) DepositPaid
                      FROM PaymentTransactions WHERE BookingId=b.BookingId AND TransactionStatus='Success') pay
                    WHERE b.BookingId=?
                    """)) {
                    p.setInt(1,s.bookingId()); p.setQueryTimeout(15);
                    try(ResultSet r=p.executeQuery()) {
                        if(!r.next() || (!all && !locations.contains(r.getString("PickupLocation"))))
                            throw new IllegalArgumentException("Booking không thuộc phạm vi được cấp quyền.");
                        if(!"Confirmed".equals(r.getString("BookingStatus")))
                            throw new IllegalArgumentException("Booking phải ở trạng thái Confirmed và chưa giao xe.");
                        if(r.getBigDecimal("RentalPaid").compareTo(r.getBigDecimal("TotalAmount"))<0)
                            throw new IllegalArgumentException("Chưa thanh toán đủ tiền thuê.");
                        bookedVehicle=r.getInt("VehicleId"); bookedModel=r.getInt("ModelId"); bookedOdo=r.getInt("CurrentOdo");
                        bookedLocation=r.getString("ParkingLocation"); bookedVehicleStatus=r.getString("VehicleStatus");
                        pickup=r.getTimestamp("PickupDateTime"); returned=r.getTimestamp("ReturnDateTime");
                        // BR-80: cọc thu trực tiếp khi giao xe; chỉ ghi phần còn thiếu so với DepositAmount.
                        depositDue=r.getBigDecimal("DepositAmount").subtract(r.getBigDecimal("DepositPaid"));
                    }
                }
                // Xe thực tế giao: mặc định là xe đã đặt, hoặc xe khác cùng model & cùng bãi mà staff chọn.
                int target=s.vehicleId();
                boolean reassigned = target!=bookedVehicle;
                if(reassigned) {
                    try(PreparedStatement p=c.prepareStatement("SELECT ModelId,ParkingLocation,VehicleStatus,CurrentOdo FROM Vehicles WITH (UPDLOCK,HOLDLOCK) WHERE VehicleId=?")) {
                        p.setInt(1,target); p.setQueryTimeout(15);
                        try(ResultSet r=p.executeQuery()) {
                            if(!r.next()) throw new IllegalArgumentException("Xe được chọn không tồn tại.");
                            if(r.getInt("ModelId")!=bookedModel) throw new IllegalArgumentException("Chỉ được đổi sang xe cùng loại (model) với xe đã đặt.");
                            if(!java.util.Objects.equals(r.getString("ParkingLocation"),bookedLocation)) throw new IllegalArgumentException("Xe được chọn không cùng bãi với booking.");
                            if(!"Available".equals(r.getString("VehicleStatus"))) throw new IllegalArgumentException("Xe được chọn không còn sẵn sàng để giao.");
                            if(s.odo()<r.getInt("CurrentOdo")) throw new IllegalArgumentException("Số Km nhập nhỏ hơn số km hiện tại của xe. Kiểm tra lại.");
                        }
                    }
                } else {
                    if(!Set.of("Available","Reserved").contains(bookedVehicleStatus))
                        throw new IllegalArgumentException("Xe không ở trạng thái sẵn sàng để giao.");
                    if(s.odo()<bookedOdo) throw new IllegalArgumentException("Số Km nhập nhỏ hơn số km hiện tại của xe. Kiểm tra lại.");
                }
                // Chống trùng lịch trên xe thực tế giao: đang thuê, đã xác nhận hoặc đang giữ chỗ chờ thanh toán trong khoảng thuê.
                try(PreparedStatement p=c.prepareStatement("""
                    SELECT 1 FROM Bookings WHERE VehicleId=? AND BookingId<>?
                    AND ActualReturnDateTime IS NULL
                    AND (BookingStatus='InProgress'
                      OR ((BookingStatus='Confirmed' OR (BookingStatus='PendingPayment' AND PaymentHoldExpiresAt>SYSDATETIME()))
                          AND PickupDateTime<? AND ReturnDateTime>?))
                    """)) {
                    p.setInt(1,target);p.setInt(2,s.bookingId());p.setTimestamp(3,returned);p.setTimestamp(4,pickup);p.setQueryTimeout(15);
                    try(ResultSet r=p.executeQuery()) { if(r.next()) throw new IllegalArgumentException("Xe đang phục vụ hoặc trùng lịch booking khác."); }
                }
                if(reassigned) {
                    // Cập nhật luôn snapshot model/biển số theo xe thực tế giao.
                    try(PreparedStatement p=c.prepareStatement("UPDATE Bookings SET VehicleId=v.VehicleId, VehicleModelSnapshot=vm.ModelName, LicensePlateSnapshot=v.LicensePlate "
                            + "FROM Vehicles v JOIN VehicleModels vm ON vm.ModelId=v.ModelId WHERE v.VehicleId=? AND Bookings.BookingId=?")) {
                        p.setInt(1,target);p.setInt(2,s.bookingId());p.setQueryTimeout(15);
                        if(p.executeUpdate()!=1) throw new SQLException("Reassign vehicle failed");
                    }
                    if("Reserved".equals(bookedVehicleStatus)) // trả xe cũ về sẵn sàng
                        try(PreparedStatement p=c.prepareStatement("UPDATE Vehicles SET VehicleStatus='Available' WHERE VehicleId=? AND VehicleStatus='Reserved'")) {
                            p.setInt(1,bookedVehicle);p.setQueryTimeout(15);p.executeUpdate();
                        }
                }
                int inspectionId;
                try(PreparedStatement p=c.prepareStatement("""
                    INSERT INTO InspectionReports(BookingId,VehicleId,StaffId,InspectionType,OdoReading,FuelPercent,ExteriorCondition,InteriorCondition,ExistingDamage,CustomerSignature)
                    VALUES(?,?,?,'PreHandover',?,?,?,?,?,?)
                    """,Statement.RETURN_GENERATED_KEYS)) {
                    // Biên bản + chữ ký gắn với xe THỰC TẾ giao (target), không phải xe đặt ban đầu.
                    p.setInt(1,s.bookingId());p.setInt(2,target);p.setInt(3,s.staffId());
                    p.setInt(4,s.odo());p.setInt(5,s.fuel());
                    p.setString(6,s.exteriorText());p.setString(7,s.interiorText());
                    p.setString(8,s.notes().isEmpty()?null:s.notes());
                    p.setString(9,photos==null?null:photos.signatureImage());p.setQueryTimeout(15);
                    if(p.executeUpdate()!=1) throw new SQLException("Inspection insert failed");
                    try(ResultSet k=p.getGeneratedKeys()) { if(!k.next()) throw new SQLException("No inspection id"); inspectionId=k.getInt(1); }
                }
                if(photos!=null) savePhotos(c,s,photos,inspectionId);
                if(depositDue.signum()>0) {
                    // Thu cọc chuyển khoản VietQR tại bãi (100% Cashless). TransactionRef UNIQUE theo booking nên gửi lại form không thể ghi cọc hai lần.
                    try(PreparedStatement p=c.prepareStatement("""
                        INSERT INTO PaymentTransactions(BookingId,TransactionRef,PaymentMethod,TransactionType,Amount,TransactionStatus,PayDate)
                        VALUES(?,?,N'VietQR',N'Deposit_Pay',?,N'Success',SYSDATETIME())
                        """)) {
                        p.setInt(1,s.bookingId());p.setString(2,depositRef(s.bookingId()));p.setBigDecimal(3,depositDue);p.setQueryTimeout(15);
                        if(p.executeUpdate()!=1) throw new SQLException("Deposit insert failed");
                    }
                }
                try(PreparedStatement p=c.prepareStatement("UPDATE Vehicles SET VehicleStatus='Rented',CurrentOdo=?,CurrentFuelPercent=? WHERE VehicleId=?")) {
                    p.setInt(1,s.odo());p.setInt(2,s.fuel());p.setInt(3,target);p.setQueryTimeout(15);
                    if(p.executeUpdate()!=1) throw new SQLException("Vehicle update failed");
                }
                try(PreparedStatement p=c.prepareStatement("UPDATE Bookings SET BookingStatus='InProgress',ActualPickupDateTime=SYSDATETIME() WHERE BookingId=? AND BookingStatus='Confirmed'")) {
                    p.setInt(1,s.bookingId());p.setQueryTimeout(15);
                    if(p.executeUpdate()!=1) throw new SQLException("Booking update failed");
                }
                c.commit();
                return inspectionId;
            } catch(Exception e) { try { c.rollback(); } catch(SQLException rollback) { e.addSuppressed(rollback); } throw e; }
        }
    }

    /** Mã giao dịch thu cọc VietQR tại bãi (100% Cashless); duy nhất theo booking (PaymentTransactions.TransactionRef là UNIQUE). */
    public static String depositRef(int bookingId) { return "VQR-DEP-"+bookingId; }

    /** Ảnh xe vào InspectionImages; ảnh CCCD/GPLX vào hồ sơ RentalContractEvidences (mỗi booking một dòng). */
    private void savePhotos(Connection c,HandoverSubmission s,HandoverPhotos photos,int inspectionId) throws SQLException {
        try(PreparedStatement p=c.prepareStatement("INSERT INTO InspectionImages(InspectionId,PhotoAngle,ImageUrl,Description) VALUES(?,?,?,?)")) {
            for(String angle:HandoverPhotos.VEHICLE_ANGLES) {
                p.setInt(1,inspectionId);p.setString(2,angle);p.setString(3,photos.vehicleImages().get(angle));
                p.setString(4,"Ảnh giao xe");p.setQueryTimeout(15);
                if(p.executeUpdate()!=1) throw new SQLException("Inspection image insert failed");
            }
        }
        int updated;
        String depImg = photos.depositReceiptImage() != null ? photos.depositReceiptImage() : "CASHLESS_VIETQR";
        try(PreparedStatement p=c.prepareStatement("""
            UPDATE RentalContractEvidences SET CitizenIdImageUrl=?,LicenseImageUrl=?,DepositReceiptImageUrl=?,ContractImageUrl=?,UploadedByStaffId=?,UploadedAt=SYSDATETIME()
            WHERE BookingId=?
            """)) {
            p.setString(1,photos.citizenIdImage());p.setString(2,photos.licenseImage());p.setString(3,depImg);p.setString(4,photos.contractImage());
            p.setInt(5,s.staffId());p.setInt(6,s.bookingId());
            p.setQueryTimeout(15);updated=p.executeUpdate();
        }
        if(updated==0)
            try(PreparedStatement p=c.prepareStatement("""
                INSERT INTO RentalContractEvidences(BookingId,UploadedByStaffId,CitizenIdImageUrl,LicenseImageUrl,DepositReceiptImageUrl,ContractImageUrl,Notes)
                VALUES(?,?,?,?,?,?,N'Ảnh chụp lúc giao xe')
                """)) {
                p.setInt(1,s.bookingId());p.setInt(2,s.staffId());p.setString(3,photos.citizenIdImage());p.setString(4,photos.licenseImage());p.setString(5,depImg);
                p.setString(6,photos.contractImage());
                p.setQueryTimeout(15);
                if(p.executeUpdate()!=1) throw new SQLException("Contract evidence insert failed");
            }
    }

    /** true nếu đã có hồ sơ hợp đồng đầy đủ; hồ sơ thiếu ảnh không thể bổ sung ở đây vì BookingId là UNIQUE. */
    private boolean evidenceRow(Connection c,int bookingId) throws SQLException {
        try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM RentalContractEvidences WHERE BookingId=?")) {
            p.setInt(1,bookingId); p.setQueryTimeout(15);
            try(ResultSet r=p.executeQuery()) { if(!r.next()) return false; }
        }
        if(!hasEvidence(c,bookingId)) throw new IllegalArgumentException("Hồ sơ hợp đồng hiện có bị thiếu ảnh. Liên hệ quản lý để xử lý.");
        return true;
    }

    public boolean evidenceOnFile(int bookingId) throws Exception {
        try(Connection c=getConnection()) { return evidenceRow(c,bookingId); }
    }

    /** Hồ sơ đã lưu để hiển thị lại: khóa ảnh hợp đồng/CCCD/GPLX và ảnh xe theo góc chụp. */
    public Map<String,Object> handoverRecord(int bookingId,int inspectionId) throws Exception {
        Map<String,Object> record=new LinkedHashMap<>();
        Map<String,String> photos=new LinkedHashMap<>();
        try(Connection c=getConnection()) {
            try(PreparedStatement p=c.prepareStatement("SELECT ContractImageUrl,CitizenIdImageUrl,LicenseImageUrl,UploadedAt,Notes FROM RentalContractEvidences WHERE BookingId=?")) {
                p.setInt(1,bookingId); p.setQueryTimeout(15);
                try(ResultSet r=p.executeQuery()) {
                    if(r.next()) {
                        record.put("contract",r.getString("ContractImageUrl")); record.put("citizen",r.getString("CitizenIdImageUrl"));
                        record.put("license",r.getString("LicenseImageUrl")); record.put("uploadedAt",r.getTimestamp("UploadedAt")); record.put("notes",r.getString("Notes"));
                    }
                }
            }
            try(PreparedStatement p=c.prepareStatement("SELECT PhotoAngle,ImageUrl FROM InspectionImages WHERE InspectionId=? ORDER BY ImageId")) {
                p.setInt(1,inspectionId); p.setQueryTimeout(15);
                try(ResultSet r=p.executeQuery()) { while(r.next()) photos.put(r.getString("PhotoAngle"),r.getString("ImageUrl")); }
            }
        }
        record.put("photos",photos);
        return record;
    }

}
