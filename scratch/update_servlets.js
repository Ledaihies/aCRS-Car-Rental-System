const fs = require('fs');

// 1. StaffMaintenanceServlet.java
{
    const file = 'src/main/java/com/swp391/acrs/controller/StaffMaintenanceServlet.java';
    let content = fs.readFileSync(file, 'utf8');
    const isCRLF = content.includes('\r\n');
    content = content.replace(/\r\n/g, '\n');

    // Add inspectionDue in doGet
    const oldDoGet = `        try {
            List<Map<String, Object>> dueSoon = dao.dueSoon(MaintenanceRules.DUE_SOON_KM);
            Map<String, Number> summary = dao.summary();
            int odoOverdue = (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() <= 0;
            }).count();
            int scheduledTotal = summary.get("Scheduled").intValue() + (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() > 0;
            }).count();
            summary.put("Scheduled", scheduledTotal);
            int overdueTotal = summary.get("Overdue").intValue() + odoOverdue;
            summary.put("Overdue", overdueTotal);

            req.setAttribute("records", dao.list(status.isEmpty() ? null : status, q));
            req.setAttribute("vehicles", dao.listVehicles());
            req.setAttribute("dueSoon", dueSoon);
            req.setAttribute("summary", summary);
        } catch (Exception e) {`;

    const newDoGet = `        try {
            List<Map<String, Object>> dueSoon = dao.dueSoon(MaintenanceRules.DUE_SOON_KM);
            List<Map<String, Object>> inspectionDue = dao.inspectionDueSoon(MaintenanceRules.DUE_SOON_DAYS);
            Map<String, Number> summary = dao.summary();
            int odoOverdue = (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() <= 0;
            }).count();
            int scheduledTotal = summary.get("Scheduled").intValue() + (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() > 0;
            }).count();
            summary.put("Scheduled", scheduledTotal);
            int overdueTotal = summary.get("Overdue").intValue() + odoOverdue;
            summary.put("Overdue", overdueTotal);

            req.setAttribute("records", dao.list(status.isEmpty() ? null : status, q));
            req.setAttribute("vehicles", dao.listVehicles());
            req.setAttribute("dueSoon", dueSoon);
            req.setAttribute("inspectionDue", inspectionDue);
            req.setAttribute("summary", summary);
        } catch (Exception e) {`;

    if (content.includes(oldDoGet)) {
        content = content.replace(oldDoGet, newDoGet);
        console.log('StaffMaintenanceServlet: updated doGet');
    } else {
        console.error('StaffMaintenanceServlet: failed to match oldDoGet');
    }

    // Add case in switch
    const oldSwitch = `                case "complete" -> complete(req, session);
                case "delete" -> {`;

    const newSwitch = `                case "complete" -> complete(req, session);
                case "updateInspection" -> updateInspection(req, session);
                case "delete" -> {`;

    if (content.includes(oldSwitch)) {
        content = content.replace(oldSwitch, newSwitch);
        console.log('StaffMaintenanceServlet: updated switch');
    } else {
        console.error('StaffMaintenanceServlet: failed to match oldSwitch');
    }

    // Add updateInspection method before upcomingWarning
    const oldMethod = `    private static String upcomingWarning(int upcoming) {`;

    const newMethod = `    private void updateInspection(HttpServletRequest req, HttpSession session) throws Exception {
        int vehicleId = requireId(req, "vehicleId");
        LocalDate newInspectionDate = MaintenanceRules.parseDate(req.getParameter("newInspectionDate"), "Hạn đăng kiểm mới");
        if (newInspectionDate.isBefore(LocalDate.now())) {
            throw new IllegalArgumentException("Hạn đăng kiểm mới phải từ ngày hôm nay trở đi.");
        }
        BigDecimal cost = MaintenanceRules.parseCost(req.getParameter("cost"));
        String note = trim(req.getParameter("note"));
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        Integer staffId = (user != null) ? user.getUserId() : null;
        dao.updateInspectionDate(vehicleId, newInspectionDate, cost, note, staffId);
        flash(session, "notice", "✓ Đã cập nhật hạn đăng kiểm mới đến ngày " 
                + newInspectionDate.getDayOfMonth() + "/" + newInspectionDate.getMonthValue() + "/" + newInspectionDate.getYear() 
                + " và tự động ghi nhận chi phí vào báo cáo bảo dưỡng kỹ thuật.");
    }

    private static String upcomingWarning(int upcoming) {`;

    if (content.includes(oldMethod)) {
        content = content.replace(oldMethod, newMethod);
        console.log('StaffMaintenanceServlet: added updateInspection method');
    } else {
        console.error('StaffMaintenanceServlet: failed to match oldMethod');
    }

    if (isCRLF) content = content.replace(/\n/g, '\r\n');
    fs.writeFileSync(file, content, 'utf8');
}

