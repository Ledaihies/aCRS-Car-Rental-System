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

// 1. RentalExtensionBookingOption.java
updateFile('src/main/java/com/swp391/acrs/model/RentalExtensionBookingOption.java', (c) => {
    if (!c.includes('private Date inspectionDate;')) {
        c = c.replace('private Date nextBookingPickup;', 'private Date nextBookingPickup;\n    private Date inspectionDate;');
        const getterSetter = `    public Date getInspectionDate() { return inspectionDate; }
    public void setInspectionDate(Date inspectionDate) { this.inspectionDate = inspectionDate; }\n\n`;
        c = c.replace('    public Date getNextBookingPickup()', getterSetter + '    public Date getNextBookingPickup()');
        console.log("Updated RentalExtensionBookingOption.java");
    }
    return c;
});

// 2. RentalExtensionDAO.java
updateFile('src/main/java/com/swp391/acrs/dao/RentalExtensionDAO.java', (c) => {
    // In getCustomerActiveBookingOptions
    const oldSql1 = `SELECT b.BookingId, b.VehicleId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.RentalAmount, 
                   coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, 
                   rpc.BasePriceDaily, rpc.BasePriceHourly, 
                   (SELECT MIN(nb.PickupDateTime) FROM Bookings nb 
                    WHERE nb.VehicleId = b.VehicleId AND nb.BookingId != b.BookingId 
                      AND (nb.BookingStatus IN ('Confirmed', 'InProgress') OR (nb.BookingStatus = 'PendingPayment' AND nb.PaymentHoldExpiresAt > SYSDATETIME())) 
                      AND nb.PickupDateTime >= b.ReturnDateTime) AS NextBookingPickup, 
                   (SELECT COUNT(*) FROM RentalExtensions re WHERE re.BookingId = b.BookingId AND re.Status = 'Pending') AS PendingCount 
                   FROM Bookings b`;

    const newSql1 = `SELECT b.BookingId, b.VehicleId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.RentalAmount, 
                   coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, 
                   v.InspectionDate, 
                   rpc.BasePriceDaily, rpc.BasePriceHourly, 
                   (SELECT MIN(nb.PickupDateTime) FROM Bookings nb 
                    WHERE nb.VehicleId = b.VehicleId AND nb.BookingId != b.BookingId 
                      AND (nb.BookingStatus IN ('Confirmed', 'InProgress') OR (nb.BookingStatus = 'PendingPayment' AND nb.PaymentHoldExpiresAt > SYSDATETIME())) 
                      AND nb.PickupDateTime >= b.ReturnDateTime) AS NextBookingPickup, 
                   (SELECT COUNT(*) FROM RentalExtensions re WHERE re.BookingId = b.BookingId AND re.Status = 'Pending') AS PendingCount 
                   FROM Bookings b`;

    if (c.includes(oldSql1)) {
        c = c.replace(oldSql1, newSql1);
    }

    const oldPopulate1 = `opt.setLicensePlate(rs.getString("LicensePlate"));
                    opt.setRentalAmount(rs.getBigDecimal("RentalAmount"));`;
    const newPopulate1 = `opt.setLicensePlate(rs.getString("LicensePlate"));
                    opt.setInspectionDate(rs.getDate("InspectionDate"));
                    opt.setRentalAmount(rs.getBigDecimal("RentalAmount"));`;

    if (c.includes(oldPopulate1)) {
        c = c.replace(oldPopulate1, newPopulate1);
        console.log("Updated getCustomerActiveBookingOptions in RentalExtensionDAO");
    }

    // In getBookingPricing
    const oldSql2 = `SELECT b.BookingId, b.VehicleId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.RentalAmount, 
                   coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, 
                   rpc.BasePriceDaily, rpc.BasePriceHourly,`;
    const newSql2 = `SELECT b.BookingId, b.VehicleId, b.BookingCode, b.BookingStatus, b.PickupDateTime, b.ReturnDateTime, b.RentalAmount, 
                   coalesce(vm.ModelName, N'Xe thuê') AS CarName, coalesce(v.LicensePlate, N'Chưa gắn biển') AS LicensePlate, 
                   v.InspectionDate, 
                   rpc.BasePriceDaily, rpc.BasePriceHourly,`;

    if (c.includes(oldSql2)) {
        c = c.replace(oldSql2, newSql2);
    }
    const oldPopulate2 = `opt.setCarName(rs.getString("CarName"));
                    opt.setLicensePlate(rs.getString("LicensePlate"));
                    opt.setRentalAmount(rs.getBigDecimal("RentalAmount"));`;
    const newPopulate2 = `opt.setCarName(rs.getString("CarName"));
                    opt.setLicensePlate(rs.getString("LicensePlate"));
                    opt.setInspectionDate(rs.getDate("InspectionDate"));
                    opt.setRentalAmount(rs.getBigDecimal("RentalAmount"));`;

    if (c.includes(oldPopulate2)) {
        c = c.replace(oldPopulate2, newPopulate2);
        console.log("Updated getBookingPricing in RentalExtensionDAO");
    }

    return c;
});

// 3. customer-rental-extension.jsp
updateFile('src/main/webapp/views/customer-rental-extension.jsp', (c) => {
    const oldOpt = `data-nextbookingformatted="<fmt:formatDate value='\${b.nextBookingPickup}' pattern='dd/MM/yyyy HH:mm' />">`;
    const newOpt = `data-nextbookingformatted="<fmt:formatDate value='\${b.nextBookingPickup}' pattern='dd/MM/yyyy HH:mm' />"
                                                    data-insp="<fmt:formatDate value='\${b.inspectionDate}' pattern='yyyy-MM-dd' />"
                                                    data-insp-fmt="<fmt:formatDate value='\${b.inspectionDate}' pattern='dd/MM/yyyy' />">`;

    if (c.includes(oldOpt) && !c.includes('data-insp="<fmt:formatDate')) {
        c = c.replace(oldOpt, newOpt);
        console.log("Updated option data-insp attributes in customer-rental-extension.jsp");
    }

    const oldJsConflict = `            // Kiểm tra trùng lịch với khách tiếp theo
            const conflictAlert = document.getElementById('conflictAlert');
            const conflictAlertMsg = document.getElementById('conflictAlertMsg');
            const submitBtn = document.getElementById('submitBtn');

            let hasConflict = false;`;

    const newJsConflict = `            // Kiểm tra trùng lịch với khách tiếp theo & hạn đăng kiểm của xe
            const conflictAlert = document.getElementById('conflictAlert');
            const conflictAlertMsg = document.getElementById('conflictAlertMsg');
            const submitBtn = document.getElementById('submitBtn');

            let hasConflict = false;
            const inspDateStr = selected.getAttribute('data-insp');
            const inspFmt = selected.getAttribute('data-insp-fmt');
            if (inspDateStr && inspDateStr.trim() !== '') {
                const inspDate = new Date(inspDateStr.trim() + 'T23:59:59');
                if (newDate > inspDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerHTML = '<i class="fa-solid fa-triangle-exclamation"></i> <strong>Không thể gia hạn:</strong> Xe đến hạn đăng kiểm định kỳ vào ngày <strong>' + inspFmt + '</strong>. Theo Luật Giao thông đường bộ, phương tiện bắt buộc phải được đưa đi kiểm định đúng hạn và không thể gia hạn vượt quá mốc này.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                    return;
                }
            }`;

    if (c.includes(oldJsConflict) && !c.includes('inspDateStr')) {
        c = c.replace(oldJsConflict, newJsConflict);
        console.log("Updated conflict checking in customer-rental-extension.jsp");
    }
    return c;
});
