const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
console.log('Reading:', xmlPath);
let xml = fs.readFileSync(xmlPath, 'utf8');
const originalLength = xml.length;
console.log('Original XML size:', originalLength);

function escapeXml(str) {
    if (!str) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

// -------------------------------------------------------------
// 1. HELPERS FOR SECTION 3.2
// -------------------------------------------------------------
function buildSec32Row(id, name, feature, desc) {
    return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:tblHeader w:val="0"/></w:trPr>` +
        `<w:tc><w:tcPr><w:vAlign w:val="center"/></w:tcPr><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="160" w:line="259" w:lineRule="auto"/><w:ind w:left="34" w:firstLine="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escapeXml(id)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:vAlign w:val="center"/></w:tcPr><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="160" w:line="259" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escapeXml(name)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:vAlign w:val="center"/></w:tcPr><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="160" w:line="259" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escapeXml(feature)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:vAlign w:val="center"/></w:tcPr><w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:after="160" w:line="259" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/></w:rPr></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escapeXml(desc)}</w:t></w:r></w:p></w:tc>` +
        `</w:tr>`;
}

// -------------------------------------------------------------
// 2. HELPERS FOR SECTION 4 SPECIFICATION TABLES
// -------------------------------------------------------------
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
        `<w:p><w:pPr><w:widowControl w:val="0"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:b w:val="1"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr>` +
        `<w:t xml:space="preserve">${escapeXml(lbl)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:gridSpan w:val="3"/><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:left w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="4" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="4" w:val="single"/></w:tcBorders>` +
        `<w:shd w:fill="ffffff" w:val="clear"/><w:tcMar><w:top w:w="40.0" w:type="dxa"/><w:left w:w="40.0" w:type="dxa"/><w:bottom w:w="40.0" w:type="dxa"/><w:right w:w="40.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        pXml + `</w:tc></w:tr>`;
}

function buildCell2Col(lbl, val, lblBold, valBold) {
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
        buildCell2Col('Created By', createdBy, true, false) +
        buildCell2Col('Date Created', dateCreated, true, false) +
        `</w:tr>`;

    // Row 2: Primary Actor & Secondary Actors
    out += `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:trHeight w:val="315" w:hRule="atLeast"/><w:tblHeader w:val="0"/></w:trPr>` +
        buildCell2Col('Primary Actor', primaryActor, true, false) +
        buildCell2Col('Secondary Actors', secondaryActors, true, false) +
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

// -------------------------------------------------------------
// 3. HELPERS FOR BUSINESS RULES TABLE IN SECTION 1
// -------------------------------------------------------------
function buildBRRow(code, text) {
    return `<w:tr><w:trPr><w:cantSplit w:val="0"/><w:trHeight w:val="435" w:hRule="atLeast"/><w:tblHeader w:val="0"/></w:trPr>` +
        `<w:tc><w:tcPr><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="6" w:val="single"/><w:left w:color="000000" w:space="0" w:sz="6" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="6" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="6" w:val="single"/></w:tcBorders><w:tcMar><w:top w:w="0.0" w:type="dxa"/><w:bottom w:w="0.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escapeXml(code)}</w:t></w:r></w:p></w:tc>` +
        `<w:tc><w:tcPr><w:tcBorders><w:top w:color="000000" w:space="0" w:sz="6" w:val="single"/><w:left w:color="000000" w:space="0" w:sz="6" w:val="single"/><w:bottom w:color="000000" w:space="0" w:sz="6" w:val="single"/><w:right w:color="000000" w:space="0" w:sz="6" w:val="single"/></w:tcBorders><w:tcMar><w:top w:w="0.0" w:type="dxa"/><w:bottom w:w="0.0" w:type="dxa"/></w:tcMar></w:tcPr>` +
        `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:spacing w:line="240" w:lineRule="auto"/><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr>` +
        `<w:r><w:rPr><w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escapeXml(text)}</w:t></w:r></w:p></w:tc>` +
        `</w:tr>`;
}

// =============================================================
// STEP 1: APPEND UC71, UC72, UC73 TO SECTION 3.2 TABLE
// =============================================================
console.log('\n--- Step 1: Updating Section 3.2 Table ---');
const uc70Sec32Pos = xml.indexOf('Visual Vehicle Fleet Schedule &amp; Timeline Management');
if (uc70Sec32Pos === -1) throw new Error('Cannot find UC70 in Section 3.2');