// 2. VehicleMaintenanceServlet.java
{
    const file = 'src/main/java/com/swp391/acrs/controller/VehicleMaintenanceServlet.java';
    let content = fs.readFileSync(file, 'utf8');
    const isCRLF = content.includes('\r\n');
    content = content.replace(/\r\n/g, '\n');

    const oldDoGet = `        try {
            List<Map<String, Object>> dueSoon = dao.dueSoon(MaintenanceRules.DUE_SOON_KM, MaintenanceRules.DUE_SOON_DAYS);
            Map<String, Number> summary = dao.summary();
            int odoOverdue = (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() <= 0;
            }).count();
            int scheduledTotal = summary.get("Scheduled").intValue() + (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() > 0;
            }).count();
            summary.put("Scheduled", scheduledTotal);
            int overdueTotal = summary.get("Overdue").intValue() + odoOverdue;
            summary.put("Overdue", overdueTotal);

            req.setAttribute("records", dao.list(status.isEmpty() ? null : status, q, selectedVehicleId));
            req.setAttribute("vehicles", dao.listVehicles());
            req.setAttribute("dueSoon", dueSoon);
            req.setAttribute("summary", summary);
        } catch (Exception e) {`;

    const newDoGet = `        try {
            List<Map<String, Object>> dueSoon = dao.dueSoon(MaintenanceRules.DUE_SOON_KM);
            List<Map<String, Object>> inspectionDue = dao.inspectionDueSoon(MaintenanceRules.DUE_SOON_DAYS);
            Map<String, Number> summary = dao.summary();
            int odoOverdue = (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() <= 0;
            }).count();
            int scheduledTotal = summary.get("Scheduled").intValue() + (int) dueSoon.stream().filter(d -> {
                Object rem = d.get("RemainingKm");
                return rem instanceof Number && ((Number) rem).intValue() > 0;
            }).count();
            summary.put("Scheduled", scheduledTotal);
            int overdueTotal = summary.get("Overdue").intValue() + odoOverdue;
            summary.put("Overdue", overdueTotal);

            req.setAttribute("records", dao.list(status.isEmpty() ? null : status, q, selectedVehicleId));
            req.setAttribute("vehicles", dao.listVehicles());
            req.setAttribute("dueSoon", dueSoon);
            req.setAttribute("inspectionDue", inspectionDue);
            req.setAttribute("summary", summary);
        } catch (Exception e) {`;

    if (content.includes(oldDoGet)) {
        content = content.replace(oldDoGet, newDoGet);
        console.log('VehicleMaintenanceServlet: updated doGet');
    } else {
        console.error('VehicleMaintenanceServlet: failed to match oldDoGet');
    }

    const oldSwitch = `                case "complete" -> complete(req, session);
                case "delete" -> {`;

    const newSwitch = `                case "complete" -> complete(req, session);
                case "updateInspection" -> updateInspection(req, session);
                case "delete" -> {`;

    if (content.includes(oldSwitch)) {
        content = content.replace(oldSwitch, newSwitch);
        console.log('VehicleMaintenanceServlet: updated switch');
    } else {
        console.error('VehicleMaintenanceServlet: failed to match oldSwitch');
    }

    const oldMethod = `    private static String upcomingWarning(int upcoming) {`;

    const newMethod = `    private void updateInspection(HttpServletRequest req, HttpSession session) throws Exception {
        int vehicleId = requireId(req, "vehicleId");
        LocalDate newInspectionDate = MaintenanceRules.parseDate(req.getParameter("newInspectionDate"), "Hạn đăng kiểm mới");
        if (newInspectionDate.isBefore(LocalDate.now())) {
            throw new IllegalArgumentException("Hạn đăng kiểm mới phải từ ngày hôm nay trở đi.");
        }
        BigDecimal cost = MaintenanceRules.parseCost(req.getParameter("cost"));
        String note = trim(req.getParameter("note"));
        com.swp391.acrs.model.User user = (session != null) ? (com.swp391.acrs.model.User) session.getAttribute("user") : null;
        Integer staffId = (user != null) ? user.getUserId() : null;
        dao.updateInspectionDate(vehicleId, newInspectionDate, cost, note, staffId);
        flash(session, "notice", "✓ Đã cập nhật hạn đăng kiểm mới đến ngày " 
                + newInspectionDate.getDayOfMonth() + "/" + newInspectionDate.getMonthValue() + "/" + newInspectionDate.getYear() 
                + " và tự động ghi nhận chi phí vào báo cáo bảo dưỡng kỹ thuật.");
    }

    private static String upcomingWarning(int upcoming) {`;

    if (content.includes(oldMethod)) {
        content = content.replace(oldMethod, newMethod);
        console.log('VehicleMaintenanceServlet: added updateInspection method');
    } else {
        console.error('VehicleMaintenanceServlet: failed to match oldMethod');
    }

    if (isCRLF) content = content.replace(/\n/g, '\r\n');
    fs.writeFileSync(file, content, 'utf8');
}
