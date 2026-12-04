 <%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nghiệm thu trả xe - Staff Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/staff-return.css?v=2.3">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=1">
    <script>
    function toggleDamageSection(chk) {
        var box = document.getElementById('damageSectionBox');
        var btnNormal = document.getElementById('btnNormalReturn');
        var btnDamage = document.getElementById('btnDamageReturn');
        var hasDamageInput = document.getElementById('hasDamageInput');
        if (!box) return;
        if (chk && chk.checked) {
            box.style.display = 'block';
            if (btnNormal) btnNormal.style.display = 'none';
            if (btnDamage) {
                btnDamage.style.display = 'inline-block';
                btnDamage.innerHTML = '<i class="fa-solid fa-check"></i> Hoàn tất nghiệm thu trả xe';
            }
            if (hasDamageInput) hasDamageInput.value = 'true';
            try {
                box.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
            } catch (e) {}
        } else {
            box.style.display = 'none';
            if (btnNormal) btnNormal.style.display = 'inline-block';
            if (btnDamage) btnDamage.style.display = 'none';
            if (hasDamageInput) hasDamageInput.value = 'false';
        }
        if (typeof recalculateFees === 'function') {
            recalculateFees();
        }
    }
    function handleFileSelect(input, containerId) {
        var container = document.getElementById(containerId);
        if (!container || !input.files) return;
        container.innerHTML = '';
        Array.from(input.files).forEach(function (file, index) {
            if (!file.type.startsWith('image/')) return;
            var previewItem = document.createElement('div');
            previewItem.className = 'photo-preview-item';
            var img = document.createElement('img');
            img.src = URL.createObjectURL(file);
            img.alt = file.name;
            previewItem.appendChild(img);
            var removeBtn = document.createElement('button');
            removeBtn.type = 'button';
            removeBtn.className = 'remove-btn';
            removeBtn.innerHTML = '&times;';
            removeBtn.title = 'Xóa ảnh này';
            removeBtn.onclick = function (e) {
                e.stopPropagation();
                removeFileFromInput(input, index, containerId);
            };
            previewItem.appendChild(removeBtn);
            var badge = document.createElement('div');
            badge.className = 'photo-badge';
            var sizeKb = Math.round(file.size / 1024);
            badge.textContent = sizeKb > 1024 ? (file.size / (1024 * 1024)).toFixed(1) + ' MB' : sizeKb + ' KB';
            previewItem.appendChild(badge);
            container.appendChild(previewItem);
        });
    }
    function removeFileFromInput(input, indexToRemove, containerId) {
        var dt = new DataTransfer();
        Array.from(input.files).forEach(function (file, idx) {
            if (idx !== indexToRemove) {
                dt.items.add(file);
            }
        });
        input.files = dt.files;
        handleFileSelect(input, containerId);
    }
    window.toggleDamageSection = toggleDamageSection;
    window.handleFileSelect = handleFileSelect;
    window.removeFileFromInput = removeFileFromInput;
    </script>
