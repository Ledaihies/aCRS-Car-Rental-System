<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Xác nhận đặt xe - ThueNhanh</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .checkout-layout {
            display: grid;
            grid-template-columns: 1fr 420px;
            gap: 40px;
            padding: 40px 0;
            min-height: 75vh;
        }
        .checkout-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 28px;
            box-shadow: var(--shadow-sm);
            margin-bottom: 24px;
        }
        .payment-method {
            border: 1px solid var(--border-color);
            border-radius: 12px;
            padding: 16px;
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 16px;
            cursor: pointer;
            transition: all 0.2s;
        }
        .payment-method:hover, .payment-method.active {
            border-color: var(--primary-color);
            background: #fafafa;
        }
        .payment-method input[type="radio"] {
            width: 18px;
            height: 18px;
            accent-color: var(--primary-color);
        }
        .summary-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 14px;
            font-size: 14px;
            color: var(--text-dark);
        }
        .summary-row.total {
            border-top: 1px solid var(--border-color);
            padding-top: 18px;
            margin-top: 18px;
            font-size: 20px;
            font-weight: 800;
        }
    </style>
</head>
<body style="background: var(--bg-main);">

    <!-- Synchronized Customer Header Navigation -->
    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <main>
        <!-- Exit / Back button under header -->
        <div class="container" style="padding-top: 20px;">
            <a href="${pageContext.request.contextPath}/vehicle-detail?id=${vehicle.vehicleId}" style="display: inline-flex; align-items: center; gap: 8px; color: #374151; font-weight: 600; text-decoration: none; font-size: 14px; padding: 8px 14px; background: #ffffff; border: 1px solid #e4e4e7; border-radius: 8px; box-shadow: 0 1px 2px rgba(0,0,0,0.05); transition: all 0.2s;">
                <i class="fa-solid fa-arrow-left"></i> Quay lại chi tiết xe
            </a>
        </div>

        <div class="container checkout-layout" style="padding-top: 20px;">
            
            <!-- Left: Driver Information & Payment Gateway Choice -->
            <div>
                <h1 style="font-size: 28px; font-weight: 800; margin-bottom: 24px;">Xác nhận thông tin đặt xe </h1>
                
                <c:if test="${not empty errorMessage}">
                    <div style="background: #fee2e2; border: 1px solid #f87171; color: #b91c1c; padding: 14px 18px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; font-weight: 500; display: flex; align-items: center; gap: 10px;">
                        <i class="fa-solid fa-triangle-exclamation" style="font-size: 16px;"></i>
                        <span>${errorMessage}</span>
                    </div>
                </c:if>

                <!-- Driver Info Card -->
                <div class="checkout-card">
                    <h3 style="margin-bottom: 20px; font-size: 18px; font-weight: 700; display: flex; align-items: center; gap: 8px;">
                        <i class="fa-solid fa-user-check" style="color: var(--accent-color);"></i> Thông tin người nhận xe
                    </h3>

                    <form id="bookingForm" action="${pageContext.request.contextPath}/create-booking" method="POST">
                        <input type="hidden" name="vehicleId" value="${vehicle.vehicleId}">
                        <input type="hidden" name="pickupDate" value="${pickupDate}">
                        <input type="hidden" name="returnDate" value="${returnDate}">
                        <input type="hidden" name="rentalDays" value="${rentalDays}">
                        <input type="hidden" name="rentalAmount" value="${rentalAmount}">
                        <input type="hidden" name="depositAmount" value="${depositAmount}">
                        <input type="hidden" name="totalAmount" value="${totalAmount}">

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
                            <div>
                                <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px;">Họ và tên người lái *</label>
                                <input type="text" name="driverName" required 
                                       value="${not empty sessionScope.user ? sessionScope.user.fullName : ''}"
                                       placeholder="VD: Nguyễn Văn A"
                                       style="width: 100%; padding: 12px; border: 1px solid var(--border-color); border-radius: 8px; font-size: 14px; outline: none;">
                            </div>
                            <div>
                                <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px;">Số điện thoại liên hệ *</label>
                                <input type="tel" name="driverPhone" required 
                                       value="${not empty sessionScope.user ? sessionScope.user.phoneNumber : ''}"
                                       placeholder="VD: 0912345678"
                                       style="width: 100%; padding: 12px; border: 1px solid var(--border-color); border-radius: 8px; font-size: 14px; outline: none;">
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 20px;">
                            <div>
                                <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px;">Email nhận thông báo *</label>
                                <input type="email" name="driverEmail" required 
                                       value="${not empty sessionScope.user ? sessionScope.user.email : ''}"
                                       placeholder="VD: email@example.com"
                                       style="width: 100%; padding: 12px; border: 1px solid var(--border-color); border-radius: 8px; font-size: 14px; outline: none;">
                            </div>
                            <div>
                                <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px;">Số CCCD / CMND *</label>
                                <input type="text" name="citizenId" required 
                                       value="${not empty citizenId ? citizenId : ''}"
                                       placeholder="VD: 001200001234"
                                       style="width: 100%; padding: 12px; border: 1px solid var(--border-color); border-radius: 8px; font-size: 14px; outline: none;">
                            </div>
                        </div>

                        <div style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 14px 16px; margin-bottom: 24px; font-size: 13px; color: #166534;">
                            <i class="fa-solid fa-circle-info" style="margin-right: 6px;"></i>
                            <strong>Lưu ý nhận xe:</strong> Quý khách chỉ cần nhập số CCCD để đặt chỗ. Khi đến bãi nhận xe, nhân viên sẽ chụp đối chiếu <strong>Hợp đồng giấy + Bản gốc CCCD + Giấy phép lái xe</strong>.
                        </div>

                        <h3 style="margin-bottom: 16px; font-size: 18px; font-weight: 700;">Cổng thanh toán trực tuyến</h3>
                        
                        <!-- VNPay Option -->
                        <label class="payment-method active">
                            <input type="radio" name="paymentMethod" value="VNPAY" checked>
                            <img src="https://sandbox.vnpayment.vn/paymentv2/Images/brands/logo.svg" alt="VNPay" style="height: 32px; width: auto;" onerror="this.src='https://cdn.haitrieu.com/wp-content/uploads/2022/10/Icon-VNPAY-QR.png';">
                            <div>
                                <div style="font-weight: 700; color: var(--text-dark);">Cổng thanh toán VNPAY (QR Code / ATM / Thẻ Quốc tế)</div>
                                <div style="font-size: 12px; color: var(--text-muted);">Xác nhận tức thì, giữ xe tự động trong 15 phút</div>
                            </div>
                        </label>

                        <div style="margin-top: 20px;">
                            <label style="display: flex; align-items: flex-start; gap: 10px; font-size: 13px; color: var(--text-dark); cursor: pointer; line-height: 1.5;">
                                <input type="checkbox" required style="width: 18px; height: 18px; accent-color: var(--primary-color); margin-top: 2px;">
                                <span>Tôi đã đọc và đồng ý với các <a href="${pageContext.request.contextPath}/policies" target="_blank" style="color: var(--accent-color); font-weight: 600; text-decoration: underline;">Điều khoản thuê xe</a>, cam kết chấp hành luật giao thông và chịu hoàn toàn trách nhiệm của người lái đối với các vi phạm, xử phạt giao thông hoặc vấn đề phát sinh trong suốt thời gian thuê xe.</span>
                            </label>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Right: Order Summary Card -->
            <div>
                <div class="checkout-card" style="position: sticky; top: 90px;">
                    <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">Tóm tắt đơn đặt xe</h3>
                    
                    <!-- Car Summary Header -->
                    <div style="display: flex; gap: 16px; margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color);">
                        <c:set var="checkoutCarImg" value="${not empty vehicle.primaryImageUrl ? (vehicle.primaryImageUrl.startsWith('http') || vehicle.primaryImageUrl.startsWith('/') ? vehicle.primaryImageUrl : (pageContext.request.contextPath.concat('/').concat(vehicle.primaryImageUrl))) : 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=400&q=80'}"/>
                        <img src="${checkoutCarImg}" 
                             alt="${vehicle.modelName}" 
                             style="width: 110px; height: 75px; object-fit: cover; border-radius: 8px; border: 1px solid var(--border-color);">
                        <div>
                            <h4 style="font-size: 16px; font-weight: 700; color: var(--text-dark); margin-bottom: 4px;">${vehicle.modelName}</h4>
                            <div style="font-size: 12px; color: var(--text-muted);">${vehicle.brandName} · ${vehicle.typeName} ${vehicle.seatCount} chỗ</div>
                            <div style="font-size: 12px; color: #166534; font-weight: 600; margin-top: 4px; background: #f0fdf4; padding: 3px 8px; border-radius: 6px; display: inline-block;">
                                <i class="fa-solid fa-shield-halved"></i> Biển số: Sẽ thông báo khi nhận xe
                            </div>
                        </div>
                    </div>

                    <!-- Rental Schedule Details -->
                    <div style="background: #fafafa; padding: 16px; border-radius: 10px; border: 1px solid var(--border-color); margin-bottom: 20px; font-size: 13px;">
                        <div style="display: flex; justify-content: space-between; margin-bottom: 8px;">
                            <span style="color: var(--text-muted);">Nhận xe:</span>
                            <strong>${pickupDateDisplay}</strong>
                        </div>
                        <div style="display: flex; justify-content: space-between; margin-bottom: 8px;">
                            <span style="color: var(--text-muted);">Trả xe:</span>
                            <strong>${returnDateDisplay}</strong>
                        </div>
                        <div style="display: flex; justify-content: space-between;">
                            <span style="color: var(--text-muted);">Thời gian thuê:</span>
                            <span style="font-weight: 700; color: var(--accent-color);">${rentalDays} ngày</span>
                        </div>
                    </div>

                    <!-- Price Calculations -->
                    <div class="summary-row">
                        <span style="color: var(--text-muted);">
                            Tiền thuê xe (<fmt:formatNumber value="${vehicle.basePriceDaily}" type="currency" currencySymbol="₫" maxFractionDigits="0"/> × ${rentalDays} ngày)
                        </span>
                        <span style="font-weight: 600;">
                            <fmt:formatNumber value="${rentalAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                        </span>
                    </div>

                    <div class="summary-row" style="margin-top: 10px;">
                        <span style="color: var(--text-muted);">
                            Thuế VAT (10%)
                        </span>
                        <span style="font-weight: 600; color: #dc2626;">
                            +<fmt:formatNumber value="${taxAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                        </span>
                    </div>

                    <div class="summary-row total" style="margin-top: 15px; padding-top: 15px; border-top: 1px solid var(--border-color);">
                        <span>Tổng thanh toán trực tuyến</span>
                        <span style="color: var(--primary-color);">
                            <fmt:formatNumber value="${totalAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                        </span>
                    </div>
                    
                    <div style="background: #fff8f1; border: 1px solid #fed7aa; padding: 12px; border-radius: 8px; margin-top: 16px; font-size: 13px; color: #9a3412; line-height: 1.5;">
                        <i class="fa-solid fa-circle-info" style="margin-right: 6px;"></i> <strong>Lưu ý về Tiền cọc (Thu tại trạm):</strong><br>
                        Hệ thống áp dụng <strong>100% không dùng tiền mặt</strong>. Quý khách chuẩn bị quét mã VietQR chuyển khoản tiền cọc <strong><fmt:formatNumber value="${depositAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/></strong> khi đến nhận xe.
                    </div>

                    <button type="submit" form="bookingForm" class="btn btn-primary" style="width: 100%; padding: 16px; font-size: 16px; font-weight: 700; border-radius: 10px; margin-top: 24px;">
                        <i class="fa-solid fa-lock" style="margin-right: 6px;"></i> Xác nhận & Thanh toán
                    </button>
                    
                    <p style="text-align: center; font-size: 11px; color: var(--text-muted); margin-top: 14px;">
                        <i class="fa-solid fa-shield-halved" style="color: #16a34a;"></i> Giao dịch bảo mật 100% qua cổng VNPay
                    </p>
                </div>
            </div>

        </div>
    </main>

</body>
</html>
