<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manager Dashboard - Antigravity Car Rental</title>
    <meta name="description" content="Báo cáo tổng quan hiệu suất bãi xe: xe đang cho thuê, doanh thu tạm tính, tỷ lệ lấp đầy đội xe và việc cần xử lý.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .section-title { font-size:13px; margin:0 0 14px; text-transform:uppercase; color:var(--text-muted); letter-spacing:.06em; font-weight:700; }
        .kpi-grid { display:grid; grid-template-columns:repeat(3, minmax(0, 1fr)); gap:18px; margin-bottom:28px; }
        .kpi { position:relative; overflow:hidden; border-radius:16px; padding:22px 24px; color:#fff; box-shadow:0 10px 24px -12px rgba(0,0,0,.35); animation:rise .45s ease both; }
        .kpi:nth-child(2) { animation-delay:.06s; } .kpi:nth-child(3) { animation-delay:.12s; }
        .kpi::after { content:""; position:absolute; right:-40px; top:-40px; width:150px; height:150px; border-radius:50%; background:rgba(255,255,255,.08); }
        .kpi.dark { background:linear-gradient(135deg,#111 0%,#3f3f46 100%); }
        .kpi.green { background:linear-gradient(135deg,#047857 0%,#10b981 100%); }
        .kpi.indigo { background:linear-gradient(135deg,#3730a3 0%,#6366f1 100%); }
        .kpi-label { font-size:13px; opacity:.85; font-weight:600; display:flex; gap:8px; align-items:center; }
        .kpi-value { font-size:clamp(22px, 2.3vw, 30px); font-weight:800; margin:10px 0 6px; letter-spacing:-.02em; overflow-wrap:anywhere; }
        .kpi-value small { font-size:15px; font-weight:600; opacity:.8; }
        .kpi-sub { font-size:12.5px; opacity:.85; line-height:1.6; }
        .kpi-row { display:flex; justify-content:space-between; align-items:center; gap:12px; }
        .ring { --pct:0; width:76px; height:76px; border-radius:50%; flex-shrink:0; display:grid; place-items:center;
                background:conic-gradient(#fff calc(var(--pct) * 1%), rgba(255,255,255,.22) 0); transition:background .6s; }
        .ring span { width:60px; height:60px; border-radius:50%; background:#4f46e5; display:grid; place-items:center; font-weight:800; font-size:15px; }
        .dashboard-grid { display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:18px; margin-bottom:28px; }
        .stat-card { background:#fff; padding:18px; border-radius:12px; border:1px solid var(--border); display:flex; align-items:center; gap:14px; box-shadow:var(--shadow-sm); transition:transform .15s, box-shadow .15s; }
        .stat-card.todo { flex-wrap:wrap; }
        .stat-info { flex:1; min-width:0; }
        .stat-card:hover { transform:translateY(-2px); box-shadow:0 8px 20px -10px rgba(0,0,0,.2); }
        .stat-icon { width:52px; height:52px; border-radius:14px; display:flex; align-items:center; justify-content:center; font-size:22px; flex-shrink:0; }
        .stat-icon.primary { background:#F3F4F6; color:#111; }
        .stat-icon.success { background:#ECFDF5; color:#059669; }
        .stat-icon.warning { background:#FFFBEB; color:#D97706; }
        .stat-icon.danger { background:#FEF2F2; color:#DC2626; }
        .stat-icon.info { background:#EFF6FF; color:#2563EB; }
        .stat-info h3 { font-size:26px; font-weight:700; margin:0 0 2px; color:var(--text-main); }
        .stat-info p { margin:0; color:var(--text-muted); font-size:13.5px; font-weight:500; }
        .split { display:grid; grid-template-columns:1.6fr 1fr; gap:20px; margin-bottom:28px; }
        .panel { background:#fff; border:1px solid var(--border); border-radius:14px; padding:20px 22px; box-shadow:var(--shadow-sm); }
        .panel-head { display:flex; justify-content:space-between; align-items:center; margin-bottom:16px; gap:12px; }
        .panel-head h2 { font-size:16px; margin:0; }
        .panel-head .muted { color:var(--text-muted); font-size:12.5px; }
        .chart-wrap { position:relative; }
        .chart-empty { position:absolute; inset:0 0 30px; display:flex; align-items:center; justify-content:center; color:var(--text-muted); font-size:13px; gap:8px; }
        .chart { display:grid; grid-template-columns:repeat(6, 1fr); gap:14px; align-items:end; height:210px; padding-top:10px; border-bottom:1px solid var(--border); }
        .bar-col { display:flex; flex-direction:column; align-items:center; justify-content:flex-end; height:100%; gap:6px; }
        .bar-val { font-size:11px; color:var(--text-muted); white-space:nowrap; }
        .bar { width:100%; max-width:46px; border-radius:8px 8px 3px 3px; background:linear-gradient(135deg,#6366f1,#a5b4fc); min-height:4px;
               transform-origin:bottom; animation:grow .7s cubic-bezier(.2,.8,.2,1) both; }
        .bar.current { background:linear-gradient(180deg,#111,#52525b); }
        .bar.zero { background:#e4e4e7; }
        .bar-labels { display:grid; grid-template-columns:repeat(6, 1fr); gap:14px; margin-top:8px; text-align:center; font-size:12px; color:var(--text-muted); font-weight:600; }
        .due-item { display:flex; justify-content:space-between; align-items:center; padding:10px 0; border-top:1px dashed var(--border); gap:12px; }
        .due-item:first-of-type { border-top:none; }
        .due-item .hint { color:var(--text-muted); font-size:12px; margin-top:2px; }
        .due-km { font-weight:700; color:#b45309; font-size:13px; white-space:nowrap; }
        .due-km.over { color:#b91c1c; }
        .mini-stats { display:grid; grid-template-columns:repeat(3, 1fr); gap:10px; margin-bottom:12px; }
        .mini-stats div { background:#fafafa; border:1px solid var(--border); border-radius:10px; padding:10px; text-align:center; }
        .mini-stats strong { display:block; font-size:18px; }
        .mini-stats span { font-size:11.5px; color:var(--text-muted); }
        .empty-note { color:var(--text-muted); font-size:13px; text-align:center; padding:18px 0; }
        @keyframes grow { from { transform:scaleY(0); } to { transform:scaleY(1); } }
        @keyframes rise { from { opacity:0; transform:translateY(8px); } to { opacity:1; transform:none; } }
        @media (max-width: 1100px) { .split { grid-template-columns:1fr; } }
        @media (max-width: 900px) { .kpi-grid { grid-template-columns:1fr; } }
    </style>
</head>
<body>
    <div class="app-container">
        <c:set var="managerPage" value="dashboard"/>
        <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

        <main class="main-content">
            <header class="topbar">
                <div class="page-title" style="margin:0; font-size:18px;">Tổng quan (Dashboard)</div>
                <div class="user-info">
                    <span><c:out value="${sessionScope.fullName}"/></span>
                    <div class="avatar"><c:out value="${fn:substring(sessionScope.fullName, 0, 1)}"/></div>
                </div>
            </header>

            <div class="content-area">
                <div style="margin-bottom: 24px;">
                    <h1 style="font-size: 24px; margin-bottom: 8px;">Xin chào, <c:out value="${sessionScope.fullName}"/>!</h1>
                    <p style="color: var(--text-muted);">Hiệu suất bãi xe tháng <c:out value="${currentMonthLabel}"/> và các công việc cần xử lý hôm nay.</p>
                </div>

                <c:if test="${not empty error}">
                    <div class="alert-box alert-danger" role="alert"><i class="fa-solid fa-circle-exclamation"></i><c:out value="${error}"/></div>
                </c:if>

                <!-- Executive summary (UC44) -->
                <h2 class="section-title">Hiệu suất bãi xe</h2>
                <div class="kpi-grid">
                    <article class="kpi dark" id="kpi-rented">
                        <div class="kpi-label"><i class="fa-solid fa-road"></i> Xe đang cho thuê</div>
                        <div class="kpi-value">${rentedVehicles} <small>/ ${activeVehicles} xe khai thác</small></div>
                        <div class="kpi-sub">${activeRentals} hợp đồng đang diễn ra · ${availableVehicles} xe sẵn sàng giao</div>
                    </article>
                    <article class="kpi green" id="kpi-revenue">
                        <div class="kpi-label"><i class="fa-solid fa-sack-dollar"></i> Doanh thu tạm tính tháng <c:out value="${currentMonthLabel}"/></div>
                        <div class="kpi-value"><fmt:formatNumber value="${empty monthRevenue ? 0 : monthRevenue}" type="number" maxFractionDigits="0"/>đ</div>
                        <div class="kpi-sub">
                            Đã hoàn tất: <fmt:formatNumber value="${empty monthCompletedRevenue ? 0 : monthCompletedRevenue}" type="number" maxFractionDigits="0"/>đ (${empty monthCompletedCount ? 0 : monthCompletedCount} HĐ)<br>
                            Đang thuê: <fmt:formatNumber value="${empty monthInProgressRevenue ? 0 : monthInProgressRevenue}" type="number" maxFractionDigits="0"/>đ (${empty monthInProgressCount ? 0 : monthInProgressCount} HĐ)
                        </div>
                    </article>
                    <article class="kpi indigo" id="kpi-occupancy">
                        <div class="kpi-label"><i class="fa-solid fa-chart-pie"></i> Tỷ lệ lấp đầy đội xe</div>
                        <div class="kpi-row" style="justify-content:flex-start; gap:16px; margin-top:12px;">
                            <div class="ring" style="--pct:${occupancyRate};" role="img" aria-label="Tỷ lệ lấp đầy ${occupancyRate}%"><span>${occupancyRate}%</span></div>
                            <div class="kpi-sub" title="Không tính xe ngưng hoạt động">${rentedVehicles} xe đang thuê<br>trên ${activeVehicles} xe khai thác</div>
                        </div>
                    </article>
                </div>

                <!-- Tình trạng đội xe (UC60) -->
                <h2 class="section-title">Tình trạng đội xe</h2>
                <div class="dashboard-grid">
                    <div class="stat-card">
                        <div class="stat-icon primary"><i class="fa-solid fa-car"></i></div>
                        <div class="stat-info">
                            <h3>${totalVehicles}</h3>
                            <p>Tổng số xe trong hệ thống</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon warning"><i class="fa-solid fa-road"></i></div>
                        <div class="stat-info">
                            <h3>${rentedVehicles}</h3>
                            <p>Xe đang cho thuê (Rented)</p>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon success"><i class="fa-solid fa-check"></i></div>
                        <div class="stat-info">
                            <h3>${availableVehicles}</h3>
                            <p>Xe sẵn sàng (Available)</p>
                        </div>
                    </div>
                </div>

                <div class="split">
                    <section class="panel" aria-labelledby="revenue-title">
                        <div class="panel-head">
                            <h2 id="revenue-title"><i class="fa-solid fa-chart-column"></i> Doanh thu tạm tính 6 tháng gần nhất</h2>
                            <span class="muted">Tiền thuê + phí giao xe + phụ phí</span>
                        </div>
                        <c:set var="hasRevenue" value="false"/>
                        <c:forEach items="${revenueSeries}" var="m"><c:if test="${m.percent > 0}"><c:set var="hasRevenue" value="true"/></c:if></c:forEach>
                        <div class="chart-wrap">
                        <c:if test="${!hasRevenue}">
                            <div class="chart-empty"><i class="fa-regular fa-chart-bar"></i> Chưa có doanh thu phát sinh trong 6 tháng gần nhất.</div>
                        </c:if>
                        <div class="chart" id="revenue-chart">
                            <c:forEach items="${revenueSeries}" var="m" varStatus="st">
                                <div class="bar-col">
                                    <span class="bar-val"><fmt:formatNumber value="${m.amount / 1000000}" maxFractionDigits="1"/>tr</span>
                                    <div class="bar ${st.last ? 'current' : ''} ${m.percent == 0 ? 'zero' : ''}"
                                         data-height="${m.percent == 0 ? 2 : m.percent}" data-delay="${st.index * 60}"
                                         title="${m.label}: <fmt:formatNumber value='${m.amount}' maxFractionDigits='0'/>đ"></div>
                                </div>
                            </c:forEach>
                        </div>
                        <div class="bar-labels">
                            <c:forEach items="${revenueSeries}" var="m"><span><c:out value="${m.label}"/></span></c:forEach>
                        </div>
                        </div>
                    </section>

                    <section class="panel" aria-labelledby="maint-title">
                        <div class="panel-head">
                            <h2 id="maint-title"><i class="fa-solid fa-screwdriver-wrench"></i> Bảo dưỡng</h2>
                            <a href="${pageContext.request.contextPath}/manager/maintenance" class="btn btn-outline btn-sm">Quản lý</a>
                        </div>
                        <div class="mini-stats">
                            <div><strong>${empty maintenanceSummary ? 0 : maintenanceSummary['InProgress']}</strong><span>Đang làm</span></div>
                            <div><strong>${empty maintenanceSummary ? 0 : maintenanceSummary['Scheduled']}</strong><span>Đã lên lịch</span></div>
                            <div><strong style="color:#b91c1c;">${empty maintenanceSummary ? 0 : maintenanceSummary['Overdue']}</strong><span>Quá hạn</span></div>
                        </div>
                        <c:choose>
                            <c:when test="${empty dueSoon}">
                                <div class="empty-note"><i class="fa-regular fa-circle-check"></i> Không có xe nào sắp tới mốc bảo dưỡng (≤ ${dueSoonKm} km hoặc chu kỳ 6 tháng).</div>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${dueSoon}" var="d">
                                    <div class="due-item">
                                        <div>
                                            <strong><c:out value="${d.LicensePlate}"/></strong> · <c:out value="${d.ModelName}"/>
                                            <div class="hint">
                                                <c:if test="${not empty d.NextDueOdo}">ODO <fmt:formatNumber value="${d.CurrentOdo}"/> / <fmt:formatNumber value="${d.NextDueOdo}"/> km</c:if>
                                                <c:if test="${not empty d.NextDueDate}">
                                                    <c:if test="${not empty d.NextDueOdo}"> · </c:if>Hạn 6T: <fmt:formatDate value="${d.NextDueDate}" pattern="dd/MM/yyyy"/>
                                                </c:if>
                                            </div>
                                        </div>
                                        <div style="display:flex; gap:6px; align-items:center;">
                                            <c:if test="${not empty d.RemainingDays and d.RemainingDays <= 30}">
                                                <c:choose>
                                                    <c:when test="${d.RemainingDays < 0}"><span class="due-km over">Quá hạn 6T (${-d.RemainingDays} ngày)</span></c:when>
                                                    <c:otherwise><span class="due-km">Hạn 6T còn ${d.RemainingDays} ngày</span></c:otherwise>
                                                </c:choose>
                                            </c:if>
                                            <c:if test="${not empty d.RemainingKm and d.RemainingKm <= dueSoonKm}">
                                                <c:choose>
                                                    <c:when test="${d.RemainingKm < 0}"><span class="due-km over">Quá <fmt:formatNumber value="${-d.RemainingKm}"/> km</span></c:when>
                                                    <c:otherwise><span class="due-km">Còn <fmt:formatNumber value="${d.RemainingKm}"/> km</span></c:otherwise>
                                                </c:choose>
                                            </c:if>
                                        </div>
                                    </div>
                                </c:forEach>
                                <c:if test="${dueSoonTotal > fn:length(dueSoon)}">
                                    <div class="hint" style="text-align:right; margin-top:6px;">+${dueSoonTotal - fn:length(dueSoon)} xe khác</div>
                                </c:if>
                            </c:otherwise>
                        </c:choose>
                    </section>
                </div>

                <!-- Cần xử lý (UC60) -->
                <h2 class="section-title">Cần xử lý (To-do)</h2>
                <div class="dashboard-grid">
                    <div class="stat-card todo">
                        <div class="stat-icon danger"><i class="fa-solid fa-triangle-exclamation"></i></div>
                        <div class="stat-info">
                            <h3>${empty pendingIncidents ? 0 : pendingIncidents}</h3>
                            <p>Sự cố chờ duyệt</p>
                        </div>
                        <div style="margin-left: auto;">
                            <a id="todo-incidents" href="${pageContext.request.contextPath}/manager/incidents?action=list" class="btn btn-outline btn-sm">Xem ngay</a>
                        </div>
                    </div>
                    <div class="stat-card todo">
                        <div class="stat-icon info"><i class="fa-solid fa-file-invoice-dollar"></i></div>
                        <div class="stat-info">
                            <h3>${empty pendingSettlements ? 0 : pendingSettlements}</h3>
                            <p>Hợp đồng chờ quyết toán</p>
                        </div>
                        <div style="margin-left: auto;">
                            <a id="todo-settlements" href="${pageContext.request.contextPath}/complete-contract" class="btn btn-outline btn-sm">Xem ngay</a>
                        </div>
                    </div>
                    <div class="stat-card todo">
                        <div class="stat-icon warning"><i class="fa-solid fa-wrench"></i></div>
                        <div class="stat-info">
                            <h3>${maintenanceVehicles}</h3>
                            <p>Xe đang bảo dưỡng</p>
                        </div>
                        <div style="margin-left: auto;">
                            <a id="todo-maintenance" href="${pageContext.request.contextPath}/manager/maintenance?status=InProgress" class="btn btn-outline btn-sm">Chi tiết</a>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
    <script>
        // Chiều cao cột (%) và độ trễ animation lấy từ data-* để tránh EL trong thuộc tính style.
        document.querySelectorAll('#revenue-chart .bar').forEach(function (bar) {
            bar.style.height = (parseFloat(bar.dataset.height) || 0) + '%';
            bar.style.animationDelay = (parseInt(bar.dataset.delay, 10) || 0) + 'ms';
        });
    </script>
</body>
</html>
