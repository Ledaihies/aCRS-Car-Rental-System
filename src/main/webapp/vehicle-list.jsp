<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh mục & Tìm kiếm xe - ThueNhanh (UC02, UC03)</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body style="background-color: #FAFAFA;">

    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <div class="container" style="padding: 40px 24px;">
        
        <!-- Breadcrumb & Title -->
        <!-- Breadcrumb & Title -->
        <div style="margin-bottom: 30px;">
            <div style="font-size: 13px; color: var(--text-muted); margin-bottom: 8px;">
                <a href="${pageContext.request.contextPath}/home">Trang chủ</a> <i class="fa-solid fa-angle-right" style="font-size: 11px; margin: 0 6px;"></i> Danh mục tìm kiếm xe
            </div>
            <div style="display: flex; justify-content: space-between; align-items: flex-end; flex-wrap: wrap; gap: 15px;">
                <div>
                    <h1 style="font-size: 28px; font-weight: 800; color: var(--text-dark);">Danh sách xe cho thuê</h1>
                    <p style="color: var(--text-muted); font-size: 14px; margin-top: 4px;">
                        Tìm thấy <strong style="color: var(--primary-color);">${totalResults}</strong> chiếc xe phù hợp với yêu cầu của bạn
                    </p>
                </div>
                
                <!-- Quick Clear Filter -->
                <c:if test="${not empty selectedKeyword or not empty selectedBrandId or not empty selectedTypeId or not empty selectedCapacityId or not empty selectedMinPrice or not empty selectedMaxPrice or not empty selectedPickupDate or not empty selectedReturnDate}">
                    <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-outline" style="padding: 8px 16px; font-size: 13px; border-radius: 20px;">
                        <i class="fa-solid fa-rotate-left"></i> Xóa tất cả bộ lọc
                    </a>
                </c:if>
            </div>

            <!-- Error Banner (Validation Message) -->
            <c:if test="${not empty errorMessage}">
                <div id="serverErrorMessage" style="margin-top: 18px; padding: 14px 18px; background-color: #fef2f2; border: 1px solid #fecaca; border-radius: 10px; color: #b91c1c; font-size: 14px; display: flex; align-items: center; gap: 10px; box-shadow: var(--shadow-sm);">
                    <i class="fa-solid fa-circle-exclamation" style="font-size: 18px;"></i>
                    <span><strong>Lỗi tìm kiếm:</strong> ${errorMessage}</span>
                </div>
            </c:if>
            <div id="clientErrorBox" style="display: none; margin-top: 18px; padding: 14px 18px; background-color: #fef2f2; border: 1px solid #fecaca; border-radius: 10px; color: #b91c1c; font-size: 14px; align-items: center; gap: 10px; box-shadow: var(--shadow-sm);">
                <i class="fa-solid fa-circle-exclamation" style="font-size: 18px;"></i>
                <span id="clientErrorText"></span>
            </div>
        </div>

        <!-- Main Layout: Sidebar Filter + Results Grid -->
        <div style="display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap;">
            
            <!-- Left Sidebar Filter (UC03 - Filter Vehicle) -->
            <aside style="width: 280px; min-width: 280px; background: #fff; padding: 24px; border-radius: 16px; border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); position: sticky; top: 90px; align-self: flex-start; max-height: calc(100vh - 110px); overflow-y: auto; z-index: 20;">
                <form action="${pageContext.request.contextPath}/vehicles" method="GET" id="filterForm">
                    <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 20px; display: flex; align-items: center; gap: 8px;">
                        <i class="fa-solid fa-sliders" style="color: var(--accent-color);"></i> Bộ lọc tìm kiếm
                    </h3>

                    <!-- 1. Từ khóa tìm kiếm -->
                    <div style="margin-bottom: 20px;">
                        <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 8px;">Tìm kiếm từ khóa</label>
                        <div style="position: relative;">
                            <input type="text" name="keyword" value="${selectedKeyword}" placeholder="Tên xe, mẫu xe..." 
                                   style="width: 100%; padding: 10px 12px 10px 34px; border-radius: 8px; border: 1px solid var(--border-color); outline: none; font-size: 13px;">
                            <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 12px; top: 12px; color: var(--text-muted); font-size: 13px;"></i>
                        </div>
                    </div>

                    <!-- 2. Ngày nhận / Ngày trả -->
                    <div style="margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color);">
                        <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 8px;">Thời gian thuê</label>
                        <div style="margin-bottom: 8px;">
                            <span style="font-size: 11px; color: var(--text-muted); display: block;">Ngày nhận xe</span>
                            <input type="datetime-local" name="pickupDate" id="listPickupDate" value="${selectedPickupDate}" 
                                   style="width: 100%; padding: 8px 10px; border-radius: 6px; border: 1px solid var(--border-color); font-size: 13px;">
                        </div>
                        <div>
                            <span style="font-size: 11px; color: var(--text-muted); display: block;">Ngày trả xe</span>
                            <input type="datetime-local" name="returnDate" id="listReturnDate" value="${selectedReturnDate}" 
                                   style="width: 100%; padding: 8px 10px; border-radius: 6px; border: 1px solid var(--border-color); font-size: 13px;">
                        </div>
                    </div>

                    <!-- 3. Hãng xe -->
                    <div style="margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color);">
                        <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 10px;">Hãng sản xuất</label>
                        <select name="brandId" style="width: 100%; padding: 10px 12px; border-radius: 8px; border: 1px solid var(--border-color); font-size: 13px; outline: none; background: #fff; cursor: pointer;">
                            <option value="">Tất cả hãng xe</option>
                            <c:forEach var="b" items="${brandList}">
                                <option value="${b.brandId}" ${selectedBrandId == b.brandId ? 'selected' : ''}>
                                    ${b.brandName} (${b.country})
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <!-- 4. Phân khúc / Loại xe -->
                    <div style="margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color);">
                        <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 10px;">Phân khúc xe</label>
                        <select name="typeId" style="width: 100%; padding: 10px 12px; border-radius: 8px; border: 1px solid var(--border-color); font-size: 13px; outline: none; background: #fff; cursor: pointer;">
                            <option value="">Tất cả phân khúc</option>
                            <c:forEach var="t" items="${typeList}">
                                <option value="${t.typeId}" ${selectedTypeId == t.typeId ? 'selected' : ''}>
                                    ${t.typeName}
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <!-- 5. Số chỗ ngồi -->
                    <div style="margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid var(--border-color);">
                        <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 10px;">Số chỗ ngồi</label>
                        <div style="display: flex; gap: 8px; flex-wrap: wrap;">
                            <c:forEach var="sc" items="${capacityList}">
                                <label style="cursor: pointer; padding: 6px 14px; border-radius: 6px; border: 1px solid ${selectedCapacityId == sc.capacityId ? 'var(--primary-color)' : 'var(--border-color)'}; background: ${selectedCapacityId == sc.capacityId ? 'var(--primary-color)' : '#fff'}; color: ${selectedCapacityId == sc.capacityId ? '#fff' : 'var(--text-dark)'}; font-size: 13px; font-weight: 600;">
                                    <input type="radio" name="capacityId" value="${sc.capacityId}" ${selectedCapacityId == sc.capacityId ? 'checked' : ''} style="display: none;" onchange="document.getElementById('filterForm').submit();">
                                    ${sc.seatCount} chỗ
                                </label>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- 6. Khoảng giá thuê -->
                    <div style="margin-bottom: 24px;">
                        <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 10px;">Mức giá ngày (VNĐ)</label>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px;">
                            <input type="number" name="minPrice" id="listMinPrice" value="${selectedMinPrice}" placeholder="Từ (VNĐ)" min="0" step="50000"
                                   style="width: 100%; padding: 8px; border-radius: 6px; border: 1px solid var(--border-color); font-size: 12px;">
                            <input type="number" name="maxPrice" id="listMaxPrice" value="${selectedMaxPrice}" placeholder="Đến (VNĐ)" min="0" step="50000"
                                   style="width: 100%; padding: 8px; border-radius: 6px; border: 1px solid var(--border-color); font-size: 12px;">
                        </div>
                    </div>

                    <!-- Nút Áp dụng bộ lọc -->
                    <button type="submit" class="btn btn-primary" style="width: 100%; padding: 12px; font-size: 14px; border-radius: 8px;">
                        <i class="fa-solid fa-filter"></i> Áp dụng bộ lọc
                    </button>
                </form>
            </aside>

            <!-- Right Results Grid (UC02) -->
            <main style="flex: 1; min-width: 320px;">
                <c:choose>
                    <c:when test="${empty vehicleList}">
                        <div style="background: #fff; border-radius: 16px; border: 1px solid var(--border-color); padding: 60px 24px; text-align: center;">
                            <div style="width: 80px; height: 80px; border-radius: 50%; background: #f4f4f5; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; font-size: 32px; color: var(--text-muted);">
                                <i class="fa-solid fa-car-tunnel"></i>
                            </div>
                            <h3 style="font-size: 20px; font-weight: 700; margin-bottom: 8px;">Không tìm thấy xe phù hợp</h3>
                            <p style="color: var(--text-muted); font-size: 14px; margin-bottom: 24px;">
                                Vui lòng thử thay đổi khoảng thời gian nhận/trả hoặc nới lỏng các tiêu chí lọc.
                            </p>
                            <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-primary" style="padding: 10px 24px; border-radius: 50px;">
                                Xóa bộ lọc và tải lại
                            </a>
                        </div>
                    </c:when>

                    <c:otherwise>
                        <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 24px;">
                            <c:forEach var="car" items="${vehicleList}">
                                <c:if test="${car.vehicleStatus eq 'Available'}">
                                <div style="background: var(--white); border-radius: 16px; border: 1px solid var(--border-color); overflow: hidden; transition: var(--transition); box-shadow: var(--shadow-sm); display: flex; flex-direction: column;">
                                    <!-- Ảnh xe -->
                                    <div style="position: relative; height: 200px; overflow: hidden; background: #f4f4f5;">
                                        <c:set var="listCarImg" value="${not empty car.primaryImageUrl ? (car.primaryImageUrl.startsWith('http') || car.primaryImageUrl.startsWith('/') ? car.primaryImageUrl : (pageContext.request.contextPath.concat('/').concat(car.primaryImageUrl))) : 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=600&q=80'}"/>
                                        <img src="${listCarImg}" 
                                             alt="${car.modelName}" 
                                             style="width: 100%; height: 100%; object-fit: cover;">
                                        <span style="position: absolute; top: 12px; left: 12px; background: rgba(17, 17, 17, 0.85); color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 600;">
                                            ${car.typeName} · ${car.seatCount} chỗ
                                        </span>
                                        <span style="position: absolute; top: 12px; right: 12px; background: #16a34a; color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700;">
                                            Sẵn sàng
                                        </span>
                                    </div>

                                    <!-- Nội dung xe -->
                                    <div style="padding: 20px; flex: 1; display: flex; flex-direction: column; justify-content: space-between;">
                                        <div>
                                            <div style="display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 6px;">
                                                <h3 style="font-size: 18px; font-weight: 700; color: var(--text-dark);">${car.modelName}</h3>
                                                <span style="font-size: 12px; color: var(--text-muted); font-weight: 600;">${car.brandName}</span>
                                            </div>
                                            <p style="font-size: 12px; color: var(--text-muted); margin-bottom: 12px;">
                                                Đời: <strong>${car.modelYear}</strong> · Màu: <strong>${car.color}</strong>
                                            </p>

                                            <!-- Specs -->
                                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 6px; padding: 10px 0; border-top: 1px dashed var(--border-color); border-bottom: 1px dashed var(--border-color); margin-bottom: 16px; font-size: 12px; color: var(--text-dark);">
                                                <div><i class="fa-solid fa-gears" style="color: var(--text-muted); width: 16px;"></i> ${car.transmission}</div>
                                                <div><i class="fa-solid fa-gas-pump" style="color: var(--text-muted); width: 16px;"></i> ${car.fuelType}</div>
                                                <div><i class="fa-solid fa-gauge" style="color: var(--text-muted); width: 16px;"></i> ${car.currentOdo} km</div>
                                                <div><i class="fa-solid fa-shield-halved" style="color: var(--text-muted); width: 16px;"></i> Cọc: <fmt:formatNumber value="${car.depositAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/></div>
                                            </div>
                                        </div>

                                        <!-- Giá & Nút -->
                                        <div style="display: flex; justify-content: space-between; align-items: center;">
                                            <div>
                                                <span style="font-size: 11px; color: var(--text-muted); display: block;">Giá thuê ngày</span>
                                                <span style="font-size: 18px; font-weight: 800; color: var(--primary-color);">
                                                    <fmt:formatNumber value="${car.basePriceDaily}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                                </span>
                                                <span style="font-size: 11px; color: var(--text-muted);">/ngày</span>
                                            </div>
                                            <div style="display: flex; gap: 6px;">
                                                <a href="${pageContext.request.contextPath}/vehicle-detail?id=${car.vehicleId}&pickupDate=${selectedPickupDate}&returnDate=${selectedReturnDate}" class="btn btn-outline" style="padding: 8px 14px; font-size: 13px;">Chi tiết</a>
                                                <a href="${pageContext.request.contextPath}/checkout?vehicleId=${car.vehicleId}&pickupDate=${selectedPickupDate}&returnDate=${selectedReturnDate}" class="btn btn-primary" style="padding: 8px 16px; font-size: 13px;">Thuê ngay</a>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                </c:if>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </main>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const formatYMDHM = (d) => {
                const year = d.getFullYear();
                const month = String(d.getMonth() + 1).padStart(2, '0');
                const day = String(d.getDate()).padStart(2, '0');
                const hours = String(d.getHours()).padStart(2, '0');
                const minutes = String(d.getMinutes()).padStart(2, '0');
                return `${year}-${month}-${day}T${hours}:${minutes}`;
            };
            
            const today = new Date();
            const pInput = document.getElementById('listPickupDate');
            const rInput = document.getElementById('listReturnDate');
            const minPInput = document.getElementById('listMinPrice');
            const maxPInput = document.getElementById('listMaxPrice');
            const filterForm = document.getElementById('filterForm');
            const errorBox = document.getElementById('clientErrorBox');
            const errorText = document.getElementById('clientErrorText');
            const serverError = document.getElementById('serverErrorMessage');

            function syncReturnMin() {
                if (!pInput || !rInput) return;
                if (pInput.value) {
                    const nextTime = new Date(pInput.value);
                    nextTime.setDate(nextTime.getDate() + 1); // Ngày trả phải sau ngày nhận ít nhất 1 ngày
                    const minStr = formatYMDHM(nextTime);
                    rInput.setAttribute('min', minStr);
                    if (rInput.value) {
                        const pDayStr = pInput.value.slice(0, 10);
                        const rDayStr = rInput.value.slice(0, 10);
                        if (rDayStr <= pDayStr || new Date(rInput.value) <= new Date(pInput.value)) {
                            rInput.value = minStr;
                        }
                    }
                }
            }

            // Set min for pickup date to today
            if (pInput) {
                pInput.setAttribute('min', formatYMDHM(today));
                pInput.addEventListener('change', syncReturnMin);
                pInput.addEventListener('input', syncReturnMin);
            }

            if (rInput) {
                if (pInput && pInput.value) {
                    syncReturnMin();
                }
                rInput.addEventListener('change', function() {
                    if (pInput && pInput.value && this.value) {
                        const pDayStr = pInput.value.slice(0, 10);
                        const rDayStr = this.value.slice(0, 10);
                        if (rDayStr <= pDayStr || new Date(this.value) <= new Date(pInput.value)) {
                            showError('Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày.');
                            syncReturnMin();
                        }
                    }
                });
            }

            function showError(msg) {
                if (serverError) serverError.style.display = 'none';
                if (errorBox && errorText) {
                    errorText.innerHTML = '<strong>Lỗi tìm kiếm:</strong> ' + msg;
                    errorBox.style.display = 'flex';
                    errorBox.scrollIntoView({ behavior: 'smooth', block: 'center' });
                } else {
                    alert(msg);
                }
            }

            if (filterForm) {
                filterForm.addEventListener('submit', function(e) {
                    // 1. Validate ngày thuê
                    const pVal = pInput ? pInput.value : '';
                    const rVal = rInput ? rInput.value : '';

                    if (pVal && rVal) {
                        const now = new Date();
                        const d1 = new Date(pVal);
                        const d2 = new Date(rVal);
                        if (d1 < new Date(now.getTime() - 5 * 60 * 1000)) {
                            e.preventDefault();
                            showError('Thời gian nhận xe không được ở thời điểm quá khứ.');
                            pInput.focus();
                            return false;
                        }
                        const pDayStr = pVal.slice(0, 10);
                        const rDayStr = rVal.slice(0, 10);
                        if (rDayStr < pDayStr || d2 < d1) {
                            e.preventDefault();
                            showError('Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày.');
                            rInput.focus();
                            return false;
                        }
                    } else if (pVal && !rVal) {
                        e.preventDefault();
                        showError('Vui lòng chọn thêm ngày trả xe.');
                        rInput.focus();
                        return false;
                    } else if (!pVal && rVal) {
                        e.preventDefault();
                        showError('Vui lòng chọn ngày nhận xe trước khi chọn ngày trả xe.');
                        pInput.focus();
                        return false;
                    }

                    // 2. Validate mức giá (maxPrice >= minPrice)
                    const minVal = minPInput && minPInput.value ? parseFloat(minPInput.value) : null;
                    const maxVal = maxPInput && maxPInput.value ? parseFloat(maxPInput.value) : null;

                    if (minVal !== null && minVal < 0) {
                        e.preventDefault();
                        showError('Mức giá từ không được âm.');
                        minPInput.focus();
                        return false;
                    }

                    if (maxVal !== null && maxVal < 0) {
                        e.preventDefault();
                        showError('Mức giá đến không được âm.');
                        maxPInput.focus();
                        return false;
                    }

                    if (minVal !== null && maxVal !== null && maxVal < minVal) {
                        e.preventDefault();
                        showError('Mức giá "Đến" phải lớn hơn hoặc bằng mức giá "Từ" (VNĐ).');
                        maxPInput.focus();
                        return false;
                    }

                    if (errorBox) errorBox.style.display = 'none';
                });
            }
        });
    </script>
</body>
</html>
