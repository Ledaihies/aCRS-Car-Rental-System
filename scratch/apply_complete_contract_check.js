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

updateFile('src/main/java/com/swp391/acrs/controller/CompleteContractServlet.java', (c) => {
    // 1. mark_cleaned
    const oldCleaned = `                if (vehicleDAO.updateVehicleStatus(vId, "Available")) {
                    session.setAttribute("successMessage", "Đã hoàn tất dọn dẹp vệ sinh và chuyển trạng thái xe (Đơn #" + (bCode != null ? bCode : vId) + ") về Sẵn sàng (Available - BR-76)!");`;

    const newCleaned = `                com.swp391.acrs.model.Vehicle vEnt = vehicleDAO.getVehicleEntityById(vId);
                boolean isInspOverdue = (vEnt != null && vEnt.getInspectionDate() != null && !vEnt.getInspectionDate().after(new java.util.Date()));
                String nextStatus = isInspOverdue ? "Maintenance" : "Available";
                if (vehicleDAO.updateVehicleStatus(vId, nextStatus)) {
                    session.setAttribute("successMessage", isInspOverdue
                            ? "Đã hoàn tất dọn xe. Tuy nhiên xe đã đến/quá hạn đăng kiểm nên được chuyển sang Bảo dưỡng (Maintenance) để kiểm định kỹ thuật!"
                            : "Đã hoàn tất dọn dẹp vệ sinh và chuyển trạng thái xe (Đơn #" + (bCode != null ? bCode : vId) + ") về Sẵn sàng (Available - BR-76)!");`;

    if (c.includes(oldCleaned)) {
        c = c.replace(oldCleaned, newCleaned);
        console.log("Updated CompleteContractServlet mark_cleaned");
    }

    // 2. complete contract
    const oldComplete = `            // Trả xe / hoàn tất hợp đồng -> Xe chuyển về trạng thái Sẵn sàng (Available)
            vehicleDAO.updateVehicleStatus(vehicleId, "Available");`;

    const newComplete = `            // Trả xe / hoàn tất hợp đồng -> Xe chuyển về Sẵn sàng hoặc Bảo dưỡng nếu quá hạn đăng kiểm
            com.swp391.acrs.model.Vehicle vComp = vehicleDAO.getVehicleEntityById(vehicleId);
            boolean isCompInspOverdue = (vComp != null && vComp.getInspectionDate() != null && !vComp.getInspectionDate().after(new java.util.Date()));
            vehicleDAO.updateVehicleStatus(vehicleId, isCompInspOverdue ? "Maintenance" : "Available");`;

    if (c.includes(oldComplete)) {
        c = c.replace(oldComplete, newComplete);
        console.log("Updated CompleteContractServlet complete contract");
    }
    return c;
});
