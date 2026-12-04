<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cập nhật khắc phục sự cố - ThueNhanh</title>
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
            --success-color: #16a34a;
            --success-bg: #f0fdf4;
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

        .incident-meta {
            font-size: 14px;
            color: var(--text-muted);
            margin: 0;
            display: flex;
            gap: 12px;
            align-items: center;
        }

        /* Notice Banner */
        .notice-banner {
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            border-radius: var(--radius-md);
            padding: 14px 18px;
            margin-bottom: 28px;
            display: flex;
            align-items: flex-start;
            gap: 12px;
            color: #1e40af;
            font-size: 13.5px;
            line-height: 1.5;
        }

        .notice-banner i {
            font-size: 18px;
            margin-top: 2px;
            color: #2563eb;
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

        .form-textarea {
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

        .form-textarea:focus {
            border-color: var(--primary-color);
        }

        /* Upload Dual Grid */
        .upload-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 28px;
        }

        .upload-card {
            border: 1px dashed #cbd5e1;
            border-radius: var(--radius-md);
            padding: 24px 20px;
            background: #f8fafc;
            text-align: center;
            cursor: pointer;
            transition: all 0.2s;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            position: relative;
            min-height: 190px;
        }

        .upload-card:hover {
            border-color: var(--primary-color);
            background: #f1f5f9;
        }

        .upload-card-icon {
            font-size: 28px;
            color: #64748b;
            margin-bottom: 8px;
        }

        .upload-card-title {
            font-weight: 600;
            font-size: 14px;
            color: #1e293b;
            margin-bottom: 4px;
        }

        .upload-card-hint {
            font-size: 12px;
            color: #64748b;
            line-height: 1.4;
            max-width: 240px;
        }

        .preview-box {
            margin-top: 10px;
            width: 100%;
            display: none;
        }

        .preview-box img {
            max-width: 100%;
            max-height: 140px;
            border-radius: 6px;
            border: 1px solid var(--border-color);
            object-fit: cover;
        }

        .existing-photo-badge {
            margin-top: 8px;
            font-size: 12px;
            color: #16a34a;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        /* Form Actions */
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

        .btn-back {
            color: var(--text-dark);
            background: #fff;
            border: 1px solid var(--border-color);
            padding: 11px 22px;
            font-size: 14px;
            font-weight: 500;
            border-radius: var(--radius-md);
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .btn-back:hover {
            background: #f4f4f5;
        }

        @media (max-width: 900px) {
            .customer-layout { flex-direction: column; }
            .customer-sidebar { width: 100%; }
            .upload-grid { grid-template-columns: 1fr; }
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
                <div class="card-incident">
                    <div class="incident-header">
                        <h1 class="incident-title">Cập nhật kết quả tự khắc phục sự cố</h1>
                        <div class="incident-meta">
                            <span><i class="fa-solid fa-hashtag"></i> Hồ sơ #CASE-<strong><c:out value="${damageCase.caseId}" /></strong></span>
                            <span>•</span>
                            <span><i class="fa-solid fa-file-contract"></i> Booking: <strong><c:out value="${not empty damageCase.bookingCode ? damageCase.bookingCode : 'BK-#'.concat(damageCase.bookingId)}" /></strong></span>
                            <c:if test="${not empty damageCase.carName}">
                                <span>•</span>
                                <span><i class="fa-solid fa-car"></i> <c:out value="${damageCase.carName}" /> (<c:out value="${not empty damageCase.licensePlate ? damageCase.licensePlate : 'Xe thuê'}" />)</span>
                            </c:if>
                        </div>
                    </div>

                    <!-- Notice banner -->
                    <div class="notice-banner">
                        <i class="fa-solid fa-circle-info"></i>
                        <div>
                            Bạn đã chọn phương án <strong>Tự khắc phục</strong>. Vui lòng cung cấp mô tả kết quả sửa chữa, hình ảnh nghiệm thu xe sau khi sửa và hình ảnh hóa đơn / biên lai thanh toán từ gara để Manager kiểm tra và đối soát hoàn cọc.
                        </div>
                    </div>

                    <!-- Resolve Form -->
                    <form action="${pageContext.request.contextPath}/customer/incident-resolve" method="POST" enctype="multipart/form-data" accept-charset="UTF-8">
                        <input type="hidden" name="caseId" value="${damageCase.caseId}">

                        <!-- Resolution Note -->
                        <div class="form-group">
                            <label class="form-label" for="resolutionNote">Mô tả kết quả & cách xử lý <span style="color:#dc2626;">*</span></label>
                            <textarea id="resolutionNote" name="resolutionNote" rows="3" class="form-textarea" required
                                placeholder="VD: Đã ghé gara ABC vá lốp và cân mâm, xe đã vận hành bình thường; hoặc Đã thay bóng đèn..."><c:out value="${damageCase.resolutionNote}" /></textarea>
                        </div>

                        <!-- 2 Upload Cards: Repaired Photo & Invoice Photo -->
                        <div class="upload-grid">

                            <!-- Card 1: Repaired Photo -->
                            <div>
                                <label class="form-label">Hình ảnh sau khi sửa chữa <span style="color:#dc2626;">*</span></label>
                                <div class="upload-card" onclick="document.getElementById('repairedPhotoInput').click()">
                                    <i class="fa-solid fa-wrench upload-card-icon"></i>
                                    <div class="upload-card-title">Tải ảnh xe sau khi khắc phục</div>
                                    <div class="upload-card-hint">Chụp rõ chi tiết đã được sửa chữa/thay thế để chứng minh xe đã bình thường.</div>
                                    <input type="file" id="repairedPhotoInput" name="repairedPhoto" accept="image/*" style="display:none;" onchange="previewSingleFile(this, 'repairedPreview', 'repairedImg')">
                                    <div class="preview-box" id="repairedPreview">
                                        <img id="repairedImg" src="" alt="Ảnh sau sửa">
                                        <div style="margin-top: 8px;">
                                            <button type="button" class="btn-clear-photos" onclick="clearSingleFile('repairedPhotoInput', 'repairedPreview', 'repairedImg', event)" style="color:#dc2626; background:#fee2e2; border-radius:4px; padding:4px 10px; font-size:12px; font-weight:600; border:none; cursor:pointer;">
                                                <i class="fa-solid fa-xmark"></i> Xóa ảnh để chọn lại
                                            </button>
                                        </div>
                                    </div>
                                    <c:if test="${not empty damageCase.repairedPhotoUrl}">
                                        <div class="existing-photo-badge">
                                            <i class="fa-solid fa-circle-check"></i> Đã tải lên ảnh sau sửa
                                        </div>
                                    </c:if>
                                </div>
                            </div>

                            <!-- Card 2: Invoice / Receipt Photo -->
                            <div>
                                <label class="form-label">Hóa đơn / Biên lai thanh toán (Garage) <span style="color:#dc2626;">*</span></label>
                                <div class="upload-card" onclick="document.getElementById('invoicePhotoInput').click()">
                                    <i class="fa-solid fa-receipt upload-card-icon"></i>
                                    <div class="upload-card-title">Tải ảnh hóa đơn / phiếu thu</div>
                                    <div class="upload-card-hint">Hóa đơn ghi rõ tên gara, ngày tháng, nội dung sửa chữa và số tiền đã chi trả.</div>
                                    <input type="file" id="invoicePhotoInput" name="invoicePhoto" accept="image/*" style="display:none;" onchange="previewSingleFile(this, 'invoicePreview', 'invoiceImg')">
                                    <div class="preview-box" id="invoicePreview">
                                        <img id="invoiceImg" src="" alt="Ảnh hóa đơn">
                                        <div style="margin-top: 8px;">
                                            <button type="button" class="btn-clear-photos" onclick="clearSingleFile('invoicePhotoInput', 'invoicePreview', 'invoiceImg', event)" style="color:#dc2626; background:#fee2e2; border-radius:4px; padding:4px 10px; font-size:12px; font-weight:600; border:none; cursor:pointer;">
                                                <i class="fa-solid fa-xmark"></i> Xóa ảnh để chọn lại
                                            </button>
                                        </div>
                                    </div>
                                    <c:if test="${not empty damageCase.invoicePhotoUrl}">
                                        <div class="existing-photo-badge">
                                            <i class="fa-solid fa-circle-check"></i> Đã tải lên hóa đơn chi phí
                                        </div>
                                    </c:if>
                                </div>
                            </div>

                        </div>

                        <!-- Form Actions -->
                        <div class="form-actions">
                            <a href="${pageContext.request.contextPath}/customer/incident-history" class="btn-back">
                                <i class="fa-solid fa-arrow-left"></i> Quay lại danh sách sự cố
                            </a>
                            <button type="submit" class="btn-submit">
                                <i class="fa-solid fa-circle-check"></i> Xác nhận hoàn tất sửa chữa
                            </button>
                        </div>

                    </form>
                </div>
            </div>

        </div>
    </main>

    <script>
        function previewSingleFile(input, boxId, imgId) {
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const img = document.getElementById(imgId);
                    img.src = e.target.result;
                    document.getElementById(boxId).style.display = 'block';
                }
                reader.readAsDataURL(input.files[0]);
            }
        }

        function clearSingleFile(inputId, boxId, imgId, event) {
            if (event) {
                event.stopPropagation();
                event.preventDefault();
            }
            const input = document.getElementById(inputId);
            input.value = '';
            document.getElementById(imgId).src = '';
            document.getElementById(boxId).style.display = 'none';
        }
    </script>
</body>
</html>
