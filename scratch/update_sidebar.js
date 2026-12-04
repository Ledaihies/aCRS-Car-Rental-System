const fs = require('fs');

const sidebarPath = 'src/main/webapp/WEB-INF/views/manager/manager-sidebar.jspf';
let content = fs.readFileSync(sidebarPath, 'utf8');

const target = `<li style="margin-bottom: 4px;">
            <a href="\${pageContext.request.contextPath}/manager/maintenance" class="sidebar-link flex items-center px-4 py-2.5 rounded-lg transition \${managerPage == 'maintenance' ? 'font-semibold bg-[#334155] text-white active' : 'font-medium text-gray-400 hover:bg-[#1e293b] hover:text-white'}">
                <i class="fa-solid fa-screwdriver-wrench w-6 mr-2"></i> Bảo dưỡng & Đăng kiểm xe
            </a>
        </li>`;

const replacement = `<li style="margin-bottom: 4px;">
            <a href="\${pageContext.request.contextPath}/manager/maintenance" class="sidebar-link flex items-center px-4 py-2.5 rounded-lg transition \${managerPage == 'maintenance' ? 'font-semibold bg-[#334155] text-white active' : 'font-medium text-gray-400 hover:bg-[#1e293b] hover:text-white'}">
                <i class="fa-solid fa-screwdriver-wrench w-6 mr-2"></i> Bảo dưỡng xe
            </a>
        </li>
        <li style="margin-bottom: 4px;">
            <a href="\${pageContext.request.contextPath}/manager/inspections" class="sidebar-link flex items-center px-4 py-2.5 rounded-lg transition \${managerPage == 'inspections' ? 'font-semibold bg-[#334155] text-white active' : 'font-medium text-gray-400 hover:bg-[#1e293b] hover:text-white'}">
                <i class="fa-solid fa-id-card w-6 mr-2"></i> Đăng kiểm xe
            </a>
        </li>`;

// Normalize CRLF to LF for matching
const normContent = content.replace(/\r\n/g, '\n');
const normTarget = target.replace(/\r\n/g, '\n');
const normReplacement = replacement.replace(/\r\n/g, '\r\n');

if (normContent.includes(normTarget)) {
    const updated = normContent.replace(normTarget, normReplacement).replace(/\r?\n/g, '\r\n');
    fs.writeFileSync(sidebarPath, updated, 'utf8');
    console.log('Sidebar successfully updated!');
} else {
    console.error('Target not found in sidebar!');
}
