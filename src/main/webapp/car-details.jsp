<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${vehicle.brandName} ${vehicle.modelName} - Chi tiết xe (UC04) - ThueNhanh</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .specs-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
            margin-bottom: 24px;
            border: 1px solid var(--border-color);
            border-radius: 12px;
            padding: 20px;
            background: #fff;
        }
        .spec-item {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .spec-icon {
            width: 32px;
            height: 32px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            background: #f9fafb;
            border-radius: 8px;
            font-size: 14px;
        }
        .spec-content {
            display: flex;
            flex-direction: column;
        }
        .spec-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
        }
        .spec-value {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-dark);
        }
        .amenities-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }
        .amenity-item {
            padding: 16px;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 14px;
            color: var(--text-dark);
            background: #fafafa;
        }
        .policy-block {
            border: 1px solid var(--border-color);
            border-radius: 8px;
            margin-bottom: 16px;
            overflow: hidden;
        }
        .policy-block-header {
            background: #fafafa;
            padding: 12px 16px;
            font-weight: 600;
            font-size: 14px;
            border-bottom: 1px solid var(--border-color);
        }
        .policy-block-content {
            padding: 16px;
            font-size: 14px;
            line-height: 1.6;
            color: var(--text-dark);
        }
        .policy-block-content ul {
            padding-left: 20px;
            margin: 0;
        }
        .policy-block-content li {
            margin-bottom: 8px;
        }
        .policy-block-content li:last-child {
            margin-bottom: 0;
        }
    </style>