const sec32TblEnd = xml.indexOf('</w:tbl>', uc70Sec32Pos);
if (sec32TblEnd === -1) throw new Error('Cannot find end of Section 3.2 table');

const sec32NewRows = [
    {
        id: '71',
        name: 'Staff Shift Reporting & Shift Handover Management',
        feature: 'Staff Operations & Shift Management',
        desc: 'Allows station staff on duty (Shift 1: 06:00–14:00, Shift 2: 14:00–22:00, Shift 3: 22:00–06:00) to view current shift activities (vehicles handed over, vehicles returned, idle inspections conducted), record closing station notes, review total collected dynamic VietQR receipts and Napas 24/7 deposit refunds, and officially submit the Shift Handover Report to Manager. Allows Managers to inspect, audit, approve, or request revision on station shift closing reports.'
    },
    {
        id: '72',
        name: 'Vehicle Registration Inspection Expiration Monitoring & Extension Conflict Guard',
        feature: 'Fleet Compliance & Safety',
        desc: 'Monitors the statutory roadworthiness registration inspection (Đăng kiểm xe) lifecycle across the vehicle fleet. Evaluates remaining days to statutory inspection expiration (InspectionDate) and surfaces prominent alerts 30 days prior to expiration. Strictly enforces the Inspection Conflict Guard (BR-77, BR-88), blocking customer booking creation and rental extensions if the requested rental timeframe overlaps with or extends beyond the statutory inspection expiration date. Allows Managers to record inspection validity extensions (+6M, +12M, +24M) and synchronize inspection and road maintenance fees with technical financial accounting.'
    },
    {
        id: '73',
        name: 'Manage Fleet Periodic 10,000 km Maintenance & Technical Acceptance Sign-Off',
        feature: 'Fleet Maintenance & Technical Sign-off',
        desc: 'Allows the system to automatically track vehicle odometer (ODO) against the fixed 10,000 km periodic cycle threshold (without a 6-month rule), alerting Staff and Manager when remaining distance <= 1,000 km or overdue. Allows Staff to place vehicle into garage maintenance (locking it from customer bookings), log maintenance service details, enter actual ODO and next service target (+10,000 km), record garage maintenance costs and optional extra parts expenses, upload photographic proof of garage bills/invoices, and execute technical sign-off to unlock the vehicle back to "Available" status. Allows Managers to oversee fleet maintenance schedules, review technical expense reports, and audit maintenance invoices.'
    }
];

let sec32RowsXml = '';
sec32NewRows.forEach(r => {
    sec32RowsXml += buildSec32Row(r.id, r.name, r.feature, r.desc);
});

xml = xml.substring(0, sec32TblEnd) + sec32RowsXml + xml.substring(sec32TblEnd);
console.log('Successfully appended UC71, UC72, UC73 to Section 3.2 Table!');

// =============================================================
// STEP 2: APPEND UC71, UC72, UC73 SPECIFICATIONS TO SECTION 4
// =============================================================
console.log('\n--- Step 2: Updating Section 4 (Specifications) ---');
// Locate table of UC70 in Section 4
const uc70SpecPos = xml.indexOf('4.1.70 Visual Vehicle Fleet Schedule', 500000);
if (uc70SpecPos === -1) throw new Error('Cannot find 4.1.70 in Section 4');

const uc70TblStart = xml.indexOf('<w:tbl>', uc70SpecPos);
const uc70TblEnd = xml.indexOf('</w:tbl>', uc70TblStart) + 8;
console.log('UC70 spec table ends at:', uc70TblEnd);

