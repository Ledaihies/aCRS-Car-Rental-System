const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

console.log('=== STARTING SRS DOCUMENT UPDATE ===');
console.log('Initial XML length:', xml.length);

let totalReplacements = 0;

function safeReplace(target, replacement, description) {
    if (xml.includes(target)) {
        xml = xml.replace(target, replacement);
        totalReplacements++;
        console.log(`[OK] Replaced: ${description}`);
        return true;
    } else {
        console.warn(`[WARN] Target NOT found for: ${description}`);
        return false;
    }
}

// =========================================================================
// 1. UPDATE BR-74 IN BUSINESS RULES TABLE
// =========================================================================
const oldBR74 = 'The Manager is authorized to open Section 2 to record additional incidents that occur. The Manager must provide a detailed reason and upload at least one photo as evidence of the actual damage.';
const newBR74 = 'Strict Operational Separation in Incident Evaluation and Approval: Station Staff on duty conducts physical return inspection, documents actual damage with evidence photos, and establishes/estimates initial compensation costs. The Manager&#39;s authority is strictly designated to formal audit review and official approval/recording (&quot;Phê duyệt &amp; Ghi nhận Sự cố&quot;). The Manager verifies staff findings, customer statements, and garage invoices without arbitrarily modifying compensation amounts, maintaining objective audit separation between physical assessment and managerial approval.';
safeReplace(oldBR74, newBR74, 'BR-74 text in Business Rules table');

// =========================================================================
// 2. UPDATE BR-82 IN BUSINESS RULES TABLE (Discontinue Daily Lot Inspection)
// =========================================================================
const oldBR82 = 'Station staff assigned to Shift 3 (Night Shift: 22:00 - 06:00) must perform physical lot audits and upload photographic evidence (verifying odometer, fuel level ≥10%, exterior integrity, and interior cleanliness) for all idle parked vehicles at the central station lot.';
const newBR82 = 'Streamlined Station Operations and Event-Driven Fleet Lifecycle Auditing: The legacy end-of-day daily lot inventory checklist (&quot;Kiểm kê bãi cuối ngày&quot;) is discontinued to eliminate operational redundancy and optimize station turnaround efficiency. Fleet vehicle condition, health, and status transitions are governed entirely by event-driven operations: (1) Pre-handover inspection (UC28), (2) Return inspection with automated maintenance routing (UC35, BR-84), and (3) Periodic 10,000 km ODO maintenance &amp; registration inspection lifecycle tracking (UC66, UC72, UC73).';
safeReplace(oldBR82, newBR82, 'BR-82 text in Business Rules table');

// =========================================================================
// 3. UPDATE BR-84 IN BUSINESS RULES TABLE (Return Inspection & Damage Routing)
// =========================================================================
const oldBR84 = 'Return vehicle inspection systematically computes total trip distance (KmDriven = ReturnOdometer - HandoverOdometer) and assesses fuel shortage surcharges if the return fuel percentage is lower than the recorded pre-handover level.';
const newBR84 = 'Post-Rental Return Inspection, Damage Evaluation, and Automated Fleet Maintenance Routing: Upon vehicle return check-out: (1) The system systematically computes trip mileage (KmDriven = ReturnOdometer - HandoverOdometer) and fuel difference surcharges. (2) Damage-Triggered Maintenance Routing: If Staff records new exterior/interior damage or if Customer reported in-trip incidents, the system automatically transitions vehicle status to &#39;Maintenance&#39; (Bảo dưỡng) and generates an urgent maintenance ticket detailing the specific damage reasons identified by Staff or Customer. (3) Clean Vehicle Readiness: If Staff records zero damage and Customer reported zero incidents (and vehicle ODO has not reached the 10,000 km periodic maintenance milestone), vehicle status transitions directly to &#39;Available&#39; (Sẵn sàng) at the station lot for immediate turnaround without unnecessary maintenance delays.';
safeReplace(oldBR84, newBR84, 'BR-84 text in Business Rules table');

