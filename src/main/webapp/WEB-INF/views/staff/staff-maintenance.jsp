<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bảo dưỡng và đăng kiểm xe - Staff Portal</title>
    <meta name="description" content="Nhân viên bãi trực tiếp thực hiện đưa xe vào bảo dưỡng theo chu kỳ 10.000 km, sửa chữa xe và nghiệm thu kỹ thuật mở xe cho khách thuê.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=2">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; }
        html, body { height: 100%; margin: 0; padding: 0; }
        body { font-family: 'Inter', system-ui, -apple-system, sans-serif; background: #f8fafc; color: #1e293b; overflow: hidden; }
        .app-container { display: flex; width: 100vw; height: 100vh; overflow: hidden; }
        .staff-sidebar { width: 256px !important; min-width: 256px !important; max-width: 256px !important; height: 100vh !important; position: sticky !important; top: 0 !important; display: flex !important; flex-shrink: 0 !important; background: #0f172a !important; border-right: 1px solid #1e293b !important; color: #ffffff !important; z-index: 50 !important; }
        .main-content { flex: 1; min-width: 0; height: 100vh; display: flex; flex-direction: column; overflow: hidden; background: #f8fafc; }
        .staff-topbar { height: 64px; flex-shrink: 0; }
        .content-area { padding: 24px 32px; flex: 1; overflow-y: auto; width: 100%; box-sizing: border-box; }
        .staff-mobile-nav { display: none !important; }
        .pagination-bar { display: flex; justify-content: space-between; align-items: center; margin-top: 14px; padding-top: 12px; flex-wrap: wrap; gap: 10px; }
        .page-head { display:flex; justify-content:space-between; align-items:flex-end; gap:16px; margin-bottom:24px; }
        .page-head h1 { font-size:24px; font-weight:800; color:#0f172a; margin:0 0 6px; }
        .page-head p { color:#64748b; font-size:14px; margin:0; }
        .stats { display:grid; grid-template-columns:repeat(4, 1fr); gap:16px; margin-bottom:24px; }
        .stat { background:#fff; border:1px solid #e2e8f0; border-radius:12px; padding:18px 20px; display:flex; align-items:center; gap:14px; box-shadow:0 1px 3px rgba(0,0,0,0.05); }
        .stat i { width:44px; height:44px; border-radius:12px; display:flex; align-items:center; justify-content:center; font-size:18px; flex-shrink:0; }
        .stat strong { font-size:22px; font-weight:800; display:block; color:#0f172a; }
        .stat span { color:#64748b; font-size:13px; font-weight:500; }
        .due-box { background:#fffbeb; border:1px solid #fde68a; border-radius:12px; padding:18px 22px; margin-bottom:24px; box-shadow:0 1px 3px rgba(0,0,0,0.05); }
        .due-item { display:flex; justify-content:space-between; align-items:center; padding:12px 0; border-top:1px dashed #fcd34d; gap:12px; }
        .due-item:first-of-type { border-top:none; }
        .due-km { font-weight:700; color:#b45309; }
        .due-km.over { color:#b91c1c; }
        .card { background:#fff; border:1px solid #e2e8f0; border-radius:12px; padding:20px; box-shadow:0 1px 3px rgba(0,0,0,0.05); }
        .tabs { display:flex; gap:8px; flex-wrap:wrap; }
        .tabs a { padding:8px 16px; border-radius:8px; background:#f1f5f9; color:#475569; font-weight:600; font-size:13px; text-decoration:none; transition:all 0.2s; }
        .tabs a.active { background:#0f172a; color:#fff; }
        .toolbar { display:flex; justify-content:space-between; gap:12px; margin-bottom:16px; flex-wrap:wrap; align-items:center; }
        .toolbar form { display:flex; gap:8px; }
        .toolbar .form-control { width:280px; padding:8px 12px; border:1px solid #cbd5e1; border-radius:8px; font-size:14px; }
        table { width:100%; border-collapse:collapse; font-size:14px; }
        th { text-align:left; padding:12px 14px; background:#f8fafc; color:#475569; font-weight:600; border-bottom:1px solid #e2e8f0; }
        td { padding:14px; border-bottom:1px solid #f1f5f9; vertical-align:middle; }
        tr:hover td { background:#f8fafc; }
        .badge { display:inline-flex; align-items:center; padding:4px 10px; border-radius:6px; font-size:12px; font-weight:600; }
        .badge-urgent { background:#fee2e2; color:#991b1b; margin-right:6px; }
        .badge-periodic { background:#e0f2fe; color:#0369a1; margin-right:6px; }
        .badge-warning { background:#fef3c7; color:#92400e; }
        .badge-info { background:#e0f2fe; color:#0369a1; }
        .badge-success { background:#dcfce7; color:#166534; }
        .hint { color:#64748b; font-size:12px; margin-top:2px; }
        .overdue { color:#dc2626; font-size:11px; font-weight:700; }
        .actions { display:flex; gap:8px; justify-content:flex-end; align-items:center; }
        .btn { display:inline-flex; align-items:center; gap:6px; padding:8px 16px; border-radius:8px; font-size:13px; font-weight:600; cursor:pointer; text-decoration:none; border:none; transition:all 0.2s; }
        .btn-sm { padding:6px 12px; font-size:12px; }
        .btn-primary { background:#0f172a; color:#fff; }
        .btn-primary:hover { background:#1e293b; }
        .btn-success { background:#16a34a; color:#fff; }
        .btn-success:hover { background:#15803d; }
        .btn-outline { background:#fff; border:1px solid #cbd5e1; color:#334155; }
        .btn-outline:hover { background:#f8fafc; border-color:#94a3b8; }
        .btn-warning-soft { background:#fef3c7; color:#92400e; border:1px solid #fde68a; }
        .btn-warning-soft:hover { background:#fde68a; }
        .btn-danger-soft { background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; }
        .btn-danger-soft:hover { background:#fecaca; }
        .alert { padding:14px 18px; border-radius:8px; margin-bottom:20px; font-size:14px; display:flex; align-items:center; gap:10px; }
        .alert-notice { background:#dcfce7; border:1px solid #bbf7d0; color:#166534; }
        .alert-error { background:#fee2e2; border:1px solid #fecaca; color:#991b1b; }
        .modal { position:fixed; inset:0; background:rgba(15,23,42,0.65); display:none; align-items:center; justify-content:center; z-index:1000; backdrop-filter:blur(2px); padding:16px; box-sizing:border-box; overflow-y:auto; }
        .modal.open { display:flex; }
        .modal-box { background:#fff; border-radius:16px; width:100%; max-width:580px; max-height:92vh; display:flex; flex-direction:column; box-shadow:0 25px 50px -12px rgba(0,0,0,0.25); overflow:hidden; margin:auto; box-sizing:border-box; }
        .modal-header { padding:14px 20px; border-bottom:1px solid #e2e8f0; display:flex; justify-content:space-between; align-items:center; background:#f8fafc; flex-shrink:0; }
        .modal-header h3 { margin:0; font-size:16px; font-weight:800; color:#0f172a; display:flex; align-items:center; gap:8px; }
        .modal-close-btn { border:none; background:transparent; font-size:20px; color:#64748b; cursor:pointer; padding:2px 8px; border-radius:6px; line-height:1; }
        .modal-close-btn:hover { color:#0f172a; background:#e2e8f0; }
        .modal-body { padding:16px 20px; overflow-y:auto; flex:1; -webkit-overflow-scrolling:touch; }
        .modal-footer { padding:12px 20px; border-top:1px solid #e2e8f0; background:#f8fafc; display:flex; justify-content:flex-end; gap:10px; flex-shrink:0; }
        .form-group { margin-bottom:12px; }
        .form-group label { display:block; font-size:12.5px; font-weight:600; color:#334155; margin-bottom:4px; }
        .form-control { width:100%; padding:8px 12px; border:1px solid #cbd5e1; border-radius:8px; font-size:13.5px; box-sizing:border-box; }
        .form-control:focus { outline:none; border-color:#3b82f6; box-shadow:0 0 0 3px rgba(59,130,246,0.15); }
        .modal-actions { display:flex; justify-content:flex-end; gap:10px; margin-top:16px; }
        .empty { text-align:center; padding:48px 20px; color:#64748b; }
    </style>
</head>
<body>
<div class="app-container">
    <c:set var="staffPage" value="maintenance" scope="request"/>
    <%@ include file="staff-sidebar.jspf" %>

    <main class="main-content">
        <c:set var="staffTitle" value="Bảo dưỡng và đăng kiểm xe" scope="request"/>
        <%@ include file="staff-topbar.jspf" %>

        <div class="content-area">
            <div class="page-head">
                <div>
                    <h1>Bảo dưỡng và đăng kiểm xe</h1>
                    <p>Nhân viên bãi trực tiếp thực hiện đưa xe vào xưởng bảo dưỡng chu kỳ 10.000 km, sửa chữa xe và nghiệm thu kỹ thuật mở xe cho khách thuê.</p>
                </div>
                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                    <button type="button" class="btn btn-outline" onclick="openInspectionModal('', '', '', '')" style="background:#fff; border-color:#2563eb; color:#2563eb; font-weight:600;">
                        <i class="fa-solid fa-id-card"></i> Cập nhật đăng kiểm
                    </button>
                    <button type="button" class="btn btn-primary" onclick="openCreate('')">
                        <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                    </button>
                </div>
            </div>

            <c:if test="${not empty notice}">
                <div class="alert alert-notice"><i class="fa-solid fa-circle-check"></i> <div><c:out value="${notice}"/></div></div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> <div><c:out value="${error}"/></div></div>
            </c:if>

            <div class="stats">
                <div class="stat">
                    <i class="fa-solid fa-wrench" style="background:#fef3c7; color:#b45309;"></i>
                    <div>
                        <strong>${empty summary ? 0 : summary['InProgress']}</strong>
                        <span>Xe đang bảo dưỡng (Cần nghiệm thu)</span>
                    </div>
                </div>
                <div class="stat">
                    <i class="fa-solid fa-calendar-check" style="background:#e0f2fe; color:#0369a1;"></i>
                    <div>
                        <strong>${empty summary ? 0 : summary['Scheduled']}</strong>
                        <span>Lịch sắp tới / 10.000 km</span>
                    </div>
                </div>
                <div class="stat">
                    <i class="fa-solid fa-triangle-exclamation" style="background:#fee2e2; color:#b91c1c;"></i>
                    <div>
                        <strong style="color:#b91c1c;">${empty summary ? 0 : summary['Overdue']}</strong>
                        <span>Lịch quá hạn chưa làm</span>
                    </div>
                </div>
                <div class="stat">
                    <i class="fa-solid fa-circle-check" style="background:#dcfce7; color:#166534;"></i>
                    <div>
                        <strong>${empty summary ? 0 : summary['Completed']}</strong>
                        <span>Đã nghiệm thu hoàn tất</span>
                    </div>
                </div>
            </div>

            <!-- KHỐI THÔNG BÁO TỰ ĐỘNG ĐĂNG KIỂM XE (BÁO TRƯỚC 30 NGÀY) -->
            <c:if test="${not empty inspectionDue}">
                <section class="due-box" style="background:#eff6ff; border-color:#bfdbfe; margin-bottom:20px;" aria-labelledby="staff-insp-title">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; flex-wrap:wrap; gap:8px;">
                        <h2 id="staff-insp-title" style="font-size:16px; font-weight:800; color:#1e40af; margin:0; display:flex; gap:10px; align-items:center;">
                            <i class="fa-solid fa-id-card text-blue-600"></i>
                            THÔNG BÁO ĐĂNG KIỂM XE: Xe sắp đến hạn đăng kiểm (Báo trước 30 ngày) &amp; Quá hạn
                        </h2>
                        <span style="background:#2563eb; color:white; font-size:12px; font-weight:700; padding:3px 12px; border-radius:9999px;">
                            ${fn:length(inspectionDue)} xe cần đăng kiểm
                        </span>
                    </div>
                    <p style="font-size:13px; color:#1e40af; margin:0 0 14px; line-height:1.5;">
                        Theo quy định an toàn kỹ thuật phương tiện, hệ thống tự động thông báo trước 30 ngày để nhân viên bãi đưa xe đi kiểm định tại trung tâm đăng kiểm. Sau khi kiểm định xong, nhân viên bấm <strong>Cập nhật đăng kiểm</strong> để lưu hạn mới và ghi nhận chi phí vào báo cáo.
                    </p>
                    <div id="staff-insp-container">
                    <c:forEach items="${inspectionDue}" var="insp" varStatus="inploop">
                        <div class="due-item staff-insp-item" data-index="${inploop.index}" style="border-left: 4px solid ${insp.RemainingDays < 0 ? '#ef4444' : (insp.RemainingDays <= 7 ? '#f59e0b' : '#3b82f6')};">
                            <div>
                                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                    <span style="display:inline-block; background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:13px; letter-spacing:0.5px;">
                                        <c:out value="${insp.LicensePlate}"/>
                                    </span>
                                    <strong style="font-size:14px; color:#0f172a;"><c:out value="${insp.ModelName}"/></strong>
                                    <c:if test="${not empty insp.ParkingLocation}">
                                        <span style="font-size:12px; color:#64748b; background:#f1f5f9; padding:2px 8px; border-radius:4px;">
                                            <i class="fa-solid fa-location-dot"></i> <c:out value="${insp.ParkingLocation}"/>
                                        </span>
                                    </c:if>
                                </div>
                                <div class="hint" style="margin-top:4px;">
                                    Hạn đăng kiểm hiện tại: <strong><fmt:formatDate value="${insp.InspectionDate}" pattern="dd/MM/yyyy"/></strong>
                                    · ODO: <strong><fmt:formatNumber value="${insp.CurrentOdo}"/> km</strong>
                                </div>
                            </div>
                            <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap; justify-content:flex-end;">
                                <c:choose>
                                    <c:when test="${insp.RemainingDays < 0}">
                                        <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                            <i class="fa-solid fa-triangle-exclamation"></i> ĐÃ QUÁ HẠN ${-insp.RemainingDays} NGÀY (Cấm lưu hành)
                                        </span>
                                    </c:when>
                                    <c:when test="${insp.RemainingDays == 0}">
                                        <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                            <i class="fa-solid fa-triangle-exclamation"></i> HẾT HẠN HÔM NAY
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="due-km" style="background:#dbeafe; color:#1e40af; border:1px solid #bfdbfe; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                            <i class="fa-solid fa-bell"></i> Sắp đến hạn: Còn ${insp.RemainingDays} ngày
                                        </span>
                                    </c:otherwise>
                                </c:choose>

                                <button type="button" class="btn btn-sm btn-primary" style="font-weight:700;"
                                        onclick="openInspectionModal('${insp.VehicleId}', '${insp.LicensePlate}', '${insp.ModelName}', '<fmt:formatDate value="${insp.InspectionDate}" pattern="yyyy-MM-dd"/>')">
                                    <i class="fa-solid fa-id-card"></i> Cập nhật đăng kiểm
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                    </div>

                    <div class="pagination-bar" style="border-top:1px solid #bfdbfe;">
                        <span style="font-size:12.5px; color:#1e40af; font-weight:600;">
                            Đang hiển thị xe thứ <strong id="staff-insp-range">1 - 5</strong> / tổng số <strong>${fn:length(inspectionDue)}</strong> xe cần đăng kiểm
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="staff-insp-prev" onclick="changeStaffInspPage(-1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="staff-insp-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="staff-insp-next" onclick="changeStaffInspPage(1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </section>
            </c:if>

            <c:if test="${not empty dueSoon}">
                <section class="due-box" aria-labelledby="due-title">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                        <h2 id="due-title" style="font-size:16px; font-weight:800; color:#92400e; margin:0; display:flex; gap:10px; align-items:center;">
                            <i class="fa-solid fa-bell text-amber-600"></i>
                            THÔNG BÁO BẢO DƯỠNG: Xe cần bảo dưỡng (Do sự cố phát sinh hoặc đến mốc chu kỳ 10.000 km)
                        </h2>
                        <span style="background:#b45309; color:white; font-size:12px; font-weight:700; padding:3px 12px; border-radius:9999px;">
                            ${fn:length(dueSoon)} xe cần xử lý
                        </span>
                    </div>
                    <p style="font-size:13px; color:#b45309; margin:0 0 14px; line-height:1.5;">
                        Hệ thống tự động quét theo số ODO thực tế của xe (chu kỳ chuẩn 10.000 km). Nhân viên bãi bấm <strong>Đưa vào bảo dưỡng</strong> để khóa xe chuyển xưởng bảo dưỡng ngay hoặc <strong>Lên lịch</strong> hẹn ngày. Sau khi bảo dưỡng xong, nhân viên bấm <strong>Nghiệm thu</strong> để mở khóa xe đón khách.
                    </p>
                    <div id="staff-due-container">
                    <c:forEach items="${dueSoon}" var="d" varStatus="dloop">
                        <div class="due-item staff-due-item" data-index="${dloop.index}">
                            <div>
                                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                    <strong style="font-size:14px; color:#0f172a;"><c:out value="${d.LicensePlate}"/></strong> · <c:out value="${d.ModelName}"/>
                                    <c:choose>
                                        <c:when test="${d.VehicleStatus eq 'Maintenance'}">
                                            <span style="background:#fee2e2; color:#991b1b; border:1px solid #fecaca; padding:2px 8px; border-radius:6px; font-size:11.5px; font-weight:700; display:inline-flex; align-items:center; gap:4px;">
                                                <i class="fa-solid fa-screwdriver-wrench"></i> Trạng thái: Bảo dưỡng (Đã khóa thuê)
                                            </span>
                                        </c:when>
                                        <c:when test="${d.VehicleStatus eq 'Available'}">
                                            <span style="background:#ecfdf5; color:#065f46; border:1px solid #a7f3d0; padding:2px 8px; border-radius:6px; font-size:11.5px; font-weight:700; display:inline-flex; align-items:center; gap:4px;">
                                                <i class="fa-solid fa-check"></i> Trạng thái: Sẵn sàng
                                            </span>
                                        </c:when>
                                    </c:choose>
                                </div>
                                <div class="hint">ODO hiện tại: <strong><fmt:formatNumber value="${d.CurrentOdo}"/> km</strong> · Mốc chu kỳ 10.000 km: <strong><fmt:formatNumber value="${d.NextDueOdo}"/> km</strong></div>
                                <c:if test="${not empty d.StaffIncidentReason or not empty d.CustomerIncidentReason}">
                                    <div style="margin-top:6px; padding:8px 12px; background:#fff1f2; border:1px solid #fecdd3; border-left:3px solid #e11d48; border-radius:6px; font-size:12.5px; color:#881337; line-height:1.5;">
                                        <c:if test="${not empty d.IncidentBookingCode}">
                                            <div style="font-weight:700; color:#9f1239; margin-bottom:2px;">
                                                <i class="fa-solid fa-file-contract"></i> Phát sinh từ đơn thuê: <span style="font-family:monospace;"><c:out value="${d.IncidentBookingCode}"/></span>
                                            </div>
                                        </c:if>
                                        <c:if test="${not empty d.StaffIncidentReason}">
                                            <div>
                                                <strong style="color:#be123c;"><i class="fa-solid fa-user-check"></i> Lý do (Staff phát hiện khi trả xe):</strong>
                                                <span style="color:#0f172a; font-weight:600;"><c:out value="${d.StaffIncidentReason}"/></span>
                                            </div>
                                        </c:if>
                                        <c:if test="${not empty d.CustomerIncidentReason}">
                                            <div>
                                                <strong style="color:#b45309;"><i class="fa-solid fa-user"></i> Lý do (Khách hàng báo cáo):</strong>
                                                <span style="color:#0f172a; font-weight:600;"><c:out value="${d.CustomerIncidentReason}"/></span>
                                            </div>
                                        </c:if>
                                    </div>
                                </c:if>
                            </div>
                            <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap; justify-content:flex-end;">
                                <c:if test="${not empty d.StaffIncidentReason or not empty d.CustomerIncidentReason}">
                                    <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                        <i class="fa-solid fa-car-burst"></i> Bảo dưỡng do sự cố
                                    </span>
                                </c:if>
                                <c:if test="${not empty d.RemainingKm and d.RemainingKm <= 1000}">
                                    <c:choose>
                                        <c:when test="${d.RemainingKm <= 0}">
                                            <span class="due-km over" style="background:#fee2e2; color:#b91c1c; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                <i class="fa-solid fa-triangle-exclamation"></i> Quá mốc <fmt:formatNumber value="${-d.RemainingKm}"/> km
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="due-km" style="background:#fef3c7; color:#b45309; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                <i class="fa-solid fa-clock"></i> Còn <fmt:formatNumber value="${d.RemainingKm}"/> km
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:if>

                                <form method="post" action="${pageContext.request.contextPath}/staff/maintenance" style="display:inline;">
                                    <input type="hidden" name="csrf" value="${csrf}">
                                    <input type="hidden" name="action" value="startAuto">
                                    <input type="hidden" name="vehicleId" value="${d.VehicleId}">
                                    <input type="hidden" name="nextDueOdo" value="${d.NextDueOdo}">
                                    <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">
                                    <button type="submit" class="btn btn-sm btn-warning-soft" style="font-weight:700;"
                                            onclick="return confirm('Nhân viên xác nhận đưa xe ${d.LicensePlate} vào bảo dưỡng ngay?')">
                                        <i class="fa-solid fa-wrench"></i> Đưa vào bảo dưỡng
                                    </button>
                                </form>

                                <c:set var="staffAutoReason" value="${not empty d.StaffIncidentReason ? 'Staff phát hiện: '.concat(d.StaffIncidentReason) : ''}${(not empty d.StaffIncidentReason and not empty d.CustomerIncidentReason) ? ' | ' : ''}${not empty d.CustomerIncidentReason ? 'Khách báo cáo: '.concat(d.CustomerIncidentReason) : ''}" />
                                <button type="button" class="btn btn-outline btn-sm" onclick="openCreate('${d.VehicleId}', '<c:out value="${staffAutoReason}"/>')">
                                    <i class="fa-regular fa-calendar-plus"></i> Lên lịch
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                    </div>

                    <!-- Thanh phân trang 5 hàng / trang cho khối Cảnh báo 10.000 km -->
                    <div class="pagination-bar" style="border-top:1px solid #fde68a;">
                        <span style="font-size:12.5px; color:#92400e; font-weight:600;">
                            Đang hiển thị xe thứ <strong id="staff-due-range">1 - 5</strong> / tổng số <strong>${fn:length(dueSoon)}</strong> xe cần bảo dưỡng
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="staff-due-prev" onclick="changeStaffDuePage(-1)" style="background:#fff; border-color:#fcd34d; color:#92400e;">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="staff-due-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="staff-due-next" onclick="changeStaffDuePage(1)" style="background:#fff; border-color:#fcd34d; color:#92400e;">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </section>
            </c:if>

            <div class="card">
                <c:url var="tabAll" value="/staff/maintenance"><c:param name="q" value="${q}"/></c:url>
                <c:url var="tabProg" value="/staff/maintenance"><c:param name="status" value="InProgress"/><c:param name="q" value="${q}"/></c:url>
                <c:url var="tabSched" value="/staff/maintenance"><c:param name="status" value="Scheduled"/><c:param name="q" value="${q}"/></c:url>
                <c:url var="tabDone" value="/staff/maintenance"><c:param name="status" value="Completed"/><c:param name="q" value="${q}"/></c:url>

                <div class="toolbar">
                    <nav class="tabs" aria-label="Lọc trạng thái">
                        <a href="${tabAll}" class="${empty status ? 'active' : ''}">Tất cả</a>
                        <a href="${tabProg}" class="${status == 'InProgress' ? 'active' : ''}">Đang bảo dưỡng (${empty summary ? 0 : summary['InProgress']})</a>
                        <a href="${tabSched}" class="${status == 'Scheduled' ? 'active' : ''}">Đã lên lịch (${empty summary ? 0 : summary['Scheduled']})</a>
                        <a href="${tabDone}" class="${status == 'Completed' ? 'active' : ''}">Đã hoàn tất</a>
                    </nav>
                    <form method="get" action="${pageContext.request.contextPath}/staff/maintenance">
                        <input type="hidden" name="status" value="${status}">
                        <input class="form-control" type="search" name="q" value="<c:out value='${q}'/>" placeholder="Biển số, mẫu xe, nội dung...">
                        <button class="btn btn-outline" type="submit"><i class="fa-solid fa-magnifying-glass"></i></button>
                    </form>
                </div>

                <c:choose>
                    <c:when test="${empty records}">
                        <div class="empty">
                            <i class="fa-solid fa-screwdriver-wrench" style="font-size:32px; color:#cbd5e1; margin-bottom:12px;"></i>
                            <p style="margin:0;">Chưa có lịch bảo dưỡng nào phù hợp điều kiện lọc.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table>
                            <thead>
                            <tr>
                                <th>Xe bảo dưỡng</th>
                                <th>Nội dung bảo dưỡng</th>
                                <th>Ngày thực hiện</th>
                                <th>ODO / Mốc kế tiếp</th>
                                <th>Chi phí ghi nhận</th>
                                <th>Trạng thái</th>
                                <th style="text-align:right;">Thao tác của Staff</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${records}" var="r" varStatus="rloop">
                                <c:set var="urgent" value="${fn:startsWith(r.MaintenanceType, 'Đột xuất')}"/>
                                <tr class="staff-record-row" data-index="${rloop.index}">
                                    <td>
                                        <strong style="color:#0f172a; font-size:15px;"><c:out value="${r.LicensePlate}"/></strong>
                                        <div class="hint"><c:out value="${r.ModelName}"/></div>
                                    </td>
                                    <td>
                                        <span class="badge ${urgent ? 'badge-urgent' : 'badge-periodic'}">${urgent ? 'Đột xuất' : 'Định kỳ'}</span>
                                        <c:out value="${fn:substringAfter(r.MaintenanceType, ': ') != '' ? fn:substringAfter(r.MaintenanceType, ': ') : r.MaintenanceType}"/>
                                    </td>
                                    <td>
                                        <fmt:formatDate value="${r.ServiceDate}" pattern="dd/MM/yyyy"/>
                                        <c:if test="${r.Overdue == 1}"><div class="overdue"><i class="fa-solid fa-triangle-exclamation"></i> Quá hạn</div></c:if>
                                    </td>
                                    <td>
                                        <fmt:formatNumber value="${r.OdoAtService}"/> km
                                        <div class="hint">→ Kế tiếp: <strong><fmt:formatNumber value="${r.NextDueOdo}"/> km</strong></div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${r.Status == 'Completed'}">
                                                <strong style="color:#0f172a;"><fmt:formatNumber value="${r.Cost}" type="number" maxFractionDigits="0"/> đ</strong>
                                                <c:if test="${not empty r.ExtraCost and r.ExtraCost > 0}">
                                                    <div class="hint" style="color:#b45309; font-weight:600;">+<fmt:formatNumber value="${r.ExtraCost}" type="number" maxFractionDigits="0"/> đ (phát sinh)</div>
                                                </c:if>
                                                <c:if test="${not empty r.InvoiceImageUrl}">
                                                    <div style="margin-top:4px;">
                                                        <a href="${pageContext.request.contextPath}/${r.InvoiceImageUrl}" target="_blank" style="font-size:11.5px; color:#0284c7; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                                            <i class="fa-solid fa-receipt"></i> Xem hóa đơn
                                                        </a>
                                                    </div>
                                                </c:if>
                                            </c:when>
                                            <c:otherwise><span class="hint">— Chờ nghiệm thu —</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${r.Status == 'InProgress'}">
                                                <span class="badge badge-warning" style="background:#fffbeb; color:#b45309; border:1px solid #fde68a; font-weight:700;">
                                                    <i class="fa-solid fa-wrench mr-1"></i> Đang bảo dưỡng (Chờ nghiệm thu)
                                                </span>
                                            </c:when>
                                            <c:when test="${r.Status == 'Scheduled'}">
                                                <span class="badge badge-info">Đã lên lịch</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-success"><i class="fa-solid fa-check mr-1"></i> Đã hoàn tất</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="actions">
                                            <c:if test="${r.Status == 'Scheduled'}">
                                                <form method="post" action="${pageContext.request.contextPath}/staff/maintenance" enctype="multipart/form-data">
                                                    <input type="hidden" name="csrf" value="${csrf}">
                                                    <input type="hidden" name="action" value="start">
                                                    <input type="hidden" name="maintenanceId" value="${r.MaintenanceId}">
                                                    <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">
                                                    <button class="btn btn-sm btn-primary" type="submit"
                                                            onclick="return confirm('Bắt đầu đưa xe ${r.LicensePlate} vào bảo dưỡng ngay?')">
                                                        <i class="fa-solid fa-play"></i> Bắt đầu
                                                    </button>
                                                </form>
                                                <form method="post" action="${pageContext.request.contextPath}/staff/maintenance" enctype="multipart/form-data">
                                                    <input type="hidden" name="csrf" value="${csrf}">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="maintenanceId" value="${r.MaintenanceId}">
                                                    <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">
                                                    <button class="btn btn-sm btn-danger-soft" type="submit"
                                                            onclick="return confirm('Hủy lịch bảo dưỡng xe ${r.LicensePlate}?')">
                                                        <i class="fa-solid fa-trash"></i> Hủy
                                                    </button>
                                                </form>
                                            </c:if>
                                            <c:if test="${r.Status == 'InProgress'}">
                                                <button class="btn btn-sm btn-success" type="button"
                                                        onclick="openComplete('${r.MaintenanceId}', '${r.LicensePlate}', '${r.ModelName}', '${r.CurrentOdo}', '${r.NextDueOdo}', '${r.MaintenanceType}')">
                                                    <i class="fa-solid fa-check"></i> Nghiệm thu &amp; Mở xe
                                                </button>
                                            </c:if>
                                            <c:if test="${r.Status == 'Completed'}">
                                                <span class="hint" style="color:#166534; font-weight:600;"><i class="fa-solid fa-clipboard-check"></i> Đã gửi báo cáo Manager</span>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>

                        <!-- Thanh phân trang đúng 5 hàng / trang cho Bảng Lịch Bảo Dưỡng của Staff -->
                        <div class="pagination-bar" style="border-top:1px solid #e2e8f0; margin-top:16px;">
                            <span style="font-size:12.5px; color:#64748b; font-weight:600;">
                                Hiển thị dòng <strong id="staff-record-range">1 - 5</strong> / tổng số <strong>${fn:length(records)}</strong> lịch bảo dưỡng
                            </span>
                            <div style="display:flex; gap:6px; align-items:center;">
                                <button type="button" class="btn btn-sm btn-outline" id="staff-record-prev" onclick="changeStaffRecordPage(-1)">
                                    <i class="fa-solid fa-chevron-left"></i> Trước
                                </button>
                                <div id="staff-record-page-buttons" style="display:flex; gap:4px;"></div>
                                <button type="button" class="btn btn-sm btn-outline" id="staff-record-next" onclick="changeStaffRecordPage(1)">
                                    Sau <i class="fa-solid fa-chevron-right"></i>
                                </button>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>
</div>

<!-- Modal Nghiệm thu kỹ thuật của Staff -->
<div id="modal-complete" class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-complete-title">
    <div class="modal-box">
        <div class="modal-header">
            <div>
                <h3 id="modal-complete-title">
                    <i class="fa-solid fa-circle-check text-green-600"></i> Nghiệm thu kỹ thuật &amp; Mở xe
                </h3>
                <div style="font-size:12px; color:#64748b; margin-top:2px;">
                    Nhân viên bãi kiểm tra xe, nhập chi phí &amp; hóa đơn gara để mở xe đón khách.
                </div>
            </div>
            <button type="button" class="modal-close-btn" onclick="closeModal('modal-complete')">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>

        <form method="post" action="${pageContext.request.contextPath}/staff/maintenance" enctype="multipart/form-data" style="display:flex; flex-direction:column; flex:1; overflow:hidden; margin:0;">
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="complete">
            <input type="hidden" id="c-id" name="maintenanceId" value="">
            <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">

            <div class="modal-body">
                <div style="background:#f1f5f9; border:1px solid #e2e8f0; border-radius:8px; padding:8px 12px; margin-bottom:12px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px;">
                    <div style="font-size:13.5px; font-weight:700; color:#0f172a;" id="c-vehicle-info">Xe: —</div>
                    <div style="font-size:12px; color:#475569;" id="c-maint-info">Hạng mục: —</div>
                </div>

                <!-- 2 Cột: Chi phí cơ bản & Chi phí phát sinh -->
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:12px;">
                    <div class="form-group" style="margin-bottom:0;">
                        <label for="c-cost">Chi phí cơ bản <span style="color:#ef4444;">*</span></label>
                        <div style="position:relative;">
                            <input id="c-cost" class="form-control" type="number" name="cost" min="0" step="1000" placeholder="1250000" required>
                            <span style="position:absolute; right:10px; top:8px; color:#64748b; font-size:11.5px; font-weight:600;">VNĐ</span>
                        </div>
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label for="c-extra-cost">Chi phí phát sinh (nếu có)</label>
                        <div style="position:relative;">
                            <input id="c-extra-cost" class="form-control" type="number" name="extraCost" min="0" step="1000" placeholder="0 nếu không có">
                            <span style="position:absolute; right:10px; top:8px; color:#64748b; font-size:11.5px; font-weight:600;">VNĐ</span>
                        </div>
                    </div>
                </div>

                <!-- 2 Cột: ODO thực tế & Mốc ODO kế tiếp -->
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:12px;">
                    <div class="form-group" style="margin-bottom:0;">
                        <label for="c-actual-odo">ODO nghiệm thu thực tế <span style="color:#ef4444;">*</span></label>
                        <input id="c-actual-odo" class="form-control" type="number" name="actualOdo" min="0" required oninput="recalcNextDue()">
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label for="c-next-due">Mốc ODO kế tiếp (+10.000 km) <span style="color:#ef4444;">*</span></label>
                        <input id="c-next-due" class="form-control" type="number" name="nextDueOdo" min="0" required>
                    </div>
                </div>

                <!-- 2 Cột: Ngày nghiệm thu & Ghi chú -->
                <div style="display:grid; grid-template-columns:1fr 1.3fr; gap:10px; margin-bottom:12px;">
                    <div class="form-group" style="margin-bottom:0;">
                        <label for="c-date">Ngày hoàn tất <span style="color:#ef4444;">*</span></label>
                        <input id="c-date" class="form-control" type="date" name="serviceDate" value="${today}" required>
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label for="c-note">Ghi chú phụ tùng / Gara</label>
                        <input id="c-note" class="form-control" name="staffNote" placeholder="Thay dầu 5W30, lọc gió...">
                    </div>
                </div>

                <!-- Khối Upload Ảnh Hóa đơn gọn gàng -->
                <div class="form-group" style="margin-bottom:0;">
                    <label for="c-invoice-photo">Ảnh chụp hóa đơn / Biên lai chi phí gara</label>
                    <div style="border: 1.5px dashed #cbd5e1; border-radius: 8px; padding: 10px 14px; text-align: center; background: #f8fafc; cursor: pointer; transition: all 0.2s;" onclick="document.getElementById('c-invoice-photo').click()" onmouseover="this.style.borderColor='#94a3b8'" onmouseout="this.style.borderColor='#cbd5e1'">
                        <div style="display:flex; align-items:center; justify-content:center; gap:8px;">
                            <i class="fa-solid fa-cloud-arrow-up" style="font-size: 18px; color: #64748b;"></i>
                            <span style="font-size: 12.5px; font-weight: 600; color: #334155;">Bấm để tải ảnh hóa đơn gara (JPG, PNG)</span>
                        </div>
                        <input id="c-invoice-photo" type="file" name="invoicePhoto" accept="image/*" style="display: none;" onchange="previewInvoice(this)">
                        <div id="invoice-preview-box" style="display: none; margin-top: 8px;">
                            <img id="invoice-preview-img" src="" alt="Xem trước hóa đơn" style="max-height: 80px; border-radius: 4px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); border: 1px solid #e2e8f0; object-fit: contain;">
                            <div id="invoice-file-name" style="font-size: 11.5px; font-weight: 600; color: #059669; margin-top: 2px;"></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Footer cố định ở đáy modal, luôn hiển thị nút bấm -->
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modal-complete')">Hủy</button>
                <button type="submit" class="btn btn-success" style="font-weight:700;">
                    <i class="fa-solid fa-check"></i> Xác nhận Nghiệm thu &amp; Mở xe
                </button>
            </div>
        </form>
    </div>
</div>


<!-- Modal Cập nhật hạn đăng kiểm xe cho Staff -->
<div id="modal-update-inspection" class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-insp-title">
    <div class="modal-box" style="max-width:520px;">
        <div class="modal-header">
            <h3 id="modal-insp-title">
                <i class="fa-solid fa-id-card text-blue-600"></i> Cập nhật hạn đăng kiểm xe
            </h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('modal-update-inspection')">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/staff/maintenance" enctype="multipart/form-data" style="display:flex; flex-direction:column; flex:1; overflow:hidden; margin:0;">
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="updateInspection">
            <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">

            <div class="modal-body" style="display:flex; flex-direction:column; gap:16px;">
                <div class="form-group">
                    <label for="insp-vehicle-id">Xe đưa đi đăng kiểm <span style="color:#ef4444;">*</span></label>
                    <select id="insp-vehicle-id" name="vehicleId" class="form-control" required onchange="onInspVehicleChange(this.value)">
                        <option value="">-- Chọn xe --</option>
                        <c:forEach items="${vehicles}" var="v">
                            <option value="${v.VehicleId}" data-plate="<c:out value='${v.LicensePlate}'/>" data-model="<c:out value='${v.ModelName}'/>" data-insp="<fmt:formatDate value='${v.InspectionDate}' pattern='yyyy-MM-dd'/>">
                                <c:out value="${v.LicensePlate}"/> - <c:out value="${v.ModelName}"/> (Hạn cũ: <fmt:formatDate value="${v.InspectionDate}" pattern="dd/MM/yyyy"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div id="insp-current-info" style="display:none; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 14px; font-size:13px;">
                    <div>Hạn đăng kiểm hiện tại: <strong id="insp-current-date-text">--</strong></div>
                </div>

                <div class="form-group">
                    <label for="insp-new-date">Hạn đăng kiểm mới (trên tem kiểm định) <span style="color:#ef4444;">*</span></label>
                    <div style="display:flex; gap:8px; margin-bottom:8px; flex-wrap:wrap; align-items:center;">
                        <span style="font-size:12px; color:#64748b;">Chọn nhanh:</span>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(6)">+6 tháng</button>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(12)">+12 tháng (1 năm)</button>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(24)">+24 tháng (2 năm)</button>
                    </div>
                    <input type="date" id="insp-new-date" name="newInspectionDate" class="form-control" required min="${today}">
                    <div class="hint">Nhập chính xác ngày hết hạn ghi trên Giấy chứng nhận và Tem kiểm định vừa cấp.</div>
                </div>

                <div class="form-group">
                    <label for="insp-cost">Chi phí đăng kiểm &amp; phí bảo trì đường bộ</label>
                    <div style="position:relative;">
                        <input type="number" id="insp-cost" name="cost" class="form-control" min="0" step="1000" placeholder="VD: 340000 hoặc để trống nếu 0đ" oninput="updateInspCostPreview(this)">
                        <span style="position:absolute; right:12px; top:50%; transform:translateY(-50%); color:#64748b; font-size:12px; font-weight:700; pointer-events:none;">VNĐ</span>
                    </div>
                    <div id="insp-cost-preview" class="hint" style="font-size:12px; color:#2563eb; font-weight:600; margin-top:4px;"></div>
                    <div class="hint" style="font-size:12px; color:#64748b; margin-top:2px;">Chi phí này sẽ được tự động đồng bộ vào Báo cáo chi phí kỹ thuật của Quản lý.</div>
                </div>

                <div class="form-group">
                    <label for="insp-note">Trạm đăng kiểm &amp; Ghi chú nghiệm thu</label>
                    <input type="text" id="insp-note" name="note" class="form-control" maxlength="200" placeholder="VD: Trung tâm đăng kiểm 29-03V Láng Thượng - Đã dán tem mới">
                </div>

                <!-- Khối Upload Ảnh Hóa đơn / Biên lai đăng kiểm -->
                <div class="form-group" style="margin-bottom:0;">
                    <label for="insp-invoice-photo">Ảnh chụp hóa đơn kiểm định / Tem đăng kiểm</label>
                    <div style="border: 1.5px dashed #cbd5e1; border-radius: 8px; padding: 10px 14px; text-align: center; background: #f8fafc; cursor: pointer; transition: all 0.2s;" onclick="document.getElementById('insp-invoice-photo').click()" onmouseover="this.style.borderColor='#94a3b8'" onmouseout="this.style.borderColor='#cbd5e1'">
                        <div style="display:flex; align-items:center; justify-content:center; gap:8px;">
                            <i class="fa-solid fa-cloud-arrow-up" style="font-size: 18px; color: #64748b;"></i>
                            <span style="font-size: 12.5px; font-weight: 600; color: #334155;">Bấm để tải ảnh hóa đơn / tem đăng kiểm (JPG, PNG)</span>
                        </div>
                        <input id="insp-invoice-photo" type="file" name="inspectionInvoicePhoto" accept="image/*" style="display: none;" onchange="previewInspInvoice(this)">
                        <div id="insp-invoice-preview-box" style="display: none; margin-top: 8px;">
                            <img id="insp-invoice-preview-img" src="" alt="Xem trước hóa đơn đăng kiểm" style="max-height: 80px; border-radius: 4px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); border: 1px solid #e2e8f0; object-fit: contain;">
                            <div id="insp-invoice-file-name" style="font-size: 11.5px; font-weight: 600; color: #059669; margin-top: 2px;"></div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modal-update-inspection')">Hủy</button>
                <button type="submit" class="btn btn-primary"><i class="fa-solid fa-check"></i> Xác nhận &amp; Lưu hạn đăng kiểm</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Tạo lịch / Bảo dưỡng đột xuất -->
<div id="modal-create" class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-create-title">
    <div class="modal-box">
        <div class="modal-header">
            <h3 id="modal-create-title">
                <i class="fa-solid fa-calendar-plus text-blue-600"></i> Tạo phiếu bảo dưỡng
            </h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('modal-create')">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/staff/maintenance" enctype="multipart/form-data" style="display:flex; flex-direction:column; flex:1; overflow:hidden; margin:0;">
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="create">
            <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">

            <div class="modal-body">
                <div class="form-group">
                    <label for="create-vehicle">Chọn xe <span style="color:#ef4444;">*</span></label>
                    <select id="create-vehicle" class="form-control" name="vehicleId" required>
                        <option value="">-- Chọn xe --</option>
                        <c:forEach items="${vehicles}" var="v">
                            <option value="${v.VehicleId}">
                                <c:out value="${v.LicensePlate}"/> · <c:out value="${v.ModelName}"/> (ODO: <fmt:formatNumber value="${v.CurrentOdo}"/> km - ${v.VehicleStatus})
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-group">
                    <label for="create-category">Loại bảo dưỡng <span style="color:#ef4444;">*</span></label>
                    <select id="create-category" class="form-control" name="category" onchange="toggleCategory(this.value)">
                        <option value="Định kỳ">Định kỳ (theo mốc ODO 10.000 km / ngày hẹn)</option>
                        <option value="Đột xuất">Đột xuất (hỏng hóc, sửa chữa ngay)</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="create-desc">Nội dung chi tiết <span style="color:#ef4444;">*</span></label>
                    <input id="create-desc" class="form-control" type="text" name="description" placeholder="Ví dụ: Thay dầu động cơ, lọc gió, bảo dưỡng mốc 10.000 km..." required>
                </div>

                <div id="group-planned" class="form-group">
                    <label for="create-planned">Ngày bảo dưỡng dự kiến <span style="color:#ef4444;">*</span></label>
                    <input id="create-planned" class="form-control" type="date" name="plannedDate" value="${today}">
                </div>

                <div id="group-interval" class="form-group">
                    <label for="create-interval">Chu kỳ ODO dự kiến <span style="color:#ef4444;">*</span></label>
                    <input id="create-interval" class="form-control" type="number" name="intervalKm" value="${defaultInterval}" step="1000" min="1000">
                    <div class="hint">Mặc định chuẩn: 10.000 km/lần bảo dưỡng.</div>
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modal-create')">Hủy</button>
                <button id="btn-submit-create" type="submit" class="btn btn-primary">Lưu phiếu</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openCreate(vId, incidentReason) {
        if (vId) document.getElementById('create-vehicle').value = vId;
        var catSel = document.getElementById('create-category');
        var descInp = document.getElementById('create-desc');
        if (incidentReason && incidentReason.trim() !== '') {
            if (catSel) catSel.value = 'Đột xuất';
            if (descInp) descInp.value = incidentReason.trim().substring(0, 80);
        } else {
            if (catSel) catSel.value = 'Định kỳ';
            if (descInp) descInp.value = '';
        }
        toggleCategory(catSel ? catSel.value : 'Định kỳ');
        document.getElementById('modal-create').classList.add('open');
    }

    function toggleCategory(cat) {
        const isUrgent = cat === 'Đột xuất';
        document.getElementById('group-planned').style.display = isUrgent ? 'none' : 'block';
        document.getElementById('group-interval').style.display = isUrgent ? 'none' : 'block';
        document.getElementById('create-planned').required = !isUrgent;
        document.getElementById('create-interval').required = !isUrgent;
        document.getElementById('btn-submit-create').textContent = isUrgent ? 'Bắt đầu sửa chữa ngay' : 'Lưu lịch hẹn';
    }

    function previewInvoice(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                document.getElementById('invoice-preview-img').src = e.target.result;
                document.getElementById('invoice-preview-box').style.display = 'block';
                document.getElementById('invoice-file-name').textContent = '✓ Đã chọn: ' + input.files[0].name;
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    function openComplete(mId, plate, model, currentOdo, nextDue, type) {
        document.getElementById('c-id').value = mId;
        document.getElementById('c-vehicle-info').textContent = 'Xe: ' + plate + ' (' + model + ')';
        document.getElementById('c-maint-info').textContent = 'Hạng mục: ' + type;
        const curOdoNum = parseInt(currentOdo) || 0;
        document.getElementById('c-actual-odo').value = curOdoNum;
        document.getElementById('c-next-due').value = curOdoNum + 10000;
        document.getElementById('c-cost').value = '';
        if (document.getElementById('c-extra-cost')) document.getElementById('c-extra-cost').value = '';
        if (document.getElementById('c-note')) document.getElementById('c-note').value = '';
        const fileInput = document.getElementById('c-invoice-photo');
        if (fileInput) fileInput.value = '';
        const previewBox = document.getElementById('invoice-preview-box');
        if (previewBox) previewBox.style.display = 'none';
        document.getElementById('modal-complete').classList.add('open');
    }

    function recalcNextDue() {
        const actual = parseInt(document.getElementById('c-actual-odo').value) || 0;
        document.getElementById('c-next-due').value = actual + 10000;
    }

    function closeModal(id) {
        document.getElementById(id).classList.remove('open');
    }

    window.onclick = function(e) {
        if (e.target.classList.contains('modal')) e.target.classList.remove('open');
    }

    // 1. Phân trang 5 hàng / trang cho khối CẢNH BÁO XE CẦN BẢO DƯỠNG (10.000 km) của Staff
    let currentStaffDuePage = 1;
    const staffDuePageSize = 5;
    const staffDueItems = Array.from(document.querySelectorAll('.staff-due-item'));
    const totalStaffDueItems = staffDueItems.length;
    const totalStaffDuePages = Math.ceil(totalStaffDueItems / staffDuePageSize);

    function renderStaffDuePage(page) {
        if (totalStaffDueItems === 0) return;
        currentStaffDuePage = Math.max(1, Math.min(page, totalStaffDuePages));
        const start = (currentStaffDuePage - 1) * staffDuePageSize;
        const end = Math.min(start + staffDuePageSize, totalStaffDueItems);

        staffDueItems.forEach((item, idx) => {
            item.style.display = (idx >= start && idx < end) ? 'flex' : 'none';
        });

        const rangeEl = document.getElementById('staff-due-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        const prevBtn = document.getElementById('staff-due-prev');
        const nextBtn = document.getElementById('staff-due-next');
        if (prevBtn) prevBtn.disabled = (currentStaffDuePage === 1);
        if (nextBtn) nextBtn.disabled = (currentStaffDuePage === totalStaffDuePages);

        const btnsContainer = document.getElementById('staff-due-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (let i = 1; i <= totalStaffDuePages; i++) {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'btn btn-sm ' + (i === currentStaffDuePage ? 'btn-primary' : 'btn-outline');
                btn.style.padding = '4px 10px';
                btn.style.minWidth = '32px';
                btn.textContent = i;
                btn.onclick = () => renderStaffDuePage(i);
                btnsContainer.appendChild(btn);
            }
        }
    }

    function changeStaffDuePage(delta) {
        renderStaffDuePage(currentStaffDuePage + delta);
    }

    // 2. Phân trang đúng 5 hàng / trang cho BẢNG LỊCH BẢO DƯỠNG CỦA STAFF
    let currentStaffRecordPage = 1;
    const staffRecordPageSize = 5;
    const staffRecordRows = Array.from(document.querySelectorAll('.staff-record-row'));
    const totalStaffRecordRows = staffRecordRows.length;
    const totalStaffRecordPages = Math.ceil(totalStaffRecordRows / staffRecordPageSize);

    function renderStaffRecordPage(page) {
        if (totalStaffRecordRows === 0) return;
        currentStaffRecordPage = Math.max(1, Math.min(page, totalStaffRecordPages));
        const start = (currentStaffRecordPage - 1) * staffRecordPageSize;
        const end = Math.min(start + staffRecordPageSize, totalStaffRecordRows);

        staffRecordRows.forEach((row, idx) => {
            row.style.display = (idx >= start && idx < end) ? '' : 'none';
        });

        const rangeEl = document.getElementById('staff-record-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        const prevBtn = document.getElementById('staff-record-prev');
        const nextBtn = document.getElementById('staff-record-next');
        if (prevBtn) prevBtn.disabled = (currentStaffRecordPage === 1);
        if (nextBtn) nextBtn.disabled = (currentStaffRecordPage === totalStaffRecordPages);

        const btnsContainer = document.getElementById('staff-record-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (let i = 1; i <= totalStaffRecordPages; i++) {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'btn btn-sm ' + (i === currentStaffRecordPage ? 'btn-primary' : 'btn-outline');
                btn.style.padding = '4px 10px';
                btn.style.minWidth = '32px';
                btn.textContent = i;
                btn.onclick = () => renderStaffRecordPage(i);
                btnsContainer.appendChild(btn);
            }
        }
    }

    function changeStaffRecordPage(delta) {
        renderStaffRecordPage(currentStaffRecordPage + delta);
    }


    function previewInspInvoice(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                document.getElementById('insp-invoice-preview-img').src = e.target.result;
                document.getElementById('insp-invoice-preview-box').style.display = 'block';
                document.getElementById('insp-invoice-file-name').textContent = '✓ Đã chọn: ' + input.files[0].name;
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    // === ĐĂNG KIỂM XE (STAFF) ===
    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;
        var costInp = document.getElementById('insp-cost');
        if (costInp) costInp.value = '';
        var costPrev = document.getElementById('insp-cost-preview');
        if (costPrev) costPrev.textContent = '';
        var photoInp = document.getElementById('insp-invoice-photo');
        if (photoInp) photoInp.value = '';
        var prevBox = document.getElementById('insp-invoice-preview-box');
        if (prevBox) prevBox.style.display = 'none';
        var prevImg = document.getElementById('insp-invoice-preview-img');
        if (prevImg) prevImg.src = '';
        var prevName = document.getElementById('insp-invoice-file-name');
        if (prevName) prevName.textContent = '';
        var sel = document.getElementById('insp-vehicle-id');
        if (sel && vehicleId) {
            sel.value = vehicleId;
            onInspVehicleChange(vehicleId);
        }
        if (currentInspDate) {
            var infoBox = document.getElementById('insp-current-info');
            var textElem = document.getElementById('insp-current-date-text');
            if (infoBox && textElem) {
                infoBox.style.display = 'block';
                var parts = currentInspDate.split('-');
                textElem.innerText = (parts.length === 3) ? (parts[2] + '/' + parts[1] + '/' + parts[0]) : currentInspDate;
            }
        }
        modal.classList.add('open');
    }

    function onInspVehicleChange(vehicleId) {
        var sel = document.getElementById('insp-vehicle-id');
        var opt = sel ? sel.options[sel.selectedIndex] : null;
        var inspDate = opt ? opt.getAttribute('data-insp') : '';
        var infoBox = document.getElementById('insp-current-info');
        var textElem = document.getElementById('insp-current-date-text');
        if (infoBox && textElem) {
            if (inspDate) {
                infoBox.style.display = 'block';
                var parts = inspDate.split('-');
                textElem.innerText = (parts.length === 3) ? (parts[2] + '/' + parts[1] + '/' + parts[0]) : inspDate;
            } else {
                infoBox.style.display = 'none';
            }
        }
    }

    function setInspQuickDate(months) {
        var input = document.getElementById('insp-new-date');
        if (!input) return;
        var d = new Date();
        d.setMonth(d.getMonth() + months);
        var yyyy = d.getFullYear();
        var mm = String(d.getMonth() + 1).padStart(2, '0');
        var dd = String(d.getDate()).padStart(2, '0');
        input.value = yyyy + '-' + mm + '-' + dd;
    }

    function updateInspCostPreview(input) {
        var preview = document.getElementById('insp-cost-preview');
        if (!preview) return;
        var val = input.value ? Number(input.value) : 0;
        if (val > 0) {
            preview.textContent = '= ' + val.toLocaleString('vi-VN') + ' VNĐ';
        } else {
            preview.textContent = '';
        }
    }

    // Phân trang 5 hàng / trang cho khối ĐĂNG KIỂM (Staff)
    var currentStaffInspPage = 1;
    var staffInspPageSize = 5;
    var staffInspItems = Array.from(document.querySelectorAll('.staff-insp-item'));
    var totalStaffInspItems = staffInspItems.length;
    var totalStaffInspPages = Math.ceil(totalStaffInspItems / staffInspPageSize);

    function renderStaffInspPage(page) {
        if (totalStaffInspItems === 0) return;
        currentStaffInspPage = Math.max(1, Math.min(page, totalStaffInspPages));
        var start = (currentStaffInspPage - 1) * staffInspPageSize;
        var end = Math.min(start + staffInspPageSize, totalStaffInspItems);

        staffInspItems.forEach(function(item, idx) {
            item.style.display = (idx >= start && idx < end) ? 'flex' : 'none';
        });

        var rangeEl = document.getElementById('staff-insp-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        var prevBtn = document.getElementById('staff-insp-prev');
        var nextBtn = document.getElementById('staff-insp-next');
        if (prevBtn) prevBtn.disabled = (currentStaffInspPage === 1);
        if (nextBtn) nextBtn.disabled = (currentStaffInspPage === totalStaffInspPages);

        var btnsContainer = document.getElementById('staff-insp-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (var i = 1; i <= totalStaffInspPages; i++) {
                (function(pageIdx) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-sm ' + (pageIdx === currentStaffInspPage ? 'btn-primary' : 'btn-outline');
                    btn.style.padding = '4px 10px';
                    btn.style.minWidth = '32px';
                    btn.textContent = pageIdx;
                    btn.onclick = function() { renderStaffInspPage(pageIdx); };
                    btnsContainer.appendChild(btn);
                })(i);
            }
        }
    }

    function changeStaffInspPage(delta) {
        renderStaffInspPage(currentStaffInspPage + delta);
    }

    document.addEventListener('DOMContentLoaded', function() {
        if (totalStaffInspItems > 0) renderStaffInspPage(1);
        if (totalStaffDueItems > 0) renderStaffDuePage(1);
        if (totalStaffRecordRows > 0) renderStaffRecordPage(1);
    });

</script>
</body>
</html>
