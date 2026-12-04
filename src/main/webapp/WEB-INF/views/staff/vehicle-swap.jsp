<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="searchUrl" value="/staff/bookings"/>
<c:url var="swapUrl" value="/staff/vehicle-swap"/>
<c:url var="handoverUrl" value="/staff/handover"><c:param name="bookingId" value="${booking.BookingId}"/></c:url>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<title>Đổi xe tại bãi - Staff Portal</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/booking-search.css?v=5">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/customer-verification.css?v=3">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=1">
<style>
.swap-table{width:100%;border-collapse:collapse;font-size:14px}.swap-table td,.swap-table th{padding:8px;border-bottom:1px solid var(--border);text-align:left}
.swap-table label{display:flex;align-items:center;gap:8px;cursor:pointer}
.swap-reasons{display:flex;flex-direction:column;gap:8px;margin:8px 0 16px}
.swap-reasons label{display:flex;gap:8px;align-items:flex-start;cursor:pointer}
.swap-reasons small{display:block;color:var(--text-muted)}
</style></head>
<body>
<div class="app-container">
<c:set var="staffPage" value="handover"/><%@ include file="staff-sidebar.jspf" %>
<main class="main-content">
    <%@ include file="staff-topbar.jspf" %>
    <div class="content-area">
        <div class="card verification-card">
            <div class="verification-heading"><h2>Đổi xe tại bãi</h2><strong>Mã BK: <c:out value="${booking.BookingCode}" default="—"/></strong></div>
            <c:if test="${not empty error}"><div class="error" role="alert"><c:out value="${error}"/></div></c:if>
            <c:if test="${not empty notice}"><div class="notice" role="status"><c:out value="${notice}"/></div></c:if>

            <c:if test="${not empty booking}">
            <div class="verification-summary">
                <div><p class="muted">Khách hàng</p><h3><c:out value="${booking.FullName}"/></h3><p>SĐT: <c:out value="${booking.PhoneNumber}"/></p>
                    <p>Nhận xe: <fmt:formatDate value="${booking.PickupDateTime}" pattern="dd/MM/yyyy HH:mm"/> · Trả: <fmt:formatDate value="${booking.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></p></div>
                <div><p class="muted">Xe đang gán</p><h3><c:out value="${booking.ModelName}"/></h3><p><c:out value="${booking.LicensePlate}"/> · <c:out value="${booking.Color}"/></p>
                    <p>Bãi: <c:out value="${booking.ParkingLocation}"/> · Trạng thái: <c:out value="${booking.VehicleStatus}"/></p></div>
            </div>

            <c:if test="${canSwap}">
            <form method="post" action="${swapUrl}">
                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.handoverCsrf}'/>">
                <input type="hidden" name="bookingId" value="${booking.BookingId}">
                <input type="hidden" name="currentVehicleId" value="${booking.VehicleId}">

                <section class="document-section"><h3>1. Lý do đổi xe</h3>
                    <div class="swap-reasons">
                        <c:forEach items="${reasons}" var="r">
                            <label><input type="radio" name="reason" value="${r}" required ${param.reason == r.name() ? 'checked' : ''}>
                                <span><strong><c:out value="${r.label}"/></strong>
                                    <small><c:out value="${r == 'VEHICLE_ISSUE' ? 'Xe cũ chuyển sang Bảo dưỡng (Maintenance).' : 'Xe cũ được trả về trạng thái Sẵn sàng.'}"/></small></span></label>
                        </c:forEach>
                    </div>
                </section>

                <section class="document-section"><h3>2. Chọn xe thay thế (cùng mẫu xe, cùng bãi)</h3>
                    <c:choose>
                        <c:when test="${empty candidates}"><p class="muted">Không có xe cùng mẫu đang sẵn sàng tại bãi trong thời gian thuê. Liên hệ quản lý để xử lý.</p></c:when>
                        <c:otherwise>
                            <table class="swap-table">
                                <tr><th>Biển số</th><th>Màu</th><th>ODO</th><th>Nhiên liệu / Pin</th></tr>
                                <c:forEach items="${candidates}" var="v">
                                    <tr><td><label><input type="radio" name="newVehicleId" value="${v.VehicleId}" required ${param.newVehicleId == v.VehicleId ? 'checked' : ''}> <strong><c:out value="${v.LicensePlate}"/></strong></label></td>
                                        <td><c:out value="${v.Color}"/></td><td><fmt:formatNumber value="${v.CurrentOdo}"/> km</td><td><c:out value="${v.CurrentFuelPercent}"/>%</td></tr>
                                </c:forEach>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </section>

                <div class="verification-actions">
                    <a class="btn btn-outline" href="<c:out value='${handoverUrl}'/>">Quay lại giao xe</a>
                    <c:if test="${not empty candidates}"><button type="submit" class="btn btn-primary"><i class="fa-solid fa-right-left"></i> Xác nhận đổi xe</button></c:if>
                </div>
            </form>
            </c:if>
            </c:if>
            <c:if test="${empty booking or not canSwap}"><div class="verification-actions"><a class="btn btn-outline" href="${searchUrl}">Quay lại tra cứu</a></div></c:if>
        </div>
    </div>
</main></div></body></html>