// =========================================================================
// 4. ADD BR-89 TO BUSINESS RULES TABLE (10,000 km Maintenance Booking Lock)
// =========================================================================
// We locate the row for BR-88 and insert BR-89 row right after it.
const br88RowRegex = /(<w:tr\b[\s\S]*?BR-88[\s\S]*?<\/w:tr>)/i;
const br88Match = xml.match(br88RowRegex);
if (br88Match) {
    const br88Row = br88Match[1];
    // Create new BR-89 row modeled after BR-88 row structure
    const br89Row = br88Row
        .replace(/BR-88/g, 'BR-89')
        .replace(/Automated Vehicle Registration Inspection 30-Day Alert and Fleet Safety Monitoring[\s\S]*?fees automatically synchronize with technical financial accounting\./g, 
                 'Automated Booking Lock and Maintenance Status Transition for Vehicles Reaching 10,000 km Maintenance Milestone: When an Available vehicle&#39;s current odometer reaches or exceeds its 10,000 km periodic maintenance cycle threshold (CurrentOdometer &gt;= NextMaintenanceOdometer, or remaining distance &lt;= 0 km / overdue), the system strictly prohibits customer rental bookings and automatically transitions the vehicle status from &#39;Available&#39; to &#39;Maintenance&#39; (Bảo dưỡng), displaying the operational notice &quot;Trạng thái: Bảo dưỡng (Đã khóa thuê)&quot;. The vehicle remains locked from customer search and booking catalogs until garage maintenance is physically conducted and technical acceptance sign-off is completed by Staff/Manager.');
    
    xml = xml.replace(br88Row, br88Row + '\n' + br89Row);
    totalReplacements++;
    console.log('[OK] Added BR-89 row after BR-88 in Business Rules table');
} else {
    console.warn('[WARN] BR-88 row not found for BR-89 insertion');
}

// =========================================================================
// 5. UPDATE SECTION 3.1 ACTORS
// =========================================================================
const oldStaffActor = 'Key duties include verifying customer credentials, conducting vehicle handover/return inspections (recording ODO, fuel/battery levels, photos, and signatures), handling incidents, and performing daily lot inspections during the evening shift.';
const newStaffActor = 'Key duties include verifying customer credentials, conducting vehicle handover/return inspections (recording ODO, fuel/battery levels, damage assessment, photos, and digital signatures), estimating initial damage costs, handling incidents, and managing periodic maintenance turnarounds.';
safeReplace(oldStaffActor, newStaffActor, 'Staff Actor in Section 3.1');

const oldManagerActor = 'incident damage approvals, deposit refund authorizations, and revenue reports.';
const newManagerActor = 'incident damage audit review &amp; recording (&quot;Phê duyệt &amp; Ghi nhận Sự cố&quot;), automated deposit refund authorizations, shift report approvals, and revenue reports.';
safeReplace(oldManagerActor, newManagerActor, 'Manager Actor in Section 3.1');

// =========================================================================
// 6. UPDATE SECTION 3.2 USE CASES TABLE
// =========================================================================
// UC65 description in Section 3.2 table
const oldUc65Desc = 'Allows station staff on duty to physically inspect, maintain, and record 4-point condition metrics for vehicles idle for 7+ days (12V battery test/engine idle/EV charge, 4-tire pressure, ODO/fuel, cleanliness). Automatically switches vehicle status to &#39;Maintenance&#39; if battery death or critical defect is detected to block customer bookings, and enables Manager maintenance review and sign-off to restore &#39;Available&#39; status.';
const newUc65Desc = '(Discontinued / Superseded by Event-Driven Fleet Lifecycle &amp; Maintenance): The legacy end-of-day daily lot inventory checklist has been discontinued in favor of event-driven pre-handover and return inspections (UC28, UC35) combined with automated periodic 10,000 km ODO maintenance routing (UC73, BR-89).';
safeReplace(oldUc65Desc, newUc65Desc, 'UC65 in Section 3.2 table');