const specsToAdd = [
    {
        num: '4.1.71',
        title: 'Staff Shift Reporting & Shift Handover Management',
        ucCode: 'UC71',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Staff, Manager',
        secondaryActors: 'None',
        trigger: '1. At the end of an operational work shift (Shift 1: 06:00–14:00, Shift 2: 14:00–22:00, Shift 3: 22:00–06:00), Staff accesses "/staff/shift-report" to close the shift. 2. Operation Manager accesses "/manager/shift-reports" to audit and approve or request revision for submitted shift reports.',
        description: 'Enables structured daily operational shift management across 3 daily station shifts. The system automatically aggregates operational metrics executed during the shift window: number of vehicle handovers completed, vehicle returns inspected, idle vehicle lot audits conducted, total cashless funds collected via dynamic VietQR MBBank, and total fintech payout refunds processed via Napas 24/7. Staff inputs physical station handover notes (pending vehicles, key status, lot checks) and officially submits the report. The Operation Manager audits shift activity logs, verifies cashless reconciliations, and officially approves or returns the report for revision.',
        preconditions: '1. Staff or Manager is authenticated with active station assignment. 2. Operational transactions or vehicle lot activities occurred during the active shift window.',
        postconditions: 'Success: A finalized StaffShiftReport record is generated with immutable activity tallies, VietQR collected funds, Napas 24/7 refund records, and staff notes, transitioning to Submitted or Approved status.\nFailure: Shift report remains in draft state with validation errors displayed.',
        normalFlow: [
            '1. Staff navigates to "Báo cáo ca" (/staff/shift-report) from the Staff Portal.',
            '2. The system automatically detects the current operational shift (Shift 1: 06:00–14:00, Shift 2: 14:00–22:00, Shift 3: 22:00–06:00) and aggregates shift metrics:',
            '   • Total vehicle handovers completed.',
            '   • Total vehicle returns received.',
            '   • Total idle parked vehicle lot inspections performed.',
            '   • Total cashless payments collected via dynamic VietQR (MBBank).',
            '   • Total deposit payouts refunded to customers via Napas 24/7.',
            '   • Station yard vehicle inventory snapshot (Available, Reserved, Rented, Maintenance).',
            '3. Staff reviews the aggregated operational activity breakdown.',
            '4. Staff inputs handover notes and physical station check remarks for the incoming shift staff (e.g., keys secured, pending return vehicles, garage delivery notes).',
            '5. Staff clicks "Chốt ca & Nộp báo cáo" to submit the shift report.',
            '6. The system locks the shift report, records submission timestamp, and notifies the Operation Manager.',
            '7. Manager accesses "/manager/shift-reports" to inspect submitted reports, review operational activity breakdowns and VietQR transaction totals, and clicks "Phê duyệt đối soát ca" to confirm audit sign-off.'
        ],
        alternativeFlows: [
            'A1 — Request Shift Revision (Yêu cầu giải trình/sửa đổi): If discrepancies exist between physical yard count and system logs, Manager clicks "Yêu cầu chỉnh sửa" with feedback notes; shift status changes to NeedsRevision.',
            'A2 — Historical Shift Audit: Staff or Manager applies station, shift, and date filters to audit historical shift performance and printable A4 handover documentation.'
        ],
        exceptions: [
            'E1 — Unassigned Station: System displays error alert "Nhân viên chưa được phân công trạm trực" and prompts contacting Manager.'
        ],
        priority: 'High',
        frequency: 'Daily / 3 shifts per day',
        businessRules: 'BR-34, BR-57, BR-87',
        otherInfo: 'Implemented in StaffShiftReportServlet, ManagerShiftReportServlet, and StaffShiftReportDAO.',
        assumptions: 'All station financial transactions are 100% cashless (VietQR / Napas 24/7).'
    },
    {
        num: '4.1.72',
        title: 'Vehicle Registration Inspection Expiration Monitoring & Extension Conflict Guard',
        ucCode: 'UC72',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Staff, Manager, Customer (system guard)',
        secondaryActors: 'None',
        trigger: '1. Daily automated evaluation of vehicle statutory inspection expiration dates (InspectionDate). 2. Customer or Staff initiates a booking or rental extension. 3. Manager accesses "/manager/inspections".',
        description: 'Monitors the statutory roadworthiness registration inspection (Đăng kiểm xe) lifecycle across the vehicle fleet. The system continuously evaluates remaining days to inspection expiration (RemainingDays = DATEDIFF(day, SYSDATETIME(), v.InspectionDate)). When RemainingDays <= 30 or overdue (< 0), the system surfaces prominent visual alerts with severity tags (Quá hạn đăng kiểm / Cấm lưu hành, Hết hạn hôm nay, Sắp hết hạn). Concurrently, the system strictly enforces the Inspection Conflict Guard (BR-77, BR-88), blocking customer booking creation and rental contract extensions if the proposed rental period overlaps with or extends beyond the vehicle\'s statutory inspection expiration date. Managers can manage inspection renewals (+6M, +12M, +24M), enter inspection and road maintenance fees, and track compliance.',
        preconditions: '1. Vehicles exist in fleet with recorded InspectionDate. 2. For inspection renewal, Manager or Staff is authenticated.',
        postconditions: 'Success: Booking/extension conflicting with inspection date is strictly blocked; renewed vehicle inspection has its InspectionDate updated to new validity date with inspection fees automatically logged into technical financial accounting.\nFailure: Conflicting booking is rejected with descriptive error message; invalid inspection renewal date is denied.',
        normalFlow: [
            '1. System continuously monitors vehicle InspectionDate against current timestamp.',
            '2. When RemainingDays <= 30 or overdue (< 0), system raises visual alert badges on Staff and Manager portals.',
            '3. Customer or Staff attempts to book a vehicle or extend an active rental contract.',
            '4. System invokes InspectionConflictRules, evaluating: rental pickup/return dates vs. vehicle InspectionDate.',
            '5. If rental period is safe (before InspectionDate minus safety buffer), the booking or extension proceeds normally.',
            '6. Manager navigates to "Đăng kiểm xe" (/manager/inspections) to review fleet compliance status.',
            '7. For vehicles due for inspection, vehicle is sent to statutory inspection station.',
            '8. Manager/Staff selects vehicle, clicks "Cập nhật đăng kiểm", selects validity duration (+6 tháng, +12 tháng, +24 tháng), inputs inspection center and road maintenance fees, and confirms.',
            '9. The system updates Vehicles.InspectionDate and automatically syncs technical inspection expenses to the financial accounting module.'
        ],
        alternativeFlows: [
            'A1 — Conflict Blocking (Ngăn chặn xung đột đăng kiểm): If requested booking return date or rental extension date >= vehicle InspectionDate, the system strictly blocks the request with alert: "Không thể thuê/gia hạn: Xe đến hạn kiểm định kỹ thuật vào ngày [InspectionDate]."'
        ],
        exceptions: [
            'E1 — Expired Inspection on Active Trip: System raises urgent alerts to Manager and prevents further extensions.',
            'E2 — Invalid Inspection Date: New inspection date in the past is rejected.'
        ],
        priority: 'High',
        frequency: 'Continuous / Daily',
        businessRules: 'BR-18, BR-77, BR-88',
        otherInfo: 'Implemented in ManagerInspectionServlet, InspectionConflictRules, BookingSearchServlet, and CustomerExtensionServlet.',
        assumptions: 'Vehicles must strictly possess valid statutory inspection certificates to be legally operated on public roads.'
    },
    {
        num: '4.1.73',
        title: 'Manage Fleet Periodic 10,000 km Maintenance & Technical Acceptance Sign-Off',
        ucCode: 'UC73',
        createdBy: 'SWP391 Team',
        dateCreated: '06/11/2026',
        primaryActor: 'Staff, Manager',
        secondaryActors: 'None',
        trigger: '1. Automated alert triggered when vehicle ODO approaches or exceeds the 10,000 km periodic maintenance cycle (RemainingKm <= 1,000 km). 2. Staff accesses "/staff/maintenance" or Manager accesses "/manager/maintenance".',
        description: 'Manages the complete lifecycle of periodic 10,000 km fleet maintenance and unexpected technical repairs. Periodic maintenance is strictly evaluated on a fixed 10,000 km ODO cycle (without a 6-month rule). When a vehicle reaches within 1,000 km of its 10,000 km threshold or is overdue, the system flags the vehicle and notifies staff. Staff places the vehicle into garage servicing, switching status to "Maintenance" (locking it from customer bookings). When garage servicing is completed, Staff conducts physical inspection, clicks "Nghiệm thu kỹ thuật", enters actual verified ODO, next due ODO (+10,000 km), maintenance fees, optional extra parts costs, uploads photographic proof of the garage repair invoice/receipt, and executes technical sign-off to restore the vehicle to "Available" status. Manager audits maintenance logs, expense charts, and invoice proofs.',
        preconditions: '1. Staff or Manager is authenticated. 2. Vehicle exists in the fleet and is not actively rented on an ongoing customer contract.',
        postconditions: 'Success: Periodic maintenance record is saved with status "Completed", NextDueOdo updated (+10,000 km), garage bill image stored, and vehicle restored to "Available".\nFailure: Validation errors displayed; vehicle remains locked in "Maintenance" until valid technical sign-off is submitted.',
        normalFlow: [
            '1. System evaluates vehicle current ODO against (LastServiceOdo + 10,000 km). When RemainingKm <= 1,000 km or overdue, system surfaces automated maintenance alert.',
            '2. Staff opens "Bảo dưỡng & Nghiệm thu xe" (/staff/maintenance).',
            '3. Staff reviews the list of vehicles requiring periodic 10,000 km maintenance.',
            '4. Staff clicks "Đưa vào bảo dưỡng" to send vehicle to partner garage; vehicle status transitions to "Maintenance".',
            '5. When partner garage completes servicing, Staff inspects vehicle condition and clicks "Nghiệm thu kỹ thuật".',
            '6. Staff enters actual verified ODO, Next Due ODO (+10,000 km), maintenance cost, extra parts expenses, and completion date.',
            '7. Staff uploads photo of the official partner garage repair invoice/receipt.',
            '8. Staff clicks "Xác nhận nghiệm thu & Mở xe".',
            '9. The system validates inputs, updates vehicle NextDueOdo, saves completed maintenance log, and restores vehicle to "Available".',
            '10. Manager accesses "/manager/maintenance" to audit technical expenses, invoice proof, and service histories.'
        ],
        alternativeFlows: [
            'A1 — Unexpected Repair (Bảo dưỡng đột xuất): Staff clicks "Tạo lịch bảo dưỡng" to record emergency or unscheduled repairs (e.g., flat tire, dead battery, air conditioner recharge).',
            'A2 — Vehicle Currently Rented: If vehicle reaches 10,000 km threshold during an active customer trip, system flags maintenance alert but defers locking until vehicle return inspection is completed (BR-64).'
        ],
        exceptions: [
            'E1 — Vehicle Active Contract Conflict: System prevents locking vehicle to maintenance if an active InProgress contract is underway.',
            'E2 — Missing Invoice Photo: System requires garage bill/receipt attachment before final acceptance sign-off.'
        ],
        priority: 'High',
        frequency: 'Regular / Per 10,000 km',
        businessRules: 'BR-50, BR-58, BR-64',
        otherInfo: 'Implemented in StaffMaintenanceServlet, VehicleMaintenanceServlet, VehicleMaintenanceDAO, and MaintenanceRules.',
        assumptions: 'Vehicle maintenance cycle is strictly 10,000 km ODO. Authorized partner garages provide itemized invoices.'
    }
];

