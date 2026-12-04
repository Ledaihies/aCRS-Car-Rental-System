<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo sự cố trong thời gian thuê xe - ThueNhanh</title>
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
            --bg-main: #fafafa;
            --danger-color: #dc2626;
            --danger-bg: #fef2f2;
            --warning-bg: #fffbeb;
            --warning-border: #fef3c7;
            --warning-text: #b45309;
            --radius-md: 8px;
            --radius-lg: 14px;
            --shadow-sm: 0 1px 3px rgba(0, 0, 0, 0.05);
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
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
        }

        .customer-layout {
            display: flex;
            align-items: flex-start;
            gap: 36px;
            padding: 40px 0;
            min-height: 75vh;
        }

        /* Sidebar */
        .customer-sidebar {
            width: 260px;
            flex-shrink: 0;
            position: sticky;
            top: 90px;
            align-self: flex-start;
            z-index: 20;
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
            padding: 16px 20px;
            color: var(--text-muted);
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
            font-weight: 600;
            background: #f4f4f5;
            border-left: 3px solid var(--primary-color);
        }

        .customer-menu a.logout-link {
            color: var(--danger-color);
            font-weight: 600;
        }

        .customer-menu a.logout-link:hover {
            background: var(--danger-bg);
        }

        /* Content */
        .customer-content {
            flex: 1;
        }

        .card-incident {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-lg);
            padding: 32px;
            box-shadow: var(--shadow-sm);
        }

        .incident-header {
            margin-bottom: 24px;
        }

        .incident-title {
            font-size: 24px;
            font-weight: 700;
            margin: 0 0 6px 0;
            color: var(--text-dark);
        }

        .incident-subtitle {
            font-size: 14px;
            color: var(--text-muted);
            margin: 0;
        }

        /* Notice Banner */
        .notice-banner {
            background: #fff8eb;
            border: 1px solid #fed7aa;
            border-radius: var(--radius-md);
            padding: 14px 18px;
            margin-bottom: 28px;
            display: flex;
            align-items: flex-start;
            gap: 12px;
            color: #9a3412;
            font-size: 13.5px;
            line-height: 1.5;
        }

        .notice-banner i {
            font-size: 18px;
            margin-top: 2px;
            color: #ea580c;
        }

        /* Form elements */
        .form-group {
            margin-bottom: 24px;
        }

        .form-label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
            color: var(--text-dark);
        }

        .label-desc {
            font-size: 12.5px;
            color: var(--text-muted);
            font-weight: 400;
            margin-top: 4px;
        }

        .form-select, .form-textarea {
            width: 100%;
            padding: 12px 16px;
            border: 1px solid var(--border-color);
            border-radius: var(--radius-md);
            background: var(--white);
            font-size: 14px;
            color: var(--text-dark);
            outline: none;
            transition: border-color 0.2s;
        }

        .form-select:focus, .form-textarea:focus {
            border-color: var(--primary-color);
        }

        /* Radio cards */
        .radio-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }

        .radio-card {
            border: 1px solid var(--border-color);
            border-radius: var(--radius-md);
            padding: 18px;
            cursor: pointer;
            display: flex;
            gap: 12px;
            align-items: flex-start;
            background: #fff;
            transition: all 0.2s;
        }

        .radio-card:hover {
            border-color: #a1a1aa;
        }

        .radio-card.active {
            border-color: var(--primary-color);
            background: #fbfbfe;
            box-shadow: 0 0 0 1px var(--primary-color);
        }

        .radio-card input[type="radio"] {
            margin-top: 3px;
            cursor: pointer;
            accent-color: #111111;
        }

        .radio-card-content {
            flex: 1;
        }

        .radio-card-content h5 {
            margin: 0 0 6px 0;
            font-size: 15px;
            font-weight: 700;
            color: var(--text-dark);
        }

        /* Upload drag drop zone */
        .dropzone-box {
            border: 2px dashed #cbd5e1;
            border-radius: var(--radius-md);
            padding: 26px 20px;
            text-align: center;
            background: #f8fafc;
            cursor: pointer;
            transition: all 0.2s;
            position: relative;
        }

        .dropzone-box:hover, .dropzone-box.dragover {
            border-color: var(--primary-color);
            background: #f1f5f9;
        }

        .dropzone-icon {
            font-size: 32px;
            color: #64748b;
            margin-bottom: 8px;
        }

        .dropzone-title {
            font-weight: 600;
            font-size: 14px;
            color: #1e293b;
            margin-bottom: 4px;
        }

        .dropzone-hint {
            font-size: 12px;
            color: #64748b;
            line-height: 1.5;
        }

        .preview-header-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 16px;
            margin-bottom: 8px;
            padding: 9px 14px;
            background: #f4f4f5;
            border-radius: var(--radius-md);
            font-size: 13px;
        }

        .preview-header-bar span {
            font-weight: 600;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .btn-clear-photos {
            background: none;
            border: none;
            color: var(--danger-color);
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
            padding: 4px 8px;
            border-radius: 4px;
            transition: background 0.2s;
        }

        .btn-clear-photos:hover {
            background: #fee2e2;
        }

        .preview-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(115px, 1fr));
            gap: 12px;
            margin-top: 8px;
        }

        .preview-item-wrap {
            position: relative;
            width: 100%;
            padding-top: 100%;
            border-radius: 8px;
            border: 1px solid var(--border-color);
            background: #fff;
            overflow: hidden;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.06);
            transition: transform 0.2s, box-shadow 0.2s;
        }

        .preview-item-wrap:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.12);
        }

        .preview-item-wrap img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .preview-remove-btn {
            position: absolute;
            top: 6px;
            right: 6px;
            width: 24px;
            height: 24px;
            border-radius: 50%;
            background: rgba(220, 38, 38, 0.9);
            color: #fff;
            border: none;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 11px;
            z-index: 5;
            transition: all 0.2s;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.25);
        }

        .preview-remove-btn:hover {
            background: #b91c1c;
            transform: scale(1.15);
        }

        .preview-file-name {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: rgba(15, 23, 42, 0.75);
            color: #fff;
            font-size: 10px;
            padding: 3px 6px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            z-index: 4;
        }

        /* Action Buttons */
        .form-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 32px;
            padding-top: 20px;
            border-top: 1px solid var(--border-color);
        }

        .btn-submit {
            background: var(--primary-color);
            color: #fff;
            padding: 12px 28px;
            font-size: 14px;
            font-weight: 600;
            border-radius: var(--radius-md);
            border: none;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: background 0.2s;
        }

        .btn-submit:hover {
            background: var(--primary-hover);
        }

        .btn-history {
            color: var(--text-muted);
            text-decoration: none;
            font-size: 13.5px;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn-history:hover {
            color: var(--text-dark);
            text-decoration: underline;
        }

        /* Alert message */
        .alert-box {
            padding: 12px 16px;
            border-radius: var(--radius-md);
            margin-bottom: 20px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-danger {
            background: var(--danger-bg);
            color: var(--danger-color);
            border: 1px solid #fecaca;
        }

        @media (max-width: 900px) {
            .customer-layout { flex-direction: column; }
            .customer-sidebar { width: 100%; }
            .radio-grid { grid-template-columns: 1fr; }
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
                <h2 style="font-size: 22px; font-weight: 700; margin: 0 0 20px 0; color: var(--text-dark);">Tài khoản</h2>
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
                    <a href="${pageContext.request.contextPath}/customer/rental-extension">
                        <i class="fa-solid fa-business-time" style="width: 20px;"></i> Gia hạn thuê xe
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-report" class="active">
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
                <div class="card-incident">
                    <div class="incident-header">
                        <h1 class="incident-title">Báo cáo sự cố trong thời gian thuê xe</h1>
                        <p class="incident-subtitle">Gửi thông tin sự cố phát sinh trong thời gian thuê xe để đội ngũ kỹ thuật & Quản lý hỗ trợ kịp thời.</p>
                    </div>

                    <c:if test="${not empty errorMessage}">
                        <div class="alert-box alert-danger">
                            <i class="fa-solid fa-circle-exclamation"></i>
                            <span><c:out value="${errorMessage}" /></span>
                        </div>
                    </c:if>

                    <c:choose>
                        <c:when test="${empty bookingOptions}">  <!-- Khi không có chuyến đang thuê (bookingOptions rỗng) -->
                            <div style="background: #fffbeb; border: 1.5px solid #fde68a; border-radius: 12px; padding: 28px 24px; text-align: center; margin-top: 15px;">
                                <div style="width: 58px; height: 58px; background: #fef3c7; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 16px auto;">
                                    <i class="fa-solid fa-car-side" style="font-size: 26px; color: #d97706;"></i>
                                </div>
                                <h3 style="margin: 0 0 10px 0; color: #92400e; font-size: 18px; font-weight: 700;">Bạn hiện không có chuyến xe nào đang thuê</h3>
                                <p style="margin: 0 auto 18px auto; max-width: 580px; color: #78350f; font-size: 14px; line-height: 1.6;">
                                    Tính năng báo cáo sự cố trực tuyến chỉ áp dụng cho các chuyến xe bạn đang trực tiếp thuê và sử dụng (trạng thái <strong>Đang thuê</strong>).<br>
                                    Nếu bạn cần hỗ trợ về chuyến xe đã hoàn tất hoặc yêu cầu cứu hộ khẩn cấp, vui lòng liên hệ tổng đài <strong>1900 8888</strong>.
                                </p>
                                <div style="display: flex; gap: 12px; justify-content: center; flex-wrap: wrap;">
                                    <a href="${pageContext.request.contextPath}/customer-bookings" class="btn-submit" style="background: #2563eb; text-decoration: none; padding: 10px 22px; font-weight: 600; font-size: 13.5px; border-radius: 8px; color: #fff; display: inline-flex; align-items: center; gap: 8px;">
                                        <i class="fa-solid fa-calendar-check"></i> Xem chuyến đi của tôi
                                    </a>
                                    <a href="${pageContext.request.contextPath}/customer/incident-history" class="btn-history" style="text-decoration: none; padding: 10px 22px; font-weight: 600; font-size: 13.5px; border-radius: 8px; display: inline-flex; align-items: center; gap: 8px;">
                                        <i class="fa-solid fa-clock-rotate-left"></i> Xem lịch sử sự cố đã gửi
                                    </a>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- Khi có ít nhất 1 chuyến đang thuê -->
                    <div class="notice-banner">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                        <div>
                            <strong>Lưu ý quan trọng:</strong> Trong trường hợp khẩn cấp hoặc tai nạn nghiêm trọng ảnh hưởng đến tính mạng, vui lòng gọi ngay hotline cứu hộ <strong>1900 8888</strong> trước khi gửi báo cáo hệ thống.
                        </div>
                    </div>

                    <!-- tạo một sự cố -->
                    <form action="${pageContext.request.contextPath}/customer/incident-report" method="POST" enctype="multipart/form-data" accept-charset="UTF-8">

                        <!-- Booking selection -->
                        <div class="form-group">
                            <label class="form-label" for="bookingId">Chuyến xe đang gặp sự cố <span style="color:#dc2626;">*</span></label>
                            <select id="bookingId" name="bookingId" class="form-select" required>
                                <c:choose>
                                    <c:when test="${not empty bookingOptions}">
                                        <c:forEach items="${bookingOptions}" var="opt" varStatus="st">
                                            <option value="${opt.bookingId}" ${(not empty param.bookingId and param.bookingId == opt.bookingId) or (empty param.bookingId and st.first) ? 'selected' : ''}>
                                                <c:out value="${opt.displayText}" />
                                            </option>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <option value="" disabled selected>Chưa tìm thấy đơn thuê xe nào</option>
                                    </c:otherwise>
                                </c:choose>
                            </select>
                            <div class="label-desc">Chỉ áp dụng cho các chuyến xe đang trong thời gian thuê (trạng thái Đang thuê).</div>
                        </div>

                        <!-- Incident Type -->
                        <div class="form-group">
                            <label class="form-label" for="incidentType">Loại sự cố <span style="color:#dc2626;">*</span></label>
                            <select id="incidentType" name="incidentType" class="form-select" required>
                                <option value="" disabled selected>Chọn loại sự cố...</option>
                                <option value="TirePuncture">Thủng lốp / Xịt lốp (TirePuncture)</option>
                                <option value="Scratch">Trầy xước nhẹ vỏ sơn (Scratch)</option>
                                <option value="Collision">Va chạm / Móp méo thân xe (Collision)</option>
                                <option value="MechanicalBreakdown">Hỏng hóc động cơ / Cơ khí (MechanicalBreakdown)</option>
                                <option value="LostKey">Mất chìa khóa thông minh (LostKey)</option>
                                <option value="Other">Sự cố kỹ thuật khác (Other)</option>
                            </select>
                        </div>

                        <!-- Severity / Resolution Type -->
                        <div class="form-group">
                            <label class="form-label">Mức độ sự cố <span style="color:#dc2626;">*</span></label>
                            <div class="radio-grid">
                                <label class="radio-card active" id="cardSelf">
                                    <input type="radio" name="resolutionType" value="SelfResolved" checked onchange="toggleRadioCard(this)">
                                    <div class="radio-card-content">
                                        <h5>Tự khắc phục được</h5>
                                        <p style="margin: 0 0 8px 0; color: #334155; font-size: 13px; line-height: 1.5;">
                                            Sự cố ở mức độ nhẹ, xe vẫn đủ điều kiện vận hành an toàn hoặc bạn có thể tự xử lý nhanh tại chỗ / ghé tiệm dịch vụ gần nhất. Bạn sẽ tự thanh toán chi phí và gửi lại hóa đơn, ảnh sau sửa để công ty đối soát hoàn cọc.
                                        </p>
                                        <div style="background: #f0fdf4; border: 1px solid #bbf7d0; padding: 10px 12px; border-radius: 6px; font-size: 12.5px; color: #166534; line-height: 1.5;">
                                            <strong><i class="fa-solid fa-list-check" style="color: #16a34a;"></i> Các trường hợp ví dụ cụ thể:</strong>
                                            <ul style="margin: 4px 0 0 16px; padding: 0;">
                                                <li>Thủng lốp, dính đinh, non hơi (tự bơm hơi, vá lốp tại tiệm sửa xe ven đường hoặc thay bánh dự phòng).</li>
                                                <li>Trầy xước sơn dăm nhẹ ở cản trước/sau, ốp gương có thể tự đánh bóng hoặc xử lý nhanh.</li>
                                                <li>Cháy bóng đèn pha/cos/hậu, đứt cầu chì phụ trợ, hỏng cần gạt mưa cần thay thế lưỡi gạt.</li>
                                                <li>Rửa xe khẩn cấp do bùn đất hoặc vệ sinh nhanh nội thất khi gặp sự cố bẩn sàn xe.</li>
                                            </ul>
                                        </div>
                                    </div>
                                </label>
                                <label class="radio-card" id="cardAssist">
                                    <input type="radio" name="resolutionType" value="ManagerAssisted" onchange="toggleRadioCard(this)">
                                    <div class="radio-card-content">
                                        <h5>Nghiêm trọng</h5>
                                        <p style="margin: 0 0 8px 0; color: #334155; font-size: 13px; line-height: 1.5;">
                                            Sự cố nặng khiến xe mất khả năng vận hành an toàn, tiềm ẩn nguy hiểm hoặc xảy ra va chạm/tai nạn giao thông cần cứu hộ. Đội ngũ kỹ thuật & Quản lý xe sẽ can thiệp hỗ trợ ngay lập tức.
                                        </p>
                                        <div style="background: #fef2f2; border: 1px solid #fecaca; padding: 10px 12px; border-radius: 6px; font-size: 12.5px; color: #991b1b; line-height: 1.5;">
                                            <strong><i class="fa-solid fa-triangle-exclamation" style="color: #dc2626;"></i> Các trường hợp ví dụ cụ thể:</strong>
                                            <ul style="margin: 4px 0 0 16px; padding: 0;">
                                                <li>Va chạm hoặc tai nạn giao thông gây móp méo nặng thân vỏ, vỡ kính chắn gió, vỡ cụm đèn pha.</li>
                                                <li>Xe chết máy giữa đường, hỏng động cơ/hộp số, rò rỉ dầu máy/nước làm mát, báo lỗi hệ thống phanh (ABS).</li>
                                                <li>Nổ lốp khi di chuyển tốc độ cao, cong vênh mâm/la-zăng, gãy thước lái, sập gầm xe hoặc xe bị ngập nước.</li>
                                                <li>Mất chìa khóa thông minh (Smartkey), lỗi hệ thống khóa chống trộm không thể mở cửa hay khởi động xe.</li>
                                            </ul>
                                        </div>
                                    </div>
                                </label>
                            </div>
                        </div>

                        <!-- Description -->
                        <div class="form-group">
                            <label class="form-label" for="description">Mô tả chi tiết sự cố <span style="color:#dc2626;">*</span></label>
                            <textarea id="description" name="description" rows="4" class="form-textarea" required
                                placeholder="Mô tả cụ thể sự việc: xe bị làm sao, vị trí gặp nạn, thời gian xảy ra, nguyên nhân sơ bộ..."></textarea>
                        </div>

                        <!-- Photos Upload (Unlimited with remove & replace) -->
                        <div class="form-group">
                            <label class="form-label">Hình ảnh hiện trường</label>
                            <div class="label-desc" style="margin-bottom: 8px;">
                                Tải lên hình ảnh hiện trường để làm căn cứ đối soát (không giới hạn số lượng ảnh, có thể xóa ảnh hoặc chọn thêm ảnh bất kỳ lúc nào).
                            </div>

                            <div class="dropzone-box" id="dropzoneBox" onclick="document.getElementById('pickerInput').click()">
                                <i class="fa-solid fa-cloud-arrow-up dropzone-icon"></i>
                                <div class="dropzone-title">Tải ảnh hiện trường lên</div>
                                <div class="dropzone-hint">Nhấp hoặc kéo thả hình ảnh vào đây để tải lên. Chụp rõ các góc va chạm, vết nứt/xước, biển số xe và bối cảnh xung quanh.</div>
                            </div>

                            <!-- Hidden inputs for file picking and form submission -->
                            <input type="file" id="pickerInput" multiple accept="image/*" style="display:none;">
                            <input type="file" id="scenePhotosInput" name="scenePhotos" multiple accept="image/*" style="display:none;">

                            <!-- Info Bar & Previews -->
                            <div id="photoCountBar" class="preview-header-bar" style="display: none;">
                                <span><i class="fa-solid fa-images" style="color: #2563eb;"></i> <span id="photoCountText">Đã chọn 0 ảnh</span></span>
                                <div style="display: flex; gap: 8px;">
                                    <button type="button" class="btn-clear-photos" onclick="document.getElementById('pickerInput').click()" style="color: #2563eb;">
                                        <i class="fa-solid fa-plus"></i> Chọn thêm ảnh
                                    </button>
                                    <button type="button" class="btn-clear-photos" onclick="clearAllPhotos(event)">
                                        <i class="fa-solid fa-trash-can"></i> Xóa tất cả
                                    </button>
                                </div>
                            </div>
                            <div class="preview-grid" id="previewContainer"></div>
                        </div>

                        <!-- Form Actions -->
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/customer/incident-history" class="btn-history">
                                <i class="fa-solid fa-list-check"></i> Xem lịch sử sự cố đã gửi
                            </a>
                            <button type="submit" class="btn-submit">
                                <i class="fa-solid fa-paper-plane"></i> Gửi báo cáo sự cố
                            </button>
                        </div>

                    </form>
                    </c:otherwise>
                    </c:choose>
                </div>
            </div>

        </div>
    </main>

    <script>
        function toggleRadioCard(input) {
            document.querySelectorAll('.radio-card').forEach(el => el.classList.remove('active'));
            if (input.checked) {
                input.closest('.radio-card').classList.add('active');
            }
        }

        <!-- dùng data transfer để thêm ảnh, xem trc ảnh, xóa ảnh -->
        const dt = new DataTransfer();
        const pickerInput = document.getElementById('pickerInput');
        const scenePhotosInput = document.getElementById('scenePhotosInput');
        const previewContainer = document.getElementById('previewContainer');
        const photoCountBar = document.getElementById('photoCountBar');
        const photoCountText = document.getElementById('photoCountText');
        const dropzoneBox = document.getElementById('dropzoneBox');

        pickerInput.addEventListener('change', function(e) {
            if (this.files && this.files.length > 0) {
                for (let i = 0; i < this.files.length; i++) {
                    dt.items.add(this.files[i]);
                }
                syncAndRender();
                this.value = ''; // Reset picker so selecting the same file again triggers change
            }
        });

        // Drag and drop support
        dropzoneBox.addEventListener('dragover', (e) => {
            e.preventDefault();
            dropzoneBox.classList.add('dragover');
        });

        dropzoneBox.addEventListener('dragleave', (e) => {
            e.preventDefault();
            dropzoneBox.classList.remove('dragover');
        });

        dropzoneBox.addEventListener('drop', (e) => {
            e.preventDefault();
            dropzoneBox.classList.remove('dragover');
            if (e.dataTransfer && e.dataTransfer.files) {
                for (let i = 0; i < e.dataTransfer.files.length; i++) {
                    const f = e.dataTransfer.files[i];
                    if (f.type.startsWith('image/')) {
                        dt.items.add(f);
                    }
                }
                syncAndRender();
            }
        });

        function removePhoto(index, event) {
            if (event) {
                event.stopPropagation();
                event.preventDefault();
            }
            dt.items.remove(index);
            syncAndRender();
        }

        function clearAllPhotos(event) {
            if (event) {
                event.stopPropagation();
                event.preventDefault();
            }
            dt.items.clear();
            syncAndRender();
        }

        function syncAndRender() {
            scenePhotosInput.files = dt.files;
            renderThumbnails();
        }

        function renderThumbnails() {
            previewContainer.innerHTML = '';
            const count = dt.files.length;
            if (count === 0) {
                photoCountBar.style.display = 'none';
                return;
            }

            photoCountBar.style.display = 'flex';
            photoCountText.innerText = 'Đã chọn ' + count + ' hình ảnh';

            for (let i = 0; i < count; i++) {
                const file = dt.files[i];
                const wrap = document.createElement('div');
                wrap.className = 'preview-item-wrap';

                const img = document.createElement('img');
                img.src = URL.createObjectURL(file);
                img.alt = file.name;
                img.onload = () => URL.revokeObjectURL(img.src);

                const removeBtn = document.createElement('button');
                removeBtn.type = 'button';
                removeBtn.className = 'preview-remove-btn';
                removeBtn.innerHTML = '<i class="fa-solid fa-xmark"></i>';
                removeBtn.title = 'Xóa ảnh này';
                removeBtn.onclick = (e) => removePhoto(i, e);

                const label = document.createElement('div');
                label.className = 'preview-file-name';
                label.innerText = file.name;

                wrap.appendChild(img);
                wrap.appendChild(removeBtn);
                wrap.appendChild(label);
                previewContainer.appendChild(wrap);
            }
        }
    </script>
</body>
</html>
