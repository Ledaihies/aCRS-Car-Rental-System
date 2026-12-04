<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gia hạn thời gian thuê xe - ThueNhanh</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/customer-profile.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        :root {
            --primary-color: #111111;
            --primary-hover: #27272a;
            --text-dark: #111111;
            --text-muted: #71717a;
            --white: #ffffff;
            --border-color: #e4e4e7;
            --border-light: #f1f5f9;
            --bg-main: #fafafa;
            --radius-md: 8px;
            --radius-lg: 14px;
            --radius-xl: 16px;
            --shadow-sm: 0 1px 3px rgba(0, 0, 0, 0.04);
        }

        * {
            box-sizing: border-box;
            font-family: 'Inter', sans-serif;
        }

        body {
            margin: 0;
            background: var(--bg-main);
            color: var(--text-dark);
        }

        .container {
            max-width: 1220px;
            margin: 0 auto;
            padding: 0 24px;
        }

        .customer-layout {
            display: flex;
            align-items: flex-start;
            gap: 40px;
            padding: 40px 0 60px 0;
            min-height: 80vh;
        }

        /* Sidebar */
        .customer-sidebar {
            width: 250px;
            flex-shrink: 0;
            position: sticky;
            top: 90px;
            align-self: flex-start;
            z-index: 20;
        }

        .sidebar-title {
            font-size: 22px;
            font-weight: 700;
            margin: 0 0 20px 0;
            color: var(--text-dark);
            letter-spacing: -0.3px;
        }

        .customer-menu {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-lg);
            overflow: hidden;
            box-shadow: var(--shadow-sm);
        }

        .customer-menu a {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 15px 20px;
            color: #52525b;
            font-weight: 500;
            font-size: 14px;
            text-decoration: none;
            border-bottom: 1px solid var(--border-color);
            transition: all 0.2s ease;
        }

        .customer-menu a:last-child {
            border-bottom: none;
        }

        .customer-menu a:hover {
            background: #f4f4f5;
            color: var(--text-dark);
        }

        .customer-menu a.active {
            color: var(--text-dark);
            font-weight: 700;
            background: #ffffff;
            border-left: 3px solid #111111;
        }

        .customer-menu a.logout-link {
            color: #dc2626;
            font-weight: 600;
        }

        .customer-menu a.logout-link:hover {
            background: #fef2f2;
        }

        /* Content Area */
        .customer-content {
            flex: 1;
            min-width: 0;
        }

        .page-header-row {
            margin-bottom: 24px;
        }

        .page-title {
            font-size: 24px;
            font-weight: 700;
            margin: 0 0 6px 0;
            color: var(--text-dark);
            letter-spacing: -0.4px;
        }

        .page-subtitle {
            font-size: 14px;
            color: var(--text-muted);
            margin: 0;
        }

        /* Form Card */
        .form-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-xl);
            padding: 28px 32px;
            box-shadow: var(--shadow-sm);
            margin-bottom: 32px;
        }

        .section-heading {
            font-size: 16px;
            font-weight: 700;
            color: var(--text-dark);
            margin: 0 0 20px 0;
            display: flex;
            align-items: center;
            gap: 8px;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border-light);
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            font-size: 13.5px;
            font-weight: 600;
            color: #334155;
            margin-bottom: 6px;
        }

        .form-control {
            width: 100%;
            padding: 10px 14px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 14px;
            color: #1e293b;
            background: #fff;
            outline: none;
            transition: border-color 0.15s;
        }

        .form-control:focus {
            border-color: #111;
        }

        .info-pill-box {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 20px;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
        }

        .info-pill-label {
            font-size: 12px;
            color: #64748b;
            font-weight: 500;
            margin-bottom: 3px;
        }

        .info-pill-val {
            font-size: 14px;
            font-weight: 700;
            color: #0f172a;
        }

        /* Fee Calculation Box */
        .calc-preview-card {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 12px;
            padding: 18px 22px;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
        }

        .calc-preview-title {
            font-size: 14px;
            font-weight: 600;
            color: #166534;
            margin-bottom: 4px;
        }

        .calc-preview-desc {
            font-size: 12.5px;
            color: #15803d;
            line-height: 1.4;
        }

        .calc-preview-amount {
            font-size: 22px;
            font-weight: 800;
            color: #15803d;
            white-space: nowrap;
        }

        .unit-toggle-group {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
        }

        .unit-toggle-btn {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 12px 18px;
            border: 2px solid #e2e8f0;
            border-radius: 10px;
            background: #ffffff;
            color: #475569;
            font-size: 14.5px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
            user-select: none;
        }

        .unit-toggle-btn:hover {
            border-color: #cbd5e1;
            background: #f8fafc;
        }

        .unit-toggle-btn.active {
            border-color: #0f172a;
            background: #0f172a;
            color: #ffffff;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.15);
        }

        .quick-chip-group {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 10px;
        }

        .quick-chip {
            padding: 6px 14px;
            border-radius: 20px;
            border: 1px solid #cbd5e1;
            background: #f8fafc;
            font-size: 13px;
            font-weight: 600;
            color: #334155;
            cursor: pointer;
            transition: all 0.15s;
        }

        .quick-chip:hover {
            border-color: #0f172a;
            background: #f1f5f9;
        }

        .quick-chip.active {
            border-color: #2563eb;
            background: #eff6ff;
            color: #1d4ed8;
        }

        .duration-stepper {
            display: flex;
            align-items: center;
            gap: 10px;
            max-width: 280px;
        }

        .stepper-btn {
            width: 42px;
            height: 42px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 18px;
            font-weight: 700;
            color: #334155;
            cursor: pointer;
            transition: all 0.15s;
        }

        .stepper-btn:hover {
            background: #e2e8f0;
        }

        .stepper-input {
            width: 90px;
            text-align: center;
            font-size: 16px;
            font-weight: 700;
            padding: 9px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            color: #0f172a;
        }

        .btn-submit-extension {
            background: #111;
            color: #fff;
            padding: 12px 28px;
            font-size: 14.5px;
            font-weight: 600;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .btn-submit-extension:hover {
            background: #27272a;
            transform: translateY(-1px);
        }

        /* Table Card */
        .table-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-xl);
            padding: 24px 32px;
            box-shadow: var(--shadow-sm);
        }

        .ext-table {
            width: 100%;
            border-collapse: collapse;
        }

        .ext-table th {
            text-align: left;
            padding: 14px 16px 16px 0;
            font-size: 13.5px;
            font-weight: 600;
            color: #64748b;
            border-bottom: 1px solid var(--border-light);
        }

        .ext-table td {
            padding: 18px 16px 18px 0;
            border-bottom: 1px solid var(--border-light);
            vertical-align: middle;
            font-size: 14px;
        }

        .ext-table tbody tr:last-child td {
            border-bottom: none;
        }

        .ext-table tbody tr:hover {
            background: #fcfcfd;
        }

        /* Status Badges */
        .status-badge {
            display: inline-block;
            padding: 6px 14px;
            border-radius: 6px;
            font-size: 12.5px;
            font-weight: 600;
            white-space: nowrap;
        }

        .badge-pending {
            background: #fef3c7;
            color: #b45309;
        }

        .badge-approved {
            background: #dcfce7;
            color: #15803d;
        }

        .badge-rejected {
            background: #fee2e2;
            color: #b91c1c;
        }

        /* Alert Box */
        .alert-box {
            padding: 12px 18px;
            border-radius: var(--radius-md);
            margin-bottom: 24px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-success {
            background: #f0fdf4;
            color: #16a34a;
            border: 1px solid #bbf7d0;
        }

        .alert-danger {
            background: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecaca;
        }

        @media (max-width: 900px) {
            .customer-layout { flex-direction: column; gap: 24px; }
            .customer-sidebar { width: 100%; }
            .form-card, .table-card { padding: 18px; }
            .calc-preview-card { flex-direction: column; align-items: flex-start; }
            .ext-table { min-width: 650px; }
        }
    </style>
</head>
<body>

    <!-- Synchronized Header Navigation -->
    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <!-- Main Content -->
    <main>
        <div class="container customer-layout">

            <!-- Sidebar -->
            <aside class="customer-sidebar">
                <h2 class="sidebar-title">Tài khoản</h2>
                <div class="customer-menu">
                    <a href="${pageContext.request.contextPath}/my-bookings">
                        <i class="fa-solid fa-calendar-check" style="width: 20px;"></i> Chuyến đi của tôi
                    </a>
                    <a href="${pageContext.request.contextPath}/customer-profile">
                        <i class="fa-regular fa-user" style="width: 20px;"></i> Hồ sơ cá nhân
                    </a>
                    <a href="${pageContext.request.contextPath}/payment-history">
                        <i class="fa-regular fa-file-lines" style="width: 20px;"></i> Lịch sử thanh toán
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/rental-extension" class="active">
                        <i class="fa-solid fa-business-time" style="width: 20px;"></i> Gia hạn thuê xe
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-report">
                        <i class="fa-solid fa-triangle-exclamation" style="width: 20px;"></i> Báo cáo sự cố
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-history">
                        <i class="fa-solid fa-clipboard-list" style="width: 20px;"></i> Lịch sử sự cố
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-link">
                        <i class="fa-solid fa-right-from-bracket" style="width: 20px;"></i> Đăng xuất
                    </a>
                </div>
            </aside>

            <!-- Content Area -->
            <div class="customer-content">

                <div class="page-header-row">
                    <h1 class="page-title">Gia hạn thời gian thuê xe</h1>
                    <p class="page-subtitle">Gia hạn thêm thời gian thuê xe và được hệ thống tự động xác nhận ngay nếu xe chưa có người đặt tiếp. Phí thuê thêm sẽ được tính và trừ vào tiền cọc khi trả xe.</p>
                </div>

                <c:if test="${not empty successMessage}">
                    <div class="alert-box alert-success">
                        <i class="fa-solid fa-circle-check"></i>
                        <span><c:out value="${successMessage}" /></span>
                    </div>
                </c:if>
                <c:if test="${not empty errorMessage}">
                    <div class="alert-box alert-danger">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                        <span><c:out value="${errorMessage}" /></span>
                    </div>
                </c:if>

                <!-- SECTION 1: YÊU CẦU GIA HẠN MỚI -->
                <div class="form-card">
                    <div class="section-heading">
                        <i class="fa-solid fa-calendar-check" style="color: #16a34a;"></i>
                        <span>Gia hạn chuyến đi (Tự động xác nhận)</span>
                    </div>

                    <c:choose>
                        <c:when test="${not empty activeRentals}">
                            <form action="${pageContext.request.contextPath}/customer/rental-extension" method="post" id="extensionForm" onsubmit="return validateForm()">
                                <div class="form-group">
                                    <label class="form-label">Chọn xe đang thuê cần gia hạn <span style="color: #dc2626;">*</span></label>
                                    <select name="bookingId" id="bookingSelect" class="form-control" onchange="handleBookingChange()">
                                        <c:forEach items="${activeRentals}" var="b">
                                            <option value="${b.bookingId}" 
                                                    data-car="${b.carName}" 
                                                    data-plate="${b.licensePlate}" 
                                                    data-code="${b.bookingCode}" 
                                                    data-returntime="<fmt:formatDate value='${b.returnDateTime}' pattern='yyyy-MM-dd HH:mm' />" 
                                                    data-price-hourly="${b.pricePerHour}"
                                                    data-price-daily="${b.pricePerDay}"
                                                    data-nextbooking="<fmt:formatDate value='${b.nextBookingPickup}' pattern='yyyy-MM-dd HH:mm' />"
                                                    data-nextbookingformatted="<fmt:formatDate value='${b.nextBookingPickup}' pattern='dd/MM/yyyy HH:mm' />"
                                                    data-insp="<fmt:formatDate value='${b.inspectionDate}' pattern='yyyy-MM-dd' />"
                                                    data-insp-fmt="<fmt:formatDate value='${b.inspectionDate}' pattern='dd/MM/yyyy' />">
                                                ${b.carName} (${b.licensePlate}) • Đơn #${b.bookingCode}
                                            </option>
                                        </c:forEach>
                                    </select>
                                </div>

                                <!-- Box thông tin chuyến xe đã chọn -->
                                <div id="bookingInfoBox" class="info-pill-box">
                                    <div>
                                        <div class="info-pill-label">Xe thuê &amp; Biển số</div>
                                        <div class="info-pill-val" id="pillCarPlate">-</div>
                                    </div>
                                    <div>
                                        <div class="info-pill-label">Mã đơn đặt xe</div>
                                        <div class="info-pill-val" id="pillBookingCode">-</div>
                                    </div>
                                    <div>
                                        <div class="info-pill-label">Hạn trả xe hiện tại</div>
                                        <div class="info-pill-val" id="pillCurrentReturn" style="color: #d97706;">-</div>
                                    </div>
                                    <div>
                                        <div class="info-pill-label">Đơn giá thuê niêm yết</div>
                                        <div class="info-pill-val" id="pillPriceRates" style="color: #15803d; font-size: 13.5px;">-</div>
                                    </div>
                                    <div>
                                        <div class="info-pill-label">Lịch đặt tiếp theo của xe</div>
                                        <div class="info-pill-val" id="pillNextBooking" style="color: #0284c7; font-size: 13.5px;">Xe đang trống</div>
                                    </div>
                                </div>

                                <div id="extensionInputsWrap">
                                    <!-- Chọn hình thức gia hạn -->
                                    <div class="form-group">
                                        <label class="form-label">Chọn hình thức gia hạn <span style="color: #dc2626;">*</span></label>
                                        <div class="unit-toggle-group">
                                            <label id="unitHoursLabel" class="unit-toggle-btn active" onclick="switchUnit('hours')">
                                                <input type="radio" name="extensionUnit" value="hours" id="unitHoursRadio" checked style="display: none;">
                                                <i class="fa-solid fa-clock"></i> Gia hạn theo tiếng (giờ)
                                            </label>
                                            <label id="unitDaysLabel" class="unit-toggle-btn" onclick="switchUnit('days')">
                                                <input type="radio" name="extensionUnit" value="days" id="unitDaysRadio" style="display: none;">
                                                <i class="fa-solid fa-calendar-days"></i> Gia hạn theo ngày
                                            </label>
                                        </div>
                                    </div>

                                    <!-- Chọn số lượng (tiếng hoặc ngày) -->
                                    <div class="form-group">
                                        <label class="form-label" id="durationInputLabel">Số tiếng muốn thuê thêm <span style="color: #dc2626;">*</span></label>
                                        <div class="duration-stepper">
                                            <button type="button" class="stepper-btn" onclick="adjustDuration(-1)">-</button>
                                            <input type="number" name="duration" id="durationInput" class="stepper-input" min="1" max="100" value="4" oninput="calculateFee()" onchange="calculateFee()">
                                            <button type="button" class="stepper-btn" onclick="adjustDuration(1)">+</button>
                                            <span style="font-weight: 600; color: #475569;" id="unitSuffix">tiếng</span>
                                        </div>

                                        <!-- Gợi ý chọn nhanh số tiếng -->
                                        <div class="quick-chip-group" id="hoursQuickChips">
                                            <button type="button" class="quick-chip" onclick="setDuration(1)">+1 tiếng</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(2)">+2 tiếng</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(3)">+3 tiếng</button>
                                            <button type="button" class="quick-chip active" onclick="setDuration(4)">+4 tiếng</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(6)">+6 tiếng</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(8)">+8 tiếng</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(12)">+12 tiếng</button>
                                        </div>

                                        <!-- Gợi ý chọn nhanh số ngày -->
                                        <div class="quick-chip-group" id="daysQuickChips" style="display: none;">
                                            <button type="button" class="quick-chip active" onclick="setDuration(1)">+1 ngày</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(2)">+2 ngày</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(3)">+3 ngày</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(5)">+5 ngày</button>
                                            <button type="button" class="quick-chip" onclick="setDuration(7)">+7 ngày</button>
                                        </div>
                                    </div>

                                    <!-- Thẻ tính toán nhân lên chi phí & thời gian trả mới -->
                                    <div class="calc-preview-card" id="feePreviewBox">
                                        <div>
                                            <div class="calc-preview-title">
                                                <i class="fa-solid fa-calculator"></i> Phí thuê thêm: <span id="mathFormulaText">4 tiếng × 100.000 đ = 400.000 đ</span>
                                            </div>
                                            <div class="calc-preview-desc" style="margin-top: 6px;">
                                                <div>
                                                    <i class="fa-regular fa-calendar-check" style="color: #2563eb;"></i> <strong>Thời gian trả xe mới:</strong> 
                                                    <span id="newReturnTimeText" style="color: #2563eb; font-weight: 700;">-</span>
                                                </div>
                                                <div style="margin-top: 4px; font-size: 12px; color: #166534;">
                                                    Hệ thống sẽ tự động xác nhận gia hạn ngay và dời hạn trả xe. Phí thuê thêm sẽ tự động khấu trừ vào tiền cọc khi trả xe.
                                                </div>
                                            </div>
                                        </div>
                                        <div class="calc-preview-amount" id="extraAmountText">400.000 đ</div>
                                    </div>

                                    <!-- Cảnh báo nếu xe trùng lịch tiếp theo -->
                                    <div id="conflictAlert" style="display: none; background: #fef2f2; border: 1px solid #fecaca; border-radius: 8px; padding: 12px 16px; margin-bottom: 16px; color: #dc2626; font-size: 13.5px;">
                                        <i class="fa-solid fa-triangle-exclamation"></i>
                                        <span id="conflictAlertMsg"></span>
                                    </div>

                                    <div class="form-group">
                                        <label class="form-label">Lý do gia hạn thời gian thuê (Không bắt buộc)</label>
                                        <textarea name="customerNote" class="form-control" rows="2" maxlength="500" placeholder="Ví dụ: Công việc phát sinh thêm tại tỉnh, có nhu cầu sử dụng xe thêm..."></textarea>
                                    </div>

                                    <div style="text-align: right;">
                                        <button type="submit" id="submitBtn" class="btn-submit-extension" style="background: #16a34a;">
                                            <i class="fa-solid fa-circle-check"></i> Xác nhận gia hạn chuyến đi ngay
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div style="text-align: center; padding: 36px 20px; color: #64748b;">
                                <i class="fa-solid fa-car-side" style="font-size: 40px; color: #cbd5e1; margin-bottom: 12px; display: block;"></i>
                                <h4 style="font-size: 16px; font-weight: 600; margin: 0 0 6px 0; color: #334155;">Bạn hiện không có chuyến xe nào đang thuê</h4>
                                <p style="font-size: 13.5px; margin: 0 0 16px 0;">Tính năng gia hạn chỉ áp dụng đối với các đơn xe đang trong thời gian thuê (In Progress).</p>
                                <a href="${pageContext.request.contextPath}/vehicles" class="btn-submit-extension" style="text-decoration: none; padding: 10px 20px; font-size: 13.5px;">
                                    <i class="fa-solid fa-magnifying-glass"></i> Khám phá các mẫu xe
                                </a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- SECTION 2: LỊCH SỬ CÁC YÊU CẦU GIA HẠN -->
                <div class="table-card">
                    <div class="section-heading">
                        <i class="fa-solid fa-clock-rotate-left" style="color: #64748b;"></i>
                        <span>Lịch sử các yêu cầu gia hạn thuê xe</span>
                    </div>

                    <c:choose>
                        <c:when test="${not empty extensionHistory}">
                            <div style="overflow-x: auto;">
                                <table class="ext-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 20%;">Xe / Booking</th>
                                            <th style="width: 17%;">Hạn trả trước gia hạn</th>
                                            <th style="width: 17%;">Hạn trả sau gia hạn</th>
                                            <th style="width: 13%;">Số giờ thêm</th>
                                            <th style="width: 13%;">Phí thuê thêm</th>
                                            <th style="width: 10%;">Trạng thái</th>
                                            <th style="width: 10%; text-align: center;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${extensionHistory}" var="ext">
                                            <tr>
                                                <td>
                                                    <div style="font-weight: 700; color: #0f172a;">${ext.carName}</div>
                                                    <div style="font-size: 12px; color: #64748b;">${ext.licensePlate} • #${ext.bookingCode}</div>
                                                </td>
                                                <td>
                                                    <div style="font-weight: 600;">
                                                        <fmt:formatDate value="${ext.initialReturnDateTime}" pattern="dd/MM/yyyy" />
                                                    </div>
                                                    <div style="font-size: 12px; color: #71717a;">
                                                        <fmt:formatDate value="${ext.initialReturnDateTime}" pattern="HH:mm" />
                                                    </div>
                                                </td>
                                                <td>
                                                    <div style="font-weight: 700; color: #2563eb;">
                                                        <fmt:formatDate value="${ext.requestedReturnDateTime}" pattern="dd/MM/yyyy" />
                                                    </div>
                                                    <div style="font-size: 12px; color: #2563eb;">
                                                        <fmt:formatDate value="${ext.requestedReturnDateTime}" pattern="HH:mm" />
                                                    </div>
                                                </td>
                                                <td>
                                                    <strong>+${ext.extraHours} giờ</strong>
                                                    <c:if test="${ext.extraHours >= 24 and ext.extraHours % 24 == 0}">
                                                        <div style="font-size: 12px; color: #2563eb; font-weight: 600;">(${ext.extraHours / 24} ngày)</div>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <span style="font-weight: 700; color: #15803d;">
                                                        <fmt:formatNumber value="${ext.extraAmount}" type="currency" currencySymbol="VNĐ" />
                                                    </span>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${ext.status == 'Approved'}">
                                                            <span class="status-badge badge-approved">
                                                                <i class="fa-solid fa-check"></i> Đã chấp nhận
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${ext.status == 'Rejected'}">
                                                            <span class="status-badge badge-rejected">
                                                                <i class="fa-solid fa-xmark"></i> Từ chối
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${ext.status == 'Cancelled'}">
                                                            <span class="status-badge" style="background: #f1f5f9; color: #64748b; border: 1px solid #cbd5e1;">
                                                                <i class="fa-solid fa-ban"></i> Đã hủy
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-badge badge-pending">
                                                                <i class="fa-solid fa-clock"></i> Chờ duyệt
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <c:if test="${not empty ext.managerNote}">
                                                        <div style="font-size: 12px; color: #475569; margin-top: 4px; font-style: italic;">
                                                            "${ext.managerNote}"
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td style="text-align: center;">
                                                    <c:choose>
                                                        <c:when test="${ext.cancellable}">
                                                            <fmt:formatDate value="${ext.initialReturnDateTime}" pattern="HH:mm dd/MM/yyyy" var="fmtInitialReturnDate" />
                                                            <form action="${pageContext.request.contextPath}/customer/rental-extension" method="post" style="display: inline;" onsubmit="return confirmCancelExtension(event, '${ext.bookingCode}', '${ext.carName}', '+${ext.extraHours} giờ', '${fmtInitialReturnDate}')">
                                                                <input type="hidden" name="action" value="cancel">
                                                                <input type="hidden" name="extensionId" value="${ext.extensionId}">
                                                                <button type="submit" class="btn-cancel-ext" style="background: #fff; color: #dc2626; border: 1.5px solid #fca5a5; padding: 6px 12px; border-radius: 6px; font-size: 12.5px; font-weight: 600; cursor: pointer; display: inline-flex; align-items: center; gap: 5px; transition: all 0.2s;" onmouseover="this.style.background='#fef2f2'" onmouseout="this.style.background='#fff'">
                                                                    <i class="fa-solid fa-xmark"></i> Hủy
                                                                </button>
                                                            </form>
                                                        </c:when>
                                                        <c:when test="${(ext.status == 'Approved' or ext.status == 'Pending') and not ext.cancellable}">
                                                            <span style="font-size: 11.5px; color: #94a3b8; display: inline-flex; align-items: center; gap: 4px;" title="Chuyến đi đã bước vào khung giờ gia hạn thuê xe, không thể hủy">
                                                                <i class="fa-solid fa-lock" style="font-size: 11px;"></i> Đã vào giờ gia hạn
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span style="color: #cbd5e1;">-</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div style="text-align: center; padding: 36px 20px; color: #94a3b8;">
                                <i class="fa-regular fa-folder-open" style="font-size: 36px; margin-bottom: 10px; display: block;"></i>
                                <p style="font-size: 14px; margin: 0; color: #64748b;">Bạn chưa có yêu cầu gia hạn thuê xe nào trước đây.</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

            </div>

        </div>
    </main>

    <script>
        let currentUnit = 'hours';

        function confirmCancelExtension(e, code, car, extraHours, rolledBackTime) {
            var msg = 'Xác nhận hủy yêu cầu gia hạn (' + extraHours + ') cho xe ' + car + ' (Đơn #' + code + ')?\n\n'
                    + '• Hạn trả xe của bạn sẽ quay trở về: ' + rolledBackTime + '\n'
                    + '• Khoản phí gia hạn thêm sẽ được xóa bỏ hoàn toàn khỏi phụ phí.\n\n'
                    + 'Bạn có chắc chắn muốn hủy?';
            if (!confirm(msg)) {
                if (e) e.preventDefault();
                return false;
            }
            return true;
        }

        function formatVND(val) {
            return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(val);
        }

        function formatDateTime(d) {
            if (!(d instanceof Date) || isNaN(d)) return '-';
            const pad = (n) => String(n).padStart(2, '0');
            return pad(d.getDate()) + '/' + pad(d.getMonth() + 1) + '/' + d.getFullYear() + ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes());
        }

        function handleBookingChange() {
            const select = document.getElementById('bookingSelect');
            if (!select || !select.options || select.options.length === 0) return;

            const selected = select.options[select.selectedIndex];
            const car = selected.getAttribute('data-car');
            const plate = selected.getAttribute('data-plate');
            const code = selected.getAttribute('data-code');
            const returntime = selected.getAttribute('data-returntime');
            const hourlyRate = parseFloat(selected.getAttribute('data-price-hourly')) || 100000;
            const dailyRate = parseFloat(selected.getAttribute('data-price-daily')) || 1000000;
            const nextbooking = selected.getAttribute('data-nextbooking');
            const nextbookingformatted = selected.getAttribute('data-nextbookingformatted');

            document.getElementById('pillCarPlate').innerText = car + ' (' + plate + ')';
            document.getElementById('pillBookingCode').innerText = '#' + code;
            
            if (returntime) {
                const parts = returntime.split(' ');
                if (parts.length === 2) {
                    const dateParts = parts[0].split('-');
                    document.getElementById('pillCurrentReturn').innerText = dateParts[2] + '/' + dateParts[1] + '/' + dateParts[0] + ' ' + parts[1];
                } else {
                    document.getElementById('pillCurrentReturn').innerText = returntime;
                }
            }

            document.getElementById('pillPriceRates').innerText = formatVND(hourlyRate) + '/tiếng • ' + formatVND(dailyRate) + '/ngày';

            const pillNextBooking = document.getElementById('pillNextBooking');
            if (pillNextBooking) {
                if (nextbooking && nextbooking.trim() !== '') {
                    const maxExt = new Date(nextbooking.replace(' ', 'T'));
                    pillNextBooking.innerText = 'Có khách đặt tiếp lúc: ' + nextbookingformatted + ' (Gia hạn tối đa đến ' + nextbookingformatted + ')';
                    pillNextBooking.style.color = '#b45309';
                } else {
                    pillNextBooking.innerText = 'Xe đang trống, sẵn sàng gia hạn';
                    pillNextBooking.style.color = '#15803d';
                }
            }

            calculateFee();
        }

        function switchUnit(unit) {
            currentUnit = unit;
            const unitHoursLabel = document.getElementById('unitHoursLabel');
            const unitDaysLabel = document.getElementById('unitDaysLabel');
            const unitHoursRadio = document.getElementById('unitHoursRadio');
            const unitDaysRadio = document.getElementById('unitDaysRadio');
            const durationInput = document.getElementById('durationInput');
            const durationLabel = document.getElementById('durationInputLabel');
            const unitSuffix = document.getElementById('unitSuffix');
            const hoursQuickChips = document.getElementById('hoursQuickChips');
            const daysQuickChips = document.getElementById('daysQuickChips');

            if (unit === 'hours') {
                unitHoursLabel.classList.add('active');
                unitDaysLabel.classList.remove('active');
                unitHoursRadio.checked = true;
                durationLabel.innerHTML = 'Số tiếng muốn thuê thêm <span style="color: #dc2626;">*</span>';
                unitSuffix.innerText = 'tiếng';
                hoursQuickChips.style.display = 'flex';
                daysQuickChips.style.display = 'none';
                durationInput.value = 4;
                highlightChip('hours', 4);
            } else {
                unitDaysLabel.classList.add('active');
                unitHoursLabel.classList.remove('active');
                unitDaysRadio.checked = true;
                durationLabel.innerHTML = 'Số ngày muốn thuê thêm <span style="color: #dc2626;">*</span>';
                unitSuffix.innerText = 'ngày';
                hoursQuickChips.style.display = 'none';
                daysQuickChips.style.display = 'flex';
                durationInput.value = 1;
                highlightChip('days', 1);
            }
            calculateFee();
        }

        function setDuration(val) {
            const durationInput = document.getElementById('durationInput');
            durationInput.value = val;
            highlightChip(currentUnit, val);
            calculateFee();
        }

        function highlightChip(unit, val) {
            const container = (unit === 'hours') ? document.getElementById('hoursQuickChips') : document.getElementById('daysQuickChips');
            if (!container) return;
            const buttons = container.querySelectorAll('.quick-chip');
            buttons.forEach(btn => {
                const text = btn.innerText;
                if (text.includes(val + ' ') || text.includes('+' + val + ' ')) {
                    btn.classList.add('active');
                } else {
                    btn.classList.remove('active');
                }
            });
        }

        function adjustDuration(delta) {
            const input = document.getElementById('durationInput');
            let val = parseInt(input.value) || 1;
            val += delta;
            if (val < 1) val = 1;
            input.value = val;
            highlightChip(currentUnit, val);
            calculateFee();
        }

        function calculateFee() {
            const select = document.getElementById('bookingSelect');
            if (!select || !select.options || select.options.length === 0) return;

            const selected = select.options[select.selectedIndex];
            const returntime = selected.getAttribute('data-returntime');
            const hourlyRate = parseFloat(selected.getAttribute('data-price-hourly')) || 100000;
            const dailyRate = parseFloat(selected.getAttribute('data-price-daily')) || 1000000;
            const nextbooking = selected.getAttribute('data-nextbooking');
            const nextbookingformatted = selected.getAttribute('data-nextbookingformatted');
            const durationInput = document.getElementById('durationInput');

            let duration = parseInt(durationInput.value);
            if (isNaN(duration) || duration < 1) {
                duration = 1;
            }

            let totalAmount = 0;
            let formula = '';
            let newDate = new Date();

            if (returntime) {
                newDate = new Date(returntime.replace(' ', 'T'));
            }

            if (currentUnit === 'days') {
                totalAmount = duration * dailyRate;
                formula = duration + ' ngày × ' + formatVND(dailyRate) + ' = ' + formatVND(totalAmount);
                newDate.setDate(newDate.getDate() + duration);
            } else {
                totalAmount = duration * hourlyRate;
                formula = duration + ' tiếng × ' + formatVND(hourlyRate) + ' = ' + formatVND(totalAmount);
                newDate.setHours(newDate.getHours() + duration);
            }

            document.getElementById('mathFormulaText').innerText = formula;
            document.getElementById('extraAmountText').innerText = formatVND(totalAmount);
            document.getElementById('newReturnTimeText').innerText = formatDateTime(newDate);

            // Kiểm tra trùng lịch với khách tiếp theo & hạn đăng kiểm của xe
            const conflictAlert = document.getElementById('conflictAlert');
            const conflictAlertMsg = document.getElementById('conflictAlertMsg');
            const submitBtn = document.getElementById('submitBtn');

            let hasConflict = false;
            const inspDateStr = selected.getAttribute('data-insp');
            const inspFmt = selected.getAttribute('data-insp-fmt');
            if (inspDateStr && inspDateStr.trim() !== '') {
                const inspDate = new Date(inspDateStr.trim() + 'T23:59:59');
                if (newDate > inspDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerHTML = '<i class="fa-solid fa-triangle-exclamation"></i> <strong>Không thể gia hạn:</strong> Xe đến hạn đăng kiểm định kỳ vào ngày <strong>' + inspFmt + '</strong>. Theo Luật Giao thông đường bộ, phương tiện bắt buộc phải được đưa đi kiểm định đúng hạn và không thể gia hạn vượt quá mốc này.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                    return;
                }
            }
            if (nextbooking && nextbooking.trim() !== '') {
                const nextDate = new Date(nextbooking.replace(' ', 'T'));
                const maxAllowedDate = new Date(nextDate.getTime() - 2 * 3600 * 1000);
                if (newDate > maxAllowedDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerText = 'Vi phạm quy định BR-05 (Đệm 2 giờ dọn dẹp vệ sinh xe): Xe này đã có khách đặt chuyến kế tiếp lúc ' + nextbookingformatted + '. Để đảm bảo 2 giờ dọn xe (BR-05), quý khách chỉ có thể gia hạn tối đa đến ' + formatDateTime(maxAllowedDate) + '.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                }
                if (false && newDate > nextDate) {
                    hasConflict = true;
                    conflictAlert.style.display = 'block';
                    conflictAlertMsg.innerText = 'Xe biển số này đã có khách hàng khác đặt trước bắt đầu từ ' + nextbookingformatted 
                            + '. Quý khách chỉ có thể gia hạn trước thời điểm này.';
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                    submitBtn.style.cursor = 'not-allowed';
                }
            }

            if (!hasConflict) {
                conflictAlert.style.display = 'none';
                submitBtn.disabled = false;
                submitBtn.style.opacity = '1';
                submitBtn.style.cursor = 'pointer';
            }
        }

        function validateForm() {
            const durationInput = document.getElementById('durationInput');
            const duration = parseInt(durationInput.value);
            if (isNaN(duration) || duration < 1) {
                alert('Vui lòng nhập số lượng hợp lệ (tối thiểu 1 ' + (currentUnit === 'days' ? 'ngày' : 'tiếng') + ').');
                durationInput.focus();
                return false;
            }

            const submitBtn = document.getElementById('submitBtn');
            if (submitBtn && submitBtn.disabled) {
                alert('Không thể gia hạn: Xe đã có lịch đặt trước cho chuyến đi tiếp theo.');
                return false;
            }
            return true;
        }

        document.addEventListener('DOMContentLoaded', function() {
            handleBookingChange();
        });
    </script>
</body>
</html>
