const fs = require('fs');

console.log('Reading extracted document.xml...');
let xml = fs.readFileSync('scratch/srs_extracted/word/document.xml', 'utf8');

// Helper to escape XML
function escapeXml(str) {
    if (!str) return '';
    return str.replace(/&/g, '&amp;')
              .replace(/</g, '&lt;')
              .replace(/>/g, '&gt;')
              .replace(/"/g, '&quot;')
              .replace(/'/g, '&apos;');
}

// -------------------------------------------------------------
// 1. GENERATE ROWS FOR SECTION 3.2 (Use Cases Table)
// -------------------------------------------------------------
function buildSec32Row(id, name, feature, desc) {
    return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>${escapeXml(id)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>${escapeXml(name)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>${escapeXml(feature)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr/><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Tahoma" w:cs="Tahoma" w:eastAsia="Tahoma" w:hAnsi="Tahoma"/><w:sz w:val="18"/><w:szCs w:val="18"/><w:rtl w:val="0"/></w:rPr><w:t>${escapeXml(desc)}</w:t></w:r></w:p></w:tc>` +
        `</w:tr>`;
}

// -------------------------------------------------------------
// 2. GENERATE FULL SPECIFICATION TABLE FOR SECTION 4
// -------------------------------------------------------------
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

    // Helper for rows spanning cols 2,3,4
    function buildSpanRow(label, paragraphs) {
        if (!Array.isArray(paragraphs)) paragraphs = [paragraphs];
        let pXml = paragraphs.map(p =>
            `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
            `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
            `<w:t xml:space="preserve">${escapeXml(p)}</w:t></w:r></w:p>`
        ).join('');

        return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>` +
            `<w:tc><w:tcPr><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="cccccc" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders><w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
            `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:bCs w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
            `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:bCs w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
            `<w:t xml:space="preserve">${escapeXml(label)}</w:t></w:r></w:p></w:tc>` +
            `<w:tc><w:tcPr><w:gridSpan w:val="3"/><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders><w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
            pXml + `</w:tc></w:tr>`;
    }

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

// -------------------------------------------------------------
// DEFINITION OF UC 71 TO 76
// -------------------------------------------------------------
const ucList = [
    {
        id: '71',
        name: 'Manage Daily Staff Shift & Shift Handover Reports',
        feature: 'Staff Operations & Shift Management',
        desc: 'Allows station staff on duty (Shift 1, 2, or 3) to view current shift activities (vehicles handed over, vehicles returned, idle inspections conducted), record closing station notes, review total collected cash/VietQR receipts, and officially submit the Shift Handover Report to Manager. Allows Managers to inspect, audit, and approve station shift closing reports.'
    },
    {
        id: '72',
        name: 'Emergency Vehicle Swap & Fleet Reassignment',
        feature: 'Vehicle Handover & Fleet Dispatch',
        desc: 'Allows station staff during pre-handover inspection to immediately swap an unready, mechanically defective, or damaged vehicle for an alternative available vehicle belonging to the same model or vehicle category/seat capacity at the station lot without canceling or recreating the contract, preserving rental pricing and recording audit evidence.'
    },
    {
        id: '73',
        name: 'Manage Fleet Periodic 10,000 km Maintenance & Technical Acceptance Sign-Off',
        feature: 'Fleet Maintenance & Technical Sign-off',
        desc: 'Allows the system to automatically track vehicle odometer (ODO) against 10,000 km periodic cycle thresholds and trigger automatic maintenance alerts. Allows Staff to place vehicle into garage maintenance (locking it from customer bookings), log maintenance service details, enter actual ODO and next service target (+10,000 km), record garage maintenance costs and optional extra parts expenses, upload photographic proof of garage bills/invoices, and execute technical sign-off to unlock the vehicle back to "Available" status. Allows Managers to oversee fleet maintenance schedules, review technical expense reports, and audit maintenance invoices.'
    },
    {
        id: '74',
        name: 'Manage Global System Configurations & Operational Business Rules',
        feature: 'System Administration',
        desc: 'Allows Administrator to configure and dynamically tune system-wide operational thresholds, including temporary booking reservation timeout (PaymentHoldMinutes = 15 mins), idle vehicle inspection warning intervals (7 days / 14 days), periodic maintenance cycle (10,000 km), cancellation penalty percentages, and customer support contact hotlines.'
    },
    {
        id: '75',
        name: 'Customer Post-Rental Trip Rating & Service Feedback',
        feature: 'Customer Experience & Quality Control',
        desc: 'Allows customers upon rental contract completion to submit a 1-to-5 star rating and feedback comments regarding vehicle cleanliness, driving experience, and staff handover service quality. Allows Managers to monitor service satisfaction scores.'
    },
    {
        id: '76',
        name: 'Real-Time Fleet Station Assignment & Staff Duty Tracking',
        feature: 'Human Resources & Station Operations',
        desc: 'Allows Managers to assign Staff members to designated rental stations/yards (Bãi xe trung tâm, etc.) and monitor on-duty presence per shift. Restricts staff operations to vehicles and bookings belonging to their assigned station.'
    }
];

const newSpecs = [
    {
        num: '4.1.71',
        title: 'Manage Daily Staff Shift & Shift Handover Reports',
        ucCode: 'UC71',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Staff, Manager',
        secondaryActors: 'None',
        trigger: '1. At end of work shift, Staff accesses "/staff/shift-report" to close the shift. 2. Manager accesses "/manager/shift-reports" to review and audit submitted shift reports.',
        description: 'Enables structured daily work shift management across 3 daily operational shifts (Shift 1: 06:00-14:00, Shift 2: 14:00-22:00, Shift 3: 22:00-06:00). Aggregates operational activities performed by staff during the shift (vehicles handed over, vehicles received, idle inspections conducted, incident damage reports logged). Totals up collected rental payments, deposits, and extra charges categorized by payment method (VietQR Napas 24/7 vs. Cash). Allows staff to submit handover notes and physical station yard checks. Allows Manager to inspect, audit, and sign off on shift reports.',
        preconditions: '1. Staff is authenticated and assigned to an active operational station. 2. Operational transactions or vehicle inspections took place during the current shift window.',
        postconditions: 'Success: A finalized StaffShiftReport record is generated with immutable audit counts, revenue tallies, and staff handover notes, transitioning to Submitted/Audited status. Yard vehicle counts are reconciled.\nFailure: Shift report remains in draft mode; warning displayed for unmatched cash balances.',
        normalFlow: [
            '1. Staff selects "Báo cáo ca" (/staff/shift-report) from the Staff Portal sidebar.',
            '2. The system determines the current operational shift (Shift 1, 2, or 3) and automatically aggregates shift metrics:',
            '   • Number of vehicle handovers completed.',
            '   • Number of vehicle returns inspected.',
            '   • Number of idle lot inspections performed.',
            '   • Total cashless payments collected via dynamic VietQR (MBBank).',
            '   • Total cash collections (if any) and extra charges.',
            '   • Station yard vehicle inventory snapshot (Available, Rented, Cleaning, Maintenance).',
            '3. Staff reviews the aggregated operational activity breakdown.',
            '4. Staff enters handover remarks and notes for the incoming shift staff (e.g. key handovers, pending return vehicles, garage deliveries).',
            '5. Staff clicks "Chốt ca & Nộp báo cáo" to submit the shift report.',
            '6. The system locks the shift report, saves timestamp, and notifies the Manager.',
            '7. Manager navigates to "/manager/shift-reports" to audit shift performance, review collected revenue breakdowns, and click "Phê duyệt đối soát ca" to confirm settlement.'
        ],
        alternativeFlows: [
            'A1 — Viewing Historical Shift Reports: Staff or Manager selects date filters to browse historical shift records and audit logs.',
            'A2 — Print Shift Summary: Actor clicks "In biên bản bàn giao ca" (window.print()) to generate standardized A4 shift documentation.'
        ],
        exceptions: [
            'E1 — Unassigned Staff Station: System displays error alert "Nhân viên chưa được phân công bãi xe trực" and prompts contacting Manager.'
        ],
        priority: 'High',
        frequency: 'Daily / 3 times per day',
        businessRules: 'BR-34, BR-35, BR-57',
        otherInfo: 'Implemented in StaffShiftReportServlet, ManagerShiftReportServlet, and StaffShiftReportDAO.',
        assumptions: 'Staff shifts adhere to the 3 company standard time windows.'
    },
    {
        num: '4.1.72',
        title: 'Emergency Vehicle Swap & Fleet Reassignment',
        ucCode: 'UC72',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Staff, Customer',
        secondaryActors: 'Manager',
        trigger: 'During pre-handover inspection (/staff/handover), Staff discovers an unready or defective vehicle (e.g. flat tire, dead battery, scratch damage) and needs an immediate alternative car for the customer.',
        description: 'Allows station staff to execute an instant, seamless vehicle replacement during handover. The system queries the station lot for available replacement vehicles of the same model or belonging to the same body type and seating capacity. Upon selection, the system reassigns the booking to the replacement vehicle, transfers the rental schedule without altering agreed rental pricing, logs the swap rationale, switches the defective vehicle to Maintenance, and enables staff to continue handover inspection with the new vehicle.',
        preconditions: '1. Booking is in Confirmed status and awaiting vehicle handover. 2. Station yard has at least one Available vehicle of the same model or eligible category.',
        postconditions: 'Success: Booking record is updated with the new VehicleId and LicensePlateSnapshot; defective vehicle is transitioned to Maintenance; replacement vehicle is reserved/rented; audit log records swap event.\nFailure: Swap aborted; customer retains original vehicle or booking is held until vehicle issue is resolved.',
        normalFlow: [
            '1. While performing pre-handover inspection (/staff/handover), Staff clicks "Đổi xe sự cố" (/staff/vehicle-swap?bookingId=...).',
            '2. The system retrieves the customer booking details and identifies the vehicle model, brand, transmission, and seat capacity.',
            '3. The system queries all currently "Available" vehicles located at the same station lot that match the model or category specifications.',
            '4. The system presents the list of eligible replacement vehicles with license plates, colors, current ODO, and fuel percentage.',
            '5. Staff selects the designated replacement vehicle and provides a mandatory reason (e.g. "Xe cũ bị non hơi / xước xát nặng trước giờ giao").',
            '6. Staff clicks "Xác nhận đổi xe".',
            '7. The system updates Booking.VehicleId, Booking.LicensePlateSnapshot, and Booking.VehicleModelSnapshot.',
            '8. The system updates the original vehicle status to "Maintenance" and assigns replacement vehicle to the active booking.',
            '9. The system redirects staff back to the Handover screen with the new vehicle pre-populated, allowing immediate checklist and photo capture.'
        ],
        alternativeFlows: [
            'A1 — No Replacement Available in Station Lot: System alerts Staff "Không có xe khả dụng cùng phân khúc tại bãi" and recommends contacting Manager for emergency dispatch or timeline adjustment.'
        ],
        exceptions: [
            'E1 — Booking Already Active / InProgress: Vehicle swap cannot be executed once handover agreement is finalized and vehicle has left the station.'
        ],
        priority: 'High',
        frequency: 'Low / As Needed',
        businessRules: 'BR-01, BR-18, BR-28, BR-50',
        otherInfo: 'Implemented in VehicleSwapServlet and VehicleSwapDAO.',
        assumptions: 'Replacement vehicle is parked at the same physical station.'
    },
    {
        num: '4.1.73',
        title: 'Manage Fleet Periodic 10,000 km Maintenance & Technical Acceptance Sign-Off',
        ucCode: 'UC73',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Staff, Manager',
        secondaryActors: 'None',
        trigger: '1. System triggers automated maintenance notification when vehicle ODO reaches or exceeds 10,000 km periodic cycle threshold. 2. Staff accesses "/staff/maintenance" to manage vehicle servicing. 3. Manager accesses "/manager/maintenance" to audit expenses.',
        description: 'Manages the complete lifecycle of periodic 10,000 km / 6-month vehicle maintenance and unexpected repairs. Odometer readings recorded at return inspections or daily lot checks automatically evaluate against the vehicle\'s maintenance cycle. When the vehicle reaches its cycle, the system flags the vehicle and prevents new bookings. Staff locks the vehicle into garage maintenance, logs service items, records final ODO and next service target (+10,000 km), enters basic service fees and unexpected parts costs, attaches photographic proof of garage invoices/bills, and performs technical acceptance sign-off to restore the vehicle to "Available" status. Manager monitors maintenance logs, cost summaries, and audit reports.',
        preconditions: '1. Staff or Manager is authenticated. 2. Vehicle exists in the fleet and is not actively rented out to a customer.',
        postconditions: 'Success: VehicleMaintenance record is saved with status "Completed", NextDueOdo is updated (+10,000 km), invoice photo stored, and vehicle status restored to "Available".\nFailure: Vehicle remains locked in "Maintenance" until valid inspection and garage verification are submitted.',
        normalFlow: [
            '1. System evaluates vehicle current ODO against (LastServiceOdo + 10,000 km). When RemainingKm <= 500 km or overdue, system surfaces automated maintenance alert.',
            '2. Staff opens "Bảo dưỡng & Nghiệm thu xe" (/staff/maintenance).',
            '3. Staff reviews the list of vehicles requiring periodic 10,000 km maintenance.',
            '4. Staff clicks "Đưa vào bảo dưỡng" to send the vehicle to the partner service garage; vehicle status transitions to "Maintenance".',
            '5. When garage completes servicing, Staff inspects the vehicle and clicks "Nghiệm thu kỹ thuật".',
            '6. Staff enters actual verified ODO, Next Due ODO (+10,000 km), periodic maintenance fee, any extra parts expenses, and completion date.',
            '7. Staff uploads a photograph of the official garage repair invoice / receipt.',
            '8. Staff clicks "Xác nhận nghiệm thu & Mở xe".',
            '9. The system validates inputs, saves the completed maintenance log, updates vehicle NextDueOdo, and sets vehicle status back to "Available".',
            '10. Manager accesses "/manager/maintenance" to review technical expense summaries, breakdown charts, and invoice evidence.'
        ],
        alternativeFlows: [
            'A1 — Unexpected Repair (Bảo dưỡng đột xuất): Staff clicks "Tạo lịch bảo dưỡng" to manually record unscheduled repairs (e.g. flat tire, dead 12V battery, air conditioner recharge).',
            'A2 — Vehicle Currently Rented: If vehicle reaches 10,000 km during customer trip, system flags alert but postpones locking until vehicle return inspection is completed (BR-64).'
        ],
        exceptions: [
            'E1 — Vehicle Active Contract Conflict: System prevents locking vehicle to maintenance if an active InProgress contract is underway.'
        ],
        priority: 'High',
        frequency: 'Daily / Regular',
        businessRules: 'BR-50, BR-58, BR-64',
        otherInfo: 'Implemented in StaffMaintenanceServlet, VehicleMaintenanceServlet, VehicleMaintenanceDAO, and MaintenanceRules.',
        assumptions: 'Authorized partner garages provide stamped itemized maintenance bills.'
    },
    {
        num: '4.1.74',
        title: 'Manage Global System Configurations & Operational Business Rules',
        ucCode: 'UC74',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Administrator',
        secondaryActors: 'None',
        trigger: 'Administrator navigates to "Cấu hình hệ thống" (/admin/system-configs) to adjust operational constants and business rules.',
        description: 'Provides the system administrator with a centralized configuration console to manage global operational thresholds without modifying code or restarting the application server. Configurable parameters include: Temporary Booking Reservation Timeout (PaymentHoldMinutes = 15 mins), Idle Vehicle Warning Thresholds (IdleAlertDays = 7 days, UrgentAlertDays = 14 days), Standard Periodic Maintenance Cycle (MaintenanceIntervalKm = 10,000 km), Cancellation Penalty Rates, and Customer Hotline/Support Contacts.',
        preconditions: '1. Actor is authenticated with Administrator role privileges.',
        postconditions: 'Success: Global configuration values in dbo.SystemConfigs are updated, and application caches are refreshed immediately.\nFailure: Invalid input values rejected with descriptive validation errors.',
        normalFlow: [
            '1. Administrator accesses "/admin/system-configs".',
            '2. The system retrieves and displays current configuration parameters categorized into Operational, Financial, and Station policies.',
            '3. Administrator adjusts parameter values (e.g. changing Payment Hold duration from 15 to 20 minutes, or adjusting idle care threshold).',
            '4. Administrator clicks "Lưu cấu hình hệ thống".',
            '5. The system validates format, range, and positive constraint rules.',
            '6. The system commits updates to dbo.SystemConfigs and writes an audit log record.',
            '7. System displays success notice: "Cập nhật tham số hệ thống thành công".'
        ],
        alternativeFlows: [
            'A1 — Reset to Factory Defaults: Administrator clicks "Khôi phục mặc định" to revert all configuration keys to standard system constants.'
        ],
        exceptions: [
            'E1 — Non-Admin Access: System denies access with HTTP 403 Forbidden.'
        ],
        priority: 'Medium',
        frequency: 'Monthly / As Needed',
        businessRules: 'BR-01, BR-10, BR-18, BR-58',
        otherInfo: 'Implemented in AdminSystemConfigServlet, SystemConfigDAO, and SystemConfigRules.',
        assumptions: 'System configs take immediate effect across all servlets and DAOs.'
    },
    {
        num: '4.1.75',
        title: 'Customer Post-Rental Trip Rating & Service Feedback',
        ucCode: 'UC75',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Customer',
        secondaryActors: 'Manager, Administrator',
        trigger: 'Customer navigates to a Completed booking on the "Chuyến đi của tôi" (/my-trips) page and clicks "Đánh giá chuyến đi".',
        description: 'Allows customers to evaluate their rental experience after a contract has been finalized and completed. Customers submit a 1-to-5 star overall rating, individual quality ratings (vehicle cleanliness, engine performance, staff service friendliness), and descriptive comments/feedback. Ratings are aggregated into vehicle model review scores and station staff performance audits.',
        preconditions: '1. Customer is logged in. 2. The target booking has status "Completed" and has not yet been reviewed.',
        postconditions: 'Success: Trip review is stored in dbo.TripReviews; average vehicle model rating is updated; review badge displayed on booking.\nFailure: Submission blocked if rating stars are missing or comment contains inappropriate text.',
        normalFlow: [
            '1. Customer opens a completed booking details screen (/booking-details?id=...).',
            '2. The system displays the "Đánh giá trải nghiệm chuyến đi" rating card.',
            '3. Customer selects overall star score (1 to 5 stars).',
            '4. Customer rates specific criteria (Vehicle condition, handover punctuality, staff assistance).',
            '5. Customer enters descriptive feedback notes and recommendations.',
            '6. Customer clicks "Gửi đánh giá".',
            '7. The system records the review in dbo.TripReviews, updates average ratings, and displays thank-you notification.',
            '8. Manager and Admin view aggregated customer satisfaction scores in reporting dashboards.'
        ],
        alternativeFlows: [
            'A1 — Already Reviewed: If booking has an existing review, system displays the submitted rating in read-only mode.'
        ],
        exceptions: [
            'E1 — Incomplete Rental: Review submission is rejected if contract is still Confirmed or InProgress.'
        ],
        priority: 'Medium',
        frequency: 'Per Completed Booking',
        businessRules: 'BR-30, BR-52',
        otherInfo: 'Implemented in TripReviewDAO and booking-details.jsp.',
        assumptions: 'Customer provides honest feedback after trip completion.'
    },
    {
        num: '4.1.76',
        title: 'Real-Time Fleet Station Assignment & Staff Duty Tracking',
        ucCode: 'UC76',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Manager',
        secondaryActors: 'Staff',
        trigger: 'Manager accesses the Staff Management & Station Assignment console (/manager/staff) to assign staff members to operational stations.',
        description: 'Enables Managers to assign station staff to specific physical vehicle rental stations (e.g. Bãi xe trung tâm) and monitor duty rosters. Restricts station staff access so they only view bookings, perform vehicle handovers, and execute return inspections for vehicles located at their assigned station lot, preventing cross-station operational confusion.',
        preconditions: '1. Manager is authenticated with Manager portal privileges. 2. Staff user accounts exist in Active status.',
        postconditions: 'Success: StaffStationAssignments record is created or updated; staff session reflects assigned station.\nFailure: Reassignment rejected if target station is invalid.',
        normalFlow: [
            '1. Manager navigates to "Quản lý nhân viên" (/manager/staff).',
            '2. The system displays all staff accounts along with their current assigned operational station and assigned work shift.',
            '3. Manager selects a staff member and clicks "Phân công trạm trực".',
            '4. Manager selects the target station lot (e.g. "Bãi xe trung tâm").',
            '5. Manager clicks "Lưu phân công".',
            '6. The system records the assignment in dbo.StaffStationAssignments with timestamp and Manager ID.',
            '7. When assigned Staff logs into Staff Portal, all station dashboards, handover lists, and idle fleet metrics automatically filter by their assigned station.'
        ],
        alternativeFlows: [
            'A1 — Shift Rotation: Manager updates staff work shift (Ca sáng, Ca tối, Ca đêm) in conjunction with station assignment.'
        ],
        exceptions: [
            'E1 — Duplicate Assignment: System updates existing active assignment instead of creating duplicate records.'
        ],
        priority: 'High',
        frequency: 'Weekly / Monthly',
        businessRules: 'BR-34, BR-57',
        otherInfo: 'Implemented in StaffStationAssignments and StaffStationDashboardServlet.',
        assumptions: 'Stations have defined physical yard locations.'
    }
];

// -------------------------------------------------------------
// 3. EXECUTE MODIFICATIONS ON XML
// -------------------------------------------------------------

// 3.1 UPDATE TABLE IN SECTION 3.2
console.log('Updating Section 3.2 Table...');
const sec32Marker = '3.2 Use Cases (UC)';
const sec32Idx = xml.indexOf(sec32Marker);
if (sec32Idx === -1) throw new Error('Cannot find Section 3.2');

const sec32TblStart = xml.indexOf('<w:tbl>', sec32Idx);
const sec32TblEnd = xml.indexOf('</w:tbl>', sec32TblStart);
if (sec32TblEnd === -1) throw new Error('Cannot find end of Section 3.2 Table');

// Check if UC 71 already present
if (!xml.includes('Manage Daily Staff Shift &amp; Shift Handover Reports') && !xml.includes('Manage Daily Staff Shift & Shift Handover Reports')) {
    let rowsXml = '';
    ucList.forEach(u => {
        rowsXml += buildSec32Row(u.id, u.name, u.feature, u.desc);
    });
    xml = xml.substring(0, sec32TblEnd) + rowsXml + xml.substring(sec32TblEnd);
    console.log('Added 6 rows (UC 71 to 76) to Section 3.2 Table.');
} else {
    console.log('UC 71-76 already present in Section 3.2 Table.');
}

// 3.2 UPDATE SECTION 4 (Add 4.1.71 to 4.1.76 specifications)
console.log('Adding Section 4 Use Case Specifications (4.1.71 to 4.1.76)...');
const sec5Marker = '5. System Functionalities';
let sec5Idx = xml.lastIndexOf(sec5Marker);
if (sec5Idx === -1) throw new Error('Cannot find Section 5');

// Find the paragraph containing "5. System Functionalities"
const sec5PStart = xml.lastIndexOf('<w:p ', sec5Idx);
if (sec5PStart === -1) throw new Error('Cannot find <w:p start before Section 5');

if (!xml.includes('4.1.71 Manage Daily Staff Shift &amp; Shift Handover Reports') && !xml.includes('4.1.71 Manage Daily Staff Shift & Shift Handover Reports')) {
    let specsXml = '';
    newSpecs.forEach(s => {
        specsXml += buildSpecTable(s);
    });
    xml = xml.substring(0, sec5PStart) + specsXml + xml.substring(sec5PStart);
    console.log('Added 6 Use Case Specifications (4.1.71 to 4.1.76) to Section 4.');
} else {
    console.log('Specs 4.1.71-76 already present in Section 4.');
}

// 3.3 UPDATE EXISTING SPECIFICATIONS FOR ACCURACY
console.log('Refining existing specifications (4.1.35, 4.1.44, 4.1.57, 4.1.65)...');

// Refine 4.1.35: Include ActualReturnDateTime and Cleaning/Maintenance logic
const target35Desc = 'Allows staff to record return mileage, fuel level, inspect for new exterior/interior damages, compare against pre-handover condition, calculate trip distance, and submit the return inspection.';
const repl35Desc = 'Allows staff to record return mileage, fuel level, inspect for new exterior/interior damages, compare against pre-handover condition, calculate trip distance, and submit the return inspection. Upon submission, the system automatically stamps the exact return timestamp (ActualReturnDateTime = SYSDATETIME()), records settlement status as "StaffSettled", updates vehicle status to "Cleaning" (or "Maintenance" if damage is detected), and checks current ODO against the 10,000 km periodic cycle threshold to flag maintenance alerts.';
if (xml.includes(target35Desc)) {
    xml = xml.replace(target35Desc, repl35Desc);
    console.log('Updated 4.1.35 Description with ActualReturnDateTime & status transitions.');
}

// Refine 4.1.44: Include Cashless Fintech Payout
const target44Desc = 'Allows authorized staff or managers to finalize and close the rental contract, locking the record as an immutable completed operational snapshot.';
const repl44Desc = 'Allows Manager to review return inspections in "StaffSettled" status, audit extra charges and damage claims, approve deposit settlement, execute automated cashless deposit refunds via Fintech VietQR Napas 24/7 (FintechPayoutService), update booking status to "Completed", and lock the record as an immutable completed operational snapshot while restoring the vehicle to "Available" status.';
if (xml.includes(target44Desc)) {
    xml = xml.replace(target44Desc, repl44Desc);
    console.log('Updated 4.1.44 Description with Manager Cashless Payout & Contract Closure.');
}

// Refine 4.1.57: Include 3 daily shifts
const target57Desc = 'Allows managers to create, update, and manage accounts, and assign 3 daily operational work shifts (Shift 1, Shift 2, Shift 3) for both Staff and Manager accounts.';
const repl57Desc = 'Allows managers to create, update, and manage accounts, assign 3 standard daily operational work shifts (Ca sáng: 06:00-14:00, Ca tối: 14:00-22:00, Ca đêm: 22:00-06:00), and link staff to designated station lots (StaffStationAssignments).';
if (xml.includes(target57Desc)) {
    xml = xml.replace(target57Desc, repl57Desc);
    console.log('Updated 4.1.57 Description with 3 explicit operational shifts.');
}

// -------------------------------------------------------------
// 4. UPDATE SECTION 5.1 (Screen Inventory)
// -------------------------------------------------------------
console.log('Updating Section 5.1 (Screen Inventory)...');
const body51Marker = '5.1 Screen Inventory';
const body51Idx = xml.indexOf(body51Marker, 4000000); // after sec 4
if (body51Idx !== -1) {
    const s51TblStart = xml.indexOf('<w:tbl>', body51Idx);
    const s51TblEnd = xml.indexOf('</w:tbl>', s51TblStart);
    if (s51TblEnd !== -1) {
        if (!xml.includes('Staff Maintenance &amp; Technical Acceptance Page') && !xml.includes('Staff Maintenance & Technical Acceptance Page')) {
            const screensToAdd = [
                { id: '63', name: 'Staff Maintenance & Technical Acceptance Page', feature: 'Fleet Maintenance', desc: 'Allows station staff on duty to manage vehicles reaching the 10,000 km ODO threshold, lock vehicles for garage servicing, record maintenance fees and parts expenses, upload garage bill proof, and execute technical sign-off to restore Available status (/staff/maintenance).' },
                { id: '64', name: 'Staff Daily Shift Report Page', feature: 'Shift Operations', desc: 'Allows staff to aggregate handovers, returns, idle checks, reconcile collected cash and VietQR receipts, record handover notes, and submit daily shift reports (/staff/shift-report).' },
                { id: '65', name: 'Vehicle Emergency Swap Page', feature: 'Fleet Dispatch', desc: 'Allows station staff during pre-handover inspection to immediately swap a defective car for an alternative available car of the same model/category without contract cancellation (/staff/vehicle-swap).' },
                { id: '66', name: 'Manager Maintenance & Expense Audit Page', feature: 'Fleet Maintenance', desc: 'Allows Manager to audit fleet maintenance schedules, monitor garage expenses, inspect technical bills, and evaluate maintenance KPIs (/manager/maintenance).' },
                { id: '67', name: 'Manager Shift Audit & Settlement Page', feature: 'Shift Operations', desc: 'Allows Manager to review and audit submitted staff shift reports, verify cash/VietQR reconciliation, and approve shift closings (/manager/shift-reports).' },
                { id: '68', name: 'System Global Configuration Page', feature: 'System Administration', desc: 'Allows Administrator to dynamically tune system operational constants: payment hold timeout (15 mins), idle fleet thresholds (7/14 days), 10,000 km maintenance intervals, and cancellation rules (/admin/system-configs).' }
            ];

            let sRowsXml = '';
            screensToAdd.forEach(s => {
                sRowsXml += buildSec32Row(s.id, s.name, s.feature, s.desc);
            });
            xml = xml.substring(0, s51TblEnd) + sRowsXml + xml.substring(s51TblEnd);
            console.log('Added screens 63 to 68 to Screen Inventory Table.');
        }
    }
}

// -------------------------------------------------------------
// 5. UPDATE SECTION 5.4 (Permission Matrix)
// -------------------------------------------------------------
console.log('Updating Section 5.4 (Permission Matrix)...');
const body54Marker = '5.4 Permission Matrix';
const body54Idx = xml.indexOf(body54Marker, 4000000);
if (body54Idx !== -1) {
    const s54TblStart = xml.indexOf('<w:tbl>', body54Idx);
    const s54TblEnd = xml.indexOf('</w:tbl>', s54TblStart);
    if (s54TblEnd !== -1) {
        if (!xml.includes('Staff shift report') && !xml.includes('Periodic vehicle maintenance')) {
            function buildPermRow(entity, action, admin, mgr, stf, cus, gst) {
                const cols = [entity, action, admin, mgr, stf, cus, gst];
                let cells = cols.map((c, i) =>
                    `<w:tc><w:tcPr/><w:p><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:jc w:val="${i >= 2 ? 'center' : 'left'}"/></w:pPr><w:r><w:t>${escapeXml(c)}</w:t></w:r></w:p></w:tc>`
                ).join('');
                return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>${cells}</w:tr>`;
            }

            const perms = [
                buildPermRow('Staff shift report', 'Submit shift closing report', 'No', 'No', 'Full', 'No', 'No'),
                buildPermRow('Staff shift report', 'Audit & approve shift closing', 'Full', 'Full', 'No', 'No', 'No'),
                buildPermRow('Vehicle swap', 'Execute emergency vehicle replacement', 'No', 'No', 'Full', 'No', 'No'),
                buildPermRow('Periodic vehicle maintenance', 'Send car to garage & technical sign-off', 'No', 'No', 'Full', 'No', 'No'),
                buildPermRow('Periodic vehicle maintenance', 'Audit maintenance costs & reports', 'Full', 'Full', 'No', 'No', 'No'),
                buildPermRow('System configuration', 'Tune global constants & parameters', 'Full', 'No', 'No', 'No', 'No'),
                buildPermRow('Trip review & rating', 'Submit rating & service review', 'No', 'No', 'No', 'Full', 'No')
            ].join('');

            xml = xml.substring(0, s54TblEnd) + perms + xml.substring(s54TblEnd);
            console.log('Added 7 new operational permission rows to Permission Matrix.');
        }
    }
}

// -------------------------------------------------------------
// 6. UPDATE CHANGE LOG AT BEGINNING OF DOCUMENT
// -------------------------------------------------------------
console.log('Updating Change Log...');
const changeLogIdx = xml.indexOf('Change Log');
if (changeLogIdx !== -1) {
    const clTblStart = xml.indexOf('<w:tbl>', changeLogIdx);
    const clTblEnd = xml.indexOf('</w:tbl>', clTblStart);
    if (clTblEnd !== -1) {
        if (!xml.includes('06-11-2026')) {
            function buildChangeLogRow(date, type, inCharge, desc) {
                return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>` +
                    `<w:tc><w:tcPr/><w:p><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:r><w:t>${escapeXml(date)}</w:t></w:r></w:p></w:tc>` +
                    `<w:tc><w:tcPr/><w:p><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:r><w:t>${escapeXml(type)}</w:t></w:r></w:p></w:tc>` +
                    `<w:tc><w:tcPr/><w:p><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:r><w:t>${escapeXml(inCharge)}</w:t></w:r></w:p></w:tc>` +
                    `<w:tc><w:tcPr/><w:p><w:pPr><w:spacing w:after="80" w:before="80" w:line="240" w:lineRule="auto"/></w:pPr><w:r><w:t>${escapeXml(desc)}</w:t></w:r></w:p></w:tc>` +
                    `</w:tr>`;
            }

            const newLog = buildChangeLogRow(
                '06-11-2026',
                'A, M',
                'SWP391 Team',
                'Supplement UC 71 to 76 (Daily Staff Shift Handover, Emergency Vehicle Swap, Fleet 10,000 km Maintenance & Sign-off, Global System Configs, Customer Trip Review, Station Duty Assignment); refine UC 35 ActualReturnDateTime timestamping, UC 44 Cashless Deposit Payout, and synchronize Screen Inventory & Permission Matrix.'
            );
            xml = xml.substring(0, clTblEnd) + newLog + xml.substring(clTblEnd);
            console.log('Added entry to Change Log.');
        }
    }
}

// -------------------------------------------------------------
// 7. WRITE BACK MODIFIED XML
// -------------------------------------------------------------
fs.writeFileSync('scratch/srs_extracted/word/document.xml', xml, 'utf8');
console.log('Successfully written updated scratch/srs_extracted/word/document.xml!');
