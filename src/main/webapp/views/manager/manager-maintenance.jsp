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
    <title>Báo cáo &amp; Giám sát Bảo dưỡng đội xe - Manager Portal</title>
    <meta name="description" content="Quản lý giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km và theo dõi báo cáo chi phí kỹ thuật do Staff thực hiện & nghiệm thu.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f8fafc; color: #0f172a; margin: 0; }
        .app-container { display: flex; width: 100%; min-height: 100vh; background: #f8fafc; }
        .main-content { flex: 1; min-width: 0; display: flex; flex-direction: column; background: #f8fafc; overflow-x: hidden; }
        .topbar { height: 64px; background: #ffffff; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; padding: 0 32px; position: sticky; top: 0; z-index: 30; }
        .content-area { padding: 28px 32px 60px; max-width: 1400px; width: 100%; box-sizing: border-box; margin: 0 auto; flex: 1; }

        .page-head { display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; margin-bottom: 24px; flex-wrap: wrap; }
        .page-head h1 { font-size: 24px; font-weight: 800; color: #0f172a; margin: 0 0 6px; letter-spacing: -0.02em; }
        .page-head p { color: #64748b; font-size: 14px; margin: 0; }

        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 16px; margin-bottom: 24px; }
        .stat-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 18px 20px; display: flex; align-items: center; gap: 16px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .stat-card i { width: 48px; height: 48px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0; }
        .stat-card .val { font-size: 20px; font-weight: 800; display: block; color: #0f172a; line-height: 1.2; }
        .stat-card .lbl { color: #64748b; font-size: 13px; font-weight: 600; margin-top: 3px; }

        .due-box { background: #fffbeb; border: 1px solid #fde68a; border-radius: 12px; padding: 20px 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .due-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; background: #ffffff; border: 1px solid #fef3c7; border-radius: 8px; margin-bottom: 10px; gap: 16px; flex-wrap: wrap; }
        .due-km { font-weight: 700; color: #b45309; font-size: 12px; padding: 4px 10px; border-radius: 6px; background: #fef3c7; border: 1px solid #fde68a; display: inline-flex; align-items: center; gap: 4px; }
        .due-km.over { color: #b91c1c; background: #fee2e2; border-color: #fecaca; }

        .report-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 22px 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .toolbar { display: flex; justify-content: space-between; gap: 16px; margin-bottom: 18px; flex-wrap: wrap; align-items: center; }
        .tabs { display: flex; gap: 8px; flex-wrap: wrap; }
        .tabs a { padding: 7px 14px; border-radius: 8px; background: #f1f5f9; color: #64748b; font-weight: 600; font-size: 13px; text-decoration: none; transition: all 0.15s; display: inline-flex; align-items: center; gap: 6px; }
        .tabs a.active { background: #0f172a; color: #ffffff; }

        .search-wrap { position: relative; width: 280px; }
        .search-wrap input { width: 100%; padding: 7px 12px 7px 34px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; box-sizing: border-box; }
        .search-wrap i { position: absolute; left: 11px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 13px; }

        .table-responsive { width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; }
        table.tbl-report { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 13.5px; }
        table.tbl-report th { text-align: left; padding: 12px 14px; background: #f8fafc; color: #475569; font-weight: 700; border-bottom: 1px solid #e2e8f0; font-size: 11.5px; text-transform: uppercase; letter-spacing: 0.05em; }
        table.tbl-report td { padding: 14px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        table.tbl-report tr:hover td { background: #f8fafc; }

        .badge { display: inline-flex; align-items: center; gap: 5px; padding: 3px 8px; border-radius: 6px; font-size: 11.5px; font-weight: 700; white-space: nowrap; }
        .badge-urgent { background: #fee2e2; color: #991b1b; border: 1px solid #fecaca; }
        .badge-periodic { background: #e0f2fe; color: #0369a1; border: 1px solid #bae6fd; }
        .badge-warning { background: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .badge-info { background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; }
        .badge-success { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }

        .btn { display: inline-flex; align-items: center; justify-content: center; gap: 6px; padding: 7px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; border: 1px solid transparent; transition: all 0.15s; }
        .btn-sm { padding: 5px 10px; font-size: 12px; border-radius: 6px; }
        .btn-primary { background: #0f172a; color: #ffffff; }
        .btn-primary:hover { background: #1e293b; }
        .btn-outline { background: #ffffff; border: 1px solid #cbd5e1; color: #334155; }
        .btn-outline:hover { background: #f8fafc; border-color: #94a3b8; }
        button:disabled { opacity: 0.45; cursor: not-allowed; pointer-events: none; }

        .alert { padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-size: 13.5px; display: flex; align-items: center; gap: 10px; }
        .alert-notice { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; }
        .alert-error { background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .pagination-bar { display: flex; justify-content: space-between; align-items: center; margin-top: 14px; padding-top: 12px; flex-wrap: wrap; gap: 10px; }

        /* Modal Styles */
        .modal-overlay { position: fixed; inset: 0; background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(2px); display: none; align-items: center; justify-content: center; z-index: 1000; padding: 20px; }
        .modal-dialog { background: #ffffff; border-radius: 14px; width: 100%; max-height: 90vh; overflow-y: auto; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.2); }
        .modal-header { padding: 16px 20px; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
        .modal-title { font-size: 16px; font-weight: 700; color: #0f172a; margin: 0; display: flex; align-items: center; gap: 8px; }
        .modal-close-btn { background: none; border: none; font-size: 22px; cursor: pointer; color: #64748b; line-height: 1; }
        .modal-close-btn:hover { color: #0f172a; }
        .modal-footer { display: flex; justify-content: flex-end; gap: 10px; margin-top: 20px; padding: 14px 20px; border-top: 1px solid #e2e8f0; background: #f8fafc; border-bottom-left-radius: 14px; border-bottom-right-radius: 14px; }

        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; padding: 20px; }
        .form-grid label.field { display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px; color: #334155; }
        .form-grid .full { grid-column: 1 / -1; }
        .form-control { width: 100%; padding: 8px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13.5px; box-sizing: border-box; }
        .segmented { display: flex; gap: 8px; }
        .segmented label { flex: 1; border: 1px solid #cbd5e1; border-radius: 8px; padding: 10px 12px; cursor: pointer; display: flex; gap: 8px; align-items: flex-start; }
        .segmented label:has(input:checked) { border-color: #0f172a; background: #f8fafc; }
        .segmented small { display: block; color: #64748b; font-weight: 400; font-size: 11.5px; margin-top: 2px; }

        @media (max-width: 1024px) {
            .stats-grid { grid-template-columns: repeat(2, 1fr); }
            .content-area { padding: 20px 16px 40px; }
            .topbar { padding: 0 16px; }
        }
    </style>
</head>
<body>
<div class="app-container">
    <c:set var="managerPage" value="maintenance" scope="request"/>
    <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

    <main class="main-content">
        <header class="topbar">
            <div style="font-size:18px; font-weight:700; color:#0f172a; display:flex; align-items:center; gap:10px;">
                <i class="fa-solid fa-screwdriver-wrench text-blue-600"></i> Báo cáo Bảo dưỡng đội xe
            </div>
            <div class="user-info" style="display:flex; align-items:center; gap:12px;">
                <span style="font-weight:600; font-size:14px; color:#334155;"><c:out value="${sessionScope.user.fullName}"/> (Manager)</span>
                <div class="avatar" style="width:36px; height:36px; border-radius:50%; background:#0f172a; color:#fff; display:flex; align-items:center; justify-content:center; font-weight:700;">
                    <c:out value="${fn:substring(sessionScope.user.fullName, 0, 1)}"/>
                </div>
            </div>
        </header>

        <div class="content-area">
            <div class="page-head">
                <div>
                    <h1>Báo cáo &amp; Giám sát bảo dưỡng đội xe</h1>
                    <p>Giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km và theo dõi tiến độ kỹ thuật do Staff thực hiện &amp; nghiệm thu.</p>
                </div>
                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                    <button id="open-create-maintenance" type="button" class="btn btn-primary" onclick="openCreate('')">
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

            <!-- 4 Thẻ KPI Giám sát vận hành & kỹ thuật đội xe -->
            <div class="stats-grid">
                <div class="stat-card">
                    <i class="fa-solid fa-bell" style="background:#fffbeb; color:#d97706;"></i>
                    <div>
                        <span class="val" style="color:#d97706;">${fn:length(dueSoon)} xe</span>
                        <span class="lbl">Cần bảo dưỡng (Đến hạn)</span>
                    </div>
                </div>
                <div class="stat-card">
                    <i class="fa-solid fa-wrench" style="background:#eff6ff; color:#2563eb;"></i>
                    <div>
                        <span class="val" style="color:#2563eb;">${empty summary ? 0 : summary['InProgress']} xe</span>
                        <span class="lbl">Đang bảo dưỡng (Staff đang xử lý)</span>
                    </div>
                </div>
                <div class="stat-card">
                    <i class="fa-solid fa-triangle-exclamation" style="background:#fef2f2; color:#dc2626;"></i>
                    <div>
                        <span class="val" style="color:#dc2626;">${empty summary ? 0 : summary['Overdue']} xe</span>
                        <span class="lbl">Quá hạn bảo dưỡng</span>
                    </div>
                </div>
                <div class="stat-card">
                    <i class="fa-solid fa-circle-check" style="background:#dcfce7; color:#166534;"></i>
                    <div>
                        <span class="val" style="color:#166534;">${empty summary ? 0 : summary['Completed']} lượt</span>
                        <span class="lbl">Đã nghiệm thu hoàn tất</span>
                    </div>
                </div>
            </div>

                        <!-- KHỐI GIÁM SÁT XE ĐẾN CHU KỲ 10.000 KM (RÚT GỌN 5 HÀNG / TRANG CÓ PHÂN TRANG) -->
            <c:if test="${not empty dueSoon}">
                <section class="due-box" aria-labelledby="due-title">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; flex-wrap:wrap; gap:8px;">
                        <h2 id="due-title" style="font-size:15px; font-weight:800; color:#92400e; margin:0; display:flex; gap:10px; align-items:center;">
                            <i class="fa-solid fa-shield-halved text-amber-600"></i>
                            GIÁM SÁT BẢO DƯỠNG: Xe cần bảo dưỡng (Do sự cố phát sinh hoặc đến mốc chu kỳ 10.000 km)
                        </h2>
                        <span style="background:#b45309; color:white; font-size:12px; font-weight:700; padding:2px 10px; border-radius:9999px;">
                            ${fn:length(dueSoon)} xe cần xử lý
                        </span>
                    </div>
                    <p style="font-size:12.5px; color:#b45309; margin:0 0 12px; line-height:1.5;">
                        Hệ thống tự động quét theo số ODO thực tế của xe (chu kỳ chuẩn 10.000 km). Nhân viên bãi (Staff) hoặc Quản lý có thể lên lịch và nghiệm thu kỹ thuật.
                    </p>

                    <!-- Danh sách xe (mỗi trang hiển thị đúng 5 xe) -->
                    <div id="due-items-container">
                        <c:forEach items="${dueSoon}" var="d" varStatus="loop">
                            <div class="due-item" data-index="${loop.index}">
                                <div>
                                    <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                        <span style="display:inline-block; background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:13px; letter-spacing:0.5px;">
                                            <c:out value="${d.LicensePlate}"/>
                                        </span>
                                        <strong style="font-size:14px; color:#0f172a;"><c:out value="${d.ModelName}"/></strong>
                                        <c:choose>
                                            <c:when test="${d.VehicleStatus eq 'Maintenance'}">
                                                <span class="badge badge-urgent" title="Xe đã chạm mốc bảo dưỡng nên hệ thống tự động chuyển trạng thái Bảo dưỡng và khóa đặt thuê">
                                                    <i class="fa-solid fa-screwdriver-wrench"></i> Trạng thái: Bảo dưỡng (Đã khóa thuê)
                                                </span>
                                            </c:when>
                                            <c:when test="${d.VehicleStatus eq 'Available'}">
                                                <span class="badge badge-success">
                                                    <i class="fa-solid fa-check"></i> Trạng thái: Sẵn sàng
                                                </span>
                                            </c:when>
                                        </c:choose>
                                        <c:if test="${not empty d.CompletedCount}">
                                            <button type="button" class="history-badge" onclick="openVehicleHistory('${d.VehicleId}')" title="Xem toàn bộ lịch sử bảo dưỡng của xe này">
                                                <i class="fa-solid fa-clock-rotate-left"></i> Đã làm: <strong>${d.CompletedCount} lần</strong>
                                            </button>
                                        </c:if>
                                    </div>
                                    <div class="hint" style="margin-top:4px;">
                                        ODO hiện tại: <strong><fmt:formatNumber value="${d.CurrentOdo}"/> km</strong>
                                        <c:if test="${not empty d.NextDueOdo}">
                                            · Mốc ODO: <strong><fmt:formatNumber value="${d.NextDueOdo}"/> km</strong>
                                        </c:if>
                                    </div>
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
                                    <c:if test="${not empty d.RemainingKm and d.RemainingKm <= dueSoonKm}">
                                        <c:choose>
                                            <c:when test="${d.RemainingKm <= 0}">
                                                <span class="due-km over" style="background:#fee2e2; color:#b91c1c; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                    <i class="fa-solid fa-triangle-exclamation"></i> Quá mốc <fmt:formatNumber value="${-d.RemainingKm}"/> km
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="due-km" style="background:#fef3c7; color:#b45309; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                    <i class="fa-solid fa-gauge"></i> Còn <fmt:formatNumber value="${d.RemainingKm}"/> km
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>

                                    <c:set var="mgrAutoReason" value="${not empty d.StaffIncidentReason ? 'Staff phát hiện: '.concat(d.StaffIncidentReason) : ''}${(not empty d.StaffIncidentReason and not empty d.CustomerIncidentReason) ? ' | ' : ''}${not empty d.CustomerIncidentReason ? 'Khách báo cáo: '.concat(d.CustomerIncidentReason) : ''}" />
                                    <button type="button" class="btn btn-outline btn-sm" onclick="openVehicleHistory('${d.VehicleId}')" title="Xem lịch sử bảo dưỡng">
                                        <i class="fa-solid fa-clock-rotate-left"></i> Lịch sử (${d.CompletedCount != null ? d.CompletedCount : 0})
                                    </button>
                                    <button id="due-schedule-${d.VehicleId}" type="button" class="btn btn-primary btn-sm"
                                            onclick="openCreate('${d.VehicleId}', '', '<c:out value="${mgrAutoReason}"/>')">
                                        <i class="fa-regular fa-calendar-plus"></i> Lên lịch
                                    </button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- Thanh phân trang 5 hàng / trang cho khối Cảnh báo -->
                    <div class="pagination-bar" style="border-top:1px solid #fde68a;">
                        <span style="font-size:12.5px; color:#92400e; font-weight:600;">
                            Đang hiển thị xe thứ <strong id="due-range">1 - 5</strong> / tổng số <strong>${fn:length(dueSoon)}</strong> xe cần bảo dưỡng
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="due-prev" onclick="changeDuePage(-1)" style="background:#fff; border-color:#fcd34d; color:#92400e;">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="due-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="due-next" onclick="changeDuePage(1)" style="background:#fff; border-color:#fcd34d; color:#92400e;">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </section>
            </c:if>

            <!-- BẢNG BÁO CÁO BẢO DƯỠNG -->
            <div class="report-card">
                <c:url var="tabAll" value="/manager/maintenance"><c:param name="q" value="${q}"/></c:url>
                <c:url var="tabProg" value="/manager/maintenance"><c:param name="status" value="InProgress"/><c:param name="q" value="${q}"/></c:url>
                <c:url var="tabSched" value="/manager/maintenance"><c:param name="status" value="Scheduled"/><c:param name="q" value="${q}"/></c:url>
                <c:url var="tabDone" value="/manager/maintenance"><c:param name="status" value="Completed"/><c:param name="q" value="${q}"/></c:url>

                <div class="toolbar">
                    <nav class="tabs" aria-label="Lọc báo cáo">
                        <a href="${tabAll}" class="${empty status ? 'active' : ''}">Tất cả báo cáo</a>
                        <a href="${tabDone}" class="${status == 'Completed' ? 'active' : ''}">Đã nghiệm thu (${empty summary ? 0 : summary['Completed']})</a>
                        <a href="${tabProg}" class="${status == 'InProgress' ? 'active' : ''}">Staff đang xử lý (${empty summary ? 0 : summary['InProgress']})</a>
                        <a href="${tabSched}" class="${status == 'Scheduled' ? 'active' : ''}">Đã lên lịch (${empty summary ? 0 : summary['Scheduled']})</a>
                    </nav>
                    <form method="get" action="${pageContext.request.contextPath}/manager/maintenance" style="display:flex; gap:8px; align-items:center;">
                        <input type="hidden" name="status" value="${status}">
                        <div class="search-wrap">
                            <i class="fa-solid fa-magnifying-glass"></i>
                            <input type="search" name="q" value="<c:out value='${q}'/>" placeholder="Tìm biển số, mẫu xe, staff, nội dung...">
                        </div>
                        <c:if test="${not empty q}">
                            <a href="${pageContext.request.contextPath}/manager/maintenance?status=${status}" class="btn btn-outline btn-sm">Xóa tìm</a>
                        </c:if>
                    </form>
                </div>

                <c:choose>
                    <c:when test="${empty records}">
                        <div class="empty">
                            <i class="fa-solid fa-toolbox" style="font-size:32px; color:#cbd5e1; margin-bottom:12px;"></i>
                            <p style="margin:0;">Chưa có bản ghi báo cáo bảo dưỡng nào.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table class="tbl-report">
                            <thead>
                            <tr>
                                <th style="width:130px;">NGÀY BẢO DƯỠNG</th>
                                <th style="width:180px;">XE BẢO DƯỠNG</th>
                                <th style="width:190px;">STAFF BẢO DƯỠNG</th>
                                <th>HẠNG MỤC BẢO DƯỠNG</th>
                                <th style="width:180px; text-align:right;">CHI PHÍ &amp; PHÁT SINH</th>
                                <th style="width:200px;">TRẠNG THÁI &amp; THAO TÁC</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${records}" var="r" varStatus="rloop">
                                <c:set var="urgent" value="${fn:startsWith(r.MaintenanceType, 'Đột xuất')}"/>
                                <tr class="report-row" data-index="${rloop.index}">
                                    <!-- 1. NGÀY BẢO DƯỠNG -->
                                    <td>
                                        <strong style="color:#0f172a; font-size:14px;"><fmt:formatDate value="${r.ServiceDate}" pattern="dd/MM/yyyy"/></strong>
                                        <c:if test="${r.Overdue == 1}"><div class="overdue"><i class="fa-solid fa-triangle-exclamation"></i> Quá hạn</div></c:if>
                                        <div class="hint">Mã phiếu: #${r.MaintenanceId}</div>

                                    </td>

                                    <!-- 2. XE BẢO DƯỠNG -->
                                    <td>
                                        <span style="display:inline-block; background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:13px; letter-spacing:0.5px;">
                                            <c:out value="${r.LicensePlate}"/>
                                        </span>
                                        <div class="hint" style="font-weight:600; color:#334155; margin-top:3px;"><c:out value="${r.ModelName}"/></div>
                                        <div class="hint" style="font-size:11px;">ODO: <fmt:formatNumber value="${r.OdoAtService}"/> km</div>
                                        <button type="button" class="history-badge" onclick="openVehicleHistory('${r.VehicleId}')" title="Xem toàn bộ lịch sử bảo dưỡng của xe này">
                                            <i class="fa-solid fa-clock-rotate-left"></i> Lịch sử: <strong>${r.CompletedCount != null ? r.CompletedCount : 0} lần</strong>
                                        </button>
                                    </td>

                                    <!-- 3. TÊN STAFF BẢO DƯỠNG XE ĐÓ -->
                                    <td>
                                        <div style="display:flex; align-items:center; gap:8px;">
                                            <div style="width:30px; height:30px; border-radius:50%; background:#f1f5f9; color:#475569; font-size:13px; display:flex; align-items:center; justify-content:center; flex-shrink:0; border:1px solid #cbd5e1;">
                                                <i class="fa-solid fa-user-gear"></i>
                                            </div>
                                            <div>
                                                <strong style="color:#0f172a; font-size:13.5px;"><c:out value="${not empty r.StaffName ? r.StaffName : 'Lê Giao Ca Sáng (Staff 1)'}"/></strong>
                                                <div class="hint" style="font-size:11.5px; color:#64748b;">Nhân viên kỹ thuật bãi</div>
                                            </div>
                                        </div>
                                    </td>

                                    <!-- 4. HẠNG MỤC BẢO DƯỠNG -->
                                    <td>
                                        <span class="badge ${urgent ? 'badge-urgent' : 'badge-periodic'}">${urgent ? 'Đột xuất' : 'Định kỳ'}</span>
                                        <strong style="color:#1e293b; display:inline-block; margin-top:2px;">
                                            <c:out value="${fn:substringAfter(r.MaintenanceType, ': ') != '' ? fn:substringAfter(r.MaintenanceType, ': ') : r.MaintenanceType}"/>
                                        </strong>
                                        <div class="hint">Mốc bảo dưỡng kế tiếp: <strong><fmt:formatNumber value="${r.NextDueOdo}"/> km</strong></div>
                                    </td>

                                    <!-- 5. CHI PHÍ & CHI PHÍ PHÁT SINH NẾU CÓ -->
                                    <td style="text-align:right;">
                                        <c:choose>
                                            <c:when test="${r.Status == 'Completed'}">
                                                <div>
                                                    <span style="font-size:15px; font-weight:800; color:#059669;">
                                                        <fmt:formatNumber value="${r.Cost}" type="number" maxFractionDigits="0"/> đ
                                                    </span>
                                                    <c:choose>
                                                        <c:when test="${not empty r.ExtraCost and r.ExtraCost > 0}">
                                                            <div style="font-size:12px; color:#b45309; font-weight:700; margin-top:2px;">
                                                                <i class="fa-solid fa-circle-exclamation text-amber-600"></i> Phát sinh: +<fmt:formatNumber value="${r.ExtraCost}" type="number" maxFractionDigits="0"/> đ
                                                            </div>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div class="hint" style="font-size:11.5px; color:#64748b;">Phát sinh: 0 đ</div>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <div style="margin-top:6px;">
                                                        <c:choose>
                                                            <c:when test="${not empty r.InvoiceImageUrl}">
                                                                <button type="button" class="btn btn-sm btn-outline" style="padding:3px 9px; font-size:11.5px; color:#0369a1; border-color:#bae6fd; background:#f0f9ff; display:inline-flex; align-items:center; gap:5px;"
                                                                        onclick="viewInvoice('${pageContext.request.contextPath}/${r.InvoiceImageUrl}', '${r.LicensePlate}', '${r.ModelName}', '${fn:escapeXml(fn:substringAfter(r.MaintenanceType, ': ') != '' ? fn:substringAfter(r.MaintenanceType, ': ') : r.MaintenanceType)}', '<fmt:formatNumber value="${r.Cost}" type="number" maxFractionDigits="0"/> đ', '${not empty r.ExtraCost and r.ExtraCost > 0 ? r.ExtraCost : 0}', '${fn:escapeXml(r.Notes)}')">
                                                                    <i class="fa-solid fa-file-invoice-dollar text-sky-600"></i> Xem hóa đơn
                                                                </button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="hint" style="font-size:11px; color:#94a3b8;"><i class="fa-solid fa-file-excel"></i> Chưa đính kèm</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="hint" style="font-style:italic; color:#b45309;">Chờ nghiệm thu &amp; chốt chi phí</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>

                                    <!-- 6. TRẠNG THÁI & THAO TÁC -->
                                    <td>
                                        <div style="display:flex; flex-direction:column; gap:6px; align-items:flex-start;">
                                            <c:choose>
                                                <c:when test="${r.Status == 'InProgress'}">
                                                    <span class="badge badge-warning" style="background:#fffbeb; color:#b45309; border:1px solid #fde68a; font-weight:700;">
                                                        <i class="fa-solid fa-wrench mr-1"></i> Đang bảo dưỡng
                                                    </span>
                                                </c:when>
                                                <c:when test="${r.Status == 'Scheduled'}">
                                                    <span class="badge badge-info"><i class="fa-solid fa-calendar-check mr-1"></i> Đã lên lịch</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge badge-success"><i class="fa-solid fa-circle-check mr-1"></i> Đã hoàn tất</span>
                                                </c:otherwise>
                                            </c:choose>
                                            <button type="button" class="btn btn-sm btn-outline" onclick="openVehicleHistory('${r.VehicleId}')" title="Xem lịch sử bảo dưỡng xe này">
                                                <i class="fa-solid fa-clock-rotate-left"></i> Lịch sử
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>

                        <!-- Thanh phân trang đúng 5 hàng / trang cho Bảng Báo Cáo Bảo Dưỡng -->
                        <div class="pagination-bar" style="border-top:1px solid #e2e8f0; margin-top:16px;">
                            <span style="font-size:12.5px; color:#64748b; font-weight:600;">
                                Hiển thị dòng <strong id="report-range">1 - 5</strong> / tổng số <strong>${fn:length(records)}</strong> bản ghi báo cáo
                            </span>
                            <div style="display:flex; gap:6px; align-items:center;">
                                <button type="button" class="btn btn-sm btn-outline" id="report-prev" onclick="changeReportPage(-1)">
                                    <i class="fa-solid fa-chevron-left"></i> Trước
                                </button>
                                <div id="report-page-buttons" style="display:flex; gap:4px;"></div>
                                <button type="button" class="btn btn-sm btn-outline" id="report-next" onclick="changeReportPage(1)">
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

<!-- Modal tạo lịch -->
<div id="createModal" class="modal-overlay" onclick="if(event.target===this)closeModal('createModal')">
    <div class="modal-dialog" role="dialog" aria-labelledby="createTitle" style="width:620px;">
        <div class="modal-header">
            <h2 id="createTitle" class="modal-title"><i class="fa-solid fa-screwdriver-wrench"></i> Tạo lịch bảo dưỡng</h2>
            <button type="button" class="modal-close-btn" onclick="closeModal('createModal')">&times;</button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/manager/maintenance">
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="create">
            <input type="hidden" name="f_status" value="${status}"><input type="hidden" name="f_q" value="<c:out value='${q}'/>">
            <div class="form-grid">
                <div class="full">
                    <label class="field" for="new-vehicle">Xe</label>
                    <select id="new-vehicle" class="form-control" name="vehicleId" required onchange="onVehicleSelectChange(this)">
                        <option value="">-- Chọn xe --</option>
                        <c:forEach items="${vehicles}" var="v">
                            <option value="${v.VehicleId}"
                                    data-plate="<c:out value='${v.LicensePlate}'/>"
                                    data-model="<c:out value='${v.ModelName}'/>"
                                    data-odo="${v.CurrentOdo}"
                                    data-count="${v.CompletedCount != null ? v.CompletedCount : 0}"
                                    data-last-date="<fmt:formatDate value='${v.LastServiceDate}' pattern='dd/MM/yyyy'/>"
                                    data-insp-date="<fmt:formatDate value='${v.InspectionDate}' pattern='yyyy-MM-dd'/>"
                                    data-insp-date-fmt="<fmt:formatDate value='${v.InspectionDate}' pattern='dd/MM/yyyy'/>"
                                    data-insp-days="${v.RemainingInspectionDays}">
                                <c:out value="${v.LicensePlate}"/> · <c:out value="${v.ModelName}"/> · <fmt:formatNumber value="${v.CurrentOdo}"/> km · <c:out value="${v.VehicleStatus}"/>
                            </option>
                        </c:forEach>
                    </select>
                    <div id="vehicle-quick-info" style="display:none; margin-top:8px; padding:10px 12px; background:#f8fafc; border-radius:8px; border:1px solid #e2e8f0; font-size:12px; line-height:1.5;">
                        <div style="font-weight:600; color:#1e293b;" id="vq-title"></div>
                        <div id="vq-desc" style="color:#475569; margin-top:2px;"></div>
                    </div>
                </div>
                <div class="full">
                    <label class="field">Loại bảo dưỡng</label>
                    <div class="segmented">
                        <label><input id="cat-periodic" type="radio" name="category" value="Định kỳ" checked onchange="toggleCategory()">
                            <span><strong>Định kỳ</strong><small>Lên lịch theo ngày và chu kỳ ODO</small></span></label>
                        <label><input id="cat-urgent" type="radio" name="category" value="Đột xuất" onchange="toggleCategory()">
                            <span><strong>Đột xuất</strong><small>Sự cố/hỏng hóc – xe vào xưởng ngay</small></span></label>
                    </div>
                </div>
                <div class="full">
                    <label class="field" for="new-description">Nội dung</label>
                    <input id="new-description" class="form-control" name="description" required minlength="3" maxlength="80"
                           placeholder="VD: Thay dầu, lọc gió, kiểm tra phanh">
                </div>
                <div class="periodic-only">
                    <label class="field" for="new-date">Ngày dự kiến</label>
                    <input id="new-date" class="form-control" type="date" name="plannedDate" min="${today}" value="${today}" required>
                </div>
                <div class="periodic-only">
                    <label class="field" for="new-interval">Chu kỳ ODO</label>
                    <select id="new-interval" class="form-control" name="intervalKm" required>
                        <option value="5000">Mỗi 5.000 km</option>
                        <option value="10000" selected>Mỗi 10.000 km</option>
                        <option value="15000">Mỗi 15.000 km</option>
                        <option value="20000">Mỗi 20.000 km</option>
                    </select>
                </div>
                <div class="full urgent-only hint" style="display:none;">
                    <i class="fa-solid fa-triangle-exclamation" style="color:#b45309;"></i>
                    Xe sẽ chuyển ngay sang trạng thái <strong>Maintenance</strong>. Không áp dụng cho xe đang được thuê hoặc giữ chỗ (BR-64).
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('createModal')">Hủy</button>
                <button id="btn-create-maintenance" type="submit" class="btn btn-primary"><i class="fa-solid fa-check"></i> Lưu</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Lịch sử bảo dưỡng xe -->
<div id="historyModal" class="modal-overlay" onclick="if(event.target===this)closeModal('historyModal')">
    <div class="modal-dialog" role="dialog" aria-labelledby="historyTitle" style="width:840px; max-width:95vw;">
        <div class="modal-header">
            <h2 id="historyTitle" class="modal-title"><i class="fa-solid fa-clock-rotate-left"></i> Lịch sử bảo dưỡng xe</h2>
            <button type="button" class="modal-close-btn" onclick="closeModal('historyModal')">&times;</button>
        </div>
        <div class="modal-body" style="padding: 20px;">
            <div id="historyLoading" style="text-align:center; padding:36px; color:#64748b;">
                <i class="fa-solid fa-spinner fa-spin fa-2x"></i>
                <p style="margin-top:10px; font-size:14px;">Đang tải lịch sử bảo dưỡng của xe...</p>
            </div>

            <div id="historyContent" style="display:none;">
                <div style="display:grid; grid-template-columns: repeat(4, 1fr); gap:12px; margin-bottom:16px;">
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:12px; text-align:center;">
                        <span style="font-size:11px; text-transform:uppercase; color:#64748b; font-weight:600;">Số lần đã bảo dưỡng</span>
                        <div id="hist-total-count" style="font-size:22px; font-weight:700; color:#0f172a; margin-top:4px;">0</div>
                        <span style="font-size:11px; color:#64748b;">lần hoàn tất</span>
                    </div>
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:12px; text-align:center;">
                        <span style="font-size:11px; text-transform:uppercase; color:#64748b; font-weight:600;">Lần gần nhất</span>
                        <div id="hist-last-date" style="font-size:15px; font-weight:700; color:#0f172a; margin-top:6px;">—</div>
                        <span id="hist-last-odo" style="font-size:11px; color:#64748b;"></span>
                    </div>
                    <div style="background:#eff6ff; border:1px solid #bfdbfe; border-radius:8px; padding:12px; text-align:center;">
                        <span style="font-size:11px; text-transform:uppercase; color:#1e40af; font-weight:600;">Hạn đăng kiểm xe</span>
                        <div id="hist-insp-date" style="font-size:15px; font-weight:700; color:#2563eb; margin-top:6px;">—</div>
                        <span id="hist-insp-days" style="font-size:11px; color:#1e40af; font-weight:600;"></span>
                    </div>
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:12px; text-align:center;">
                        <span style="font-size:11px; text-transform:uppercase; color:#64748b; font-weight:600;">Tổng chi phí</span>
                        <div id="hist-total-cost" style="font-size:16px; font-weight:700; color:#0f172a; margin-top:6px;">0đ</div>
                        <span style="font-size:11px; color:#64748b;">tích lũy</span>
                    </div>
                </div>

                <div style="background:#eff6ff; border-left:4px solid #3b82f6; padding:10px 14px; border-radius:4px; font-size:12px; color:#1e40af; margin-bottom:14px; display:flex; align-items:center; gap:8px;">
                    <i class="fa-solid fa-circle-info"></i>
                    <span>Xe được bảo dưỡng định kỳ mỗi <strong>10.000 km</strong> và đăng kiểm định kỳ theo tem chứng nhận an toàn kỹ thuật phương tiện.</span>
                </div>

                <div style="max-height:300px; overflow-y:auto; border:1px solid #e2e8f0; border-radius:8px;">
                    <table style="width:100%; border-collapse:collapse; font-size:13px; margin:0;">
                        <thead style="background:#f8fafc; position:sticky; top:0; z-index:1;">
                            <tr style="border-bottom:1px solid #e2e8f0; text-align:left;">
                                <th style="padding:10px 12px;">Lần</th>
                                <th style="padding:10px 12px;">Ngày làm</th>
                                <th style="padding:10px 12px;">Nội dung bảo dưỡng</th>
                                <th style="padding:10px 12px;">ODO</th>
                                <th style="padding:10px 12px;">Mốc kế tiếp</th>
                                <th style="padding:10px 12px;">Chi phí</th>
                                <th style="padding:10px 12px;">Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody id="hist-table-body">
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        <div class="modal-footer" style="display:flex; justify-content:space-between; align-items:center;">
            <button id="btn-schedule-from-hist" type="button" class="btn btn-primary" onclick="scheduleFromHistory()">
                <i class="fa-regular fa-calendar-plus"></i> + Lên lịch cho xe này
            </button>
            <button type="button" class="btn btn-outline" onclick="closeModal('historyModal')">Đóng</button>
        </div>
    </div>
</div>

<!-- Modal Xem Hóa Đơn / Chứng từ Gara cho Manager -->
<div id="modal-invoice-viewer" style="display:none; position:fixed; inset:0; background:rgba(15,23,42,0.7); z-index:9999; align-items:center; justify-content:center; padding:16px;">
    <div style="background:#fff; border-radius:14px; width:100%; max-width:640px; max-height:92vh; display:flex; flex-direction:column; overflow:hidden; box-shadow:0 20px 25px -5px rgba(0,0,0,0.25);">
        <div style="padding:16px 20px; border-bottom:1px solid #e2e8f0; display:flex; justify-content:space-between; align-items:center; background:#f8fafc;">
            <div>
                <h3 style="margin:0; font-size:16px; font-weight:800; color:#0f172a; display:flex; align-items:center; gap:8px;">
                    <i class="fa-solid fa-receipt text-blue-600"></i> Hóa đơn &amp; Chứng từ thanh toán Gara
                </h3>
                <div id="inv-modal-subtitle" style="font-size:12px; color:#64748b; margin-top:3px;">Xe: —</div>
            </div>
            <button type="button" onclick="closeInvoiceModal()" style="border:none; background:transparent; font-size:22px; color:#64748b; cursor:pointer; padding:2px 8px; border-radius:6px;">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>
        <div style="padding:18px 20px; overflow-y:auto; text-align:center; background:#f8fafc;">
            <div style="background:#ffffff; border:1px solid #e2e8f0; border-radius:10px; padding:10px; display:inline-block; max-width:100%;">
                <img id="inv-modal-img" src="" alt="Hóa đơn thanh toán gara" style="max-width:100%; max-height:50vh; border-radius:6px; object-fit:contain; display:block; margin:0 auto;">
            </div>

            <div id="inv-modal-note-box" style="margin-top:14px; padding:12px 16px; background:#ffffff; border-radius:8px; border:1px solid #e2e8f0; text-align:left; font-size:13px;">
                <div style="font-weight:700; color:#0f172a; display:flex; align-items:center; gap:6px;">
                    <i class="fa-solid fa-pen-to-square text-amber-600"></i> Ghi chú phụ tùng / Hóa đơn gara:
                </div>
                <div id="inv-modal-note" style="color:#334155; margin-top:4px; line-height:1.5;"></div>
            </div>
        </div>
        <div style="padding:14px 20px; border-top:1px solid #e2e8f0; display:flex; justify-content:space-between; align-items:center; background:#ffffff; flex-wrap:wrap; gap:10px;">
            <div>
                <span style="font-size:13px; color:#64748b; font-weight:600;">Chi phí bảo dưỡng:</span>
                <span id="inv-modal-cost" style="color:#059669; font-size:16px; font-weight:800; margin-left:6px;">0 đ</span>
            </div>
            <div style="display:flex; gap:8px;">
                <a id="inv-modal-open-link" href="#" target="_blank" class="btn btn-sm btn-outline" style="text-decoration:none;">
                    <i class="fa-solid fa-up-right-from-square"></i> Mở ảnh gốc
                </a>
                <button type="button" class="btn btn-sm btn-primary" onclick="closeInvoiceModal()">Đóng</button>
            </div>
        </div>
    </div>
</div>

<script>
    var DEFAULT_INTERVAL = parseInt('${defaultInterval}', 10) || 10000;
    var currentHistVehicleId = null;
    var currentHistNext6m = null;
    var TODAY_STR = '${today}';

    function openModal(id) {
        var el = document.getElementById(id);
        if (el) el.style.display = 'flex';
    }
    function closeModal(id) {
        var el = document.getElementById(id);
        if (el) el.style.display = 'none';
    }

    function openCreate(vehicleId, suggestedDate, incidentReason) {
        var sel = document.getElementById('new-vehicle');
        if (sel) {
            sel.value = vehicleId || '';
            onVehicleSelectChange(sel);
        }
        var catPeriodic = document.getElementById('cat-periodic');
        var catUrgent = document.getElementById('cat-urgent');
        var descInp = document.getElementById('new-description');
        if (incidentReason && incidentReason.trim() !== '') {
            if (catUrgent) catUrgent.checked = true;
            if (descInp) descInp.value = incidentReason.trim().substring(0, 80);
        } else {
            if (catPeriodic) catPeriodic.checked = true;
            if (descInp) descInp.value = '';
        }
        toggleCategory();
        if (suggestedDate) {
            var dateInp = document.getElementById('new-date');
            if (dateInp) {
                dateInp.value = (suggestedDate >= TODAY_STR) ? suggestedDate : TODAY_STR;
            }
        }
        openModal('createModal');
    }

    function onVehicleSelectChange(select) {
        if (!select) return;
        var opt = select.options[select.selectedIndex];
        var infoBox = document.getElementById('vehicle-quick-info');
        var titleEl = document.getElementById('vq-title');
        var descEl = document.getElementById('vq-desc');
        var dateInp = document.getElementById('new-date');

        if (!infoBox) return;
        if (!opt || !opt.value) {
            infoBox.style.display = 'none';
            if (dateInp && TODAY_STR) dateInp.value = TODAY_STR;
            return;
        }

        var count = parseInt(opt.getAttribute('data-count'), 10) || 0;
        var plate = opt.getAttribute('data-plate') || '';
        var model = opt.getAttribute('data-model') || '';
        var lastDate = opt.getAttribute('data-last-date') || '';
        var inspDateFmt = opt.getAttribute('data-insp-date-fmt') || '';
        var inspDays = opt.getAttribute('data-insp-days');
        var odo = parseInt(opt.getAttribute('data-odo'), 10) || 0;

        if (titleEl) titleEl.textContent = plate + ' · ' + model + ' (ODO hiện tại: ' + odo.toLocaleString('vi-VN') + ' km)';
        var msg = '';
        if (count > 0) {
            msg = 'Đã bảo dưỡng ' + count + ' lần. Lần gần nhất: ' + lastDate + '. ';
        } else {
            msg = 'Xe chưa có lịch sử bảo dưỡng trước đó. Chu kỳ bảo dưỡng cố định 10.000 km. ';
        }
        if (inspDateFmt) {
            msg += 'Hạn đăng kiểm: <strong>' + inspDateFmt + '</strong>';
            if (inspDays !== null && inspDays !== '') {
                var d = parseInt(inspDays, 10);
                if (d < 0) msg += ' (<span style="color:#b91c1c; font-weight:600;">Đã quá hạn đăng kiểm ' + Math.abs(d) + ' ngày</span>)';
                else if (d <= 30) msg += ' (<span style="color:#b45309; font-weight:600;">Cần đăng kiểm trong ' + d + ' ngày</span>)';
                else msg += ' (<span style="color:#15803d; font-weight:600;">Còn hạn ' + d + ' ngày</span>)';
            }
        }
        if (descEl) descEl.innerHTML = msg;
        infoBox.style.display = 'block';
    }

    function openVehicleHistory(vehicleId) {
        if (!vehicleId) return;
        currentHistVehicleId = vehicleId;
        currentHistNext6m = null;
        openModal('historyModal');
        document.getElementById('historyLoading').style.display = 'block';
        document.getElementById('historyContent').style.display = 'none';

        var url = '${pageContext.request.contextPath}/manager/maintenance?action=history&vehicleId=' + encodeURIComponent(vehicleId);
        fetch(url)
            .then(function(r) { return r.json(); })
            .then(function(res) {
                document.getElementById('historyLoading').style.display = 'none';
                if (!res.success) {
                    alert(res.message || 'Không thể tải lịch sử bảo dưỡng.');
                    closeModal('historyModal');
                    return;
                }

                var v = res.vehicle;
                document.getElementById('historyTitle').innerHTML = '<i class="fa-solid fa-clock-rotate-left"></i> Lịch sử bảo dưỡng — ' + escapeHtml(v.LicensePlate || '') + ' (' + escapeHtml(v.ModelName || '') + ')';
                document.getElementById('hist-total-count').textContent = v.CompletedCount || 0;

                var lastDateStr = v.LastServiceDate ? formatDate(v.LastServiceDate) : '—';
                document.getElementById('hist-last-date').textContent = lastDateStr;
                document.getElementById('hist-last-odo').textContent = v.LastOdoAtService ? ('tại ' + Number(v.LastOdoAtService).toLocaleString('vi-VN') + ' km') : '';

                var inspDateStr = v.InspectionDate ? formatDate(v.InspectionDate) : 'Chưa có';
                document.getElementById('hist-insp-date').textContent = inspDateStr;

                var remSpan = document.getElementById('hist-insp-days');
                if (v.RemainingInspectionDays !== undefined && v.RemainingInspectionDays !== null) {
                    var rd = parseInt(v.RemainingInspectionDays, 10);
                    if (rd < 0) remSpan.innerHTML = '<span style="color:#b91c1c;">Quá hạn ' + Math.abs(rd) + ' ngày</span>';
                    else if (rd <= 30) remSpan.innerHTML = '<span style="color:#b45309;">Hết hạn sau ' + rd + ' ngày</span>';
                    else remSpan.textContent = 'Còn ' + rd + ' ngày';
                } else {
                    remSpan.textContent = '';
                }

                var costNum = Number(v.TotalCost || 0);
                document.getElementById('hist-total-cost').textContent = costNum.toLocaleString('vi-VN') + 'đ';

                var tbody = document.getElementById('hist-table-body');
                tbody.innerHTML = '';
                var list = res.history || [];
                if (list.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:24px; color:#64748b;">Chưa có bản ghi bảo dưỡng nào cho xe này.</td></tr>';
                } else {
                    list.forEach(function(item, idx) {
                        var tr = document.createElement('tr');
                        tr.style.borderBottom = '1px solid #f1f5f9';
                        var isUrgent = item.MaintenanceType && item.MaintenanceType.indexOf('Đột xuất') === 0;
                        var badgeClass = isUrgent ? 'badge-urgent' : 'badge-periodic';
                        var badgeText = isUrgent ? 'Đột xuất' : 'Định kỳ';
                        var desc = item.MaintenanceType ? item.MaintenanceType.replace(/^(Định kỳ|Đột xuất):\s*/, '') : '';
                        var statusBadge = '';
                        if (item.Status === 'Completed') statusBadge = '<span class="badge badge-success">Hoàn tất</span>';
                        else if (item.Status === 'InProgress') statusBadge = '<span class="badge badge-warning">Đang bảo dưỡng</span>';
                        else statusBadge = '<span class="badge badge-info">Đã lên lịch</span>';

                        var costText = item.Status === 'Completed' ? (Number(item.Cost || 0).toLocaleString('vi-VN') + 'đ') : '—';
                        var nextInfo = '→ ' + Number(item.NextDueOdo || 0).toLocaleString('vi-VN') + ' km';

                        tr.innerHTML = '<td style="padding:10px 12px; font-weight:600; color:#64748b;">#' + (list.length - idx) + '</td>'
                                     + '<td style="padding:10px 12px; font-weight:600;">' + formatDate(item.ServiceDate) + '</td>'
                                     + '<td style="padding:10px 12px;"><span class="badge ' + badgeClass + '">' + badgeText + '</span> ' + escapeHtml(desc) + '</td>'
                                     + '<td style="padding:10px 12px;">' + Number(item.OdoAtService || 0).toLocaleString('vi-VN') + ' km</td>'
                                     + '<td style="padding:10px 12px;">' + nextInfo + '</td>'
                                     + '<td style="padding:10px 12px; font-weight:600;">' + costText + '</td>'
                                     + '<td style="padding:10px 12px;">' + statusBadge + '</td>';
                        tbody.appendChild(tr);
                    });
                }

                document.getElementById('historyContent').style.display = 'block';
            })
            .catch(function(err) {
                document.getElementById('historyLoading').style.display = 'none';
                alert('Lỗi kết nối khi tải lịch sử: ' + err);
                closeModal('historyModal');
            });
    }

    function scheduleFromHistory() {
        closeModal('historyModal');
        openCreate(currentHistVehicleId, currentHistNext6m);
    }

    function formatDate(dStr) {
        if (!dStr) return '';
        var parts = String(dStr).substring(0, 10).split('-');
        if (parts.length === 3) return parts[2] + '/' + parts[1] + '/' + parts[0];
        return dStr;
    }

    function escapeHtml(s) {
        if (!s) return '';
        return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }

    function toggleCategory() {
        var catUrgent = document.getElementById('cat-urgent');
        var urgent = catUrgent ? catUrgent.checked : false;
        document.querySelectorAll('.periodic-only').forEach(function (el) {
            el.style.display = urgent ? 'none' : '';
            el.querySelectorAll('input, select').forEach(function (f) { f.disabled = urgent; });
        });
        document.querySelectorAll('.urgent-only').forEach(function (el) {
            el.style.display = urgent ? '' : 'none';
        });
    }

    // 1. Phân trang 5 hàng / trang cho khối CẢNH BÁO XE CẦN BẢO DƯỠNG
    let currentDuePage = 1;
    const duePageSize = 5;
    const dueItems = Array.from(document.querySelectorAll('.due-item'));
    const totalDueItems = dueItems.length;
    const totalDuePages = Math.ceil(totalDueItems / duePageSize);

    function renderDuePage(page) {
        if (totalDueItems === 0) return;
        currentDuePage = Math.max(1, Math.min(page, totalDuePages));
        const start = (currentDuePage - 1) * duePageSize;
        const end = Math.min(start + duePageSize, totalDueItems);

        dueItems.forEach((item, idx) => {
            item.style.display = (idx >= start && idx < end) ? 'flex' : 'none';
        });

        const rangeEl = document.getElementById('due-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        const prevBtn = document.getElementById('due-prev');
        const nextBtn = document.getElementById('due-next');
        if (prevBtn) prevBtn.disabled = (currentDuePage === 1);
        if (nextBtn) nextBtn.disabled = (currentDuePage === totalDuePages);

        const btnsContainer = document.getElementById('due-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (let i = 1; i <= totalDuePages; i++) {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'btn btn-sm ' + (i === currentDuePage ? 'btn-primary' : 'btn-outline');
                btn.style.padding = '4px 10px';
                btn.style.minWidth = '32px';
                btn.textContent = i;
                btn.onclick = () => renderDuePage(i);
                btnsContainer.appendChild(btn);
            }
        }
    }

    function changeDuePage(delta) {
        renderDuePage(currentDuePage + delta);
    }

    // 2. Phân trang đúng 5 hàng / trang cho BẢNG BÁO CÁO BẢO DƯỠNG
    let currentReportPage = 1;
    const reportPageSize = 5;
    const reportRows = Array.from(document.querySelectorAll('.report-row'));
    const totalReportRows = reportRows.length;
    const totalReportPages = Math.ceil(totalReportRows / reportPageSize);

    function renderReportPage(page) {
        if (totalReportRows === 0) return;
        currentReportPage = Math.max(1, Math.min(page, totalReportPages));
        const start = (currentReportPage - 1) * reportPageSize;
        const end = Math.min(start + reportPageSize, totalReportRows);

        reportRows.forEach((row, idx) => {
            row.style.display = (idx >= start && idx < end) ? '' : 'none';
        });

        const rangeEl = document.getElementById('report-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        const prevBtn = document.getElementById('report-prev');
        const nextBtn = document.getElementById('report-next');
        if (prevBtn) prevBtn.disabled = (currentReportPage === 1);
        if (nextBtn) nextBtn.disabled = (currentReportPage === totalReportPages);

        const btnsContainer = document.getElementById('report-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (let i = 1; i <= totalReportPages; i++) {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'btn btn-sm ' + (i === currentReportPage ? 'btn-primary' : 'btn-outline');
                btn.style.padding = '4px 10px';
                btn.style.minWidth = '32px';
                btn.textContent = i;
                btn.onclick = () => renderReportPage(i);
                btnsContainer.appendChild(btn);
            }
        }
    }

    function changeReportPage(delta) {
        renderReportPage(currentReportPage + delta);
    }

    document.addEventListener('DOMContentLoaded', function() {
        if (totalDueItems > 0) renderDuePage(1);
        if (totalReportRows > 0) renderReportPage(1);
    });

    // 3. Xem hóa đơn và chứng từ thanh toán gara
    function viewInvoice(imageUrl, plate, model, item, cost, extraCost, notes) {
        document.getElementById('inv-modal-img').src = imageUrl;
        document.getElementById('inv-modal-open-link').href = imageUrl;
        document.getElementById('inv-modal-subtitle').textContent = 'Xe: ' + plate + ' (' + model + ') · ' + item;
        document.getElementById('inv-modal-cost').textContent = cost;
        const noteEl = document.getElementById('inv-modal-note');
        const noteBox = document.getElementById('inv-modal-note-box');
        if (notes && notes.trim() !== '') {
            noteEl.textContent = notes;
            noteBox.style.display = 'block';
        } else {
            noteBox.style.display = 'none';
        }
        const modal = document.getElementById('modal-invoice-viewer');
        modal.style.display = 'flex';
    }

    function closeInvoiceModal() {
        const modal = document.getElementById('modal-invoice-viewer');
        modal.style.display = 'none';
    }

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeModal('createModal');
            closeModal('historyModal');
            closeInvoiceModal();
        }
    });
</script>
</body>
</html>
