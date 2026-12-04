<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ sơ cá nhân - ThueNhanh</title>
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
            --danger-border: #fecaca;
            --success-color: #16a34a;
            --success-bg: #f0fdf4;
            --success-border: #bbf7d0;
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
            gap: 36px;
            padding: 40px 0;
            min-height: 75vh;
            align-items: flex-start;
        }

        /* Sidebar */
        .customer-sidebar {
            width: 260px;
            flex-shrink: 0;
            position: sticky;
            top: 90px;
            align-self: flex-start;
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

        /* Content Area */
        .customer-content {
            flex: 1;
        }

        .content-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }

        .customer-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-lg);
            padding: 32px;
            box-shadow: var(--shadow-sm);
        }

        .section-title {
            font-size: 16px;
            font-weight: 700;
            color: var(--text-dark);
            margin: 0 0 20px 0;
            padding-bottom: 12px;
            border-bottom: 1px solid var(--border-color);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .section-title i {
            color: var(--text-muted);
            margin-right: 6px;
        }

        /* Form Grid & Inputs */
        .form-grid-2 {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 24px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .label-required {
            color: var(--danger-color);
        }

        .form-control-input {
            width: 100%;
            padding: 11px 16px;
            border: 1px solid var(--border-color);
            border-radius: var(--radius-md);
            outline: none;
            font-size: 14px;
            color: var(--text-dark);
            box-sizing: border-box;
            background: var(--white);
            transition: border-color 0.2s;
        }

        .form-control-input:focus {
            border-color: var(--primary-color);
        }

        .form-control-input.input-readonly {
            background: #f4f4f5;
            color: var(--text-muted);
            cursor: not-allowed;
        }

        .form-control-input.has-error {
            border-color: var(--danger-color);
            background: #fffafa;
        }

        .field-error {
            color: var(--danger-color);
            font-size: 12px;
            font-weight: 500;
            margin-top: 6px;
        }

        /* Buttons */
        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 11px 22px;
            border-radius: var(--radius-md);
            font-weight: 600;
            font-size: 14px;
            cursor: pointer;
            border: 1px solid transparent;
            text-decoration: none;
            transition: all 0.2s;
        }

        .btn-primary {
            background: var(--primary-color);
            color: var(--white);
        }

        .btn-primary:hover {
            background: var(--primary-hover);
        }

        .btn-outline {
            background: var(--white);
            border-color: var(--border-color);
            color: var(--text-dark);
        }

        .btn-outline:hover {
            background: #f4f4f5;
            border-color: #cbd5e1;
        }

        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
        }

        /* Upload Cards */
        .upload-card-wrapper {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 28px;
        }

        .upload-card {
            border: 1px dashed #cbd5e1;
            border-radius: var(--radius-lg);
            padding: 16px;
            text-align: center;
            background: #fafafa;
            position: relative;
        }

        .image-preview-container {
            width: 100%;
            height: 160px;
            border-radius: 8px;
            overflow: hidden;
            background: #f1f5f9;
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid var(--border-color);
        }

        /* Alert Boxes */
        .alert-box {
            padding: 14px 18px;
            border-radius: var(--radius-md);
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .alert-success {
            background: var(--success-bg);
            color: var(--success-color);
            border: 1px solid var(--success-border);
        }

        .alert-danger {
            background: var(--danger-bg);
            color: var(--danger-color);
            border: 1px solid var(--danger-border);
        }

        .empty-state-box {
            text-align: center;
            padding: 60px 20px;
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-lg);
        }

        @media (max-width: 900px) {
            .customer-layout { flex-direction: column; }
            .customer-sidebar { width: 100% !important; position: static !important; }
            .form-grid-2, .upload-card-wrapper { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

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
                    <a href="${pageContext.request.contextPath}/customer-profile" class="active">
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

                <!-- Alternative Flow A1: Empty State -->
                <c:if test="${emptyState}">
                    <div class="empty-state-box">
                        <i class="fa-solid fa-user-slash" style="font-size: 48px; color: #9ca3af; margin-bottom: 16px;"></i>
                        <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 8px;">Không tìm thấy thông tin hồ sơ</h3>
                        <p style="font-size: 14px; color: var(--text-muted); max-width: 420px; margin: 0 auto 24px auto;">
                            Hệ thống không tìm thấy hồ sơ cá nhân tương ứng với phiên làm việc hiện tại. Vui lòng đăng nhập lại hoặc liên hệ quản trị viên.
                        </p>
                        <a href="${pageContext.request.contextPath}/login" class="btn btn-primary">
                            <i class="fa-solid fa-arrow-right-to-bracket"></i> Đăng nhập lại
                        </a>
                    </div>
                </c:if>

                <c:if test="${!emptyState}">
                    <!-- Content Header: DUY NHẤT 1 NÚT LƯU THAY ĐỔI TẠI ĐÂY -->
                    <div class="content-header">
                        <div>
                            <h1 style="font-size: 24px; font-weight: 800; margin: 0 0 6px 0; color: var(--text-dark);">Hồ sơ cá nhân</h1>
                            <p style="font-size: 14px; color: var(--text-muted); margin: 0;">Xem và cập nhật thông tin cá nhân của bạn</p>
                        </div>
                        <button type="submit" form="profileForm" class="btn btn-primary" id="btnSubmitTop">
                            <i class="fa-solid fa-floppy-disk"></i> Lưu thay đổi
                        </button>
                    </div>

                    <!-- Flash messages -->
                    <c:if test="${not empty successMessage}">
                        <div class="alert-box alert-success">
                            <i class="fa-solid fa-circle-check" style="font-size: 16px;"></i>
                            <span><c:out value="${successMessage}" /></span>
                        </div>
                    </c:if>
                    <c:if test="${not empty errorMessage}">
                        <div class="alert-box alert-danger">
                            <i class="fa-solid fa-triangle-exclamation" style="font-size: 16px;"></i>
                            <span><c:out value="${errorMessage}" /></span>
                        </div>
                    </c:if>

                    <div class="customer-card">
                        <form id="profileForm" action="${pageContext.request.contextPath}/customer-profile" method="post">

                            <!-- SECTION 1: Thông tin tài khoản & Định danh -->
                            <div class="section-title">
                                <span><i class="fa-regular fa-user"></i> 1. Thông tin tài khoản & Định danh</span>
                            </div>

                            <div class="form-grid-2">
                                <div class="form-group">
                                    <label>Họ và tên <span class="label-required">*</span></label>
                                    <input type="text" name="fullName" value="<c:out value='${not empty user.fullName ? user.fullName : ""}'/>" class="form-control-input ${not empty errors.fullName ? 'has-error' : ''}" placeholder="Nhập họ và tên đầy đủ" required maxlength="100">
                                    <div class="field-error" id="error-fullName"><c:out value="${errors.fullName}"/></div>
                                </div>

                                <div class="form-group">
                                    <label>Số điện thoại <span class="label-required">*</span></label>
                                    <input type="tel" name="phone" value="<c:out value='${not empty user.phoneNumber ? user.phoneNumber : ""}'/>" class="form-control-input ${not empty errors.phone ? 'has-error' : ''}" placeholder="0xxxxxxxxx" required pattern="0[0-9]{9}">
                                    <div class="field-error" id="error-phone"><c:out value="${errors.phone}"/></div>
                                </div>

                                <div class="form-group">
                                    <label>Email đăng nhập</label>
                                    <input type="email" name="email" value="<c:out value='${user.email}'/>" readonly class="form-control-input input-readonly">
                                </div>

                                <div class="form-group">
                                    <label>Số CCCD / Hộ chiếu <span class="label-required">*</span></label>
                                    <input type="text" name="citizenId" value="<c:out value='${customerProfile.citizenId}'/>" class="form-control-input ${not empty errors.citizenId ? 'has-error' : ''}" placeholder="Nhập số CCCD (12 số) hoặc Hộ chiếu" required>
                                    <div class="field-error" id="error-citizenId"><c:out value="${errors.citizenId}"/></div>
                                </div>
                            </div>

                            <!-- SECTION 2: Đổi mật khẩu tài khoản -->
                            <div class="section-title" style="margin-top: 16px;">
                                <span><i class="fa-solid fa-lock"></i> 2. Đổi mật khẩu</span>
                            </div>

                            <div style="margin-bottom: 20px;">
                                <div class="form-group">
                                    <label>Mật khẩu hiện tại</label>
                                    <input type="password" name="currentPassword" placeholder="Nhập mật khẩu hiện tại nếu bạn muốn đổi mật khẩu" class="form-control-input ${not empty errors.currentPassword ? 'has-error' : ''}">
                                    <div class="field-error" id="error-currentPassword"><c:out value="${errors.currentPassword}"/></div>
                                </div>
                            </div>

                            <div class="form-grid-2">
                                <div class="form-group">
                                    <label>Mật khẩu mới</label>
                                    <input type="password" name="newPassword" placeholder="Mật khẩu mới ít nhất 6 ký tự" class="form-control-input ${not empty errors.newPassword ? 'has-error' : ''}">
                                    <div class="field-error" id="error-newPassword"><c:out value="${errors.newPassword}"/></div>
                                </div>
                                <div class="form-group">
                                    <label>Xác nhận mật khẩu mới</label>
                                    <input type="password" name="confirmPassword" placeholder="Nhập lại chính xác mật khẩu mới" class="form-control-input ${not empty errors.confirmPassword ? 'has-error' : ''}">
                                    <div class="field-error" id="error-confirmPassword"><c:out value="${errors.confirmPassword}"/></div>
                                </div>
                            </div>

                        </form>
                    </div>
                </c:if>

            </div>
        </div>
    </main>

    <!-- Footer -->
    <footer style="background: var(--white); border-top: 1px solid var(--border-color); padding: 40px 0 24px 0; margin-top: 60px;">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; font-size: 14px; color: var(--text-muted);">
                <div>
                    <strong>ThueNhanh.</strong> &copy; 2026 Hệ thống cho thuê xe tự lái thông minh.
                </div>
                <div>
                    <span>Điều khoản sử dụng</span> &bull; <span>Chính sách bảo mật</span> &bull; <span>Hotline: 1900 1234</span>
                </div>
            </div>
        </div>
    </footer>

    <!-- Client Validation and Image Preview Script -->
    <script src="${pageContext.request.contextPath}/js/customer-profile.js"></script>
</body>
</html>