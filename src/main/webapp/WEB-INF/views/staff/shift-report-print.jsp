<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<%-- Biên bản báo cáo ca cá nhân khổ A4 (BR-67). Cùng dữ liệu với /staff/shift-report, chỉ khác cách trình bày để in và ký. --%>
<c:url var="reportUrl" value="/staff/shift-report"><c:if test="${not empty revise}"><c:param name="revise" value="${revise}"/></c:if></c:url>
<c:set var="statusNames" value="${{'Submitted':'Đã nộp - chờ Manager duyệt','Approved':'Manager đã duyệt','NeedsRevision':'Manager yêu cầu bổ sung'}}"/>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Báo cáo ca <c:if test="${not empty shift}"><c:out value="${shift.label()}"/> <fmt:formatDate value="${shiftStart}" pattern="dd/MM/yyyy"/></c:if></title>
<style>
@page{size:A4;margin:12mm}
*{box-sizing:border-box}
body{margin:0;background:#e5e7eb;color:#111;font:12.5px/1.45 "Times New Roman",Times,serif}
.toolbar{display:flex;gap:8px;justify-content:center;padding:12px;font-family:Arial,sans-serif}
.toolbar a,.toolbar button{padding:8px 16px;border:1px solid #1d4ed8;border-radius:6px;background:#fff;color:#1d4ed8;font-size:14px;text-decoration:none;cursor:pointer}
.toolbar button{background:#1d4ed8;color:#fff}
.sheet{width:210mm;min-height:297mm;margin:0 auto 24px;padding:12mm;background:#fff;box-shadow:0 2px 12px rgba(0,0,0,.15)}
.head{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:2px solid #111;padding-bottom:6px}
.head .brand{font-weight:700;font-size:15px}
.head .nation{text-align:center;font-weight:700}
.head .nation small{display:block;font-weight:400;font-style:italic}
h1{margin:12px 0 2px;text-align:center;font-size:19px;letter-spacing:.5px}
.sub{text-align:center;margin:0 0 10px}
h2,.document-section h3{margin:12px 0 4px;font-size:13.5px;text-transform:uppercase;page-break-after:avoid;break-after:avoid}
table{width:100%;border-collapse:collapse}
thead{display:table-header-group}
tr{page-break-inside:avoid;break-inside:avoid}
td,th{border:1px solid #444;padding:3px 6px;vertical-align:top;text-align:left}
thead th,.info th{background:#f3f4f6;font-weight:600}
.info th{width:24%}
.num{text-align:right;white-space:nowrap}
tfoot th{background:#f9fafb}
.report-empty{margin:0;font-style:italic;color:#444}
.signs{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-top:16px;text-align:center;page-break-inside:avoid;break-inside:avoid}
.signs .role{font-weight:700}
.signs small{display:block;font-style:italic}
.signs .box{height:28mm}
.notice{max-width:210mm;margin:24px auto;padding:16px;background:#fff;border-left:4px solid #b45309;font-family:Arial,sans-serif}
@media print{body{background:#fff}.toolbar{display:none}.sheet{width:auto;min-height:0;margin:0;padding:0;box-shadow:none}}
</style></head>
<body>
<div class="toolbar">
    <a href="<c:out value='${reportUrl}'/>">Quay lại báo cáo ca</a>
    <c:if test="${not empty activity}"><button type="button" onclick="window.print()">In biên bản (A4)</button></c:if>
</div>
<c:choose>
<c:when test="${not empty error}"><div class="notice" role="alert"><c:out value="${error}"/></div></c:when>
<c:when test="${empty activity}"><div class="notice" role="status">Chưa có dữ liệu báo cáo ca để in.</div></c:when>
<c:otherwise>
<div class="sheet">
    <div class="head">
        <div class="brand">aCRS - Hệ thống cho thuê xe<br><span style="font-weight:400">Báo cáo ca của nhân viên</span></div>
        <div class="nation">CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM<small>Độc lập - Tự do - Hạnh phúc</small></div>
    </div>
    <h1>BÁO CÁO CA TRỰC</h1>
    <p class="sub"><strong><c:out value="${shift.label()}"/></strong> · từ <fmt:formatDate value="${shiftStart}" pattern="HH:mm dd/MM/yyyy"/> đến <fmt:formatDate value="${shiftEnd}" pattern="HH:mm dd/MM/yyyy"/></p>

    <h2>I. Thông tin chung</h2>
    <table class="info">
        <tr><th>Nhân viên</th><td><c:out value="${staffName}"/></td></tr>
        <tr><th>Trạng thái</th><td><c:choose><c:when test="${not empty submitted}"><c:out value="${statusNames[submitted.status()]}"/> · nộp lúc <fmt:formatDate value="${submitted.submittedAt()}" pattern="HH:mm dd/MM/yyyy"/></c:when><c:otherwise>Chưa nộp cho Manager</c:otherwise></c:choose></td></tr>
        <tr><th>Lập lúc</th><td><fmt:formatDate value="${generatedAt}" pattern="HH:mm 'ngày' dd/MM/yyyy"/></td></tr>
        <c:if test="${not empty submitted.staffNote()}"><tr><th>Ghi chú nhân viên</th><td><c:out value="${submitted.staffNote()}"/></td></tr></c:if>
        <c:if test="${not empty submitted.managerNote()}"><tr><th>Ghi chú Manager</th><td><c:out value="${submitted.managerNote()}"/></td></tr></c:if>
    </table>

    <h2>II. Tổng hợp</h2>
    <table class="info">
        <tr><th>Xe đã giao</th><td>${activity.handoverCount()} xe</td><th>Xe đã nhận trả</th><td>${activity.returnCount()} xe</td></tr>
        <tr><th>Tiền đã thu</th><td class="num"><fmt:formatNumber value="${activity.collectedTotal()}" maxFractionDigits="0"/> ₫</td><th>Cọc đã hoàn</th><td class="num"><fmt:formatNumber value="${activity.refundTotal()}" maxFractionDigits="0"/> ₫</td></tr>
        <tr><th>Tổng số việc</th><td colspan="3">${activity.total()}</td></tr>
    </table>

    <%@ include file="shift-report-activity.jspf" %>

    <div class="signs">
        <div><div class="role">NHÂN VIÊN LẬP BÁO CÁO</div><small>(Ký, ghi rõ họ tên)</small><div class="box"></div><c:out value="${staffName}"/></div>
        <div><div class="role">MANAGER XÁC NHẬN</div><small>(Ký, ghi rõ họ tên)</small><div class="box"></div><c:out value="${submitted.reviewerName()}"/></div>
    </div>
</div>
</c:otherwise>
</c:choose>
</body></html>
