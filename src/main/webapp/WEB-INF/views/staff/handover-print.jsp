<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<%-- Chỉ là đường dẫn trong app; <c:url> bên dưới tự thêm context path một lần. --%>
<c:set var="imageBase" value="/staff/handover-evidence/image"/>
<c:url var="evidenceUrl" value="/staff/handover-evidence"><c:param name="bookingId" value="${booking.BookingId}"/></c:url>
<%-- Không còn ký điện tử: chữ ký khách nằm trên hợp đồng giấy (ảnh ContractImageUrl). Biên bản cũ có thể còn chữ ký canvas riêng. --%>
<c:set var="contractKey" value="${documents.ContractImageUrl}"/>
<c:set var="hasContract" value="${not empty contractKey and fn:startsWith(contractKey, 'handover/')}"/>
<c:set var="hasLegacySignature" value="${not empty inspection.CustomerSignature and fn:startsWith(inspection.CustomerSignature, 'handover/') and inspection.CustomerSignature ne contractKey}"/>
<c:set var="angleNames" value="${{'Front':'Phía trước','Rear':'Phía sau','LeftSide':'Bên trái','RightSide':'Bên phải'}}"/>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Biên bản bàn giao xe <c:out value="${booking.BookingCode}"/></title>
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
h2{margin:10px 0 4px;font-size:13.5px;text-transform:uppercase}
table{width:100%;border-collapse:collapse}
td,th{border:1px solid #444;padding:3px 6px;vertical-align:top;text-align:left}
th{width:24%;background:#f3f4f6;font-weight:600}
.photos{display:grid;grid-template-columns:1fr 1fr;gap:6px}
.photos figure{margin:0;border:1px solid #444}
.photos img{display:block;width:100%;height:48mm;object-fit:cover}
.photos .missing{display:flex;align-items:center;justify-content:center;height:48mm;color:#666;font-style:italic}
.photos figcaption{padding:2px 6px;border-top:1px solid #444;text-align:center;font-size:12px}
.pledge{margin:0;padding-left:18px}
.pledge li{margin-bottom:2px}
.signs{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-top:10px;text-align:center;page-break-inside:avoid}
.signs .role{font-weight:700}
.signs small{display:block;font-style:italic}
.signs .box{height:30mm;display:flex;align-items:center;justify-content:center}
.signs .box img{max-height:30mm;max-width:100%}
.doc-photo{display:block;max-width:100%;max-height:110mm;margin:2px auto;object-fit:contain;page-break-inside:avoid;break-inside:avoid}
.notice{max-width:210mm;margin:24px auto;padding:16px;background:#fff;border-left:4px solid #b45309;font-family:Arial,sans-serif}
@media print{body{background:#fff}.toolbar{display:none}.sheet{width:auto;min-height:0;margin:0;padding:0;box-shadow:none}}
</style></head>
<body>
<div class="toolbar">
    <c:if test="${not empty booking}"><a href="<c:out value='${evidenceUrl}'/>">Quay lại chứng từ</a></c:if>
    <c:if test="${not empty inspection}"><button type="button" onclick="window.print()">In biên bản (A4)</button></c:if>
</div>
<c:choose>
<c:when test="${not empty error}"><div class="notice" role="alert"><c:out value="${error}"/></div></c:when>
<c:when test="${empty inspection}"><div class="notice" role="status">Booking chưa được giao xe nên chưa có biên bản để in.</div></c:when>
<c:otherwise>
<div class="sheet">
    <div class="head">
        <div class="brand">aCRS - Hệ thống cho thuê xe<br><span style="font-weight:400">Trạm giao xe: <c:out value="${booking.PickupLocation}"/></span></div>
        <div class="nation">CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM<small>Độc lập - Tự do - Hạnh phúc</small></div>
    </div>
    <h1>BIÊN BẢN BÀN GIAO XE</h1>
    <p class="sub">Mã booking: <strong><c:out value="${booking.BookingCode}"/></strong> · Lập lúc <fmt:formatDate value="${inspection.InspectedAt}" pattern="HH:mm 'ngày' dd/MM/yyyy"/></p>

    <h2>I. Các bên</h2>
    <table>
        <tr><th>Bên giao (aCRS)</th><td>Nhân viên: <c:out value="${inspection.StaffName}"/></td></tr>
        <tr><th>Bên nhận (khách thuê)</th><td><c:out value="${booking.FullName}"/> · SĐT: <c:out value="${booking.PhoneNumber}"/> · CCCD: <c:out value="${booking.CitizenId}" default="—"/><c:if test="${not empty booking.Email}"> · Email: <c:out value="${booking.Email}"/></c:if></td></tr>
    </table>

    <h2>II. Thông tin xe &amp; thời gian thuê</h2>
    <table>
        <tr><th>Mẫu xe</th><td><c:out value="${booking.ModelName}"/></td><th>Biển số</th><td><c:out value="${inspection.InspectedPlate}" default="${booking.LicensePlate}"/></td></tr>
        <tr><th>Màu xe</th><td><c:out value="${booking.Color}" default="—"/></td><th>Nhận xe thực tế</th><td><c:choose><c:when test="${not empty booking.ActualPickupDateTime}"><fmt:formatDate value="${booking.ActualPickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></c:when><c:otherwise>—</c:otherwise></c:choose></td></tr>
        <tr><th>Hẹn trả xe</th><td><fmt:formatDate value="${booking.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></td><th>Nơi trả xe</th><td><c:out value="${booking.ReturnLocation}" default="—"/></td></tr>
    </table>

    <h2>III. Tình trạng xe khi giao</h2>
    <table>
        <tr><th>Số km (ODO)</th><td><fmt:formatNumber value="${inspection.OdoReading}"/> km</td><th>Nhiên liệu / Pin</th><td><c:out value="${inspection.FuelPercent}"/>%</td></tr>
        <tr><th>Ngoại thất, đèn</th><td colspan="3"><c:out value="${inspection.ExteriorDisplay}" default="—"/></td></tr>
        <tr><th>Nội thất, lốp</th><td colspan="3"><c:out value="${inspection.InteriorCondition}" default="—"/></td></tr>
        <tr><th>Hư hỏng có sẵn</th><td colspan="3"><c:out value="${inspection.ExistingDamage}" default="Không ghi nhận"/></td></tr>
        <tr><th>Bàn giao kèm</th><td colspan="3">Chìa khóa xe và giấy tờ xe (đã xác nhận khi giao)</td></tr>
    </table>

    <h2>IV. Ảnh hiện trạng xe</h2>
    <div class="photos">
        <c:forEach items="${['Front','Rear','LeftSide','RightSide']}" var="angle">
            <figure>
                <c:choose>
                    <c:when test="${not empty printImages[angle]}">
                        <c:url var="u" value="${imageBase}"><c:param name="bookingId" value="${booking.BookingId}"/><c:param name="key" value="${printImages[angle]}"/></c:url>
                        <img src="<c:out value='${u}'/>" alt="Ảnh xe ${angleNames[angle]}">
                    </c:when>
                    <c:otherwise><div class="missing">Không có ảnh</div></c:otherwise>
                </c:choose>
                <figcaption><c:out value="${angleNames[angle]}"/></figcaption>
            </figure>
        </c:forEach>
    </div>

    <h2>V. Tiền cọc</h2>
    <table>
        <tr><th>Cọc theo booking</th><td><fmt:formatNumber value="${booking.DepositAmount}" maxFractionDigits="0"/> ₫</td></tr>
        <tr><th>Đã thu</th><td>
            <c:choose>
                <c:when test="${empty deposits}">Chưa ghi nhận giao dịch cọc</c:when>
                <c:otherwise><c:forEach items="${deposits}" var="d" varStatus="st"><fmt:formatNumber value="${d.Amount}" maxFractionDigits="0"/> ₫ (<c:out value="${d.PaymentMethod == 'Cash' || d.PaymentMethod == 'VietQR MBBank' || d.PaymentMethod == 'VietQR' ? 'VietQR MBBank (Cashless)' : d.PaymentMethod}"/>, <fmt:formatDate value="${d.PayDate}" pattern="dd/MM/yyyy HH:mm"/>)<c:if test="${not st.last}">; </c:if></c:forEach></c:otherwise>
            </c:choose>
        </td></tr>
    </table>

    <h2>VI. Chứng từ kèm theo</h2>
    <table>
        <tr><th>Hợp đồng thuê xe đã ký</th><td>
            <c:choose>
                <c:when test="${hasContract}">
                    <c:url var="contractSrc" value="${imageBase}"><c:param name="bookingId" value="${booking.BookingId}"/><c:param name="key" value="${contractKey}"/></c:url>
                    <img class="doc-photo" src="<c:out value='${contractSrc}'/>" alt="Ảnh hợp đồng thuê xe có chữ ký khách hàng">
                </c:when>
                <c:otherwise>Chưa có ảnh hợp đồng đã ký</c:otherwise>
            </c:choose>
        </td></tr>
    </table>

    <h2>VII. Cam kết của khách thuê</h2>
    <ol class="pledge">
        <li>Tôi đã kiểm tra và đồng ý với tình trạng xe, chỉ số ODO, mức nhiên liệu và hình ảnh ghi nhận trong biên bản này.</li>
        <li>Tôi chịu hoàn toàn trách nhiệm pháp lý đối với mọi vi phạm giao thông đường bộ và <strong>phạt nguội</strong> (phạt qua camera giám sát giao thông) phát sinh trong thời gian thuê xe (BR-81).</li>
    </ol>

    <div class="signs">
        <div><div class="role">ĐẠI DIỆN BÊN GIAO</div><small>(Nhân viên aCRS)</small><div class="box"></div><c:out value="${inspection.StaffName}"/></div>
        <div><div class="role">BÊN NHẬN XE</div><small>(Ký, ghi rõ họ tên)</small>
            <div class="box">
                <%-- Biên bản cũ còn chữ ký canvas riêng thì in kèm; biên bản mới để trống cho khách ký tay trên bản in. --%>
                <c:if test="${hasLegacySignature}">
                    <c:url var="sig" value="${imageBase}"><c:param name="bookingId" value="${booking.BookingId}"/><c:param name="key" value="${inspection.CustomerSignature}"/></c:url>
                    <img src="<c:out value='${sig}'/>" alt="Chữ ký khách hàng">
                </c:if>
            </div>
            <c:out value="${booking.FullName}"/>
        </div>
    </div>

</div>
</c:otherwise>
</c:choose>
</body></html>
