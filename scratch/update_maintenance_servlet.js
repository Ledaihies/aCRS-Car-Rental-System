const fs = require('fs');

const servletPath = 'src/main/java/com/swp391/acrs/controller/VehicleMaintenanceServlet.java';
let content = fs.readFileSync(servletPath, 'utf8');

let norm = content.replace(/\r\n/g, '\n');

// 1. Add managerPage in doGet
norm = norm.replace(
    'req.setAttribute("defaultInterval", MaintenanceRules.DEFAULT_INTERVAL_KM);',
    'req.setAttribute("defaultInterval", MaintenanceRules.DEFAULT_INTERVAL_KM);\n        req.setAttribute("managerPage", "maintenance");'
);

// 2. Remove inspectionDue in doGet
norm = norm.replace(
    '            List<Map<String, Object>> inspectionDue = dao.inspectionDueSoon(MaintenanceRules.DUE_SOON_DAYS);\n',
    ''
);
norm = norm.replace(
    '            req.setAttribute("inspectionDue", inspectionDue);\n',
    ''
);

// 3. Remove case "updateInspection"
norm = norm.replace(
    '                case "updateInspection" -> updateInspection(req, session);\n',
    ''
);

// 4. Remove updateInspection method
const updateMethodRegex = /\s*private void updateInspection\(HttpServletRequest req, HttpSession session\) throws Exception {[\s\S]*?\n    }\n/g;
norm = norm.replace(updateMethodRegex, '\n');

const updated = norm.replace(/\r?\n/g, '\r\n');
fs.writeFileSync(servletPath, updated, 'utf8');
console.log('VehicleMaintenanceServlet.java updated successfully!');
