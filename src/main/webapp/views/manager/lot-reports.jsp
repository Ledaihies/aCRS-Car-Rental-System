<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo xe lưu bãi & Nghiệm thu - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .filter-form { display: flex; gap: 10px; margin-bottom: 20px; align-items: center; background: #fff; padding: 16px; border-radius: 8px; border: 1px solid #e5e7eb; }
        .filter-form input[type="date"] { padding: 8px 12px; border: 1px solid #d1d5db; border-radius: 6px; font-family: inherit; font-size: 14px; }
        .btn-filter { padding: 8px 16px; background: #0f172a; color: white; border: none; border-radius: 6px; cursor: pointer; font-weight: 600; }
        .btn-filter:hover { background: #1e293b; }
        .report-card { background: white; border-radius: 12px; border: 1px solid #e5e7eb; margin-bottom: 16px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .report-header { display: flex; justify-content: space-between; align-items: flex-start; border-bottom: 1px solid #f3f4f6; padding-bottom: 14px; margin-bottom: 14px; }
        .report-images { display: flex; gap: 10px; overflow-x: auto; margin-top: 14px; padding-bottom: 4px; }
        .report-images img { width: 130px; height: 95px; object-fit: cover; border-radius: 8px; border: 1px solid #e5e7eb; cursor: pointer; transition: transform 0.2s; }
        .report-images img:hover { transform: scale(1.03); }
        
        /* Status Badges */
        .badge-maint { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 9999px; background: #fee2e2; color: #991b1b; font-size: 12px; font-weight: 700; border: 1px solid #fecaca; }
        .badge-ready { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 9999px; background: #dcfce7; color: #166534; font-size: 12px; font-weight: 700; border: 1px solid #bbf7d0; }
        
        /* Approve Button */
        .btn-approve { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; border-radius: 8px; background: #16a34a; color: white; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s; box-shadow: 0 2px 4px rgba(22,163,74,0.2); }
        .btn-approve:hover { background: #15803d; transform: translateY(-1px); }
        
        /* Pending Maintenance Banner */
        .pending-box { background: linear-gradient(to right, #fff1f2, #fff); border: 1px solid #fecdd3; border-radius: 12px; padding: 18px 20px; margin-bottom: 22px; box-shadow: 0 2px 6px rgba(225,29,72,0.06); }
        .pending-title { display: flex; align-items: center; justify-content: space-between; font-size: 15px; font-weight: 800; color: #9f1239; margin-bottom: 12px; }
        .pending-table { width: 100%; border-collapse: collapse; font-size: 13px; background: white; border-radius: 8px; overflow: hidden; border: 1px solid #fecdd3; }
        .pending-table th { background: #ffe4e6; color: #881337; text-align: left; padding: 10px 12px; font-weight: 700; }
        .pending-table td { padding: 10px 12px; border-top: 1px solid #fecdd3; color: #374151; vertical-align: middle; }
        
        /* Modal Styles */
        .modal-overlay { position: fixed; inset: 0; background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(2px); z-index: 9999; display: none; align-items: center; justify-content: center; }
        .modal-box { background: white; width: 100%; max-width: 520px; border-radius: 16px; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04); overflow: hidden; }
        .modal-header { padding: 18px 24px; border-bottom: 1px solid #e5e7eb; display: flex; align-items: center; justify-content: space-between; background: #f8fafc; }
        .modal-body { padding: 22px 24px; font-size: 13px; }
        .modal-footer { padding: 16px 24px; border-top: 1px solid #e5e7eb; background: #f8fafc; display: flex; justify-content: flex-end; gap: 10px; }
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <c:set var="managerPage" value="lot-reports"/>
        <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

        <!-- Main Content -->
        <main class="main-content">
            <header class="topbar">
                <div>
                    <div class="page-title" style="margin:0; font-size: 20px; font-weight: 800; color: #0f172a;">Báo cáo Kiểm tra & Chăm sóc xe lưu bãi</div>
                    <div style="font-size: 12px; color: #64748b; margin-top: 2px;">Theo dõi nhật ký nổ máy sạc bình, đo áp suất lốp và nghiệm thu kỹ thuật mở xe sẵn sàng phục vụ</div>
                </div>
                <div class="user-info">
                    <span><c:out value="${sessionScope.user.fullName}" /> (Manager)</span>
                    <div class="user-avatar" style="background:#0f172a;">${fn:substring(sessionScope.user.fullName, 0, 1)}</div>
                </div>
            </header>

            <div class="content-body" style="padding: 24px;">
                
                <!-- Flash Messages -->
                <c:if test="${not empty sessionScope.successMessage}">
                    <div style="padding: 14px 18px; background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; border-radius: 10px; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; font-size: 13px; font-weight: 600;">
                        <i class="fa-solid fa-circle-check" style="font-size: 18px; color: #059669;"></i>
                        <span>${sessionScope.successMessage}</span>
                    </div>
                    <c:remove var="successMessage" scope="session"/>
                </c:if>

                <c:if test="${not empty sessionScope.errorMessage}">
                    <div style="padding: 14px 18px; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; border-radius: 10px; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; font-size: 13px; font-weight: 600;">
                        <i class="fa-solid fa-triangle-exclamation" style="font-size: 18px; color: #dc2626;"></i>
                        <span>${sessionScope.errorMessage}</span>
                    </div>
                    <c:remove var="errorMessage" scope="session"/>
                </c:if>

                <!-- SECTION 1: XE CHỜ NGHIỆM THU BẢO DƯỠNG (Đang bảo dưỡng do chết bình/hư hỏng) -->
                <c:if test="${not empty pendingMaintenances}">
                    <div class="pending-box">
                        <div class="pending-title">
                            <span style="display: flex; align-items: center; gap: 8px;">
                                <i class="fa-solid fa-triangle-exclamation" style="color: #e11d48; font-size: 18px;"></i>
                                Danh sách xe đang bảo dưỡng kỹ thuật (Theo dõi tiến độ)
                            </span>
                            <span style="background: #e11d48; color: white; padding: 2px 10px; border-radius: 9999px; font-size: 12px;">
                                ${fn:length(pendingMaintenances)} xe đang xử lý
                            </span>
                        </div>
                        <p style="font-size: 12px; color: #be123c; margin: 0 0 12px;">
                            Các xe này do nhân viên phát hiện chết bình/lỗi trong ca chăm sóc xe bãi và hệ thống đã tự động khóa chuyển bảo dưỡng. Nhân viên bãi (Staff) sẽ trực tiếp kiểm tra thực tế sau khi gara sửa xong và bấm <strong>Nghiệm thu & Mở xe</strong> trên Staff Portal. Quản lý theo dõi tiến độ xử lý.
                        </p>
                        
                        <div style="overflow-x: auto;">
                            <table class="pending-table">
                                <thead>
                                    <tr>
                                        <th>Mã / Biển số xe</th>
                                        <th>Mẫu xe</th>
                                        <th>Vấn đề phát hiện</th>
                                        <th>Người báo cáo</th>
                                        <th>Ngày phát hiện</th>
                                        <th>Số ODO</th>
                                        <th style="text-align: center;">Trạng thái xử lý</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${pendingMaintenances}" var="p">
                                        <tr>
                                            <td>
                                                <span style="background: #0f172a; color: white; font-family: monospace; font-weight: bold; padding: 2px 8px; border-radius: 4px; font-size: 12px;">
                                                    ${p.LicensePlate}
                                                </span>
                                            </td>
                                            <td><strong>${p.ModelName}</strong> (${p.Color})</td>
                                            <td>
                                                <span style="color: #be123c; font-weight: 600;">
                                                    <c:out value="${empty p.IssuesNoted ? p.MaintenanceType : p.IssuesNoted}"/>
                                                </span>
                                            </td>
                                            <td>${empty p.StaffName ? 'Nhân viên bãi' : p.StaffName}</td>
                                            <td><fmt:formatDate value="${p.InspectedAt != null ? p.InspectedAt : p.ServiceDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                            <td><strong>${p.CurrentOdo}</strong> km</td>
                                            <td style="text-align: center;">
                                                <span class="badge" style="background:#fffbeb; color:#b45309; border:1px solid #fde68a; padding:6px 14px; font-weight:700; border-radius:6px; display:inline-flex; align-items:center; gap:6px; font-size:12px;">
                                                    <i class="fa-solid fa-clock-rotate-left"></i> Chờ Staff nghiệm thu bãi
                                                </span>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </c:if>

                <!-- SECTION 2: BỘ LỌC NGÀY VÀ NHẬT KÝ BIÊN BẢN -->
                <form class="filter-form" action="${pageContext.request.contextPath}/manager/lot-reports" method="GET">
                    <label style="font-weight: 600; font-size: 13px; color: #374151;">Xem ngày kiểm tra:</label>
                    <input type="date" name="filterDate" value="${filterDate}" required>
                    <button type="submit" class="btn-filter"><i class="fa-solid fa-filter mr-1"></i> Lọc báo cáo</button>
                    <span style="margin-left: auto; color: #64748b; font-size: 13px; font-weight: 500;">
                        Tổng số: <strong>${fn:length(reports)}</strong> biên bản kiểm tra trong ngày
                    </span>
                </form>

                <c:if test="${empty reports}">
                    <div style="text-align: center; padding: 48px; background: white; border-radius: 12px; border: 1px solid #e5e7eb; color: #6b7280;">
                        <i class="fa-solid fa-clipboard-list" style="font-size: 36px; margin-bottom: 12px; color: #cbd5e1;"></i>
                        <h4 style="margin: 0 0 6px; font-size: 16px; font-weight: 700; color: #475569;">Không có biên bản kiểm tra nào vào ngày ${filterDate}</h4>
                        <p style="margin: 0; font-size: 13px; color: #94a3b8;">Nhân viên chưa tạo biên bản chăm sóc xe cho ngày này hoặc bạn có thể chọn ngày khác để tra cứu.</p>
                    </div>
                </c:if>

                <!-- Danh sách các thẻ báo cáo -->
                <c:forEach items="${reports}" var="r">
                    <div class="report-card">
                        <div class="report-header">
                            <div>
                                <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 6px;">
                                    <h3 style="margin: 0; font-size: 16px; font-weight: 800; color: #0f172a;">
                                        <i class="fa-solid fa-car-side" style="color: #2563eb; margin-right: 4px;"></i> 
                                        ${r.vehicleName}
                                    </h3>
                                    <span style="background: #0f172a; color: white; font-family: monospace; font-weight: bold; font-size: 12px; padding: 2px 8px; border-radius: 4px;">
                                        ${r.licensePlate}
                                    </span>

                                    <!-- Vehicle Status Badge -->
                                    <c:choose>
                                        <c:when test="${r.vehicleStatus == 'Maintenance'}">
                                            <span class="badge-maint" title="Xe đang bị khóa khỏi hệ thống, không cho khách thuê">
                                                <i class="fa-solid fa-screwdriver-wrench"></i> Đang bảo dưỡng (Tạm khóa thuê)
                                            </span>
                                        </c:when>
                                        <c:when test="${r.vehicleStatus == 'Available'}">
                                            <span class="badge-ready" title="Xe đang sẵn sàng cho khách đặt thuê">
                                                <i class="fa-solid fa-circle-check"></i> Sẵn sàng phục vụ (Đạt chuẩn)
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span style="font-size: 12px; padding: 3px 8px; border-radius: 9999px; background: #f1f5f9; color: #475569; font-weight: 600;">
                                                ● ${r.vehicleStatus}
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <p style="margin: 0; color: #64748b; font-size: 12px;">Mã phương tiện: V<fmt:formatNumber value="${r.vehicleId}" pattern="000"/></p>
                            </div>

                            <div style="text-align: right; display: flex; flex-direction: column; align-items: flex-end; gap: 6px;">
                                <div>
                                    <span style="font-size: 13px; color: #64748b;">Nhân viên thực hiện:</span> 
                                    <strong style="color: #0f172a; font-size: 13px;">${r.staffName}</strong>
                                </div>
                                <div style="color: #94a3b8; font-size: 12px;">
                                    <i class="fa-regular fa-clock" style="margin-right: 4px;"></i> 
                                    <fmt:formatDate value="${r.inspectedAt}" pattern="HH:mm dd/MM/yyyy"/>
                                </div>

                                <!-- Action button right on report card if in Maintenance -->
                                <c:if test="${r.vehicleStatus == 'Maintenance'}">
                                    <div style="margin-top: 4px;">
                                        <button type="button" class="btn-approve" 
                                                onclick="openAcceptModal('${r.vehicleId}', '${r.licensePlate}', '${r.vehicleName}', '${r.odoReading}', '${r.maintenanceId}')">
                                            <i class="fa-solid fa-check"></i> Nghiệm thu & Mở xe
                                        </button>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                        
                        <!-- Technical Specs Grid -->
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 12px;">
                            <div>
                                <p style="margin: 0 0 6px; font-size: 12px; font-weight: 700; color: #64748b; text-transform: uppercase;">Thông số kỹ thuật kiểm tra</p>
                                <div style="background: #f8fafc; padding: 10px 14px; border-radius: 8px; border: 1px solid #e2e8f0; display: flex; gap: 20px; font-size: 13px;">
                                    <span><strong>ODO:</strong> <span style="font-family: monospace; font-weight: bold;">${r.odoReading}</span> km</span>
                                    <span><strong>Pin / Xăng:</strong> <strong style="color: #2563eb;">${r.fuelPercent}%</strong></span>
                                </div>
                            </div>
                            <div>
                                <p style="margin: 0 0 6px; font-size: 12px; font-weight: 700; color: #64748b; text-transform: uppercase;">Tình trạng ắc quy & Hư hỏng phát hiện</p>
                                <div style="background: ${fn:contains(r.issuesNoted, 'chết bình') || fn:contains(r.issuesNoted, 'cần thay') ? '#fef2f2' : '#f0fdf4'}; 
                                            padding: 10px 14px; border-radius: 8px; 
                                            border: 1px solid ${fn:contains(r.issuesNoted, 'chết bình') || fn:contains(r.issuesNoted, 'cần thay') ? '#fecaca' : '#bbf7d0'}; 
                                            color: ${fn:contains(r.issuesNoted, 'chết bình') || fn:contains(r.issuesNoted, 'cần thay') ? '#991b1b' : '#166534'}; 
                                            font-size: 13px; font-weight: 600;">
                                    <c:out value="${empty r.issuesNoted ? '✓ Xe nổ máy sạc bình đạt chuẩn, không phát hiện lỗi' : r.issuesNoted}"/>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Cleanliness Notes -->
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                            <div>
                                <p style="margin: 0 0 4px; font-size: 12px; font-weight: 600; color: #64748b;">Ngoại thất & Bụi bẩn:</p>
                                <div style="font-size: 13px; color: #334155;"><c:out value="${empty r.exteriorCondition ? 'Sạch sẽ' : r.exteriorCondition}"/></div>
                            </div>
                            <div>
                                <p style="margin: 0 0 4px; font-size: 12px; font-weight: 600; color: #64748b;">Nội thất & Mùi:</p>
                                <div style="font-size: 13px; color: #334155;"><c:out value="${empty r.interiorCondition ? 'Sạch sẽ' : r.interiorCondition}"/></div>
                            </div>
                        </div>

                        <!-- Proof Images -->
                        <c:if test="${not empty reportImages[r.inspectionId]}">
                            <div style="margin-top: 14px; pt: 10px; border-top: 1px solid #f1f5f9;">
                                <p style="margin: 0 0 6px; font-size: 12px; font-weight: 600; color: #64748b;">Ảnh chụp xe tại bãi:</p>
                                <div class="report-images">
                                    <c:forEach items="${reportImages[r.inspectionId]}" var="img">
                                        <img src="${pageContext.request.contextPath}/files/${img}" onclick="window.open(this.src)" title="Bấm để xem ảnh phóng to">
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>
                    </div>
                </c:forEach>

            </div>
        </main>
    </div>

    
</body>
</html>
