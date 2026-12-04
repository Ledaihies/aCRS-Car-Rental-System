const fs = require('fs');

// 1. BookingDAO.java
let bookingDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/BookingDAO.java', 'utf8');

const oldB1 = `"  AND (v.InspectionDate IS NULL OR v.InspectionDate NOT BETWEEN CAST(? AS DATE) AND CAST(? AS DATE)) " +`;
const newB1 = `"  AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(? AS DATE)) " +`;
if (bookingDao.includes(oldB1)) {
    bookingDao = bookingDao.replace(oldB1, newB1);
} else {
    console.warn("oldB1 not found in BookingDAO");
}

const oldParams = `            ps.setInt(1, modelId);
            ps.setTimestamp(2, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(5, new java.sql.Timestamp(returnDate.getTime()));
            ps.setInt(6, preferredVehicleId);
            ps.setInt(7, preferredVehicleId);`;

const newParams = `            ps.setInt(1, modelId);
            ps.setTimestamp(2, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));
            ps.setInt(5, preferredVehicleId);
            ps.setInt(6, preferredVehicleId);`;

if (bookingDao.includes(oldParams)) {
    bookingDao = bookingDao.replace(oldParams, newParams);
} else {
    console.warn("oldParams not found in BookingDAO");
}

const oldModelHolding = `        String sql = "SELECT COUNT(*) FROM Vehicles v " +
                     "WHERE v.ModelId = ? " +
                     "  AND EXISTS ( " +
                     "      SELECT 1 FROM Bookings bk " +
                     "      WHERE bk.VehicleId = v.VehicleId " +
                     "        AND bk.BookingStatus = 'PendingPayment' " +
                     "        AND bk.PaymentHoldExpiresAt > SYSDATETIME() " +
                     "        AND ? < bk.ReturnDateTime " +
                     "        AND ? > bk.PickupDateTime " +
                     "  )";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, modelId);
            ps.setTimestamp(2, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));`;

const newModelHolding = `        String sql = "SELECT COUNT(*) FROM Vehicles v " +
                     "WHERE v.ModelId = ? " +
                     "  AND v.VehicleStatus NOT IN ('Deleted', 'Inactive', 'Maintenance') " +
                     "  AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(? AS DATE)) " +
                     "  AND EXISTS ( " +
                     "      SELECT 1 FROM Bookings bk " +
                     "      WHERE bk.VehicleId = v.VehicleId " +
                     "        AND bk.BookingStatus = 'PendingPayment' " +
                     "        AND bk.PaymentHoldExpiresAt > SYSDATETIME() " +
                     "        AND ? < bk.ReturnDateTime " +
                     "        AND ? > bk.PickupDateTime " +
                     "  )";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, modelId);
            ps.setTimestamp(2, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(3, new java.sql.Timestamp(pickup.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));`;

if (bookingDao.includes(oldModelHolding)) {
    bookingDao = bookingDao.replace(oldModelHolding, newModelHolding);
} else {
    console.warn("oldModelHolding not found in BookingDAO");
}

fs.writeFileSync('src/main/java/com/swp391/acrs/dao/BookingDAO.java', bookingDao, 'utf8');
console.log("Updated BookingDAO.java");

// 2. VehicleDAO.java
let vehicleDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/VehicleDAO.java', 'utf8');
const oldV1 = `        if (hasDateFilter) {
            sql.append("         AND (v.InspectionDate IS NULL OR v.InspectionDate NOT BETWEEN CAST(? AS DATE) AND CAST(? AS DATE)) ");
            timeParams.add(pDate);
            timeParams.add(rDate);
        }`;
const newV1 = `        if (hasDateFilter) {
            sql.append("         AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(? AS DATE)) ");
            timeParams.add(rDate);
        } else {
            sql.append("         AND (v.InspectionDate IS NULL OR v.InspectionDate > CAST(SYSDATETIME() AS DATE)) ");
        }`;
if (vehicleDao.includes(oldV1)) {
    vehicleDao = vehicleDao.replace(oldV1, newV1);
    fs.writeFileSync('src/main/java/com/swp391/acrs/dao/VehicleDAO.java', vehicleDao, 'utf8');
    console.log("Updated VehicleDAO.java");
} else {
    console.warn("oldV1 not found in VehicleDAO");
}

