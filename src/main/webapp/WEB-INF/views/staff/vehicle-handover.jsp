<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="searchUrl" value="/staff/bookings"/><c:url var="handoverUrl" value="/staff/handover"/>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<title>Giao xe · Staff Portal</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/booking-search.css?v=5">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/pre-handover.css?v=5">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=1">
<style>
    :root { --border-color:#E4E4E7; --primary-color:#111111; --bg-main:#FAFAFA; --text-muted:#71717A; }
    .handover-card h2, .handover-card h3, .handover-card h4 { margin:0; }
    .handover-card .form-control { font-family:'Inter',sans-serif; }
    .photo-btn { padding:4px 10px; font-size:12px; cursor:pointer; margin:0; }
    .photo-preview:not(:empty) { margin:10px 0 0 33px; }
    .photo-preview img { height:90px; max-width:160px; object-fit:cover; border-radius:6px; border:1px solid var(--border-color); }
    .photo-grid { display:grid; grid-template-columns:repeat(5,1fr); gap:10px; margin:12px 0 0 33px; }
    .photo-slot { display:flex; flex-direction:column; align-items:center; gap:4px; cursor:pointer; }
    .photo-slot-img { width:100%; aspect-ratio:4/3; display:flex; align-items:center; justify-content:center; border:1.5px dashed #CBD5E1; border-radius:6px; background:#fff; color:var(--text-muted); overflow:hidden; }
    .photo-slot-img:has(img) { border-style:solid; border-color:#93C5FD; }
    .photo-slot-img img { width:100%; height:100%; object-fit:cover; }
    .photo-slot small { color:var(--text-muted); font-size:12px; }
    @media (max-width:640px) { .photo-grid { grid-template-columns:repeat(3,1fr); margin-left:0; } }
</style>
</head>
<body>
<div class="app-container">
<c:set var="staffPage" value="handover"/><%@ include file="staff-sidebar.jspf" %>
<main class="main-content">
    <%@ include file="staff-topbar.jspf" %>
    <div class="content-area">
        <c:if test="${not empty error}"><div class="banner error" role="alert" style="max-width:800px;margin:0 auto 16px;"><c:out value="${error}"/></div></c:if>
        <c:if test="${not empty notice}"><div class="banner" role="status" style="max-width:800px;margin:0 auto 16px;"><c:out value="${notice}"/></div></c:if>
        <c:if test="${param.done == '1' && handedOver && empty error}"><div class="banner success" role="status" style="max-width:800px;margin:0 auto 16px;">Đã giao xe. Booking chuyển sang trạng thái Đang thuê.</div></c:if>
        <c:if test="${param.swapped == '1' && empty error}"><div class="banner success" role="status" style="max-width:800px;margin:0 auto 16px;"><i class="fa-solid fa-right-left"></i> Đã đổi xe. Booking đang gán xe <strong><c:out value="${booking.LicensePlate}"/></strong>.</div></c:if>
        <c:url var="swapUrl" value="/staff/vehicle-swap"><c:param name="bookingId" value="${booking.BookingId}"/></c:url>
        <c:if test="${param.depositSuccess == '1'}">
            <div class="banner success" role="status" style="max-width:800px;margin:0 auto 16px;">
                <i class="fa-solid fa-circle-check"></i> Đã ghi nhận thu tiền cọc thành công! Mời tiếp tục thực hiện biên bản bàn giao xe dưới đây.
            </div>
        </c:if>

        <c:choose>
        <c:when test="${empty booking}">
            <div class="card" style="max-width:900px;margin:0 auto;">
                <h2 style="font-size: 18px; margin-bottom: 16px;">Danh sách xe chờ giao</h2>
                <c:choose>
                    <c:when test="${empty pendingBookings}">
                        <div style="text-align:center; padding: 40px; color:#71717a;">
                            <p>Hiện không có xe nào đang chờ giao.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div style="overflow-x: auto;">
                            <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 14px;">
                                <thead>
                                    <tr style="border-bottom: 1px solid #e5e7eb; color: #6b7280;">
                                        <th style="padding: 12px 8px; font-weight: 600;">MÃ BOOKING</th>
                                        <th style="padding: 12px 8px; font-weight: 600;">KHÁCH HÀNG</th>
                                        <th style="padding: 12px 8px; font-weight: 600;">XE</th>
                                        <th style="padding: 12px 8px; font-weight: 600;">NHẬN XE</th>
                                        <th style="padding: 12px 8px; font-weight: 600;">THAO TÁC</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${pendingBookings}">
                                        <tr style="border-bottom: 1px solid #f3f4f6;">
                                            <td style="padding: 12px 8px; font-weight: bold;">${item.bookingCode}</td>
                                            <td style="padding: 12px 8px;">
                                                <div style="font-weight: 500;">${item.customerName}</div>
                                                <div style="color: #6b7280; font-size: 12px;">${item.customerPhone}</div>
                                            </td>
                                            <td style="padding: 12px 8px; color: #374151;">${item.carName}</td>
                                            <td style="padding: 12px 8px; color: #374151;">
                                                <fmt:formatDate value="${item.pickupDateTime}" pattern="dd/MM/yyyy HH:mm" />
                                            </td>
                                            <td style="padding: 12px 8px;">
                                                <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${item.bookingId}" 
                                                   style="background:#111; color:#fff; padding: 6px 12px; border-radius: 4px; text-decoration: none; font-size: 13px; font-weight: 500;">
                                                    Làm thủ tục giao
                                                </a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </c:when>

        <c:when test="${handedOver}">
            <div class="card" style="max-width:800px;margin:0 auto;text-align:center;">
                <h2>Xe đã được giao</h2>
                <c:choose>
                    <c:when test="${booking.BookingStatus == 'InProgress'}">
                        <p style="color:var(--text-muted);margin:12px 0 20px;">Booking <strong><c:out value="${booking.BookingCode}"/></strong> đang được thuê. Không thể giao lại.</p>
                        <c:url var="returnUrl" value="/staff/return-inspection"><c:param name="bookingId" value="${booking.BookingId}"/></c:url>
                        <a href="<c:out value='${returnUrl}'/>" class="btn btn-primary" style="text-decoration:none;display:inline-block;padding:10px 20px;margin-right:8px;"><i class="fa-solid fa-rotate-left" aria-hidden="true"></i> Trả xe</a>
                    </c:when>
                    <c:otherwise>
                        <p style="color:var(--text-muted);margin:12px 0 20px;">Booking <strong><c:out value="${booking.BookingCode}"/></strong> đã hoàn tất. Không thể giao lại.</p>
                    </c:otherwise>
                </c:choose>
                <c:url var="evidenceUrl" value="/staff/handover-evidence"><c:param name="bookingId" value="${booking.BookingId}"/></c:url>
                <a href="<c:out value='${evidenceUrl}'/>" class="btn btn-outline" style="text-decoration:none;display:inline-block;padding:10px 20px;margin-right:8px;"><i class="fa-solid fa-file-signature" aria-hidden="true"></i> Biên bản &amp; chứng từ</a>
                <a href="${searchUrl}" class="btn btn-outline" style="text-decoration:none;display:inline-block;padding:10px 20px;">Quay lại tra cứu</a>
            </div>
        </c:when>

        <c:when test="${not canHandover}">
            <div class="card" style="max-width:800px;margin:0 auto;">
                <h2>Chưa thể giao xe</h2>
                <ul style="margin:16px 0;padding-left:20px;color:var(--danger);">
                    <c:forEach items="${blockers}" var="b"><li style="margin-bottom:6px;"><c:out value="${b}"/></li></c:forEach>
                </ul>
                <a href="${searchUrl}" class="btn btn-outline" style="text-decoration:none;display:inline-block;padding:10px 20px;">Quay lại tra cứu</a>
                <c:if test="${booking.BookingStatus == 'Confirmed'}"><a href="<c:out value='${swapUrl}'/>" class="btn btn-outline" style="text-decoration:none;display:inline-block;padding:10px 20px;margin-left:8px;"><i class="fa-solid fa-right-left" aria-hidden="true"></i> Đổi xe tại bãi</a></c:if>
            </div>
        </c:when>

        <c:otherwise>
            <!-- THANH TIẾN TRÌNH 2 BƯỚC (STEPPER) -->
            <div style="max-width:800px; margin:0 auto 20px; background:#fff; border:1px solid var(--border-color); border-radius:10px; padding:14px 24px; display:flex; justify-content:space-around; align-items:center;">
                <!-- BƯỚC 1: Luôn có thể quay lại bất cứ lúc nào -->
                <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${booking.BookingId}&step=deposit" 
                   title="Xem / Chỉnh sửa thông tin cọc"
                   style="text-decoration:none; display:flex; align-items:center; gap:10px;">
                    <span style="width:30px; height:30px; border-radius:50%; display:inline-flex; align-items:center; justify-content:center; font-weight:700; font-size:13px; ${depositPaid ? 'background:#10B981; color:#fff;' : (currentStep == 'deposit' ? 'background:#2563EB; color:#fff;' : 'background:#E5E7EB; color:#6B7280;')}">
                        <c:choose><c:when test="${depositPaid}"><i class="fa-solid fa-check"></i></c:when><c:otherwise>1</c:otherwise></c:choose>
                    </span>
                    <div>
                        <div style="font-weight:700; font-size:13px; ${currentStep == 'deposit' ? 'color:#2563EB;' : (depositPaid ? 'color:#10B981;' : 'color:#6B7280;')}">Bước 1: Thu tiền cọc</div>
                        <div style="font-size:11.5px; color:#6B7280;">
                            <c:choose>
                                <c:when test="${depositPaid}"><span style="color:#059669; font-weight:600;"><i class="fa-solid fa-circle-check"></i> Đã thu cọc (Xem lại)</span></c:when>
                                <c:otherwise>VietQR MBBank</c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </a>
                <div style="width:60px; height:2px; ${depositPaid ? 'background:#10B981;' : 'background:#E5E7EB;'}"></div>
                <!-- BƯỚC 2: Chỉ bấm được khi đã thanh toán cọc -->
                <c:choose>
                    <c:when test="${depositPaid}">
                        <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${booking.BookingId}&step=handover" 
                           style="text-decoration:none; display:flex; align-items:center; gap:10px; cursor:pointer;">
                            <span style="width:30px; height:30px; border-radius:50%; display:inline-flex; align-items:center; justify-content:center; font-weight:700; font-size:13px; ${currentStep == 'handover' ? 'background:#2563EB; color:#fff;' : 'background:#E5E7EB; color:#6B7280;'}">
                                2
                            </span>
                            <div>
                                <div style="font-weight:700; font-size:13px; ${currentStep == 'handover' ? 'color:#2563EB;' : 'color:#6B7280;'}">Bước 2: Thủ tục giao xe</div>
                                <div style="font-size:11.5px; color:#6B7280;">Biên bản &amp; Giao chìa khóa</div>
                            </div>
                        </a>
                    </c:when>
                    <c:otherwise>
                        <div style="display:flex; align-items:center; gap:10px; cursor:not-allowed; opacity:0.55;" title="Chưa thể vào Bước 2: Cần hoàn tất đóng cọc ở Bước 1">
                            <span style="width:30px; height:30px; border-radius:50%; display:inline-flex; align-items:center; justify-content:center; font-weight:700; font-size:13px; background:#E5E7EB; color:#9CA3AF;">
                                2
                            </span>
                            <div>
                                <div style="font-weight:700; font-size:13px; color:#9CA3AF;">Bước 2: Thủ tục giao xe</div>
                                <div style="font-size:11.5px; color:#9CA3AF;"><i class="fa-solid fa-lock" style="margin-right:3px;"></i> Khóa (Cần nộp cọc trước)</div>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <style>
            @keyframes vqrPulse {
                0% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(22, 163, 74, 0.7); }
                70% { transform: scale(1.1); box-shadow: 0 0 0 8px rgba(22, 163, 74, 0); }
                100% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(22, 163, 74, 0); }
            }
            .vqr-pulse-dot {
                animation: vqrPulse 1.8s infinite;
            }
            </style>

            <c:choose>
            <%-- ============================================================== --%>
            <%-- BƯỚC 1: MÀN HÌNH THANH TOÁN TIỀN CỌC TRƯỚC                       --%>
            <%-- ============================================================== --%>
            <c:when test="${currentStep == 'deposit'}">
            <form method="post" action="${handoverUrl}" id="depositForm">
                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.handoverCsrf}'/>">
                <input type="hidden" name="bookingId" value="${booking.BookingId}">
                <input type="hidden" name="action" value="confirm_deposit">

                <div class="card handover-card" style="max-width:800px;margin:0 auto;">
                    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--border-color);padding-bottom:16px;margin-bottom:20px;">
                        <div>
                            <span style="background:#eff6ff; color:#1d4ed8; padding:3px 10px; border-radius:4px; font-size:12px; font-weight:700; margin-bottom:6px; display:inline-block;">BƯỚC 1 / 2</span>
                            <h2 style="margin:0; font-size:20px;">Thanh toán tiền cọc xe (VietQR)</h2>
                        </div>
                        <span style="font-weight:bold;color:var(--primary-color);">Mã BK: <c:out value="${booking.BookingCode}"/></span>
                    </div>

                    <c:if test="${depositPaid}">
                        <!-- Banner nếu đã thu cọc -->
                        <div style="background:#ecfdf5; border:1.5px solid #a7f3d0; border-radius:8px; padding:12px 16px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                            <div style="color:#065f46; font-size:13.5px;">
                                <i class="fa-solid fa-circle-check" style="color:#10b981; font-size:16px; margin-right:6px;"></i>
                                <strong>Đơn này đã thanh toán cọc thành công!</strong> (Đã ghi nhận giao dịch vào hệ thống).
                            </div>
                            <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${booking.BookingId}&step=handover" class="btn btn-primary" style="padding:8px 18px; font-size:13px; text-decoration:none; border-radius:6px;">
                                <i class="fa-solid fa-arrow-right"></i> Tiếp tục làm thủ tục giao xe
                            </a>
                        </div>
                    </c:if>

                    <c:if test="${not depositPaid}">
                        <!-- Card trạng thái lắng nghe chuyển khoản tự động -->
                        <div id="vqrListeningCard" style="background:#f0fdf4; border:1.5px solid #86efac; border-radius:10px; padding:16px 20px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:14px; transition:all 0.3s ease;">
                            <div style="display:flex; align-items:center; gap:12px;">
                                <span class="vqr-pulse-dot" style="width:14px; height:14px; border-radius:50%; background:#16a34a; display:inline-block;"></span>
                                <div>
                                    <div id="vqrStatusTitle" style="font-weight:700; color:#14532d; font-size:14.5px;">
                                        Đang chờ khách quét mã VietQR chuyển khoản vào MBBank...
                                    </div>
                                    <div id="vqrStatusSubtitle" style="font-size:12.5px; color:#15803d; margin-top:3px;">
                                        Hệ thống sẽ <strong style="text-decoration:underline;">tự động nhận diện sau <span id="vqrAutoSeconds" style="font-size:15px; color:#dc2626; font-weight:800;">8</span> giây</strong> và tự động nhảy sang Bước 2.
                                    </div>
                                </div>
                            </div>
                            <div style="display:flex; align-items:center; gap:10px;">
                                <button type="button" id="btnQuickConfirm" class="btn" style="padding:10px 20px; font-size:13.5px; font-weight:700; border-radius:6px; background:#16a34a; border:none; color:#fff; cursor:pointer; display:inline-flex; align-items:center; gap:8px; box-shadow:0 2px 8px rgba(22,163,74,0.3);">
                                    <i class="fa-solid fa-bolt"></i> Khách đã chuyển (Xác thực ngay)
                                </button>
                            </div>
                        </div>
                    </c:if>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:24px;">
                        <div style="background:var(--bg-main);padding:15px;border-radius:8px;">
                            <p style="margin-bottom:8px;"><small style="color:var(--text-muted);">Khách hàng thuê xe</small></p>
                            <h4 style="margin-bottom:4px;"><c:out value="${booking.FullName}"/></h4>
                            <p style="margin:2px 0;">SĐT: <c:out value="${booking.PhoneNumber}"/></p>
                            <p style="margin:2px 0;">CCCD: <strong style="letter-spacing:0.5px;"><c:out value="${booking.CitizenId}"/></strong></p>
                        </div>
                        <div style="background:var(--bg-main);padding:15px;border-radius:8px;">
                            <p style="margin-bottom:8px;"><small style="color:var(--text-muted);">Thông tin xe thuê</small></p>
                            <h4 style="margin-bottom:4px;"><c:out value="${booking.ModelName}"/></h4>
                            <p style="margin:2px 0;">Biển số: <strong><c:out value="${booking.LicensePlate}"/></strong></p>
                            <p style="margin:2px 0; color:#2563eb; font-weight:700; font-size:15px;">
                                Tiền cọc: <fmt:formatNumber value="${booking.DepositAmount}" type="number"/> VNĐ
                            </p>
                        </div>
                    </div>

                    <!-- Khung VietQR chuyển cọc -->
                    <div style="background:#f0f9ff; border:2px solid #93c5fd; border-radius:12px; padding:20px; margin-bottom:24px;">
                        <div style="font-weight:700; color:#1e3a8a; font-size:15px; margin-bottom:12px; display:flex; align-items:center; gap:8px;">
                            <i class="fa-solid fa-qrcode" style="font-size:18px;"></i> Quét mã VietQR chuyển khoản cọc (100% Không dùng tiền mặt):
                        </div>
                        <div style="display:flex; gap:24px; align-items:center; flex-wrap:wrap; background:#fff; padding:16px; border-radius:10px; border:1px solid #bfdbfe;">
                            <div style="text-align:center;">
                                <fmt:formatNumber var="vqrAmount" value="${booking.DepositAmount}" pattern="#" maxFractionDigits="0"/>
                                <img src="https://api.vietqr.io/image/970422-0334972189-compact2.jpg?amount=${vqrAmount}&addInfo=COC%20XE%20${booking.BookingCode}&accountName=HOANG%20PHUC%20BINH" 
                                     alt="VietQR Chuyển khoản Cọc" style="width:160px; height:160px; border-radius:8px; border:1px solid #e2e8f0; box-shadow:0 2px 8px rgba(0,0,0,0.06);">
                                <div style="font-size:11px; color:#64748b; margin-top:6px; font-weight:600;"><i class="fa-solid fa-mobile-screen"></i> Quét bằng mọi App Ngân hàng</div>
                            </div>
                            <div style="flex:1; min-width:240px; font-size:13.5px; line-height:1.7;">
                                <div>Ngân hàng thụ hưởng: <strong style="color:#0f172a;">MBBank (Ngân hàng Quân Đội)</strong></div>
                                <div>Số tài khoản: <strong style="color:#1e3a8a; font-size:15px; letter-spacing:0.5px;">0334972189</strong></div>
                                <div>Chủ tài khoản: <strong style="color:#0f172a; text-transform:uppercase;">HOANG PHUC BINH</strong></div>
                                <div>Số tiền cọc: <strong style="color:#2563eb; font-size:16px;"><fmt:formatNumber value="${booking.DepositAmount}" type="number" /> VNĐ</strong></div>
                                <div>Nội dung CK: <strong style="color:#dc2626; font-size:14.5px;">COC XE ${booking.BookingCode}</strong></div>
                                <div style="margin-top:8px; font-size:12px; color:#16a34a; background:#f0fdf4; padding:6px 10px; border-radius:6px; display:inline-block; border:1px solid #bbf7d0;">
                                    <i class="fa-solid fa-shield-check"></i> Tiền cọc được giữ an toàn và hoàn trả 100% tự động qua Napas 24/7 khi khách trả xe.
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Khung nhập STK nhận hoàn cọc của khách (Không yêu cầu tải ảnh) -->
                    <div style="background:#f8fafc; border:1px solid #cbd5e1; border-radius:10px; padding:18px; margin-bottom:24px;">
                        <div style="font-weight:700; color:#0f172a; margin-bottom:10px; font-size:13.5px; display:flex; align-items:center; gap:8px;">
                            <i class="fa-solid fa-building-columns" style="color:#2563eb;"></i> Khai báo STK khách hàng nhận lại tiền cọc (Fintech Napas 24/7 Payout):
                        </div>
                        <div style="display:grid; grid-template-columns:1fr 1fr 1fr; gap:12px;">
                            <div>
                                <label style="font-size:12px; color:#475569; display:block; margin-bottom:4px; font-weight:600;">Ngân hàng thụ hưởng</label>
                                <input type="text" name="refundBankName" class="form-control" style="width:100%; padding:8px 12px; font-size:13px; border:1px solid #cbd5e1; border-radius:6px; box-sizing:border-box;" placeholder="VD: Vietcombank, MBBank..." value="${empty settlement.refundBankName ? 'MBBank' : settlement.refundBankName}" required>
                            </div>
                            <div>
                                <label style="font-size:12px; color:#475569; display:block; margin-bottom:4px; font-weight:600;">Số tài khoản nhận cọc</label>
                                <input type="text" name="refundAccountNumber" class="form-control" style="width:100%; padding:8px 12px; font-size:13px; border:1px solid #cbd5e1; border-radius:6px; box-sizing:border-box;" placeholder="Nhập số tài khoản..." value="${empty settlement.refundAccountNumber ? '0334972189' : settlement.refundAccountNumber}" required>
                            </div>
                            <div>
                                <label style="font-size:12px; color:#475569; display:block; margin-bottom:4px; font-weight:600;">Tên chủ tài khoản</label>
                                <input type="text" name="refundAccountHolder" class="form-control" style="width:100%; padding:8px 12px; font-size:13px; border:1px solid #cbd5e1; border-radius:6px; box-sizing:border-box;" placeholder="VD: NGUYEN VAN A" value="${empty settlement.refundAccountHolder ? 'HOANG PHUC BINH' : settlement.refundAccountHolder}" required>
                            </div>
                        </div>
                        <small style="color:#64748b; font-size:11.5px; display:block; margin-top:8px;">
                            * Hệ thống áp dụng chuyển khoản điện tử, không cần tải ảnh biên lai cọc. Tiền cọc sẽ tự động hoàn về STK này.
                        </small>
                    </div>

                    <div style="display:flex; justify-content:space-between; align-items:center;">
                        <a href="${searchUrl}" class="btn btn-outline" style="text-decoration:none; display:inline-block; padding:10px 20px;">Quay lại tra cứu</a>
                        <c:choose>
                            <c:when test="${depositPaid}">
                                <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${booking.BookingId}&step=handover" class="btn btn-primary" style="padding:12px 28px; font-size:15px; font-weight:700; border-radius:8px; text-decoration:none;">
                                    <i class="fa-solid fa-arrow-right"></i> Tiếp tục làm thủ tục giao xe
                                </a>
                            </c:when>
                            <c:otherwise>
                                <button type="button" class="btn" style="padding:12px 28px; font-size:14px; font-weight:600; border-radius:8px; background:#9ca3af; color:#fff; cursor:not-allowed;" disabled id="btnDisabledNext">
                                    <i class="fa-solid fa-lock"></i> Chưa thể sang Bước 2 (Chờ nhận tiền cọc)
                                </button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </form>

            <script>
            (function() {
                var isDepositPaid = ${depositPaid};
                var bookingId = '${booking.BookingId}';
                var contextPath = '${pageContext.request.contextPath}';

                if (!isDepositPaid) {
                    var countdown = 8;
                    var countEl = document.getElementById("vqrAutoSeconds");
                    var countdownTimer = setInterval(function() {
                        countdown--;
                        if (countEl) countEl.textContent = countdown;
                        if (countdown <= 0) {
                            clearInterval(countdownTimer);
                            triggerConfirm();
                        }
                    }, 1000);

                    var pollTimer = setInterval(function() {
                        fetch(contextPath + '/staff/handover?bookingId=' + bookingId + '&action=check_deposit_status')
                            .then(function(res) { return res.json(); })
                            .then(function(data) {
                                if (data && data.paid) {
                                    clearInterval(pollTimer);
                                    clearInterval(countdownTimer);
                                    handleSuccessTransition();
                                }
                            })
                            .catch(function(e) { console.warn("Lỗi kiểm tra cọc:", e); });
                    }, 2000);

                    var btnQuick = document.getElementById("btnQuickConfirm");
                    if (btnQuick) {
                        btnQuick.addEventListener("click", function() {
                            clearInterval(countdownTimer);
                            triggerConfirm();
                        });
                    }

                    function triggerConfirm() {
                        if (btnQuick) {
                            btnQuick.disabled = true;
                            btnQuick.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang xác thực với MBBank...';
                        }
                        var form = document.getElementById("depositForm");
                        var refundBankName = form ? form.querySelector("[name=refundBankName]").value : "";
                        var refundAccountNumber = form ? form.querySelector("[name=refundAccountNumber]").value : "";
                        var refundAccountHolder = form ? form.querySelector("[name=refundAccountHolder]").value : "";

                        // Ghi nhận cọc là thao tác GHI dữ liệu: gửi POST kèm CSRF token (lấy từ input ẩn của depositForm).
                        var body = new URLSearchParams();
                        body.append('bookingId', bookingId);
                        body.append('action', 'confirm_deposit_ajax');
                        body.append('csrf', form ? form.querySelector("[name=csrf]").value : '');
                        body.append('refundBankName', refundBankName);
                        body.append('refundAccountNumber', refundAccountNumber);
                        body.append('refundAccountHolder', refundAccountHolder);

                        fetch(contextPath + '/staff/handover', { method: 'POST', body: body })
                            .then(function(res) { return res.json(); })
                            .then(function(data) {
                                if (data && data.success) {
                                    clearInterval(pollTimer);
                                    handleSuccessTransition();
                                } else {
                                    if (btnQuick) {
                                        btnQuick.disabled = false;
                                        btnQuick.innerHTML = '<i class="fa-solid fa-bolt"></i> Thử lại xác thực';
                                    }
                                }
                            })
                            .catch(function(err) {
                                console.error("Lỗi xác thực cọc:", err);
                                if (btnQuick) {
                                    btnQuick.disabled = false;
                                    btnQuick.innerHTML = '<i class="fa-solid fa-bolt"></i> Thử lại xác thực';
                                }
                            });
                    }

                    function handleSuccessTransition() {
                        var title = document.getElementById("vqrStatusTitle");
                        var sub = document.getElementById("vqrStatusSubtitle");
                        var card = document.getElementById("vqrListeningCard");
                        if (title) title.innerHTML = '<i class="fa-solid fa-circle-check" style="color:#059669;"></i> [MBBANK THÔNG BÁO] ĐÃ NHẬN TIỀN CỌC THÀNH CÔNG!';
                        if (sub) sub.innerHTML = '<strong style="color:#047857;">Giao dịch VietQR MBBank đã hoàn tất. Đang tự động chuyển sang Bước 2 (Biên bản bàn giao xe)...</strong>';
                        if (card) {
                            card.style.background = '#dcfce7';
                            card.style.borderColor = '#22c55e';
                            card.style.boxShadow = '0 0 15px rgba(34,197,94,0.3)';
                        }
                        setTimeout(function() {
                            window.location.href = contextPath + '/staff/handover?bookingId=' + bookingId + '&step=handover&depositSuccess=1';
                        }, 1200);
                    }
                }
            })();
            </script>
            </c:when>

            <%-- ============================================================== --%>
            <%-- BƯỚC 2: MÀN HÌNH THỦ TỤC GIAO XE (BIÊN BẢN BÀN GIAO)             --%>
            <%-- ============================================================== --%>
            <c:otherwise>
            <form method="post" action="${handoverUrl}" enctype="multipart/form-data" id="handoverForm">
                <input type="hidden" name="csrf" value="<c:out value='${sessionScope.handoverCsrf}'/>">
                <input type="hidden" name="bookingId" value="${booking.BookingId}">
                <input type="hidden" name="action" value="complete_handover">
                <input type="hidden" name="refundBankName" value="${settlement.refundBankName}">
                <input type="hidden" name="refundAccountNumber" value="${settlement.refundAccountNumber}">
                <input type="hidden" name="refundAccountHolder" value="${settlement.refundAccountHolder}">

                <div class="card handover-card" style="max-width:800px;margin:0 auto;">
                    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--border-color);padding-bottom:16px;margin-bottom:20px;">
                        <div>
                            <span style="background:#ecfdf5; color:#047857; padding:3px 10px; border-radius:4px; font-size:12px; font-weight:700; margin-bottom:6px; display:inline-block;">BƯỚC 2 / 2</span>
                            <h2 style="margin:0; font-size:20px;">Thủ tục giao xe (Biên bản bàn giao)</h2>
                        </div>
                        <span style="font-weight:bold;color:var(--primary-color);">Mã BK: <c:out value="${booking.BookingCode}"/></span>
                    </div>

                    <!-- Banner xác nhận tiền cọc đã thu & Nút quay lại Bước 1 -->
                    <div style="background:#ecfdf5; border:1.5px solid #a7f3d0; border-radius:8px; padding:12px 16px; margin-bottom:24px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                        <div style="color:#065f46; font-size:13.5px;">
                            <i class="fa-solid fa-circle-check" style="color:#10b981; font-size:16px; margin-right:6px;"></i>
                            <strong>Đã thu tiền cọc:</strong> <span style="font-weight:700; font-size:14.5px; color:#047857;"><fmt:formatNumber value="${booking.DepositAmount}" type="number"/> VNĐ</span> qua VietQR MBBank (0334972189).
                        </div>
                        <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${booking.BookingId}&step=deposit" 
                           class="btn btn-outline" 
                           style="font-size:12px; color:#2563eb; font-weight:600; text-decoration:none; padding:6px 12px; border-radius:6px; background:#fff; border:1px solid #93c5fd;">
                            <i class="fa-solid fa-arrow-left"></i> Quay lại Bước 1 (Xem/Sửa thông tin cọc)
                        </a>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:30px;">
                        <div style="background:var(--bg-main);padding:15px;border-radius:8px;">
                            <p style="margin-bottom:8px;"><small style="color:var(--text-muted);">Khách hàng</small></p>
                            <h4 style="margin-bottom:4px;"><c:out value="${booking.FullName}"/></h4>
                            <p>SĐT: <c:out value="${booking.PhoneNumber}"/></p>
                        </div>
                        <div style="background:var(--bg-main);padding:15px;border-radius:8px;">
                            <p style="margin-bottom:8px;"><small style="color:var(--text-muted);">Thông tin xe &amp; Phân bổ</small></p>
                            <h4 style="margin-bottom:8px;"><c:out value="${booking.ModelName}"/></h4>
                            <p style="margin-bottom:4px;">Biển số xe giao: <strong><c:out value="${booking.LicensePlate}"/></strong></p>
                            <p style="margin-bottom:6px;"><small style="color:var(--text-muted);">Nhiên liệu / Pin hiện tại: <c:out value="${booking.CurrentFuelPercent}"/>%</small></p>
                            <a href="<c:out value='${swapUrl}'/>" style="display:block;margin-top:6px;font-size:13px;color:#2563eb;font-weight:600;text-decoration:none;"><i class="fa-solid fa-right-left" aria-hidden="true"></i> Xe gặp sự cố / khách không nhận? Đổi xe tại bãi</a>
                        </div>
                    </div>

                    <h3 style="margin-bottom:15px;">Xác minh danh tính người nhận xe</h3>
                    <div style="border:1px solid #93C5FD;border-radius:8px;overflow:hidden;margin-bottom:30px;background:#EFF6FF;">
                        <div style="padding:12px 16px 0;font-weight:600;color:#1D4ED8;"><i class="fa-solid fa-id-card" style="margin-right:6px;"></i>Thông tin khách hàng</div>
                        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:16px;padding:12px 16px 16px;border-bottom:1px solid #BFDBFE;">
                            <div>
                                <small style="color:var(--text-muted);display:block;margin-bottom:4px;">Họ và tên</small>
                                <strong><c:out value="${booking.FullName}"/></strong>
                            </div>
                            <div>
                                <small style="color:var(--text-muted);display:block;margin-bottom:4px;">Số điện thoại</small>
                                <strong><c:out value="${empty booking.PhoneNumber ? 'Chưa cập nhật' : booking.PhoneNumber}"/></strong>
                            </div>
                            <div>
                                <small style="color:var(--text-muted);display:block;margin-bottom:4px;">Số CCCD</small>
                                <strong style="letter-spacing:.5px;"><c:out value="${booking.CitizenId}"/></strong>
                            </div>
                        </div>
                        <div style="display:flex;align-items:flex-start;padding:12px 16px;">
                            <input type="checkbox" id="identityConfirmed" name="identityConfirmed" required style="width:18px;height:18px;margin:2px 15px 0 0;flex-shrink:0;">
                            <label for="identityConfirmed" style="flex:1;font-weight:500;">Tôi đã kiểm tra giấy tờ gốc (CCCD bản cứng) và xác nhận người nhận xe chính là người có thông tin trên.</label>
                        </div>
                    </div>

                    <h3 style="margin-bottom:15px;">Chỉ số ban đầu (Khi giao xe)</h3>
                    <div style="margin-bottom:30px;display:grid;grid-template-columns:1fr 1fr;gap:20px;">
                        <div>
                            <label style="display:block;font-weight:500;margin-bottom:8px;">Số Km hiện tại (ODO)</label>
                            <div style="display:flex;align-items:center;gap:10px;">
                                <input type="number" class="form-control" name="odo" min="${booking.CurrentOdo}" step="1" value="${booking.CurrentOdo}" required style="flex:1;border:1px solid var(--border-color);border-radius:8px;padding:10px;" placeholder="Ví dụ: 15000">
                                <span>Km</span>
                            </div>
                        </div>
                        <div>
                            <label style="display:block;font-weight:500;margin-bottom:8px;">Mức nhiên liệu / Pin</label>
                            <div style="display:flex;align-items:center;height:42px;background:white;padding:0 12px;border:1px solid var(--border-color);border-radius:8px;">
                                <input type="checkbox" id="fuelCheck" name="fuel" value="100" required style="width:18px;height:18px;margin-right:10px;">
                                <label for="fuelCheck" style="font-size:14px;font-weight:500;cursor:pointer;margin:0;">Nhiên liệu / Pin trên 10%</label>
                            </div>
                        </div>
                    </div>

                    <h3 style="margin-bottom:15px;">Checklist giao xe &amp; Chụp ảnh hồ sơ</h3>
                    <div style="border:1px solid var(--border-color);border-radius:8px;overflow:hidden;margin-bottom:30px;">
                        <div style="padding:12px 16px;border-bottom:1px solid var(--border-color);background:#f9fafb;">
                            <div style="display:flex;align-items:center;">
                                <input type="checkbox" id="c1" name="verifyCccd" required style="width:18px;height:18px;margin-right:15px;">
                                <label for="c1" style="flex:1;font-weight:600;color:#111827;">1. Xác minh &amp; Chụp ảnh CCCD của người thuê</label>
                                <label class="btn btn-outline btn-sm photo-btn"><i class="fa-solid fa-camera"></i> Chụp ảnh
                                    <input type="file" name="photoCccd" accept="image/jpeg,image/png" capture="environment" hidden data-photo></label>
                            </div>
                            <div class="photo-preview" data-for="photoCccd"></div>
                        </div>
                        <div style="padding:12px 16px;border-bottom:1px solid var(--border-color);background:#f9fafb;">
                            <div style="display:flex;align-items:center;">
                                <input type="checkbox" id="c2" name="verifyGplx" required style="width:18px;height:18px;margin-right:15px;">
                                <label for="c2" style="flex:1;font-weight:600;color:#111827;">2. Xác minh &amp; Chụp ảnh Bằng lái xe (GPLX)</label>
                                <label class="btn btn-outline btn-sm photo-btn"><i class="fa-solid fa-camera"></i> Chụp ảnh
                                    <input type="file" name="photoGplx" accept="image/jpeg,image/png" capture="environment" hidden data-photo></label>
                            </div>
                            <div class="photo-preview" data-for="photoGplx"></div>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;border-bottom:1px solid var(--border-color);background:#f9fafb;">
                            <input type="checkbox" id="c2_ext" name="verifyEngineChassis" required style="width:18px;height:18px;margin-right:15px;">
                            <label for="c2_ext" style="flex:1;font-weight:600;color:#111827;">3. Kiểm tra số khung, số máy khớp với đăng ký xe</label>
                        </div>
                        <div style="padding:12px 16px;border-bottom:1px solid var(--border-color);background:#f9fafb;">
                            <div style="display:flex;align-items:center;">
                                <input type="checkbox" id="c3" name="photoTaken" required style="width:18px;height:18px;margin-right:15px;">
                                <label for="c3" style="flex:1;font-weight:600;color:#111827;">4. Chụp ảnh toàn bộ xe (Ngoại thất, nội thất, gầm, máy)</label>
                            </div>
                            <div class="photo-grid">
                                <c:forEach items="${['photoFront:Phía trước','photoRear:Phía sau','photoLeft:Bên trái','photoRight:Bên phải','photoInterior:Nội thất','photoUndercarriage:Gầm xe','photoEngine:Khoang máy']}" var="slot">
                                    <c:set var="slotName" value="${slot.split(':')[0]}"/>
                                    <label class="photo-slot">
                                        <input type="file" name="${slotName}" accept="image/jpeg,image/png" capture="environment" hidden data-photo>
                                        <span class="photo-slot-img" data-for="${slotName}"><i class="fa-solid fa-camera"></i></span>
                                        <small><c:out value="${slot.split(':')[1]}"/></small>
                                    </label>
                                </c:forEach>
                            </div>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;border-bottom:1px solid var(--border-color);">
                            <input type="checkbox" id="c4" name="exteriorOk" required style="width:18px;height:18px;margin-right:15px;">
                            <label for="c4" style="flex:1;font-weight:500;">5. Ngoại thất không trầy xước bất thường, móp méo</label>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;border-bottom:1px solid var(--border-color);">
                            <input type="checkbox" id="c5" name="interiorOk" required style="width:18px;height:18px;margin-right:15px;">
                            <label for="c5" style="flex:1;font-weight:500;">6. Nội thất sạch sẽ, không có mùi hôi / mùi thuốc lá</label>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;border-bottom:1px solid var(--border-color);">
                            <input type="checkbox" id="c6" name="lightsOk" required style="width:18px;height:18px;margin-right:15px;">
                            <label for="c6" style="flex:1;font-weight:500;">7. Hệ thống đèn, còi, gạt mưa hoạt động bình thường</label>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;border-bottom:1px solid var(--border-color);">
                            <input type="checkbox" id="c7" name="tiresOk" required style="width:18px;height:18px;margin-right:15px;">
                            <label for="c7" style="flex:1;font-weight:500;">8. Lốp xe đủ áp suất, lốp sơ cua và đồ nghề đầy đủ</label>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;border-bottom:1px solid var(--border-color);">
                            <input type="checkbox" id="c8" name="keysAndDocs" required style="width:18px;height:18px;margin-right:15px;">
                            <label for="c8" style="flex:1;font-weight:500;">9. Đã bàn giao chìa khóa &amp; giấy tờ xe cho khách</label>
                        </div>
                        <div style="padding:12px 16px;border-bottom:1px solid var(--border-color);background:#eff6ff;">
                            <div style="display:flex;align-items:center;">
                                <span style="flex:1;font-weight:600;color:#1e3a8a;padding-left:33px;">Ảnh hợp đồng thuê xe đã ký</span>
                                <label class="btn btn-outline btn-sm photo-btn"><i class="fa-solid fa-camera"></i> Chụp ảnh
                                    <input type="file" name="photoContract" accept="image/jpeg,image/png" capture="environment" hidden data-photo></label>
                            </div>
                            <div class="photo-preview" data-for="photoContract"></div>
                        </div>
                        <div style="display:flex;align-items:center;padding:12px 16px;background:#f0fdf4;">
                            <input type="checkbox" id="c11" name="customerAgreedTerms" required style="width:18px;height:18px;margin-right:15px;accent-color:#16a34a;">
                            <label for="c11" style="flex:1;font-weight:600;color:#166534;">
                                10. Khách hàng đã đọc và xác nhận đồng ý với <a href="${pageContext.request.contextPath}/policies.html" target="_blank" style="color:#15803d; text-decoration:underline;">Điều khoản thuê xe &amp; Quy định trách nhiệm pháp lý</a>
                            </label>
                        </div>
                    </div>

                    <div style="margin-bottom:30px;">
                        <label style="display:block;font-weight:500;margin-bottom:8px;">Ghi chú thêm (Nếu có trầy xước từ trước)</label>
                        <textarea class="form-control" name="notes" rows="3" maxlength="1000" style="width:100%;border:1px solid var(--border-color);border-radius:8px;padding:12px;"></textarea>
                    </div>

                    <div style="background:#f8fafc;border:1px solid var(--border-color);border-radius:8px;padding:16px;margin-bottom:30px;">
                        <p style="line-height:1.7;margin:0;color:#1e293b;font-size:14px;">
                            <i class="fa-solid fa-circle-check" style="color:#16a34a;margin-right:8px;"></i>
                            Khách hàng <strong><c:out value="${booking.FullName}"/></strong> đã cùng nhân viên kiểm tra, xác nhận hiện trạng xe (số ODO, mức nhiên liệu, ngoại/nội thất) và ký cam kết trên văn bản hợp đồng thuê xe.
                        </p>
                    </div>

                    <div style="text-align:right;">
                        <a href="${searchUrl}" class="btn btn-outline" style="margin-right:10px;text-decoration:none;display:inline-block;padding:10px 20px;">Hủy</a>
                        <button type="submit" id="handoverSubmit" class="btn btn-primary" disabled style="padding:10px 24px;font-size:16px;"><i class="fa-solid fa-key"></i> Xác nhận &amp; Giao xe</button>
                        <small id="handoverHint" style="display:block;margin-top:8px;color:#1D4ED8;"></small>
                    </div>
                    <script>
                        (function () {
                            var MAX_BYTES = 5 * 1024 * 1024;
                            var form = document.getElementById('handoverForm');
                            var btn = document.getElementById('handoverSubmit');
                            var hint = document.getElementById('handoverHint');
                            var boxes = form.querySelectorAll('input[type=checkbox][required]');
                            var photos = form.querySelectorAll('input[type=file][data-photo]');

                            function preview(input) {
                                var target = form.querySelector('[data-for="' + input.name + '"]');
                                var file = input.files[0];
                                if (file && file.size > MAX_BYTES) {
                                    alert('Ảnh "' + file.name + '" vượt quá 5MB. Chọn ảnh khác.');
                                    input.value = ''; file = null;
                                }
                                if (!target) return;
                                if (target.dataset.url) { URL.revokeObjectURL(target.dataset.url); delete target.dataset.url; }
                                if (!file) {
                                    target.innerHTML = target.classList.contains('photo-slot-img') ? '<i class="fa-solid fa-camera"></i>' : '';
                                    return;
                                }
                                var url = URL.createObjectURL(file);
                                target.dataset.url = url;
                                target.innerHTML = '';
                                var img = document.createElement('img');
                                img.src = url; img.alt = 'Ảnh đã chọn';
                                target.appendChild(img);
                            }

                            function sync() {
                                var missingChecks = Array.prototype.filter.call(boxes, function (b) { return !b.checked; }).length;
                                var missingPhotos = Array.prototype.filter.call(photos, function (p) { return !p.files.length; }).length;
                                var ready = missingChecks === 0 && missingPhotos === 0;
                                btn.disabled = !ready;
                                btn.style.opacity = ready ? '' : '0.5';
                                btn.style.cursor = ready ? '' : 'not-allowed';
                                var parts = [];
                                if (missingChecks) parts.push('còn ' + missingChecks + ' mục chưa tích');
                                if (missingPhotos) parts.push('còn ' + missingPhotos + ' ảnh chưa chụp');
                                hint.textContent = ready ? '' : 'Chưa thể giao xe: ' + parts.join(', ') + '.';
                                hint.style.display = ready ? 'none' : 'block';
                            }

                            Array.prototype.forEach.call(boxes, function (b) { b.addEventListener('change', sync); });
                            Array.prototype.forEach.call(photos, function (p) {
                                p.addEventListener('change', function () { preview(p); sync(); });
                            });
                            form.addEventListener('submit', function (e) {
                                if (btn.disabled) { e.preventDefault(); return; }
                                btn.disabled = true;
                                btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang tải ảnh &amp; giao xe...';
                            });
                            sync();
                        })();
                    </script>
                </div>
            </form>
            </c:otherwise>
            </c:choose>
        </c:otherwise>
        </c:choose>
    </div>
</main>
</div>
</body>
</html>
