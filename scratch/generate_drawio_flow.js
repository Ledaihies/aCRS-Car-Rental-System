const fs = require('fs');
const path = require('path');

console.log('Generating complete draw.io Screen Flow diagram for aCRS...');

// XML escape helper
function xmlEscape(str) {
    return str
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

const lanes = [
    {
        id: 'LANE_PUBLIC',
        title: '1. CÔNG KHAI & XÁC THỰC',
        sub: 'Public & Authentication',
        x: 40,
        width: 320,
        headerFill: '#F39C12',
        bodyFill: '#FEF9E7',
        border: '#D68910',
        nodes: [
            { id: 'P_Home', title: 'Trang chủ', route: '/home', desc: 'Banner, Giới thiệu & Tìm xe nhanh' },
            { id: 'P_Vehicles', title: 'Danh mục & Lọc xe', route: '/vehicles', desc: 'Lọc hãng, dòng xe, số chỗ, giá' },
            { id: 'P_Detail', title: 'Chi tiết xe', route: '/vehicles/detail?id={id}', desc: 'Thông số, giá thuê, cọc, hạn đăng kiểm' },
            { id: 'P_Policy', title: 'Chính sách thuê & FAQ', route: '/policy-faq', desc: 'Quy định cọc, hoàn hủy, phạt nguội' },
            { id: 'A_Login', title: 'Đăng nhập hệ thống', route: '/login', desc: 'Đăng nhập Form & Google OAuth2' },
            { id: 'A_Register', title: 'Đăng ký tài khoản', route: '/register', desc: 'Tự động kích hoạt tài khoản ngay' },
            { id: 'A_Forgot', title: 'Quên mật khẩu', route: '/forgot-password', desc: 'Gửi mã token OTP qua Email (15p)' },
            { id: 'D_Role', type: 'rhombus', title: 'Phân quyền\nTruy cập Role', desc: 'Customer / Staff / Manager / Admin' }
        ]
    },
    {
        id: 'LANE_CUSTOMER',
        title: '2. PHÂN HỆ KHÁCH HÀNG',
        sub: 'Customer Portal',
        x: 390,
        width: 330,
        headerFill: '#16A085',
        bodyFill: '#E8F8F5',
        border: '#117A65',
        nodes: [
            { id: 'C_BookingConfirm', title: 'Xác nhận Đặt xe', route: '/booking-confirmation', desc: 'Giữ xe 15p, cam kết >=21t & GPLX' },
            { id: 'C_Payment', title: 'Cổng thanh toán Online', route: '/payment', desc: 'VNPay / VietQR (100% tiền thuê)' },
            { id: 'C_Invoice', title: 'Hóa đơn điện tử VAT', route: '/invoice?id={id}', desc: 'Xem/in hóa đơn giá trị gia tăng' },
            { id: 'C_Bookings', title: 'Lịch sử Chuyến thuê', route: '/customer/bookings', desc: 'Quản lý danh sách các chuyến đi' },
            { id: 'C_BookingDetail', title: 'Chi tiết đơn & Hủy xe', route: '/customer/booking-detail', desc: 'Hủy đơn theo chính sách 100%/70%/0%' },
            { id: 'C_ContractDetail', title: 'Hợp đồng đang chạy', route: '/customer/contract-detail', desc: 'Biên bản nhận xe, theo dõi chuyến' },
            { id: 'C_RentalExtension', title: 'Gia hạn Hợp đồng', route: '/customer/rental-extension', desc: 'Gia hạn <=24h tự duyệt, trả online' },
            { id: 'C_IncidentReport', title: 'Báo cáo sự cố xe', route: '/customer/incidents/report', desc: 'Gửi ảnh hiện trường & tọa độ GPS' },
            { id: 'C_IncidentResolve', title: 'Tự khắc phục sự cố', route: '/customer/incidents/resolve', desc: 'Tải hóa đơn gara để khấu trừ cọc' },
            { id: 'C_PaymentHistory', title: 'Lịch sử Thanh toán', route: '/customer/payment-history', desc: 'Đối soát nộp cọc và hoàn trả' },
            { id: 'C_Profile', title: 'Hồ sơ cá nhân & KYC', route: '/customer/profile', desc: 'Cập nhật CCCD 12 số, bằng lái' }
        ]
    },
    {
        id: 'LANE_STAFF',
        title: '3. PHÂN HỆ NHÂN VIÊN TRẠM',
        sub: 'Station Staff Portal',
        x: 750,
        width: 330,
        headerFill: '#2980B9',
        bodyFill: '#EBF5FB',
        border: '#1F618D',
        nodes: [
            { id: 'S_Dashboard', title: 'Staff Station Dashboard', route: '/staff/station-dashboard', desc: 'Tổng quan xe tại trạm & ca trực' },
            { id: 'S_BookingSearch', title: 'Tra cứu đơn giao xe', route: '/staff/handover/search', desc: 'Tìm theo mã đơn hoặc SĐT khách' },
            { id: 'S_CustomerVerify', title: 'Đối chiếu Giấy tờ gốc', route: '/staff/customer-verification', desc: 'Xác thực CCCD & GPLX gốc đối chiếu' },
            { id: 'S_PreHandover', title: 'Nghiệm thu trước giao', route: '/staff/pre-handover-inspection', desc: 'Đo ODO, xăng/pin >=10%, kiểm tra' },
            { id: 'S_VehicleSwap', title: 'Đổi xe khẩn cấp', route: '/staff/vehicle-swap', desc: 'Đổi xe cùng dòng nếu gặp sự cố' },
            { id: 'S_Evidence', title: 'Chụp 7 ảnh & Thu cọc VietQR', route: '/staff/handover-evidence', desc: 'Quét VietQR MBBank cọc + Ký số' },
            { id: 'S_HandoverPrint', title: 'In biên bản bàn giao', route: '/staff/handover-print', desc: 'Xe chuyển Rented, đơn InProgress' },
            { id: 'S_Return', title: 'Biên bản Thu hồi & Trả xe', route: '/staff/return', desc: 'Ghi ODO, đo xăng, phụ phí & ký số' },
            { id: 'D_DamageCheck', type: 'rhombus', title: 'Kiểm tra hư hỏng\nhoặc sự cố trả xe?', desc: 'Rẽ nhánh bảo dưỡng tự động (BR-84)' },
            { id: 'S_Maintenance', title: 'Bảo dưỡng 10.000 km', route: '/staff/maintenance', desc: 'Nghiệm thu kỹ thuật & tải hóa đơn gara' },
            { id: 'S_ShiftReport', title: 'Báo cáo ca trực 3 Ca', route: '/staff/shift-report', desc: 'Đối soát tiền VietQR & Napas 24/7' }
        ]
    },
    {
        id: 'LANE_MANAGER',
        title: '4. PHÂN HỆ QUẢN LÝ TRẠM',
        sub: 'Station Manager Portal',
        x: 1110,
        width: 330,
        headerFill: '#8E44AD',
        bodyFill: '#F5EEF8',
        border: '#6C3483',
        nodes: [
            { id: 'M_Dashboard', title: 'Manager Dashboard', route: '/manager/dashboard', desc: 'Chỉ số KPI trạm, cảnh báo đội xe' },
            { id: 'M_Vehicles', title: 'Quản lý Đội xe trạm', route: '/manager/vehicles', desc: 'Theo dõi 6 trạng thái vòng đời xe' },
            { id: 'M_Timeline', title: 'Lịch trình xe (Gantt)', route: '/manager/vehicle-timeline', desc: 'Biểu đồ trực quan 7/14/30 ngày' },
            { id: 'M_Incidents', title: 'Danh sách sự cố chờ duyệt', route: '/manager/incidents', desc: 'Hàng đợi các vụ việc từ Staff' },
            { id: 'M_IncidentReview', title: 'Duyệt Sự cố (BR-74)', route: '/manager/incidents/review?id={id}', desc: 'Chỉ xác nhận & duyệt, không sửa phí' },
            { id: 'M_Extensions', title: 'Duyệt gia hạn xe > 24h', route: '/manager/contract-extensions', desc: 'Kiểm tra xung đột lịch xe trạm' },
            { id: 'M_CompleteContract', title: 'Quyết toán & Đóng HĐ (BR-83)', route: '/complete-contract', desc: 'Hoàn cọc Napas 24/7 trong 5p / Thu bù' },
            { id: 'M_Maintenance', title: 'Giám sát Bảo dưỡng Đội xe', route: '/manager/maintenance', desc: 'Biểu đồ chi phí gara & Mốc 10.000 km' },
            { id: 'M_Inspections', title: 'Giám sát & Đăng kiểm', route: '/manager/inspections', desc: 'Cảnh báo 30 ngày, gia hạn +6M/+12M' },
            { id: 'M_ShiftAudit', title: 'Kiểm duyệt Báo cáo ca', route: '/manager/shift-reports', desc: 'Phê duyệt đối soát ca Staff' },
            { id: 'M_Revenue', title: 'Báo cáo Doanh thu trạm', route: '/manager/revenue', desc: 'Đối soát thu nộp & lợi nhuận trạm' },
            { id: 'M_Staff', title: 'Quản lý Phân ca Staff', route: '/manager/staff', desc: 'Phân ca Sáng / Chiều / Đêm' }
        ]
    },
    {
        id: 'LANE_ADMIN',
        title: '5. PHÂN HỆ QUẢN TRỊ VIÊN',
        sub: 'System Admin Portal',
        x: 1470,
        width: 330,
        headerFill: '#C0392B',
        bodyFill: '#FDEDEC',
        border: '#922B21',
        nodes: [
            { id: 'AD_Dashboard', title: 'Admin System Dashboard', route: '/admin/dashboard', desc: 'Tổng quan vận hành toàn hệ thống' },
            { id: 'AD_Vehicles', title: 'Quản lý Đội xe hệ thống', route: '/admin/vehicles', desc: 'Danh sách xe toàn bộ các trạm' },
            { id: 'AD_VehicleDetail', title: 'Hồ sơ & Vòng đời xe', route: '/admin/vehicles/detail?id={id}', desc: '4 KPI, 3 Tab: Khách, Sự cố, Bảo dưỡng' },
            { id: 'AD_Timeline', title: 'Lịch trình xe toàn hệ thống', route: '/admin/vehicle-timeline', desc: 'Gantt điều phối xe đa chi nhánh' },
            { id: 'AD_Contracts', title: 'Quản lý Hợp đồng lưu trữ', route: '/admin/contracts', desc: 'Xem bản chụp pháp lý RentalContractArchive' },
            { id: 'AD_Users', title: 'Tài khoản Nội bộ', route: '/admin/users', desc: 'Quản lý Staff & Manager (CRUD / Khóa)' },
            { id: 'AD_Customers', title: 'Quản lý Khách hàng', route: '/admin/customers', desc: 'Xem CCCD/KYC, Khóa/Mở inline trực tiếp' },
            { id: 'AD_Revenue', title: 'Báo cáo Tài chính toàn công ty', route: '/admin/revenue', desc: 'Doanh thu, chi phí gara, lợi nhuận' },
            { id: 'AD_Pricing', title: 'Cấu hình Giá & Phụ phí', route: '/admin/pricing-policy', desc: 'Bảng giá ngày, cọc, phí trễ, hủy xe' },
            { id: 'AD_MasterData', title: 'Danh mục Hãng & Dòng xe', route: '/admin/master-data', desc: 'Hãng xe, loại xe, số chỗ, thông số' }
        ]
    }
];

// Connections between screens
const connections = [
    // Public to Vehicles
    { from: 'P_Home', to: 'P_Vehicles', label: 'Tìm xe' },
    { from: 'P_Vehicles', to: 'P_Detail', label: 'Xem chi tiết' },
    { from: 'P_Home', to: 'P_Policy', label: 'Chính sách' },
    { from: 'P_Detail', to: 'C_BookingConfirm', label: 'Đặt xe ngay' },

    // Auth
    { from: 'P_Home', to: 'A_Login', label: 'Đăng nhập' },
    { from: 'A_Login', to: 'A_Register', label: 'Đăng ký mới' },
    { from: 'A_Login', to: 'A_Forgot', label: 'Quên MK' },
    { from: 'A_Login', to: 'D_Role', label: 'Thành công' },

    // Role dispatch
    { from: 'D_Role', to: 'C_Bookings', label: 'Customer' },
    { from: 'D_Role', to: 'S_Dashboard', label: 'Staff' },
    { from: 'D_Role', to: 'M_Dashboard', label: 'Manager' },
    { from: 'D_Role', to: 'AD_Dashboard', label: 'Admin' },

    // Customer Flow
    { from: 'C_BookingConfirm', to: 'C_Payment', label: 'Xác nhận (Giữ 15p)' },
    { from: 'C_Payment', to: 'C_Bookings', label: 'Thanh toán OK' },
    { from: 'C_Payment', to: 'C_Invoice', label: 'Xuất hóa đơn' },
    { from: 'C_Bookings', to: 'C_BookingDetail', label: 'Xem đơn / Hủy' },
    { from: 'C_Bookings', to: 'C_ContractDetail', label: 'Đang thuê' },
    { from: 'C_ContractDetail', to: 'C_IncidentReport', label: 'Báo sự cố' },
    { from: 'C_IncidentReport', to: 'C_IncidentResolve', label: 'Tự sửa gara' },
    { from: 'C_ContractDetail', to: 'C_RentalExtension', label: 'Gia hạn' },
    { from: 'C_RentalExtension', to: 'C_Payment', label: 'Trả tiền online' },
    { from: 'C_Bookings', to: 'C_Profile', label: 'Hồ sơ KYC' },
    { from: 'C_Bookings', to: 'C_PaymentHistory', label: 'Ví / Lịch sử' },

    // Staff Flow
    { from: 'S_Dashboard', to: 'S_BookingSearch', label: 'Giao xe' },
    { from: 'S_BookingSearch', to: 'S_CustomerVerify', label: 'Khách đến' },
    { from: 'S_CustomerVerify', to: 'S_PreHandover', label: 'Kiểm tra xe' },
    { from: 'S_PreHandover', to: 'S_VehicleSwap', label: 'Lỗi xe' },
    { from: 'S_VehicleSwap', to: 'S_PreHandover', label: 'Xe đổi' },
    { from: 'S_PreHandover', to: 'S_Evidence', label: 'Thu cọc & Ký' },
    { from: 'S_Evidence', to: 'S_HandoverPrint', label: 'In biên bản' },

    // Staff Return & Branching
    { from: 'S_Dashboard', to: 'S_Return', label: 'Khách trả xe' },
    { from: 'S_Return', to: 'D_DamageCheck', label: 'Lưu biên bản' },
    { from: 'D_DamageCheck', to: 'M_IncidentReview', label: 'Có sự cố -> BẢO DƯỠNG' },
    { from: 'D_DamageCheck', to: 'M_CompleteContract', label: 'Sạch sẽ -> SẴN SÀNG' },

    // Staff Maintenance & Shifts
    { from: 'S_Dashboard', to: 'S_Maintenance', label: 'Mốc 10.000 km' },
    { from: 'S_Dashboard', to: 'S_ShiftReport', label: 'Chốt ca' },

    // Manager Flow
    { from: 'M_Dashboard', to: 'M_Timeline', label: 'Gantt xe' },
    { from: 'M_Dashboard', to: 'M_Incidents', label: 'Duyệt sự cố' },
    { from: 'M_Incidents', to: 'M_IncidentReview', label: 'Xem hồ sơ' },
    { from: 'M_IncidentReview', to: 'M_CompleteContract', label: 'Duyệt phí' },
    { from: 'M_Dashboard', to: 'M_Extensions', label: 'Duyệt gia hạn' },
    { from: 'M_Dashboard', to: 'M_CompleteContract', label: 'Quyết toán' },
    { from: 'M_Dashboard', to: 'M_Maintenance', label: 'Giám sát gara' },
    { from: 'M_Dashboard', to: 'M_Inspections', label: 'Đăng kiểm' },
    { from: 'M_Dashboard', to: 'M_ShiftAudit', label: 'Duyệt ca Staff' },
    { from: 'M_Dashboard', to: 'M_Revenue', label: 'Doanh thu' },
    { from: 'M_Dashboard', to: 'M_Staff', label: 'Phân ca' },

    // Admin Flow
    { from: 'AD_Dashboard', to: 'AD_Vehicles', label: 'Đội xe' },
    { from: 'AD_Vehicles', to: 'AD_VehicleDetail', label: '3 Tab / 4 KPI' },
    { from: 'AD_Dashboard', to: 'AD_Timeline', label: 'Gantt tổng' },
    { from: 'AD_Dashboard', to: 'AD_Contracts', label: 'Hợp đồng' },
    { from: 'AD_Dashboard', to: 'AD_Users', label: 'Tài khoản' },
    { from: 'AD_Dashboard', to: 'AD_Customers', label: 'Khách hàng' },
    { from: 'AD_Dashboard', to: 'AD_Revenue', label: 'Tài chính' },
    { from: 'AD_Dashboard', to: 'AD_Pricing', label: 'Chính sách giá' },
    { from: 'AD_Dashboard', to: 'AD_MasterData', label: 'Hãng / Dòng xe' }
];

// Generate Draw.io XML
let cellId = 2;
let xml = `<?xml version="1.0" encoding="UTF-8"?>
<mxfile host="app.diagrams.net" modified="${new Date().toISOString()}" agent="aCRS SWP391 Screen Flow" version="21.0.0" type="device">
  <diagram id="acrs-screen-flow-all" name="aCRS Toàn bộ Screen Flow Dự án">
    <mxGraphModel dx="2200" dy="1600" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="2000" pageHeight="2600" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
`;

const nodeCoordMap = {};

// 1. Render Lanes & Nodes
lanes.forEach(lane => {
    // Lane container
    const laneHeaderHeight = 50;
    const nodeStartY = 110;
    const nodeSpacing = 115;
    const laneHeight = nodeStartY + lane.nodes.length * nodeSpacing + 60;

    // Background container
    const containerStyle = `swimlane;startSize=${laneHeaderHeight};horizontal=1;fontStyle=1;fontSize=14;fontColor=#FFFFFF;fillColor=${lane.headerFill};swimlaneFillColor=${lane.bodyFill};strokeColor=${lane.border};strokeWidth=2;rounded=1;arcSize=8;collapsible=0;whiteSpace=wrap;html=1;`;
    const containerTitle = xmlEscape(`${lane.title}\n(${lane.sub})`);
    xml += `        <mxCell id="${lane.id}" value="${containerTitle}" style="${containerStyle}" vertex="1" parent="1">
          <mxGeometry x="${lane.x}" y="40" width="${lane.width}" height="${laneHeight}" as="geometry" />
        </mxCell>\n`;

    // Render nodes inside lane
    lane.nodes.forEach((node, idx) => {
        const nodeY = nodeStartY + idx * nodeSpacing;
        const nodeX = lane.x + 25;
        const nodeW = lane.width - 50;
        const nodeH = node.type === 'rhombus' ? 70 : 80;

        nodeCoordMap[node.id] = { x: nodeX, y: nodeY, w: nodeW, h: nodeH, laneId: lane.id };

        if (node.type === 'rhombus') {
            const rStyle = `rhombus;whiteSpace=wrap;html=1;fontStyle=1;fontSize=11;fontColor=#2C3E50;fillColor=#FFF2CC;strokeColor=#D6B656;strokeWidth=2;shadow=1;`;
            const rVal = xmlEscape(node.title);
            xml += `        <mxCell id="${node.id}" value="${rVal}" style="${rStyle}" vertex="1" parent="1">
          <mxGeometry x="${nodeX}" y="${nodeY}" width="${nodeW}" height="${nodeH}" as="geometry" />
        </mxCell>\n`;
        } else {
            const cardStyle = `rounded=1;whiteSpace=wrap;html=1;arcSize=10;fillColor=#FFFFFF;strokeColor=${lane.border};strokeWidth=1.5;shadow=1;align=left;spacingLeft=12;spacingRight=8;verticalAlign=middle;`;
            const htmlValue = xmlEscape(
                `<b><font style="font-size: 13px;" color="#1A365D">${node.title}</font></b><br/>` +
                `<font style="font-size: 10px;" color="#7F8C8D"><i>${node.route}</i></font><br/>` +
                `<font style="font-size: 10px;" color="#34495E">${node.desc}</font>`
            );
            xml += `        <mxCell id="${node.id}" value="${htmlValue}" style="${cardStyle}" vertex="1" parent="1">
          <mxGeometry x="${nodeX}" y="${nodeY}" width="${nodeW}" height="${nodeH}" as="geometry" />
        </mxCell>\n`;
        }
    });
});

// 2. Render Connections
connections.forEach(conn => {
    const edgeId = `edge_${cellId++}`;
    const edgeStyle = `edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;strokeColor=#2C3E50;strokeWidth=1.5;fontSize=10;fontColor=#1B4F72;fontStyle=1;labelBackgroundColor=#FFFFFF;entryX=0;entryY=0.5;exitX=1;exitY=0.5;`;
    const labelVal = xmlEscape(conn.label);

    xml += `        <mxCell id="${edgeId}" value="${labelVal}" style="${edgeStyle}" edge="1" parent="1" source="${conn.from}" target="${conn.to}">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>\n`;
});

xml += `      </root>
    </mxGraphModel>
  </diagram>
</mxfile>`;

// Save files
const targetDownloadPath = 'C:\\Users\\ledai\\Downloads\\aCRS_Screen_Flow_Master.drawio';
const scratchPath = path.join(__dirname, 'aCRS_Screen_Flow_Master.drawio');

fs.writeFileSync(targetDownloadPath, xml, 'utf8');
fs.writeFileSync(scratchPath, xml, 'utf8');

console.log(`[OK] Saved Draw.io diagram to: ${targetDownloadPath}`);
console.log(`[OK] Saved copy in scratch: ${scratchPath}`);
