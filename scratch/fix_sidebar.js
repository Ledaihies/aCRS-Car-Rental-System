const fs = require('fs');

function replaceSidebar(filePath) {
    let content = fs.readFileSync(filePath, 'utf8');
    const isCRLF = content.includes('\r\n');
    let normalized = content.replace(/\r\n/g, '\n');
    
    // Find <aside ... </aside>
    const asideRegex = /<!-- Sidebar -->\s*<aside[\s\S]*?<\/aside>/;
    if (asideRegex.test(normalized)) {
        normalized = normalized.replace(asideRegex, '<c:set var="staffPage" value="lot-inspections"/><%@ include file="staff-sidebar.jspf" %>');
        if (isCRLF) {
            normalized = normalized.replace(/\n/g, '\r\n');
        }
        fs.writeFileSync(filePath, normalized, 'utf8');
        console.log('Successfully replaced sidebar in: ' + filePath);
    } else {
        console.log('Regex did not match for: ' + filePath);
    }
}

replaceSidebar('src/main/webapp/WEB-INF/views/staff/lot-inspections.jsp');
replaceSidebar('src/main/webapp/WEB-INF/views/staff/lot-inspection-form.jsp');
