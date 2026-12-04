<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Duyệt Sự cố #CASE-${damageCase.caseId} - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <c:set var="managerPage" value="incidents"/>
        <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

        <!-- Main Content -->
        <main class="main-content">
            <header class="topbar">
                <div class="page-title" style="margin:0; font-size: 20px;">Ghi nhận Sự cố</div>
                <div class="user-info">
                    <span><c:out value="${sessionScope.user.fullName}" /></span>
                    <div class="user-avatar" style="background:#dc2626;">M</div>
                </div>
            </header>

            <div class="content-wrapper">
                <!-- Alert message -->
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

                <c:choose>
                    <c:when test="${not empty damageCase}">
                        <div class="card" style="max-width: 820px; margin: 0 auto;">
                            <!-- Header card -->
                            <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--border); padding-bottom: 16px; margin-bottom: 20px;">
                                <div style="display: flex; align-items: center; gap: 14px;">
                                    <a href="${pageContext.request.contextPath}/manager/incidents?action=list" class="btn btn-outline btn-sm"
                                       style="padding: 6px 14px; border: 1px solid var(--border); border-radius: 6px; text-decoration: none; color: var(--text-main);">
                                        <i class="fa-solid fa-arrow-left"></i> Quay lại
                                    </a>
                                    <h2 style="margin: 0; font-size: 20px;">Hồ sơ Sự cố #CASE-<c:out value="${damageCase.caseId}" /></h2>
                                </div>
                                <div>
                                    <c:choose>
                                        <c:when test="${damageCase.status == 'Pending'}">
                                            <span class="badge badge-pending" style="font-size: 13px; padding: 6px 12px;"><i class="fa-solid fa-clock"></i> Chờ ghi nhận</span>
                                        </c:when>
                                        <c:when test="${damageCase.status == 'ManagerApproved'}">
                                            <span class="badge badge-approved" style="font-size: 13px; padding: 6px 12px;"><i class="fa-solid fa-circle-check"></i> Đã ghi nhận</span>
                                        </c:when>
                                        <c:when test="${damageCase.status == 'Settled'}">
                                            <span class="badge badge-settled" style="font-size: 13px; padding: 6px 12px;"><i class="fa-solid fa-receipt"></i> Đã quyết toán</span>
                                        </c:when>
                                        <c:when test="${damageCase.status == 'Rejected'}">
                                            <span class="badge badge-rejected" style="font-size: 13px; padding: 6px 12px;"><i class="fa-solid fa-ban"></i> Đã từ chối</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-rejected" style="font-size: 13px; padding: 6px 12px;"><c:out value="${damageCase.status}" /></span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>

                            <!-- Thông tin Đơn thuê & Chi tiết Sự cố cần duyệt -->
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 20px;">
                                <div style="background: #fafafa; padding: 16px; border-radius: 8px; border: 1px solid var(--border);">
                                    <h4 style="margin: 0 0 10px 0; border-bottom: 1px dashed var(--border); padding-bottom: 6px; color:#0f172a; font-size: 14px;">
                                        <i class="fa-solid fa-file-contract" style="color:#2563eb;"></i> Thông tin Đơn đặt &amp; Khách hàng
                                    </h4>
                                    <p style="margin: 0 0 6px 0; font-size: 13.5px;"><strong>Mã Booking:</strong>
                                        <span style="font-family: monospace; font-weight:700; color:#2563eb; font-size:14.5px;">
                                            <c:out value="${not empty booking.bookingCode ? booking.bookingCode : (not empty damageCase.bookingCode ? damageCase.bookingCode : 'BK-#'.concat(damageCase.bookingId))}" />
                                        </span>
                                    </p>
                                    <p style="margin: 0 0 6px 0; font-size: 13.5px;"><strong>Khách hàng:</strong>
                                        <c:out value="${not empty customer.fullName ? customer.fullName : 'Khách hàng'}" />
                                        <c:if test="${not empty customer.phoneNumber}">
                                            (<c:out value="${customer.phoneNumber}" />)
                                        </c:if>
                                    </p>
                                    <p style="margin: 0 0 6px 0; font-size: 13.5px;"><strong>Phương tiện:</strong>
                                        <strong><c:out value="${not empty vehicle.vehicleName ? vehicle.vehicleName : (not empty vehicle.modelName ? vehicle.modelName : 'Xe hợp đồng')}" /></strong>
                                        <c:if test="${not empty vehicle.licensePlate}">
                                            - <span class="badge" style="background:#e0f2fe; color:#0369a1; font-weight:700;"><c:out value="${vehicle.licensePlate}" /></span>
                                        </c:if>
                                    </p>
                                    <p style="margin: 0; font-size: 13.5px;"><strong>Thời điểm ghi nhận:</strong>
                                        <fmt:formatDate value="${damageCase.incidentDateTime}" pattern="dd/MM/yyyy HH:mm" />
                                    </p>
                                </div>

                                <div style="background: #fafafa; padding: 16px; border-radius: 8px; border: 1px solid var(--border);">
                                    <h4 style="margin: 0 0 10px 0; border-bottom: 1px dashed var(--border); padding-bottom: 6px; color:#0f172a; font-size: 14px;">
                                        <i class="fa-solid fa-triangle-exclamation" style="color:#dc2626;"></i> Nội dung Sự cố
                                    </h4>
                                    <p style="margin: 0 0 10px 0; font-size: 13.5px;"><strong>Loại sự cố:</strong>
                                        <span class="badge" style="background:#fee2e2; color:#dc2626; font-weight:700; font-size:12.5px;">
                                            <c:choose>
                                                <c:when test="${damageCase.incidentType == 'Scratch'}">Trầy xước thân vỏ / Sơn (Scratch)</c:when>
                                                <c:when test="${damageCase.incidentType == 'Collision'}">Va chạm / Móp méo thân xe (Collision)</c:when>
                                                <c:when test="${damageCase.incidentType == 'TirePuncture'}">Tổn thất lốp xe / Mâm (TirePuncture)</c:when>
                                                <c:when test="${damageCase.incidentType == 'MechanicalBreakdown'}">Hỏng hóc động cơ / Cơ khí (MechanicalBreakdown)</c:when>
                                                <c:when test="${damageCase.incidentType == 'LostKey'}">Mất chìa khóa thông minh (LostKey)</c:when>
                                                <c:when test="${damageCase.incidentType == 'Other'}">Tổn thất khác (Other)</c:when>
                                                <c:otherwise><c:out value="${damageCase.incidentType}" /></c:otherwise>
                                            </c:choose>
                                        </span>
                                    </p>
                                    <p style="margin: 0; font-size: 13.5px; line-height: 1.5;"><strong>Mô tả tổn thất:</strong>
                                        <span style="color: #0f172a; font-weight: 600;">
                                            <c:out value="${not empty damageCase.description ? damageCase.description : 'Không có mô tả chi tiết.'}" />
                                        </span>
                                    </p>
                                </div>
                            </div>

                            <!-- Hình ảnh Sự cố & Tổn thất -->
                            <div style="margin-bottom: 22px; background: #fff; border: 1px solid var(--border); border-radius: 8px; padding: 16px;">
                                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px;">
                                    <h4 style="margin: 0; font-size: 15px; color: #0f172a; display: flex; align-items: center; gap: 8px;">
                                        <i class="fa-solid fa-camera" style="color:#dc2626;"></i> Hình ảnh Sự cố &amp; Tổn thất đính kèm
                                    </h4>
                                    <span class="badge" style="background:#fee2e2; color:#dc2626; font-size:12px; font-weight:700;">
                                        ${fn:length(incidentImages)} ảnh
                                    </span>
                                </div>
                                <c:choose>
                                    <c:when test="${not empty incidentImages}">
                                        <div class="photo-grid">
                                            <c:forEach items="${incidentImages}" var="img" varStatus="st">
                                                <c:set var="fullUrl" value="" />
                                                <c:choose>
                                                    <c:when test="${fn:startsWith(img.photoUrl, 'http://') or fn:startsWith(img.photoUrl, 'https://')}">
                                                        <c:set var="fullUrl" value="${img.photoUrl}" />
                                                    </c:when>
                                                    <c:when test="${fn:startsWith(img.photoUrl, '/')}">
                                                        <c:set var="fullUrl" value="${pageContext.request.contextPath}${img.photoUrl}" />
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:set var="fullUrl" value="${pageContext.request.contextPath}/${img.photoUrl}" />
                                                    </c:otherwise>
                                                </c:choose>
                                                <c:set var="incDesc" value="${not empty img.description ? img.description : 'Ảnh chụp vết tổn thất thực tế'}" />
                                                <div class="photo-card incident" onclick="openLightbox('${fullUrl}', 'Ảnh Sự cố #${st.index + 1}', '${incDesc}')">
                                                    <div class="photo-img-wrap">
                                                        <img src="${fullUrl}" alt="${img.description}" onerror="this.onerror=null; this.src='https://placehold.co/400x300?text=Hinh+anh+su+co';">
                                                        <span class="photo-badge-type incident">Tổn thất #${st.index + 1}</span>
                                                        <div class="photo-zoom-icon"><i class="fa-solid fa-magnifying-glass-plus"></i></div>
                                                    </div>
                                                    <div class="photo-caption">
                                                        <div class="photo-angle"><i class="fa-solid fa-car-burst" style="color:#dc2626;"></i> Vết tổn thất</div>
                                                        <div class="photo-desc"><c:out value="${not empty img.description ? img.description : 'Ảnh chụp hiện trường sự cố'}" /></div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div style="background: #fafafa; border: 1px dashed var(--border); border-radius: 8px; padding: 18px; text-align: center; color: var(--text-muted); font-size: 13px;">
                                            <i class="fa-regular fa-image" style="font-size: 20px; margin-bottom: 6px; display: block; color: #94a3b8;"></i>
                                            Chưa có ảnh sự cố đính kèm.
                                        </div>
                                    </c:otherwise>
                                </c:choose>

                                <!-- Minh chứng khách tự khắc phục (chỉ hiện khi khách gửi ảnh sửa chữa / hóa đơn) -->
                                <c:if test="${not empty damageCase.repairedPhotoUrl or not empty damageCase.invoicePhotoUrl}">
                                    <div style="margin-top: 16px; padding-top: 14px; border-top: 1px dashed var(--border);">
                                        <div style="font-size: 13.5px; font-weight: 700; color: #1e40af; margin-bottom: 10px;">
                                            <i class="fa-solid fa-wrench"></i> Minh chứng khắc phục đính kèm:
                                        </div>
                                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px;">
                                            <c:if test="${not empty damageCase.repairedPhotoUrl}">
                                                <c:set var="fullRepairedUrl" value="${pageContext.request.contextPath}/${damageCase.repairedPhotoUrl}" />
                                                <div class="photo-card" style="border: 1px solid #cbd5e1; border-radius: 8px; overflow: hidden; cursor: pointer;"
                                                     onclick="openLightbox('${fullRepairedUrl}', 'Ảnh sau khi khắc phục', 'Minh chứng xe đã được sửa chữa')">
                                                    <div class="photo-img-wrap" style="height: 150px;">
                                                        <img src="${fullRepairedUrl}" alt="Ảnh sau sửa chữa" style="width:100%; height:100%; object-fit:cover;">
                                                        <span class="photo-badge-type" style="background:#16a34a; color:#fff;">Ảnh sau sửa</span>
                                                    </div>
                                                </div>
                                            </c:if>
                                            <c:if test="${not empty damageCase.invoicePhotoUrl}">
                                                <c:set var="fullInvoiceUrl" value="${pageContext.request.contextPath}/${damageCase.invoicePhotoUrl}" />
                                                <div class="photo-card" style="border: 1px solid #cbd5e1; border-radius: 8px; overflow: hidden; cursor: pointer;"
                                                     onclick="openLightbox('${fullInvoiceUrl}', 'Hóa đơn sửa chữa', 'Hóa đơn chi phí sửa chữa')">
                                                    <div class="photo-img-wrap" style="height: 150px;">
                                                        <img src="${fullInvoiceUrl}" alt="Ảnh hóa đơn" style="width:100%; height:100%; object-fit:cover;">
                                                        <span class="photo-badge-type" style="background:#2563eb; color:#fff;">Hóa đơn</span>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </div>
                                    </div>
                                </c:if>
                            </div>

                            <!-- FORM DUYỆT & GHI NHẬN SỰ CỐ CHO MANAGER (KHÔNG CÓ CHI PHÍ) -->
                            <c:if test="${damageCase.status == 'Pending' || damageCase.status == 'ManagerApproved'}">
                                <c:choose>
                                    <c:when test="${sessionScope.user.roleId == 2 || sessionScope.user.roleId == 1}">
                                        <form action="${pageContext.request.contextPath}/manager/incidents" method="post"
                                              style="border: 1.5px solid #cbd5e1; border-radius: 10px; padding: 20px; background: #f8fafc;">
                                            <input type="hidden" name="action" value="review_decision">
                                            <input type="hidden" name="caseId" value="${damageCase.caseId}">

                                            <h3 style="margin: 0 0 16px 0; font-size: 16px; color: #0f172a; display: flex; align-items: center; gap: 8px;">
                                                <i class="fa-solid fa-clipboard-check" style="color: #2563eb;"></i> Ghi nhận Sự cố (Manager Review)
                                            </h3>

                                            <div style="margin-bottom: 16px;">
                                                <label style="display: block; font-weight: 600; margin-bottom: 6px; font-size: 13.5px; color: #1e293b;">
                                                    Quyết định của Quản lý *
                                                </label>
                                                <select name="newStatus" id="reviewStatusSelect" class="form-control"
                                                        style="width: 100%; border: 1px solid var(--border); border-radius: 6px; padding: 10px; background: white; font-size: 14px; font-weight: 600;">
                                                    <option value="ManagerApproved" selected>Ghi nhận sự cố</option>
                                                </select>
                                            </div>

                                            <div style="margin-bottom: 18px;">
                                                <label style="display: block; font-weight: 600; margin-bottom: 6px; font-size: 13.5px; color: #1e293b;">
                                                    Ghi chú của Quản lý (Tùy chọn):
                                                </label>
                                                <textarea name="managerNote" rows="2" class="form-control"
                                                          style="width: 100%; border: 1px solid var(--border); border-radius: 6px; padding: 10px; font-size: 13.5px; background: #fff;"
                                                          placeholder="Nhập ghi chú ghi nhận sự cố (nếu có)..."><c:out value="${damageCase.managerNote}" /></textarea>
                                            </div>

                                            <div style="text-align: right; display: flex; justify-content: flex-end; gap: 12px;">
                                                <a href="${pageContext.request.contextPath}/manager/incidents?action=list" class="btn btn-outline"
                                                   style="padding: 10px 18px; border: 1px solid var(--border); border-radius: 6px; text-decoration: none; color: var(--text-main); background: #fff;">
                                                    Hủy bỏ
                                                </a>
                                                <button type="submit" class="btn btn-primary"
                                                        style="padding: 10px 24px; background: #111; color: #fff; border: none; border-radius: 6px; font-weight: 600; cursor: pointer;">
                                                    <i class="fa-solid fa-clipboard-check"></i> Ghi nhận sự cố
                                                </button>
                                            </div>
                                        </form>
                                    </c:when>
                                    <c:otherwise>
                                        <div style="border: 1px solid #fde68a; background: #fffbeb; border-radius: 8px; padding: 16px; color: #92400e; font-size: 13.5px;">
                                            <i class="fa-solid fa-triangle-exclamation"></i> Chỉ tài khoản <strong>Quản lý (Manager)</strong> mới có thẩm quyền ghi nhận sự cố.
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </c:if>

                            <c:if test="${damageCase.status != 'Pending' && damageCase.status != 'ManagerApproved'}">
                                <div style="border: 1px solid var(--border); border-radius: 8px; padding: 16px; background: #fafafa; color: #475569; font-size: 13.5px;">
                                    Hồ sơ đã ở trạng thái <strong><c:out value="${damageCase.status}" /></strong> và đã hoàn tất xử lý.
                                    <c:if test="${not empty damageCase.managerNote}">
                                        <div style="margin-top: 6px;"><strong>Ghi chú Quản lý:</strong> <c:out value="${damageCase.managerNote}" /></div>
                                    </c:if>
                                </div>
                            </c:if>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="card" style="max-width: 600px; margin: 40px auto; text-align: center; padding: 40px 20px;">
                            <i class="fa-solid fa-circle-exclamation" style="font-size: 40px; color: #eab308; margin-bottom: 16px;"></i>
                            <h3 style="margin: 0 0 10px 0;">Không tìm thấy hồ sơ sự cố</h3>
                            <p style="color: var(--text-muted); margin-bottom: 24px;">Hồ sơ này không tồn tại trong hệ thống hoặc đã được xử lý xong.</p>
                            <a href="${pageContext.request.contextPath}/manager/incidents?action=list" class="btn btn-primary"
                               style="background: #111; color: #fff; padding: 10px 20px; border-radius: 6px; text-decoration: none; font-weight: 600;">
                                Quay lại
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>
    </div>

    <!-- Lightbox Modal for Fullscreen Image Preview -->
    <div id="imageLightbox" class="image-lightbox" onclick="closeLightbox(event)">
        <div class="lightbox-container" onclick="event.stopPropagation()">
            <div class="lightbox-header">
                <div class="lightbox-title" id="lightboxTitle">
                    <i class="fa-solid fa-image"></i> Chi tiết hình ảnh
                </div>
                <button type="button" class="lightbox-close" onclick="closeLightbox()" title="Đóng (Esc)">&times;</button>
            </div>
            <div class="lightbox-body">
                <img id="lightboxImg" src="" alt="Full preview">
            </div>
            <div class="lightbox-footer" id="lightboxCaption">
                Chú thích ảnh
            </div>
        </div>
    </div>

    <script>
        function openLightbox(src, title, caption) {
            var modal = document.getElementById('imageLightbox');
            var img = document.getElementById('lightboxImg');
            var titleEl = document.getElementById('lightboxTitle');
            var capEl = document.getElementById('lightboxCaption');

            img.src = src;
            titleEl.innerHTML = '<i class="fa-solid fa-image"></i> ' + (title || 'Chi tiết hình ảnh');
            capEl.textContent = caption || 'Không có mô tả chi tiết';

            modal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }

        function closeLightbox(event) {
            if (event && event.target && event.target.closest('.lightbox-container') && !event.target.classList.contains('lightbox-close')) {
                return;
            }
            var modal = document.getElementById('imageLightbox');
            modal.classList.remove('active');
            document.body.style.overflow = 'auto';
            var img = document.getElementById('lightboxImg');
            if (img) {
                img.src = '';
            }
        }

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closeLightbox();
            }
        });
    </script>
</body>
</html>
