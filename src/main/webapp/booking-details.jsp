<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết đơn đặt xe #${booking.bookingCode} - aCRS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .booking-layout {
            display: grid;
            grid-template-columns: 1fr 420px;
            gap: 32px;
            padding: 36px 0 60px;
        }
        @media (max-width: 992px) {
            .booking-layout { grid-template-columns: 1fr; }
        }
        .booking-card {
            background: #ffffff;
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 28px;
            box-shadow: var(--shadow-sm);
            margin-bottom: 24px;
        }
        .timer-badge {
            background: #fffbeb;
            border: 1px solid #fde68a;
            color: #92400e;
            padding: 16px 20px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 24px;
            box-shadow: 0 4px 12px rgba(245, 158, 11, 0.08);
        }
        .countdown-digits {
            font-size: 24px;
            font-weight: 800;
            color: #b45309;
            font-family: monospace;
            letter-spacing: 2px;
        }
        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px dashed var(--border-color);
            font-size: 14px;
        }
        .info-row:last-child {
            border-bottom: none;
        }
        .status-badge {
            font-weight: 700;
            font-size: 13px;
            padding: 6px 14px;
            border-radius: 20px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .status-pending { background: #fef3c7; color: #92400e; }
        .status-confirmed { background: #dcfce7; color: #166534; }
        .status-inprogress { background: #e0f2fe; color: #0369a1; }
        .status-completed { background: #f3f4f6; color: #374151; }
        .status-cancelled { background: #fee2e2; color: #991b1b; }

        /* Modal Styles */
        .modal-backdrop {
            display: none;
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }
        .modal-box {
            background: #ffffff;
            border-radius: 16px;
            max-width: 520px;
            width: 90%;
            padding: 28px;
            box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1), 0 10px 10px -5px rgba(0,0,0,0.04);
        }

        @media print {
            header, .no-print, .btn, .timer-badge { display: none !important; }
            .booking-layout { display: block; }
            .booking-card { border: none; box-shadow: none; padding: 0; }
        }
    </style>
</head>
<body style="background: var(--bg-main);">

    <!-- Header Navigation -->
    <div class="no-print">
        <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>
    </div>

    <!-- Back Button to Exit below Top Navbar -->
    <div class="container no-print" style="max-width: 1200px; margin: 20px auto 0; padding: 0 20px;">
        <a href="${pageContext.request.contextPath}/my-bookings" style="display: inline-flex; align-items: center; gap: 8px; color: #111827; font-weight: 600; font-size: 14px; text-decoration: none; padding: 8px 16px; border-radius: 8px; background: #ffffff; border: 1px solid #e4e4e7; box-shadow: 0 1px 2px rgba(0,0,0,0.05); transition: all 0.2s;" onmouseover="this.style.background='#f4f4f5'" onmouseout="this.style.background='#ffffff'">
            <i class="fa-solid fa-arrow-left"></i> Chuyến đi của tôi
        </a>
    </div>

    <main>
        <div class="container booking-layout">
            
            <!-- LEFT COLUMN: Order Details & Status Workflow -->
            <div>
                
                <!-- Alert Notifications -->
                <c:if test="${paymentStatusParam == 'success'}">
                    <div style="background: #ecfdf5; border: 1px solid #6ee7b7; color: #065f46; padding: 16px 20px; border-radius: 12px; margin-bottom: 24px; display: flex; align-items: center; gap: 14px; box-shadow: 0 4px 6px -1px rgba(16, 185, 129, 0.1);">
                        <i class="fa-solid fa-circle-check" style="font-size: 26px; color: #10b981;"></i>
                        <div>
                            <div style="font-size: 16px; font-weight: 700;">Thanh toán trực tuyến thành công!</div>
                            <div style="font-size: 13px; color: #047857; margin-top: 2px;">Giao dịch qua VNPay đã được ghi nhận. Đơn đặt xe của bạn đã chính thức chuyển sang trạng thái <strong>Đã xác nhận (Confirmed)</strong>.</div>
                        </div>
                    </div>
                </c:if>

                <c:if test="${paymentStatusParam == 'failed'}">
                    <div style="background: #fef2f2; border: 1px solid #fca5a5; color: #991b1b; padding: 16px 20px; border-radius: 12px; margin-bottom: 24px; display: flex; align-items: center; gap: 14px;">
                        <i class="fa-solid fa-circle-exclamation" style="font-size: 24px; color: #ef4444;"></i>
                        <div>
                            <div style="font-size: 15px; font-weight: 700;">Thanh toán chưa hoàn tất hoặc bị hủy</div>
                            <div style="font-size: 13px; color: #b91c1c; margin-top: 2px;">Giao dịch qua VNPay chưa thành công (Mã lỗi: ${errCodeParam}). Đơn xe vẫn được giữ trong thời gian đếm ngược. Vui lòng thanh toán lại!</div>
                        </div>
                    </div>
                </c:if>

                <!-- 15-Minute Countdown for Pending Payment -->
                <c:if test="${booking.bookingStatus == 'PendingPayment'}">
                    <div class="timer-badge">
                        <div style="display: flex; align-items: center; gap: 14px;">
                            <div style="width: 44px; height: 44px; border-radius: 50%; background: #fef3c7; display: flex; align-items: center; justify-content: center; font-size: 20px; color: #b45309;">
                                <i class="fa-regular fa-clock"></i>
                            </div>
                            <div>
                                <div style="font-size: 15px; font-weight: 700; color: #78350f;">Thời gian tạm giữ chỗ xe</div>
                                <div style="font-size: 12px; color: #92400e;">Đơn đặt xe được giữ trong 15 phút. Vui lòng thanh toán để xác nhận.</div>
                            </div>
                        </div>
                        <div id="countdownBox" class="countdown-digits">15:00</div>
                    </div>
                </c:if>

                <!-- Booking Confirmed Card (Only when Confirmed) -->
                <c:if test="${booking.bookingStatus == 'Confirmed'}">
                    <div class="booking-card" style="background: #f0fdf4; border: 1.5px solid #86efac; box-shadow: 0 4px 12px rgba(16, 185, 129, 0.08);">
                        <div style="display: flex; align-items: center; gap: 18px;">
                            <div style="width: 52px; height: 52px; border-radius: 12px; background: #16a34a; color: white; display: flex; align-items: center; justify-content: center; font-size: 24px; flex-shrink: 0; box-shadow: 0 4px 8px rgba(22, 163, 74, 0.25);">
                                <i class="fa-solid fa-circle-check"></i>
                            </div>
                            <div style="flex: 1;">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <span class="status-badge status-confirmed" style="margin: 0; padding: 2px 10px; font-size: 12px;">
                                        <i class="fa-solid fa-circle-check"></i> Đã xác nhận giữ xe
                                    </span>
                                </div>
                                <h3 style="font-size: 18px; font-weight: 800; color: #14532d; margin-top: 6px; margin-bottom: 4px;">
                                    Sẵn sàng đón xe tại trạm!
                                </h3>
                                <p style="font-size: 14px; color: #166534; line-height: 1.5; margin: 0;">
                                    Quý khách vui lòng cung cấp mã đơn <strong>#${booking.bookingCode}</strong> hoặc số điện thoại cho nhân viên tại trạm để tiến hành giao nhận xe.
                                </p>
                            </div>
                        </div>
                    </div>
                </c:if>

                <!-- Completed Trip & Invoice Card (Only when Completed) -->
                <c:if test="${booking.bookingStatus == 'Completed'}">
                    <div class="booking-card" style="background: linear-gradient(135deg, #f0fdf4 0%, #ecfdf5 100%); border: 1.5px solid #86efac; box-shadow: 0 4px 12px rgba(16, 185, 129, 0.08);">
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 20px; flex-wrap: wrap;">
                            <div style="display: flex; align-items: center; gap: 18px;">
                                <div style="width: 52px; height: 52px; border-radius: 12px; background: #059669; color: white; display: flex; align-items: center; justify-content: center; font-size: 24px; flex-shrink: 0; box-shadow: 0 4px 8px rgba(5, 150, 105, 0.25);">
                                    <i class="fa-solid fa-file-invoice-dollar"></i>
                                </div>
                                <div>
                                    <div style="display: flex; align-items: center; gap: 8px;">
                                        <span class="status-badge status-completed" style="margin: 0; padding: 2px 10px; font-size: 12px;">
                                            <i class="fa-solid fa-flag-checkered"></i> Chuyến đi đã hoàn tất
                                        </span>
                                        <span style="font-size: 12px; color: #047857; font-weight: 600;">
                                            <i class="fa-solid fa-check-double"></i> Đã quyết toán hoàn cọc
                                        </span>
                                    </div>
                                    <h3 style="font-size: 18px; font-weight: 800; color: #065f46; margin-top: 6px; margin-bottom: 4px;">
                                        Hóa đơn VAT & Bảng quyết toán đã được phát hành
                                    </h3>
                                    <p style="font-size: 13px; color: #047857; line-height: 1.4; margin: 0;">
                                        Biên lai chi tiết toàn bộ tiền thuê, thuế VAT, tiền cọc và lịch sử hoàn tiền Napas 24/7 đã sẵn sàng để kiểm tra hoặc in ấn.
                                    </p>
                                </div>
                            </div>
                            <div>
                                <a href="${pageContext.request.contextPath}/invoice?code=${booking.bookingCode}" target="_blank" class="btn" style="padding: 12px 24px; font-size: 14px; border-radius: 8px; background: #059669; color: #ffffff; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 4px 10px rgba(5, 150, 105, 0.3);">
                                    <i class="fa-solid fa-file-invoice"></i> Xem & In Hóa đơn điện tử
                                </a>
                            </div>
                        </div>
                    </div>
                </c:if>

                <!-- Main Booking Details Card -->
                <div class="booking-card">
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; padding-bottom: 16px; border-bottom: 1px solid var(--border-color); flex-wrap: gap: 12px;">
                        <div>
                            <span style="font-size: 12px; color: var(--text-muted); text-transform: uppercase; font-weight: 700; letter-spacing: 0.5px;">Mã đặt xe (Booking Code)</span>
                            <h2 style="font-size: 24px; font-weight: 800; color: var(--text-dark); margin-top: 4px;">#${booking.bookingCode}</h2>
                        </div>
                        <div>
                            <c:choose>
                                <c:when test="${booking.bookingStatus == 'PendingPayment'}">
                                    <span class="status-badge status-pending"><i class="fa-solid fa-hourglass-half"></i> Chờ thanh toán</span>
                                </c:when>
                                <c:when test="${booking.bookingStatus == 'Confirmed'}">
                                    <span class="status-badge status-confirmed"><i class="fa-solid fa-circle-check"></i> Đã xác nhận</span>
                                </c:when>
                                <c:when test="${booking.bookingStatus == 'InProgress'}">
                                    <c:choose>
                                        <c:when test="${not empty booking.actualReturnDateTime}">
                                            <span class="status-badge status-completed"><i class="fa-solid fa-circle-check"></i> Đã trả xe</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="status-badge status-inprogress"><i class="fa-solid fa-car"></i> Đang thuê xe</span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:when>
                                <c:when test="${booking.bookingStatus == 'Completed'}">
                                    <span class="status-badge status-completed"><i class="fa-solid fa-flag-checkered"></i> Đã hoàn thành</span>
                                </c:when>
                                <c:when test="${booking.bookingStatus == 'Cancelled'}">
                                    <span class="status-badge status-cancelled"><i class="fa-solid fa-ban"></i> Đã hủy</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="status-badge status-pending">${booking.bookingStatus}</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <!-- Rental Schedule Details -->
                    <h3 style="font-size: 16px; font-weight: 700; margin-bottom: 16px; color: var(--text-dark);">
                        <i class="fa-solid fa-calendar-days" style="color: var(--accent-color); margin-right: 8px;"></i> Lịch trình chuyến đi
                    </h3>

                    <div style="background: #fafafa; border: 1px solid var(--border-color); border-radius: 12px; padding: 18px; margin-bottom: 24px;">
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Thời gian nhận xe:</span>
                            <strong><fmt:formatDate value="${booking.pickupDateTime}" pattern="HH:mm - dd/MM/yyyy"/></strong>
                        </div>
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Thời gian trả xe:</span>
                            <strong><fmt:formatDate value="${booking.returnDateTime}" pattern="HH:mm - dd/MM/yyyy"/></strong>
                        </div>
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Địa điểm giao nhận xe:</span>
                            <span><strong>${booking.pickupLocation}</strong></span>
                        </div>
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Trạng thái xe trong bãi:</span>
                            <span style="color: #166534; font-weight: 600;"><i class="fa-solid fa-circle-check"></i> Đã khóa vị trí xe Available</span>
                        </div>
                    </div>

                    <!-- Customer Driver Details -->
                    <h3 style="font-size: 16px; font-weight: 700; margin-bottom: 16px; color: var(--text-dark);">
                        <i class="fa-solid fa-id-card" style="color: var(--accent-color); margin-right: 8px;"></i> Thông tin người lái xe
                    </h3>

                    <div style="background: #fafafa; border: 1px solid var(--border-color); border-radius: 12px; padding: 18px; margin-bottom: 28px;">
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Họ và tên:</span>
                            <strong>${not empty customerUser ? customerUser.fullName : sessionScope.user.fullName}</strong>
                        </div>
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Số điện thoại:</span>
                            <strong>${not empty customerUser ? customerUser.phoneNumber : sessionScope.user.phoneNumber}</strong>
                        </div>
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Email nhận thông báo:</span>
                            <strong>${not empty customerUser ? customerUser.email : sessionScope.user.email}</strong>
                        </div>
                    </div>

                    <!-- Payment Action Area (Pending Payment) -->
                    <c:if test="${booking.bookingStatus == 'PendingPayment'}">
                        <div style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 12px; padding: 22px;">
                            <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 16px;">
                                <div>
                                    <div style="font-size: 16px; font-weight: 700; color: #166534;">Cổng thanh toán trực tuyến VNPay</div>
                                    <div style="font-size: 13px; color: #15803d; margin-top: 4px;">Đơn hàng đã sẵn sàng. Vui lòng bấm nút bên dưới để chuyển tiếp sang cổng thanh toán VNPay.</div>
                                </div>
                                <div style="display: flex; gap: 12px; flex-wrap: wrap;">
                                    <a href="${pageContext.request.contextPath}/vnpay-payment?code=${booking.bookingCode}" 
                                       class="btn btn-primary" 
                                       style="padding: 12px 24px; font-size: 14px; border-radius: 8px; background: #059669; border: none; text-decoration: none; color: #fff; font-weight: 700; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 4px 6px -1px rgba(5,150,105,0.25);">
                                        <i class="fa-solid fa-credit-card"></i> Cổng VNPay Sandbox
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:if>

                    <!-- Payment Transactions History if available -->
                    <c:if test="${not empty paymentTransactions}">
                        <div style="margin-top: 28px;">
                            <h3 style="font-size: 16px; font-weight: 700; margin-bottom: 14px; color: var(--text-dark);">
                                <i class="fa-solid fa-receipt" style="color: var(--accent-color); margin-right: 8px;"></i> Lịch sử giao dịch điện tử
                            </h3>
                            <div style="border: 1px solid var(--border-color); border-radius: 10px; overflow: hidden;">
                                <table style="width: 100%; border-collapse: collapse; font-size: 13px; text-align: left;">
                                    <thead style="background: #f8fafc; border-bottom: 1px solid var(--border-color);">
                                        <tr>
                                            <th style="padding: 10px 14px;">Mã giao dịch</th>
                                            <th style="padding: 10px 14px;">Phương thức</th>
                                            <th style="padding: 10px 14px;">Số tiền</th>
                                            <th style="padding: 10px 14px;">Thời gian</th>
                                            <th style="padding: 10px 14px;">Trạng thái</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="tx" items="${paymentTransactions}">
                                            <tr style="border-bottom: 1px solid #f1f5f9;">
                                                <td style="padding: 10px 14px; font-family: monospace; font-weight: 600;">${tx.transactionRef}</td>
                                                <td style="padding: 10px 14px;">${tx.paymentMethod} (${tx.bankCode})</td>
                                                <td style="padding: 10px 14px; font-weight: 700; color: ${tx.transactionType == 'REFUND' || tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' ? '#059669' : '#1e293b'};">
                                                    <fmt:formatNumber value="${tx.amount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                                    <c:if test="${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund'}">
                                                        <span class="badge" style="background:#dcfce7; color:#166534; font-size:11px; margin-left:4px; padding:2px 6px; border-radius:4px;"><i class="fa-solid fa-arrow-down-left"></i> Hoàn cọc Napas 24/7</span>
                                                    </c:if>
                                                    <c:if test="${tx.transactionType == 'REFUND'}">
                                                        <span class="badge" style="background:#fef3c7; color:#92400e; font-size:11px; margin-left:4px; padding:2px 6px; border-radius:4px;"><i class="fa-solid fa-arrow-down-left"></i> Hoàn tiền thuê</span>
                                                    </c:if>
                                                </td>
                                                <td style="padding: 10px 14px;"><fmt:formatDate value="${tx.payDate}" pattern="HH:mm dd/MM/yyyy"/></td>
                                                <td style="padding: 10px 14px;">
                                                    <span style="color: #16a34a; font-weight: 600;"><i class="fa-solid fa-check"></i> ${tx.transactionStatus}</span>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </c:if>

                    <!-- Order Actions -->
                    <c:if test="${booking.bookingStatus == 'PendingPayment' || booking.bookingStatus == 'Confirmed'}">
                        <div style="margin-top: 28px; display: flex; gap: 12px; flex-wrap: wrap;" class="no-print">
                            <button type="button" onclick="openCancelModal()" class="btn" style="padding: 12px 20px; font-size: 14px; border-radius: 8px; background: #fee2e2; color: #b91c1c; border: 1px solid #fca5a5; font-weight: 600;">
                                <i class="fa-solid fa-ban"></i> Hủy đơn đặt xe
                            </button>
                        </div>
                    </c:if>

                </div>

            </div>

            <!-- RIGHT COLUMN: Vehicle Card & Itemized Summary -->
            <div>
                <div class="booking-card" style="position: sticky; top: 90px;">
                    <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">Tóm tắt đơn đặt xe</h3>
                    
                    <!-- Vehicle Info Header -->
                    <div style="display: flex; gap: 16px; margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color);">
                        <c:set var="bookingCarImg" value="${not empty vehicle.primaryImageUrl ? (vehicle.primaryImageUrl.startsWith('http') || vehicle.primaryImageUrl.startsWith('/') ? vehicle.primaryImageUrl : (pageContext.request.contextPath.concat('/').concat(vehicle.primaryImageUrl))) : 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=400&q=80'}"/>
                        <img src="${bookingCarImg}" 
                             alt="${vehicle.modelName}" 
                             style="width: 110px; height: 75px; object-fit: cover; border-radius: 8px; border: 1px solid var(--border-color);">
                        <div>
                            <h4 style="font-size: 16px; font-weight: 700; color: var(--text-dark); margin-bottom: 4px;">${vehicle.modelName}</h4>
                            <div style="font-size: 12px; color: var(--text-muted);">${vehicle.brandName} · ${vehicle.typeName} ${vehicle.seatCount} chỗ</div>
                            
                            <!-- License Plate Display Rule: Hidden for Customer, Visible for Staff/Admin -->
                            <c:choose>
                                <c:when test="${sessionScope.user.roleId == 1 || sessionScope.user.roleId == 2}">
                                    <div style="font-size: 12px; color: #1d4ed8; font-weight: 700; margin-top: 6px; background: #eff6ff; padding: 3px 8px; border-radius: 6px; display: inline-block;">
                                        <i class="fa-solid fa-car-side"></i> Biển số: ${vehicle.licensePlate} (Staff/Admin view)
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div style="font-size: 12px; color: #166534; font-weight: 600; margin-top: 6px; background: #f0fdf4; padding: 3px 8px; border-radius: 6px; display: inline-block;">
                                        <i class="fa-solid fa-shield-halved"></i> Biển số: Sẽ thông báo khi nhận xe tại trạm
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <!-- Price Calculations -->
                    <div style="margin-bottom: 20px;">
                        <div class="info-row">
                            <span style="color: var(--text-muted);">Tiền thuê xe:</span>
                            <span style="font-weight: 600;">
                                <fmt:formatNumber value="${booking.rentalAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                            </span>
                        </div>
                        <c:set var="taxAmount" value="${booking.totalAmount - booking.rentalAmount}" />
                        <c:if test="${taxAmount > 0}">
                            <div class="info-row">
                                <span style="color: var(--text-muted);">Thuế VAT (10%):</span>
                                <span style="font-weight: 600; color: #dc2626;">
                                    +<fmt:formatNumber value="${taxAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                </span>
                            </div>
                        </c:if>
                        <div class="info-row" style="border-top: 1px solid var(--border-color); padding-top: 16px; margin-top: 10px; font-size: 18px; font-weight: 800;">
                            <span>Tổng thanh toán thuê:</span>
                            <span style="color: var(--primary-color);">
                                <fmt:formatNumber value="${booking.totalAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                            </span>
                        </div>
                    </div>
                    
                    <c:choose>
                        <c:when test="${booking.bookingStatus == 'Completed'}">
                            <div style="background: #f0fdf4; border: 1.5px solid #86efac; padding: 16px; border-radius: 12px; margin-top: 16px; font-size: 13px; color: #166534; line-height: 1.5;">
                                <div style="display: flex; align-items: center; gap: 8px; font-size: 14px; font-weight: 700; color: #15803d; margin-bottom: 6px;">
                                    <i class="fa-solid fa-circle-check"></i> Chuyến đi đã hoàn tất
                                </div>
                                Tiền cọc giữ xe đã được quyết toán và lệnh hoàn tiền Napas 24/7 đã xử lý xong. Quý khách có thể xem và tải bản thể hiện hóa đơn điện tử VAT chi tiết.
                                <a href="${pageContext.request.contextPath}/invoice?code=${booking.bookingCode}" target="_blank" class="btn" style="width: 100%; padding: 11px; text-align: center; border-radius: 8px; font-size: 13px; margin-top: 12px; display: block; text-decoration: none; background: #059669; color: #ffffff; font-weight: 700; box-shadow: 0 2px 4px rgba(5,150,105,0.2);">
                                    <i class="fa-solid fa-file-invoice-dollar"></i> Mở Hóa đơn điện tử
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div style="background: #fff8f1; border: 1px solid #fed7aa; padding: 14px; border-radius: 10px; margin-top: 16px; font-size: 13px; color: #9a3412; line-height: 1.5;">
                                <i class="fa-solid fa-circle-info" style="margin-right: 6px;"></i> <strong>Lưu ý về Tiền cọc (Thu tại trạm):</strong><br>
                                Hệ thống áp dụng <strong>100% không dùng tiền mặt</strong>. Quý khách chuẩn bị quét mã VietQR chuyển khoản tiền cọc <strong><fmt:formatNumber value="${booking.depositAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/></strong> khi đến nhận xe.
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-outline no-print" style="width: 100%; padding: 12px; text-align: center; border-radius: 8px; font-size: 14px; margin-top: 18px; display: block; text-decoration: none;">
                        Xem danh sách xe khác
                    </a>
                </div>
            </div>

        </div>
    </main>

    <!-- Cancel Booking Modal (UC18, UC19) -->
    <div id="cancelModal" class="modal-backdrop">
        <div class="modal-box">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; border-bottom: 1px solid var(--border-color); padding-bottom: 12px;">
                <h3 style="font-size: 18px; font-weight: 700; color: #b91c1c;">
                    <i class="fa-solid fa-triangle-exclamation"></i> Xác nhận hủy đơn đặt xe
                </h3>
                <button type="button" onclick="closeCancelModal()" style="background: none; border: none; font-size: 18px; cursor: pointer; color: var(--text-muted);">&times;</button>
            </div>

            <!-- Cancellation Policy Summary Table (UC19) -->
            <div style="background: #f8fafc; border: 1px solid var(--border-color); border-radius: 8px; padding: 12px; margin-bottom: 16px; font-size: 12px;">
                <div style="font-weight: 700; margin-bottom: 6px; color: var(--text-dark);"><i class="fa-solid fa-file-contract"></i> Chính sách hoàn tiền thuê xe khi hủy đơn:</div>
                <ul style="margin: 0; padding-left: 18px; color: var(--text-muted); line-height: 1.6;">
                    <li><strong>Hủy trước giờ nhận &ge; 24h:</strong> Hoàn trả 100% tiền thuê xe đã thanh toán.</li>
                    <li><strong>Hủy từ 6h - 24h trước giờ nhận:</strong> Hoàn trả 70% tiền thuê (phí phạt hủy 30%).</li>
                    <li><strong>Hủy dưới 6h trước giờ nhận:</strong> Không hoàn tiền thuê (phạt 100%).</li>
                    <li><em>Lưu ý: Tiền cọc chưa phát sinh do thu chuyển khoản tại trạm khi nhận xe.</em></li>
                </ul>
            </div>

            <form action="${pageContext.request.contextPath}/cancel-booking" method="POST">
                <input type="hidden" name="bookingCode" value="${booking.bookingCode}">
                
                <div style="margin-bottom: 16px;">
                    <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px;">Lý do hủy đơn *</label>
                    <select name="cancelReason" required style="width: 100%; padding: 10px; border: 1px solid var(--border-color); border-radius: 8px; font-size: 13px; outline: none;">
                        <option value="Thay đổi lịch trình chuyến đi">Thay đổi lịch trình chuyến đi</option>
                        <option value="Đổi sang mẫu xe khác">Đổi sang mẫu xe khác</option>
                        <option value="Lý do cá nhân / Gia đình có việc bận">Lý do cá nhân / Gia đình có việc bận</option>
                        <option value="Thời tiết xấu không tiện di chuyển">Thời tiết xấu không tiện di chuyển</option>
                        <option value="Khác">Lý do khác</option>
                    </select>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 12px; margin-top: 24px;">
                    <button type="button" onclick="closeCancelModal()" class="btn btn-outline" style="padding: 10px 18px; font-size: 14px; border-radius: 8px;">Đóng</button>
                    <button type="submit" class="btn" style="padding: 10px 18px; font-size: 14px; border-radius: 8px; background: #dc2626; color: #fff; border: none; font-weight: 700;">
                        Xác nhận Hủy Đơn
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- Countdown Timer Script & Modal Functions -->
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const expiresAt = ${holdExpiresMillis};
            const countdownEl = document.getElementById('countdownBox');

            if (countdownEl && expiresAt) {
                function updateTimer() {
                    const now = new Date().getTime();
                    const distance = expiresAt - now;

                    if (distance <= 0) {
                        countdownEl.innerHTML = "00:00 (Hết hạn)";
                        countdownEl.style.color = "#dc2626";
                        return;
                    }

                    const minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60));
                    const seconds = Math.floor((distance % (1000 * 60)) / 1000);

                    const mStr = String(minutes).padStart(2, '0');
                    const sStr = String(seconds).padStart(2, '0');
                    countdownEl.innerHTML = mStr + ":" + sStr;
                }

                updateTimer();
                setInterval(updateTimer, 1000);
            }
        });

        function openCancelModal() {
            document.getElementById('cancelModal').style.display = 'flex';
        }

        function closeCancelModal() {
            document.getElementById('cancelModal').style.display = 'none';
        }
    </script>
</body>
</html>
