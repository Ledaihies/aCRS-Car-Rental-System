const fs = require('fs');
const path = require('path');

const xmlPath = path.join(__dirname, 'srs_backup_extracted', 'word', 'document.xml');
let xml = fs.readFileSync(xmlPath, 'utf8');

console.log('=== STARTING DEEP ALIGNMENT OF SECTION 4 UC SPECIFICATIONS ===');

// Helper to make an XML paragraph matching document formatting
function makePara(text) {
    const escaped = text
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
    return `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:widowControl w:val="0"/><w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:pPr><w:r w:rsidDel="00000000" w:rsidR="00000000" w:rsidRPr="00000000"><w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escaped}</w:t></w:r></w:p>`;
}

// Find UC Heading & Table
function getUC(num) {
    const pRegex = new RegExp('<w:p\\b[^>]*>(?:(?!<\\/w:p>)[\\s\\S])*?4\\.1\\.' + num + '(?:(?!<\\/w:p>)[\\s\\S])*?<\\/w:p>', 'g');
    let m = pRegex.exec(xml);
    if (!m) return null;
    const start = m.index + m[0].length;
    const tblStart = xml.indexOf('<w:tbl', start);
    const tblEnd = xml.indexOf('</w:tbl>', tblStart) + 8;
    const tblXml = xml.substring(tblStart, tblEnd);
    return {
        headingMatch: m[0],
        headingIndex: m.index,
        tblStart,
        tblEnd,
        tblXml
    };
}

