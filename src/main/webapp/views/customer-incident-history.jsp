<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch sử sự cố - ThueNhanh</title>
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
            --text-sub: #94a3b8;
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
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }

        .page-title {
            font-size: 24px;
            font-weight: 700;
            margin: 0;
            color: var(--text-dark);
            letter-spacing: -0.4px;
        }

        .btn-new-report {
            background: #111111;
            color: #ffffff;
            padding: 10px 20px;
            font-size: 14px;
            font-weight: 600;
            border-radius: 10px;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.08);
        }

        .btn-new-report:hover {
            background: #27272a;
            transform: translateY(-1px);
        }

        /* Table Card Container */
        .table-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-xl);
            padding: 24px 32px;
            box-shadow: var(--shadow-sm);
        }

        .incident-table {
            width: 100%;
            border-collapse: collapse;
        }

        .incident-table th {
            text-align: left;
            padding: 14px 16px 16px 0;
            font-size: 13.5px;
            font-weight: 600;
            color: #64748b;
            border-bottom: 1px solid var(--border-light);
        }

        .incident-table th.th-action {
            text-align: right;
            padding-right: 0;
        }

        .incident-table td {
            padding: 20px 16px 20px 0;
            border-bottom: 1px solid var(--border-light);
            vertical-align: middle;
            font-size: 14px;
        }

        .incident-table td.td-action {
            text-align: right;
            padding-right: 0;
        }

        .incident-table tbody tr:last-child td {
            border-bottom: none;
        }

        .incident-table tbody tr:hover {
            background: #fcfcfd;
        }

        /* Cell Styling */
        .date-main {
            font-weight: 700;
            color: var(--text-dark);
            line-height: 1.3;
        }

        .date-sub {
            font-size: 12px;
            color: #71717a;
            margin-top: 3px;
        }

        .car-name-title {
            font-weight: 700;
            color: var(--text-dark);
            line-height: 1.3;
        }

        .car-booking-sub {
            font-size: 12px;
            color: #71717a;
            margin-top: 3px;
        }

        .type-label {
            color: #27272a;
            font-weight: 500;
        }

        .severity-label {
            color: #27272a;
            font-weight: 500;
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

        .badge-warning-invoice {
            background: #fef3c7;
            color: #b45309;
        }

        .badge-processing-manager {
            background: #dbeafe;
            color: #1d4ed8;
        }

        .badge-resolved-success {
            background: #dcfce7;
            color: #15803d;
        }

        .badge-rejected-danger {
            background: #fee2e2;
            color: #b91c1c;
        }

        /* Action Buttons */
        .btn-action-update {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: #ffffff;
            border: 1px solid #d4d4d8;
            color: var(--text-dark);
            padding: 6px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.2s;
            cursor: pointer;
        }

        .btn-action-update:hover {
            background: #f4f4f5;
            border-color: #a1a1aa;
        }

        .btn-action-waiting {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: transparent;
            border: none;
            color: #71717a;
            padding: 6px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
        }

        .btn-action-waiting:hover {
            background: #f4f4f5;
            color: var(--text-dark);
        }

        .btn-action-view {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            justify-content: center;
            background: #ffffff;
            border: 1px solid #e4e4e7;
            color: var(--text-dark);
            padding: 6px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
        }

        .btn-action-view:hover {
            background: #f4f4f5;
            border-color: #d4d4d8;
        }

        /* Success Alert */
        .alert-box {
            padding: 12px 18px;
            border-radius: var(--radius-md);
            margin-bottom: 20px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
            background: #f0fdf4;
            color: #16a34a;
            border: 1px solid #bbf7d0;
        }

        /* Empty state */
        .empty-history {
            text-align: center;
            padding: 56px 20px;
            color: var(--text-muted);
        }

        .empty-icon {
            font-size: 44px;
            color: #cbd5e1;
            margin-bottom: 14px;
        }

        /* Detail Modal */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(4px);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 1000;
            padding: 20px;
        }

        .modal-overlay.show {
            display: flex;
        }

        .modal-dialog {
            background: #ffffff;
            width: 100%;
            max-width: 680px;
            max-height: 90vh;
            border-radius: 18px;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.2), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
            display: flex;
            flex-direction: column;
            overflow: hidden;
            animation: modalFadeIn 0.2s ease-out;
        }

        @keyframes modalFadeIn {
            from { opacity: 0; transform: scale(0.96) translateY(8px); }
            to { opacity: 1; transform: scale(1) translateY(0); }
        }

        .modal-header {
            padding: 20px 24px;
            border-bottom: 1px solid var(--border-color);
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .modal-title {
            font-size: 18px;
            font-weight: 700;
            margin: 0;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .modal-close-btn {
            background: transparent;
            border: none;
            font-size: 20px;
            color: #94a3b8;
            cursor: pointer;
            padding: 4px;
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.15s;
        }

        .modal-close-btn:hover {
            color: #0f172a;
            background: #f1f5f9;
        }

        .modal-body {
            padding: 24px;
            overflow-y: auto;
            flex: 1;
        }

        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
            background: #f8fafc;
            padding: 16px 20px;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            margin-bottom: 20px;
        }

        .info-item-label {
            font-size: 12px;
            color: #64748b;
            font-weight: 500;
            margin-bottom: 3px;
        }

        .info-item-val {
            font-size: 14px;
            color: #0f172a;
            font-weight: 600;
        }

        .section-label {
            font-size: 13.5px;
            font-weight: 700;
            color: #334155;
            margin: 18px 0 8px 0;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .desc-content-box {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 14px 16px;
            font-size: 14px;
            line-height: 1.6;
            color: #334155;
            white-space: pre-wrap;
        }

        .photo-gallery {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(110px, 1fr));
            gap: 10px;
            margin-top: 8px;
        }

        .gallery-thumb {
            width: 100%;
            height: 90px;
            border-radius: 8px;
            object-fit: cover;
            border: 1px solid #e2e8f0;
            cursor: pointer;
            transition: transform 0.15s;
        }

        .gallery-thumb:hover {
            transform: scale(1.04);
            border-color: #3b82f6;
        }

        .manager-review-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 10px;
            padding: 14px 16px;
            margin-top: 10px;
        }

        .manager-review-title {
            font-size: 13px;
            font-weight: 700;
            color: #15803d;
            margin-bottom: 6px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .modal-footer {
            padding: 16px 24px;
            border-top: 1px solid var(--border-color);
            display: flex;
            justify-content: flex-end;
            gap: 12px;
            background: #fafafa;
        }

        @media (max-width: 900px) {
            .customer-layout { flex-direction: column; gap: 24px; }
            .customer-sidebar { width: 100%; }
            .table-card { padding: 16px; overflow-x: auto; }
            .incident-table { min-width: 700px; }
            .info-grid { grid-template-columns: 1fr; }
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
                    <a href="${pageContext.request.contextPath}/customer/rental-extension">
                        <i class="fa-solid fa-business-time" style="width: 20px;"></i> Gia hạn thuê xe
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-report">
                        <i class="fa-solid fa-triangle-exclamation" style="width: 20px;"></i> Báo cáo sự cố
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-history" class="active">
                        <i class="fa-solid fa-clipboard-list" style="width: 20px;"></i> Lịch sử sự cố
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-link">
                        <i class="fa-solid fa-right-from-bracket" style="width: 20px;"></i> Đăng xuất
                    </a>
                </div>
            </aside>

            <!-- Content Area -->
            <div class="customer-content">

                <!-- Header row with Title and Button -->
                <div class="page-header-row">
                    <h1 class="page-title">Lịch sử sự cố</h1>
                    <a href="${pageContext.request.contextPath}/customer/incident-report" class="btn-new-report">
                        <i class="fa-solid fa-plus"></i> Báo cáo mới
                    </a>
                </div>

                <c:if test="${not empty sessionScope.successMessage}">
                    <div class="alert-box">
                        <i class="fa-solid fa-circle-check"></i>
                        <span><c:out value="${sessionScope.successMessage}" /></span>
                    </div>
                    <c:remove var="successMessage" scope="session"/>
                </c:if>

                <div class="table-card">
                    <c:choose>
                        <c:when test="${not empty incidentCases}">
                            <jsp:useBean id="todayDate" class="java.util.Date" />
                            <fmt:formatDate var="todayFormatted" value="${todayDate}" pattern="yyyy-MM-dd" />

                            <div style="overflow-x: auto;">
                                <table class="incident-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 16%;">Ngày báo cáo</th>
                                            <th style="width: 23%;">Xe / Booking</th>
                                            <th style="width: 18%;">Loại sự cố</th>
                                            <th style="width: 15%;">Mức độ</th>
                                            <th style="width: 16%;">Trạng thái</th>
                                            <th class="th-action" style="width: 12%;">Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${incidentCases}" var="item">
                                            <fmt:formatDate var="itemDateFormatted" value="${item.incidentDateTime}" pattern="yyyy-MM-dd" />
                                            <fmt:formatDate var="itemFullDate" value="${item.incidentDateTime}" pattern="dd/MM/yyyy" />
                                            <fmt:formatDate var="itemTime" value="${item.incidentDateTime}" pattern="hh:mm a" />
                                            <fmt:formatDate var="itemTimeFull" value="${item.incidentDateTime}" pattern="dd/MM/yyyy HH:mm" />

                                            <c:set var="isNeedInvoice" value="${item.status == 'Pending' and item.resolutionType == 'SelfResolved' and (empty item.repairedPhotoUrl or empty item.invoicePhotoUrl)}" />
                                            <c:set var="isResolved" value="${item.status == 'ManagerApproved' or item.status == 'Settled'}" />

                                            <tr>
                                                <!-- Cột 1: Ngày báo cáo -->
                                                <td>
                                                    <div class="date-main">
                                                        <c:choose>
                                                            <c:when test="${itemDateFormatted == todayFormatted}">Hôm nay</c:when>
                                                            <c:otherwise><c:out value="${itemFullDate}" /></c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <div class="date-sub"><c:out value="${itemTime}" /></div>
                                                </td>

                                                <!-- Cột 2: Xe / Booking -->
                                                <td>
                                                    <div class="car-name-title">
                                                        <c:out value="${not empty item.carName ? item.carName : 'Xe thuê'}" />
                                                    </div>
                                                    <div class="car-booking-sub">
                                                        <c:out value="${not empty item.bookingCode ? item.bookingCode : 'BK-#'.concat(item.bookingId)}" />
                                                    </div>
                                                </td>

                                                <!-- Cột 3: Loại sự cố -->
                                                <td>
                                                    <div class="type-label">
                                                        <c:choose>
                                                            <c:when test="${item.incidentType == 'TirePuncture'}">Thủng lốp</c:when>
                                                            <c:when test="${item.incidentType == 'Collision'}">Va quẹt / Tai nạn</c:when>
                                                            <c:when test="${item.incidentType == 'MechanicalBreakdown'}">Hỏng hóc động cơ</c:when>
                                                            <c:when test="${item.incidentType == 'Scratch'}">Trầy xước sơn</c:when>
                                                            <c:when test="${item.incidentType == 'LostKey'}">Mất chìa khóa</c:when>
                                                            <c:when test="${item.incidentType == 'DeadBattery'}">Hết ắc quy</c:when>
                                                            <c:when test="${item.incidentType == 'GlassDamage'}">Nứt / Vỡ kính</c:when>
                                                            <c:otherwise><c:out value="${item.incidentType}" /></c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>

                                                <!-- Cột 4: Mức độ -->
                                                <td>
                                                    <div class="severity-label">
                                                        <c:choose>
                                                            <c:when test="${item.resolutionType == 'SelfResolved'}">Tự khắc phục</c:when>
                                                            <c:otherwise>Nghiêm trọng</c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>

                                                <!-- Cột 5: Trạng thái -->
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${isResolved}">
                                                            <span class="status-badge badge-resolved-success">Đã giải quyết</span>
                                                        </c:when>
                                                        <c:when test="${isNeedInvoice}">
                                                            <span class="status-badge badge-warning-invoice">Chờ cập nhật hóa đơn</span>
                                                        </c:when>
                                                        <c:when test="${item.status == 'Rejected'}">
                                                            <span class="status-badge badge-rejected-danger">Từ chối duyệt</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-badge badge-processing-manager">Manager đang xử lý</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>

                                                <!-- Cột 6: Thao tác -->
                                                <td class="td-action">
                                                    <c:choose>
                                                        <c:when test="${isNeedInvoice}">
                                                            <a href="${pageContext.request.contextPath}/customer/incident-resolve?caseId=${item.caseId}" class="btn-action-update">
                                                                Cập nhật ngay
                                                            </a>
                                                        </c:when>
                                                        <c:when test="${isResolved}">
                                                            <button type="button" class="btn-action-view" onclick="openDetailModal(${item.caseId})">
                                                                <i class="fa-regular fa-eye"></i> Xem
                                                            </button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <button type="button" class="btn-action-waiting" onclick="openDetailModal(${item.caseId})">
                                                                Chờ liên hệ
                                                            </button>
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
                            <div class="empty-history">
                                <i class="fa-regular fa-calendar-check empty-icon"></i>
                                <h3 style="font-size: 16px; font-weight: 600; margin: 0 0 8px 0; color: #334155;">Chưa có sự cố nào được ghi nhận</h3>
                                <p style="font-size: 14px; margin: 0 0 20px 0; color: #64748b;">Mọi sự cố hoặc va quẹt phát sinh trong chuyến đi sẽ được lưu trữ và theo dõi tại đây.</p>
                                <a href="${pageContext.request.contextPath}/customer/incident-report" class="btn-new-report">
                                    <i class="fa-solid fa-plus"></i> Báo cáo sự cố mới
                                </a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

            </div>

        </div>
    </main>

    <!-- Modal Chi Tiết Sự Cố -->
    <div id="incidentDetailModal" class="modal-overlay" onclick="handleOverlayClick(event)">
        <div class="modal-dialog">
            <div class="modal-header">
                <h3 class="modal-title">
                    <i class="fa-solid fa-file-lines" style="color: #64748b;"></i>
                    <span id="modalCaseCode">Chi tiết sự cố</span>
                </h3>
                <button type="button" class="modal-close-btn" onclick="closeDetailModal()">
                    <i class="fa-solid fa-xmark"></i>
                </button>
            </div>
            <div class="modal-body">
                <!-- Info Grid -->
                <div class="info-grid">
                    <div>
                        <div class="info-item-label">Mẫu xe & Biển số</div>
                        <div class="info-item-val" id="modalCarPlate">-</div>
                    </div>
                    <div>
                        <div class="info-item-label">Mã chuyến thuê</div>
                        <div class="info-item-val" id="modalBookingCode">-</div>
                    </div>
                    <div>
                        <div class="info-item-label">Thời gian báo cáo</div>
                        <div class="info-item-val" id="modalDateTime">-</div>
                    </div>
                    <div>
                        <div class="info-item-label">Trạng thái xử lý</div>
                        <div id="modalStatusBadge">-</div>
                    </div>
                </div>

                <!-- Description -->
                <div class="section-label">
                    <i class="fa-solid fa-align-left" style="color: #64748b;"></i> Mô tả sự cố từ khách hàng
                </div>
                <div class="desc-content-box" id="modalDescription">-</div>

                <!-- Scene Photos -->
                <div id="scenePhotosSection" style="margin-top: 18px; display: none;">
                    <div class="section-label">
                        <i class="fa-solid fa-camera" style="color: #64748b;"></i> Hình ảnh hiện trường
                    </div>
                    <div class="photo-gallery" id="modalPhotoGallery"></div>
                </div>

                <!-- Self resolution Proofs -->
                <div id="selfResolutionSection" style="margin-top: 18px; display: none;">
                    <div class="section-label">
                        <i class="fa-solid fa-wrench" style="color: #64748b;"></i> Minh chứng & Hóa đơn tự khắc phục
                    </div>
                    <div class="desc-content-box" id="modalResolutionNote" style="margin-bottom: 10px;"></div>
                    <div class="photo-gallery" id="modalProofGallery"></div>
                </div>

                <!-- Manager Note & Decision -->
                <div id="managerFeedbackSection" style="margin-top: 18px; display: none;">
                    <div class="manager-review-box">
                        <div class="manager-review-title">
                            <i class="fa-solid fa-user-shield"></i> Phản hồi từ Quản lý xe
                        </div>
                        <div id="modalManagerNote" style="font-size: 13.5px; color: #166534; line-height: 1.5;"></div>
                        <div id="modalApprovedCost" style="font-size: 13.5px; font-weight: 700; color: #15803d; margin-top: 6px;"></div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-action-update" style="border: 1px solid #cbd5e1;" onclick="closeDetailModal()">Đóng</button>
                <a id="modalUpdateBtn" href="#" class="btn-action-update" style="background: #111; color: #fff; border-color: #111; display: none;">
                    <i class="fa-solid fa-file-invoice-dollar" style="margin-right: 6px;"></i> Cập nhật hóa đơn
                </a>
            </div>
        </div>
    </div>

    <!-- Image Lightbox Modal -->
    <div id="lightboxOverlay" class="modal-overlay" style="z-index: 1100;" onclick="closeLightbox()">
        <div style="position: relative; max-width: 90vw; max-height: 90vh;">
            <img id="lightboxImg" src="" alt="Enlarged preview" style="max-width: 90vw; max-height: 90vh; border-radius: 10px; object-fit: contain; box-shadow: 0 10px 25px rgba(0,0,0,0.5);">
            <button type="button" class="modal-close-btn" style="position: absolute; top: -14px; right: -14px; background: #fff; width: 32px; height: 32px; border-radius: 50%; box-shadow: 0 2px 6px rgba(0,0,0,0.3);" onclick="closeLightbox()">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>
    </div>

    <!-- JavaScript Data store & Modal handler -->
    <script>
        const incidentData = {};

        <c:forEach items="${incidentCases}" var="item">
            incidentData['${item.caseId}'] = {
                caseId: ${item.caseId},
                carName: '<c:out value="${not empty item.carName ? item.carName : 'Xe thuê'}" />',
                licensePlate: '<c:out value="${not empty item.licensePlate ? item.licensePlate : 'Chưa biển'}" />',
                bookingCode: '<c:out value="${not empty item.bookingCode ? item.bookingCode : 'BK-#'.concat(item.bookingId)}" />',
                incidentType: '<c:out value="${item.incidentType}" />',
                resolutionType: '<c:out value="${item.resolutionType}" />',
                incidentDateTime: '<fmt:formatDate value="${item.incidentDateTime}" pattern="dd/MM/yyyy HH:mm" />',
                status: '<c:out value="${item.status}" />',
                description: `<c:out value="${item.description}" />`,
                managerNote: `<c:out value="${item.managerNote}" />`,
                approvedCost: '<c:out value="${item.approvedRepairCost}" />',
                repairedPhotoUrl: '<c:out value="${item.repairedPhotoUrl}" />',
                invoicePhotoUrl: '<c:out value="${item.invoicePhotoUrl}" />',
                resolutionNote: `<c:out value="${item.resolutionNote}" />`,
                images: [
                    <c:forEach items="${item.images}" var="img" varStatus="st">
                        {
                            url: '${pageContext.request.contextPath}/${img.photoUrl}',
                            desc: '<c:out value="${img.description}" />'
                        }<c:if test="${!st.last}">,</c:if>
                    </c:forEach>
                ]
            };
        </c:forEach>

        function openDetailModal(caseId) {
            const data = incidentData[caseId];
            if (!data) return;

            document.getElementById('modalCaseCode').innerText = '#CASE-' + data.caseId + ' - ' + data.carName;
            document.getElementById('modalCarPlate').innerText = data.carName + ' (' + data.licensePlate + ')';
            document.getElementById('modalBookingCode').innerText = data.bookingCode;
            document.getElementById('modalDateTime').innerText = data.incidentDateTime;
            document.getElementById('modalDescription').innerText = data.description || 'Không có mô tả chi tiết.';

            // Status badge
            const statusContainer = document.getElementById('modalStatusBadge');
            const isNeedInvoice = data.status === 'Pending' && data.resolutionType === 'SelfResolved' && (!data.repairedPhotoUrl || !data.invoicePhotoUrl);
            const isResolved = data.status === 'ManagerApproved' || data.status === 'Settled';

            if (isResolved) {
                statusContainer.innerHTML = '<span class="status-badge badge-resolved-success">Đã giải quyết</span>';
            } else if (isNeedInvoice) {
                statusContainer.innerHTML = '<span class="status-badge badge-warning-invoice">Chờ cập nhật hóa đơn</span>';
            } else if (data.status === 'Rejected') {
                statusContainer.innerHTML = '<span class="status-badge badge-rejected-danger">Từ chối duyệt</span>';
            } else {
                statusContainer.innerHTML = '<span class="status-badge badge-processing-manager">Manager đang xử lý</span>';
            }

            // Update button
            const updateBtn = document.getElementById('modalUpdateBtn');
            if (isNeedInvoice) {
                updateBtn.style.display = 'inline-flex';
                updateBtn.href = '${pageContext.request.contextPath}/customer/incident-resolve?caseId=' + data.caseId;
            } else {
                updateBtn.style.display = 'none';
            }

            // Photos gallery
            const photosSec = document.getElementById('scenePhotosSection');
            const gallery = document.getElementById('modalPhotoGallery');
            gallery.innerHTML = '';
            if (data.images && data.images.length > 0) {
                photosSec.style.display = 'block';
                data.images.forEach(img => {
                    const imgEl = document.createElement('img');
                    imgEl.src = img.url;
                    imgEl.className = 'gallery-thumb';
                    imgEl.alt = img.desc || 'Ảnh hiện trường';
                    imgEl.onclick = () => openLightbox(img.url);
                    gallery.appendChild(imgEl);
                });
            } else {
                photosSec.style.display = 'none';
            }

            // Self resolution proof
            const selfSec = document.getElementById('selfResolutionSection');
            const proofGallery = document.getElementById('modalProofGallery');
            proofGallery.innerHTML = '';
            if (data.resolutionType === 'SelfResolved' && (data.repairedPhotoUrl || data.invoicePhotoUrl || data.resolutionNote)) {
                selfSec.style.display = 'block';
                document.getElementById('modalResolutionNote').innerText = data.resolutionNote || 'Đã khắc phục.';
                if (data.repairedPhotoUrl) {
                    const rImg = document.createElement('img');
                    rImg.src = '${pageContext.request.contextPath}/' + data.repairedPhotoUrl;
                    rImg.className = 'gallery-thumb';
                    rImg.title = 'Ảnh xe sau khi sửa';
                    rImg.onclick = () => openLightbox(rImg.src);
                    proofGallery.appendChild(rImg);
                }
                if (data.invoicePhotoUrl) {
                    const iImg = document.createElement('img');
                    iImg.src = '${pageContext.request.contextPath}/' + data.invoicePhotoUrl;
                    iImg.className = 'gallery-thumb';
                    iImg.title = 'Hóa đơn sửa chữa';
                    iImg.onclick = () => openLightbox(iImg.src);
                    proofGallery.appendChild(iImg);
                }
            } else {
                selfSec.style.display = 'none';
            }

            // Manager review
            const mgrSec = document.getElementById('managerFeedbackSection');
            if (data.managerNote || (data.approvedCost && parseFloat(data.approvedCost) > 0)) {
                mgrSec.style.display = 'block';
                document.getElementById('modalManagerNote').innerText = data.managerNote ? 'Ghi chú: ' + data.managerNote : 'Quản lý đã ghi nhận hồ sơ sự cố.';
                if (data.approvedCost && parseFloat(data.approvedCost) > 0) {
                    document.getElementById('modalApprovedCost').innerText = 'Chi phí duyệt quyết toán: ' + new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(parseFloat(data.approvedCost));
                } else {
                    document.getElementById('modalApprovedCost').innerText = '';
                }
            } else {
                mgrSec.style.display = 'none';
            }

            document.getElementById('incidentDetailModal').classList.add('show');
        }

        function closeDetailModal() {
            document.getElementById('incidentDetailModal').classList.remove('show');
        }

        function handleOverlayClick(event) {
            if (event.target === document.getElementById('incidentDetailModal')) {
                closeDetailModal();
            }
        }

        function openLightbox(url) {
            document.getElementById('lightboxImg').src = url;
            document.getElementById('lightboxOverlay').classList.add('show');
        }

        function closeLightbox() {
            document.getElementById('lightboxOverlay').classList.remove('show');
        }

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closeLightbox();
                closeDetailModal();
            }
        });
    </script>
</body>
</html>
