const fs = require('fs');

// 1. Update StaffLotInspectionServlet.java
let servlet = fs.readFileSync('src/main/java/com/swp391/acrs/controller/StaffLotInspectionServlet.java', 'utf8');
servlet = servlet.replace(
    'filter = (stagnantCount > 0) ? "stagnant" : "all";',
    'filter = "all"; // Mặc định hiển thị toàn bộ xe đang ở trạng thái Sẵn sàng (Available)'
);
fs.writeFileSync('src/main/java/com/swp391/acrs/controller/StaffLotInspectionServlet.java', servlet, 'utf8');
console.log('SERVLET_UPDATED');

// 2. Update staff-sidebar.jspf
let sidebar = fs.readFileSync('src/main/webapp/WEB-INF/views/staff/staff-sidebar.jspf', 'utf8');
sidebar = sidebar.replace('Xe lưu bãi lâu ngày', 'Kiểm tra & Sự cố xe bãi');
fs.writeFileSync('src/main/webapp/WEB-INF/views/staff/staff-sidebar.jspf', sidebar, 'utf8');
console.log('SIDEBAR_UPDATED');

// 3. Update lot-inspections.jsp
let jsp = fs.readFileSync('src/main/webapp/WEB-INF/views/staff/lot-inspections.jsp', 'utf8');

// Title
jsp = jsp.replace(
    '<title>Staff Portal - Chăm sóc xe lưu bãi lâu ngày</title>',
    '<title>Staff Portal - Kiểm tra & Báo cáo sự cố xe tại bãi</title>'
);

// Header
jsp = jsp.replace(
    /<h1 class="text-xl font-bold text-gray-900 leading-tight">[\s\S]*?<\/h1>\s*<p class="text-xs text-gray-500">[\s\S]*?<\/p>/,
    `<h1 class="text-xl font-bold text-gray-900 leading-tight">Kiểm Tra Xe Tại Bãi & Báo Cáo Sự Cố Đột Xuất (Available Fleet Incident Report)</h1>
                    <p class="text-xs text-gray-500">Theo dõi toàn bộ phương tiện đang sẵn sàng tại bãi; khi bất ngờ phát hiện sự cố (ắc quy, lốp, thân vỏ, cơ khí...), nhân viên báo cáo để khóa xe chuyển sang bảo dưỡng</p>`
);

// Explanatory Banner
jsp = jsp.replace(
    /<div class="bg-blue-50 border border-blue-200 rounded-xl p-4 flex items-start gap-3.5 text-xs text-blue-900 leading-relaxed">[\s\S]*?<\/div>\s*<\/div>/,
    `<div class="bg-blue-50 border border-blue-200 rounded-xl p-4 flex items-start gap-3.5 text-xs text-blue-900 leading-relaxed">
                <i class="fa-solid fa-circle-info text-blue-600 text-base mt-0.5 shrink-0"></i>
                <div>
                    <strong class="font-bold">Nghiệp vụ phát hiện sự cố bất ngờ:</strong> 
                    Toàn bộ xe hiển thị dưới đây đều đang ở trạng thái <strong>Sẵn sàng (Available)</strong> tại bãi. 
                    Khi nhân viên đi kiểm tra hoặc chuẩn bị xe mà <strong>bất ngờ phát hiện sự cố hư hỏng</strong> (chết bình 12V, thủng lốp, móp méo va quẹt, chuột cắn...): 
                    Bấm nút <strong class="text-rose-700">"Báo sự cố"</strong> để hệ thống tự động khóa xe, chuyển trạng thái sang <strong>Bảo dưỡng (Maintenance)</strong> và ẩn khỏi danh sách thuê của khách hàng.
                </div>
            </div>`
);

// Form validation
jsp = jsp.replace(
    '<form action="${pageContext.request.contextPath}/staff/lot-inspections" method="POST" enctype="multipart/form-data">',
    '<form action="${pageContext.request.contextPath}/staff/lot-inspections" method="POST" enctype="multipart/form-data" id="incidentReportForm" onsubmit="return validateIncidentForm();">'
);

if (!jsp.includes('validateIncidentForm()')) {
    jsp = jsp.replace(
        'function closeIncidentModal()',
        `function validateIncidentForm() {
            const vId = document.getElementById('incVehicleId').value;
            if (!vId || vId.trim() === '') {
                alert('Vui lòng chọn phương tiện đang sẵn sàng tại bãi phát hiện sự cố!');
                const selectBox = document.getElementById('incVehicleSelect');
                if (selectBox) selectBox.focus();
                return false;
            }
            return true;
        }

        function closeIncidentModal()`
    );
}

fs.writeFileSync('src/main/webapp/WEB-INF/views/staff/lot-inspections.jsp', jsp, 'utf8');
console.log('JSP_UPDATED');
