const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

console.log('=== ALIGNING SECTION 4 UC SPECS TO EXACT PROJECT IMPLEMENTATION ===');
let patchCount = 0;

function replaceText(oldStr, newStr, label) {
    if (xml.includes(oldStr)) {
        xml = xml.replace(oldStr, newStr);
        patchCount++;
        console.log(`[OK] ${label}`);
        return true;
    } else {
        console.warn(`[WARN] Not found: ${label}`);
        return false;
    }
}

// -------------------------------------------------------------
// 1. UC12: Check Vehicle Availability
// -------------------------------------------------------------
const oldUc12Pre = "The vehicle is active (Status = 'Available'). The customer has specified pickup and return timestamps.";
const newUc12Pre = "The vehicle is active (Status = 'Available'). The vehicle current odometer has not reached or exceeded its 10,000 km periodic maintenance milestone (BR-89). The customer has specified valid pickup and return timestamps.";
replaceText(oldUc12Pre, newUc12Pre, 'UC12 Preconditions');

const oldUc12Flow1 = "The system checks whether the vehicle has existing overlapping bookings";
const newUc12Flow1 = "The system checks whether the vehicle current odometer is due for 10,000 km periodic maintenance (BR-89). If CurrentOdo >= NextMaintenanceOdo or remaining km <= 0, the vehicle is locked from rental and status transitions to 'Maintenance' (Bảo dưỡng (Đã khóa thuê)). Otherwise, the system checks for overlapping bookings";
replaceText(oldUc12Flow1, newUc12Flow1, 'UC12 Normal Flow Step 1');

// -------------------------------------------------------------
// 2. UC14: Create Booking
// -------------------------------------------------------------
const oldUc14Desc = "creating a rental reservation in Pending Payment status with a 15-minute temporary hold.";
const newUc14Desc = "strictly validating 10,000 km maintenance milestone readiness (BR-89) and statutory inspection limits (BR-77, BR-88), creating a rental reservation in Pending Payment status with a 15-minute temporary hold under the 100% Cashless policy (BR-80).";
replaceText(oldUc14Desc, newUc14Desc, 'UC14 Description');

// -------------------------------------------------------------
// 3. UC43: Process Deposit Settlement
// -------------------------------------------------------------
// In UC43: Primary Actor should be Manager
// Let's find UC43 Primary Actor text in XML
const oldUc43Actor = 'UC43 - Process Deposit Settlement Created By SWP391 Team Date Created 23/07/2026 Primary Actor Staff, Manager';
const newUc43Actor = 'UC43 - Process Deposit Settlement Created By SWP391 Team Date Created 23/07/2026 Primary Actor Manager';
replaceText(oldUc43Actor, newUc43Actor, 'UC43 Primary Actor to Manager');

const oldUc43Desc = 'Authorizes and executes the deposit settlement directly upon return inspection completion: releasing the net refundable deposit balance back to the customer, while informing the customer of their ongoing liability for traffic surveillance camera fines (phạt nguội).';
const newUc43Desc = 'Manager conducts final financial deposit settlement at /complete-contract upon return inspection completion: reviewing security deposit collected via dynamic VietQR MBBank (BR-80), calculating deductions (extra mileage, fuel surcharge, approved incident damage compensation), and executing automated instant deposit refund payout via Napas 24/7 fintech gateway (BR-86) directly to the customer\'s verified bank account.';
replaceText(oldUc43Desc, newUc43Desc, 'UC43 Description');

const oldUc43Step1 = 'Staff executes the deposit settlement process upon vehicle return.';
const newUc43Step1 = 'Manager accesses /complete-contract (Quyết toán &amp; Đóng hợp đồng) and loads the contract settlement dossier.';
replaceText(oldUc43Step1, newUc43Step1, 'UC43 Step 1 Manager access');

const oldUc43Step2 = 'Staff executes bank transfer to customer\'s account or refunds via payment gateway. Staff uploads a photo of the bank transfer confirmation receipt for accounting reconciliation (BR-75).';
const newUc43Step2 = 'The system triggers automated instant bank transfer refund via the Napas 24/7 fintech payout gateway (BR-86) directly to the customer\'s verified bank account within 5 minutes. Manager confirms payout transaction and uploads/archives the bank transfer confirmation receipt for accounting reconciliation (BR-75).';
replaceText(oldUc43Step2, newUc43Step2, 'UC43 Step 2 Automated Napas 24/7 payout');

// -------------------------------------------------------------
// 4. UC44: Complete Rental Contract
// -------------------------------------------------------------
const oldUc44Actor = 'UC44 - Complete Rental Contract Created By SWP391 Team Date Created 23/07/2026 Primary Actor Staff, Manager';
const newUc44Actor = 'UC44 - Complete Rental Contract Created By SWP391 Team Date Created 23/07/2026 Primary Actor Manager';
replaceText(oldUc44Actor, newUc44Actor, 'UC44 Primary Actor to Manager');

const oldUc44Step1 = 'Staff clicks &quot;Đóng hợp đồng&quot; on /staff/contract/complete.';
const newUc44Step1 = 'Manager clicks &quot;Hoàn tất &amp; Đóng hợp đồng&quot; on /complete-contract.';
replaceText(oldUc44Step1, newUc44Step1, 'UC44 Step 1 Manager action');

const oldUc44Desc = 'recording the completion of all customer financial obligations, and releasing the vehicle to fleet management.';
const newUc44Desc = 'recording the completion of all customer financial obligations, archiving an immutable legal audit snapshot with digital signatures and trip metrics (BR-83), and releasing the vehicle back to fleet management.';
replaceText(oldUc44Desc, newUc44Desc, 'UC44 Description');

// -------------------------------------------------------------
// 5. UC46: Check Extension Availability
// -------------------------------------------------------------
const oldUc46Desc = 'Checks whether the vehicle schedule can accommodate the extension request without conflicting with subsequent bookings.';
const newUc46Desc = 'Evaluates rental extension feasibility against statutory inspection expiration date (BR-77, BR-88) and subsequent booking schedules. Auto-approves extensions with duration <= 24 hours and calculates additional rental fees for online payment (BR-57, BR-58).';
replaceText(oldUc46Desc, newUc46Desc, 'UC46 Description');

// -------------------------------------------------------------
// 6. UC65: Legacy Daily Lot Inspection Discontinued
// -------------------------------------------------------------
const oldUc65Step1 = '1. Staff navigates to the Idle Vehicle Management screen (/staff/lot-inspection).';
const newUc65Step1 = '1. Operational Note: The legacy daily lot inventory screen (/staff/lot-inspections) and manager report (/manager/lot-reports) have been discontinued in accordance with BR-82. Station staff focuses on pre-handover and return inspections.';
replaceText(oldUc65Step1, newUc65Step1, 'UC65 Step 1 Discontinued Note');

// -------------------------------------------------------------
// 7. UC66: Vehicle Lifecycle 3 Tabs
// -------------------------------------------------------------
const oldUc66Pre = 'Admin or Manager is authenticated. Target vehicle exists in the database.';
const newUc66Pre = 'Admin or Manager is authenticated with valid portal permissions. Target vehicle exists in the database. The vehicle lifecycle view (/admin/vehicles/detail?id={id}) is initialized with 4 top KPI metric cards and 3 consolidated operational tabs.';
replaceText(oldUc66Pre, newUc66Pre, 'UC66 Preconditions');

console.log(`\n=== SECTION 4 UPDATE COMPLETED with ${patchCount} successful patches ===`);
fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('Saved document.xml successfully!');