// UC66 description in Section 3.2 table
const oldUc66Desc = 'Allows Admin and Manager to track the entire operational lifecycle of a specific vehicle, including historical rental bookings, renter identities, handover/return inspections, maintenance logs, and incident records.';
const newUc66Desc = 'Allows Admin and Manager to track the entire operational lifecycle of an individual vehicle across 3 consolidated tabs: (1) Lịch sử khách thuê (Rental history and customer info), (2) Sự cố &amp; Hư hỏng đã gặp (Compact incident list with renter, issue details, type, cost, status, no photo clutter), and (3) Lịch sử bảo dưỡng &amp; Đăng kiểm (Combined maintenance and statutory registration inspection logs with ODO, invoice proof, garage metrics).';
safeReplace(oldUc66Desc, newUc66Desc, 'UC66 in Section 3.2 table');

// =========================================================================
// 7. UPDATE SECTION 4.1 UC35 (Complete Return Vehicle Inspection)
// =========================================================================
const oldUc35Desc = 'Records return odometer and fuel level, automatically computes trip mileage (KmDriven) and fuel difference, compares vehicle condition against baseline pre-handover records, and assesses any new exterior/interior damage.';
const newUc35Desc = 'Records return odometer and fuel level, automatically computes trip mileage (KmDriven) and fuel difference, evaluates any new exterior/interior damage or customer-reported incidents, and automatically routes damaged vehicles into &#39;Maintenance&#39; status while returning clean vehicles directly to &#39;Available&#39; status.';
safeReplace(oldUc35Desc, newUc35Desc, 'UC35 Description');

const oldUc35Post = 'A return inspection record is created in vehicle inspection records with InspectionType = &#39;Return&#39;.';
const newUc35Post = 'A return inspection record is created with InspectionType = &#39;Return&#39;. If damages or customer incidents are recorded, vehicle status transitions to &#39;Maintenance&#39; (Bảo dưỡng) with specific maintenance reason logged. If clean and no incidents exist (and ODO &lt; 10,000 km maintenance milestone), vehicle status transitions directly to &#39;Available&#39; (Sẵn sàng).';
safeReplace(oldUc35Post, newUc35Post, 'UC35 Postconditions');

const oldUc35Step5 = 'Staff inspects vehicle exterior and interior against the pre-handover photos (UC28). If new scratches, dents, or broken components are found, Staff uploads photo proof and notes the damage description.';
const newUc35Step5 = 'Staff inspects vehicle exterior and interior against pre-handover photos (UC28) and checks for any customer in-trip incident reports. If new scratches, dents, or broken components are detected, Staff uploads photo evidence, notes the damage description, and establishes the estimated initial compensation cost. The system automatically marks the vehicle for maintenance routing.';
safeReplace(oldUc35Step5, newUc35Step5, 'UC35 Normal Flow Step 5');

const oldUc35A1 = 'A1 — No Damages Detected: Vehicle is returned in identical condition with full fuel → System flags zero damage penalties.';
const newUc35A1 = 'A1 — Clean Vehicle Return (No Damages &amp; No Customer Incidents): Staff detects zero damage and customer reported no in-trip issues. The system sets vehicle status directly to &#39;Available&#39; (Sẵn sàng) at the station lot (provided current ODO has not reached the 10,000 km maintenance milestone).<w:p/><w:p><w:r><w:t>A2 — Damage / Incident Detected Maintenance Routing: Staff records damage or customer reported incidents during the trip. Upon saving the return inspection, the system automatically switches vehicle status to &#39;Maintenance&#39; (Bảo dưỡng), logs an urgent maintenance ticket with reason (&quot;[Biên bản trả xe] Phát hiện tổn thất mới&quot; or customer incident reason), and locks the vehicle from customer bookings until repaired.</w:t></w:r></w:p>';
safeReplace(oldUc35A1, newUc35A1, 'UC35 Alternative Flow A1 & A2');

