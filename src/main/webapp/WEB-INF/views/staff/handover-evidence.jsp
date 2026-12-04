<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="searchUrl" value="/staff/bookings"/>
<%-- Chỉ là đường dẫn trong app; <c:url> bên dưới tự thêm context path một lần. --%>
<c:set var="imageBase" value="/staff/handover-evidence/image"/>
<c:set var="angleNames" value="${{'Front':'Phía trước','Rear':'Phía sau','LeftSide':'Bên trái','RightSide':'Bên phải','Interior':'Nội thất','Undercarriage':'Gầm xe','Engine':'Khoang máy'}}"/>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<title>Biên bản giao xe - Staff Portal</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/booking-search.css?v=5">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/customer-verification.css?v=3">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=1">
<style>
.evidence-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:14px}
.evidence-grid figure{margin:0;border:1px solid var(--border);border-radius:8px;overflow:hidden;background:var(--bg-light)}
.evidence-grid img{display:block;width:100%;height:140px;object-fit:cover}
.evidence-grid figcaption{padding:8px 10px;font-size:13px}
.evidence-missing{display:flex;align-items:center;justify-content:center;height:140px;color:var(--text-muted);font-size:13px}
.evidence-table{width:100%;border-collapse:collapse;font-size:14px}.evidence-table td,.evidence-table th{padding:8px;border-bottom:1px solid var(--border);text-align:left}
</style></head>
<body>
<div class="app-container">
<c:set var="staffPage" value="handover"/><%@ include file="staff-sidebar.jspf" %>
<main class="main-content">
    <%@ include file="staff-topbar.jspf" %>
    <div class="content-area">
        <div class="card verification-card">
            <div class="verification-heading"><h2>Biên bản giao xe &amp; chứng từ</h2><strong>Mã BK: <c:out value="${booking.BookingCode}" default="—"/></strong></div>
            <c:if test="${not empty notice}"><div class="notice" role="status"><c:out value="${notice}"/></div></c:if>
            <c:if test="${not empty error}"><div class="error" role="alert"><c:out value="${error}"/></div></c:if>

            <c:if test="${not empty booking}">
            <div class="verification-summary">
                <div><p class="muted">Khách hàng</p><h3><c:out value="${booking.FullName}"/></h3><p>SĐT: <c:out value="${booking.PhoneNumber}"/></p><p>CCCD: <c:out value="${booking.CitizenId}"/></p></div>
                <div><p class="muted">Xe thực tế giao</p><h3><c:out value="${booking.ModelName}"/></h3><p><c:out value="${booking.LicensePlate}"/></p>
                    <p>Nhận thực tế: <c:choose><c:when test="${not empty booking.ActualPickupDateTime}"><fmt:formatDate value="${booking.ActualPickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></c:when><c:otherwise>—</c:otherwise></c:choose></p></div>
            </div>
            </c:if>

            <c:if test="${not empty inspection}">
            <section class="document-section"><h3>1. Biên bản kiểm tra trước giao xe</h3>
                <table class="evidence-table">
                    <tr><th>Nhân viên lập</th><td><c:out value="${inspection.StaffName}"/></td><th>Thời điểm</th><td><fmt:formatDate value="${inspection.InspectedAt}" pattern="dd/MM/yyyy HH:mm"/></td></tr>
                    <tr><th>Biển số kiểm tra</th><td><c:out value="${inspection.InspectedPlate}"/></td><th>ODO</th><td><fmt:formatNumber value="${inspection.OdoReading}"/> km</td></tr>
                    <tr><th>Nhiên liệu / Pin</th><td><c:out value="${inspection.FuelPercent}"/>%</td><th>Vết xước / hư hỏng cũ</th><td><c:out value="${inspection.ExistingDamage}" default="Không ghi nhận"/></td></tr>
                </table>
                <h4 style="margin:18px 0 10px;">Ảnh xe</h4>
                <div class="evidence-grid">
                    <c:forEach items="${vehicleImages}" var="img">
                        <c:url var="u" value="${imageBase}"><c:param name="bookingId" value="${booking.BookingId}"/><c:param name="key" value="${img.ImageUrl}"/></c:url>
                        <figure><a href="<c:out value='${u}'/>" target="_blank" rel="noopener"><img src="<c:out value='${u}'/>" alt="Ảnh xe ${angleNames[img.PhotoAngle]}" loading="lazy"></a><figcaption><c:out value="${angleNames[img.PhotoAngle]}" default="${img.PhotoAngle}"/></figcaption></figure>
                    </c:forEach>
                </div>
            </section>

            <%-- Không còn ký điện tử: khách ký trên hợp đồng giấy, ảnh "Hợp đồng đã ký" bên dưới là xác nhận của khách.
                 Biên bản cũ có thể còn ảnh chữ ký canvas riêng (CustomerSignature khác ảnh hợp đồng) thì hiện thêm trong mục này. --%>
            <c:set var="hasLegacySignature" value="${not empty inspection.CustomerSignature and fn:startsWith(inspection.CustomerSignature, 'handover/') and inspection.CustomerSignature ne documents.ContractImageUrl}"/>
            <section class="document-section"><h3>2. Chứng từ hợp đồng</h3>
                <c:if test="${not empty documents}"><p class="muted" style="margin-bottom:10px;">Tải lên bởi <c:out value="${documents.UploadedBy}"/> lúc <fmt:formatDate value="${documents.UploadedAt}" pattern="dd/MM/yyyy HH:mm"/>. Khách ký trên hợp đồng giấy, xác nhận hiện trạng xe và tự chịu trách nhiệm với phạt nguội phát sinh trong thời gian thuê.</p></c:if>
                <div class="evidence-grid">
                    <c:forEach items="${['CitizenIdImageUrl:CCCD','LicenseImageUrl:GPLX','ContractImageUrl:Hợp đồng đã ký']}" var="doc">
                        <c:set var="col" value="${doc.split(':')[0]}"/><c:set var="label" value="${doc.split(':')[1]}"/>
                        <figure>
                            <c:choose>
                                <c:when test="${not empty documents[col] and documents[col] ne 'CASHLESS_VIETQR'}">
                                    <c:url var="u" value="${imageBase}"><c:param name="bookingId" value="${booking.BookingId}"/><c:param name="key" value="${documents[col]}"/></c:url>
                                    <a href="<c:out value='${u}'/>" target="_blank" rel="noopener"><img src="<c:out value='${u}'/>" alt="${label}" loading="lazy"></a>
                                </c:when>
                                <c:otherwise><div class="evidence-missing">Chưa có ảnh</div></c:otherwise>
                            </c:choose>
                            <figcaption><c:out value="${label}"/></figcaption>
                        </figure>
                    </c:forEach>
                    <c:if test="${hasLegacySignature}">
                        <c:url var="sig" value="${imageBase}"><c:param name="bookingId" value="${booking.BookingId}"/><c:param name="key" value="${inspection.CustomerSignature}"/></c:url>
                        <figure><a href="<c:out value='${sig}'/>" target="_blank" rel="noopener"><img src="<c:out value='${sig}'/>" alt="Chữ ký khách hàng" loading="lazy"></a><figcaption>Chữ ký trên màn hình (biên bản cũ)</figcaption></figure>
                    </c:if>
                </div>
            </section>

            <section class="document-section"><h3>3. Tiền cọc</h3>
                <p>Cọc yêu cầu: <strong><fmt:formatNumber value="${booking.DepositAmount}" maxFractionDigits="0"/> ₫</strong></p>
                <c:choose>
                    <c:when test="${empty deposits}"><p class="muted">Chưa có giao dịch cọc.</p></c:when>
                    <c:otherwise>
                        <table class="evidence-table"><tr><th>Mã giao dịch</th><th>Hình thức</th><th>Số tiền</th><th>Thời điểm</th></tr>
                            <c:forEach items="${deposits}" var="d"><tr><td><c:out value="${d.TransactionRef}"/></td><td><c:out value="${d.PaymentMethod == 'Cash' || d.PaymentMethod == 'VietQR MBBank' || d.PaymentMethod == 'VietQR' ? 'VietQR MBBank (Cashless)' : d.PaymentMethod}"/></td><td><fmt:formatNumber value="${d.Amount}" maxFractionDigits="0"/> ₫</td><td><fmt:formatDate value="${d.PayDate}" pattern="dd/MM/yyyy HH:mm"/></td></tr></c:forEach>
                        </table>
                    </c:otherwise>
                </c:choose>
            </section>
            </c:if>
            <div class="verification-actions"><a class="btn btn-outline" href="${searchUrl}">Quay lại tra cứu</a>
                <c:if test="${not empty inspection}"><c:url var="printUrl" value="/staff/handover-evidence/print"><c:param name="bookingId" value="${booking.BookingId}"/></c:url>
                    <a class="btn btn-primary" href="<c:out value='${printUrl}'/>" target="_blank" rel="noopener"><i class="fa-solid fa-print"></i> In biên bản A4</a></c:if>
            </div>
        </div>
    </div>
</main></div></body></html>