</head>
<body style="background-color: #ffffff;">

    <!-- Synchronized Header Navigation -->
    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <main style="padding: 40px 0; min-height: 85vh;">
        <div class="container">
            
            <div style="display: flex; gap: 40px;">
                <!-- LEFT COLUMN -->
                <div style="flex: 1; max-width: 65%;">
                    
                    <!-- Main Image & Thumbnails -->
                    <div style="margin-bottom: 40px;">
                        <c:set var="carImgUrl" value="${not empty vehicle.primaryImageUrl ? (vehicle.primaryImageUrl.startsWith('http') || vehicle.primaryImageUrl.startsWith('/') ? vehicle.primaryImageUrl : (pageContext.request.contextPath.concat('/').concat(vehicle.primaryImageUrl))) : 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=600&q=80'}"/>
                        <img id="mainCarImage" src="${carImgUrl}" alt="Car Image" style="width: 100%; height: 450px; object-fit: cover; border-radius: 12px; margin-bottom: 12px;">
                        <!-- Actual gallery thumbnails -->
                        <div style="display: flex; gap: 12px; overflow-x: auto; padding-bottom: 8px;">
                            <c:forEach items="${vehicle.galleryImages}" var="img" varStatus="loop">
                                <c:set var="thumbUrl" value="${img.startsWith('http') || img.startsWith('/') ? img : (pageContext.request.contextPath.concat('/').concat(img))}"/>
                                <img onclick="document.getElementById('mainCarImage').src=this.src" src="${thumbUrl}" style="min-width: 80px; width: calc(20% - 10px); height: 80px; object-fit: cover; border-radius: 8px; ${loop.first ? 'border: 2px solid var(--primary-color);' : 'border: 1px solid var(--border-color); cursor: pointer;'}">
                            </c:forEach>
                            <!-- If less than 5 images, fill with empty slots if you want, but this is cleaner -->
                        </div>
                    </div>

                    <!-- Amenities / Other info -->
                    <h3 style="font-size: 20px; font-weight: 700; margin-bottom: 16px;">Các tiện nghi khác</h3>
                    <div class="amenities-grid" style="margin-bottom: 40px;">
                        <div class="amenity-item">
                            <i class="fa-solid fa-gauge" style="color: var(--text-muted); width: 20px;"></i>
                            <span>ODO hiện tại: <strong>${vehicle.currentOdo} km</strong></span>
                        </div>
                        <div class="amenity-item">
                            <i class="fa-solid fa-gas-pump" style="color: var(--text-muted); width: 20px;"></i>
                            <span>Mức nhiên liệu: <strong>${vehicle.currentFuelPercent}%</strong></span>
                        </div>
                        <div class="amenity-item">
                            <i class="fa-solid fa-location-dot" style="color: var(--text-muted); width: 20px;"></i>
                            <span>Bãi đỗ: <strong>${vehicle.parkingLocation}</strong></span>
                        </div>
                        <div class="amenity-item">
                            <i class="fa-solid fa-clock" style="color: var(--text-muted); width: 20px;"></i>
                            <span>Thuê lố giờ: <strong><fmt:formatNumber value="${vehicle.basePriceHourly}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>/Giờ</strong></span>
                        </div>
                    </div>

                    <!-- Rental Conditions -->
                    <h3 style="font-size: 20px; font-weight: 700; margin-bottom: 16px;">Điều kiện thuê xe</h3>
                    
                    <div class="policy-block">
                        <div class="policy-block-header">Thông tin cần có khi nhận xe</div>
                        <div class="policy-block-content">
                            <ul>
                                <li>CCCD hoặc Hộ chiếu còn thời hạn</li>
                                <li>Bằng lái xe hợp lệ, còn thời hạn</li>
                            </ul>
                        </div>
                    </div>

                    <div class="policy-block">
                        <div class="policy-block-header">Hình thức thanh toán</div>
                        <div class="policy-block-content">
                            <ul>
                                <li>Thanh toán trực tuyến (Trả trước)</li>
                                <li>Thời hạn thanh toán: đặt cọc giữ xe thanh toán 100% khi kí hợp đồng và nhận xe</li>
                            </ul>
                        </div>
                    </div>

                    <div class="policy-block">
                        <div class="policy-block-header">Chính sách đặt cọc (thế chân) & Phụ phí</div>
                        <div class="policy-block-content">
                            <ul>
                                <li>Khách hàng phải thanh toán số tiền cọc là <strong><fmt:formatNumber value="${vehicle.depositAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/></strong>.</li>
                                <li>Phụ phí trả trễ: <strong><fmt:formatNumber value="${vehicle.lateFeePerHour}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>/giờ</strong> vượt quy định.</li>
                            </ul>
                        </div>
                    </div>

                  

                </div>

                <!-- RIGHT COLUMN -->
                <div style="width: 380px; min-width: 380px; position: sticky; top: 90px; align-self: flex-start;">
                    
                    <div style="margin-bottom: 12px; display: flex; align-items: center; gap: 12px;">
                        <h1 style="font-size: 28px; font-weight: 800; margin: 0;">${vehicle.modelName}</h1>
                        <c:choose>
                            <c:when test="${vehicle.vehicleStatus eq 'Available'}">
                                <span style="background: #dcfce7; color: #15803d; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">Sẵn sàng</span>
                            </c:when>
                            <c:when test="${vehicle.vehicleStatus eq 'Reserved' or vehicle.vehicleStatus eq 'Holding'}">
                                <span style="background: #fef3c7; color: #b45309; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px; display: inline-flex; align-items: center; gap: 4px;">
                                    <i class="fa-solid fa-hourglass-half"></i> Đang giữ chỗ
                                </span>
                            </c:when>
                            <c:when test="${vehicle.vehicleStatus eq 'Rented'}">
                                <span style="background: #e0f2fe; color: #0369a1; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px; display: inline-flex; align-items: center; gap: 4px;">
                                    <i class="fa-solid fa-calendar-check"></i> Đang cho thuê (Có thể đặt trước)
                                </span>
                            </c:when>
                            <c:when test="${vehicle.vehicleStatus eq 'Maintenance'}">
                                <span style="background: #fee2e2; color: #b91c1c; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">Bảo dưỡng &amp; Đăng kiểm</span>
                            </c:when>
                            <c:otherwise>
                                <span style="background: #f3f4f6; color: #4b5563; font-size: 12px; font-weight: 600; padding: 4px 8px; border-radius: 4px;">Tạm ngưng</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div style="margin-bottom: 24px;">
                        <span style="font-size: 24px; font-weight: 700; color: #4b5563;">
                            <fmt:formatNumber value="${vehicle.basePriceDaily}" type="currency" currencySymbol="VNĐ" maxFractionDigits="0"/>
                        </span>
                        <span style="font-size: 14px; color: var(--text-muted);">/Ngày</span>
                    </div>



                    <!-- Specifications Grid -->
                    <div class="specs-grid">
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-users"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Chỗ ngồi</span>
                                <span class="spec-value">${vehicle.seatCount} chỗ</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-gas-pump"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Nhiên liệu</span>
                                <span class="spec-value">${vehicle.fuelType}</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-gear"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Hộp số</span>
                                <span class="spec-value">${vehicle.transmission}</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-leaf"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Tiêu thụ</span>
                                <span class="spec-value">${vehicle.fuelConsumption}</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-car-side"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Phân khúc</span>
                                <span class="spec-value">${vehicle.typeName}</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-calendar-days"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Đời xe</span>
                                <span class="spec-value">${vehicle.modelYear}</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-palette"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Màu sắc</span>
                                <span class="spec-value">${vehicle.color}</span>
                            </div>
                        </div>
                        <div class="spec-item">
                            <div class="spec-icon"><i class="fa-solid fa-shield"></i></div>
                            <div class="spec-content">
                                <span class="spec-label">Bảo hiểm</span>
                                <span class="spec-value">Có bảo hiểm</span>
                            </div>
                        </div>
                    </div>

                    <!-- Booking Form -->
                    <div style="background: #f9fafb; padding: 20px; border-radius: 12px; border: 1px solid var(--border-color);">
                        <form action="${pageContext.request.contextPath}/checkout" method="GET">
                            <input type="hidden" name="vehicleId" value="${vehicle.vehicleId}">

                            <div style="margin-bottom: 16px;">
                                <label style="display: block; font-size: 13px; font-weight: 600; color: var(--text-dark); margin-bottom: 8px;">Nhận xe</label>
                                <input type="datetime-local" name="pickupDate" id="calcPickupDate" required
                                       value="${not empty param.pickupDate ? param.pickupDate : ''}"
                                       style="width: 100%; padding: 10px 12px; border-radius: 6px; border: 1px solid #d1d5db; font-size: 14px; outline: none;">
                            </div>

                            <div style="margin-bottom: 24px;">
                                <label style="display: block; font-size: 13px; font-weight: 600; color: var(--text-dark); margin-bottom: 8px;">Trả xe</label>
                                <input type="datetime-local" name="returnDate" id="calcReturnDate" required
                                       value="${not empty param.returnDate ? param.returnDate : ''}"
                                       style="width: 100%; padding: 10px 12px; border-radius: 6px; border: 1px solid #d1d5db; font-size: 14px; outline: none;">
                            </div>

                            <c:choose>
                                <c:when test="${vehicle.vehicleStatus eq 'Maintenance' or vehicle.vehicleStatus eq 'Deleted' or vehicle.vehicleStatus eq 'Inactive'}">
                                    <button type="button" class="btn btn-outline" disabled style="width: 100%; padding: 14px; font-size: 15px; font-weight: 600; border-radius: 8px; opacity: 0.6; cursor: not-allowed;">
                                        Xe đang bảo dưỡng / Tạm ngưng
                                    </button>
                                </c:when>
                                <c:otherwise>
                                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 14px; font-size: 15px; font-weight: 600; border-radius: 8px;">
                                        Đặt xe
                                    </button>
                                </c:otherwise>
                            </c:choose>

                        </form>
                    </div>

                </div>
            </div>
        </div>
    </main>

    <script>
        window.addEventListener('DOMContentLoaded', () => {
            const today = new Date();
            const tomorrow = new Date(today);
            tomorrow.setDate(tomorrow.getDate() + 1);
            tomorrow.setHours(8, 0, 0, 0); // Mặc định 08:00
            
            const returnDay = new Date(today);
            returnDay.setDate(returnDay.getDate() + 3);
            returnDay.setHours(20, 0, 0, 0); // Mặc định 20:00

            const formatYMDHM = (d) => {
                const year = d.getFullYear();
                const month = String(d.getMonth() + 1).padStart(2, '0');
                const day = String(d.getDate()).padStart(2, '0');
                const hours = String(d.getHours()).padStart(2, '0');
                const minutes = String(d.getMinutes()).padStart(2, '0');
                return `${year}-${month}-${day}T${hours}:${minutes}`;
            };

            const pInput = document.getElementById('calcPickupDate');
            const rInput = document.getElementById('calcReturnDate');
            
            const minPickupDateStr = formatYMDHM(today);

            if (pInput) {
                pInput.min = minPickupDateStr;
                // Nếu rỗng hoặc ngày nhận ở quá khứ thì tự động đổi về ngày mai
                if (!pInput.value || pInput.value < minPickupDateStr) {
                    pInput.value = formatYMDHM(tomorrow);
                }
            }

            function updateReturnMin() {
                if (!pInput || !rInput) return;
                if (pInput.value) {
                    const pDate = new Date(pInput.value);
                    // Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày (không cho phép nhận và trả cùng ngày)
                    const nextDay = new Date(pDate);
                    nextDay.setDate(nextDay.getDate() + 1);
                    const minReturn = formatYMDHM(nextDay);
                    rInput.min = minReturn;

                    // Nếu ngày trả rỗng, hoặc nhỏ hơn minReturn, hoặc cùng ngày/trước ngày nhận
                    if (!rInput.value || rInput.value < minReturn || new Date(rInput.value) <= pDate) {
                        rInput.value = minReturn;
                    }
                }
            }

            if (pInput) {
                pInput.addEventListener('change', () => {
                    if (pInput.value && pInput.value < minPickupDateStr) {
                        alert("Thời gian nhận xe không được ở quá khứ!");
                        pInput.value = formatYMDHM(tomorrow);
                    }
                    updateReturnMin();
                });
                pInput.addEventListener('input', updateReturnMin);
            }

            if (rInput) {
                if (!rInput.value) {
                    rInput.value = formatYMDHM(returnDay);
                }
                updateReturnMin();
                rInput.addEventListener('change', () => {
                    if (pInput && pInput.value && rInput.value) {
                        const pDate = new Date(pInput.value);
                        const rDate = new Date(rInput.value);
                        const pDayStr = pInput.value.slice(0, 10);
                        const rDayStr = rInput.value.slice(0, 10);

                        if (rDayStr <= pDayStr || rDate <= pDate) {
                            alert("Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày!");
                            updateReturnMin();
                        }
                    }
                });
            }

            const bookingForm = document.querySelector('form[action*="/checkout"]');
            if (bookingForm) {
                bookingForm.addEventListener('submit', function(e) {
                    if (pInput && rInput && pInput.value && rInput.value) {
                        const now = new Date();
                        const pDate = new Date(pInput.value);
                        const rDate = new Date(rInput.value);

                        // Trừ hao 5 phút do thao tác
                        if (pDate < new Date(now.getTime() - 5 * 60 * 1000)) {
                            e.preventDefault();
                            alert("Thời gian nhận xe không được ở thời điểm quá khứ. Vui lòng chọn lại thời gian nhận xe từ thời điểm hiện tại trở đi!");
                            pInput.focus();
                            return false;
                        }

                        // So sánh ngày: Phải khác ngày và sau ngày nhận ít nhất 1 ngày
                        const pDayStr = pInput.value.slice(0, 10);
                        const rDayStr = rInput.value.slice(0, 10);

                        if (rDayStr <= pDayStr || rDate <= pDate) {
                            e.preventDefault();
                            alert("Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày!");
                            rInput.focus();
                            return false;
                        }
                    }
                });
            }
        });
    </script>
</body>
</html>