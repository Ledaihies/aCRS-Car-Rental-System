<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo &amp; Giám sát Đăng kiểm đội xe - Manager Portal</title>
    <meta name="description" content="Quản lý giám sát thời hạn đăng kiểm phương tiện, xe sắp đến hạn trước 30 ngày, xe quá hạn cấm lưu hành và chi phí kiểm định do Nhân viên thực hiện.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f8fafc; color: #0f172a; margin: 0; }
        .portal-layout { display: flex; min-height: 100vh; }
        .main-content { flex: 1; display: flex; flex-direction: column; min-width: 0; overflow-x: hidden; }
        .topbar { height: 64px; background: #fff; border-bottom: 1px solid #e2e8f0; display: flex; align-items: center; justify-content: space-between; padding: 0 32px; position: sticky; top: 0; z-index: 30; }
        .content-area { padding: 28px 32px 60px; max-width: 1400px; width: 100%; box-sizing: border-box; margin: 0 auto; }
        .page-head { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 24px; gap: 16px; flex-wrap: wrap; }
        .page-head h1 { font-size: 24px; font-weight: 800; color: #0f172a; margin: 0 0 6px; letter-spacing: -0.02em; }
        .page-head p { font-size: 14px; color: #64748b; margin: 0; }

        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 16px; margin-bottom: 24px; }
        .stat-card { background: #fff; border-radius: 12px; border: 1px solid #e2e8f0; padding: 18px 20px; display: flex; align-items: center; gap: 16px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .stat-card i { width: 48px; height: 48px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0; }
        .stat-card .val { font-size: 22px; font-weight: 800; display: block; line-height: 1.2; }
        .stat-card .lbl { font-size: 13px; font-weight: 600; color: #64748b; margin-top: 2px; }
        .stat-card .sub { font-size: 11.5px; color: #94a3b8; margin-top: 2px; }

        .due-box { background: #fff; border-radius: 12px; border: 1px solid #bfdbfe; padding: 20px 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .due-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; margin-bottom: 10px; gap: 16px; flex-wrap: wrap; }

        .panel-card { background: #fff; border-radius: 12px; border: 1px solid #e2e8f0; padding: 20px 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.04); }
        .panel-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; gap: 16px; flex-wrap: wrap; }
        .panel-title { font-size: 16px; font-weight: 800; color: #0f172a; margin: 0; display: flex; align-items: center; gap: 10px; }

        .table-responsive { width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; }
        .styled-table { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 13.5px; }
        .styled-table th { background: #f8fafc; color: #475569; font-weight: 700; text-transform: uppercase; font-size: 11.5px; letter-spacing: 0.05em; padding: 12px 16px; border-bottom: 1px solid #e2e8f0; text-align: left; }
        .styled-table td { padding: 14px 16px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        .styled-table tr:hover td { background: #f8fafc; }

        .badge-status { display: inline-flex; align-items: center; gap: 6px; padding: 3px 10px; border-radius: 6px; font-size: 12px; font-weight: 700; }
        .badge-valid { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }
        .badge-warning { background: #fffbeb; color: #92400e; border: 1px solid #fde68a; }
        .badge-danger { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }

        .btn { display: inline-flex; align-items: center; justify-content: center; gap: 6px; padding: 7px 14px; border-radius: 8px; font-weight: 600; font-size: 13px; text-decoration: none; cursor: pointer; border: 1px solid transparent; transition: all 0.15s; }
        .btn-sm { padding: 5px 10px; font-size: 12px; border-radius: 6px; }
        .btn-outline { background: #fff; border-color: #cbd5e1; color: #334155; }
        .btn-outline:hover { background: #f8fafc; border-color: #94a3b8; }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-primary:hover { background: #1d4ed8; }

        .filter-tabs { display: flex; gap: 8px; flex-wrap: wrap; }
        .filter-tab { padding: 6px 14px; border-radius: 8px; font-size: 13px; font-weight: 600; text-decoration: none; color: #64748b; background: #f1f5f9; transition: all 0.15s; display: inline-flex; align-items: center; gap: 6px; }
        .filter-tab.active { background: #0f172a; color: #fff; }

        .search-input-wrap { position: relative; width: 280px; }
        .search-input-wrap input { width: 100%; padding: 7px 12px 7px 34px; border-radius: 8px; border: 1px solid #cbd5e1; font-size: 13px; box-sizing: border-box; }
        .search-input-wrap i { position: absolute; left: 11px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 13px; }

        /* Modal */
        .modal { position: fixed; inset: 0; background: rgba(15, 23, 42, 0.6); display: flex; align-items: center; justify-content: center; z-index: 1000; padding: 20px; backdrop-filter: blur(2px); }
        .modal-card { background: #fff; border-radius: 14px; width: 100%; max-width: 820px; max-height: 90vh; display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 20px 25px -5px rgba(0,0,0,0.2); }
        .modal-header { padding: 16px 20px; border-bottom: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; }
        .modal-header h3 { margin: 0; font-size: 16px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
        .modal-body { padding: 20px; overflow-y: auto; flex: 1; }
        .modal-footer { padding: 14px 20px; border-top: 1px solid #e2e8f0; display: flex; justify-content: flex-end; gap: 10px; background: #f8fafc; }
        .btn-close { background: none; border: none; font-size: 22px; cursor: pointer; color: #64748b; }
        .btn-close:hover { color: #0f172a; }

        .pagination-bar { display: flex; justify-content: space-between; align-items: center; padding: 12px 0 0; margin-top: 12px; border-top: 1px solid #e2e8f0; flex-wrap: wrap; gap: 8px; }
    </style>
</head>
<body>
<div class="portal-layout">
    <c:set var="managerPage" value="inspections" scope="request"/>
    <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

    <main class="main-content">
        <header class="topbar">
            <div style="font-size:18px; font-weight:700; color:#0f172a; display:flex; align-items:center; gap:10px;">
                <i class="fa-solid fa-id-card text-blue-600"></i> Báo cáo &amp; Giám sát Đăng kiểm đội xe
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
                    <h1>Báo cáo &amp; Giám sát đăng kiểm đội xe</h1>
                    <p>Theo dõi thời hạn kiểm định kỹ thuật &amp; tem kiểm định của toàn bộ đội xe, giám sát xe sắp hết hạn trước 30 ngày và kiểm soát tiêu chuẩn an toàn lưu hành.</p>
                </div>
                <div style="display:flex; align-items:center; gap:8px; background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; padding:8px 14px; border-radius:8px; font-size:13px; font-weight:600;">
                    <i class="fa-solid fa-circle-info text-blue-600"></i> Cảnh báo trước 30 ngày &amp; Tự động khóa xe quá hạn
                </div>
            </div>

            <c:if test="${not empty error}">
                <div style="background:#fef2f2; border:1px solid #fecaca; color:#991b1b; padding:12px 16px; border-radius:8px; margin-bottom:20px; display:flex; align-items:center; gap:10px; font-size:13.5px;">
                    <i class="fa-solid fa-circle-exclamation"></i>
                    <div><c:out value="${error}"/></div>
                </div>
            </c:if>

            <!-- 4 THẺ KPI GIÁM SÁT ĐĂNG KIỂM & AN TOÀN LƯU HÀNH -->
            <div class="stats-grid">
                <div class="stat-card">
                    <i class="fa-solid fa-shield-halved" style="background:#ecfdf5; color:#059669;"></i>
                    <div>
                        <span class="val" style="color:#059669;">${empty summary ? 0 : summary['ValidCount']} xe</span>
                        <span class="lbl">Đủ chuẩn lưu thông an toàn</span>
                        <span class="sub">Hạn kiểm định còn &gt; 30 ngày</span>
                    </div>
                </div>
                <div class="stat-card">
                    <i class="fa-solid fa-clock" style="background:#fffbeb; color:#b45309;"></i>
                    <div>
                        <span class="val" style="color:#b45309;">${empty summary ? 0 : summary['DueSoonCount']} xe</span>
                        <span class="lbl">Sắp đến hạn đăng kiểm</span>
                        <span class="sub">Hết hạn trong vòng 30 ngày</span>
                    </div>
                </div>
                <div class="stat-card">
                    <i class="fa-solid fa-triangle-exclamation" style="background:#fef2f2; color:#b91c1c;"></i>
                    <div>
                        <span class="val" style="color:#b91c1c;">${empty summary ? 0 : summary['OverdueCount']} xe</span>
                        <span class="lbl">Quá hạn (Cấm lưu hành)</span>
                        <span class="sub">Đã khóa khỏi hệ thống cho thuê</span>
                    </div>
                </div>
                <div class="stat-card">
                    <i class="fa-solid fa-car-side" style="background:#eff6ff; color:#2563eb;"></i>
                    <div>
                        <span class="val" style="color:#2563eb;">${empty summary ? 0 : summary['TotalVehicles']} xe</span>
                        <span class="lbl">Tổng quy mô đội xe</span>
                        <span class="sub">Toàn bộ phương tiện theo dõi</span>
                    </div>
                </div>
            </div>

            <!-- SECTION 1: KHỐI CẢNH BÁO XE SẮP HẾT HẠN (<= 30 NGÀY) & QUÁ HẠN -->
            <c:if test="${not empty inspectionDue}">
                <section class="due-box" style="background:#eff6ff; border:1px solid #bfdbfe; margin-bottom:24px;" aria-labelledby="insp-alert-title">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; flex-wrap:wrap; gap:8px;">
                        <h2 id="insp-alert-title" style="font-size:15px; font-weight:800; color:#1e40af; margin:0; display:flex; gap:10px; align-items:center;">
                            <i class="fa-solid fa-bell text-blue-600"></i>
                            CẢNH BÁO: Xe sắp đến hạn đăng kiểm (Báo trước 30 ngày) &amp; Quá hạn kiểm định
                        </h2>
                        <span style="background:#2563eb; color:white; font-size:12px; font-weight:700; padding:2px 10px; border-radius:9999px;">
                            ${fn:length(inspectionDue)} xe cần Staff đưa đi đăng kiểm
                        </span>
                    </div>
                    <p style="font-size:12.5px; color:#1e40af; margin:0 0 12px; line-height:1.5;">
                        Nhân viên bãi (Staff) có trách nhiệm đưa các xe dưới đây đi kiểm định và tải ảnh biên lai / tem đăng kiểm mới lên hệ thống. Quản lý theo dõi tiến độ và kiểm tra hóa đơn.
                    </p>

                    <div id="insp-alert-items-container">
                        <c:forEach items="${inspectionDue}" var="insp" varStatus="iloop">
                            <div class="due-item mgr-alert-item" data-index="${iloop.index}" style="border-left: 4px solid ${insp.RemainingDays < 0 ? '#ef4444' : (insp.RemainingDays <= 7 ? '#f59e0b' : '#3b82f6')};">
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
                                    <div style="font-size:12.5px; color:#475569; margin-top:4px;">
                                        Hạn đăng kiểm: <strong><fmt:formatDate value="${insp.InspectionDate}" pattern="dd/MM/yyyy"/></strong>
                                        · ODO hiện tại: <strong><fmt:formatNumber value="${insp.CurrentOdo}"/> km</strong>
                                    </div>
                                </div>
                                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap; justify-content:flex-end;">
                                    <c:choose>
                                        <c:when test="${insp.RemainingDays < 0}">
                                            <span style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px; display:inline-flex; align-items:center; gap:4px;">
                                                <i class="fa-solid fa-triangle-exclamation"></i> ĐÃ QUÁ HẠN ${-insp.RemainingDays} NGÀY (Cấm lưu hành)
                                            </span>
                                        </c:when>
                                        <c:when test="${insp.RemainingDays == 0}">
                                            <span style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px; display:inline-flex; align-items:center; gap:4px;">
                                                <i class="fa-solid fa-triangle-exclamation"></i> HẾT HẠN HÔM NAY
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span style="background:#dbeafe; color:#1e40af; border:1px solid #bfdbfe; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px; display:inline-flex; align-items:center; gap:4px;">
                                                <i class="fa-solid fa-clock"></i> Sắp đến hạn: Còn ${insp.RemainingDays} ngày
                                            </span>
                                        </c:otherwise>
                                    </c:choose>

                                    <button type="button" class="btn btn-outline btn-sm" onclick="openVehicleHistory('${insp.VehicleId}')">
                                        <i class="fa-solid fa-clock-rotate-left"></i> Lịch sử xe
                                    </button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="pagination-bar" style="border-top:1px solid #bfdbfe;">
                        <span style="font-size:12.5px; color:#1e40af; font-weight:600;">
                            Đang hiển thị xe thứ <strong id="mgr-alert-range">1 - 5</strong> / tổng số <strong>${fn:length(inspectionDue)}</strong> xe cần đăng kiểm
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="mgr-alert-prev" onclick="changeMgrAlertPage(-1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="mgr-alert-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="mgr-alert-next" onclick="changeMgrAlertPage(1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </section>
            </c:if>

            <!-- SECTION 2: BẢNG THEO DÕI HẠN ĐĂNG KIỂM TOÀN BỘ ĐỘI XE -->
            <div class="panel-card">
                <div class="panel-header">
                    <div>
                        <h2 class="panel-title">
                            <i class="fa-solid fa-car-side text-blue-600"></i>
                            Danh sách theo dõi hạn kiểm định toàn bộ đội xe
                        </h2>
                        <span style="font-size:13px; color:#64748b; margin-top:2px; display:block;">
                            Hiển thị toàn bộ xe đang hoạt động cùng số ngày còn lại đến hạn kiểm định kỹ thuật &amp; tem an toàn.
                        </span>
                    </div>

                    <form method="get" action="${pageContext.request.contextPath}/manager/inspections" style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                        <input type="hidden" name="filter" value="${filter}">
                        <div class="search-input-wrap">
                            <i class="fa-solid fa-magnifying-glass"></i>
                            <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Tìm biển số, mẫu xe...">
                        </div>
                        <c:if test="${not empty q}">
                            <a href="${pageContext.request.contextPath}/manager/inspections?filter=${filter}" class="btn btn-outline btn-sm">Xóa tìm</a>
                        </c:if>
                    </form>
                </div>

                <!-- Tabs lọc tình trạng -->
                <div style="margin-bottom:16px;" class="filter-tabs">
                    <a href="${pageContext.request.contextPath}/manager/inspections?filter=all${not empty q ? '&q='.concat(q) : ''}"
                       class="filter-tab ${filter == 'all' ? 'active' : ''}">
                        Tất cả xe (${empty summary ? 0 : summary.TotalVehicles})
                    </a>
                    <a href="${pageContext.request.contextPath}/manager/inspections?filter=dueSoon${not empty q ? '&q='.concat(q) : ''}"
                       class="filter-tab ${filter == 'dueSoon' ? 'active' : ''}" style="${filter == 'dueSoon' ? '' : 'color:#b45309;'}">
                        <i class="fa-solid fa-clock"></i> Sắp đến hạn ≤ 30 ngày (${empty summary ? 0 : summary.DueSoonCount})
                    </a>
                    <a href="${pageContext.request.contextPath}/manager/inspections?filter=overdue${not empty q ? '&q='.concat(q) : ''}"
                       class="filter-tab ${filter == 'overdue' ? 'active' : ''}" style="${filter == 'overdue' ? '' : 'color:#b91c1c;'}">
                        <i class="fa-solid fa-triangle-exclamation"></i> Quá hạn (${empty summary ? 0 : summary.OverdueCount})
                    </a>
                    <a href="${pageContext.request.contextPath}/manager/inspections?filter=valid${not empty q ? '&q='.concat(q) : ''}"
                       class="filter-tab ${filter == 'valid' ? 'active' : ''}" style="${filter == 'valid' ? '' : 'color:#059669;'}">
                        <i class="fa-solid fa-shield-halved"></i> Đủ chuẩn an toàn (${empty summary ? 0 : summary.ValidCount})
                    </a>
                </div>

                <!-- Bảng danh sách xe -->
                <div class="table-responsive">
                    <table class="styled-table" id="fleet-table">
                        <thead>
                        <tr>
                            <th>Xe &amp; Mẫu xe</th>
                            <th>Vị trí bãi &amp; ODO</th>
                            <th>Hạn đăng kiểm</th>
                            <th>Thời gian còn lại</th>
                            <th>Lần kiểm định gần nhất</th>
                            <th style="text-align:right;">Thao tác</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:choose>
                            <c:when test="${empty fleetInspections}">
                                <tr>
                                    <td colspan="6" style="text-align:center; padding:36px; color:#64748b;">
                                        <i class="fa-solid fa-circle-info" style="font-size:24px; color:#94a3b8; margin-bottom:8px; display:block;"></i>
                                        Không tìm thấy phương tiện nào phù hợp với điều kiện lọc.
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${fleetInspections}" var="v" varStatus="vloop">
                                    <tr class="fleet-row" data-index="${vloop.index}">
                                        <td>
                                            <div style="display:flex; align-items:center; gap:8px;">
                                                <span style="display:inline-block; background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:12.5px;">
                                                    <c:out value="${v.LicensePlate}"/>
                                                </span>
                                                <strong style="color:#0f172a; font-size:13.5px;"><c:out value="${v.ModelName}"/></strong>
                                            </div>
                                        </td>
                                        <td>
                                            <div style="font-size:13px; color:#334155;">
                                                <c:choose>
                                                    <c:when test="${not empty v.ParkingLocation}">
                                                        <i class="fa-solid fa-location-dot text-slate-400"></i> <c:out value="${v.ParkingLocation}"/>
                                                    </c:when>
                                                    <c:otherwise><span style="color:#94a3b8;">Chưa xếp chỗ</span></c:otherwise>
                                                </c:choose>
                                            </div>
                                            <div style="font-size:12px; color:#64748b; margin-top:2px;">
                                                ODO: <strong><fmt:formatNumber value="${v.CurrentOdo}"/> km</strong>
                                            </div>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty v.InspectionDate}">
                                                    <strong style="color:#0f172a; font-size:13.5px;">
                                                        <fmt:formatDate value="${v.InspectionDate}" pattern="dd/MM/yyyy"/>
                                                    </strong>
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="color:#94a3b8; font-style:italic;">Chưa cập nhật</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${empty v.InspectionDate}">
                                                    <span class="badge-status badge-warning"><i class="fa-solid fa-question"></i> Chưa có dữ liệu</span>
                                                </c:when>
                                                <c:when test="${v.RemainingDays < 0}">
                                                    <span class="badge-status badge-danger">
                                                        <i class="fa-solid fa-triangle-exclamation"></i> Quá hạn ${-v.RemainingDays} ngày (Cấm thuê)
                                                    </span>
                                                </c:when>
                                                <c:when test="${v.RemainingDays == 0}">
                                                    <span class="badge-status badge-danger">
                                                        <i class="fa-solid fa-triangle-exclamation"></i> Hết hạn hôm nay
                                                    </span>
                                                </c:when>
                                                <c:when test="${v.RemainingDays <= 30}">
                                                    <span class="badge-status badge-warning">
                                                        <i class="fa-solid fa-clock"></i> Còn ${v.RemainingDays} ngày
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge-status badge-valid">
                                                        <i class="fa-solid fa-circle-check"></i> Còn ${v.RemainingDays} ngày
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty v.LastInspectionDate}">
                                                    <div style="font-size:13px; color:#0f172a; font-weight:600;">
                                                        <fmt:formatDate value="${v.LastInspectionDate}" pattern="dd/MM/yyyy"/>
                                                    </div>
                                                    <div style="font-size:12px; color:#2563eb; font-weight:600; margin-top:1px;">
                                                        <fmt:formatNumber value="${v.LastInspectionCost}" type="number" maxFractionDigits="0"/> đ
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="color:#94a3b8; font-size:12.5px;">Chưa có lịch sử</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="text-align:right;">
                                            <button type="button" class="btn btn-outline btn-sm" onclick="openVehicleHistory('${v.VehicleId}')">
                                                <i class="fa-solid fa-clock-rotate-left"></i> Lịch sử xe
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                        </tbody>
                    </table>
                </div>

                <c:if test="${not empty fleetInspections and fn:length(fleetInspections) > 10}">
                    <div class="pagination-bar">
                        <span style="font-size:12.5px; color:#64748b; font-weight:600;">
                            Đang hiển thị xe <strong id="fleet-page-range">1 - 10</strong> / tổng số <strong>${fn:length(fleetInspections)}</strong> xe
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="fleet-page-prev" onclick="changeFleetPage(-1)">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="fleet-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="fleet-page-next" onclick="changeFleetPage(1)">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </c:if>
            </div>

            <!-- SECTION 3: BÁO CÁO CÁC ĐỢT ĐĂNG KIỂM & BIÊN LAI / HÓA ĐƠN DO NHÂN VIÊN THỰC HIỆN -->
            <div class="panel-card">
                <div class="panel-header">
                    <div>
                        <h2 class="panel-title">
                            <i class="fa-solid fa-receipt text-blue-600"></i>
                            Báo cáo các đợt kiểm định &amp; Hóa đơn do Nhân viên thực hiện
                        </h2>
                        <span style="font-size:13px; color:#64748b; margin-top:2px; display:block;">
                            Lưu vết chi phí, trạm đăng kiểm và ảnh chụp hóa đơn / tem kiểm định do Staff cập nhật sau khi đưa xe đi kiểm định tại trung tâm.
                        </span>
                    </div>
                    <span style="font-size:13px; font-weight:700; color:#334155; background:#f1f5f9; padding:4px 12px; border-radius:6px;">
                        ${fn:length(inspectionRecords)} đợt kiểm định đã hoàn tất
                    </span>
                </div>

                <div class="table-responsive">
                    <table class="styled-table" id="records-table">
                        <thead>
                        <tr>
                            <th>Ngày thực hiện</th>
                            <th>Xe kiểm định</th>
                            <th>Nhân viên thực hiện</th>
                            <th>Chi phí đăng kiểm</th>
                            <th>Trạm đăng kiểm &amp; Ghi chú</th>
                            <th>Hóa đơn / Tem</th>
                            <th style="text-align:right;">Chi tiết</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:choose>
                            <c:when test="${empty inspectionRecords}">
                                <tr>
                                    <td colspan="7" style="text-align:center; padding:36px; color:#64748b;">
                                        <i class="fa-solid fa-file-invoice" style="font-size:24px; color:#94a3b8; margin-bottom:8px; display:block;"></i>
                                        Chưa có biên lai đăng kiểm nào được nhân viên tải lên.
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${inspectionRecords}" var="rec" varStatus="rloop">
                                    <tr class="rec-row" data-index="${rloop.index}">
                                        <td>
                                            <strong style="color:#0f172a; font-size:13.5px;">
                                                <fmt:formatDate value="${rec.ServiceDate}" pattern="dd/MM/yyyy"/>
                                            </strong>
                                            <div style="font-size:11.5px; color:#64748b; margin-top:2px;">Mã phiếu: #${rec.MaintenanceId}</div>
                                        </td>
                                        <td>
                                            <div style="display:flex; align-items:center; gap:8px;">
                                                <span style="background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:12.5px;">
                                                    <c:out value="${rec.LicensePlate}"/>
                                                </span>
                                                <strong style="color:#0f172a;"><c:out value="${rec.ModelName}"/></strong>
                                            </div>
                                            <div style="font-size:12px; color:#64748b; margin-top:2px;">
                                                ODO lúc làm: <fmt:formatNumber value="${rec.OdoAtService}"/> km
                                            </div>
                                        </td>
                                        <td>
                                            <div style="display:flex; align-items:center; gap:8px;">
                                                <div style="width:28px; height:28px; border-radius:50%; background:#e2e8f0; color:#334155; display:flex; align-items:center; justify-content:center; font-size:12px; font-weight:700;">
                                                    <i class="fa-solid fa-user"></i>
                                                </div>
                                                <div>
                                                    <div style="font-weight:600; color:#0f172a; font-size:13px;">
                                                        <c:out value="${empty rec.StaffName ? 'Nhân viên kỹ thuật' : rec.StaffName}"/>
                                                    </div>
                                                    <div style="font-size:11.5px; color:#64748b;">Nhân viên bãi</div>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <strong style="color:#2563eb; font-size:14px;">
                                                <fmt:formatNumber value="${rec.Cost}" type="number" maxFractionDigits="0"/> đ
                                            </strong>
                                            <div style="font-size:11.5px; color:#059669; font-weight:600; margin-top:2px;">
                                                <i class="fa-solid fa-circle-check"></i> Đã quyết toán
                                            </div>
                                        </td>
                                        <td>
                                            <div style="max-width:280px; font-size:12.5px; color:#334155; line-height:1.4;">
                                                <c:out value="${empty rec.Notes ? 'Hoàn tất đăng kiểm định kỳ theo quy chuẩn.' : rec.Notes}"/>
                                            </div>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty rec.InvoiceImageUrl}">
                                                    <button type="button" class="btn btn-outline btn-sm"
                                                            onclick="openInvoiceModal('${pageContext.request.contextPath}${rec.InvoiceImageUrl}', '${rec.LicensePlate} - ${rec.ModelName}')"
                                                            style="color:#2563eb; border-color:#93c5fd; background:#eff6ff;">
                                                        <i class="fa-solid fa-receipt"></i> Xem hóa đơn
                                                    </button>
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="font-size:12px; color:#94a3b8; font-style:italic;">Chưa đính kèm ảnh</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="text-align:right;">
                                            <button type="button" class="btn btn-outline btn-sm" onclick="openVehicleHistory('${rec.VehicleId}')">
                                                <i class="fa-solid fa-clock-rotate-left"></i> Lịch sử
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                        </tbody>
                    </table>
                </div>

                <c:if test="${not empty inspectionRecords and fn:length(inspectionRecords) > 10}">
                    <div class="pagination-bar">
                        <span style="font-size:12.5px; color:#64748b; font-weight:600;">
                            Đang hiển thị bản ghi <strong id="rec-page-range">1 - 10</strong> / tổng số <strong>${fn:length(inspectionRecords)}</strong>
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="rec-page-prev" onclick="changeRecPage(-1)">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="rec-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="rec-page-next" onclick="changeRecPage(1)">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </c:if>
            </div>
        </div>
    </main>
</div>

<!-- Modal Xem ảnh Hóa đơn / Biên lai đăng kiểm -->
<div id="modal-invoice-viewer" class="modal" role="dialog" style="display:none;" onclick="if(event.target===this)closeInvoiceModal()">
    <div class="modal-card" style="max-width:680px;">
        <div class="modal-header">
            <h3><i class="fa-solid fa-file-invoice-dollar text-blue-600"></i> Hóa đơn &amp; Tem đăng kiểm: <span id="m-invoice-title"></span></h3>
            <button type="button" class="btn-close" onclick="closeInvoiceModal()">&times;</button>
        </div>
        <div class="modal-body" style="text-align:center; padding:16px; background:#0f172a;">
            <img id="m-invoice-img" src="" alt="Hóa đơn đăng kiểm" style="max-width:100%; max-height:75vh; border-radius:6px; object-fit:contain; box-shadow:0 4px 6px rgba(0,0,0,0.3);">
        </div>
        <div class="modal-footer">
            <button type="button" class="btn btn-outline" onclick="closeInvoiceModal()">Đóng</button>
        </div>
    </div>
</div>

<!-- Modal Lịch sử bảo dưỡng & Đăng kiểm của xe -->
<div id="historyModal" class="modal" role="dialog" style="display:none;" onclick="if(event.target===this)closeModal('historyModal')">
    <div class="modal-card" style="max-width:920px;">
        <div class="modal-header">
            <h3><i class="fa-solid fa-clock-rotate-left text-blue-600"></i> Lịch sử bảo dưỡng &amp; Đăng kiểm xe: <span id="hist-vehicle-title" style="color:#2563eb;"></span></h3>
            <button type="button" class="btn-close" onclick="closeModal('historyModal')">&times;</button>
        </div>
        <div class="modal-body">
            <!-- Thống kê xe -->
            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:12px; margin-bottom:20px; background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:14px 18px;">
                <div>
                    <span style="font-size:12px; color:#64748b; display:block;">Hạn đăng kiểm hiện tại</span>
                    <strong id="hist-insp-date" style="font-size:15px; color:#0f172a;">--</strong>
                    <div id="hist-insp-days" style="font-size:12px; margin-top:2px;"></div>
                </div>
                <div>
                    <span style="font-size:12px; color:#64748b; display:block;">Số lần đã bảo dưỡng</span>
                    <strong id="hist-completed-count" style="font-size:15px; color:#0f172a;">0</strong> lượt
                </div>
                <div>
                    <span style="font-size:12px; color:#64748b; display:block;">Tổng chi phí kỹ thuật</span>
                    <strong id="hist-total-cost" style="font-size:15px; color:#2563eb;">0 đ</strong>
                </div>
                <div>
                    <span style="font-size:12px; color:#64748b; display:block;">Lần bảo dưỡng gần nhất</span>
                    <strong id="hist-last-date" style="font-size:14px; color:#0f172a;">--</strong>
                    <div id="hist-last-odo" style="font-size:12px; color:#64748b;"></div>
                </div>
            </div>

            <div style="font-size:14px; font-weight:700; color:#0f172a; margin-bottom:10px; display:flex; align-items:center; gap:8px;">
                <i class="fa-solid fa-list-check text-blue-600"></i> Danh sách tất cả các đợt bảo dưỡng &amp; đăng kiểm
            </div>

            <div class="table-responsive">
                <table class="styled-table" style="font-size:13px;">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Ngày</th>
                        <th>Hạng mục công việc</th>
                        <th>ODO</th>
                        <th>Chi phí</th>
                        <th>Mốc kế tiếp</th>
                        <th>Trạng thái</th>
                    </tr>
                    </thead>
                    <tbody id="hist-tbody">
                    <tr><td colspan="7" style="text-align:center; padding:20px; color:#64748b;">Đang tải...</td></tr>
                    </tbody>
                </table>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" class="btn btn-outline" onclick="closeModal('historyModal')">Đóng</button>
        </div>
    </div>
</div>

<script>
    function closeModal(id) {
        var m = document.getElementById(id);
        if (m) m.style.display = 'none';
    }

    function openInvoiceModal(imageUrl, title) {
        var modal = document.getElementById('modal-invoice-viewer');
        var img = document.getElementById('m-invoice-img');
        var titleElem = document.getElementById('m-invoice-title');
        if (modal && img) {
            img.src = imageUrl;
            if (titleElem) titleElem.textContent = title || '';
            modal.style.display = 'flex';
        }
    }

    function closeInvoiceModal() {
        var modal = document.getElementById('modal-invoice-viewer');
        if (modal) modal.style.display = 'none';
    }

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeModal('historyModal');
            closeInvoiceModal();
        }
    });

    function formatDate(dStr) {
        if (!dStr) return '—';
        var s = String(dStr).substring(0, 10);
        var p = s.split('-');
        return (p.length === 3) ? (p[2] + '/' + p[1] + '/' + p[0]) : dStr;
    }

    function openVehicleHistory(vehicleId) {
        var modal = document.getElementById('historyModal');
        var tbody = document.getElementById('hist-tbody');
        tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:20px; color:#64748b;">Đang tải dữ liệu...</td></tr>';
        modal.style.display = 'flex';

        fetch('${pageContext.request.contextPath}/manager/inspections?action=history&vehicleId=' + vehicleId)
            .then(function(res) { return res.json(); })
            .then(function(data) {
                if (!data.success) {
                    tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:20px; color:#ef4444;">' + (data.message || 'Lỗi tải dữ liệu') + '</td></tr>';
                    return;
                }
                var v = data.vehicle;
                document.getElementById('hist-vehicle-title').textContent = v.LicensePlate + ' - ' + v.ModelName;
                document.getElementById('hist-completed-count').textContent = v.CompletedCount || 0;
                document.getElementById('hist-total-cost').textContent = Number(v.TotalCost || 0).toLocaleString('vi-VN') + ' đ';

                var inspDateStr = v.InspectionDate ? formatDate(v.InspectionDate) : 'Chưa có';
                document.getElementById('hist-insp-date').textContent = inspDateStr;

                var remSpan = document.getElementById('hist-insp-days');
                if (v.RemainingInspectionDays !== undefined && v.RemainingInspectionDays !== null) {
                    var rd = parseInt(v.RemainingInspectionDays, 10);
                    if (rd < 0) remSpan.innerHTML = '<span style="color:#b91c1c; font-weight:700;">Quá hạn ' + Math.abs(rd) + ' ngày (Cấm thuê)</span>';
                    else if (rd <= 30) remSpan.innerHTML = '<span style="color:#b45309; font-weight:700;">Sắp hết hạn sau ' + rd + ' ngày</span>';
                    else remSpan.innerHTML = '<span style="color:#059669; font-weight:700;">Còn ' + rd + ' ngày</span>';
                } else {
                    remSpan.textContent = '';
                }

                document.getElementById('hist-last-date').textContent = v.LastServiceDate ? formatDate(v.LastServiceDate) : '—';
                document.getElementById('hist-last-odo').textContent = v.LastOdoAtService ? ('tại ' + Number(v.LastOdoAtService).toLocaleString('vi-VN') + ' km') : '';

                var list = data.history || [];
                if (list.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:20px; color:#64748b;">Xe chưa có lượt bảo dưỡng hoặc đăng kiểm nào.</td></tr>';
                    return;
                }

                tbody.innerHTML = '';
                list.forEach(function(item, idx) {
                    var tr = document.createElement('tr');
                    var stHtml = '';
                    if (item.Status === 'Completed') stHtml = '<span class="badge-status badge-valid">Đã xong</span>';
                    else if (item.Status === 'InProgress') stHtml = '<span class="badge-status badge-warning">Đang làm</span>';
                    else stHtml = '<span class="badge-status badge-outline">Đã lên lịch</span>';

                    var costText = item.Status === 'Completed' ? (Number(item.Cost || 0).toLocaleString('vi-VN') + ' đ') : '—';
                    var nextInfo = '→ ' + Number(item.NextDueOdo || 0).toLocaleString('vi-VN') + ' km';

                    tr.innerHTML = '<td style="color:#64748b; font-weight:600;">#' + (list.length - idx) + '</td>'
                                 + '<td style="font-weight:600;">' + formatDate(item.ServiceDate) + '</td>'
                                 + '<td><strong style="color:#0f172a;">' + (item.MaintenanceType || '—') + '</strong></td>'
                                 + '<td>' + (item.OdoAtService ? (Number(item.OdoAtService).toLocaleString('vi-VN') + ' km') : '—') + '</td>'
                                 + '<td style="font-weight:700; color:#2563eb;">' + costText + '</td>'
                                 + '<td style="font-size:12px; color:#475569;">' + nextInfo + '</td>'
                                 + '<td>' + stHtml + '</td>';
                    tbody.appendChild(tr);
                });
            })
            .catch(function(err) {
                tbody.innerHTML = '<tr><td colspan="7" style="text-align:center; padding:20px; color:#ef4444;">Lỗi kết nối máy chủ.</td></tr>';
            });
    }

    // Phân trang Khối cảnh báo
    var alertPageSize = 5;
    var currentAlertPage = 1;
    var alertItems = Array.from(document.querySelectorAll('.mgr-alert-item'));
    var totalAlertItems = alertItems.length;
    var totalAlertPages = Math.ceil(totalAlertItems / alertPageSize);

    function renderAlertPage(p) {
        if (totalAlertItems === 0) return;
        currentAlertPage = Math.max(1, Math.min(p, totalAlertPages));
        var start = (currentAlertPage - 1) * alertPageSize;
        var end = Math.min(start + alertPageSize, totalAlertItems);

        alertItems.forEach(function(item, idx) {
            item.style.display = (idx >= start && idx < end) ? 'flex' : 'none';
        });

        var rangeEl = document.getElementById('mgr-alert-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        var prevBtn = document.getElementById('mgr-alert-prev');
        var nextBtn = document.getElementById('mgr-alert-next');
        if (prevBtn) prevBtn.disabled = (currentAlertPage === 1);
        if (nextBtn) nextBtn.disabled = (currentAlertPage === totalAlertPages);

        var btns = document.getElementById('mgr-alert-page-buttons');
        if (btns) {
            btns.innerHTML = '';
            for (var i = 1; i <= totalAlertPages; i++) {
                (function(pi) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-sm ' + (pi === currentAlertPage ? 'btn-primary' : 'btn-outline');
                    btn.textContent = pi;
                    btn.onclick = function() { renderAlertPage(pi); };
                    btns.appendChild(btn);
                })(i);
            }
        }
    }
    function changeMgrAlertPage(delta) { renderAlertPage(currentAlertPage + delta); }
    if (totalAlertItems > 0) renderAlertPage(1);

    // Phân trang Bảng xe (Fleet table)
    var fleetPageSize = 10;
    var currentFleetPage = 1;
    var fleetRows = Array.from(document.querySelectorAll('.fleet-row'));
    var totalFleetRows = fleetRows.length;
    var totalFleetPages = Math.ceil(totalFleetRows / fleetPageSize);

    function renderFleetPage(p) {
        if (totalFleetRows === 0) return;
        currentFleetPage = Math.max(1, Math.min(p, totalFleetPages));
        var start = (currentFleetPage - 1) * fleetPageSize;
        var end = Math.min(start + fleetPageSize, totalFleetRows);

        fleetRows.forEach(function(row, idx) {
            row.style.display = (idx >= start && idx < end) ? '' : 'none';
        });

        var rangeEl = document.getElementById('fleet-page-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        var prevBtn = document.getElementById('fleet-page-prev');
        var nextBtn = document.getElementById('fleet-page-next');
        if (prevBtn) prevBtn.disabled = (currentFleetPage === 1);
        if (nextBtn) nextBtn.disabled = (currentFleetPage === totalFleetPages);

        var btns = document.getElementById('fleet-page-buttons');
        if (btns) {
            btns.innerHTML = '';
            for (var i = 1; i <= totalFleetPages; i++) {
                (function(pi) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-sm ' + (pi === currentFleetPage ? 'btn-primary' : 'btn-outline');
                    btn.textContent = pi;
                    btn.onclick = function() { renderFleetPage(pi); };
                    btns.appendChild(btn);
                })(i);
            }
        }
    }
    function changeFleetPage(delta) { renderFleetPage(currentFleetPage + delta); }
    if (totalFleetRows > 0) renderFleetPage(1);

    // Phân trang Báo cáo biên lai (Records table)
    var recPageSize = 10;
    var currentRecPage = 1;
    var recRows = Array.from(document.querySelectorAll('.rec-row'));
    var totalRecRows = recRows.length;
    var totalRecPages = Math.ceil(totalRecRows / recPageSize);

    function renderRecPage(p) {
        if (totalRecRows === 0) return;
        currentRecPage = Math.max(1, Math.min(p, totalRecPages));
        var start = (currentRecPage - 1) * recPageSize;
        var end = Math.min(start + recPageSize, totalRecRows);

        recRows.forEach(function(row, idx) {
            row.style.display = (idx >= start && idx < end) ? '' : 'none';
        });

        var rangeEl = document.getElementById('rec-page-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        var prevBtn = document.getElementById('rec-page-prev');
        var nextBtn = document.getElementById('rec-page-next');
        if (prevBtn) prevBtn.disabled = (currentRecPage === 1);
        if (nextBtn) nextBtn.disabled = (currentRecPage === totalRecPages);

        var btns = document.getElementById('rec-page-buttons');
        if (btns) {
            btns.innerHTML = '';
            for (var i = 1; i <= totalRecPages; i++) {
                (function(pi) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-sm ' + (pi === currentRecPage ? 'btn-primary' : 'btn-outline');
                    btn.textContent = pi;
                    btn.onclick = function() { renderRecPage(pi); };
                    btns.appendChild(btn);
                })(i);
            }
        }
    }
    function changeRecPage(delta) { renderRecPage(currentRecPage + delta); }
    if (totalRecRows > 0) renderRecPage(1);
</script>
</body>
</html>