</head>
<body>
    <div class="app-container">
        <c:set var="staffPage" value="return"/><%@ include file="/WEB-INF/views/staff/staff-sidebar.jspf" %>

        <!-- Main Content -->
        <main class="main-content">
            <c:set var="staffTitle" value="Nghiệm thu & Thu hồi xe"/><%@ include file="/WEB-INF/views/staff/staff-topbar.jspf" %>

            <div class="content-wrapper">
                <div class="card" style="max-width: 900px; margin: 0 auto;">
                    
                    <!-- Search Booking Bar -->
                    <form method="get" action="${pageContext.request.contextPath}/staff/return-inspection" style="margin-bottom: 24px; background: #fafafa; padding: 18px; border-radius: 10px; border: 1.5px solid var(--border);">
                        <label style="display: block; font-weight: 700; font-size: 14px; margin-bottom: 8px; color: #1e293b;">
                            <i class="fa-solid fa-magnifying-glass" style="color: #2563eb;"></i> Tra cứu hợp đồng cần thu hồi xe (Biển số xe, SĐT, Tên khách hoặc Mã booking):
                        </label>
                        <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 12px;">
                            <input type="text" name="searchQuery" id="mainSearchInput" class="form-control" style="flex: 1; min-width: 250px; border: 1px solid var(--border); border-radius: 8px; padding: 10px 14px; font-size: 14px;" 
                                   placeholder="Nhập Biển số (VD: 30A-123.45), SĐT, Tên khách hoặc Mã BK..." value="<c:out value="${not empty searchQuery ? searchQuery : (booking != null ? booking.bookingCode : '')}" />">
                            
                            <c:if test="${not empty activeReturnList}">
                                <select id="activeBookingDropdown" onchange="if(this.value) { window.location.href='${pageContext.request.contextPath}/staff/return-inspection?bookingCode=' + this.value; }"
                                        style="border: 1px solid var(--border); border-radius: 8px; padding: 10px 14px; background: #fff; font-size: 13.5px; max-width: 340px;">
                                    <option value="">-- Xe đang thuê chờ thu hồi (${activeReturnList.size()}) --</option>
                                    <c:forEach items="${activeReturnList}" var="ab">
                                        <option value="${ab.bookingCode}" data-overdue="${ab.overdue}" ${booking != null && booking.bookingCode == ab.bookingCode ? 'selected' : ''}>
                                            ${ab.bookingCode} - ${ab.licensePlate} (${ab.modelName}) ${ab.overdue ? '[QUÁ HẠN]' : ''}
                                        </option>
                                    </c:forEach>
                                </select>
                            </c:if>
                            <c:if test="${empty activeReturnList}">
                                <c:if test="${not empty allBookings}">
                                    <select onchange="if(this.value) { window.location.href='${pageContext.request.contextPath}/staff/return-inspection?bookingCode=' + this.value; }"
                                            style="border: 1px solid var(--border); border-radius: 8px; padding: 10px 14px; background: #fff; font-size: 13.5px;">
                                        <option value="">-- Chọn xe chờ thu hồi (${allBookings.size()}) --</option>
                                        <c:forEach items="${allBookings}" var="ab">
                                            <option value="${ab.bookingCode}" ${booking != null && booking.bookingCode == ab.bookingCode ? 'selected' : ''}>
                                                ${ab.bookingCode} (Đang thuê)
                                            </option>
                                        </c:forEach>
                                    </select>
                                </c:if>
                                <c:if test="${empty allBookings}">
                                    <select disabled style="border: 1px solid var(--border); border-radius: 8px; padding: 10px 14px; background: #f4f4f5; font-size: 13.5px; color: #71717a;">
                                        <option value="">-- Không có xe nào chờ thu hồi --</option>
                                    </select>
                                </c:if>
                            </c:if>

                            <button type="submit" class="btn btn-dark" style="background:#111; color:#fff; padding: 10px 22px; border-radius: 8px; border:none; cursor:pointer; font-weight:600; display:flex; align-items:center; gap:8px;">
                                <i class="fa-solid fa-search"></i> Tra cứu xe
                            </button>
                        </div>

                        <!-- Thanh Filter nhanh (Quick Filters) theo TODO 1.9 -->
                        <div style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap; font-size: 13px;">
                            <span style="color: #64748b; font-weight: 500;"><i class="fa-solid fa-filter"></i> Lọc nhanh danh sách:</span>
                            <button type="button" onclick="filterReturnDropdown('all')" id="btnFilterAll" style="padding: 4px 12px; border-radius: 20px; border: 1.5px solid #2563eb; background: #eff6ff; color: #1d4ed8; cursor: pointer; font-size: 12px; font-weight: 600;">
                                Tất cả xe chờ trả (<c:out value="${not empty activeReturnList ? activeReturnList.size() : (not empty allBookings ? allBookings.size() : 0)}" />)
                            </button>
                            <button type="button" onclick="filterReturnDropdown('overdue')" id="btnFilterOverdue" style="padding: 4px 12px; border-radius: 20px; border: 1.5px solid #f87171; background: #fff; color: #dc2626; cursor: pointer; font-size: 12px; font-weight: 600;">
                                <i class="fa-solid fa-clock"></i> Đang quá hạn trả (Overdue)
                            </button>
                            <c:if test="${not empty searchQuery}">
                                <a href="${pageContext.request.contextPath}/staff/return-inspection" style="margin-left: auto; color: #2563eb; text-decoration: none; font-size: 12px; font-weight: 500;">
                                    <i class="fa-solid fa-rotate-left"></i> Xóa bộ lọc tìm kiếm
                                </a>
                            </c:if>
                        </div>
                    </form>

                    <!-- Danh sách kết quả tìm kiếm đa năng nếu có nhiều xe khớp -->
                    <c:if test="${not empty searchResults}">
                        <div style="margin-bottom: 24px; background: #fff; border: 1.5px solid #bfdbfe; border-radius: 8px; padding: 16px; box-shadow: 0 2px 4px rgba(0,0,0,0.05);">
                            <h4 style="margin: 0 0 12px 0; color: #1d4ed8; font-size: 15px; display:flex; align-items:center; gap:8px;">
                                <i class="fa-solid fa-list-check"></i> Kết quả tìm kiếm hợp đồng đang hoạt động (${searchResults.size()})
                            </h4>
                            <div style="overflow-x: auto;">
                                <table style="width: 100%; border-collapse: collapse; font-size: 13px;">
                                    <thead>
                                        <tr style="background: #f1f5f9; text-align: left; border-bottom: 2px solid #cbd5e1;">
                                            <th style="padding: 10px 12px;">Mã Booking</th>
                                            <th style="padding: 10px 12px;">Biển số & Dòng xe</th>
                                            <th style="padding: 10px 12px;">Khách hàng / SĐT</th>
                                            <th style="padding: 10px 12px;">Thời hạn hẹn trả</th>
                                            <th style="padding: 10px 12px; text-align: right;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                            <c:if test="${not empty approvedExtensionFee and approvedExtensionFee > 0}">
                                                <!-- Tiền thuê gia hạn thêm đã được Quản lý duyệt -->
                                                <tr style="border-bottom: 1px solid #e2e8f0; background: #eff6ff;">
                                                    <td style="padding: 12px 14px; font-weight: 700; color: #1e40af;"><i class="fa-solid fa-clock-rotate-left"></i></td>
                                                    <td style="padding: 12px 14px;">
                                                        <strong style="display: block; color: #1e40af;">Tiền thuê gia hạn thêm (Rental Extension Fee)</strong>
                                                        <small style="color: #64748b;">Thời gian thuê đã được Quản lý duyệt gia hạn</small>
                                                    </td>
                                                    <td style="padding: 12px 14px;">
                                                        <span style="font-size: 13px; color: #1d4ed8; font-weight: 600;">
                                                            <i class="fa-solid fa-circle-check text-success me-1"></i>Đã duyệt gia hạn thuê thêm
                                                        </span>
                                                        <small style="display: block; color: #64748b; font-size: 11px;">Tự động tính vào phụ phí để khấu trừ tiền cọc</small>
                                                    </td>
                                                    <td style="padding: 12px 14px; text-align: right;">
                                                        <strong id="extensionFeeDisplay" style="color: #1d4ed8; font-size: 14px;">
                                                            +<fmt:formatNumber value="${approvedExtensionFee}" type="number" /> VNĐ
                                                        </strong>
                                                    </td>
                                                </tr>
                                            </c:if>
                                        <c:forEach items="${searchResults}" var="sr">
                                            <tr style="border-bottom: 1px solid #e2e8f0;">
                                                <td style="padding: 10px 12px; font-weight: 700; color: #2563eb;">${sr.bookingCode}</td>
                                                <td style="padding: 10px 12px;">
                                                    <span class="badge" style="background:#e0f2fe; color:#0369a1; font-weight:700; font-size:12px; padding:3px 6px; border-radius:4px;">${sr.licensePlate}</span>
                                                    <strong>${sr.modelName}</strong> (${sr.color})
                                                </td>
                                                <td style="padding: 10px 12px;">
                                                    ${sr.customerName} - <span style="color:#64748b;">${sr.phoneNumber}</span>
                                                </td>
                                                <td style="padding: 10px 12px;">
                                                    <fmt:formatDate value="${sr.returnDateTime}" pattern="HH:mm dd/MM/yyyy"/>
                                                    <c:if test="${sr.overdue}">
                                                        <span class="badge" style="background:#fee2e2; color:#dc2626; font-size:11px; font-weight:700; padding:2px 6px; border-radius:4px; margin-left:6px;">
                                                            <i class="fa-solid fa-clock"></i> Quá hạn ${sr.overdueText}
                                                        </span>
                                                    </c:if>
                                                </td>
                                                <td style="padding: 10px 12px; text-align: right;">
                                                    <a href="${pageContext.request.contextPath}/staff/return-inspection?bookingCode=${sr.bookingCode}" 
                                                       class="btn btn-sm" style="background: #2563eb; color: #fff; text-decoration: none; padding: 6px 14px; border-radius: 6px; font-weight: 600; display: inline-flex; align-items: center; gap: 6px;">
                                                        <i class="fa-solid fa-arrow-right"></i> Chọn xe trả
                                                    </a>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </c:if>

                    <c:if test="${not empty successMessage}">
                        <div class="alert-box alert-success" style="background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; display: flex; align-items: center; gap: 10px;">
                            <i class="fa-solid fa-circle-check"></i>
                            <span><c:out value="${successMessage}" /></span>
                        </div>
                    </c:if>
                    <c:if test="${not empty infoMessage}">
                        <div class="alert-box" style="background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; display: flex; align-items: center; gap: 10px;">
                            <i class="fa-solid fa-circle-info" style="font-size: 18px;"></i>
                            <span><c:out value="${infoMessage}" /></span>
                        </div>
                    </c:if>
                    <c:if test="${param.extraPaymentSuccess == '1'}">
                        <div class="alert-box alert-success" style="background: #ecfdf5; color: #065f46; border: 1.5px solid #a7f3d0; padding: 14px 18px; border-radius: 8px; margin-bottom: 20px; display: flex; align-items: center; gap: 12px; box-shadow: 0 2px 8px rgba(16,185,129,0.15);">
                            <i class="fa-solid fa-circle-check" style="font-size: 22px; color: #10b981;"></i>
                            <div>
                                <strong style="font-size: 14.5px; display: block; color: #065f46;">ĐÃ THANH TOÁN BỔ SUNG QUA VIETQR THÀNH CÔNG!</strong>
                                <span style="font-size: 13px; color: #047857;">Giao dịch MBBank đã được xác nhận vào hệ thống. Phần chi phí phát sinh vượt cọc đã được ghi nhận <strong>ĐÃ THANH TOÁN</strong>.</span>
                            </div>
                        </div>
                    </c:if>
                    <c:if test="${not empty errorMessage}">
                        <div class="alert-box alert-danger" style="background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; display: flex; align-items: center; gap: 10px;">
                            <i class="fa-solid fa-triangle-exclamation"></i>
                            <span><c:out value="${errorMessage}" /></span>
                        </div>
                    </c:if>

                    <c:choose>
                        <%-- TRƯỜNG HỢP: THANH TOÁN BỔ SUNG QUA MÃ VIETQR (GIỐNG THU TIỀN CỌC) --%>
                        <c:when test="${not empty booking && step == 'extra_payment'}">
                            <div class="card" style="max-width:850px; margin: 0 auto; background: #fff; border: 1.5px solid #cbd5e1; border-radius: 12px; padding: 24px; box-shadow: 0 4px 16px rgba(0,0,0,0.06);">
                                <div style="display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid #e2e8f0; padding-bottom:16px; margin-bottom:20px;">
                                    <div>
                                        <span style="background:#eff6ff; color:#1d4ed8; padding:4px 10px; border-radius:4px; font-size:12px; font-weight:700; margin-bottom:6px; display:inline-block;">
                                            <i class="fa-solid fa-qrcode"></i> QUYẾT TOÁN TRẢ XE
                                        </span>
                                        <h2 style="margin:0; font-size:20px; color:#0f172a;">Thanh toán bổ sung tiền đền bù & phụ phí xe</h2>
                                    </div>
                                    <div style="text-align:right;">
                                        <div style="font-weight:700; color:#2563eb; font-size:15px;">MÃ BK: <c:out value="${booking.bookingCode}"/></div>
                                        <div style="font-size:12px; color:#64748b;">Biển số: <strong><c:out value="${vehicle.licensePlate}"/></strong></div>
                                    </div>
                                </div>

                                <c:choose>
                                    <c:when test="${extraPaid}">
                                        <div style="background:#ecfdf5; border:1.5px solid #a7f3d0; border-radius:8px; padding:14px 18px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                                            <div style="color:#065f46; font-size:14px;">
                                                <i class="fa-solid fa-circle-check" style="color:#10b981; font-size:18px; margin-right:6px;"></i>
                                                <strong>Đơn này đã thanh toán bổ sung thành công!</strong> (Đã ghi nhận giao dịch vào hệ thống).
                                            </div>
                                            <a href="${pageContext.request.contextPath}/staff/return-inspection?bookingId=${booking.bookingId}" class="btn btn-primary" style="padding:8px 18px; font-size:13px; text-decoration:none; border-radius:6px; background:#111; color:#fff;">
                                                <i class="fa-solid fa-arrow-left"></i> Xem biên bản nghiệm thu xe
                                            </a>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <!-- Card trạng thái lắng nghe chuyển khoản tự động -->
                                        <div id="vqrExtraListeningCard" style="background:#f0fdf4; border:1.5px solid #86efac; border-radius:10px; padding:16px 20px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:14px; transition:all 0.3s ease;">
                                            <div style="display:flex; align-items:center; gap:12px;">
                                                <span class="vqr-pulse-dot" style="width:14px; height:14px; border-radius:50%; background:#16a34a; display:inline-block;"></span>
                                                <div>
                                                    <div id="vqrExtraStatusTitle" style="font-weight:700; color:#14532d; font-size:14.5px;">
                                                        Đang chờ khách quét mã VietQR chuyển khoản vào MBBank...
                                                    </div>
                                                    <div id="vqrExtraStatusSubtitle" style="font-size:12.5px; color:#15803d; margin-top:3px;">
                                                        Hệ thống sẽ <strong style="text-decoration:underline;">tự động nhận diện sau <span id="vqrExtraAutoSeconds" style="font-size:15px; color:#dc2626; font-weight:800;">8</span> giây</strong> và tự động hoàn tất trả xe.
                                                    </div>
                                                </div>
                                            </div>
                                            <div style="display:flex; align-items:center; gap:10px;">
                                                <button type="button" id="btnQuickConfirmExtra" class="btn" style="padding:10px 20px; font-size:13.5px; font-weight:700; border-radius:6px; background:#16a34a; border:none; color:#fff; cursor:pointer; display:inline-flex; align-items:center; gap:8px; box-shadow:0 2px 8px rgba(22,163,74,0.3);">
                                                    <i class="fa-solid fa-bolt"></i> Xác nhận thanh toán & Hoàn tất trả xe
                                                </button>
                                            </div>
                                        </div>
                                    </c:otherwise>
                                </c:choose>

                                <div style="display:grid; grid-template-columns:1fr 1fr; gap:18px; margin-bottom:24px;">
                                    <div style="background:#f8fafc; padding:15px; border-radius:8px; border:1px solid #e2e8f0;">
                                        <p style="margin:0 0 6px 0; color:#64748b; font-size:12px; font-weight:600; text-transform:uppercase;">Khách hàng thuê xe</p>
                                        <h4 style="margin:0 0 4px 0; font-size:16px; color:#0f172a;"><c:out value="${customer.fullName}"/></h4>
                                        <p style="margin:2px 0; font-size:13px; color:#334155;">SĐT: <strong><c:out value="${customer.phoneNumber}"/></strong></p>
                                        <p style="margin:2px 0; font-size:13px; color:#334155;">Email: <strong><c:out value="${customer.email}"/></strong></p>
                                    </div>
                                    <div style="background:#f8fafc; padding:15px; border-radius:8px; border:1px solid #e2e8f0;">
                                        <p style="margin:0 0 6px 0; color:#64748b; font-size:12px; font-weight:600; text-transform:uppercase;">Thông tin xe & Khoản tiền</p>
                                        <h4 style="margin:0 0 4px 0; font-size:16px; color:#0f172a;"><c:out value="${vehicle.vehicleName}"/></h4>
                                        <p style="margin:2px 0; font-size:13px; color:#334155;">Biển số: <strong><c:out value="${vehicle.licensePlate}"/></strong></p>
                                        <p style="margin:2px 0; font-size:13px; color:#64748b;">
                                            Tiền cọc ban đầu: <fmt:formatNumber value="${booking.depositAmount}" type="number"/> VNĐ
                                        </p>
                                        <p style="margin:4px 0 0; color:#dc2626; font-weight:700; font-size:15px;">
                                            Số tiền cần thanh toán bổ sung: <fmt:formatNumber value="${extraAmount}" type="number"/> VNĐ
                                        </p>
                                    </div>
                                </div>

                                <!-- Khung VietQR chuyển tiền bổ sung -->
                                <div style="background:#f0f9ff; border:2px solid #93c5fd; border-radius:12px; padding:20px; margin-bottom:24px;">
                                    <div style="font-weight:700; color:#1e3a8a; font-size:15px; margin-bottom:14px; display:flex; align-items:center; gap:8px;">
                                        <i class="fa-solid fa-qrcode" style="font-size:18px;"></i> Quét mã VietQR thanh toán bổ sung (100% Không dùng tiền mặt):
                                    </div>
                                    <div style="display:flex; gap:24px; align-items:center; flex-wrap:wrap; background:#fff; padding:16px; border-radius:10px; border:1px solid #bfdbfe;">
                                        <div style="text-align:center;">
                                            <fmt:formatNumber var="vqrExtraAmount" value="${extraAmount}" pattern="#" maxFractionDigits="0"/>
                                            <img src="https://api.vietqr.io/image/970422-0334972189-compact2.jpg?amount=${vqrExtraAmount}&addInfo=TT%20BU%20${booking.bookingCode}&accountName=HOANG%20PHUC%20BINH" 
                                                 alt="VietQR Thanh toán bổ sung" style="width:170px; height:170px; border-radius:8px; border:1px solid #e2e8f0; box-shadow:0 2px 8px rgba(0,0,0,0.06);">
                                            <div style="font-size:11px; color:#64748b; margin-top:6px; font-weight:600;"><i class="fa-solid fa-mobile-screen"></i> Quét bằng mọi App Ngân hàng</div>
                                        </div>
                                        <div style="flex:1; min-width:240px; font-size:13.5px; line-height:1.75;">
                                            <div>Ngân hàng thụ hưởng: <strong style="color:#0f172a;">MBBank (Ngân hàng Quân Đội)</strong></div>
                                            <div>Số tài khoản: <strong style="color:#1e3a8a; font-size:15px; letter-spacing:0.5px;">0334972189</strong></div>
                                            <div>Chủ tài khoản: <strong style="color:#0f172a; text-transform:uppercase;">HOANG PHUC BINH</strong></div>
                                            <div>Số tiền cần thanh toán bù: <strong style="color:#dc2626; font-size:16px;"><fmt:formatNumber value="${extraAmount}" type="number" /> VNĐ</strong></div>
                                            <div>Nội dung CK: <strong style="color:#dc2626; font-size:14.5px;">TT BU ${booking.bookingCode}</strong></div>
                                            <div style="margin-top:8px; font-size:12px; color:#16a34a; background:#f0fdf4; padding:6px 10px; border-radius:6px; display:inline-block; border:1px solid #bbf7d0;">
                                                <i class="fa-solid fa-shield-check"></i> Khoản thanh toán bổ sung sẽ được lưu tự động vào đối soát ngân hàng và thể hiện trên hóa đơn điện tử.
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div style="display:flex; justify-content:space-between; align-items:center; border-top:1px solid #e2e8f0; padding-top:18px;">
                                    <a href="${pageContext.request.contextPath}/staff/return-inspection?bookingId=${booking.bookingId}" class="btn btn-outline" style="text-decoration:none; padding:10px 18px; border-radius:6px; color:#475569; font-weight:600; font-size:13px; border:1px solid #cbd5e1;">
                                        <i class="fa-solid fa-arrow-left"></i> Quay lại biên bản nghiệm thu
                                    </a>
                                    <form method="post" action="${pageContext.request.contextPath}/staff/return-inspection" id="extraPayDirectForm" onsubmit="try{if(typeof clearReturnInspectionDraft==='function'){clearReturnInspectionDraft('${booking.bookingId}');}else{sessionStorage.removeItem('returnInspectionDraft_${booking.bookingId}');localStorage.removeItem('returnInspectionDraft_${booking.bookingId}');}}catch(e){}">
                                        <input type="hidden" name="action" value="confirm_extra_payment">
                                        <input type="hidden" name="bookingId" value="${booking.bookingId}">
                                        <input type="hidden" name="amount" value="${extraAmount}">
                                        <button type="submit" class="btn btn-success" style="padding:10px 22px; font-size:14px; font-weight:700; border-radius:6px; background:#16a34a; border:none; color:#fff; cursor:pointer;">
                                            <i class="fa-solid fa-check"></i> Xác nhận thanh toán & Hoàn tất trả xe
                                        </button>
                                    </form>
                                </div>
                            </div>

                            <script>
                            (function() {
                                var isExtraPaid = ${extraPaid ? "true" : "false"};
                                var bookingId = '${booking.bookingId}';
                                var extraAmount = '${extraAmount}';
                                var contextPath = '${pageContext.request.contextPath}';

                                if (!isExtraPaid) {
                                    var countdown = 8;
                                    var countEl = document.getElementById("vqrExtraAutoSeconds");
                                    var countdownTimer = setInterval(function() {
                                        countdown--;
                                        if (countEl) countEl.textContent = countdown;
                                        if (countdown <= 0) {
                                            clearInterval(countdownTimer);
                                            triggerConfirmExtra();
                                        }
                                    }, 1000);

                                    var pollTimer = setInterval(function() {
                                        fetch(contextPath + '/staff/return-inspection?bookingId=' + bookingId + '&action=check_extra_payment_status')
                                            .then(function(res) { return res.json(); })
                                            .then(function(data) {
                                                if (data && data.paid) {
                                                    clearInterval(pollTimer);
                                                    clearInterval(countdownTimer);
                                                    handleExtraSuccessTransition();
                                                }
                                            })
                                            .catch(function(e) { console.warn("Lỗi kiểm tra thanh toán bù:", e); });
                                    }, 2000);

                                    var btnQuick = document.getElementById("btnQuickConfirmExtra");
                                    if (btnQuick) {
                                        btnQuick.addEventListener("click", function() {
                                            clearInterval(countdownTimer);
                                            triggerConfirmExtra();
                                        });
                                    }

                                    function triggerConfirmExtra() {
                                        if (btnQuick) {
                                            btnQuick.disabled = true;
                                            btnQuick.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang xác thực với MBBank...';
                                        }
                                        var url = contextPath + '/staff/return-inspection?bookingId=' + bookingId + '&action=confirm_extra_payment_ajax&amount=' + encodeURIComponent(extraAmount);
                                        fetch(url)
                                            .then(function(res) { return res.json(); })
                                            .then(function(data) {
                                                if (data && data.success) {
                                                    clearInterval(pollTimer);
                                                    handleExtraSuccessTransition();
                                                } else {
                                                    if (btnQuick) {
                                                        btnQuick.disabled = false;
                                                        btnQuick.innerHTML = '<i class="fa-solid fa-bolt"></i> Thử lại xác thực';
                                                    }
                                                }
                                            })
                                            .catch(function(err) {
                                                console.error("Lỗi xác thực thanh toán bù:", err);
                                                if (btnQuick) {
                                                    btnQuick.disabled = false;
                                                    btnQuick.innerHTML = '<i class="fa-solid fa-bolt"></i> Thử lại xác thực';
                                                }
                                            });
                                    }

                                    function handleExtraSuccessTransition() {
                                        try {
                                            if (typeof clearReturnInspectionDraft === 'function') {
                                                clearReturnInspectionDraft(bookingId);
                                            } else {
                                                sessionStorage.removeItem('returnInspectionDraft_' + bookingId);
                                                localStorage.removeItem('returnInspectionDraft_' + bookingId);
                                            }
                                        } catch (e) {}
                                        var title = document.getElementById("vqrExtraStatusTitle");
                                        var sub = document.getElementById("vqrExtraStatusSubtitle");
                                        var card = document.getElementById("vqrExtraListeningCard");
                                        if (title) title.innerHTML = '<i class="fa-solid fa-circle-check" style="color:#059669;"></i> [MBBANK THÔNG BÁO] ĐÃ NHẬN TIỀN VÀ HOÀN TẤT TRẢ XE THÀNH CÔNG!';
                                        if (sub) sub.innerHTML = '<strong style="color:#047857;">Giao dịch VietQR MBBank đã hoàn tất. Đang chuyển đến biên bản hoàn tất trả xe...</strong>';
                                        if (card) {
                                            card.style.background = '#dcfce7';
                                            card.style.borderColor = '#22c55e';
                                            card.style.boxShadow = '0 0 15px rgba(34,197,94,0.3)';
                                        }
                                        setTimeout(function() {
                                            window.location.href = contextPath + '/staff/return-inspection?bookingId=' + encodeURIComponent(bookingId);
                                        }, 1200);
                                    }
                                }
                            })();
                            </script>
                        </c:when>

                        <%-- TRƯỜNG HỢP 1: XE ĐÃ ĐƯỢC THU HỒI / NGHIỆM THU TRẢ XE (READ-ONLY VIEW) --%>
                        <c:when test="${not empty booking && isAlreadyReturned}">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid var(--border); padding-bottom: 12px; flex-wrap: wrap; gap: 10px;">
                                <div>
                                    <h2 style="margin: 0 0 4px 0; font-size: 20px;">Biên bản nghiệm thu thu hồi xe (Đã lưu)</h2>
                                    <p style="margin: 0; color: var(--text-muted); font-size: 13px;">Hồ sơ nghiệm thu xe trả đã hoàn tất tại trạm</p>
                                </div>
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <span style="font-weight: 700; color: #2563eb; font-size: 16px;">
                                        Mã BK: <c:out value="${booking.bookingCode}" />
                                    </span>
                                    <c:choose>
                                        <c:when test="${booking.bookingStatus == 'Completed'}">
                                            <span class="badge" style="background:#dcfce7; color:#16a34a; font-size:12px; font-weight:700; padding:6px 12px; border-radius:6px;">
                                                <i class="fa-solid fa-check-double"></i> Hợp đồng đã hoàn tất (Completed)
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge" style="background:#fef3c7; color:#d97706; font-size:12px; font-weight:700; padding:6px 12px; border-radius:6px;">
                                                <i class="fa-solid fa-hourglass-half"></i> Đã trả xe - Chờ Quản lý đóng HĐ
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>

                            <!-- Customer & Vehicle Info -->
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 24px;">
                                <div style="background: #fafafa; padding: 16px; border-radius: 8px; border: 1px solid var(--border);">
                                    <p style="margin-bottom: 6px;"><small style="color: var(--text-muted);">Khách hàng thuê xe</small></p>
                                    <h4 style="margin: 0 0 6px 0; font-size: 16px;"><c:out value="${customer.fullName}" /></h4>
                                    <p style="margin: 0 0 4px 0;">SĐT: <strong><c:out value="${not empty customer.phoneNumber ? customer.phoneNumber : 'Chưa cập nhật'}" /></strong></p>
                                    <p style="margin: 0; color: #16a34a; font-weight: 500;">
                                        <i class="fa-solid fa-check-circle"></i> Đã tiếp nhận xe tại trạm
                                    </p>
                                </div>
                                <div style="background: #fafafa; padding: 16px; border-radius: 8px; border: 1px solid var(--border);">
                                    <p style="margin-bottom: 6px;"><small style="color: var(--text-muted);">Thông tin xe thu hồi</small></p>
                                    <h4 style="margin: 0 0 6px 0; font-size: 16px;"><c:out value="${vehicle.vehicleName}" /></h4>
                                    <p style="margin: 0 0 4px 0;">Biển số: <strong style="color: #111;"><c:out value="${vehicle.licensePlate}" /></strong></p>
                                    <p style="margin: 0;">Trạng thái xe: <span class="badge" style="background:#e0f2fe; color:#0369a1; padding:3px 8px; border-radius:4px; font-weight:600;"><c:out value="${vehicle.vehicleStatus}" /></span></p>
                                </div>
                            </div>

                            <!-- THÔNG SỐ ĐỐI CHIẾU THỰC TẾ LÚC BÀN GIAO VÀ LÚC TRẢ -->
                            <div style="margin-bottom: 24px; background: #fff; border: 1.5px solid #cbd5e1; border-radius: 8px; overflow: hidden;">
                                <div style="background: #f8fafc; padding: 14px 18px; border-bottom: 1px solid #cbd5e1; font-weight: 700; color: #0f172a; display: flex; justify-content: space-between;">
                                    <span><i class="fa-solid fa-clipboard-check" style="color: #2563eb;"></i> Kết quả kiểm tra thu hồi thực tế</span>
                                    <span style="color: #64748b; font-size: 12px; font-weight: normal;">
                                        Thời điểm thu hồi: <fmt:formatDate value="${returnInspection.inspectedAt}" pattern="dd/MM/yyyy HH:mm" />
                                    </span>
                                </div>
                                <div style="padding: 18px; display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px;">
                                    <div style="background: #f1f5f9; padding: 12px; border-radius: 6px;">
                                        <span style="display:block; color: #64748b; font-size: 12px;">Số Km khi trả (ODO):</span>
                                        <strong style="font-size: 16px; color: #0f172a;"><c:out value="${returnInspection.odoReading}" /> Km</strong>
                                        <c:if test="${not empty preHandover.odoReading && returnInspection.odoReading >= preHandover.odoReading}">
                                            <small style="display:block; color: #16a34a; font-weight:600; margin-top:2px;">
                                                Đã đi: +<c:out value="${returnInspection.odoReading - preHandover.odoReading}" /> Km
                                            </small>
                                        </c:if>
                                    </div>
                                    <div style="background: #f1f5f9; padding: 12px; border-radius: 6px;">
                                        <span style="display:block; color: #64748b; font-size: 12px;">Tiêu chuẩn nhiên liệu / Pin:</span>
                                        <strong style="font-size: 14px; color: #16a34a;"><i class="fa-solid fa-circle-check"></i> Đạt chuẩn (> 10%)</strong>
                                        <small style="display:block; color: #059669; margin-top:2px;">Đủ điều kiện nhận trả xe</small>
                                    </div>
                                    <div style="background: #f1f5f9; padding: 12px; border-radius: 6px;">
                                        <span style="display:block; color: #64748b; font-size: 12px;">Tình trạng ngoại thất:</span>
                                        <c:choose>
                                            <c:when test="${returnInspection.exteriorCondition == 'Damaged'}">
                                                <strong style="color: #dc2626; font-size: 14px;"><i class="fa-solid fa-triangle-exclamation"></i> Có tổn thất mới</strong>
                                            </c:when>
                                            <c:otherwise>
                                                <strong style="color: #16a34a; font-size: 14px;"><i class="fa-solid fa-circle-check"></i> Đạt chuẩn, nguyên vẹn</strong>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div style="background: #f1f5f9; padding: 12px; border-radius: 6px;">
                                        <span style="display:block; color: #64748b; font-size: 12px; margin-bottom: 4px;">Xác nhận nghiệm thu:</span>
                                        <strong style="font-size: 14px; color: #16a34a;"><i class="fa-solid fa-circle-check"></i> Đã hoàn tất nghiệm thu trả xe</strong>
                                    </div>
                                </div>
                            </div>

                            <!-- HÌNH ẢNH NGHIỆM THU ĐÃ THU THẬP -->
                            <c:if test="${not empty returnImages}">
                                <div style="margin-bottom: 24px; background: #fff; border: 1.5px solid #cbd5e1; border-radius: 8px; overflow: hidden;">
                                    <div style="background: #f8fafc; padding: 14px 18px; border-bottom: 1px solid #cbd5e1; font-weight: 700; color: #0f172a; display: flex; justify-content: space-between; align-items: center;">
                                        <span><i class="fa-solid fa-camera" style="color: #2563eb;"></i> Hình ảnh biên bản thu hồi xe (${fn:length(returnImages)} ảnh)</span>
                                        <span style="font-size: 12px; color: #64748b; font-weight: normal;">Taplo, 4 góc ngoại thất, nội thất</span>
                                    </div>
                                    <div style="padding: 16px; display: grid; grid-template-columns: repeat(auto-fill, minmax(180px, 1fr)); gap: 14px;">
                                        <c:forEach items="${returnImages}" var="img">
                                            <c:set var="fullUrl" value="" />
                                            <c:choose>
                                                <c:when test="${fn:startsWith(img.imageUrl, 'http://') or fn:startsWith(img.imageUrl, 'https://')}">
                                                    <c:set var="fullUrl" value="${img.imageUrl}" />
                                                </c:when>
                                                <c:when test="${fn:startsWith(img.imageUrl, '/')}">
                                                    <c:set var="fullUrl" value="${pageContext.request.contextPath}${img.imageUrl}" />
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="fullUrl" value="${pageContext.request.contextPath}/${img.imageUrl}" />
                                                </c:otherwise>
                                            </c:choose>
                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; overflow: hidden; background: #fafafa; box-shadow: 0 1px 2px rgba(0,0,0,0.04);">
                                                <a href="${fullUrl}" target="_blank" style="display: block; position: relative; height: 130px; overflow: hidden; background: #0f172a;">
                                                    <img src="${fullUrl}" alt="${img.description}" style="width: 100%; height: 100%; object-fit: cover;" onerror="this.onerror=null; this.src='https://placehold.co/300x200?text=Anh+thu+hoi';">
                                                    <span style="position: absolute; top: 6px; left: 6px; font-size: 11px; font-weight: 700; padding: 2px 7px; border-radius: 4px; background: rgba(0,0,0,0.75); color: #fff;">
                                                        <c:choose>
                                                            <c:when test="${img.photoAngle == 'Dashboard'}">Taplo / ODO</c:when>
                                                            <c:when test="${img.photoAngle == 'Front'}">Đầu xe (Trước)</c:when>
                                                            <c:when test="${img.photoAngle == 'Rear'}">Đuôi xe (Sau)</c:when>
                                                            <c:when test="${img.photoAngle == 'LeftSide'}">Sườn trái</c:when>
                                                            <c:when test="${img.photoAngle == 'RightSide'}">Sườn phải</c:when>
                                                            <c:when test="${img.photoAngle == 'Interior'}">Khoang nội thất</c:when>
                                                            <c:otherwise><c:out value="${img.photoAngle}" /></c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                </a>
                                                <div style="padding: 8px 10px; font-size: 12px; color: #475569; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="${img.description}">
                                                    <c:out value="${not empty img.description ? img.description : 'Ảnh chụp kiểm tra xe'}" />
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </div>
                            </c:if>

                            <!-- NẾU CÓ TỔN THẤT PHÁT SINH -->
                            <c:if test="${not empty damageCases}">
                                <div style="margin-bottom: 24px; background: #fff1f2; border: 1.5px solid #fecdd3; border-radius: 8px; padding: 18px;">
                                    <h4 style="margin: 0 0 12px 0; color: #be123c; display: flex; align-items: center; gap: 8px; font-size: 15px;">
                                        <i class="fa-solid fa-car-burst"></i> Hồ sơ tổn thất phát sinh (${damageCases.size()})
                                    </h4>
                                    <c:forEach items="${damageCases}" var="dc">
                                        <div style="background: #fff; border: 1px solid #fecdd3; border-radius: 6px; padding: 14px; margin-bottom: 10px;">
                                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px;">
                                                <strong>Phân loại: <span style="color: #be123c;">
                                                    <c:choose>
                                                        <c:when test="${dc.incidentType == 'Scratch'}">Trầy xước thân vỏ / Sơn (Scratch)</c:when>
                                                        <c:when test="${dc.incidentType == 'Collision'}">Va chạm / Móp méo thân xe (Collision)</c:when>
                                                        <c:when test="${dc.incidentType == 'TirePuncture'}">Tổn thất lốp xe (TirePuncture)</c:when>
                                                        <c:when test="${dc.incidentType == 'MechanicalBreakdown'}">Hỏng hóc động cơ / Cơ khí (MechanicalBreakdown)</c:when>
                                                        <c:when test="${dc.incidentType == 'LostKey'}">Mất chìa khóa (LostKey)</c:when>
                                                        <c:when test="${dc.incidentType == 'Other'}">Khác (Other)</c:when>
                                                        <c:otherwise><c:out value="${dc.incidentType}" /></c:otherwise>
                                                    </c:choose>
                                                </span></strong>
                                                <c:choose>
                                                    <c:when test="${dc.status == 'Pending'}">
                                                        <span class="badge" style="background:#fee2e2; color:#b91c1c; font-size:12px; padding:3px 8px; border-radius:4px; font-weight:600;">
                                                            <i class="fa-solid fa-clock"></i> Đang chờ Quản lý ghi nhận
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${dc.status == 'ManagerApproved'}">
                                                        <span class="badge" style="background:#dcfce7; color:#16a34a; font-size:12px; padding:3px 8px; border-radius:4px; font-weight:600;">
                                                            <i class="fa-solid fa-circle-check"></i> Quản lý đã ghi nhận sự cố
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${dc.status == 'Rejected'}">
                                                        <span class="badge" style="background:#f1f5f9; color:#64748b; font-size:12px; padding:3px 8px; border-radius:4px; font-weight:600;">
                                                            <i class="fa-solid fa-ban"></i> Quản lý từ chối bồi thường
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge"><c:out value="${dc.status}" /></span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                            <p style="margin: 0 0 6px 0; font-size: 13px; color: #334155;"><strong>Mô tả của Staff:</strong> <c:out value="${dc.description}" /></p>
                                            <c:if test="${not empty dc.approvedRepairCost && dc.approvedRepairCost > 0}">
                                                <p style="margin: 0 0 6px 0; font-size: 13px;">Số tiền khấu hao do Staff quyết định: <strong style="color: #e11d48;"><fmt:formatNumber value="${dc.approvedRepairCost}" type="number" /> VNĐ</strong></p>
                                            </c:if>
                                            <c:if test="${not empty dc.managerNote}">
                                                <p style="margin: 0; font-size: 13px; color: #0284c7; background: #f0f9ff; padding: 6px 10px; border-radius: 4px;">
                                                    <strong>Ghi chú của Quản lý:</strong> <c:out value="${dc.managerNote}" />
                                                </p>
                                            </c:if>

                                            <!-- HÌNH ẢNH HIỆN TRƯỜNG TỔN THẤT -->
                                            <c:if test="${not empty dc.images}">
                                                <div style="margin-top: 12px; border-top: 1px dashed #fecdd3; padding-top: 10px;">
                                                    <span style="font-size: 13px; font-weight: 600; color: #be123c; display: flex; align-items: center; gap: 6px; margin-bottom: 8px;">
                                                        <i class="fa-solid fa-camera"></i> Hình ảnh hiện trường tổn thất (${fn:length(dc.images)} ảnh):
                                                    </span>
                                                    <div style="display: flex; flex-wrap: wrap; gap: 10px;">
                                                        <c:forEach items="${dc.images}" var="dmgImg">
                                                            <c:set var="fullDmgUrl" value="" />
                                                            <c:choose>
                                                                <c:when test="${fn:startsWith(dmgImg.photoUrl, 'http://') or fn:startsWith(dmgImg.photoUrl, 'https://')}">
                                                                    <c:set var="fullDmgUrl" value="${dmgImg.photoUrl}" />
                                                                </c:when>
                                                                <c:when test="${fn:startsWith(dmgImg.photoUrl, '/')}">
                                                                    <c:set var="fullDmgUrl" value="${pageContext.request.contextPath}${dmgImg.photoUrl}" />
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <c:set var="fullDmgUrl" value="${pageContext.request.contextPath}/${dmgImg.photoUrl}" />
                                                                </c:otherwise>
                                                            </c:choose>
                                                            <div style="border: 1px solid #fecdd3; border-radius: 6px; overflow: hidden; background: #fff; width: 130px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);">
                                                                <a href="${fullDmgUrl}" target="_blank" style="display: block; width: 130px; height: 95px; overflow: hidden; background: #0f172a; position: relative;">
                                                                    <img src="${fullDmgUrl}" alt="${dmgImg.description}" style="width: 100%; height: 100%; object-fit: cover;" onerror="this.onerror=null; this.src='https://placehold.co/200x150?text=Anh+ton+that';">
                                                                    <span style="position: absolute; bottom: 4px; right: 4px; background: rgba(0,0,0,0.6); color: #fff; font-size: 10px; padding: 1px 4px; border-radius: 3px;">
                                                                        <i class="fa-solid fa-magnifying-glass-plus"></i>
                                                                    </span>
                                                                </a>
                                                                <div style="padding: 4px 6px; font-size: 11px; color: #64748b; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="${dmgImg.description}">
                                                                    <c:out value="${not empty dmgImg.description ? dmgImg.description : 'Ảnh hiện trường'}" />
                                                                </div>
                                                            </div>
                                                        </c:forEach>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:if>

                            <!-- BẢNG KÊ CÁC KHOẢN PHỤ PHÍ ĐÃ GHI NHẬN (NẾU CÓ) -->
                            <c:if test="${not empty extraCharges}">
                                <div style="margin-bottom: 24px; background: #fff; border: 1.5px solid #cbd5e1; border-radius: 8px; overflow: hidden;">
                                    <div style="background: #f8fafc; padding: 14px 18px; border-bottom: 1px solid #cbd5e1; font-weight: 700; color: #0f172a; display: flex; justify-content: space-between; align-items: center;">
                                        <span><i class="fa-solid fa-receipt" style="color: #2563eb;"></i> Danh mục phụ phí phát sinh đã ghi nhận (${extraCharges.size()} khoản)</span>
                                    </div>
                                    <table style="width: 100%; border-collapse: collapse; font-size: 13px;">
                                        <thead>
                                            <tr style="background: #f1f5f9; border-bottom: 1px solid #cbd5e1; text-align: left;">
                                                <th style="padding: 10px 14px;">Loại phụ phí</th>
                                                <th style="padding: 10px 14px;">Mô tả chi tiết</th>
                                                <th style="padding: 10px 14px; text-align: right;">Số tiền</th>
                                                <th style="padding: 10px 14px; text-align: right;">Thời điểm ghi nhận</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach items="${extraCharges}" var="ec">
                                                <tr style="border-bottom: 1px solid #e2e8f0;">
                                                    <td style="padding: 10px 14px; font-weight: 600;">
                                                        <c:choose>
                                                            <c:when test="${ec.chargeType == 'LateReturnFee'}"><span class="badge" style="background:#fee2e2; color:#dc2626; padding:2px 8px; border-radius:4px;">Phí trễ hạn</span></c:when>
                                                            <c:when test="${ec.chargeType == 'FuelShortageFee'}"><span class="badge" style="background:#fef3c7; color:#b45309; padding:2px 8px; border-radius:4px;">Phí bù xăng</span></c:when>
                                                            <c:when test="${ec.chargeType == 'CleaningFee'}"><span class="badge" style="background:#f1f5f9; color:#475569; padding:2px 8px; border-radius:4px;">Phí vệ sinh</span></c:when>
                                                            <c:when test="${ec.chargeType == 'SmokingViolationFee'}"><span class="badge" style="background:#fee2e2; color:#b91c1c; padding:2px 8px; border-radius:4px;">Phạt hút thuốc</span></c:when>
                                                            <c:when test="${fn:contains(ec.description, 'gia hạn') or fn:contains(ec.description, 'Gia hạn')}"><span class="badge" style="background:#eff6ff; color:#1d4ed8; padding:2px 8px; border-radius:4px;">Tiền gia hạn thuê</span></c:when>
                                                            <c:otherwise><span class="badge" style="background:#eff6ff; color:#1d4ed8; padding:2px 8px; border-radius:4px;">Khác (Đường bộ/ETC)</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td style="padding: 10px 14px; color: #334155;"><c:out value="${ec.description}" /></td>
                                                    <td style="padding: 10px 14px; text-align: right; font-weight: 700; color: #dc2626;"><fmt:formatNumber value="${ec.amount}" type="number" /> VNĐ</td>
                                                    <td style="padding: 10px 14px; text-align: right; color: #64748b;"><fmt:formatDate value="${ec.createdAt}" pattern="dd/MM/yyyy HH:mm" /></td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:if>

                            <!-- QUYẾT TOÁN CỌC HIỆN TẠI -->
                            <c:if test="${not empty settlement}">
                                <div style="margin-bottom: 24px; background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 8px; padding: 18px;">
                                    <h4 style="margin: 0 0 12px 0; color: #0f172a; display: flex; align-items: center; gap: 8px; font-size: 15px;">
                                        <i class="fa-solid fa-receipt" style="color: #16a34a;"></i> Tình trạng quyết toán tài chính tiền cọc
                                    </h4>
                                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 12px; font-size: 13px;">
                                        <div>Tiền cọc ban đầu: <strong><fmt:formatNumber value="${settlement.initialDeposit}" type="number" /> VNĐ</strong></div>
                                        <div>Khấu trừ tổn thất: <strong style="color:#dc2626;"><fmt:formatNumber value="${settlement.deductedDamage}" type="number" /> VNĐ</strong></div>
                                        <div>Khấu trừ phí phát sinh: <strong style="color:#ea580c;"><fmt:formatNumber value="${settlement.deductedCharges}" type="number" /> VNĐ</strong></div>
                                        <div>Hoàn trả khách: <strong style="color:#16a34a;"><fmt:formatNumber value="${settlement.refundAmount}" type="number" /> VNĐ</strong></div>
                                        <div>Trạng thái: <strong style="color:${settlement.settlementStatus == 'RefundedByManager' ? '#16a34a' : '#d97706'};"><c:out value="${settlement.settlementStatus}" /></strong></div>
                                    </div>
                                    <c:if test="${not empty settlement.trafficFineDetails}">
                                        <p style="margin: 10px 0 0 0; font-size: 12px; color: #64748b;"><c:out value="${settlement.trafficFineDetails}" /></p>
                                    </c:if>
                                </div>
                            </c:if>

                            <!-- Nút điều hướng -->
                            <div style="text-align: right; border-top: 1px solid var(--border); padding-top: 20px;">
                                <a href="${pageContext.request.contextPath}/staff/return-inspection" class="btn btn-dark" 
                                   style="display:inline-block; padding: 10px 20px; background: #111; color: #fff; text-decoration: none; border-radius: 8px; font-weight: 600;">
                                    <i class="fa-solid fa-arrow-left"></i> Quay lại danh sách xe chờ thu hồi
                                </a>
                            </div>
                        </c:when>

                        <%-- TRƯỜNG HỢP 2: XE ĐANG THUÊ CHỜ LẬP BIÊN BẢN THU HỒI --%>
                        <c:when test="${not empty booking && !isAlreadyReturned}">
                            <!-- OVERDUE WARNING BANNER -->
                            <c:if test="${isOverdue}">
                                <div class="alert-box alert-danger" style="background: #fef2f2; color: #991b1b; border: 1.5px solid #f87171; padding: 14px 18px; border-radius: 8px; margin-bottom: 20px; display: flex; align-items: center; justify-content: space-between; gap: 12px; box-shadow: 0 2px 4px rgba(220, 38, 38, 0.08);">
                                    <div style="display: flex; align-items: center; gap: 12px;">
                                        <i class="fa-solid fa-triangle-exclamation" style="font-size: 24px; color: #dc2626;"></i>
                                        <div>
                                            <div style="font-weight: 700; font-size: 15px; color: #b91c1c;">
                                                HỢP ĐỒNG ĐÃ QUÁ HẠN HẸN TRẢ: QUÁ HẠN <c:out value="${overdueDuration}" />!
                                            </div>
                                            <div style="font-size: 13px; color: #7f1d1d; margin-top: 3px;">
                                                Hạn hẹn trả ban đầu: <strong><fmt:formatDate value="${booking.returnDateTime}" pattern="HH:mm dd/MM/yyyy" /></strong>. Hệ thống sẽ tự động áp dụng công thức tính phụ phí trễ hạn ở Mục 4.
                                            </div>
                                        </div>
                                    </div>
                                    <span class="badge" style="background: #dc2626; color: #fff; font-size: 12px; font-weight: 700; padding: 6px 12px; border-radius: 6px; white-space: nowrap;">
                                        <i class="fa-solid fa-clock"></i> QUÁ HẠN
                                    </span>
                                </div>
                            </c:if>

                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid var(--border); padding-bottom: 12px; flex-wrap: wrap; gap: 10px;">
                                <h2 style="margin: 0; font-size: 20px;">Biên bản nghiệm thu thu hồi xe</h2>
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <c:if test="${isOverdue}">
                                        <span class="badge" style="background:#fee2e2; color:#dc2626; font-size:12px; font-weight:700; padding:4px 10px; border-radius:6px; border:1px solid #fca5a5;">
                                            <i class="fa-solid fa-clock"></i> Quá hạn <c:out value="${overdueDuration}" />
                                        </span>
                                    </c:if>
                                    <span style="font-weight: 700; color: #2563eb; font-size: 16px;">
                                        Mã BK: <c:out value="${booking.bookingCode}" />
                                    </span>
                                </div>
                            </div>

                            <!-- Customer & Vehicle Info -->
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 24px;">
                                <div style="background: #fafafa; padding: 16px; border-radius: 8px; border: 1px solid var(--border);">
                                    <p style="margin-bottom: 6px;"><small style="color: var(--text-muted);">Khách hàng thuê xe</small></p>
                                    <h4 style="margin: 0 0 6px 0; font-size: 16px;"><c:out value="${customer.fullName}" /></h4>
                                    <p style="margin: 0 0 4px 0;">SĐT: <strong><c:out value="${not empty customer.phoneNumber ? customer.phoneNumber : 'Chưa cập nhật'}" /></strong></p>
                                    <p style="margin: 0; color: #059669; font-weight: 500;">
                                        <i class="fa-solid fa-clock"></i> Tiếp nhận thu hồi xe
                                    </p>
                                </div>
                                <div style="background: #fafafa; padding: 16px; border-radius: 8px; border: 1px solid var(--border);">
                                    <p style="margin-bottom: 6px;"><small style="color: var(--text-muted);">Thông tin xe thu hồi</small></p>
                                    <h4 style="margin: 0 0 6px 0; font-size: 16px;"><c:out value="${vehicle.vehicleName}" /></h4>
                                    <p style="margin: 0 0 4px 0;">Biển số: <strong style="color: #111;"><c:out value="${vehicle.licensePlate}" /></strong></p>
                                    <p style="margin: 0;">Trạng thái hiện tại: <span class="badge warning" style="background:#fef3c7; color:#b45309; padding:2px 8px; border-radius:4px;"><c:out value="${vehicle.vehicleStatus}" /></span></p>
                                </div>
                            </div>

                            <!-- PRE-HANDOVER COMPARISON -->
                            <div style="margin-bottom: 24px; background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 16px;">
                                <h4 style="margin: 0 0 10px 0; color: #1e40af; display: flex; align-items: center; gap: 8px; font-size: 15px;">
                                    <i class="fa-solid fa-code-compare"></i> Dữ liệu đối chiếu lúc bàn giao giao xe (Pre-handover)
                                </h4>
                                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; font-size: 13px;">
                                    <div>
                                        <span style="color: #64748b; display: block;">ODO lúc nhận:</span>
                                        <strong style="font-size: 15px; color: #0f172a;" id="preOdoDisplay">
                                            <c:out value="${not empty preHandover.odoReading ? preHandover.odoReading : (not empty vehicle.currentOdo ? vehicle.currentOdo : 0)}" /> Km
                                        </strong>
                                    </div>
                                    <div>
                                        <span style="color: #64748b; display: block;">Vết xước cũ ghi nhận:</span>
                                        <strong style="font-size: 13px; color: #d97706;">
                                            <c:out value="${not empty preHandover.existingDamage ? preHandover.existingDamage : 'Không có (Xe nguyên vẹn)'}" />
                                        </strong>
                                    </div>
                                </div>
                            </div>

                            <!-- FORM THỰC THI NGHIỆM THU -->
                            <form id="returnInspectionForm" action="${pageContext.request.contextPath}/staff/return-inspection" method="post" enctype="multipart/form-data" accept-charset="UTF-8">
                                <input type="hidden" name="bookingId" value="${booking.bookingId}">
                                <input type="hidden" name="vehicleId" value="${booking.vehicleId}">
                                <input type="hidden" id="preOdo" value="${not empty preHandover.odoReading ? preHandover.odoReading : (not empty vehicle.currentOdo ? vehicle.currentOdo : 0)}">
                                <input type="hidden" id="preFuel" value="${not empty preHandover.fuelPercent ? preHandover.fuelPercent : (not empty vehicle.currentFuelPercent ? vehicle.currentFuelPercent : 100)}">
                                <input type="hidden" name="existingDamage" value="${not empty preHandover.existingDamage ? preHandover.existingDamage : ''}">
                                <input type="hidden" name="hasDamage" id="hasDamageInput" value="false">
                                <input type="hidden" name="bookingCode" value="${booking.bookingCode}">

                                <h3 style="margin: 0 0 16px 0; font-size: 16px;">1. Chỉ số công tơ mét & Nhiên liệu thực tế khi trả</h3>
                                
                                <div style="margin-bottom: 24px; display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                                    <div>
                                        <label style="display: block; font-weight: 600; margin-bottom: 8px;">Số Km hiện tại (ODO trả xe) *</label>
                                        <input type="number" name="odoReading" id="returnOdo" class="form-control" 
                                               style="width: 100%; border: 1px solid var(--border); border-radius: 8px; padding: 10px; font-size: 15px;" 
                                               value="${not empty enteredOdo ? enteredOdo : (not empty preHandover.odoReading ? preHandover.odoReading : (not empty vehicle.currentOdo ? vehicle.currentOdo : 0))}">
                                        <small id="mileageDiff" style="color: #059669; font-weight: 600; display: block; margin-top: 6px;">Quãng đường đã đi: 0 Km</small>
                                    </div>
                                    <div>
                                        <label style="display: block; font-weight: 600; margin-bottom: 8px;">Mức nhiên liệu / Pin khi trả xe *</label>
                                        <div style="display: flex; align-items: center; height: 44px; background: #fff; padding: 0 14px; border: 1px solid var(--border); border-radius: 8px;">
                                            <input type="checkbox" id="returnFuelCheck" name="fuelCheck" checked required style="width: 18px; height: 18px; margin-right: 12px; cursor: pointer;" onchange="onFuelCheckChange(this)">
                                            <label for="returnFuelCheck" style="font-size: 14px; font-weight: 600; cursor: pointer; margin: 0; color: #0f172a;">
                                                Nhiên liệu / Pin trên 10% (Đạt tiêu chuẩn nhận trả xe)
                                            </label>
                                            <input type="hidden" id="returnFuelInput" name="fuelPercent" value="${not empty enteredFuel && enteredFuel >= 10 ? enteredFuel : 100}">
                                        </div>
                                        <small style="color: #059669; font-size: 12px; margin-top: 6px; display: block; font-weight: 500;">
                                            <i class="fa-solid fa-circle-check"></i> Quy định hoàn trả: Mức nhiên liệu hoặc pin đạt trên 10%
                                        </small>
                                    </div>
                                </div>

                                <!-- CHECKLIST KIỂM TRA -->
                                <h3 style="margin: 0 0 16px 0; font-size: 16px;">2. Tiêu chí kiểm tra tình trạng xe</h3>
                                
                                <div style="border: 1px solid var(--border); border-radius: 8px; overflow: hidden; margin-bottom: 24px;">
                                    <div style="display: flex; align-items: center; padding: 14px 16px; border-bottom: 1px solid var(--border); background: #fff;">
                                        <input type="checkbox" id="chkExterior" checked style="width: 18px; height: 18px; margin-right: 15px;">
                                        <label for="chkExterior" style="flex: 1; font-weight: 500;">Ngoại thất không trầy xước bất thường, móp méo</label>
                                    </div>
                                    <div style="display: flex; align-items: center; padding: 14px 16px; border-bottom: 1px solid var(--border); background: #fff;">
                                        <input type="checkbox" id="chkInterior" checked style="width: 18px; height: 18px; margin-right: 15px;">
                                        <label for="chkInterior" style="flex: 1; font-weight: 500;">Khoang nội thất sạch sẽ, không rách đệm, không hút thuốc trong xe</label>
                                        <input type="hidden" name="interiorCondition" id="interiorCondition" value="Clean">
                                    </div>
                                    <div style="display: flex; align-items: center; padding: 14px 16px; border-bottom: 1px solid var(--border); background: #fff;">
                                        <input type="checkbox" id="chkLights" checked style="width: 18px; height: 18px; margin-right: 15px;">
                                        <label for="chkLights" style="flex: 1; font-weight: 500;">Hệ thống đèn, còi, gạt mưa hoạt động bình thường</label>
                                    </div>
                                    <div style="display: flex; align-items: center; padding: 14px 16px; border-bottom: 1px solid var(--border); background: #fff;">
                                        <input type="checkbox" id="chkTires" checked style="width: 18px; height: 18px; margin-right: 15px;">
                                        <label for="chkTires" style="flex: 1; font-weight: 500;">Lốp xe đủ áp suất, lốp sơ cua và đồ nghề đầy đủ</label>
                                    </div>
                                    <div style="display: flex; align-items: center; padding: 14px 16px; border-bottom: 1px solid var(--border); background: #fff;">
                                        <input type="checkbox" id="chkKeys" checked style="width: 18px; height: 18px; margin-right: 15px;">
                                        <label for="chkKeys" style="flex: 1; font-weight: 500;">Đã thu hồi đủ 02 chìa khóa thông minh và toàn bộ giấy tờ xe liên quan</label>
                                    </div>

                                    <!-- CHECKBOX PHÁT HIỆN HƯ HẠI MỚI -->
                                    <div style="display: flex; align-items: center; padding: 14px 16px; background: #fff5f5;">
                                        <input type="checkbox" id="chkDamage" name="isDamaged" ${not empty enteredDamageType or enteredHasDamage == 'true' ? 'checked' : ''} style="width: 20px; height: 20px; margin-right: 15px;" onchange="toggleDamageSection(this)">
                                        <label for="chkDamage" style="flex: 1; font-weight: 700; color: #dc2626; font-size: 15px; cursor: pointer;">
                                            Phát hiện vết móp / trầy xước / hư hại MỚI (Khác với lúc nhận bàn giao)
                                        </label>
                                        <span class="badge danger" style="background:#fee2e2; color:#b91c1c; font-size:12px; font-weight:600; padding:4px 8px; border-radius:4px;">
                                            *Có phát sinh hư hại
                                        </span>
                                    </div>

                                    <!-- KHỐI LẬP HỒ SƠ TỔN THẤT MỚI (Xổ ra ngay khi tích chọn) -->
                                    <div id="damageSectionBox" style="${not empty enteredDamageType or enteredHasDamage == 'true' ? 'display: block;' : 'display: none;'} background: #fff1f2; border-top: 1.5px dashed #fca5a5; padding: 20px;">
                                        <h4 style="margin: 0 0 12px 0; color: #be123c; display: flex; align-items: center; gap: 8px; font-size: 16px;">
                                            <i class="fa-solid fa-triangle-exclamation"></i> Ghi nhận tổn thất mới phát sinh (Gửi Manager duyệt)
                                        </h4>
                                        <p style="margin: 0 0 16px 0; font-size: 13px; color: #475569;">
                                            Thông tin này sẽ được tự động lập hồ sơ sự cố và gửi đến Quản lý phê duyệt bồi thường theo quy trình.
                                        </p>

                                        <div style="margin-bottom: 16px;">
                                            <label style="display: block; font-weight: 600; margin-bottom: 6px;">Phân loại tổn thất *</label>
                                            <select name="damageType" id="damageType" class="form-control" style="width: 100%; border: 1px solid #fca5a5; border-radius: 8px; padding: 10px; background: white;">
                                                <option value="">-- Chọn phân loại tổn thất --</option>
                                                <option value="Scratch" ${enteredDamageType == 'Scratch' ? 'selected' : ''}>Trầy xước thân vỏ / Sơn (Scratch)</option>
                                                <option value="Collision" ${enteredDamageType == 'Collision' ? 'selected' : ''}>Va chạm / Móp méo thân vỏ xe (Collision)</option>
                                                <option value="TirePuncture" ${enteredDamageType == 'TirePuncture' ? 'selected' : ''}>Thủng / Nổ / Hư hại lốp xe (TirePuncture)</option>
                                                <option value="MechanicalBreakdown" ${enteredDamageType == 'MechanicalBreakdown' ? 'selected' : ''}>Hư hỏng động cơ / Hệ thống cơ khí (MechanicalBreakdown)</option>
                                                <option value="LostKey" ${enteredDamageType == 'LostKey' ? 'selected' : ''}>Mất chìa khóa thông minh / Giấy tờ xe (LostKey)</option>
                                                <option value="Other" ${enteredDamageType == 'Other' ? 'selected' : ''}>Tổn thất khác (Đèn, nội thất, phụ kiện...) (Other)</option>
                                            </select>
                                        </div>

                                        <div style="margin-bottom: 16px;">
                                            <label style="display: block; font-weight: 600; margin-bottom: 6px;">Chi tiết mô tả tổn thất & Đề xuất hướng xử lý *</label>
                                            <textarea name="damageDescription" id="damageDesc" class="form-control" rows="3" 
                                                      style="width: 100%; border: 1px solid #fca5a5; border-radius: 8px; padding: 10px; font-family: inherit;" 
                                                      placeholder="Ví dụ: Cản trước bên phụ trầy xước sâu 15cm, đèn sương mù bị nứt vỡ..."><c:out value="${enteredDamageDesc}" /></textarea>
                                        </div>

                                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 16px;">
                                            <div>
                                                <label style="display: block; font-weight: 600; margin-bottom: 6px;">Chi phí sửa chữa ước tính (VNĐ) *</label>
                                                <input type="number" step="1000" name="estimatedRepairCost" id="estimatedCost" class="form-control" 
                                                       style="width: 100%; border: 1px solid #fca5a5; border-radius: 8px; padding: 10px; font-size: 15px;" 
                                                       value="<c:out value="${enteredEstimatedCost}" />" placeholder="Nhập số tiền ước tính" oninput="recalculateFees()">
                                            </div>
                                            <div>
                                                <label style="display: block; font-weight: 600; margin-bottom: 6px;">Tải ảnh hiện trường tổn thất:</label>
                                                <div id="damageDropzone" class="upload-dropzone-sm" onclick="document.getElementById('damagePhotosInput').click();" style="border-color: #fca5a5; background: #fff;">
                                                    <input type="file" id="damagePhotosInput" name="damagePhotos" multiple accept="image/*" style="display: none;" onchange="handleFileSelect(this, 'damagePreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #be123c; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #be123c; font-weight: 500;">Chọn ảnh tổn thất / hiện trường</span>
                                                </div>
                                                <div id="damagePreviewList" class="photo-preview-grid"></div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- 3. ĐĂNG TẢI ẢNH CHỤP KIỂM TRA XE (TAPLO, 4 GÓC NGOẠI THẤT, NỘI THẤT) -->
                                <h3 style="margin: 0 0 8px 0; font-size: 16px; display: flex; align-items: center; justify-content: space-between;">
                                    <span><i class="fa-solid fa-camera" style="color: #2563eb;"></i> 3. Hình ảnh chụp kiểm tra thực tế xe thu hồi</span>
                                    <span style="font-size: 12px; font-weight: normal; color: var(--text-muted);">
                                        <i class="fa-solid fa-circle-info"></i> Tải ảnh riêng biệt theo từng khu vực
                                    </span>
                                </h3>
                                <p style="margin: 0 0 16px 0; font-size: 13px; color: var(--text-muted);">
                                    Nhân viên bắt buộc chụp và tải ảnh riêng biệt theo từng khu vực: <strong>Bảng Taplo</strong>, <strong>4 góc ngoại thất</strong> và <strong>Khoang nội thất</strong> để làm bằng chứng đối chiếu.
                                </p>

                                <div class="inspection-upload-container">
                                    
                                    <!-- KHỐI 1: TAPLO (ODO & NHIÊN LIỆU) -->
                                    <div class="upload-category-card">
                                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
                                            <div>
                                                <div style="font-weight: 700; font-size: 14px; color: #1e293b; display: flex; align-items: center; gap: 8px;">
                                                    <i class="fa-solid fa-gauge-high" style="color: #2563eb; font-size: 16px;"></i>
                                                    <span>1. Ảnh Bảng đồng hồ Taplo (ODO & Nhiên liệu / Pin)</span>
                                                </div>
                                                <div style="font-size: 12px; color: #64748b; margin-top: 3px;">
                                                    Chụp cận cảnh mặt đồng hồ công tơ mét hiển thị rõ số Km thực tế và vạch mức xăng/pin hiện tại lúc trả.
                                                </div>
                                            </div>
                                            <span class="badge" style="background: #eff6ff; color: #1d4ed8; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">
                                                Taplo / ODO
                                            </span>
                                        </div>

                                        <div id="taploDropzone" class="upload-dropzone" onclick="document.getElementById('taploPhotosInput').click();">
                                            <input type="file" id="taploPhotosInput" name="taploPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'taploPreviewList')" onclick="event.stopPropagation();">
                                            <i class="fa-solid fa-cloud-arrow-up" style="font-size: 26px; color: #3b82f6; margin-bottom: 6px; display: block;"></i>
                                            <div style="font-size: 13px; font-weight: 600; color: #334155;">Nhấn để chọn ảnh hoặc kéo thả ảnh Taplo vào đây</div>
                                            <div style="font-size: 12px; color: #94a3b8; margin-top: 2px;">Chụp rõ số Km & mức nhiên liệu (tối đa 5MB/ảnh)</div>
                                        </div>
                                        <div id="taploPreviewList" class="photo-preview-grid"></div>
                                    </div>

                                    <!-- KHỐI 2: 4 GÓC NGOẠI THẤT XE -->
                                    <div class="upload-category-card">
                                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
                                            <div>
                                                <div style="font-weight: 700; font-size: 14px; color: #1e293b; display: flex; align-items: center; gap: 8px;">
                                                    <i class="fa-solid fa-car-side" style="color: #059669; font-size: 16px;"></i>
                                                    <span>2. Ảnh 4 góc ngoại thất xe (Đầu xe, Đuôi xe, Sườn trái, Sườn phải)</span>
                                                </div>
                                                <div style="font-size: 12px; color: #64748b; margin-top: 3px;">
                                                    Chụp chi tiết thân vỏ 4 góc quanh xe để đối chiếu vết trầy xước lúc bàn giao trước chuyến đi.
                                                </div>
                                            </div>
                                            <span class="badge" style="background: #ecfdf5; color: #047857; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">
                                                4 Góc Ngoại Thất
                                            </span>
                                        </div>

                                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 12px;">
                                            
                                            <!-- Góc 1: Đầu xe / Trước -->
                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; padding: 12px; background: #fafafa;">
                                                <div style="font-weight: 600; font-size: 13px; color: #334155; margin-bottom: 6px; display: flex; align-items: center; gap: 6px;">
                                                    <i class="fa-solid fa-car" style="color: #059669;"></i> Đầu xe (Góc trước)
                                                </div>
                                                <div id="frontDropzone" class="upload-dropzone-sm" onclick="document.getElementById('frontPhotosInput').click();">
                                                    <input type="file" id="frontPhotosInput" name="frontPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'frontPreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #059669; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #64748b; font-weight: 500;">Chọn ảnh góc trước</span>
                                                </div>
                                                <div id="frontPreviewList" class="photo-preview-grid"></div>
                                            </div>

                                            <!-- Góc 2: Đuôi xe / Sau -->
                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; padding: 12px; background: #fafafa;">
                                                <div style="font-weight: 600; font-size: 13px; color: #334155; margin-bottom: 6px; display: flex; align-items: center; gap: 6px;">
                                                    <i class="fa-solid fa-car-rear" style="color: #059669;"></i> Đuôi xe (Góc sau)
                                                </div>
                                                <div id="rearDropzone" class="upload-dropzone-sm" onclick="document.getElementById('rearPhotosInput').click();">
                                                    <input type="file" id="rearPhotosInput" name="rearPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'rearPreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #059669; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #64748b; font-weight: 500;">Chọn ảnh góc sau</span>
                                                </div>
                                                <div id="rearPreviewList" class="photo-preview-grid"></div>
                                            </div>

                                            <!-- Góc 3: Sườn xe bên trái (Lái) -->
                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; padding: 12px; background: #fafafa;">
                                                <div style="font-weight: 600; font-size: 13px; color: #334155; margin-bottom: 6px; display: flex; align-items: center; gap: 6px;">
                                                    <i class="fa-solid fa-arrow-left" style="color: #059669;"></i> Sườn xe bên trái
                                                </div>
                                                <div id="leftDropzone" class="upload-dropzone-sm" onclick="document.getElementById('leftPhotosInput').click();">
                                                    <input type="file" id="leftPhotosInput" name="leftPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'leftPreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #059669; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #64748b; font-weight: 500;">Chọn ảnh sườn trái</span>
                                                </div>
                                                <div id="leftPreviewList" class="photo-preview-grid"></div>
                                            </div>

                                            <!-- Góc 4: Sườn xe bên phải (Phụ) -->
                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; padding: 12px; background: #fafafa;">
                                                <div style="font-weight: 600; font-size: 13px; color: #334155; margin-bottom: 6px; display: flex; align-items: center; gap: 6px;">
                                                    <i class="fa-solid fa-arrow-right" style="color: #059669;"></i> Sườn xe bên phải
                                                </div>
                                                <div id="rightDropzone" class="upload-dropzone-sm" onclick="document.getElementById('rightPhotosInput').click();">
                                                    <input type="file" id="rightPhotosInput" name="rightPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'rightPreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #059669; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #64748b; font-weight: 500;">Chọn ảnh sườn phải</span>
                                                </div>
                                                <div id="rightPreviewList" class="photo-preview-grid"></div>
                                            </div>

                                        </div>
                                    </div>

                                    <!-- KHỐI 3: KHOANG NỘI THẤT -->
                                    <div class="upload-category-card">
                                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
                                            <div>
                                                <div style="font-weight: 700; font-size: 14px; color: #1e293b; display: flex; align-items: center; gap: 8px;">
                                                    <i class="fa-solid fa-couch" style="color: #7c3aed; font-size: 16px;"></i>
                                                    <span>3. Ảnh Khoang nội thất & Ghế ngồi</span>
                                                </div>
                                                <div style="font-size: 12px; color: #64748b; margin-top: 3px;">
                                                    Chụp khoang lái, ghế lái, ghế phụ, hàng ghế sau, trần xe và thảm lót sàn xe.
                                                </div>
                                            </div>
                                            <span class="badge" style="background: #f5f3ff; color: #6d28d9; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">
                                                Nội Thất
                                            </span>
                                        </div>

                                        <div id="interiorDropzone" class="upload-dropzone" onclick="document.getElementById('interiorPhotosInput').click();">
                                            <input type="file" id="interiorPhotosInput" name="interiorPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'interiorPreviewList')" onclick="event.stopPropagation();">
                                            <i class="fa-solid fa-cloud-arrow-up" style="font-size: 26px; color: #8b5cf6; margin-bottom: 6px; display: block;"></i>
                                            <div style="font-size: 13px; font-weight: 600; color: #334155;">Nhấn để chọn ảnh hoặc kéo thả ảnh Nội thất vào đây</div>
                                            <div style="font-size: 12px; color: #94a3b8; margin-top: 2px;">Chụp ghế, sàn, trần & bảng điều khiển trung tâm (tối đa 5MB/ảnh)</div>
                                        </div>
                                        <div id="interiorPreviewList" class="photo-preview-grid"></div>
                                    </div>

                                    <!-- KHỐI 4: GẦM XE & KHOANG MÁY -->
                                    <div class="upload-category-card">
                                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
                                            <div>
                                                <div style="font-weight: 700; font-size: 14px; color: #1e293b; display: flex; align-items: center; gap: 8px;">
                                                    <i class="fa-solid fa-wrench" style="color: #ea580c; font-size: 16px;"></i>
                                                    <span>4. Ảnh Gầm xe & Khoang máy (Cùng kiểm tra số khung, máy)</span>
                                                </div>
                                                <div style="font-size: 12px; color: #64748b; margin-top: 3px;">
                                                    Chụp chi tiết phần gầm xe và khoang động cơ. Đồng thời xác minh Số khung và Số máy khớp với lúc bàn giao.
                                                </div>
                                            </div>
                                            <span class="badge" style="background: #fff7ed; color: #c2410c; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">
                                                Gầm & Máy
                                            </span>
                                        </div>
                                        
                                        <div style="margin-bottom: 16px; display: flex; align-items: center; background: #fff7ed; padding: 12px; border-radius: 6px; border: 1px solid #fdba74;">
                                            <input type="checkbox" id="verifyEngineChassisReturn" name="verifyEngineChassis" checked required style="width:18px;height:18px;margin-right:15px;accent-color:#ea580c;">
                                            <label for="verifyEngineChassisReturn" style="flex:1;font-weight:600;color:#9a3412;margin:0;">Đã xác minh số khung, số máy khớp với thông tin xe</label>
                                        </div>

                                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 12px;">
                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; padding: 12px; background: #fafafa;">
                                                <div style="font-weight: 600; font-size: 13px; color: #334155; margin-bottom: 6px; display: flex; align-items: center; gap: 6px;">
                                                    <i class="fa-solid fa-car-tunnel" style="color: #ea580c;"></i> Ảnh Gầm xe
                                                </div>
                                                <div id="underDropzone" class="upload-dropzone-sm" onclick="document.getElementById('underPhotosInput').click();">
                                                    <input type="file" id="underPhotosInput" name="underPhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'underPreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #ea580c; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #64748b; font-weight: 500;">Chọn ảnh gầm xe</span>
                                                </div>
                                                <div id="underPreviewList" class="photo-preview-grid"></div>
                                            </div>

                                            <div style="border: 1px solid #e2e8f0; border-radius: 6px; padding: 12px; background: #fafafa;">
                                                <div style="font-weight: 600; font-size: 13px; color: #334155; margin-bottom: 6px; display: flex; align-items: center; gap: 6px;">
                                                    <i class="fa-solid fa-gears" style="color: #ea580c;"></i> Ảnh Khoang máy
                                                </div>
                                                <div id="engineDropzone" class="upload-dropzone-sm" onclick="document.getElementById('enginePhotosInput').click();">
                                                    <input type="file" id="enginePhotosInput" name="enginePhotos" accept="image/*" multiple style="display: none;" onchange="handleFileSelect(this, 'enginePreviewList')" onclick="event.stopPropagation();">
                                                    <i class="fa-solid fa-camera" style="font-size: 18px; color: #ea580c; margin-bottom: 4px; display: block;"></i>
                                                    <span style="font-size: 12px; color: #64748b; font-weight: 500;">Chọn ảnh khoang máy</span>
                                                </div>
                                                <div id="enginePreviewList" class="photo-preview-grid"></div>
                                            </div>
                                        </div>
                                    </div>

                                </div>



                                <!-- SỰ CỐ ĐÃ GẶP LÚC THUÊ & KHẤU HAO XE -->
                                <h3 style="margin: 0 0 16px 0; font-size: 16px; display: flex; align-items: center; justify-content: space-between;">
                                    <span><i class="fa-solid fa-car-burst" style="color: #dc2626;"></i> Sự cố đã gặp lúc thuê &amp; Khấu hao xe</span>
                                    <small style="font-size: 12px; font-weight: normal; color: #64748b;">Staff đối soát và quyết định số tiền khấu hao xe do sự cố</small>
                                </h3>

                                <c:choose>
                                    <c:when test="${not empty damageCases}">
                                        <div style="background: #fff; border: 1.5px solid #fecdd3; border-radius: 8px; padding: 18px; margin-bottom: 24px; box-shadow: 0 2px 6px rgba(220,38,38,0.04);">
                                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; border-bottom: 1px dashed #fca5a5; padding-bottom: 10px;">
                                                <div style="font-weight: 700; color: #991b1b; font-size: 14.5px; display: flex; align-items: center; gap: 8px;">
                                                    <i class="fa-solid fa-triangle-exclamation" style="color: #dc2626;"></i> Danh sách sự cố phát sinh trong chuyến đi (${damageCases.size()} hồ sơ)
                                                </div>
                                                <span class="badge" style="background: #fee2e2; color: #991b1b; font-size: 12px; font-weight: 600; padding: 4px 10px; border-radius: 4px;">
                                                    Staff quyết định khấu hao
                                                </span>
                                            </div>

                                            <c:forEach items="${damageCases}" var="dc">
                                                <div style="background: #fff5f5; border: 1px solid #fed7aa; border-radius: 6px; padding: 14px; margin-bottom: 12px;">
                                                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; flex-wrap: wrap; gap: 8px;">
                                                        <div>
                                                            <strong style="color: #991b1b; font-size: 14px;">#CASE-${dc.caseId}</strong> - 
                                                            <span style="font-weight: 600; color: #334155;">
                                                                <c:choose>
                                                                    <c:when test="${dc.incidentType == 'Scratch'}">Trầy xước thân vỏ / Sơn (Scratch)</c:when>
                                                                    <c:when test="${dc.incidentType == 'Collision'}">Va chạm / Móp méo thân xe (Collision)</c:when>
                                                                    <c:when test="${dc.incidentType == 'TirePuncture'}">Thủng / Nổ / Hỏng lốp (TirePuncture)</c:when>
                                                                    <c:when test="${dc.incidentType == 'MechanicalBreakdown'}">Hỏng hóc động cơ / Cơ khí (MechanicalBreakdown)</c:when>
                                                                    <c:when test="${dc.incidentType == 'LostKey'}">Mất chìa khóa thông minh (LostKey)</c:when>
                                                                    <c:when test="${dc.incidentType == 'Other'}">Sự cố khác (Other)</c:when>
                                                                    <c:otherwise><c:out value="${dc.incidentType}" /></c:otherwise>
                                                                </c:choose>
                                                            </span>
                                                        </div>
                                                        <div>
                                                            <c:choose>
                                                                <c:when test="${dc.status == 'ManagerApproved'}">
                                                                    <span class="badge" style="background:#dcfce7; color:#15803d; font-size:12px; padding:4px 8px; border-radius:4px; font-weight:700;">
                                                                        <i class="fa-solid fa-circle-check"></i> Quản lý đã ghi nhận sự cố
                                                                    </span>
                                                                </c:when>
                                                                <c:when test="${dc.status == 'Rejected'}">
                                                                    <span class="badge" style="background:#f1f5f9; color:#64748b; font-size:12px; padding:4px 8px; border-radius:4px; font-weight:600;">
                                                                        <i class="fa-solid fa-ban"></i> Quản lý đã bác bỏ
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="badge" style="background:#fef3c7; color:#b45309; font-size:12px; padding:4px 8px; border-radius:4px; font-weight:600;">
                                                                        <i class="fa-solid fa-hourglass-half"></i> Chờ Quản lý ghi nhận
                                                                    </span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </div>

                                                    <p style="margin: 0 0 6px 0; font-size: 13px; color: #334155;">
                                                        <strong>Mô tả sự cố từ khách:</strong> <c:out value="${dc.description}" />
                                                    </p>
                                                    <c:if test="${not empty dc.incidentDateTime}">
                                                        <p style="margin: 0 0 6px 0; font-size: 12.5px; color: #64748b;">
                                                            <i class="fa-regular fa-clock"></i> Thời điểm xảy ra: <fmt:formatDate value="${dc.incidentDateTime}" pattern="HH:mm dd/MM/yyyy" />
                                                        </p>
                                                    </c:if>
                                                    <c:if test="${not empty dc.managerNote}">
                                                        <div style="margin: 6px 0 8px 0; font-size: 13px; color: #0369a1; background: #e0f2fe; padding: 8px 12px; border-radius: 6px;">
                                                            <strong><i class="fa-solid fa-user-tie"></i> Ý kiến / Hướng dẫn của Quản lý:</strong> <c:out value="${dc.managerNote}" />
                                                        </div>
                                                    </c:if>

                                                    <!-- Ảnh hiện trường & hóa đơn gara (nếu có) -->
                                                    <c:if test="${not empty dc.images || not empty dc.repairedPhotoUrl || not empty dc.invoicePhotoUrl}">
                                                        <div style="display: flex; gap: 8px; flex-wrap: wrap; margin-top: 8px; align-items: center;">
                                                            <small style="color: #64748b; font-size: 12px; font-weight: 600; display: block; width: 100%;">Hình ảnh / Biên lai đính kèm:</small>
                                                            <c:forEach items="${dc.images}" var="img">
                                                                <a href="${pageContext.request.contextPath}/${img.photoUrl}" target="_blank" style="display: inline-block; width: 64px; height: 48px; border-radius: 4px; overflow: hidden; border: 1px solid #cbd5e1;">
                                                                    <img src="${pageContext.request.contextPath}/${img.photoUrl}" alt="Ảnh sự cố" style="width: 100%; height: 100%; object-fit: cover;">
                                                                </a>
                                                            </c:forEach>
                                                            <c:if test="${not empty dc.repairedPhotoUrl}">
                                                                <a href="${pageContext.request.contextPath}/${dc.repairedPhotoUrl}" target="_blank" style="display: inline-block; width: 64px; height: 48px; border-radius: 4px; overflow: hidden; border: 1px solid #0284c7;" title="Ảnh xe sau khắc phục">
                                                                    <img src="${pageContext.request.contextPath}/${dc.repairedPhotoUrl}" alt="Ảnh khắc phục" style="width: 100%; height: 100%; object-fit: cover;">
                                                                </a>
                                                            </c:if>
                                                            <c:if test="${not empty dc.invoicePhotoUrl}">
                                                                <a href="${pageContext.request.contextPath}/${dc.invoicePhotoUrl}" target="_blank" style="display: inline-block; width: 64px; height: 48px; border-radius: 4px; overflow: hidden; border: 1px solid #16a34a;" title="Hóa đơn biên lai sửa chữa">
                                                                    <img src="${pageContext.request.contextPath}/${dc.invoicePhotoUrl}" alt="Hóa đơn" style="width: 100%; height: 100%; object-fit: cover;">
                                                                </a>
                                                            </c:if>
                                                        </div>
                                                    </c:if>
                                                </div>
                                            </c:forEach>

                                            <!-- Form cho Staff nhập số tiền khấu hao xe vì sự cố -->
                                            <div style="background: #fff; border: 1.5px solid #ef4444; border-radius: 8px; padding: 16px; margin-top: 14px;">
                                                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                                                    <div>
                                                        <label style="display: block; font-weight: 700; color: #991b1b; margin-bottom: 6px; font-size: 13.5px;">
                                                            <i class="fa-solid fa-money-bill-wave"></i> Số tiền khấu hao xe vì sự cố (Staff quyết định) (VNĐ) *
                                                        </label>
                                                        <input type="number" step="1000" min="0" name="incidentDepreciationFee" id="incidentDepreciationInput" 
                                                               class="form-control" style="width: 100%; border: 1.5px solid #dc2626; border-radius: 6px; padding: 10px; font-size: 15px; font-weight: bold; color: #dc2626;"
                                                               value="${not empty enteredIncidentDepreciation ? enteredIncidentDepreciation : (not empty damageCases[0].approvedRepairCost && damageCases[0].approvedRepairCost > 0 ? damageCases[0].approvedRepairCost : 0)}" 
                                                               placeholder="Nhập số tiền khấu hao (0 nếu miễn trừ)..." oninput="recalculateFees()">
                                                        <small style="display: block; color: #64748b; font-size: 11.5px; margin-top: 4px;">
                                                            Nhân viên trực tiếp đánh giá hiện trạng xe và chốt số tiền khấu hao. Số tiền này sẽ tự động khấu trừ vào cọc.
                                                        </small>
                                                    </div>
                                                    <div>
                                                        <label style="display: block; font-weight: 600; color: #334155; margin-bottom: 6px; font-size: 13.5px;">
                                                            <i class="fa-solid fa-comment-dots"></i> Ghi chú đối soát &amp; Đánh giá tổn thất sự cố của Staff:
                                                        </label>
                                                        <textarea name="staffIncidentAssessment" id="staffIncidentAssessment" rows="2" class="form-control"
                                                                  style="width: 100%; border: 1px solid var(--border); border-radius: 6px; padding: 8px 10px; font-size: 13px;"
                                                                  placeholder="Ghi chú đánh giá thực tế của nhân viên hiện trường khi thu hồi xe..."><c:out value="${enteredStaffIncidentAssessment}" /></textarea>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 14px 16px; display: flex; align-items: center; gap: 12px; margin-bottom: 24px;">
                                            <i class="fa-solid fa-circle-check" style="font-size: 22px; color: #16a34a;"></i>
                                            <div>
                                                <strong style="color: #15803d; font-size: 14px;">Không có sự cố phát sinh trong chuyến đi</strong>
                                                <p style="margin: 2px 0 0 0; color: #166534; font-size: 12.5px;">Khách hàng không báo cáo bất kỳ sự cố hay hỏng hóc nào trong suốt thời gian thuê xe.</p>
                                            </div>
                                            <input type="hidden" name="incidentDepreciationFee" id="incidentDepreciationInput" value="0">
                                            <input type="hidden" name="staffIncidentAssessment" id="staffIncidentAssessment" value="">
                                        </div>
                                    </c:otherwise>
                                </c:choose>

                                <!-- CÁC KHOẢN PHÍ PHÁT SINH & BẢNG KÊ CHI TIẾT 5 PHỤ PHÍ -->
                                <h3 style="margin: 0 0 16px 0; font-size: 16px; display: flex; align-items: center; justify-content: space-between;">
                                    <span><i class="fa-solid fa-calculator" style="color: #2563eb;"></i> 4. Bảng tính phụ phí phát sinh (Extra Charges)</span>
                                    <small style="font-size: 12px; font-weight: normal; color: #64748b;">Khấu trừ tự động vào tiền cọc hoàn trả</small>
                                </h3>

                                <c:if test="${not empty approvedExtensionFee and approvedExtensionFee > 0}">
                                    <div style="background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 14px 18px; margin-bottom: 16px; display: flex; align-items: flex-start; gap: 12px;">
                                        <i class="fa-solid fa-business-time" style="font-size: 20px; color: #2563eb; margin-top: 2px;"></i>
                                        <div>
                                            <div style="font-size: 14.5px; font-weight: 700; color: #1e40af; margin-bottom: 3px;">
                                                Tiền thuê gia hạn thêm đã được Quản lý duyệt: 
                                                <span style="color: #1d4ed8;"><fmt:formatNumber value="${approvedExtensionFee}" type="currency" currencySymbol="VNĐ" /></span>
                                            </div>
                                            <div style="font-size: 12.5px; color: #1e3a8a; line-height: 1.4;">
                                                Đơn đặt xe này có yêu cầu gia hạn thời gian thuê xe đã được Quản lý chấp thuận. Khoản tiền thuê thêm này sẽ được tự động tính vào chi phí phát sinh để khấu trừ khi quyết toán cọc.
                                            </div>
                                        </div>
                                    </div>
                                </c:if>

                                <!-- Hidden fields phục vụ Live Calculator -->
                                <input type="hidden" id="bookingScheduledEnd" value="<fmt:formatDate value="${booking.returnDateTime}" pattern="yyyy-MM-dd'T'HH:mm:ss" />">
                                <input type="hidden" id="hourlyRentalRate" value="${not empty hourlyRate ? hourlyRate : 100000}">
                                <input type="hidden" id="dailyRentalRate" value="<c:out value="${not empty booking.rentalAmount ? booking.rentalAmount : 800000}" />">
                                <input type="hidden" name="extensionFee" id="extensionFeeInput" value="<c:out value="${not empty enteredExtensionFee ? enteredExtensionFee : (not empty approvedExtensionFee ? approvedExtensionFee : 0)}" />">
                                <input type="hidden" name="lateFee" id="lateFeeInput" value="<c:out value="${not empty enteredLateFee ? enteredLateFee : 0}" />">
                                <input type="hidden" name="fuelShortageFee" id="fuelFeeInput" value="<c:out value="${not empty enteredFuelFee ? enteredFuelFee : 0}" />">
                                <input type="hidden" name="cleaningFee" id="cleaningFeeInput" value="<c:out value="${not empty enteredCleaningFee ? enteredCleaningFee : 0}" />">
                                <input type="hidden" name="smokingFee" id="smokingFeeInput" value="<c:out value="${not empty enteredSmokingFee ? enteredSmokingFee : 0}" />">
                                <input type="hidden" name="incidentalFees" id="incidentalFees" value="<c:out value="${not empty enteredIncidentalFees ? enteredIncidentalFees : 0}" />">

                                <div style="border: 1.5px solid #cbd5e1; border-radius: 8px; overflow: hidden; margin-bottom: 24px; background: #fff;">
                                    <table style="width: 100%; border-collapse: collapse; font-size: 13.5px;">
                                        <thead>
                                            <tr style="background: #f8fafc; border-bottom: 1.5px solid #cbd5e1; color: #475569; font-weight: 600;">
                                                <th style="padding: 12px 14px; text-align: left; width: 40px;">#</th>
                                                <th style="padding: 12px 14px; text-align: left;">Khoản phụ phí</th>
                                                <th style="padding: 12px 14px; text-align: left;">Căn cứ & Quy tắc tính</th>
                                                <th style="padding: 12px 14px; text-align: right; width: 170px;">Số tiền (VNĐ)</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <!-- 1. Phí trả trễ hạn (LateReturnFee) -->
                                            <tr style="border-bottom: 1px solid #e2e8f0; background: ${isOverdue ? '#fef2f2' : '#fff'};">
                                                <td style="padding: 12px 14px; font-weight: 600; color: #64748b;">1</td>
                                                <td style="padding: 12px 14px;">
                                                    <strong style="display: block; color: #0f172a;">Phí trả trễ hạn (Late Return Fee)</strong>
                                                    <small style="color: #64748b;">Hẹn trả: <fmt:formatDate value="${booking.returnDateTime}" pattern="HH:mm dd/MM/yyyy" /></small>
                                                </td>
                                                <td style="padding: 12px 14px;">
                                                    <span id="lateFeeNoteDisplay" style="font-size: 13px; color: ${isOverdue ? '#dc2626' : '#16a34a'}; font-weight: 500;">
                                                        <c:choose>
                                                            <c:when test="${not empty lateFeeNote}"><c:out value="${lateFeeNote}" /></c:when>
                                                            <c:otherwise>Trả đúng giờ (Không phụ thu)</c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <small style="display: block; color: #94a3b8; font-size: 11px;">Quy tắc: Quá bao nhiêu giờ tính tiền bấy nhiêu giờ x đơn giá giờ cấu hình của xe (<fmt:formatNumber value="${not empty hourlyRate ? hourlyRate : 100000}" type="number" /> VNĐ/h)</small>
                                                </td>
                                                <td style="padding: 12px 14px; text-align: right;">
                                                    <strong id="lateFeeDisplay" style="color: ${isOverdue ? '#dc2626' : '#0f172a'}; font-size: 14px;">
                                                        <fmt:formatNumber value="${not empty backendLateFee ? backendLateFee : 0}" type="number" /> VNĐ
                                                    </strong>
                                                </td>
                                            </tr>
                                            <!-- 2. Phí đường bộ VETC / ePass (Other) -->
                                            <tr style="border-bottom: 1px solid #e2e8f0;">
                                                <td style="padding: 12px 14px; font-weight: 600; color: #64748b;">2</td>
                                                <td style="padding: 12px 14px;">
                                                    <strong style="display: block; color: #0f172a;">Phí đường bộ VETC / ePass (Toll Fee)</strong>
                                                    <small style="color: #64748b;">Tra cứu đối soát trên ứng dụng thu phí ETC</small>
                                                </td>
                                                <td style="padding: 12px 14px;">
                                                    <input type="number" step="1000" min="0" id="tollFeeInput" name="tollFee" class="form-control"
                                                           style="width: 200px; border: 1px solid var(--border); border-radius: 6px; padding: 6px 10px; font-size: 13px;"
                                                           placeholder="Nhập tiền ETC (nếu có)..."
                                                           value="${not empty enteredTollFee ? enteredTollFee : ''}"
                                                           oninput="recalculateFees()">
                                                    <small style="display: block; color: #94a3b8; font-size: 11px; margin-top: 3px;">Nhập số tiền phát sinh từ tài khoản ETC</small>
                                                </td>
                                                <td style="padding: 12px 14px; text-align: right;">
                                                    <span style="color: #64748b; font-size: 12px;">Theo số nhập</span>
                                                </td>
                                            </tr>

                                            <!-- 3. Phụ phí vệ sinh đặc biệt (CleaningFee) -->
                                            <tr style="border-bottom: 1px solid #e2e8f0;">
                                                <td style="padding: 12px 14px; font-weight: 600; color: #64748b;">3</td>
                                                <td style="padding: 12px 14px;">
                                                    <strong style="display: block; color: #0f172a;">Phụ phí vệ sinh xe bẩn (Cleaning Fee)</strong>
                                                    <small style="color: #64748b;">Vết bùn đất dày, chở hải sản / mùi tanh hôi</small>
                                                </td>
                                                <td style="padding: 12px 14px;">
                                                    <label style="display: flex; align-items: center; gap: 8px; cursor: pointer; margin: 0; font-size: 13px;">
                                                        <input type="checkbox" id="chkCleaningFee" ${not empty enteredCleaningFee and enteredCleaningFee > 0 ? 'checked' : ''} style="width: 16px; height: 16px;" onchange="recalculateFees()">
                                                        <span>Áp dụng phụ phí vệ sinh rửa xe chuyên sâu (+150.000 VNĐ)</span>
                                                    </label>
                                                </td>
                                                <td style="padding: 12px 14px; text-align: right;">
                                                    <strong id="cleaningFeeDisplay" style="font-size: 13.5px; color: ${not empty enteredCleaningFee and enteredCleaningFee > 0 ? '#dc2626' : '#475569'}; font-weight: ${not empty enteredCleaningFee and enteredCleaningFee > 0 ? '700' : '500'};">
                                                        <fmt:formatNumber value="${not empty enteredCleaningFee and enteredCleaningFee > 0 ? enteredCleaningFee : 0}" type="number" /> VNĐ
                                                    </strong>
                                                </td>
                                            </tr>

                                            <!-- 4. Phạt vi phạm hút thuốc (SmokingViolationFee) -->
                                            <tr style="border-bottom: 1.5px solid #cbd5e1;">
                                                <td style="padding: 12px 14px; font-weight: 600; color: #64748b;">4</td>
                                                <td style="padding: 12px 14px;">
                                                    <strong style="display: block; color: #0f172a;">Phạt hút thuốc trong xe (Smoking Fee)</strong>
                                                    <small style="color: #64748b;">Tàn thuốc, tàn tro hoặc ám khói thuốc lá</small>
                                                </td>
                                                <td style="padding: 12px 14px;">
                                                    <label style="display: flex; align-items: center; gap: 8px; cursor: pointer; margin: 0; font-size: 13px;">
                                                        <input type="checkbox" id="chkSmokingFee" ${not empty enteredSmokingFee and enteredSmokingFee > 0 ? 'checked' : ''} style="width: 16px; height: 16px;" onchange="recalculateFees()">
                                                        <span>Áp dụng phạt vi phạm quy định hút thuốc (+500.000 VNĐ)</span>
                                                    </label>
                                                </td>
                                                <td style="padding: 12px 14px; text-align: right;">
                                                    <strong id="smokingFeeDisplay" style="font-size: 13.5px; color: ${not empty enteredSmokingFee and enteredSmokingFee > 0 ? '#dc2626' : '#475569'}; font-weight: ${not empty enteredSmokingFee and enteredSmokingFee > 0 ? '700' : '500'};">
                                                        <fmt:formatNumber value="${not empty enteredSmokingFee and enteredSmokingFee > 0 ? enteredSmokingFee : 0}" type="number" /> VNĐ
                                                    </strong>
                                                </td>
                                            </tr>
                                        </tbody>
                                        <tfoot>
                                            <tr style="background: #f1f5f9; font-size: 14px;">
                                                <td colspan="3" style="padding: 14px 18px; text-align: right; font-weight: 700; color: #0f172a;">
                                                    TỔNG CỘNG CÁC KHOẢN PHỤ PHÍ KHẤU TRỪ:
                                                </td>
                                                <td style="padding: 14px 18px; text-align: right;">
                                                    <strong id="totalIncidentalDisplay" style="font-size: 17px; color: #dc2626;">0 VNĐ</strong>
                                                </td>
                                            </tr>
                                        </tfoot>
                                    </table>
                                </div>

                                <!-- BẢNG TÓM TẮT DỰ TOÁN QUYẾT TOÁN CỌC -->
                                <div style="margin-bottom: 24px; background: #f8fafc; border: 1.5px solid #cbd5e1; border-radius: 8px; padding: 16px;">
                                    <div style="font-weight: 700; font-size: 14px; color: #0f172a; margin-bottom: 10px; display: flex; align-items: center; justify-content: space-between;">
                                        <span><i class="fa-solid fa-file-invoice-dollar" style="color: #2563eb;"></i> Kế hoạch quyết toán hoàn tiền cọc</span>
                                    </div>

                                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(140px, 1fr)); gap: 10px; margin-bottom: 12px;">
                                        <div style="background: #fff; padding: 10px; border-radius: 6px; border: 1px solid #e2e8f0;">
                                            <span style="color: #64748b; font-size: 11.5px; display: block;">Tiền cọc ban đầu:</span>
                                            <strong id="summaryInitialDeposit" style="font-size: 13.5px; color: #0f172a;">
                                                <fmt:formatNumber value="${not empty booking.depositAmount ? booking.depositAmount : 5000000}" type="number" /> VNĐ
                                            </strong>
                                            <input type="hidden" id="staffDepositAmountVal" value="${not empty booking.depositAmount ? booking.depositAmount : 5000000}">
                                            <input type="hidden" id="serverExtraPaidAmount" value="${not empty extraPaidAmount ? extraPaidAmount : 0}">
                                            <input type="hidden" id="bookingIdVal" value="${booking.bookingId}">
                                            <input type="hidden" id="bookingCodeVal" value="${booking.bookingCode}">
                                            <input type="hidden" id="contextPathVal" value="${pageContext.request.contextPath}">
                                        </div>
                                        <div style="background: #fff; padding: 10px; border-radius: 6px; border: 1px solid #e2e8f0;">
                                            <span style="color: #64748b; font-size: 11.5px; display: block;">Khấu trừ phụ phí:</span>
                                            <strong id="summaryTotalIncidental" style="font-size: 13.5px; color: #d97706;">-0 VNĐ</strong>
                                        </div>
                                        <div style="background: #fff; padding: 10px; border-radius: 6px; border: 1px solid #e2e8f0;">
                                            <span style="color: #64748b; font-size: 11.5px; display: block;">Khấu hao sự cố &amp; Hư hại:</span>
                                            <strong id="summaryDamageCost" style="font-size: 13.5px; color: #dc2626;">-0 VNĐ</strong>
                                        </div>
                                    </div>

                                    <div id="boxNetRefundPart1" style="background: #ecfdf5; padding: 12px 14px; border-radius: 6px; border: 1.5px solid #a7f3d0; display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px;">
                                        <div id="labelNetRefundPart1">
                                            <strong style="color: #047857; font-size: 13px; display: block;">Dự kiến thực hoàn cọc cho khách:</strong>
                                            <small style="color: #065f46; font-size: 11.5px;">Thực nhận sau khi trừ phụ phí và bồi thường hư hại (Tiền phạt do tài xế tự chịu)</small>
                                        </div>
                                        <strong id="summaryNetRefundPart1" style="font-size: 17px; color: #16a34a;">5.000.000 VNĐ</strong>
                                    </div>

                                    <!-- KHỐI THÔNG BÁO CHI PHÍ VƯỢT CỌC CẦN THU BỔ SUNG (KHI CHƯA THANH TOÁN) -->
                                    <div id="boxExtraPaymentAction" style="display: none; margin-bottom: 12px; padding: 14px 16px; background: #fff7ed; border: 1.5px solid #fdba74; border-radius: 8px; box-shadow: 0 2px 8px rgba(234,88,12,0.08);">
                                        <div>
                                            <div style="font-weight: 700; color: #9a3412; font-size: 14px; display: flex; align-items: center; gap: 6px;">
                                                <i class="fa-solid fa-triangle-exclamation" style="color: #ea580c; font-size: 16px;"></i> Chi phí phát sinh vượt cọc cần thu bổ sung: <span id="textExtraAmountNeeded" style="color: #dc2626; font-size: 16px; font-weight: 800;">0 VNĐ</span>
                                            </div>
                                            <div style="font-size: 12px; color: #7c2d12; margin-top: 3px;">
                                                Tiền cọc ban đầu không đủ bù đắp. Vui lòng bấm nút <strong>"Thanh toán và hoàn tất trả xe"</strong> ở bên dưới để quét mã VietQR MBBank.
                                            </div>
                                        </div>
                                    </div>

                                    <!-- KHỐI THÔNG BÁO ĐÃ THANH TOÁN BỔ SUNG (KHI ĐÃ QUÉT MÃ VIETQR) -->
                                    <div id="boxExtraPaymentPaid" style="display: none; margin-bottom: 12px; padding: 14px 16px; background: #ecfdf5; border: 1.5px solid #86efac; border-radius: 8px; box-shadow: 0 2px 8px rgba(22,163,74,0.08);">
                                        <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px;">
                                            <div style="display: flex; align-items: center; gap: 10px;">
                                                <i class="fa-solid fa-circle-check" style="color: #16a34a; font-size: 22px;"></i>
                                                <div>
                                                    <div style="color: #065f46; font-size: 14px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px;">
                                                        TIỀN ĐỀN BÙ & PHỤ PHÍ VƯỢT CỌC: 
                                                        <span style="background: #16a34a; color: #fff; font-size: 11px; font-weight: 700; padding: 2px 8px; border-radius: 4px;">ĐÃ THANH TOÁN</span>
                                                    </div>
                                                    <div style="font-size: 12px; color: #047857; margin-top: 3px;">
                                                        Khách hàng đã thanh toán bổ sung: <strong id="textExtraAmountPaid" style="color: #16a34a; font-size: 13.5px;">0 VNĐ</strong> qua VietQR MBBank.
                                                    </div>
                                                </div>
                                            </div>
                                            <span style="background: #dcfce7; color: #15803d; border: 1px solid #bbf7d0; padding: 6px 12px; border-radius: 6px; font-size: 12px; font-weight: 600;">
                                                <i class="fa-solid fa-receipt"></i> Đã ghi nhận vào hóa đơn
                                            </span>
                                        </div>
                                    </div>

                                    <div style="font-size: 12px; color: #475569; line-height: 1.5;">
                                        <i class="fa-solid fa-circle-info" style="color: #2563eb;"></i> Toàn bộ tiền cọc sẽ được tính riêng cho phần đền bù hư hại và phụ phí phát sinh. Mọi khoản phạt nguội/vi phạm giao thông sẽ do tài xế tự chịu trách nhiệm trực tiếp.
                                    </div>
                                </div>

                                <!-- XÁC NHẬN ĐỒNG Ý BIÊN BẢN NGHIỆM THU TRẢ XE -->
                                <div style="background: #f8fafc; border: 1px solid var(--border); border-radius: 8px; padding: 16px; margin-bottom: 24px;">
                                    <p style="line-height: 1.7; margin: 0; color: var(--text-main); font-size: 14px;">
                                        <i class="fa-solid fa-circle-check" style="color: #16a34a; margin-right: 8px;"></i>
                                        Khách hàng <strong><c:out value="${not empty customer.fullName ? customer.fullName : 'Khách hàng'}"/></strong> đã cùng nhân viên kiểm tra, xác nhận chỉ số ODO, mức nhiên liệu và hiện trạng xe khi hoàn tất trả xe.
                                    </p>
                                    <input type="hidden" name="customerSignature" id="customerSignature" value="Đã xác nhận nghiệm thu trả xe">
                                </div>

                                <!-- THAO TÁC SUBMIT -->
                                <div style="text-align: right; border-top: 1px solid var(--border); padding-top: 20px;">
                                    <div style="display: flex; justify-content: flex-end; gap: 12px; align-items: center;">
                                        <a href="${pageContext.request.contextPath}/staff/return-inspection" class="btn btn-outline" 
                                           style="padding: 10px 20px; border: 1px solid var(--border); border-radius: 8px; text-decoration: none; color: var(--text-main); font-weight: 500;">
                                            Hủy bỏ
                                        </a>
                                        
                                        <!-- Nút chuyển sang trang thanh toán bổ sung khi vượt cọc và chưa trả -->
                                        <button type="button" id="btnBottomExtraPay" onclick="goToExtraPaymentFromSummary()" class="btn btn-warning" 
                                                style="display: none; padding: 12px 24px; font-size: 15px; font-weight: 700; background: #ea580c; color: #fff; border: none; border-radius: 8px; cursor: pointer; align-items: center; gap: 8px;">
                                            <i class="fa-solid fa-qrcode"></i> Thanh toán và hoàn tất trả xe
                                        </button>

                                        <!-- Nút khi xe bình thường -->
                                        <button type="submit" id="btnNormalReturn" class="btn btn-primary" 
                                                style="padding: 12px 24px; font-size: 15px; font-weight: 600; background: #111; color: #fff; border: none; border-radius: 8px; cursor: pointer;">
                                            <i class="fa-solid fa-check"></i> Hoàn tất nghiệm thu trả xe
                                        </button>
                                        
                                        <!-- Nút khi có hư hại mới -->
                                        <button type="submit" id="btnDamageReturn" class="btn btn-danger" 
                                                style="display: none; padding: 12px 24px; font-size: 15px; font-weight: 600; background: #dc2626; color: #fff; border: none; border-radius: 8px; cursor: pointer;">
                                            <i class="fa-solid fa-check"></i> Hoàn tất nghiệm thu trả xe
                                        </button>
                                    </div>
                                    <small id="returnHint" style="display: none; margin-top: 8px; color: #dc2626; font-weight: 500;"></small>
                                </div>
                            </form>
                        </c:when>

                        <%-- TRƯỜNG HỢP 3: CHƯA CHỌN BOOKING --%>
                        <c:otherwise>
                            <div style="margin-top: 10px; margin-bottom: 24px;">
                                <h3 style="font-size: 18px; margin-bottom: 16px;">Danh sách xe chờ trả (Đang thuê)</h3>
                                <c:choose>
                                    <c:when test="${empty pendingBookings}">
                                        <div style="text-align: center; padding: 40px 20px 32px 20px;">
                                            <i class="fa-solid fa-car-rear" style="font-size: 44px; color: #94a3b8; margin-bottom: 12px; display: block;"></i>
                                            <p style="color: var(--text-muted); margin: 0; font-size: 13px;">Hiện không có xe nào đang thuê chờ trả.</p>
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
                                                        <th style="padding: 12px 8px; font-weight: 600;">TRẢ XE</th>
                                                        <th style="padding: 12px 8px; font-weight: 600;">THAO TÁC</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <c:forEach var="item" items="${pendingBookings}">
                                                        <tr class="return-booking-row" data-overdue="${item.overdue}" style="border-bottom: 1px solid #f3f4f6;">
                                                            <td style="padding: 12px 8px; font-weight: bold;">
                                                                ${item.bookingCode}
                                                                <c:if test="${item.overdue}">
                                                                    <span style="background: #fee2e2; color: #dc2626; font-size: 11px; font-weight: 600; padding: 2px 6px; border-radius: 4px; margin-left: 4px;">
                                                                        Quá hạn
                                                                    </span>
                                                                </c:if>
                                                            </td>
                                                            <td style="padding: 12px 8px;">
                                                                <div style="font-weight: 500;">${item.customerName}</div>
                                                                <div style="color: #6b7280; font-size: 12px;">${item.customerPhone}</div>
                                                            </td>
                                                            <td style="padding: 12px 8px; color: #374151;">${item.carName}</td>
                                                            <td style="padding: 12px 8px; color: #374151;">
                                                                <fmt:formatDate value="${item.returnDateTime}" pattern="dd/MM/yyyy HH:mm" />
                                                                <c:if test="${item.overdue && not empty item.overdueText}">
                                                                    <div style="color: #dc2626; font-size: 11.5px; font-weight: 500; margin-top: 2px;">
                                                                        <i class="fa-solid fa-triangle-exclamation"></i> Trễ ${item.overdueText}
                                                                    </div>
                                                                </c:if>
                                                            </td>
                                                            <td style="padding: 12px 8px;">
                                                                <a href="${pageContext.request.contextPath}/staff/return-inspection?bookingCode=${item.bookingCode}" 
                                                                   style="background:#111; color:#fff; padding: 6px 12px; border-radius: 4px; text-decoration: none; font-size: 13px; font-weight: 500; display: inline-block;">
                                                                    Làm thủ tục trả
                                                                </a>
                                                            </td>
                                                        </tr>
                                                    </c:forEach>
                                                    <tr id="noOverdueRow" style="display: none;">
                                                        <td colspan="5" style="text-align: center; padding: 30px 16px; color: #64748b; font-size: 13px;">
                                                            <i class="fa-solid fa-circle-check" style="color: #16a34a; font-size: 20px; display: block; margin-bottom: 8px;"></i>
                                                            Không có xe nào đang bị quá hạn trả.
                                                        </td>
                                                    </tr>
                                                </tbody>
                                            </table>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- DANH SÁCH 5 XE VỪA THU HỒI GẦN ĐÂY -->
                            <c:if test="${not empty recentReturns}">
                                <div style="margin-top: 24px;">
                                    <h4 style="margin: 0 0 12px 0; font-size: 15px; color: #0f172a; display: flex; align-items: center; gap: 8px;">
                                        <i class="fa-solid fa-clock" style="color: #16a34a;"></i> Đơn vừa thu hồi gần đây (Xem lại biên bản)
                                    </h4>
                                    <div class="table-responsive" style="border: 1px solid var(--border); border-radius: 8px; overflow: hidden;">
                                        <table style="width: 100%; border-collapse: collapse; font-size: 13px;">
                                            <thead>
                                                <tr style="background: #f8fafc; border-bottom: 1px solid var(--border); text-align: left;">
                                                    <th style="padding: 10px 14px;">Mã Booking</th>
                                                    <th style="padding: 10px 14px;">Trạng thái Hợp đồng</th>
                                                    <th style="padding: 10px 14px; text-align: right;">Thao tác</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach items="${recentReturns}" var="rb">
                                                    <tr style="border-bottom: 1px solid var(--border);">
                                                        <td style="padding: 10px 14px;">
                                                            <strong><c:out value="${rb.bookingCode}" /></strong>
                                                        </td>
                                                        <td style="padding: 10px 14px;">
                                                            <span class="badge ${rb.bookingStatus == 'Completed' ? 'badge-success' : 'badge-warning'}" style="padding:2px 8px; border-radius:4px; font-weight:600;">
                                                                <c:out value="${rb.bookingStatus}" />
                                                            </span>
                                                        </td>
                                                        <td style="padding: 10px 14px; text-align: right;">
                                                            <a href="${pageContext.request.contextPath}/staff/return-inspection?bookingCode=${rb.bookingCode}" 
                                                               class="btn btn-sm" 
                                                               style="background:#e0f2fe; color:#0369a1; padding:6px 12px; border-radius:6px; text-decoration:none; font-weight:600; font-size:12px;">
                                                                <i class="fa-solid fa-eye"></i> Xem biên bản
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </main>
    </div>

    <script src="${pageContext.request.contextPath}/js/staff-return.js?v=<%= System.currentTimeMillis() %>"></script>
    <script>
    document.addEventListener('DOMContentLoaded', function() {
        if (typeof restoreReturnInspectionDraft === 'function') {
            restoreReturnInspectionDraft();
        }
        if (typeof updateExtraPaymentUI === 'function') {
            updateExtraPaymentUI();
        }
        setTimeout(function() {
            if (typeof updateExtraPaymentUI === 'function') updateExtraPaymentUI();
        }, 100);
        setTimeout(function() {
            if (typeof updateExtraPaymentUI === 'function') updateExtraPaymentUI();
        }, 500);
    });
    </script>
</body>
</html>