let specsXml = '';
specsToAdd.forEach(s => {
    specsXml += buildSpecTable(s);
});

xml = xml.substring(0, uc70TblEnd) + specsXml + xml.substring(uc70TblEnd);
console.log('Successfully inserted UC71, UC72, UC73 specification tables into Section 4!');

// =============================================================
// STEP 3: UPDATE BUSINESS RULES & APPEND BR-86, BR-87, BR-88
// =============================================================
console.log('\n--- Step 3: Updating Business Rules ---');

// 3.1 Update BR-05
const br05Old = 'A mandatory 2-hour buffer window is systematically appended after every rental completion for vehicle cleaning and technical inspection.';
const br05New = 'A mandatory 2-hour buffer window is systematically appended after every rental completion for turnaround and technical preparation before the next booking; however, the vehicle operational status is immediately updated to Available (the legacy intermediate Cleaning status is abolished).';
if (xml.includes(br05Old)) {
    xml = xml.replace(br05Old, br05New);
    console.log('Updated BR-05');
} else {
    console.warn('Could not find exact text for BR-05');
}

// 3.2 Update BR-53
const br53Old = 'Security deposit deductions and refunds are calculated and authorized directly upon vehicle return inspection and contract closure, based on agreed repair costs, fuel differences, and late return fees without requiring a mandatory 30-day traffic fine delay.';
const br53New = 'Security deposit deductions and refunds are calculated and authorized directly upon vehicle return inspection and contract closure. Under the 100% Cashless policy, 100% of the net deposit is refunded immediately to the customer\'s bank account via Napas 24/7 upon contract closure; there is no retention for traffic fines.';
if (xml.includes(br53Old)) {
    xml = xml.replace(br53Old, br53New);
    console.log('Updated BR-53');
} else {
    console.warn('Could not find exact text for BR-53');
}

