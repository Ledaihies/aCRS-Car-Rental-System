const fs = require('fs');

function updateFile(path, updater) {
    let content = fs.readFileSync(path, 'utf8');
    const isCRLF = content.includes('\r\n');
    content = content.replace(/\r\n/g, '\n');
    content = updater(content);
    if (isCRLF) content = content.replace(/\n/g, '\r\n');
    fs.writeFileSync(path, content, 'utf8');
    console.log('Updated ' + path);
}

// 1. staff-sidebar.jspf
updateFile('src/main/webapp/WEB-INF/views/staff/staff-sidebar.jspf', c => {
    return c.replace(/Bảo dưỡng xe\s*<\/a>/, 'Bảo dưỡng và đăng kiểm xe\n            </a>');
});

// 2. staff-topbar.jspf
updateFile('src/main/webapp/WEB-INF/views/staff/staff-topbar.jspf', c => {
    return c.replace('>Bảo dưỡng xe</a>', '>Bảo dưỡng và đăng kiểm xe</a>');
});

// 3. manager-sidebar.jspf
updateFile('src/main/webapp/WEB-INF/views/manager/manager-sidebar.jspf', c => {
    return c.replace('<i class="fa-solid fa-screwdriver-wrench w-6 mr-2"></i> Báo cáo bảo dưỡng', '<i class="fa-solid fa-screwdriver-wrench w-6 mr-2"></i> Bảo dưỡng & Đăng kiểm xe');
});

// 4. staff-maintenance.jsp
updateFile('src/main/webapp/WEB-INF/views/staff/staff-maintenance.jsp', c => {
    c = c.replace('<title>Bảo dưỡng &amp; Nghiệm thu xe - Staff Portal</title>', '<title>Bảo dưỡng và đăng kiểm xe - Staff Portal</title>');
    c = c.replace(`staffTitle" value="Bảo dưỡng & Nghiệm thu xe"`, `staffTitle" value="Bảo dưỡng và đăng kiểm xe"`);
    c = c.replace('<h1>Bảo dưỡng &amp; Nghiệm thu xe</h1>', '<h1>Bảo dưỡng và đăng kiểm xe</h1>');
    return c;
});

// 5. StaffMaintenanceServlet.java
updateFile('src/main/java/com/swp391/acrs/controller/StaffMaintenanceServlet.java', c => {
    return c.replace('req.setAttribute("staffTitle", "Bảo dưỡng & Nghiệm thu xe");', 'req.setAttribute("staffTitle", "Bảo dưỡng và đăng kiểm xe");');
});

// 6. manager-maintenance.jsp
updateFile('src/main/webapp/views/manager/manager-maintenance.jsp', c => {
    c = c.replace('<i class="fa-solid fa-file-invoice-dollar text-blue-600"></i> Báo cáo Bảo dưỡng đội xe', '<i class="fa-solid fa-file-invoice-dollar text-blue-600"></i> Báo cáo Bảo dưỡng & Đăng kiểm xe');
    c = c.replace('<h1>Báo cáo &amp; Giám sát bảo dưỡng đội xe</h1>', '<h1>Báo cáo &amp; Giám sát bảo dưỡng và đăng kiểm đội xe</h1>');
    return c;
});