// 3. InspectionReportDAO.java
let inspReportDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/InspectionReportDAO.java', 'utf8');
const oldIrSql = `              AND (v.InspectionDate IS NULL OR CAST(v.InspectionDate AS DATE) NOT BETWEEN CAST(? AS DATE) AND CAST(? AS DATE))
              AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.ActualReturnDateTime IS NULL
                  AND (b.BookingStatus = 'InProgress'
                    OR ((b.BookingStatus = 'Confirmed' OR (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME()))
                        AND b.PickupDateTime < ? AND b.ReturnDateTime > ?)))`;

const newIrSql = `              AND (v.InspectionDate IS NULL OR CAST(v.InspectionDate AS DATE) > CAST(? AS DATE))
              AND NOT EXISTS (SELECT 1 FROM Bookings b WHERE b.VehicleId = v.VehicleId AND b.ActualReturnDateTime IS NULL
                  AND (b.BookingStatus = 'InProgress'
                    OR ((b.BookingStatus = 'Confirmed' OR (b.BookingStatus = 'PendingPayment' AND b.PaymentHoldExpiresAt > SYSDATETIME()))
                        AND b.PickupDateTime < ? AND b.ReturnDateTime > ?)))`;

const oldIrParams = `            ps.setInt(1, modelId);
            ps.setInt(2, bookedVehicleId);
            ps.setTimestamp(3, new java.sql.Timestamp(pickupDate.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(5, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(6, new java.sql.Timestamp(pickupDate.getTime()));`;

const newIrParams = `            ps.setInt(1, modelId);
            ps.setInt(2, bookedVehicleId);
            ps.setTimestamp(3, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(4, new java.sql.Timestamp(returnDate.getTime()));
            ps.setTimestamp(5, new java.sql.Timestamp(pickupDate.getTime()));`;

if (inspReportDao.includes(oldIrSql) && inspReportDao.includes(oldIrParams)) {
    inspReportDao = inspReportDao.replace(oldIrSql, newIrSql).replace(oldIrParams, newIrParams);
    fs.writeFileSync('src/main/java/com/swp391/acrs/dao/InspectionReportDAO.java', inspReportDao, 'utf8');
    console.log("Updated InspectionReportDAO.java");
} else {
    console.warn("oldIrSql or oldIrParams not found in InspectionReportDAO");
}

// 4. VehicleSwapDAO.java
let swapDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/VehicleSwapDAO.java', 'utf8');
const oldSwapCandidate = `              AND (n.InspectionDate IS NULL OR n.InspectionDate NOT BETWEEN CAST(b.PickupDateTime AS DATE) AND CAST(b.ReturnDateTime AS DATE))`;
const newSwapCandidate = `              AND (n.InspectionDate IS NULL OR n.InspectionDate > CAST(b.ReturnDateTime AS DATE))`;
const oldSwapCheck = `                        java.sql.Date inspection=r.getDate("InspectionDate");
                        if(inspection!=null && !inspection.toLocalDate().isBefore(pickup.toLocalDateTime().toLocalDate())
                                && !inspection.toLocalDate().isAfter(returned.toLocalDateTime().toLocalDate()))
                            throw new IllegalArgumentException("Xe được chọn có lịch đăng kiểm trong thời gian thuê.");`;
const newSwapCheck = `                        java.sql.Date inspection=r.getDate("InspectionDate");
                        if(inspection!=null && !inspection.toLocalDate().isAfter(returned.toLocalDateTime().toLocalDate()))
                            throw new IllegalArgumentException("Xe được chọn có hạn đăng kiểm trùng hoặc hết hạn trong thời gian thuê.");`;

if (swapDao.includes(oldSwapCandidate)) {
    swapDao = swapDao.replace(oldSwapCandidate, newSwapCandidate);
}
if (swapDao.includes(oldSwapCheck)) {
    swapDao = swapDao.replace(oldSwapCheck, newSwapCheck);
}
fs.writeFileSync('src/main/java/com/swp391/acrs/dao/VehicleSwapDAO.java', swapDao, 'utf8');
console.log("Updated VehicleSwapDAO.java");

// 5. RentalExtensionDAO.java
let extDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/RentalExtensionDAO.java', 'utf8');
const inspHelper = `
    /**
     * Lấy ngày hết hạn đăng kiểm của xe gán với đơn đặt xe để chặn gia hạn nếu trùng/quá hạn đăng kiểm.
     */
    public java.sql.Date getVehicleInspectionDateByBookingId(int bookingId) {
        String sql = "SELECT v.InspectionDate FROM Bookings b JOIN Vehicles v ON b.VehicleId = v.VehicleId WHERE b.BookingId = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDate("InspectionDate");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
`;