// 3.3 Update BR-60
const br60Old = 'Fleet vehicle listing supports filtering by operational status: Available, Reserved, Rented, Maintenance, Cleaning, and Inactive.';
const br60New = 'Fleet vehicle listing supports filtering by operational status: Available, Reserved, Rented, Maintenance, Inactive, and Deleted.';
if (xml.includes(br60Old)) {
    xml = xml.replace(br60Old, br60New);
    console.log('Updated BR-60');
} else {
    console.warn('Could not find exact text for BR-60');
}

// 3.4 Update BR-64
const br64Old = 'Vehicle status transitions must follow the valid state lifecycle and cannot manually override \'Rented\' status while an active contract exists.';
const br64New = 'Vehicle status transitions strictly follow the 6 canonical states: Available, Reserved, Rented, Maintenance, Inactive, and Deleted. Return inspection transitions directly to Available (or Maintenance if damage is recorded or statutory inspection is overdue). Overriding \'Rented\' status while an active contract exists is prohibited.';
if (xml.includes(br64Old)) {
    xml = xml.replace(br64Old, br64New);
    console.log('Updated BR-64');
} else {
    console.warn('Could not find exact text for BR-64');
}

// 3.5 Update BR-76
const br76Old = 'Closing the contract records the completion of the customer\'s financial obligations. The vehicle\'s physical status (cleaning, maintenance, readiness) is managed independently in the Fleet Management module';
const br76New = 'Closing the contract records the completion of the customer\'s financial obligations and triggers the automated Napas 24/7 deposit refund. The vehicle is immediately restored to Available status (or Maintenance if damaged or inspection overdue).';
if (xml.includes(br76Old)) {
    xml = xml.replace(br76Old, br76New);
    console.log('Updated BR-76');
} else {
    console.warn('Could not find exact text for BR-76');
}