// Update row in a table
// rowIndex is 1-based (1 to 15)
function updateRowContent(tblXml, rowIndex, newContentArray) {
    const trMatches = [...tblXml.matchAll(/<w:tr\b[^>]*>[\s\S]*?<\/w:tr>/g)];
    if (rowIndex < 1 || rowIndex > trMatches.length) {
        console.error(`Row ${rowIndex} out of bounds (${trMatches.length})`);
        return tblXml;
    }
    const oldRowXml = trMatches[rowIndex - 1][0];
    const tcMatches = [...oldRowXml.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];

    let newRowXml = oldRowXml;

    if (rowIndex === 1) {
        // Single cell
        const tc = tcMatches[0][0];
        const prEnd = tc.indexOf('</w:tcPr>');
        const tcPr = prEnd !== -1 ? tc.substring(0, prEnd + 9) : '<w:tc><w:tcPr><w:shd w:fill="003366" w:val="clear"/></w:tcPr>';
        const newParas = newContentArray.map(t => {
            const escaped = t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&apos;');
            return `<w:p w:rsidR="00000000" w:rsidDel="00000000" w:rsidP="00000000" w:rsidRDefault="00000000" w:rsidRPr="00000000"><w:pPr><w:widowControl w:val="0"/><w:jc w:val="center"/><w:rPr><w:b w:val="1"/><w:bCs w:val="1"/><w:color w:val="ffffff"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr></w:pPr><w:r w:rsidDel="00000000" w:rsidR="00000000" w:rsidRPr="00000000"><w:rPr><w:b w:val="1"/><w:bCs w:val="1"/><w:color w:val="ffffff"/><w:sz w:val="24"/><w:szCs w:val="24"/><w:rtl w:val="0"/></w:rPr><w:t xml:space="preserve">${escaped}</w:t></w:r></w:p>`;
        }).join('');
        const newTc = tcPr + newParas + '</w:tc>';
        newRowXml = oldRowXml.replace(tc, newTc);
    } else if (rowIndex === 3) {
        // 4 cells: Primary Actor in Cell 1, Secondary in Cell 3
        const primaryActor = newContentArray[0];
        const secondaryActor = newContentArray.length > 1 ? newContentArray[1] : undefined;

        let cell1 = tcMatches[1][0];
        const p1 = makePara(primaryActor);
        const prEnd1 = cell1.indexOf('</w:tcPr>');
        const tcPr1 = prEnd1 !== -1 ? cell1.substring(0, prEnd1 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newCell1 = tcPr1 + p1 + '</w:tc>';

        let res = oldRowXml.replace(cell1, newCell1);

        if (secondaryActor !== undefined) {
            let cell3 = tcMatches[3][0];
            const p3 = makePara(secondaryActor);
            const prEnd3 = cell3.indexOf('</w:tcPr>');
            const tcPr3 = prEnd3 !== -1 ? cell3.substring(0, prEnd3 + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
            const newCell3 = tcPr3 + p3 + '</w:tc>';
            res = res.replace(cell3, newCell3);
        }
        newRowXml = res;
    } else {
        // 2 cells: Cell 0 is Label, Cell 1 is Value
        const valTc = tcMatches[1][0];
        const prEnd = valTc.indexOf('</w:tcPr>');
        const tcPr = prEnd !== -1 ? valTc.substring(0, prEnd + 9) : '<w:tc><w:tcPr><w:gridSpan w:val="3"/><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
        const newParas = newContentArray.map(t => makePara(t)).join('');
        const newValTc = tcPr + newParas + '</w:tc>';
        newRowXml = oldRowXml.replace(valTc, newValTc);
    }

    return tblXml.replace(oldRowXml, newRowXml);
}

// Function to update multiple rows of a specific UC
function updateUC(num, updates) {
    const uc = getUC(num);
    if (!uc) {
        console.error(`UC ${num} NOT FOUND`);
        return;
    }
    let curTblXml = uc.tblXml;
    for (const [rowIndex, contentArray] of Object.entries(updates)) {
        curTblXml = updateRowContent(curTblXml, parseInt(rowIndex), contentArray);
    }
    xml = xml.substring(0, uc.tblStart) + curTblXml + xml.substring(uc.tblEnd);
    console.log(`[UPDATED] UC ${num}`);
}

// ----------------------------------------------------------------------
// 1. UC12: Check Vehicle Availability
// ----------------------------------------------------------------------
updateUC(12, {
    6: [
        "The vehicle is active (Status = 'Available'). The vehicle current odometer has not reached or exceeded its 10,000 km periodic maintenance milestone (CurrentOdo < NextMaintenanceOdo, BR-89). The customer has specified valid pickup and return timestamps."
    ],
    8: [
        "The system receives the target vehicleId, pickupDateTime, and returnDateTime.",
        "The system evaluates whether the vehicle is due for periodic 10,000 km maintenance (BR-89). If CurrentOdo >= NextMaintenanceOdo (or remaining distance <= 0 km), the vehicle is strictly locked from customer rental and search availability, transitioning vehicle status to 'Maintenance' (Bảo dưỡng (Đã khóa thuê)).",
        "The system verifies that the rental timeframe satisfies duration constraints: Rental duration is at least 24 hours (BR-03), pickup time is scheduled at least 2 hours in advance (BR-04), and the vehicle transitions immediately to Available status upon return without any mandatory buffer delay (BR-05).",
        "The system queries Bookings, RentalContracts, and VehicleMaintenance to verify that no confirmed booking (Confirmed), active contract (InProgress), or scheduled maintenance block overlaps with the requested interval (BR-18).",
        "The system verifies that the rental period does not exceed or overlap with the vehicle's statutory inspection due date (InspectionDate - BR-77, BR-88).",
        "If all checks pass, the system flags the vehicle as available and allows the customer to proceed to booking creation."
    ],
    10: [
        "E1 — Timeframe Overlap Detected: Another customer has booked the vehicle in the overlapping timeframe → The system displays an alert: \"Xe đã có lịch thuê trong khoảng thời gian này. Vui lòng chọn khung giờ khác hoặc xe khác (BR-18).\"",
        "E2 — Vehicle Under Maintenance: The vehicle has scheduled maintenance → Displays: \"Xe đang có lịch bảo dưỡng định kỳ.\"",
        "E3 — Vehicle Inspection Expiring: Rental period overlaps with vehicle statutory inspection date → Displays: \"Không thể đặt xe do xe sắp đến hạn kiểm định kỹ thuật (BR-77, BR-88).\"",
        "E4 — Vehicle 10,000 km Maintenance Milestone Reached: Vehicle current ODO reaches or exceeds 10,000 km threshold → Displays: \"Xe đã đạt mốc 10.000 km cần bảo dưỡng định kỳ và tạm thời khóa thuê (BR-89).\""
    ],
    13: [
        "BR-03, BR-04, BR-05, BR-18, BR-77, BR-88, BR-89"
    ]
});

// ----------------------------------------------------------------------
// 2. UC14: Create Booking
// ----------------------------------------------------------------------
updateUC(14, {
    5: [
        "Allows customers to review rental schedules, contact details, driver qualifications, pricing breakdowns, and deposit requirements, strictly validating 10,000 km maintenance milestone readiness (BR-89) and statutory inspection limits (BR-77, BR-88), creating a rental reservation in Pending Payment status with a 15-minute temporary hold under the 100% Cashless policy (BR-80)."
    ],
    8: [
        "The customer is on the booking confirmation screen (/booking-confirmation).",
        "The system pre-fills customer profile information (Full Name, Phone Number, Email) and displays the selected vehicle specifications, station address, pickup timestamp, and return timestamp.",
        "The system verifies that the vehicle is active ('Available'), not due for 10,000 km periodic maintenance (BR-89), and the return date does not exceed statutory inspection expiration (BR-77, BR-88).",
        "The system renders the pricing breakdown: Rental base rate, 10% VAT, and mandatory security deposit (BR-80). Under the 100% Cashless policy (BR-80), online booking payment covers the rental fee via VNPay/VietQR, while security deposit is settled via dynamic VietQR MBBank at vehicle handover.",
        "The customer confirms driver age (>= 21 years old) and possesses a valid driving license (BR-21, BR-36).",
        "The customer clicks \"Xác nhận đặt xe\". The system creates a new booking record in Bookings with BookingStatus = 'Pending Payment' and starts a 15-minute reservation timer (BR-19, BR-20)."
    ],
    13: [
        "BR-18, BR-19, BR-20, BR-21, BR-36, BR-77, BR-80, BR-88, BR-89"
    ]
});

// ----------------------------------------------------------------------
// 3. UC34: Receive Returned Vehicle
// ----------------------------------------------------------------------
updateUC(34, {
    3: ["Staff", "Customer"],
    5: [
        "Staff physically meets the customer, takes back the vehicle keys and registration documents, conducts odometer and fuel checks, and initiates physical return inspection (UC35) to evaluate trip metrics and damages."
    ],
    8: [
        "Staff greets the customer at the return station bay.",
        "Staff receives the vehicle keys, registration copy, and insurance papers.",
        "Staff verifies that the vehicle license plate matches the active contract.",
        "Staff invites the customer to witness the physical return inspection (UC35) to record return ODO, fuel level, and check for any new exterior or interior damages or customer-reported incidents."
    ],
    13: [
        "BR-44, BR-84"
    ]
});

// ----------------------------------------------------------------------
// 4. UC35: Complete Return Vehicle Inspection
// ----------------------------------------------------------------------
updateUC(35, {
    3: ["Staff", "Customer"],
    5: [
        "Records return odometer and fuel level, automatically computes trip mileage (KmDriven) and fuel difference, evaluates any new exterior/interior damage or customer-reported incidents, and automatically routes damaged vehicles into 'Maintenance' status while returning clean vehicles directly to 'Available' status (BR-84)."
    ],
    6: [
        "Active contract is loaded in the return vehicle inspection service (/staff/inspection/return)."
    ],
    7: [
        "A return inspection record is created with InspectionType = 'Return'. If new damage or customer in-trip incidents exist, the system automatically transitions vehicle status to 'Maintenance' (Bảo dưỡng) with detailed reasons logged. If clean and no customer incidents exist (and vehicle ODO has not reached the 10,000 km periodic maintenance milestone), vehicle status transitions directly to 'Available' (Sẵn sàng) at the station lot (BR-84)."
    ],
    8: [
        "Staff enters the Return Odometer Reading (km) and selects Return Fuel Level (100%, 75%, 50%, 25%).",
        "The system automatically computes Trip Mileage (KmDriven = ReturnOdometer - HandoverOdometer) and Fuel Difference vs Handover level (BR-45).",
        "Staff inspects vehicle exterior and interior against pre-handover photos (UC28) and evaluates any customer-reported in-trip incidents.",
        "If new scratches, dents, or broken components are detected: Staff uploads damage photos, enters damage descriptions, and establishes/estimates initial compensation cost.",
        "Staff checks accessory checklist (spare tire, toolkit returned intact).",
        "Customer verifies inspection metrics and provides digital signature confirming the return inspection report.",
        "Staff clicks \"Lưu biên bản trả xe\". The system saves the report. If damages or customer in-trip incidents are present: system automatically switches vehicle status to 'Maintenance' (Bảo dưỡng) with reasons logged (BR-84), locking the vehicle from customer bookings. If vehicle is clean with zero damages and zero incidents (and ODO < 10,000 km milestone): vehicle status switches directly to 'Available' (Sẵn sàng) at the station lot.",
        "The system forwards the inspection dossier to Manager for incident review (UC40, UC41) and contract deposit settlement (UC43)."
    ],
    9: [
        "A1 — Clean Return (Zero Damages & Zero Incidents): Vehicle is returned in identical condition with zero damage and no customer incident reports. The system automatically sets vehicle status directly to 'Available' (Sẵn sàng) at the station lot (provided current ODO < 10,000 km maintenance milestone).",
        "A2 — Damage Detected or Incident Reported: If new damages are detected by Staff or in-trip incidents were reported by Customer, the system automatically transitions vehicle status to 'Maintenance' (Bảo dưỡng) with detailed reasons logged and locks the vehicle from customer bookings until repaired (BR-84)."
    ],
    10: [
        "E1 — Return ODO Lower Than Handover ODO: Staff enters a return ODO less than the handover reading → System blocks submission: \"Số km khi trả xe không thể nhỏ hơn số km lúc bàn giao.\"",
        "E2 — Missing Digital Signature: Inspection cannot be completed without customer signature verification."
    ],
    13: [
        "BR-44, BR-45, BR-74, BR-79, BR-84, BR-89"
    ]
});

// ----------------------------------------------------------------------
// 5. UC40: Manage Vehicle Damage Case
// ----------------------------------------------------------------------
updateUC(40, {
    3: ["Manager", "Staff"],
    4: [
        "Staff submits return inspection with damage or customer reports an in-trip incident case."
    ],
    5: [
        "Allows Manager to review and formally record incident and damage cases reported by staff or customers. Manager reviews staff inspection findings, damage photo evidence, and estimated compensation in a streamlined review interface without entering or altering arbitrary costs (BR-74)."
    ],
    6: [
        "Incident case is in Pending (Chờ duyệt) status."
    ],
    7: [
        "Incident case is approved and recorded, and damage compensation deduction is bound to contract settlement."
    ],
    8: [
        "Staff records damage during return inspection (UC35) or in-trip incident report, takes damage photos, and estimates initial compensation cost. Case status is set to 'Pending' (Chờ duyệt).",
        "Manager accesses streamlined review screen at /manager/incidents/review?id={id}.",
        "The system presents the focused incident dossier displaying only necessary case information: Booking code, customer name & contact, vehicle plate, incident category, staff damage description, staff estimated compensation cost, and attached damage photos (BR-74).",
        "Manager audits evidence and verifies accuracy. In accordance with operational role separation, Manager does NOT enter or alter arbitrary compensation costs (BR-74).",
        "Manager clicks \"Xác nhận & Duyệt ghi nhận sự cố\" to approve and record the incident case.",
        "The system transitions incident status to 'ManagerApproved' and forwards the verified deduction to final contract settlement (UC43)."
    ],
    13: [
        "BR-50, BR-51, BR-74, BR-84"
    ]
});

// ----------------------------------------------------------------------
// 6. UC41: Approve Incident Settlement
// ----------------------------------------------------------------------
updateUC(41, {
    3: ["Manager", "None"],
    5: [
        "Formal audit review and official approval/recording (\"Phê duyệt & Ghi nhận Sự cố\") by the Manager to validate damage cases and authorize deducting verified repair expenses from the customer's security deposit. In accordance with BR-74, Manager reviews staff findings and evidence without arbitrarily altering compensation figures."
    ],
    8: [
        "Manager accesses the incident approval queue at /manager/incidents.",
        "Manager verifies incident details and staff initial estimate.",
        "Manager confirms formal review and clicks \"Xác nhận & Duyệt ghi nhận sự cố\" (BR-74).",
        "The system validates Manager role authorization, updates case status to 'ManagerApproved', and binds approved compensation deduction into contract deposit settlement (UC43).",
        "The system notifies station staff and customer of approved incident resolution."
    ],
    13: [
        "BR-51, BR-74, BR-84"
    ]
});

// ----------------------------------------------------------------------
// 7. UC43: Process Deposit Settlement
// ----------------------------------------------------------------------
updateUC(43, {
    3: ["Manager", "Customer"],
    4: [
        "Manager accesses /complete-contract upon return inspection completion to finalize financial settlement."
    ],
    5: [
        "Manager conducts final financial deposit settlement at /complete-contract upon return inspection completion: reviewing security deposit collected via dynamic VietQR MBBank (BR-80), calculating deductions (extra mileage, fuel surcharge, approved incident damage compensation per BR-74), and executing automated instant deposit refund payout via Napas 24/7 fintech gateway (BR-86) directly to the customer's verified bank account within 5 minutes."
    ],
    6: [
        "Return inspection completed and contract is loaded at /complete-contract. Manager has portal financial authorization."
    ],
    7: [
        "Deposit refund/collection transaction is recorded in Payments with Napas 24/7 / VietQR transaction reference, digital accounting receipt is attached, customer deposit status is updated to Settled, and contract transitions to Completed (BR-83, BR-86)."
    ],
    8: [
        "Manager accesses /complete-contract (Quyết toán & Đóng hợp đồng) and loads the contract settlement dossier.",
        "The system calculates net financial balance: Security Deposit collected via VietQR MBBank (BR-80) minus allowable deductions (overdue rental hours, excess mileage, fuel difference, approved damage compensations per BR-74).",
        "If net balance > 0 (Refund due to customer): The system triggers automated instant bank transfer refund via the Napas 24/7 fintech payout gateway (BR-86) directly to customer's verified bank account within 5 minutes. Manager confirms payout transaction and archives transfer confirmation receipt (BR-75).",
        "If net balance < 0 (Deficit collection required): The system dynamically generates an MBBank VietQR code with exact deficit amount and transaction memo (BR-80). Customer scans VietQR to complete instant cashless settlement.",
        "The system creates an immutable payment transaction record in Payments with status 'Refunded' or 'Success'.",
        "The system records customer acknowledgement that they remain legally responsible for any traffic surveillance camera fines (phạt nguội) incurred during the rental timeframe (BR-81).",
        "Deposit status is updated to 'Settled' (BR-53)."
    ],
    10: [
        "E1 — Napas 24/7 Payout Gateway Timeout: System displays retry prompt or allows Manager to re-trigger instant payout with logged transaction ID (BR-86).",
        "E2 — Unsettled Deficit Payment: Customer has not scanned VietQR to pay deficit balance → System blocks contract completion until payment confirmation callback is received (BR-80)."
    ],
    13: [
        "BR-53, BR-74, BR-75, BR-80, BR-81, BR-83, BR-86"
    ]
});

// ----------------------------------------------------------------------
// 8. UC44: Complete Rental Contract
// ----------------------------------------------------------------------
updateUC(44, {
    3: ["Manager", "None"],
    4: [
        "Manager finalizes deposit settlement on /complete-contract and clicks \"Hoàn tất & Đóng hợp đồng\"."
    ],
    5: [
        "Manager executes contract closure at /complete-contract, recording the completion of all customer financial obligations, archiving an immutable legal audit snapshot with digital signatures and trip metrics (BR-83), and releasing the vehicle back to fleet management."
    ],
    6: [
        "Vehicle return inspection is completed (UC35), all incidents are approved (UC41), and deposit settlement is concluded (UC43) (BR-54)."
    ],
    7: [
        "RentalContracts.ContractStatus = 'Completed', Bookings.BookingStatus = 'Completed', immutable audit snapshot archived (BR-83), and vehicle operational status confirmed ('Available' if clean, or 'Maintenance' if damaged/incident reported per BR-84)."
    ],
    8: [
        "Manager navigates to /complete-contract.",
        "The system validates that return inspection is complete (UC35), all incidents are approved (UC41), and deposit settlement is finalized (UC43) (BR-54).",
        "Manager reviews the complete audit summary (pre-handover customer signature, return inspection signature, fuel/ODO metrics, payment proofs).",
        "Manager clicks \"Hoàn tất & Đóng hợp đồng\".",
        "The system generates an immutable legal snapshot (RentalContractArchive) preserving customer digital signature, staff signature, timestamps, odometer, fuel metrics, and financial transactions (BR-83).",
        "The system updates RentalContracts.ContractStatus = 'Completed' and ClosedAt = CURRENT_TIMESTAMP. The system updates Bookings.BookingStatus = 'Completed'.",
        "The system records completion of customer financial obligations (BR-76).",
        "The system confirms vehicle operational status: If damages occurred or in-trip incidents were reported, status remains 'Maintenance' (Bảo dưỡng) with reasons logged (BR-84); if vehicle was clean and current ODO < 10,000 km, status is 'Available' (Sẵn sàng) at the station lot.",
        "The system displays a success toast: \"Hợp đồng thuê xe đã hoàn tất và đóng thành công.\""
    ],
    13: [
        "BR-44, BR-54, BR-76, BR-80, BR-83, BR-84, BR-86"
    ]
});

// ----------------------------------------------------------------------
// 9. UC45: Request Rental Extension
// ----------------------------------------------------------------------
updateUC(45, {
    3: ["Customer", "None"],
    4: [
        "Customer views active contract on /customer/contract-detail?id={id} and clicks \"Gia hạn hợp đồng\"."
    ],
    5: [
        "Allows customers to submit an in-trip rental extension request, specifying additional rental hours or days, calculating estimated extra charges, and initiating automated availability evaluation (UC46)."
    ],
    8: [
        "Customer accesses active contract detail at /customer/contract-detail?id={id}.",
        "Customer clicks \"Gia hạn hợp đồng\" (Extend Contract).",
        "Customer selects the requested new return date and time.",
        "The system calculates the extension duration and computes additional rental charges based on hourly rates (BR-58).",
        "The system invokes availability verification (UC46) to evaluate statutory inspection expiration limits (BR-77, BR-88) and upcoming vehicle booking schedules.",
        "If feasible, system prompts customer to confirm the extension request."
    ],
    13: [
        "BR-56, BR-57, BR-58, BR-77, BR-80, BR-88"
    ]
});

// ----------------------------------------------------------------------
// 10. UC46: Check Extension Availability
// ----------------------------------------------------------------------
updateUC(46, {
    3: ["System, Manager", "Customer"],
    5: [
        "Evaluates rental extension feasibility against statutory inspection expiration date (BR-77, BR-88) and subsequent booking schedules. Auto-approves extensions with duration <= 24 hours (BR-57) and calculates additional rental fees for online cashless payment via VNPay/VietQR (BR-80)."
    ],
    6: [
        "1. Active rental contract exists. 2. Extension request data (target vehicle and requested new return timestamp) is received."
    ],
    7: [
        "Confirms whether extension is feasible without inspection conflicts or booking overlaps; auto-approves extensions <= 24 hours and generates payment link."
    ],
    8: [
        "1. The system evaluates the requested new return timestamp against the vehicle's statutory inspection expiration date (InspectionDate - BR-77, BR-88). If newReturnDate >= InspectionDate, the extension is strictly blocked.",
        "2. The system checks the schedule of the current vehicle for overlapping future reservations.",
        "3. If no upcoming booking exists for the current vehicle, availability is confirmed.",
        "4. If an upcoming customer booking exists on subsequent days, the system queries fleet inventory for an available interchangeable vehicle of the exact same model at the station lot (BR-56).",
        "5. Auto-Approval Logic: If extension duration <= 24 hours and all safety/availability checks pass, the system automatically approves the extension (BR-57). If duration > 24 hours, the request is routed to Manager for approval.",
        "6. The system calculates additional rental fees and generates a 100% cashless payment link (VietQR MBBank / VNPay, BR-80) with a 30-minute reservation hold."
    ],
    9: [
        "A1 — Fleet Model Fully Booked: If all vehicles of the requested model at the station lot have confirmed bookings or maintenance during the overlapping period, the system notifies: \"Không thể gia hạn do tất cả các xe cùng dòng đã kín lịch đặt (BR-56).\"",
        "A2 — Manager Manual Approval: If extension duration > 24 hours, request is sent to Manager queue at /manager/contract-extensions for review and approval."
    ],
    10: [
        "E1 — Exceeds Statutory Inspection Date (BR-77, BR-88): Requested return date exceeds InspectionDate → System strictly blocks extension: \"Không thể gia hạn do vượt quá thời hạn đăng kiểm của xe (BR-77, BR-88).\"",
        "E2 — Payment Timeout: Customer does not complete online payment within 30 minutes → System cancels extension hold and restores original return schedule (BR-80)."
    ],
    13: [
        "BR-05, BR-18, BR-56, BR-57, BR-58, BR-77, BR-80, BR-88"
    ]
});

// ----------------------------------------------------------------------
// 11. UC60: Manage User Accounts
// ----------------------------------------------------------------------
updateUC(60, {
    3: ["Admin", "None"],
    5: [
        "Allows the system administrator to manage internal accounts (Staff, Manager) at /admin/users and customer accounts at /admin/customers. For Customer Accounts, Admin monitors legal KYC dossiers (CCCD, GPLX) and rental history (trips, total spend, incident cases) directly on the main responsive table with direct inline Lock/Unlock controls, eliminating redundant modal popups."
    ],
    8: [
        "Admin navigates to User Management portal.",
        "The screen provides two centralized management tabs:",
        "Tab 1 - Quản lý Tài khoản Nội bộ (Manager & Staff accounts at /admin/users): Admin can view internal staff/manager accounts, create new employee credentials, edit roles/permissions, reset passwords, or toggle account status (Active/Suspended) with self-lock prevention guard (BR-71).",
        "Tab 2 - Quản lý Tài khoản Khách hàng (Customer accounts at /admin/customers): Admin monitors customer legal dossiers (CCCD, KYC verification, profile phone/email), rental activity history (total completed/cancelled trips, cumulative spending, incident damage records), and account status.",
        "For customer accounts, Admin can directly perform inline \"Khóa / Mở khóa\" actions in the responsive table. The redundant detail modal popup has been completely eliminated to streamline administrative monitoring.",
        "All account status updates are immediately committed to Users.AccountStatus (BR-70) and logged to AuditLogs."
    ],
    13: [
        "BR-70, BR-71"
    ]
});

// ----------------------------------------------------------------------
// 12. UC65: Discontinued Daily Lot Inventory
// ----------------------------------------------------------------------
updateUC(65, {
    1: ["UC65 - Discontinued Daily Lot Inventory (Replaced by Event-Driven Fleet Maintenance)"],
    3: ["Staff, Manager", "None"],
    5: [
        "Documents the official discontinuation of legacy daily lot inventory checklists (/staff/lot-inspections, /manager/lot-reports) in accordance with BR-82 and project architectural decisions. Vehicle technical health, battery/fuel status, and maintenance needs are now managed entirely through event-driven workflows: pre-handover inspections (UC28), return inspections (UC35, BR-84), registration inspection monitoring (UC72, BR-88), and periodic 10,000 km maintenance tracking (UC73, BR-89)."
    ],
    6: [
        "System operates under the event-driven fleet maintenance model."
    ],
    7: [
        "Fleet maintenance routing is handled via trip inspections and automated threshold monitors without redundant end-of-day lot paperwork."
    ],
    8: [
        "1. Operational Transition: The legacy end-of-day lot inventory checklist screen (/staff/lot-inspections) and manager daily lot reports (/manager/lot-reports) have been discontinued in accordance with BR-82.",
        "2. Fleet condition is maintained through streamlined event-driven touchpoints:",
        "(a) Pre-Handover Inspection (UC28): Staff verifies vehicle physical integrity, battery/fuel level, and clean condition before customer departure.",
        "(b) Return Inspection (UC35): Staff assesses post-trip odometer, fuel difference, and detects new damage or customer-reported incidents. Damaged vehicles automatically transition to 'Maintenance' with detailed reasons logged (BR-84). Clean vehicles return directly to 'Available'.",
        "(c) Statutory Inspection Expiration Guard (UC72): Automated continuous monitoring of InspectionDate, blocking bookings and extensions conflicting with inspection limits (BR-77, BR-88).",
        "(d) Periodic 10,000 km Maintenance Cycle (UC73): Automated monitoring of vehicle odometer, triggering automated rental booking lock and maintenance status transition upon reaching threshold (BR-89).",
        "3. This operational architecture eliminates redundant manual forms while preserving 100% technical safety and audit compliance."
    ],
    9: [
        "None"
    ],
    10: [
        "None"
    ],
    13: [
        "BR-82, BR-84, BR-88, BR-89"
    ]
});

// ----------------------------------------------------------------------
// 13. UC66: View Vehicle Rental History & Lifecycle
// ----------------------------------------------------------------------
updateUC(66, {
    3: ["Admin, Manager", "None"],
    5: [
        "Allows Admin and Manager to view the comprehensive operational lifecycle of an individual vehicle at /admin/vehicles/detail?id={id}, initialized with 4 top KPI metric cards and 3 consolidated operational tabs, with end-of-day lot inventory checklist removed in accordance with BR-82."
    ],
    6: [
        "Admin or Manager is authenticated with valid portal permissions. Target vehicle exists in the database. The vehicle lifecycle view (/admin/vehicles/detail?id={id}) is initialized with 4 top KPI metric cards and 3 consolidated operational tabs."
    ],
    8: [
        "1. User navigates to /admin/vehicles/detail?id={id}.",
        "2. The system loads vehicle specifications (model, license plate, chassis, engine number, current ODO, fuel/battery level, statutory inspection expiration date, current status).",
        "3. The system renders 4 top KPI summary metric cards:",
        "- Tổng số lượt thuê (Total rental trips completed).",
        "- Doanh thu mang lại (Cumulative rental revenue generated in VND).",
        "- Sự cố / Hư hại (Total recorded damage/incident cases).",
        "- Chi phí sửa chữa đã duyệt (Total approved repair expenses in VND).",
        "4. The system presents 3 consolidated operational tabs:",
        "- Tab 1: Lịch sử khách thuê (Rental History) — Chronological rental bookings, booking code, customer name & contact, scheduled and actual pickup/return times, service staff, total rental price, and trip status.",
        "- Tab 2: Sự cố & Hư hỏng đã gặp (Incident & Damage History) — Streamlined compact table displaying incident type, booking code, customer name & phone, damage description, estimated cost, approved compensation, and case status, without heavy photo clutter.",
        "- Tab 3: Lịch sử bảo dưỡng & Đăng kiểm (Maintenance & Statutory Inspection History) — Consolidated technical records of 10,000 km periodic maintenance (servicing ODO, next due ODO, invoice amount, garage bill) and statutory registration inspections. (End-of-day lot inventory checklist is completely removed per BR-82)."
    ],
    13: [
        "BR-50, BR-82, BR-84, BR-88, BR-89"
    ]
});

// ----------------------------------------------------------------------
// 14. UC70: Visual Vehicle Fleet Schedule & Timeline Management
// ----------------------------------------------------------------------
updateUC(70, {
    13: [
        "BR-01, BR-18, BR-54"
    ]
});

// ----------------------------------------------------------------------
// 15. UC71: Staff Shift Reporting & Shift Handover Management
// ----------------------------------------------------------------------
updateUC(71, {
    5: [
        "Enables structured daily operational shift management across 3 daily station shifts (Shift 1: 06:00–14:00, Shift 2: 14:00–22:00, Shift 3: 22:00–06:00). The system automatically aggregates operational metrics executed during the shift window: number of vehicle handovers completed, vehicle returns inspected, total cashless funds collected via dynamic VietQR MBBank (BR-80), and total fintech payout refunds processed via Napas 24/7 (BR-86). Staff inputs physical station handover notes (pending vehicles, key status, lot checks) and officially submits the report. The Operation Manager audits shift activity logs, verifies cashless reconciliations, and officially approves or returns the report for revision."
    ],
    13: [
        "BR-34, BR-57, BR-80, BR-86, BR-87"
    ]
});

// ----------------------------------------------------------------------
// 16. UC72: Vehicle Registration Inspection Expiration Monitoring
// ----------------------------------------------------------------------
updateUC(72, {
    13: [
        "BR-18, BR-77, BR-88"
    ]
});

// ----------------------------------------------------------------------
// 17. UC73: Manage Fleet Periodic 10,000 km Maintenance
// ----------------------------------------------------------------------
updateUC(73, {
    13: [
        "BR-50, BR-58, BR-64, BR-89"
    ]
});

// ----------------------------------------------------------------------
// 18. Add BR-89 row into Business Rules Table in Section 3.2
// ----------------------------------------------------------------------
const br88Idx = xml.indexOf('BR-88');
if (br88Idx !== -1) {
    const br88RowStart = xml.lastIndexOf('<w:tr', br88Idx);
    const br88RowEnd = xml.indexOf('</w:tr>', br88Idx) + 7;
    const br88Row = xml.substring(br88RowStart, br88RowEnd);

    // Check if BR-89 is already in the BR table (around br88RowEnd)
    if (!xml.substring(br88RowEnd, br88RowEnd + 3000).includes('BR-89')) {
        const br89Text = "Automated Fleet Periodic 10,000 km Maintenance Threshold, Rental Booking Lock, and Technical Acceptance Sign-Off: Fleet periodic maintenance is strictly enforced on a fixed 10,000 km ODO cycle (without a 6-month time delay rule). When an Available vehicle's current odometer reaches or exceeds its next maintenance milestone (CurrentOdo >= NextMaintenanceOdo or remaining km <= 0), the system automatically blocks customer rental bookings, search availability, and rental extensions, transitioning the vehicle status to 'Maintenance' (Bảo dưỡng (Đã khóa thuê)). Staff dispatches the vehicle to authorized partner garages for technical servicing. Upon completion, Staff conducts physical inspection, records verified ODO and garage invoice amounts, uploads photographic proof of the invoice, and executes technical sign-off to restore vehicle status to 'Available'.";
        
        // Clone br88Row structure
        let br89Row = br88Row;
        br89Row = br89Row.replace(/BR-88/g, 'BR-89');
        // Replace cell 2 text
        const tcMatches = [...br89Row.matchAll(/<w:tc\b[^>]*>[\s\S]*?<\/w:tc>/g)];
        if (tcMatches.length >= 2) {
            const oldValTc = tcMatches[1][0];
            const prEnd = oldValTc.indexOf('</w:tcPr>');
            const tcPr = prEnd !== -1 ? oldValTc.substring(0, prEnd + 9) : '<w:tc><w:tcPr><w:shd w:fill="ffffff" w:val="clear"/></w:tcPr>';
            const newValTc = tcPr + makePara(br89Text) + '</w:tc>';
            br89Row = br89Row.replace(oldValTc, newValTc);
            
            xml = xml.substring(0, br88RowEnd) + br89Row + xml.substring(br88RowEnd);
            console.log('[ADDED] BR-89 row into Business Rules table in Section 3.2!');
        }
    } else {
        console.log('[INFO] BR-89 already present in BR table.');
    }
}

// ----------------------------------------------------------------------
// 19. Update UC65 Heading in Section 4 and Section 3.2 List
// ----------------------------------------------------------------------
xml = xml.replace(
    '4.1.65 Inspect Idle Station Vehicles &amp; Report Maintenance',
    '4.1.65 Discontinued Daily Lot Inventory (Replaced by Event-Driven Fleet Maintenance)'
);

fs.writeFileSync(xmlPath, xml, 'utf8');
console.log('=== SECTION 4 DEEP ALIGNMENT COMPLETED AND SAVED! ===');