if (!extDao.includes("getVehicleInspectionDateByBookingId")) {
    const anchor = `public class RentalExtensionDAO extends DBContext {`;
    extDao = extDao.replace(anchor, anchor + "\n" + inspHelper);
}

const oldReviewApprove = `            if ("Approved".equalsIgnoreCase(decision)) {
                try (PreparedStatement psBook = con.prepareStatement(updateBookingSql)) {`;
const newReviewApprove = `            if ("Approved".equalsIgnoreCase(decision)) {
                java.sql.Date inspDate = getVehicleInspectionDateByBookingId(ext.getBookingId());
                if (inspDate != null) {
                    java.time.LocalDate inspLocalDate = inspDate.toLocalDate();
                    java.time.LocalDate reqLocalDate = new java.sql.Date(ext.getRequestedReturnDateTime().getTime()).toLocalDate();
                    if (!inspLocalDate.isAfter(reqLocalDate)) {
                        con.rollback();
                        return false;
                    }
                }
                try (PreparedStatement psBook = con.prepareStatement(updateBookingSql)) {`;

if (extDao.includes(oldReviewApprove)) {
    extDao = extDao.replace(oldReviewApprove, newReviewApprove);
}
fs.writeFileSync('src/main/java/com/swp391/acrs/dao/RentalExtensionDAO.java', extDao, 'utf8');
console.log("Updated RentalExtensionDAO.java");

// 6. CustomerExtensionServlet.java
let custExt = fs.readFileSync('src/main/java/com/swp391/acrs/controller/CustomerExtensionServlet.java', 'utf8');
const oldCustConflict = `        // KIỂM TRA TRÙNG LỊCH: Đảm bảo trong khoảng thời gian gia hạn này xe không có ai đặt trước`;
const newCustInspCheck = `        // KIỂM TRA HẠN ĐĂNG KIỂM XE: Không cho phép gia hạn nếu thời gian trả xe mới trùng hoặc vượt quá hạn đăng kiểm
        java.sql.Date inspectionDate = rentalExtensionDAO.getVehicleInspectionDateByBookingId(bookingId);
        if (inspectionDate != null) {
            java.time.LocalDate inspLocalDate = inspectionDate.toLocalDate();
            java.time.LocalDate reqLocalDate = new java.sql.Date(requestedDateTime.getTime()).toLocalDate();
            if (!inspLocalDate.isAfter(reqLocalDate)) {
                SimpleDateFormat displayFmt = new SimpleDateFormat("dd/MM/yyyy");
                if (session != null) {
                    session.setAttribute("errorMessage", "Không thể gia hạn: Xe đến hạn đăng kiểm định kỳ vào ngày " 
                            + displayFmt.format(inspectionDate) 
                            + ". Theo quy định an toàn giao thông đường bộ, phương tiện bắt buộc phải đưa đi kiểm định đúng hạn và không được phép gia hạn chuyến đi.");
                }
                response.sendRedirect(request.getContextPath() + "/customer/rental-extension");
                return;
            }
        }

        // KIỂM TRA TRÙNG LỊCH: Đảm bảo trong khoảng thời gian gia hạn này xe không có ai đặt trước`;

if (custExt.includes(oldCustConflict) && !custExt.includes("KIỂM TRA HẠN ĐĂNG KIỂM XE")) {
    custExt = custExt.replace(oldCustConflict, newCustInspCheck);
    fs.writeFileSync('src/main/java/com/swp391/acrs/controller/CustomerExtensionServlet.java', custExt, 'utf8');
    console.log("Updated CustomerExtensionServlet.java");
}

// 7. VehicleMaintenanceDAO.java: Update inspection date unlock to Available
let vmDao = fs.readFileSync('src/main/java/com/swp391/acrs/dao/VehicleMaintenanceDAO.java', 'utf8');
const oldVmInspCommit = `                    psM.executeUpdate();
                }
                conn.commit();`;
const newVmInspCommit = `                    psM.executeUpdate();
                }
                Map<String, Object> vehicle = lockVehicle(conn, vehicleId);
                if ("Maintenance".equals(vehicle.get("VehicleStatus")) && !hasOtherInProgress(conn, vehicleId, -1)) {
                    setVehicleStatus(conn, vehicleId, "Available");
                }
                conn.commit();`;

if (vmDao.includes(oldVmInspCommit)) {
    vmDao = vmDao.replace(oldVmInspCommit, newVmInspCommit);
    fs.writeFileSync('src/main/java/com/swp391/acrs/dao/VehicleMaintenanceDAO.java', vmDao, 'utf8');
    console.log("Updated VehicleMaintenanceDAO.java");
}