// 3.6 Update BR-80
const br80Old = 'Online booking payments cover only the daily/hourly rental rate and applicable VAT; the security deposit is collected only at the time of vehicle handover.';
const br80New = 'Under the 100% Cashless policy, online booking payments cover only the rental fee via VNPay/VietQR; the mandatory security deposit and any supplemental charges at the station must be collected exclusively via dynamic VietQR MBBank. Zero physical cash is accepted.';
if (xml.includes(br80Old)) {
    xml = xml.replace(br80Old, br80New);
    console.log('Updated BR-80');
} else {
    console.warn('Could not find exact text for BR-80');
}

// 3.7 Append BR-86, BR-87, BR-88 to BR Table
const br85Pos = xml.indexOf('BR-85', 5000000);
if (br85Pos === -1) throw new Error('Cannot find BR-85 in Business Rules table');

const brTblEnd = xml.indexOf('</w:tbl>', br85Pos);
if (brTblEnd === -1) throw new Error('Cannot find end of Business Rules table');

const newBRs = [
    {
        code: 'BR-86',
        text: 'Automated Instant Deposit Payout via Napas 24/7: Upon contract completion by the Manager, the system automatically triggers an instant bank transfer refund via the Napas 24/7 fintech payout gateway to the customer\'s verified bank account within 5 minutes, eliminating manual cash return and multi-week traffic fine deposit retention.'
    },
    {
        code: 'BR-87',
        text: 'Mandatory Staff Shift Report and Handover Audit: At the end of each operational shift (Shift 1: 06:00–14:00, Shift 2: 14:00–22:00, Shift 3: 22:00–06:00), the assigned on-duty staff member must submit a Shift Report summarizing handover count, return count, total collected cashless funds, and incident notes. The Operation Manager must review, approve, or request revisions before closing the shift audit.'
    },
    {
        code: 'BR-88',
        text: 'Automated Vehicle Registration Inspection 30-Day Alert and Fleet Safety Monitoring: The system continuously evaluates statutory inspection expiration dates (InspectionDate) for all fleet vehicles against current time. When RemainingDays <= 30 or overdue (< 0), the system surfaces urgent visual alerts across Staff and Manager portals with severity indicators (Overdue, Expiring Today, Warning). Vehicle inspection certificates are renewed with duration presets (+6M, +12M, +24M), and inspection and road maintenance fees automatically synchronize with technical financial accounting.'
    }
];

