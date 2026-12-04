const fs = require('fs');

const xmlPath = 'scratch/srs_extracted/word/document.xml';
let xml = fs.readFileSync(xmlPath, 'utf8');

function escapeXml(str) {
    if (!str) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

function buildSpanRow(lbl, val) {
    let lines = Array.isArray(val) ? val : String(val).split('\n');
    let pXml = lines.map(l =>
        `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(l)}</w:t></w:r></w:p>`
    ).join('');

    return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>` +
        `<w:tc><w:tcPr><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="cccccc" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders>` +
        `<w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(lbl)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:gridSpan w:val="3"/><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders>` +
        `<w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        pXml + `</w:tc></w:tr>`;
}

function buildCell2Col(lbl, val, lblBold, valBold, w1, w2) {
    return `<w:tc><w:tcPr><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="cccccc" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders><w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="${lblBold ? 1 : 0}"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(lbl)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders><w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="${valBold ? 1 : 0}"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(val)}</w:t></w:r></w:p></w:tc>`;
}

function buildSpecTable(spec) {
    const {
        num, title, ucCode, createdBy, dateCreated,
        primaryActor, secondaryActors, trigger, description,
        preconditions, postconditions, normalFlow,
        alternativeFlows, exceptions, priority,
        frequency, businessRules, otherInfo, assumptions
    } = spec;

    let out = `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000">` +
        `<w:pPr><w:pStyle w:val="Heading3"/><w:spacing w:after="120" w:before="240" w:line="240" w:lineRule="auto"/>` +
        `<w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:bCs w:val="1"/><w:color w:val="000000"/><w:sz w:val="22"/><w:szCs w:val="22"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:bCs w:val="1"/><w:sz w:val="22"/><w:szCs w:val="22"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(num)} ${escapeXml(title)}</w:t></w:r></w:p>`;

    out += `<w:tbl><w:tblPr><w:tblStyle w:val="Table74"/><w:tblW w:w="9060.0" w:type="dxa"/><w:jc w:val="left"/>` +
        `<w:tblBorders><w:top w:color="000000" w:space="0" w:sz="0" w:val="nil"/><w:left w:color="000000" w:space="0" w:sz="0" w:val="nil"/><w:bottom w:color="000000" w:space="0" w:sz="0" w:val="nil"/><w:right w:color="000000" w:space="0" w:sz="0" w:val="nil"/><w:insideH w:color="000000" w:space="0" w:sz="0" w:val="nil"/><w:insideV w:color="000000" w:space="0" w:sz="0" w:val="nil"/></w:tblBorders>` +
        `<w:tblLayout w:type="fixed"/><w:tblLook w:val="0600"/></w:tblPr>` +
        `<w:tblGrid><w:gridCol w:w="1695"/><w:gridCol w:w="3195"/><w:gridCol w:w="2445"/><w:gridCol w:w="1725"/><w:tblGridChange w:id="0"><w:tblGrid><w:gridCol w:w="1695"/><w:gridCol w:w="3195"/><w:gridCol w:w="2445"/><w:gridCol w:w="1725"/></w:tblGrid></w:tblGridChange></w:tblGrid>`;

    // Row 0: Title span 4
    out += `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:trHeight w:val="375" w:hRule="atLeast"/><w:tblHeader w:val="0"/></w:trPr>` +
        `<w:tc><w:tcPr><w:gridSpan w:val="4"/><w:tcBorders><w:top w:color="cccccc" w:space="0" w:sz="4" w:val="single"/><w:left w:color="cccccc" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders>` +
        `<w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar><w:vAlign w:val="bottom"/></w:tcPr>` +
        `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:bCs w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:bCs w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(ucCode)} - ${escapeXml(title)}</w:t></w:r></w:p></w:tc></w:tr>`;

    // Row 1: Created By & Date Created
    out += `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:trHeight w:val="315" w:hRule="atLeast"/><w:tblHeader w:val="0"/></w:trPr>` +
        buildCell2Col('Created By', createdBy, true, false, '1695', '3195') +
        buildCell2Col('Date Created', dateCreated, true, false, '2445', '1725') +
        `</w:tr>`;

    // Row 2: Primary Actor & Secondary Actors
    out += `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:trHeight w:val="315" w:hRule="atLeast"/><w:tblHeader w:val="0"/></w:trPr>` +
        buildCell2Col('Primary Actor', primaryActor, true, false, '1695', '3195') +
        buildCell2Col('Secondary Actors', secondaryActors, true, false, '2445', '1725') +
        `</w:tr>`;

    out += buildSpanRow('Trigger', trigger);
    out += buildSpanRow('Description', description);
    out += buildSpanRow('Preconditions', preconditions);
    out += buildSpanRow('Postconditions', postconditions);
    out += buildSpanRow('Normal Flow', normalFlow);
    out += buildSpanRow('Alternative Flows', alternativeFlows);
    out += buildSpanRow('Exceptions', exceptions);
    out += buildSpanRow('Priority', priority);
    out += buildSpanRow('Frequency of Use', frequency);
    out += buildSpanRow('Business Rules', businessRules);
    out += buildSpanRow('Other Information', otherInfo);
    out += buildSpanRow('Assumptions', assumptions);

    out += `</w:tbl>`;
    return out;
}

const uc73Updated = {
    num: '4.1.73',
    title: 'Manage Fleet Periodic 10,000 km Maintenance & Vehicle Registration Inspection',
    ucCode: 'UC73',
    createdBy: 'SWP391 Team',
    dateCreated: '06/11/2026',
    primaryActor: 'Staff, Manager',
    secondaryActors: 'None',
    trigger: '1. Automated alert triggered when vehicle ODO approaches or exceeds the 10,000 km periodic maintenance cycle (RemainingKm <= 1,000 km). 2. Automated 30-day early notification triggered when vehicle registration inspection date (InspectionDate) approaches expiration (<= 30 days) or is overdue. 3. Staff accesses "/staff/maintenance" or Manager accesses "/manager/maintenance".',
    description: 'Manages the complete lifecycle of periodic 10,000 km fleet maintenance and integrated vehicle registration inspection (Đăng kiểm xe). Maintenance is strictly evaluated on a fixed 10,000 km ODO cycle (no 6-month interval). When a vehicle reaches within 1,000 km of its 10,000 km mark, the system flags the vehicle for garage servicing. Concurrently, the system integrates vehicle inspection monitoring, alerting Staff and Manager 30 days prior to registration certificate expiration (InspectionDate) with visual severity tags (Overdue/Forbidden to drive, Expiring Today, Approaching Expiration). Staff can lock vehicles to maintenance, perform technical acceptance sign-off with garage invoices, and update inspection certificates with new validity dates (+6M, +12M, +24M) and inspection fees, which automatically record into technical financial accounting.',
    preconditions: '1. Staff or Manager is authenticated. 2. Vehicle exists in the fleet and is not actively rented out on an active trip.',
    postconditions: 'Success: Periodic maintenance record is saved with status "Completed", NextDueOdo updated (+10,000 km), or vehicle InspectionDate updated to new validity date with inspection cost logged into technical accounting, and vehicle returned to "Available".\nFailure: Validation errors displayed; vehicle remains locked or flagged until technical/inspection compliance is completed.',
    normalFlow: [
        '1. System evaluates vehicle current ODO against (LastServiceOdo + 10,000 km). When RemainingKm <= 1,000 km or overdue, system surfaces automated maintenance alert.',
        '2. Concurrently, system calculates DATEDIFF(day, SYSDATETIME(), v.InspectionDate). When RemainingDays <= 30 or overdue (< 0), system surfaces prominent registration inspection alert.',
        '3. Staff opens "Bảo dưỡng & Nghiệm thu xe" (/staff/maintenance) and reviews pending maintenance and registration inspection lists.',
        '4. For maintenance: Staff clicks "Đưa vào bảo dưỡng" to send vehicle to partner garage; vehicle transitions to "Maintenance" status.',
        '5. When garage completes servicing, Staff inspects vehicle and clicks "Nghiệm thu kỹ thuật".',
        '6. Staff enters actual verified ODO, Next Due ODO (+10,000 km), maintenance fee, extra parts costs, and completion date.',
        '7. Staff uploads photo of official garage repair invoice/receipt and clicks "Xác nhận nghiệm thu & Mở xe".',
        '8. The system updates vehicle NextDueOdo, saves completed maintenance log, and restores vehicle to "Available".',
        '9. Manager accesses "/manager/maintenance" to audit technical expenses, invoice proof, and vehicle inspection compliance.'
    ],
    alternativeFlows: [
        'A1 — Unexpected Repair (Bảo dưỡng đột xuất): Staff clicks "Tạo lịch bảo dưỡng" to record emergency repairs (e.g. flat tire, dead battery, AC recharge).',
        'A2 — Vehicle Registration Inspection Renewal (Cập nhật đăng kiểm): For vehicles approaching inspection expiration (<= 30 days) or overdue, Staff or Manager clicks "Cập nhật đăng kiểm", selects extension duration (+6 tháng, +12 tháng, +24 tháng) or custom date, enters inspection & road maintenance fees, notes inspection center, and confirms. System updates Vehicles.InspectionDate and automatically logs a completed technical maintenance entry.',
        'A3 — Vehicle Currently Rented: If vehicle reaches 10,000 km during customer trip, system flags alert but postpones locking until return inspection is completed (BR-64).'
    ],
    exceptions: [
        'E1 — Vehicle Active Contract Conflict: System prevents locking vehicle to maintenance if an active InProgress contract is underway (BR-64).',
        'E2 — Invalid Inspection Date: New inspection date in the past is rejected.'
    ],
    priority: 'High',
    frequency: 'Daily / Regular',
    businessRules: 'BR-50, BR-58, BR-64',
    otherInfo: 'Implemented in StaffMaintenanceServlet, VehicleMaintenanceServlet, VehicleMaintenanceDAO, and MaintenanceRules.',
    assumptions: 'Standard vehicle maintenance cycle is strictly 10,000 km ODO. Registration inspection requires 30-day early notification per road transport regulations.'
};

// 1. Update Section 3.2 text
console.log('Updating Section 3.2...');
const sec32Search = 'Manage Fleet Periodic 10,000 km Maintenance &amp; Technical Acceptance Sign-Off';
const sec32Idx = xml.indexOf(sec32Search);
if (sec32Idx !== -1) {
    const rowStart = xml.lastIndexOf('<w:tr', sec32Idx);
    const rowEnd = xml.indexOf('</w:tr>', sec32Idx) + 7;
    const oldRow = xml.substring(rowStart, rowEnd);

    const newRow = `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>73</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>Manage Fleet Periodic 10,000 km Maintenance &amp; Vehicle Registration Inspection</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>Fleet Maintenance &amp; Technical Sign-off</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>Allows the system to automatically track vehicle odometer (ODO) against the fixed 10,000 km periodic cycle threshold (without a 6-month rule) and concurrently track vehicle registration inspection expiration dates (InspectionDate), alerting Staff and Manager 30 days prior to expiration. Allows Staff to place vehicle into garage maintenance (locking it from customer bookings), log maintenance service details, enter actual ODO and next service target (+10,000 km), record garage maintenance costs and optional extra parts expenses, upload photographic proof of garage bills/invoices, and execute technical sign-off to unlock the vehicle back to &quot;Available&quot; status. Also allows Staff and Manager to renew vehicle registration inspection validity dates (+6M, +12M, +24M), record inspection and road maintenance fees, and track compliance. Allows Managers to oversee fleet maintenance schedules, review technical expense reports, and audit maintenance invoices.</w:t></w:r></w:p></w:tc>` +
        `</w:tr>`;

    xml = xml.substring(0, rowStart) + newRow + xml.substring(rowEnd);
    console.log('Successfully updated UC 73 row in Section 3.2');
}

// 2. Update Section 4.1.73 block
console.log('Updating Section 4.1.73...');
const sec4Header = '4.1.73 Manage Fleet Periodic 10,000 km Maintenance';
const sec4Idx = xml.indexOf(sec4Header, 1000000);
if (sec4Idx !== -1) {
    const pStart = xml.lastIndexOf('<w:p', sec4Idx);
    const tblStart = xml.indexOf('<w:tbl>', pStart);
    const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;

    const newSpecXml = buildSpecTable(uc73Updated);
    xml = xml.substring(0, pStart) + newSpecXml + xml.substring(tblEnd);
    console.log('Successfully updated Section 4.1.73 spec table!');
}

// Write back
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Updated document.xml saved successfully.');
