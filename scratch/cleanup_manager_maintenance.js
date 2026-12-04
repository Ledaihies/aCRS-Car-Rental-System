const fs = require('fs');

const jspPath = 'src/main/webapp/views/manager/manager-maintenance.jsp';
let content = fs.readFileSync(jspPath, 'utf8');

// Normalize CRLF to LF
let norm = content.replace(/\r\n/g, '\n');

// 1. Meta & title
norm = norm.replace(
    '<title>Báo cáo &amp; Giám sát Bảo dưỡng &amp; Đăng kiểm đội xe - Antigravity</title>',
    '<title>Báo cáo &amp; Giám sát Bảo dưỡng đội xe - Antigravity</title>'
);
norm = norm.replace(
    '<meta name="description" content="Quản lý giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km, theo dõi hạn đăng kiểm xe và báo cáo chi phí kỹ thuật do Staff thực hiện & nghiệm thu.">',
    '<meta name="description" content="Quản lý giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km và theo dõi báo cáo chi phí kỹ thuật do Staff thực hiện & nghiệm thu.">'
);

// 2. Top header & page head
norm = norm.replace(
    '<i class="fa-solid fa-file-invoice-dollar text-blue-600"></i> Báo cáo Bảo dưỡng & Đăng kiểm xe',
    '<i class="fa-solid fa-screwdriver-wrench text-blue-600"></i> Báo cáo Bảo dưỡng đội xe'
);

norm = norm.replace(
    `                <div>
                    <h1>Báo cáo &amp; Giám sát bảo dưỡng và đăng kiểm đội xe</h1>
                    <p>Giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km, theo dõi thời hạn đăng kiểm xe và kiểm soát báo cáo chi phí kỹ thuật do Staff nghiệm thu.</p>
                </div>
                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                    <button type="button" class="btn btn-outline" onclick="openInspectionModal('', '', '', '')" style="background:#fff; border-color:#2563eb; color:#2563eb; font-weight:600;">
                        <i class="fa-solid fa-id-card"></i> Cập nhật đăng kiểm
                    </button>
                    <button id="open-create-maintenance" type="button" class="btn btn-primary" onclick="openCreate('')">
                        <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                    </button>
                </div>`,
    `                <div>
                    <h1>Báo cáo &amp; Giám sát bảo dưỡng đội xe</h1>
                    <p>Giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km và theo dõi báo cáo chi phí kỹ thuật do Staff thực hiện &amp; nghiệm thu.</p>
                </div>
                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                    <button id="open-create-maintenance" type="button" class="btn btn-primary" onclick="openCreate('')">
                        <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                    </button>
                </div>`
);

// 3. Remove inspection alert block
const inspAlertRegex = /<!-- KHỐI THÔNG BÁO ĐĂNG KIỂM XE[\s\S]*?<\/c:if>\n\n/g;
if (inspAlertRegex.test(norm)) {
    norm = norm.replace(inspAlertRegex, '');
    console.log('Removed inspection alert box');
} else {
    console.log('Could not match inspection alert regex');
}

// 4. Remove Modal Cập nhật hạn đăng kiểm xe
const inspModalRegex = /<!-- Modal Cập nhật hạn đăng kiểm xe -->[\s\S]*?<\/div>\s*<\/div>\n\n/g;
if (inspModalRegex.test(norm)) {
    norm = norm.replace(inspModalRegex, '');
    console.log('Removed inspection modal');
} else {
    console.log('Could not match inspection modal regex');
}

// 5. Remove inspection JS functions
const inspJsRegex = /\s*function previewManagerInspInvoice[\s\S]*?if \(totalMgrInspItems > 0\) renderMgrInspPage\(1\);/g;
if (inspJsRegex.test(norm)) {
    norm = norm.replace(inspJsRegex, '');
    console.log('Removed inspection JS');
} else {
    console.log('Could not match inspection JS regex');
}

// Convert back to CRLF
const updated = norm.replace(/\r?\n/g, '\r\n');
fs.writeFileSync(jspPath, updated, 'utf8');
console.log('manager-maintenance.jsp updated successfully!');