// =========================================================================
// 8. UPDATE SECTION 4.1 UC40 & UC41 (Incident Management & Manager Approval)
// =========================================================================
const oldUc40Desc = 'Allows managers to track garage inspection quotes, repair timelines, insurance claim filings, and liability allocations.';
const newUc40Desc = 'Allows managers to review and formally record incident and damage cases reported by staff or customers. Manager reviews staff inspection findings, damage photo evidence, and garage repair quotes in a streamlined review interface without arbitrary cost modification (BR-74).';
safeReplace(oldUc40Desc, newUc40Desc, 'UC40 Description');

const oldUc41Desc = 'Formal approval by the Manager of repair charges exceeding 2,000,000 VND to authorize deducting the damages from the customer&#39;s security deposit.';
const newUc41Desc = 'Formal audit review and official approval/recording (&quot;Phê duyệt &amp; Ghi nhận Sự cố&quot;) by the Manager to validate damage cases and authorize deducting verified repair expenses from the customer&#39;s security deposit. Manager verifies staff-assessed costs and garage invoices without arbitrarily inputting or altering compensation fees.';
safeReplace(oldUc41Desc, newUc41Desc, 'UC41 Description');

const oldUc41Step2 = 'If repair charges exceed 2,000,000 VND, Manager formal sign-off is systematically required (BR-51). Manager clicks &quot;Duyệt chi phí bồi thường&quot; (Approve Compensation).';
const newUc41Step2 = 'Manager reviews the streamlined incident dossier (Incident Type, damage description, actual damage photos, staff proposed cost, status). Manager clicks &quot;Xác nhận &amp; Duyệt ghi nhận sự cố&quot; (Manager Review &amp; Approval) in accordance with BR-74.';
safeReplace(oldUc41Step2, newUc41Step2, 'UC41 Normal Flow Step 2');

// =========================================================================
// 9. UPDATE SECTION 4.1 UC60 (Customer Account Management - No Detail Modal)
// =========================================================================
const oldUc60Desc = 'Allows the system administrator to view, create, activate, deactivate, or lock user accounts across the entire directory, preserving transactional history.';
const newUc60Desc = 'Allows the system administrator to manage internal accounts (Staff, Manager) and customer accounts across the directory. For Customer Accounts (/admin/customers), Admin views essential legal and rental metrics (Name, Contact, KYC/CCCD status, Total rental trips, Total spend, Account status) directly on the main responsive table, with inline Lock/Unlock controls, eliminating redundant modal popups.';
safeReplace(oldUc60Desc, newUc60Desc, 'UC60 Description');

// =========================================================================
// 10. UPDATE SECTION 4.1 UC65 (Discontinued Daily Lot Inspection)
// =========================================================================
const oldUc65Header = 'UC65 - Inspect Idle Station Vehicles &amp; Report Maintenance';
const newUc65Header = 'UC65 - Fleet Idle Monitoring &amp; Event-Driven Maintenance Routing (Discontinued Legacy Daily Lot Inspection)';
safeReplace(oldUc65Header, newUc65Header, 'UC65 Header');

const oldUc65Intro = 'Allows station staff on duty to physically inspect, maintain, and record operational parameters of vehicles that have been idle in the station parking lot for 7 days or more.';
const newUc65Intro = 'Operational Note: The legacy end-of-day daily lot inventory checklist (&quot;Kiểm kê bãi cuối ngày&quot;) has been discontinued across station operations in accordance with BR-82. Fleet maintenance, technical health, and status transitions are governed entirely by event-driven operations: pre-handover check (UC28), return inspection with automatic damage maintenance routing (UC35, BR-84), and periodic 10,000 km ODO maintenance (UC73, BR-89).';
safeReplace(oldUc65Intro, newUc65Intro, 'UC65 Intro Note');

