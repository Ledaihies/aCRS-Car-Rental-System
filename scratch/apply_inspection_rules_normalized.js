const fs = require('fs');

function updateFile(file, fn) {
    let content = fs.readFileSync(file, 'utf8');
    const isCrlf = content.includes('\r\n');
    let normalized = content.replace(/\r\n/g, '\n');
    let updated = fn(normalized);
    if (isCrlf) {
        updated = updated.replace(/\r?\n/g, '\r\n');
    }
    fs.writeFileSync(file, updated, 'utf8');
}

// 1. BookingDAO.java
updateFile('src/main/java/com/swp391/acrs/dao/BookingDAO.java', (c) => {
    // update parameters in findAvailableVehicleForModel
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

    if (c.includes(oldParams)) {
        c = c.replace(oldParams, newParams);
        console.log("Updated BookingDAO params");
    } else {
        console.warn("oldParams not found in BookingDAO");
    }

    // update isModelHolding
    const oldHolding = `        String sql = "SELECT COUNT(*) FROM Vehicles v " +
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

    const newHolding = `        String sql = "SELECT COUNT(*) FROM Vehicles v " +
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

    if (c.includes(oldHolding)) {
        c = c.replace(oldHolding, newHolding);
        console.log("Updated isModelHolding in BookingDAO");
    } else {
        console.warn("oldHolding not found in BookingDAO");
    }
    return c;
});

// 2. VehicleDAO.java
updateFile('src/main/java/com/swp391/acrs/dao/VehicleDAO.java', (c) => {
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
    if (c.includes(oldV1)) {
        c = c.replace(oldV1, newV1);
        console.log("Updated VehicleDAO searchVehicles");
    } else {
        console.warn("oldV1 not found in VehicleDAO");
    }
    return c;
});

// 3. InspectionReportDAO.java
updateFile('src/main/java/com/swp391/acrs/dao/InspectionReportDAO.java', (c) => {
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

    if (c.includes(oldIrSql)) {
        c = c.replace(oldIrSql, newIrSql);
        console.log("Updated InspectionReportDAO sql");
    } else {
        console.warn("oldIrSql not found");
    }
    if (c.includes(oldIrParams)) {
        c = c.replace(oldIrParams, newIrParams);
        console.log("Updated InspectionReportDAO params");
    } else {
        console.warn("oldIrParams not found");
    }
    return c;
});

// 4. VehicleMaintenanceDAO.java
updateFile('src/main/java/com/swp391/acrs/dao/VehicleMaintenanceDAO.java', (c) => {
    // 1) auto unlock when inspection updated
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

    if (c.includes(oldVmInspCommit)) {
        c = c.replace(oldVmInspCommit, newVmInspCommit);
        console.log("Updated VehicleMaintenanceDAO unlock");
    }

    // 2) auto-sync overdue inspection in inspectionDueSoon
    const oldDueSoonHead = `    public List<Map<String, Object>> inspectionDueSoon(int thresholdDays) throws Exception {`;
    const newDueSoonHead = `    public List<Map<String, Object>> inspectionDueSoon(int thresholdDays) throws Exception {
        try (Connection connSync = getConnection();
             PreparedStatement psSync = connSync.prepareStatement(
                     "UPDATE Vehicles SET VehicleStatus = 'Maintenance' WHERE VehicleStatus = 'Available' AND InspectionDate IS NOT NULL AND InspectionDate <= CAST(SYSDATETIME() AS DATE)")) {
            psSync.executeUpdate();
        } catch (Exception ignored) {}`;

    if (c.includes(oldDueSoonHead) && !c.includes("connSync")) {
        c = c.replace(oldDueSoonHead, newDueSoonHead);
        console.log("Updated VehicleMaintenanceDAO auto-sync overdue inspection");
    }
    return c;
});

// 5. ReturnInspectionServlet.java
updateFile('src/main/java/com/swp391/acrs/controller/ReturnInspectionServlet.java', (c) => {
    const oldReturnStatus = `        // Chuyển trạng thái xe: Nếu xe sạch -> Available; nếu bẩn -> Cleaning; nếu có khấu hao tổn thất sự cố -> Maintenance
        // Trả xe hoàn tất -> Xe chuyển về trạng thái Sẵn sàng (Available)
        vehicleDAO.updateVehicleStatus(vehicleId, "Cleaning");`;

    const newReturnStatus = `        // Chuyển trạng thái xe: Nếu xe đã đến/quá hạn đăng kiểm -> Maintenance để đi kiểm định kỹ thuật
        com.swp391.acrs.model.Vehicle vReturned = vehicleDAO.getVehicleEntityById(vehicleId);
        if (vReturned != null && vReturned.getInspectionDate() != null && !vReturned.getInspectionDate().after(new java.util.Date())) {
            vehicleDAO.updateVehicleStatus(vehicleId, "Maintenance");
        } else {
            vehicleDAO.updateVehicleStatus(vehicleId, "Cleaning");
        }`;

    if (c.includes(oldReturnStatus)) {
        c = c.replace(oldReturnStatus, newReturnStatus);
        console.log("Updated ReturnInspectionServlet status transition on return");
    } else {
        console.warn("oldReturnStatus not found in ReturnInspectionServlet");
    }
    return c;
});
