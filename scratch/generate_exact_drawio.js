const fs = require('fs');
const path = require('path');

console.log('Generating Draw.io screen flow diagram matching user exact image layout...');

function xmlEscape(str) {
    return str
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

// Nodes definition with exact coordinates matching user's image
const nodes = [
    // --- AUTH (Top-Left & Top-Center) ---
    { id: 'Login', label: 'Login Page', x: 620, y: 40, w: 120, h: 45, isHub: true },
    { id: 'Register', label: 'Register\nPage', x: 420, y: 15, w: 110, h: 40 },
    { id: 'ForgotPass', label: 'Forgot Password\nPage', x: 420, y: 75, w: 120, h: 40 },
    { id: 'ResetPass', label: 'Reset Password\nPage', x: 260, y: 75, w: 120, h: 40 },

    // --- CUSTOMER (Left Column) ---
    { id: 'Home', label: 'Home\nPage', x: 620, y: 135, w: 120, h: 45 },
    { id: 'VehicleList', label: 'Vehicle List &\nSearch Page', x: 410, y: 150, w: 130, h: 45 },
    { id: 'VehicleDetail', label: 'Vehicle\nDetail Page', x: 410, y: 230, w: 130, h: 45 },
    { id: 'BookingConfirm', label: 'Booking Confirmation\nPage', x: 400, y: 310, w: 150, h: 45 },
    { id: 'PaymentGateway', label: 'Payment Gateway\nPage', x: 400, y: 390, w: 150, h: 45 },
    { id: 'PaymentSuccess', label: 'Payment Success\nPage', x: 400, y: 470, w: 150, h: 45 },
    { id: 'BookingHistory', label: 'Booking History\nPage', x: 400, y: 550, w: 150, h: 45 },
    { id: 'BookingDetail', label: 'Booking Detail\nPage', x: 400, y: 630, w: 150, h: 45 },

    // Sub-customer pages
    { id: 'UserProfile', label: 'User Profile\nPage', x: 570, y: 230, w: 120, h: 45 },
    { id: 'PaymentHistory', label: 'Payment\nHistory Page', x: 570, y: 310, w: 120, h: 45 },
    { id: 'Invoice', label: 'Invoice Page', x: 310, y: 700, w: 110, h: 40 },
    { id: 'RentalExtensionReq', label: 'Rental Extension\nRequest Page', x: 460, y: 700, w: 130, h: 45 },
    { id: 'ReportIncident', label: 'Report\nIncident Page', x: 160, y: 630, w: 130, h: 45 },
    { id: 'SelfResolve', label: 'Self-Resolve &\nInvoice Upload Page', x: 160, y: 530, w: 140, h: 45 },
    { id: 'CustIncidentHistory', label: 'Customer Incident\nHistory Page', x: 160, y: 710, w: 140, h: 45 },

    // --- STAFF (Center Column) ---
    { id: 'StaffDashboard', label: 'Staff Dashboard', x: 810, y: 75, w: 130, h: 45, isHub: true },
    { id: 'StaffShiftReport', label: 'Staff Shift\nReport Page', x: 740, y: 150, w: 120, h: 45 },
    { id: 'StaffMaintenance', label: 'Staff 10k km\nMaintenance Page', x: 880, y: 150, w: 130, h: 45 },
    { id: 'BookingSearch', label: 'Booking\nSearch Page', x: 890, y: 220, w: 120, h: 45 },
    { id: 'CustomerVerify', label: 'Customer\nVerification Page', x: 890, y: 290, w: 130, h: 45 },
    { id: 'PreHandover', label: 'Pre-Handover\nInspection Page', x: 890, y: 360, w: 130, h: 45 },
    { id: 'VehicleHandover', label: 'Vehicle Handover &\nSwap Page', x: 890, y: 430, w: 140, h: 45 },
    { id: 'HandoverEvidence', label: 'Handover Evidence\nUpload Page', x: 890, y: 505, w: 140, h: 45 },
    { id: 'ReturnInspection', label: 'Return\nInspection Page', x: 1090, y: 220, w: 130, h: 45 },
    { id: 'ContractSettlement', label: 'Contract\nSettlement Page', x: 1090, y: 305, w: 130, h: 45 },
    { id: 'ArchivedContracts', label: 'Archived\nContracts Page', x: 1090, y: 395, w: 130, h: 45 },
    { id: 'ContractDetailSnapshot', label: 'Contract Detail\nSnapshot Page', x: 1090, y: 485, w: 140, h: 45 },

    // --- MANAGER (Bottom & Right) ---
    { id: 'ManagerDashboard', label: 'Manager\nDashboard', x: 1050, y: 650, w: 130, h: 45, isHub: true },
    { id: 'RentalExtensionApproval', label: 'Rental Extension\nApproval Page', x: 370, y: 780, w: 140, h: 45 },
    { id: 'IncidentSettlementApproval', label: 'Incident Settlement\nApproval Page', x: 570, y: 880, w: 150, h: 45 },
    { id: 'FleetManagement', label: 'Fleet Management\nPage', x: 740, y: 740, w: 130, h: 45 },
    { id: 'AddEditVehicle', label: 'Add / Edit\nVehicle Page', x: 580, y: 800, w: 120, h: 45 },
    { id: 'VehicleMaintenanceSupervisor', label: 'Vehicle Maintenance\nSupervisor Page', x: 730, y: 830, w: 150, h: 45 },
    { id: 'VehicleTimeline', label: 'Vehicle Timeline\n(Gantt) Page', x: 910, y: 770, w: 130, h: 45 },
    { id: 'VehicleRegistration', label: 'Vehicle Registration\nInspection Page', x: 910, y: 850, w: 140, h: 45 },
    { id: 'PricingPolicy', label: 'Pricing & Policy\nSettings Page', x: 1080, y: 780, w: 140, h: 45 },
    { id: 'StaffShiftManagement', label: 'Staff & Shift\nManagement Page', x: 1250, y: 780, w: 140, h: 45 },
    { id: 'RevenueFinancialReport', label: 'Revenue & Financial\nReport Page', x: 1410, y: 780, w: 140, h: 45 },

    // --- ADMIN (Top-Right) ---
    { id: 'AdminDashboard', label: 'Admin\nDashboard', x: 1350, y: 65, w: 120, h: 45, isHub: true },
    { id: 'AdminUsers', label: 'Internal Staff/Manager\nUsers Page', x: 1210, y: 150, w: 140, h: 45 },
    { id: 'AdminCustomers', label: 'Customer Management\nPage (Inline Lock)', x: 1370, y: 150, w: 140, h: 45 },
    { id: 'AdminLifecycle', label: 'Vehicle Lifecycle\nHistory Page (3 Tabs)', x: 1530, y: 150, w: 140, h: 45 },
    { id: 'AdminRevenueReport', label: 'Admin Revenue\nReport Page', x: 1690, y: 150, w: 130, h: 45 },
    { id: 'VehicleMasterData', label: 'Vehicle\nMaster Data Page', x: 1690, y: 230, w: 130, h: 45 }
];

// Edges definition (matching user layout)
const edges = [
    // Auth
    { from: 'Register', to: 'Login' },
    { from: 'ForgotPass', to: 'Login' },
    { from: 'ForgotPass', to: 'ResetPass' },
    { from: 'ResetPass', to: 'VehicleList' },

    // Login hubs
    { from: 'Login', to: 'Home' },
    { from: 'Login', to: 'StaffDashboard' },
    { from: 'Login', to: 'ManagerDashboard' },
    { from: 'Login', to: 'AdminDashboard' },

    // Customer
    { from: 'Home', to: 'VehicleList' },
    { from: 'VehicleList', to: 'VehicleDetail' },
    { from: 'VehicleDetail', to: 'BookingConfirm' },
    { from: 'BookingConfirm', to: 'PaymentGateway' },
    { from: 'PaymentGateway', to: 'PaymentSuccess' },
    { from: 'PaymentSuccess', to: 'BookingHistory' },
    { from: 'BookingHistory', to: 'BookingDetail' },

    // Customer details
    { from: 'Home', to: 'UserProfile' },
    { from: 'UserProfile', to: 'PaymentHistory' },
    { from: 'BookingDetail', to: 'Invoice' },
    { from: 'BookingDetail', to: 'RentalExtensionReq' },
    { from: 'BookingDetail', to: 'ReportIncident' },
    { from: 'ReportIncident', to: 'SelfResolve' },
    { from: 'ReportIncident', to: 'CustIncidentHistory' },
    { from: 'ReportIncident', to: 'IncidentSettlementApproval' },
    { from: 'RentalExtensionReq', to: 'RentalExtensionApproval' },

    // Staff
    { from: 'StaffDashboard', to: 'StaffShiftReport' },
    { from: 'StaffDashboard', to: 'StaffMaintenance' },
    { from: 'StaffDashboard', to: 'BookingSearch' },
    { from: 'BookingSearch', to: 'CustomerVerify' },
    { from: 'CustomerVerify', to: 'PreHandover' },
    { from: 'PreHandover', to: 'VehicleHandover' },
    { from: 'VehicleHandover', to: 'HandoverEvidence' },
    { from: 'StaffDashboard', to: 'ReturnInspection' },
    { from: 'ReturnInspection', to: 'ContractSettlement' },
    { from: 'ReturnInspection', to: 'IncidentSettlementApproval' },
    { from: 'ContractSettlement', to: 'ArchivedContracts' },
    { from: 'ArchivedContracts', to: 'ContractDetailSnapshot' },

    // Manager
    { from: 'ManagerDashboard', to: 'RentalExtensionApproval' },
    { from: 'ManagerDashboard', to: 'FleetManagement' },
    { from: 'FleetManagement', to: 'AddEditVehicle' },
    { from: 'FleetManagement', to: 'VehicleMaintenanceSupervisor' },
    { from: 'VehicleMaintenanceSupervisor', to: 'IncidentSettlementApproval' },
    { from: 'ManagerDashboard', to: 'IncidentSettlementApproval' },
    { from: 'ManagerDashboard', to: 'VehicleTimeline' },
    { from: 'ManagerDashboard', to: 'VehicleRegistration' },
    { from: 'ManagerDashboard', to: 'PricingPolicy' },
    { from: 'ManagerDashboard', to: 'StaffShiftManagement' },
    { from: 'ManagerDashboard', to: 'RevenueFinancialReport' },
    { from: 'ReturnInspection', to: 'ManagerDashboard' },

    // Admin
    { from: 'AdminDashboard', to: 'AdminUsers' },
    { from: 'AdminDashboard', to: 'AdminCustomers' },
    { from: 'AdminDashboard', to: 'AdminLifecycle' },
    { from: 'AdminDashboard', to: 'AdminRevenueReport' },
    { from: 'AdminDashboard', to: 'VehicleMasterData' }
];

let xml = `<?xml version="1.0" encoding="UTF-8"?>
<mxfile host="app.diagrams.net" modified="${new Date().toISOString()}" agent="aCRS Screen Flow" version="21.0.0" type="device">
  <diagram id="acrs-screen-flow-user-style" name="aCRS Screen Flow">
    <mxGraphModel dx="1600" dy="1200" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="2000" pageHeight="1400" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
`;

// Render nodes
nodes.forEach(node => {
    // Style matching user's image exactly: light blue fill #dae8fc, blue stroke #6c8ebf, rounded corners
    const fillColor = node.isHub ? '#d5e8d4' : '#dae8fc';
    const strokeColor = node.isHub ? '#82b366' : '#6c8ebf';
    const style = `rounded=1;whiteSpace=wrap;html=1;arcSize=10;fillColor=${fillColor};strokeColor=${strokeColor};strokeWidth=1.5;fontFamily=Helvetica;fontSize=11;fontColor=#000000;fontStyle=1;align=center;verticalAlign=middle;shadow=0;`;
    const label = xmlEscape(node.label).replace(/\n/g, '&lt;br/&gt;');

    xml += `        <mxCell id="${node.id}" value="${label}" style="${style}" vertex="1" parent="1">
          <mxGeometry x="${node.x}" y="${node.y}" width="${node.w}" height="${node.h}" as="geometry" />
        </mxCell>\n`;
});

// Render edges
let edgeIdCounter = 100;
edges.forEach(edge => {
    const edgeId = `e_${edgeIdCounter++}`;
    const edgeStyle = `edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeColor=#000000;strokeWidth=1.2;endArrow=classic;endFill=1;`;
    xml += `        <mxCell id="${edgeId}" style="${edgeStyle}" edge="1" parent="1" source="${edge.from}" target="${edge.to}">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>\n`;
});

xml += `      </root>
    </mxGraphModel>
  </diagram>
</mxfile>`;

// Write to Downloads and scratch
const dest = 'C:\\Users\\ledai\\Downloads\\aCRS_Screen_Flow_Exact.drawio';
fs.writeFileSync(dest, xml, 'utf8');
fs.writeFileSync(path.join(__dirname, 'aCRS_Screen_Flow_Exact.drawio'), xml, 'utf8');

console.log(`[SUCCESS] Generated exact draw.io diagram file at: ${dest}`);