// =========================================================================
// 11. UPDATE SECTION 4.1 UC66 (Vehicle Lifecycle 3 Streamlined Tabs)
// =========================================================================
const oldUc66Flow = 'The system presents a structured chronological timeline: Rental Contracts: Booking code, renter name, contact number, pickup/return dates. Mileage Tracking: ODO before and after rental, total km driven per trip. Damage &amp; Incident Log: Historical accidents, repair costs, and garage invoices (BR-50). Maintenance History: Servicing dates, oil changes, tire rotations.';
const newUc66Flow = 'The system renders the vehicle lifecycle interface consolidated into 3 streamlined operational tabs (with legacy daily lot inventory completely removed): (1) Tab 1 - Lịch sử khách thuê (Rental History): Chronological booking records, renter identity, contact, pickup/return datetime, service staff, and total amount. (2) Tab 2 - Sự cố &amp; Hư hỏng đã gặp (Incidents &amp; Damage History): Compact data table displaying renter name, incident details, issue category, estimated/approved cost, and current status, without photo clutter. (3) Tab 3 - Lịch sử bảo dưỡng &amp; Đăng kiểm (Maintenance &amp; Inspection History): Combined technical records of 10,000 km periodic servicing (servicing ODO, next due ODO, invoice amount, garage receipt) and statutory registration inspections.';
safeReplace(oldUc66Flow, newUc66Flow, 'UC66 3 Streamlined Tabs Flow');

// =========================================================================
// 12. UPDATE SECTION 4.1 UC73 (10,000 km Maintenance & Booking Lock)
// =========================================================================
const oldUc73Trig = '1. Automated alert triggered when vehicle ODO approaches or exceeds the 10,000 km periodic maintenance cycle (RemainingKm &lt;= 1,000 km).';
const newUc73Trig = '1. Automated alert and booking lock triggered when vehicle ODO reaches or exceeds the 10,000 km periodic maintenance cycle (RemainingKm &lt;= 0 km or current ODO &gt;= next maintenance ODO). System automatically sets vehicle status to &#39;Maintenance&#39; (&quot;Bảo dưỡng (Đã khóa thuê)&quot;) and blocks customer bookings (BR-89).';
safeReplace(oldUc73Trig, newUc73Trig, 'UC73 Trigger');

const oldUc73Desc = 'Manages the complete lifecycle of periodic 10,000 km fleet maintenance and unexpected technical repairs. Periodic maintenance is strictly evaluated on a fixed 10,000 km ODO cycle (without a 6-month rule).';
const newUc73Desc = 'Manages the complete lifecycle of periodic 10,000 km fleet maintenance and unexpected technical repairs. Periodic maintenance is strictly evaluated on a fixed 10,000 km ODO cycle (without a 6-month rule). In accordance with BR-89, when an Available vehicle reaches its 10,000 km maintenance milestone, the system automatically blocks customer rental bookings and sets vehicle status to &#39;Maintenance&#39; (Bảo dưỡng (Đã khóa thuê)).';
safeReplace(oldUc73Desc, newUc73Desc, 'UC73 Description');

// =========================================================================
// 13. UPDATE SECTION 5.1 SCREEN INVENTORY & MANAGER PORTAL MODULES
// =========================================================================
// Replace any screen inventory mention of lot-reports with unified Manager Sidebar navigation
const oldMgrScreens = 'Manager accesses the Manager Portal (&quot;Báo cáo xe lưu bãi&quot;)';
const newMgrScreens = 'Manager accesses the Manager Portal (Unified 11-module navigation)';
safeReplace(oldMgrScreens, newMgrScreens, 'Manager Portal Navigation in Screen Inventory');

console.log('\n=== UPDATE SUMMARY ===');
console.log(`Total successful replacements made: ${totalReplacements}`);
console.log('Final XML length:', xml.length);

fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Successfully saved updated document.xml!');
