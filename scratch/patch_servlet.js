const fs = require('fs');

let content = fs.readFileSync('src/main/java/com/swp391/acrs/controller/StaffLotInspectionServlet.java', 'utf8');

const target = `            // Filter parameter: stagnant (>= 7 days, default), urgent (> 14 days), all
            String filter = req.getParameter("filter");
            List<VehicleDTO> displayList = new ArrayList<>();

            if ("urgent".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() > 14) displayList.add(v);
                }
            } else if ("safe".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() < 7) displayList.add(v);
                }
            } else if ("all".equalsIgnoreCase(filter)) {
                displayList.addAll(allVehicles);
            } else {
                // stagnant >= 7 days
                filter = "stagnant";
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() >= 7) displayList.add(v);
                }
            }

            req.setAttribute("vehicles", displayList);
            req.setAttribute("filter", filter);
            req.setAttribute("totalInLot", totalInLot);
            req.setAttribute("stagnantCount", stagnantCount);
            req.setAttribute("urgentCount", urgentCount);
            req.setAttribute("safeCount", safeCount);
            req.setAttribute("staffPage", "lot-inspections");`;

const replacement = `            // Filter parameter: all (default if no stagnant cars), stagnant (>= 7 days), urgent (> 14 days), safe (< 7 days)
            String filter = req.getParameter("filter");
            if (filter == null || filter.trim().isEmpty()) {
                filter = (stagnantCount > 0) ? "stagnant" : "all";
            }

            List<VehicleDTO> displayList = new ArrayList<>();
            if ("urgent".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() > 14) displayList.add(v);
                }
            } else if ("safe".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() < 7) displayList.add(v);
                }
            } else if ("stagnant".equalsIgnoreCase(filter)) {
                for (VehicleDTO v : allVehicles) {
                    if (v.getDaysInLot() >= 7) displayList.add(v);
                }
            } else {
                filter = "all";
                displayList.addAll(allVehicles);
            }

            req.setAttribute("vehicles", displayList);
            req.setAttribute("allAvailableVehicles", allVehicles);
            req.setAttribute("filter", filter);
            req.setAttribute("totalInLot", totalInLot);
            req.setAttribute("stagnantCount", stagnantCount);
            req.setAttribute("urgentCount", urgentCount);
            req.setAttribute("safeCount", safeCount);
            req.setAttribute("staffPage", "lot-inspections");`;

const normContent = content.replace(/\r\n/g, '\n');
const normTarget = target.replace(/\r\n/g, '\n');
const normReplacement = replacement.replace(/\r\n/g, '\n');

if (normContent.includes(normTarget)) {
    const updated = normContent.replace(normTarget, normReplacement);
    fs.writeFileSync('src/main/java/com/swp391/acrs/controller/StaffLotInspectionServlet.java', updated.replace(/\n/g, '\r\n'), 'utf8');
    console.log('SERVLET_UPDATED_SUCCESSFULLY');
} else {
    console.log('TARGET_NOT_FOUND');
}
