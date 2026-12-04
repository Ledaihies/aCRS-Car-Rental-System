<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="searchUrl" value="/staff/bookings"/>
<c:url var="verifyUrl" value="/staff/verification"/>
<c:url var="cssUrl" value="/assets/css/booking-search.css"/>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<title>Xác minh khách hàng - Staff Portal</title><link rel="stylesheet" href="${cssUrl}?v=5">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/customer-verification.css?v=2"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=1">
<script defer src="${pageContext.request.contextPath}/assets/js/customer-verification.js?v=2"></script></head>
<body>
<div class="app-container">
<c:set var="staffPage" value="verification"/><%@ include file="staff-sidebar.jspf" %>
<main class="main-content">
    <%@ include file="staff-topbar.jspf" %>
    <div class="content-area">
        <div class="card verification-card">
            <div class="verification-heading"><h2>Xác minh thông tin khách hàng</h2><strong>Mã BK: <c:out value="${booking.BookingCode}" default="—"/></strong></div>
            <c:if test="${not empty notice}"><div class="notice" role="status"><c:out value="${notice}"/></div></c:if>
            <c:if test="${not empty error}"><div class="error" role="alert"><c:out value="${error}"/></div></c:if>
            <div class="verification-summary">
                <div><p class="muted">Khách hàng theo booking</p><h3><c:out value="${booking.FullName}" default="Chưa chọn booking"/></h3><p>SĐT: <c:out value="${booking.PhoneNumber}" default="—"/></p><p>CCCD/Hộ chiếu: <span id="stored-citizen"><c:out value="${booking.CitizenId}" default="—"/></span></p></div>
                <div><p class="muted">Xe &amp; thời gian thuê</p><h3><c:out value="${booking.ModelName}" default="—"/></h3><p><c:out value="${booking.LicensePlate}"/></p><p>Nhận: <fmt:formatDate value="${booking.PickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></p><p>Trả: <fmt:formatDate value="${booking.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></p></div>
            </div>
            <form id="verification-form" data-return-date="<c:out value='${returnDate}'/>" data-customer-name="<c:out value='${booking.FullName}'/>">
                <fieldset ${canVerify ? '' : 'disabled'}>
                    <section class="document-section"><h3>1. Đối chiếu CCCD / Hộ chiếu bản gốc</h3>
                        <div class="verification-fields">
                            <div class="form-group"><label for="document-name">Họ tên trên giấy tờ</label><input class="form-control" id="document-name" maxlength="100" autocomplete="off"></div>
                            <div class="form-group"><label for="citizen">Số CCCD / Hộ chiếu</label><input class="form-control" id="citizen" maxlength="20" autocomplete="off"></div>
                        </div>
                        <label class="check-row"><input type="checkbox" id="identity-original"> Đã xem bản gốc và đối chiếu ảnh chân dung với người nhận xe.</label>
                        <div class="form-group"><label for="identity-photo">Ảnh CCCD / Hộ chiếu để xem trước</label><input class="form-control" id="identity-photo" type="file" accept="image/jpeg,image/png"><img class="document-preview" id="identity-preview" alt="Ảnh giấy tờ được chọn để đối chiếu" hidden></div>
                    </section>
                    <section class="document-section"><h3>2. Đối chiếu giấy phép lái xe (GPLX)</h3>
                        <div class="verification-fields">
                            <div class="form-group"><label for="license-number">Số GPLX</label><input class="form-control" id="license-number" maxlength="30" autocomplete="off"></div>
                            <div class="form-group"><label for="license-class">Hạng GPLX trên bản gốc</label><input class="form-control" id="license-class" maxlength="20" placeholder="Nhập đúng hạng ghi trên GPLX"></div>
                            <div class="form-group"><label for="license-expiry">Ngày hết hạn GPLX</label><input class="form-control" id="license-expiry" type="date" min="1900-01-01" max="9999-12-31"></div>
                        </div>
                        <label class="check-row"><input type="checkbox" id="license-original"> Đã đối chiếu bản gốc GPLX, họ tên và ảnh chân dung trùng khớp.</label>
                        <label class="check-row"><input type="checkbox" id="license-compatible"> Đã xác nhận hạng GPLX phù hợp với xe thuê.</label>
                        <div class="form-group"><label for="license-photo">Ảnh GPLX để xem trước</label><input class="form-control" id="license-photo" type="file" accept="image/jpeg,image/png"><img class="document-preview" id="license-preview" alt="Ảnh giấy phép lái xe được chọn" hidden></div>
                    </section>
                    <section class="document-section"><h3>3. Kết quả đối chiếu</h3>
                        <div class="decision-options"><label><input type="radio" name="decision" value="verified" checked> Giấy tờ hợp lệ</label><label><input type="radio" name="decision" value="rejected"> Từ chối xác minh</label></div>
                        <div class="form-group"><label for="reason">Ghi chú / Lý do từ chối</label><textarea class="form-control" id="reason" rows="3" maxlength="500" placeholder="Bắt buộc ghi lý do khi từ chối xác minh"></textarea></div>
                    </section>
                    <div id="verification-result" role="status" tabindex="-1" hidden></div>
                    <c:if test="${canVerify}"><c:url var="nextPrecheckUrl" value="/staff/pre-handover"><c:param name="bookingId" value="${booking.BookingId}"/></c:url><p id="verification-next" hidden><a class="btn btn-primary" href="<c:out value='${nextPrecheckUrl}'/>"><i class="fa-solid fa-clipboard-check" aria-hidden="true"></i> Tiếp tục kiểm tra xe trước bàn giao</a></p></c:if>
                    <p class="verification-note">Ảnh ở bước này chỉ để xem trên trình duyệt. Ảnh CCCD/GPLX chính thức được chụp và lưu vào hồ sơ ở bước Bàn giao xe.</p>
                    <div class="verification-actions"><a class="btn btn-outline" href="${searchUrl}">Quay lại tra cứu</a><button class="btn btn-primary" type="button" id="check-verification"><i class="fa-solid fa-check" aria-hidden="true"></i> Kiểm tra thông tin</button></div>
                </fieldset>
                <c:if test="${not canVerify}"><a class="btn btn-outline" href="${searchUrl}">Quay lại tra cứu booking</a></c:if>
            </form>
            <noscript><p class="notice">Bật JavaScript để kiểm tra thông tin đối chiếu và xem trước ảnh.</p></noscript>
        </div>
    </div>
</main></div></body></html>
