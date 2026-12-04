const fs = require('fs');
let content = fs.readFileSync('src/main/java/com/swp391/acrs/dao/DailyLotInspectionDAO.java', 'utf8');

const target = `                    // Tự động tạo phiếu bảo dưỡng InProgress cho Quản lý & Kỹ thuật xưởng
                    String sqlMaint = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status) " +
                                     "VALUES (?, N'Thay thế bình ắc quy 12V (Phát hiện khi kiểm tra xe lưu bãi)', ?, 0.00, CAST(SYSDATETIME() AS date), ?, 'InProgress')";
                    try (PreparedStatement psMaint = conn.prepareStatement(sqlMaint)) {
                        psMaint.setInt(1, insp.getVehicleId());
                        psMaint.setInt(2, insp.getOdoReading());
                        psMaint.setInt(3, insp.getOdoReading() + 10000);
                        psMaint.executeUpdate();
                    }`;

const replacement = `                    // Tự động tạo phiếu bảo dưỡng InProgress cho Quản lý & Kỹ thuật xưởng
                    String actualMaintType = (maintenanceType != null && !maintenanceType.trim().isEmpty())
                            ? maintenanceType.trim()
                            : "Sự cố bãi / Thay thế bình ắc quy 12V";
                    String sqlMaint = "INSERT INTO VehicleMaintenances (VehicleId, MaintenanceType, OdoAtService, Cost, ServiceDate, NextDueOdo, Status) " +
                                     "VALUES (?, ?, ?, 0.00, CAST(SYSDATETIME() AS date), ?, 'InProgress')";
                    try (PreparedStatement psMaint = conn.prepareStatement(sqlMaint)) {
                        psMaint.setInt(1, insp.getVehicleId());
                        psMaint.setString(2, actualMaintType);
                        psMaint.setInt(3, insp.getOdoReading());
                        psMaint.setInt(4, insp.getOdoReading() + 10000);
                        psMaint.executeUpdate();
                    }`;

const normContent = content.replace(/\r\n/g, '\n');
const normTarget = target.replace(/\r\n/g, '\n');
const normReplacement = replacement.replace(/\r\n/g, '\n');

if (normContent.includes(normTarget)) {
    const updated = normContent.replace(normTarget, normReplacement);
    fs.writeFileSync('src/main/java/com/swp391/acrs/dao/DailyLotInspectionDAO.java', updated.replace(/\n/g, '\r\n'), 'utf8');
    console.log('SUCCESSFULLY_UPDATED');
} else {
    console.log('TARGET_NOT_FOUND');
}
