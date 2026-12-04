<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="reportUrl" value="/staff/shift-report"/>
<c:url var="printUrl" value="/staff/shift-report/print"><c:if test="${not empty revise}"><c:param name="revise" value="${revise}"/></c:if></c:url>
<c:set var="statusNames" value="${{'Submitted':'Chờ Manager duyệt','Approved':'Đã duyệt','NeedsRevision':'Cần bổ sung'}}"/>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<title>Báo cáo ca - Staff Portal</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/booking-search.css?v=5">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/customer-verification.css?v=3">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=1">
<style>
.shift-head{display:flex;flex-wrap:wrap;gap:10px;align-items:center;justify-content:space-between;margin-bottom:12px}
.shift-stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:12px;margin:16px 0}
.shift-stats div{border:1px solid var(--border);border-radius:8px;padding:12px}
.shift-stats strong{display:block;font-size:22px;margin-top:4px}
.shift-stats small{color:var(--text-muted)}
.report-table{width:100%;border-collapse:collapse;font-size:14px}.report-table td,.report-table th{padding:8px;border-bottom:1px solid var(--border);text-align:left;vertical-align:top}
.report-table .num{text-align:right;white-space:nowrap}
.report-empty{color:var(--text-muted);font-size:14px;margin:0}
.status-pill{display:inline-flex;gap:6px;align-items:center;padding:4px 10px;border-radius:999px;font-size:13px;font-weight:600}
.st-Submitted{background:#fef3c7;color:#92400e}.st-Approved{background:#dcfce7;color:#166534}.st-NeedsRevision{background:#fee2e2;color:#991b1b}
.submit-box{border:1px solid var(--border);border-radius:10px;padding:16px;margin-top:20px;background:#f8fafc}
.submit-box textarea{width:100%;min-height:90px;border:1px solid var(--border);border-radius:8px;padding:10px;font:inherit;box-sizing:border-box}
.manager-note{border-left:4px solid #dc2626;background:#fef2f2;padding:10px 14px;border-radius:6px;margin:10px 0}
.revision-list{margin:0 0 16px;padding:12px 16px;border:1px solid #fecaca;background:#fff7f7;border-radius:8px}
</style></head>
<body>
<div class="app-container">
<c:set var="staffPage" value="shift-report"/><%@ include file="staff-sidebar.jspf" %>
<main class="main-content">
    <%@ include file="staff-topbar.jspf" %>
    <div class="content-area">
        <div class="card verification-card">
            <div class="shift-head">
                <div class="verification-heading" style="margin:0"><h2>Báo cáo ca của tôi</h2>
                    <c:if test="${not empty shift}"><strong><c:out value="${shift.label()}"/> · <fmt:formatDate value="${shiftStart}" pattern="dd/MM/yyyy"/></strong></c:if></div>
                <c:if test="${not empty shift}">
                    <div style="display:flex;gap:8px;align-items:center">
                        <c:if test="${not empty submitted}"><span class="status-pill st-${submitted.status()}"><c:out value="${statusNames[submitted.status()]}"/></span></c:if>
                        <a class="btn btn-outline" href="<c:out value='${printUrl}'/>" target="_blank" rel="noopener"><i class="fa-solid fa-print"></i> In biên bản (A4)</a>
                    </div>
                </c:if>
            </div>

            <c:if test="${not empty shiftReportSuccess}"><div class="banner success" role="status"><i class="fa-solid fa-circle-check"></i> <c:out value="${shiftReportSuccess}"/></div></c:if>
            <c:if test="${not empty shiftReportError}"><div class="error" role="alert"><c:out value="${shiftReportError}"/></div></c:if>
            <c:if test="${not empty error}"><div class="error" role="alert"><c:out value="${error}"/></div></c:if>

            <c:if test="${not empty revisions and empty revise}">
                <div class="revision-list"><strong><i class="fa-solid fa-rotate-left"></i> Manager yêu cầu bổ sung:</strong>
                    <c:forEach items="${revisions}" var="rv">
                        <c:url var="rvUrl" value="/staff/shift-report"><c:param name="revise" value="${rv.reportId()}"/></c:url>
                        <div style="margin-top:6px"><a href="<c:out value='${rvUrl}'/>"><c:out value="${rv.shift().label()}"/> ngày <c:out value="${rv.shiftDate()}"/></a> - <em><c:out value="${rv.managerNote()}"/></em></div>
                    </c:forEach>
                </div>
            </c:if>

            <c:if test="${not empty shift}">
            <p class="muted">Thời gian ca: <fmt:formatDate value="${shiftStart}" pattern="HH:mm dd/MM/yyyy"/> - <fmt:formatDate value="${shiftEnd}" pattern="HH:mm dd/MM/yyyy"/>
                · Nhân viên: <c:out value="${staffName}"/>. Báo cáo do hệ thống tổng hợp từ các thao tác bạn đã thực hiện trong ca, không chọn hay sửa số liệu.</p>
            <c:if test="${previousShiftGrace}"><div class="notice" role="status">Ca trước của bạn có hoạt động nhưng chưa nộp báo cáo. Hãy nộp báo cáo ca này trước; sau đó màn hình chuyển sang ca hiện tại.</div></c:if>
            <c:if test="${not empty revise}"><div class="notice" role="status">Bạn đang bổ sung báo cáo theo yêu cầu của Manager. <a href="${reportUrl}">Về ca hiện tại</a></div></c:if>

            <div class="shift-stats">
                <div><small>Xe đã giao</small><strong>${activity.handoverCount()}</strong></div>
                <div><small>Xe đã nhận trả</small><strong>${activity.returnCount()}</strong></div>
                <div><small>Tiền đã thu</small><strong><fmt:formatNumber value="${activity.collectedTotal()}" maxFractionDigits="0"/> ₫</strong></div>
                <div><small>Cọc đã hoàn</small><strong><fmt:formatNumber value="${activity.refundTotal()}" maxFractionDigits="0"/> ₫</strong></div>
                <div><small>Tổng số việc</small><strong>${activity.total()}</strong></div>
            </div>

            <%@ include file="shift-report-activity.jspf" %>

            <c:if test="${not empty submitted}">
                <div class="submit-box">
                    <strong>Đã nộp lúc <fmt:formatDate value="${submitted.submittedAt()}" pattern="HH:mm dd/MM/yyyy"/></strong>
                    · <span class="status-pill st-${submitted.status()}"><c:out value="${statusNames[submitted.status()]}"/></span>
                    <c:if test="${not empty submitted.staffNote()}"><p style="margin:8px 0 0">Ghi chú của bạn: <c:out value="${submitted.staffNote()}"/></p></c:if>
                    <c:if test="${not empty submitted.managerNote()}">
                        <div class="manager-note"><strong>Manager<c:if test="${not empty submitted.reviewerName()}"> (<c:out value="${submitted.reviewerName()}"/>)</c:if>:</strong> <c:out value="${submitted.managerNote()}"/></div>
                    </c:if>
                </div>
            </c:if>

            <c:if test="${canSubmit}">
                <form class="submit-box" method="post" action="${reportUrl}" onsubmit="this.querySelector('button').disabled=true;">
                    <input type="hidden" name="csrf" value="<c:out value='${csrf}'/>">
                    <input type="hidden" name="shiftKey" value="${shift.date()}#${shift.shift()}">
                    <c:if test="${not empty revise}"><input type="hidden" name="revise" value="${revise}"></c:if>
                    <label for="note" style="font-weight:600;display:block;margin-bottom:6px">Ghi chú gửi Manager (tùy chọn)</label>
                    <textarea id="note" name="note" maxlength="1000" placeholder="Vd: đã đối soát 100% giao dịch VietQR trong ca, xe 30A-xxx có vết xước mới, khách hẹn trả muộn..."><c:out value="${submitted.staffNote()}"/></textarea>
                    <div style="display:flex;justify-content:flex-end;margin-top:10px">
                        <button type="submit" class="btn btn-primary"><i class="fa-solid fa-paper-plane"></i> <c:out value="${empty submitted ? 'Nộp báo cáo cho Manager' : 'Nộp lại báo cáo'}"/></button>
                    </div>
                </form>
            </c:if>
            </c:if>
        </div>
    </div>
</main></div></body></html>
