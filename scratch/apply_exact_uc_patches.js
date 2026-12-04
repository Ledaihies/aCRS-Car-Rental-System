const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

console.log('=== APPLYING EXACT UC PATCHES ===');
let successCount = 0;

function doReplace(exactTarget, replacement, desc) {
    if (xml.includes(exactTarget)) {
        xml = xml.replace(exactTarget, replacement);
        successCount++;
        console.log(`[OK] Replaced: ${desc}`);
    } else {
        console.warn(`[WARN] Not found: ${desc}`);
    }
}

// 1. UC35 Postconditions
const oldUc35Post = "A return inspection record is created in vehicle inspection records with InspectionType = 'Return'.";
const newUc35Post = "A return inspection record is created with InspectionType = 'Return'. If new damage or customer in-trip incidents exist, the system automatically transitions vehicle status to 'Maintenance' (Bảo dưỡng) with detailed reasons. If clean and no customer incidents exist (and vehicle ODO has not reached the 10,000 km periodic maintenance milestone), vehicle status transitions directly to 'Available' (Sẵn sàng) at the station lot.";
doReplace(oldUc35Post, newUc35Post, 'UC35 Postconditions');

// 2. UC35 Normal Flow Step 5 & 6
const oldUc35Damage = "If new scratches, dents, or broken components are found, Staff uploads photo proof and notes the damage description.";
const newUc35Damage = "Staff inspects vehicle exterior and interior against pre-handover records (UC28) and evaluates any customer in-trip incident reports. If new scratches, dents, or broken components are detected, Staff uploads photo evidence, notes the damage description, and establishes/estimates the initial compensation cost. Upon submission, the system automatically routes the vehicle into 'Maintenance' (Bảo dưỡng) status (BR-84).";
doReplace(oldUc35Damage, newUc35Damage, 'UC35 Step 5 damage routing');

// 3. UC35 Alternative Flow A1
const oldUc35A1 = "A1 — No Damages Detected: Vehicle is returned in identical condition with full fuel</w:t></w:r></w:p><w:p w:rsidR=\"00000000\" w:rsidDel=\"00000000\" w:rsidP=\"00000000\" w:rsidRDefault=\"00000000\" w:rsidRPr=\"00000000\" w14:paraId=\"00000CCD\"><w:pPr><w:widowControl w:val=\"0\"/><w:ind w:left=\"720\"/><w:rPr><w:sz w:val=\"20\"/><w:szCs w:val=\"20\"/></w:rPr></w:pPr><w:r w:rsidDel=\"00000000\" w:rsidR=\"00000000\" w:rsidRPr=\"00000000\"><w:rPr><w:sz w:val=\"20\"/><w:szCs w:val=\"20\"/><w:rtl w:val=\"0\"/></w:rPr><w:t xml:space=\"preserve\">→ System flags zero damage penalties.";

const newUc35A1 = "A1 — Clean Vehicle Return (No Damages &amp; No Customer Incidents): Vehicle is returned in identical condition with zero damage and no customer incident reports → System sets vehicle status directly to 'Available' (Sẵn sàng) at the station lot (provided current ODO &lt; 10,000 km maintenance milestone).</w:t></w:r></w:p><w:p w:rsidR=\"00000000\" w:rsidDel=\"00000000\" w:rsidP=\"00000000\" w:rsidRDefault=\"00000000\" w:rsidRPr=\"00000000\"><w:pPr><w:widowControl w:val=\"0\"/><w:ind w:left=\"720\"/><w:rPr><w:sz w:val=\"20\"/><w:szCs w:val=\"20\"/></w:rPr></w:pPr><w:r w:rsidDel=\"00000000\" w:rsidR=\"00000000\" w:rsidRPr=\"00000000\"><w:rPr><w:sz w:val=\"20\"/><w:szCs w:val=\"20\"/><w:rtl w:val=\"0\"/></w:rPr><w:t xml:space=\"preserve\">A2 — Damage / Incident Detected Maintenance Routing: Staff records damage or customer reported incidents during the trip. Upon saving the return inspection, the system automatically transitions vehicle status to 'Maintenance' (Bảo dưỡng), logs an urgent maintenance ticket with reason (&quot;[Biên bản trả xe] Phát hiện tổn thất mới&quot; or customer incident reason), and locks the vehicle from customer bookings until repaired.";
doReplace(oldUc35A1, newUc35A1, 'UC35 A1 & A2 Alternative Flows');

// 4. UC41 Description
const oldUc41Desc = "Formal approval by the Manager of repair charges exceeding 2,000,000 VND to authorize deducting the damages from the customer's security deposit.";
const newUc41Desc = "Formal audit review and official approval/recording (&quot;Phê duyệt &amp; Ghi nhận Sự cố&quot;) by the Manager to validate damage cases and authorize deducting verified repair expenses from the customer's security deposit. In accordance with BR-74, Manager verifies staff findings and garage tax invoices without arbitrarily altering compensation figures.";
doReplace(oldUc41Desc, newUc41Desc, 'UC41 Description');

// 5. UC41 Button Click
const oldUc41Btn = "Manager clicks &quot;Duyệt chi phí bồi thường&quot; (Approve Compensation).";
const newUc41Btn = "Manager clicks &quot;Xác nhận &amp; Duyệt ghi nhận sự cố&quot; (Manager Review &amp; Approval) in accordance with BR-74.";
doReplace(oldUc41Btn, newUc41Btn, 'UC41 Button Click');

// 6. UC66 Chronological Timeline & 3 Tabs
const oldUc66List = "Rental Contracts: Booking code, renter name, contact number, pickup/return dates.";
const newUc66List = "Tab 1 - Lịch sử khách thuê (Rental History): Chronological rental contracts, booking code, renter name, contact number, pickup/return datetime, service staff, and total amount.<w:p/><w:p><w:r><w:t>Tab 2 - Sự cố &amp; Hư hỏng đã gặp (Incidents &amp; Damage History): Compact data table displaying renter name, incident details, issue category, estimated/approved cost, and current status, without photo clutter.<w:p/><w:p><w:r><w:t>Tab 3 - Lịch sử bảo dưỡng &amp; Đăng kiểm (Maintenance &amp; Inspection History): Combined technical records of 10,000 km periodic servicing (servicing ODO, next due ODO, invoice amount, garage receipt) and statutory registration inspections. (Legacy end-of-day daily lot inventory is completely removed in accordance with BR-82).";
doReplace(oldUc66List, newUc66List, 'UC66 3 Streamlined Tabs');

console.log(`\nCompleted ${successCount} exact replacements.`);
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Successfully saved document.xml!');
