<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="listUrl" value="/manager/shift-reports"/>
<c:set var="statusNames" value="${{'Submitted':'Chờ duyệt','Approved':'Đã duyệt','NeedsRevision':'Yêu cầu bổ sung'}}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo ca Staff - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .filter-form { display:flex; flex-wrap:wrap; gap:10px; margin-bottom:20px; align-items:center; background:#fff; padding:16px; border-radius:8px; border:1px solid #e5e7eb; }
        .filter-form select, .filter-form input[type="date"] { padding:8px 12px; border:1px solid #d1d5db; border-radius:6px; font-family:inherit; font-size:14px; }
        .btn-dark { padding:8px 16px; background:#0f172a; color:#fff; border:none; border-radius:6px; cursor:pointer; font-weight:600; text-decoration:none; font-size:14px; display:inline-flex; gap:6px; align-items:center; }
        .btn-light { padding:8px 16px; background:#fff; color:#0f172a; border:1px solid #d1d5db; border-radius:6px; cursor:pointer; font-weight:600; text-decoration:none; font-size:14px; display:inline-flex; gap:6px; align-items:center; }
        .card { background:#fff; border-radius:12px; border:1px solid #e5e7eb; padding:20px; margin-bottom:16px; box-shadow:0 1px 3px rgba(0,0,0,.05); }
        .list-table, .report-table { width:100%; border-collapse:collapse; font-size:13.5px; }
        .list-table th, .report-table th { background:#f8fafc; color:#334155; text-align:left; padding:10px 12px; font-weight:700; border-bottom:1px solid #e5e7eb; }
        .list-table td, .report-table td { padding:10px 12px; border-bottom:1px solid #f1f5f9; vertical-align:top; color:#1f2937; }
        .list-table tr:hover td { background:#f8fafc; }
        .num { text-align:right; white-space:nowrap; }
        .pill { display:inline-flex; align-items:center; gap:6px; padding:3px 10px; border-radius:999px; font-size:12px; font-weight:700; }
        .st-Submitted { background:#fef3c7; color:#92400e; } .st-Approved { background:#dcfce7; color:#166534; } .st-NeedsRevision { background:#fee2e2; color:#991b1b; }
        .stats { display:grid; grid-template-columns:repeat(auto-fit,minmax(150px,1fr)); gap:12px; margin:14px 0; }
        .stats div { border:1px solid #e5e7eb; border-radius:8px; padding:12px; background:#fff; }
        .stats small { color:#64748b; } .stats strong { display:block; font-size:20px; margin-top:4px; }
        .stats .diff { color:#b45309; font-size:12px; font-weight:600; }
        .document-section { margin-top:18px; } .document-section h3 { font-size:15px; margin:0 0 8px; color:#0f172a; }
        .report-empty { color:#64748b; font-size:13.5px; margin:0; }
        .review-box textarea { width:100%; min-height:90px; border:1px solid #d1d5db; border-radius:8px; padding:10px; font:inherit; box-sizing:border-box; }
        .alert { padding:14px 18px; border-radius:10px; margin-bottom:20px; display:flex; gap:10px; align-items:center; }
        .alert-ok { background:#ecfdf5; border:1px solid #a7f3d0; color:#065f46; } .alert-err { background:#fef2f2; border:1px solid #fecaca; color:#991b1b; }
        .tabs { display:flex; flex-wrap:wrap; gap:6px; margin-bottom:12px; border-bottom:1px solid #e5e7eb; }
        .tab { padding:10px 14px; font-size:14px; font-weight:600; color:#475569; text-decoration:none; border-bottom:3px solid transparent; margin-bottom:-1px; display:inline-flex; gap:8px; align-items:center; }
        .tab:hover { color:#0f172a; }
        .tab.active { color:#0f172a; border-bottom-color:#0f172a; }
        .tab .count { background:#f1f5f9; color:#334155; border-radius:999px; padding:1px 8px; font-size:12px; }
        .tab.attention .count { background:#f59e0b; color:#111; }
        .note { border-left:4px solid #94a3b8; background:#f8fafc; padding:10px 14px; border-radius:6px; margin-top:10px; }
    </style>
</head>
<body>
<div class="app-container">
    <c:set var="managerPage" value="shift-reports"/>
    <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>
    <main class="main-content">
        <header class="topbar">
            <div>
                <div class="page-title" style="margin:0; font-size:20px; font-weight:800; color:#0f172a;">Báo cáo ca của Staff</div>
                <div style="font-size:12px; color:#64748b; margin-top:2px;">Staff nộp báo cáo những việc đã làm trong ca (giao xe, nhận trả xe, thu tiền, quyết toán cọc...). Manager duyệt hoặc yêu cầu bổ sung.</div>
            </div>
            <div class="user-info">
                <span><c:out value="${sessionScope.user.fullName}"/> (Manager)</span>
                <div class="user-avatar" style="background:#0f172a;">${fn:substring(sessionScope.user.fullName, 0, 1)}</div>
            </div>
        </header>

        <div class="content-body" style="padding:24px;">
            <c:if test="${not empty successMessage}"><div class="alert alert-ok"><i class="fa-solid fa-circle-check"></i><span style="flex:1;"><c:out value="${successMessage}"/></span>
                <c:if test="${not empty nextPendingId}"><c:url var="nextUrl" value="/manager/shift-reports"><c:param name="id" value="${nextPendingId}"/></c:url>
                    <a class="btn-dark" style="background:#065f46;" href="<c:out value='${nextUrl}'/>">Báo cáo chờ duyệt tiếp theo <i class="fa-solid fa-arrow-right"></i></a></c:if>
            </div></c:if>
            <c:if test="${not empty errorMessage}"><div class="alert alert-err"><i class="fa-solid fa-triangle-exclamation"></i><span><c:out value="${errorMessage}"/></span></div></c:if>
            <c:if test="${not empty error}"><div class="alert alert-err"><i class="fa-solid fa-triangle-exclamation"></i><span><c:out value="${error}"/></span></div></c:if>

            <c:choose>
            <%-- ===================== CHI TIẾT ===================== --%>
            <c:when test="${not empty report}">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                    <a class="btn-light" href="<c:out value='${backUrl}'/>"><i class="fa-solid fa-arrow-left"></i> Danh sách báo cáo</a>
                    <span class="pill st-${report.status()}"><c:out value="${statusNames[report.status()]}"/></span>
                </div>
                <div class="card">
                    <h2 style="margin:0 0 4px; font-size:18px;"><c:out value="${report.staffName()}"/> · <c:out value="${report.shift().label()}"/> ngày <c:out value="${report.shiftDate()}"/></h2>
                    <div style="color:#64748b; font-size:13px;"><c:out value="${report.staffEmail()}"/> · Nộp lúc <fmt:formatDate value="${report.submittedAt()}" pattern="HH:mm dd/MM/yyyy"/>
                        <c:if test="${not empty report.reviewedAt()}"> · Xử lý bởi <c:out value="${report.reviewerName()}"/> lúc <fmt:formatDate value="${report.reviewedAt()}" pattern="HH:mm dd/MM/yyyy"/></c:if></div>

                    <%-- Số liệu staff đã nộp; nếu dữ liệu hệ thống hiện tại khác thì hiện cảnh báo để Manager đối chiếu --%>
                    <div class="stats">
                        <div><small>Xe đã giao</small><strong>${report.handoverCount()}</strong><c:if test="${activity.handoverCount() != report.handoverCount()}"><span class="diff">Hiện tại: ${activity.handoverCount()}</span></c:if></div>
                        <div><small>Xe đã nhận trả</small><strong>${report.returnCount()}</strong><c:if test="${activity.returnCount() != report.returnCount()}"><span class="diff">Hiện tại: ${activity.returnCount()}</span></c:if></div>
                        <div><small>Tiền đã thu</small><strong><fmt:formatNumber value="${report.collectedTotal()}" maxFractionDigits="0"/> ₫</strong><c:if test="${activity.collectedTotal().compareTo(report.collectedTotal()) != 0}"><span class="diff">Hiện tại: <fmt:formatNumber value="${activity.collectedTotal()}" maxFractionDigits="0"/> ₫</span></c:if></div>
                        <div><small>Cọc đã hoàn</small><strong><fmt:formatNumber value="${report.refundTotal()}" maxFractionDigits="0"/> ₫</strong><c:if test="${activity.refundTotal().compareTo(report.refundTotal()) != 0}"><span class="diff">Hiện tại: <fmt:formatNumber value="${activity.refundTotal()}" maxFractionDigits="0"/> ₫</span></c:if></div>
                        <div><small>Tổng số việc</small><strong>${report.activityCount()}</strong><c:if test="${activity.total() != report.activityCount()}"><span class="diff">Hiện tại: ${activity.total()}</span></c:if></div>
                    </div>
                    <div class="note"><strong>Ghi chú của staff:</strong> <c:out value="${report.staffNote()}" default="(không có)"/></div>
                    <c:if test="${not empty report.managerNote()}"><div class="note" style="border-left-color:#dc2626;"><strong>Ghi chú Manager:</strong> <c:out value="${report.managerNote()}"/></div></c:if>
                </div>

                <c:if test="${report.pending()}">
                    <form class="card review-box" method="post" action="${listUrl}">
                        <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
                        <input type="hidden" name="id" value="${report.reportId()}">
                        <label for="note" style="font-weight:700; display:block; margin-bottom:6px;">Ghi chú cho staff (bắt buộc khi yêu cầu bổ sung)</label>
                        <textarea id="note" name="note" maxlength="1000" placeholder="Vd: thiếu thông tin đối soát giao dịch VietQR của BK-..."></textarea>
                        <div style="display:flex; gap:10px; justify-content:flex-end; margin-top:10px;">
                            <button type="submit" name="decision" value="NeedsRevision" class="btn-light" style="color:#b91c1c; border-color:#fca5a5;"><i class="fa-solid fa-rotate-left"></i> Yêu cầu bổ sung</button>
                            <button type="submit" name="decision" value="Approved" class="btn-dark" style="background:#16a34a;"><i class="fa-solid fa-check"></i> Duyệt báo cáo</button>
                        </div>
                    </form>
                </c:if>

                <div class="card">
                    <h3 style="margin:0; font-size:16px;">Hoạt động trong ca (lấy từ dữ liệu hệ thống)</h3>
                    <%@ include file="/WEB-INF/views/staff/shift-report-activity.jspf" %>
                </div>
            </c:when>

            <%-- ===================== DANH SÁCH ===================== --%>
            <c:when test="${empty error}">
                <%-- Tab trạng thái có đếm số (theo ngày đang lọc); giữ ngày khi đổi tab --%>
                <nav class="tabs" aria-label="Lọc theo trạng thái">
                    <c:set var="tabLabels" value="${{'':'Tất cả','Submitted':'Chờ duyệt','NeedsRevision':'Yêu cầu bổ sung','Approved':'Đã duyệt'}}"/>
                    <c:forEach items="${['','Submitted','NeedsRevision','Approved']}" var="tabStatus">
                        <c:set var="tabLabel" value="${tabLabels[tabStatus]}"/>
                        <c:set var="tabKey" value="${empty tabStatus ? 'All' : tabStatus}"/>
                        <c:url var="tabUrl" value="/manager/shift-reports"><c:if test="${not empty tabStatus}"><c:param name="status" value="${tabStatus}"/></c:if><c:if test="${not empty dateFilter}"><c:param name="date" value="${dateFilter}"/></c:if></c:url>
                        <a href="<c:out value='${tabUrl}'/>" class="tab ${statusFilter == tabStatus ? 'active' : ''} ${tabKey == 'Submitted' and counts[tabKey] > 0 ? 'attention' : ''}"><c:out value="${tabLabel}"/> <span class="count">${counts[tabKey]}</span></a>
                    </c:forEach>
                </nav>
                <form class="filter-form" method="get" action="${listUrl}">
                    <c:if test="${not empty statusFilter}"><input type="hidden" name="status" value="<c:out value='${statusFilter}'/>"></c:if>
                    <label for="date" style="font-weight:600; font-size:14px;">Ngày ca</label>
                    <input type="date" id="date" name="date" value="<c:out value='${dateFilter}'/>">
                    <button type="submit" class="btn-dark"><i class="fa-solid fa-filter"></i> Lọc</button>
                    <c:if test="${not empty dateFilter}"><c:url var="clearDateUrl" value="/manager/shift-reports"><c:if test="${not empty statusFilter}"><c:param name="status" value="${statusFilter}"/></c:if></c:url>
                        <a class="btn-light" href="<c:out value='${clearDateUrl}'/>">Bỏ lọc ngày</a></c:if>
                </form>

                <div class="card" style="padding:0; overflow-x:auto;">
                    <c:choose>
                        <c:when test="${empty reports}"><p style="padding:24px; margin:0; color:#64748b;">Không có báo cáo nào.</p></c:when>
                        <c:otherwise>
                            <table class="list-table">
                                <thead><tr><th>Nộp lúc</th><th>Nhân viên</th><th>Ca</th><th class="num">Giao</th><th class="num">Nhận trả</th><th class="num">Tiền thu</th><th class="num">Cọc hoàn</th><th>Trạng thái</th><th>Người duyệt / lúc</th><th></th></tr></thead>
                                <tbody>
                                <c:forEach items="${reports}" var="r">
                                    <c:url var="detailUrl" value="/manager/shift-reports"><c:param name="id" value="${r.reportId()}"/></c:url>
                                    <tr>
                                        <td><fmt:formatDate value="${r.submittedAt()}" pattern="HH:mm dd/MM/yyyy"/></td>
                                        <td><strong><c:out value="${r.staffName()}"/></strong><c:if test="${not empty r.staffNote()}"><div style="color:#64748b; font-size:12px;" title="<c:out value='${r.staffNote()}'/>"><i class="fa-regular fa-comment"></i> Có ghi chú</div></c:if></td>
                                        <td><c:out value="${r.shift().label()}"/><div style="color:#64748b; font-size:12px;"><c:out value="${r.shiftDate()}"/></div></td>
                                        <td class="num">${r.handoverCount()}</td>
                                        <td class="num">${r.returnCount()}</td>
                                        <td class="num"><fmt:formatNumber value="${r.collectedTotal()}" maxFractionDigits="0"/> ₫</td>
                                        <td class="num"><fmt:formatNumber value="${r.refundTotal()}" maxFractionDigits="0"/> ₫</td>
                                        <td><span class="pill st-${r.status()}"><c:out value="${statusNames[r.status()]}"/></span></td>
                                        <td><c:choose><c:when test="${not empty r.reviewedAt()}"><c:out value="${r.reviewerName()}"/><div style="color:#64748b; font-size:12px;"><fmt:formatDate value="${r.reviewedAt()}" pattern="HH:mm dd/MM/yyyy"/></div></c:when><c:otherwise><span style="color:#94a3b8;">—</span></c:otherwise></c:choose></td>
                                        <td><a class="btn-light" style="padding:6px 12px; font-size:13px;" href="<c:out value='${detailUrl}'/>">Xem</a></td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </div>
            </c:when>
            </c:choose>
        </div>
    </main>
</div>
</body>
</html>
