const fs = require('fs');
const file = 'src/main/java/com/swp391/acrs/controller/ReturnInspectionServlet.java';
let content = fs.readFileSync(file, 'utf8');

const t1 = `settlement.setSettlementStatus("StaffSettled");
            depositSettlementDAO.saveOrUpdateSettlement(settlement);`;
const r1 = `settlement.setSettlementStatus("StaffSettled");
            depositSettlementDAO.saveOrUpdateSettlement(settlement);
            bookingDAO.updateActualReturnTime(bookingId);`;

const t2 = `settlement.setSettlementStatus("StaffSettled");
        depositSettlementDAO.saveOrUpdateSettlement(settlement);`;
const r2 = `settlement.setSettlementStatus("StaffSettled");
        depositSettlementDAO.saveOrUpdateSettlement(settlement);
        bookingDAO.updateActualReturnTime(bookingId);`;

// Normalise newlines for replacement
const isCRLF = content.includes('\r\n');
const normalized = content.replace(/\r\n/g, '\n');

if (normalized.includes(t1) && normalized.includes(t2)) {
    let replaced = normalized.replace(t1, r1).replace(t2, r2);
    if (isCRLF) {
        replaced = replaced.replace(/\n/g, '\r\n');
    }
    fs.writeFileSync(file, replaced, 'utf8');
    console.log('Successfully updated ReturnInspectionServlet.java');
} else {
    console.error('Could not find targets', {
        hasT1: normalized.includes(t1),
        hasT2: normalized.includes(t2)
    });
}