let brRowsXml = '';
newBRs.forEach(b => {
    brRowsXml += buildBRRow(b.code, b.text);
});

xml = xml.substring(0, brTblEnd) + brRowsXml + xml.substring(brTblEnd);
console.log('Successfully appended BR-86, BR-87, BR-88 to Business Rules Table!');

// =============================================================
// STEP 4: PROSE CLEANUP (Cleaning & Cash references in UCs)
// =============================================================
console.log('\n--- Step 4: Prose Cleanup in UCs ---');

// 4.1 Cleaning buffer in UC02/UC04
const p1Old = 'plus a mandatory 2-hour cleaning buffer (BR-05, BR-18)';
const p1New = 'plus a mandatory 2-hour turnaround buffer (BR-05, BR-18)';
if (xml.includes(p1Old)) {
    xml = xml.replace(p1Old, p1New);
    console.log('Updated cleaning buffer in UC search/details');
}

// 4.2 Cleaning buffer in UC13
const p2Old = 'The system adds a mandatory 2-hour cleaning and technical buffer after the requested return time (BR-05).';
const p2New = 'The system adds a mandatory 2-hour technical turnaround buffer after the requested return time (BR-05).';
if (xml.includes(p2Old)) {
    xml = xml.replace(p2Old, p2New);
    console.log('Updated cleaning buffer in UC13');
}

// 4.3 Return status in UC44
const p3Old = 'vehicle is returned to Available (or routed to cleaning/maintenance).';
const p3New = 'vehicle is returned to Available (or routed to Maintenance if damaged or inspection overdue).';
if (xml.includes(p3Old)) {
    xml = xml.replace(p3Old, p3New);
    console.log('Updated return status in UC44');
}

// 4.4 Status change in UC54
const p4Old = 'Manager or Staff changes vehicle operational status via fleet view or after maintenance/cleaning.';
const p4New = 'Manager or Staff changes vehicle operational status via fleet view or after maintenance.';
if (xml.includes(p4Old)) {
    xml = xml.replace(p4Old, p4New);
    console.log('Updated status trigger in UC54');
}

// 4.5 Cash outflows in UC58
const p5Old = 'Total Refunds Deducted: Cash outflows returned to customers.';
const p5New = 'Total Refunds Deducted: Fintech payout refunds returned to customers via Napas 24/7.';
if (xml.includes(p5Old)) {
    xml = xml.replace(p5Old, p5New);
    console.log('Updated cash outflows in UC58');
}

// 4.6 Add Emergency Vehicle Swap to UC30 Alternative Flows
const uc30A1Search = 'A1 — Customer Disputes Pre-existing Flaw: Customer spots a flaw not in the inspection → Staff updates the inspection record before capturing the signed physical contract photograph.';
const uc30A2Append = '\nA2 — Emergency Vehicle Swap (Đổi xe tại bãi): If vehicle is found mechanically defective, unready, or customer requests an eligible change before departure, Staff clicks "Đổi xe sự cố" (/staff/vehicle-swap), selects an available vehicle of the same model/category, logs the reason, reassigns the booking without changing rental pricing, and resumes handover with the replacement vehicle.';
if (xml.includes(uc30A1Search)) {
    xml = xml.replace(uc30A1Search, uc30A1Search + uc30A2Append);
    console.log('Added Emergency Vehicle Swap Alternative Flow to UC30');
}

// =============================================================
// WRITE MODIFIED XML
// =============================================================
console.log('\nWriting modified document.xml...');
fs.writeFileSync(xmlPath, xml, 'utf8');
const newLength = xml.length;
console.log(`Successfully updated document.xml! (Original: ${originalLength}, New: ${newLength}, Diff: +${newLength - originalLength} bytes)`);
