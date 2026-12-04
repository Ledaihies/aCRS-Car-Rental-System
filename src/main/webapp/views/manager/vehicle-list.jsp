<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Đội xe - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* Trạng thái xe */
        .badge.available  { background:#ECFDF5; color:#059669; border:1px solid #D1FAE5; }
        .badge.reserved   { background:#EFF6FF; color:#2563EB; border:1px solid #BFDBFE; }
        .badge.rented     { background:#FEF3C7; color:#D97706; border:1px solid #FDE68A; }
        .badge.maintenance{ background:#FEF2F2; color:#DC2626; border:1px solid #FECACA; }
        .badge.inactive   { background:#F4F4F5; color:#71717A; border:1px solid #E4E4E7; }

        /* Ảnh xe nhỏ trong bảng */
        .vehicle-thumb {
            width: 72px; height: 48px;
            object-fit: cover; border-radius: 6px;
            background: #f4f4f5;
        }
        .vehicle-thumb-placeholder {
            width: 72px; height: 48px;
            background: #f4f4f5; border-radius: 6px;
            display: flex; align-items: center; justify-content: center;
            color: #a1a1aa; font-size: 20px;
        }

        /* Modal */
        .modal-overlay {
            display: none; position: fixed; inset: 0;
            background: rgba(0,0,0,0.45); z-index: 1000;
            justify-content: center; align-items: center;
        }
        .modal-overlay.open { display: flex; }
        .modal-box {
            background: white; width: 600px; max-width: 95vw;
            border-radius: 16px; padding: 32px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.15);
            max-height: 90vh; overflow-y: auto;
            animation: slideUp 0.25s ease;
        }
        @keyframes slideUp {
            from { opacity:0; transform:translateY(20px); }
            to   { opacity:1; transform:translateY(0); }
        }
        .modal-header {
            display: flex; justify-content: space-between;
            align-items: center; margin-bottom: 24px;
            padding-bottom: 16px; border-bottom: 1px solid var(--border);
        }
        .modal-header h3 { margin: 0; font-size: 18px; }
        .modal-close { background: none; border: none; cursor: pointer; font-size: 18px; color: var(--text-muted); padding:4px; }
        .modal-close:hover { color: var(--danger); }

        .form-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .form-row { margin-bottom: 16px; }
        .form-row label { display: block; font-weight: 600; font-size: 13px; margin-bottom: 6px; }
        .form-row input, .form-row select {
            width: 100%; padding: 10px 12px;
            border: 1.5px solid var(--border); border-radius: 8px;
            font-size: 14px; font-family: 'Inter', sans-serif;
            outline: none; transition: 0.2s;
        }
        .form-row input:focus, .form-row select:focus {
            border-color: var(--primary); box-shadow: 0 0 0 3px rgba(17,17,17,0.06);
        }

        .modal-footer {
            display: flex; justify-content: flex-end;
            gap: 12px; margin-top: 24px;
            padding-top: 20px; border-top: 1px solid var(--border);
        }

        /* Thông báo thành công / lỗi */
        .alert-box {
            padding: 12px 16px; border-radius: 8px;
            margin-bottom: 20px; font-size: 14px;
            display: flex; align-items: center; gap: 10px;
        }
        .alert-success { background:#ECFDF5; color:#059669; border:1px solid #A7F3D0; }
        .alert-error   { background:#FEF2F2; color:#DC2626; border:1px solid #FECACA; }

        /* Table actions */
        .action-btns { display: flex; gap: 8px; }

        /* Vehicle info cell */
        .vehicle-info-cell { display: flex; align-items: center; gap: 12px; }
        .vehicle-meta strong { display: block; font-size: 14px; }
        .vehicle-meta small { color: var(--text-muted); font-size: 12px; }
    </style>
</head>
<body>
<div class="app-container">
    <!-- ===== SIDEBAR ===== -->
    <!-- ===== SIDEBAR ===== -->
    <c:set var="managerPage" value="vehicles"/>
    <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

    <!-- ===== NỘI DUNG CHÍNH ===== -->
    <main class="main-content">
        <header class="topbar">
            <div class="page-title" style="margin:0; font-size:18px;">Quản lý Đội xe</div>
            <div class="user-info">
                <span>${sessionScope.fullName}</span>
                <div class="user-avatar" style="background:#111;">
                    <%-- Lấy chữ cái đầu tên --%>
                    ${fn:substring(sessionScope.fullName, 0, 1)}
                </div>
            </div>
        </header>

        <div class="content-wrapper">

            <%-- Thông báo thành công (sau add/update) --%>
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert-box alert-success">
                    <i class="fa-solid fa-circle-check"></i>
                    ${sessionScope.successMessage}
                </div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <%-- Thông báo lỗi --%>
            <c:if test="${not empty errorMessage}">
                <div class="alert-box alert-error">
                    <i class="fa-solid fa-circle-exclamation"></i>
                    ${errorMessage}
                </div>
                <c:remove var="errorMessage" scope="session"/>
            </c:if>

            <div class="card">
                <!-- Tiêu đề và nút Thêm xe -->
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
                    <div>
                        <h2 style="font-size:20px; margin:0;">Danh sách Đội xe</h2>
                        <p style="color:var(--text-muted); font-size:13px; margin-top:4px;">
                            Tổng cộng <strong>${fn:length(vehicleList)}</strong> xe trong hệ thống
                        </p>
                    </div>
                    <button class="btn btn-primary" id="btnOpenAdd">
                        <i class="fa-solid fa-plus"></i> Thêm xe mới
                    </button>
                </div>

                <!-- UC51: Thanh tìm kiếm và bộ lọc trạng thái -->
                <form method="GET" action="${pageContext.request.contextPath}/manager/vehicles"
                      style="display:flex; gap:12px; margin-bottom:24px; flex-wrap:wrap;">
                    <input type="text" name="search" class="form-control"
                           placeholder="Tìm biển số, tên xe, hãng xe..."
                           value="${searchKeyword}" style="max-width:320px;">
                    <select name="status" class="form-control" style="max-width:220px;">
                        <option value="all" ${statusFilter == 'all' || empty statusFilter ? 'selected' : ''}>Tất cả xe đang kinh doanh</option>
                        <option value="Available"   ${statusFilter == 'Available'   ? 'selected' : ''}>Sẵn sàng (Available)</option>
                        <option value="Reserved"    ${statusFilter == 'Reserved'    ? 'selected' : ''}>Đã đặt trước (Reserved)</option>
                        <option value="Rented"      ${statusFilter == 'Rented'      ? 'selected' : ''}>Đang cho thuê (Rented)</option>
                        <option value="Maintenance" ${statusFilter == 'Maintenance' ? 'selected' : ''}>Bảo dưỡng (Maintenance)</option>
                        <option value="Inactive"    ${statusFilter == 'Inactive'    ? 'selected' : ''}>Ngừng kinh doanh (Inactive)</option>
                        <option value="all_including_inactive" ${statusFilter == 'all_including_inactive' ? 'selected' : ''}>Toàn bộ đội xe (Gồm Inactive)</option>
                    </select>
                    <button type="submit" class="btn btn-outline">
                        <i class="fa-solid fa-magnifying-glass"></i> Tìm kiếm
                    </button>
                    <c:if test="${not empty searchKeyword || (statusFilter != 'all' && not empty statusFilter)}">
                        <a href="${pageContext.request.contextPath}/manager/vehicles" class="btn btn-outline">
                            <i class="fa-solid fa-xmark"></i> Xóa lọc
                        </a>
                    </c:if>
                </form>

                <!-- Bảng danh sách xe -->
                <div class="table-responsive">
                    <table>
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Hình ảnh</th>
                                <th>Tên xe / Biển số</th>
                                <th>Loại &amp; Chỗ ngồi</th>
                                <th>Màu / ODO</th>
                                <th>Giá thuê/ngày</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty vehicleList}">
                                    <tr>
                                        <td colspan="8" style="text-align:center; padding:48px; color:var(--text-muted);">
                                            <i class="fa-solid fa-car-side" style="font-size:32px; margin-bottom:12px; display:block;"></i>
                                            Không có xe nào phù hợp. <a href="${pageContext.request.contextPath}/manager/vehicles">Xem tất cả xe</a>
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="v" items="${vehicleList}" varStatus="st">
                                        <tr>
                                            <td><strong>V<fmt:formatNumber value="${v.vehicleId}" pattern="000"/></strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty v.primaryImageUrl}">
                                                        <img src="${v.primaryImageUrl}" alt="${v.modelName}"
                                                             class="vehicle-thumb"
                                                             onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                                                        <div class="vehicle-thumb-placeholder" style="display:none;">
                                                            <i class="fa-solid fa-car"></i>
                                                        </div>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="vehicle-thumb-placeholder">
                                                            <i class="fa-solid fa-car"></i>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="vehicle-meta">
                                                    <strong>${v.modelName} ${v.modelYear}</strong>
                                                    <small><i class="fa-solid fa-id-card"></i> ${v.licensePlate}</small>
                                                </div>
                                            </td>
                                            <td>
                                                ${v.typeName}<br>
                                                <small>${v.seatCount} chỗ &bull; ${v.transmission} &bull; ${v.fuelType}</small>
                                            </td>
                                            <td>
                                                ${v.color}<br>
                                                <small><fmt:formatNumber value="${v.currentOdo}" pattern="#,###"/> km &bull; ${v.currentFuelPercent}%</small>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${v.basePriceDaily > 0}">
                                                        <fmt:formatNumber value="${v.basePriceDaily}" pattern="#,###"/>đ
                                                    </c:when>
                                                    <c:otherwise><span style="color:var(--text-muted);">Chưa có</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${v.vehicleStatus == 'Available'}">
                                                        <span class="badge available">Sẵn sàng</span>
                                                    </c:when>
                                                    <c:when test="${v.vehicleStatus == 'Reserved'}">
                                                        <span class="badge reserved">Đã đặt trước</span>
                                                    </c:when>
                                                    <c:when test="${v.vehicleStatus == 'Rented'}">
                                                        <span class="badge rented">Đang cho thuê</span>
                                                    </c:when>
                                                    <c:when test="${v.vehicleStatus == 'Maintenance'}">
                                                        <span class="badge maintenance">Bảo dưỡng &amp; Đăng kiểm</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge inactive">Ngừng HĐ</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="action-btns">
                                                    <c:choose>
                                                        <%-- 1. Xe đang cho thuê (Rented): Chặn cả Sửa và Xóa (BR-78) --%>
                                                        <c:when test="${v.vehicleStatus == 'Rented'}">
                                                            <button class="btn btn-outline btn-sm" style="opacity: 0.5; cursor: not-allowed;" title="Xe đang cho thuê không được phép sửa"
                                                                    onclick="alert('Không thể chỉnh sửa thông tin xe đang trong trạng thái Cho thuê (Rented). Vui lòng chờ hợp đồng hoàn tất.'); return false;">
                                                                <i class="fa-solid fa-pen"></i> Sửa
                                                            </button>
                                                            <button class="btn btn-outline btn-sm" style="opacity: 0.5; cursor: not-allowed; color:#d9534f; border-color:#d9534f; margin-left: 5px;" 
                                                                    title="Xe đang cho thuê không được phép xóa (BR-78)"
                                                                    onclick="alert('Không thể ngừng kinh doanh xe đang trong hợp đồng thuê hoạt động theo quy định BR-78.'); return false;">
                                                                <i class="fa-solid fa-trash"></i> Xóa
                                                            </button>
                                                        </c:when>

                                                        <%-- 2. Xe đang bảo dưỡng (Maintenance): Cho phép Sửa, nhưng Chặn Xóa (BR-78) --%>
                                                        <c:when test="${v.vehicleStatus == 'Maintenance'}">
                                                            <button class="btn btn-outline btn-sm" title="Sửa thông tin xe"
                                                                    onclick="openEditModal(
                                                                        ${v.vehicleId},
                                                                        '${v.licensePlate}',
                                                                        '${v.color}',
                                                                        ${v.modelId},
                                                                        ${v.currentOdo},
                                                                        ${v.currentFuelPercent},
                                                                        '${v.vehicleStatus}',
                                                                        '${v.parkingLocation}',
                                                                        '${v.modelName} ${v.modelYear}',
                                                                        ${v.basePriceDaily > 0 ? v.basePriceDaily : 1000000},
                                                                        ${v.basePriceHourly > 0 ? v.basePriceHourly : 100000},
                                                                        ${v.depositAmount != null ? v.depositAmount : 5000000},
                                                                        '${v.inspectionDate != null ? String.valueOf(v.inspectionDate).substring(0,10) : ""}',
                                                                        '${v.chassisNumber != null ? v.chassisNumber : ""}',
                                                                        '${v.engineNumber != null ? v.engineNumber : ""}'
                                                                    )">
                                                                <i class="fa-solid fa-pen"></i> Sửa
                                                            </button>
                                                            <button class="btn btn-outline btn-sm" style="opacity: 0.5; cursor: not-allowed; color:#d9534f; border-color:#d9534f; margin-left: 5px;" 
                                                                    title="Xe đang bảo dưỡng không được phép ngừng kinh doanh (BR-78)"
                                                                    onclick="alert('Không thể ngừng kinh doanh phương tiện đang nằm trong xưởng bảo dưỡng theo quy định BR-78.'); return false;">
                                                                <i class="fa-solid fa-trash"></i> Xóa
                                                            </button>
                                                        </c:when>

                                                        <%-- 3. Xe đã ngừng kinh doanh (Inactive): Cho phép Sửa hoặc Kích hoạt lại (Reactivate) --%>
                                                        <c:when test="${v.vehicleStatus == 'Inactive'}">
                                                            <button class="btn btn-outline btn-sm" title="Sửa thông tin xe"
                                                                    onclick="openEditModal(
                                                                        ${v.vehicleId},
                                                                        '${v.licensePlate}',
                                                                        '${v.color}',
                                                                        ${v.modelId},
                                                                        ${v.currentOdo},
                                                                        ${v.currentFuelPercent},
                                                                        '${v.vehicleStatus}',
                                                                        '${v.parkingLocation}',
                                                                        '${v.modelName} ${v.modelYear}',
                                                                        ${v.basePriceDaily > 0 ? v.basePriceDaily : 1000000},
                                                                        ${v.basePriceHourly > 0 ? v.basePriceHourly : 100000},
                                                                        ${v.depositAmount != null ? v.depositAmount : 5000000},
                                                                        '${v.inspectionDate != null ? String.valueOf(v.inspectionDate).substring(0,10) : ""}',
                                                                        '${v.chassisNumber != null ? v.chassisNumber : ""}',
                                                                        '${v.engineNumber != null ? v.engineNumber : ""}'
                                                                    )">
                                                                <i class="fa-solid fa-pen"></i> Sửa
                                                            </button>
                                                            <form action="${pageContext.request.contextPath}/manager/vehicles" method="POST" style="display:inline-block; margin-left: 5px;" onsubmit="return confirm('Bạn có chắc chắn muốn kích hoạt lại xe [${v.licensePlate}] sang trạng thái Sẵn sàng kinh doanh (Available)?');">
                                                                <input type="hidden" name="action" value="reactivate">
                                                                <input type="hidden" name="vehicleId" value="${v.vehicleId}">
                                                                <button type="submit" class="btn btn-outline btn-sm" title="Kích hoạt lại kinh doanh" style="color:#059669; border-color:#059669;">
                                                                    <i class="fa-solid fa-rotate-left"></i> Kích hoạt
                                                                </button>
                                                            </form>
                                                        </c:when>

                                                        <%-- 4. Xe Sẵn sàng (Available) hoặc Đã đặt trước (Reserved): Sửa hoặc Xóa mềm (BR-63 & BR-78) --%>
                                                        <c:otherwise>
                                                            <button class="btn btn-outline btn-sm" title="Sửa thông tin xe"
                                                                    onclick="openEditModal(
                                                                        ${v.vehicleId},
                                                                        '${v.licensePlate}',
                                                                        '${v.color}',
                                                                        ${v.modelId},
                                                                        ${v.currentOdo},
                                                                        ${v.currentFuelPercent},
                                                                        '${v.vehicleStatus}',
                                                                        '${v.parkingLocation}',
                                                                        '${v.modelName} ${v.modelYear}',
                                                                        ${v.basePriceDaily > 0 ? v.basePriceDaily : 1000000},
                                                                        ${v.basePriceHourly > 0 ? v.basePriceHourly : 100000},
                                                                        ${v.depositAmount != null ? v.depositAmount : 5000000},
                                                                        '${v.inspectionDate != null ? String.valueOf(v.inspectionDate).substring(0,10) : ""}',
                                                                        '${v.chassisNumber != null ? v.chassisNumber : ""}',
                                                                        '${v.engineNumber != null ? v.engineNumber : ""}'
                                                                    )">
                                                                <i class="fa-solid fa-pen"></i> Sửa
                                                            </button>
                                                            <form action="${pageContext.request.contextPath}/manager/vehicles" method="POST" style="display:inline-block; margin-left: 5px;" onsubmit="return confirm('Bạn có chắc chắn muốn ngừng kinh doanh (xóa mềm) xe [${v.licensePlate}] theo quy định BR-63? Xe sẽ được lưu giữ lịch sử và có thể kích hoạt lại.');">
                                                                <input type="hidden" name="action" value="delete">
                                                                <input type="hidden" name="vehicleId" value="${v.vehicleId}">
                                                                <button type="submit" class="btn btn-outline btn-sm" title="Ngừng kinh doanh xe (Soft delete)" style="color:#d9534f; border-color:#d9534f;">
                                                                    <i class="fa-solid fa-trash"></i> Xóa
                                                                </button>
                                                            </form>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- ============================= -->
<!-- ============================= -->
<!--  MODAL THÊM XE MỚI (UC52)    -->
<!-- ============================= -->
<div class="modal-overlay" id="modalAdd">
    <div class="modal-box" style="width:860px; max-width:96vw;">
        <div class="modal-header">
            <h3>Thêm xe mới</h3>
            <button class="modal-close" onclick="closeModal('modalAdd')"><i class="fa-solid fa-xmark"></i></button>
        </div>

        <form method="POST" action="${pageContext.request.contextPath}/manager/vehicles"
              id="formAdd" enctype="multipart/form-data">
            <input type="hidden" name="action" value="add">

            <!-- ── SECTION 1: Vehicle Models ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                1. Thông tin dòng xe (Vehicle Models)
            </p>

            <div class="form-grid-2" style="grid-template-columns:1fr 2fr 1fr; gap:14px;">
                <!-- Hãng xe -->
                <div class="form-row">
                    <label for="addBrandId">Hãng xe (Brand) <span style="color:red">*</span></label>
                    <select id="addBrandId" name="brandId" required onchange="filterModels()">
                        <option value="">-- Chọn hãng --</option>
                        <c:forEach var="b" items="${brandList}">
                            <option value="${b.brandId}">${b.brandName}</option>
                        </c:forEach>
                    </select>
                </div>
                <!-- Tên dòng xe -->
                <div class="form-row">
                    <label for="addModelName">Tên dòng xe (Model Name) <span style="color:red">*</span></label>
                    <input type="text" id="addModelName" name="modelName"
                           placeholder="VD: VinFast VF 8 Plus" required>
                </div>
                <!-- Năm SX -->
                <div class="form-row">
                    <label for="addModelYear">Năm sản xuất (Model Year) <span style="color:red">*</span></label>
                    <input type="number" id="addModelYear" name="modelYear"
                           value="2023" min="2000" max="2030" required>
                </div>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <!-- Loại xe -->
                <div class="form-row">
                    <label for="addTypeId">Loại xe (Type)</label>
                    <select id="addTypeId" name="typeId">
                        <c:forEach var="t" items="${typeList}">
                            <option value="${t.typeId}">${t.typeName}</option>
                        </c:forEach>
                    </select>
                </div>
                <!-- Số chỗ -->
                <div class="form-row">
                    <label for="addCapacityId">Số chỗ ngồi (Capacity)</label>
                    <select id="addCapacityId" name="capacityId">
                        <c:forEach var="cap" items="${capacityList}">
                            <option value="${cap.capacityId}">${cap.seatCount}</option>
                        </c:forEach>
                    </select>
                </div>
                <!-- Mức tiêu thụ -->
                <div class="form-row">
                    <label for="addFuelConsumption">Mức tiêu thụ (Fuel Consumption)</label>
                    <input type="text" id="addFuelConsumption" name="fuelConsumption"
                           placeholder="VD: 6.0L/100km hoặc 18kWh/100km">
                </div>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <!-- Hộp số -->
                <div class="form-row">
                    <label for="addTransmission">Hộp số (Transmission)</label>
                    <select id="addTransmission" name="transmission">
                        <option value="Automatic">Automatic (Tự động)</option>
                        <option value="Manual">Manual (Số tay)</option>
                    </select>
                </div>
                <!-- Nhiên liệu -->
                <div class="form-row">
                    <label for="addFuelType">Nhiên liệu (Fuel Type)</label>
                    <select id="addFuelType" name="fuelType">
                        <option value="Gasoline">Gasoline (Xăng)</option>
                        <option value="Diesel">Diesel (Dầu)</option>
                        <option value="Electric">Electric (Điện)</option>
                        <option value="Hybrid">Hybrid</option>
                    </select>
                </div>
                <!-- Chính sách thuê -->
                <div class="form-row">
                    <label for="addPolicyId">Chính sách thuê (Policy) <span style="color:red">*</span></label>
                    <select id="addPolicyId" name="policyId" required>
                        <c:forEach var="pol" items="${policyList}">
                            <option value="${pol.policyId}">${pol.policyName}</option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <hr style="border:none; border-top:1px solid var(--border); margin:8px 0 20px;">

            <!-- ── SECTION 2: Rental Price Configs & Policies ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                2. Cấu hình Giá thuê & Tiền cọc
            </p>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <div class="form-row">
                    <label for="addPriceDaily">Giá thuê/Ngày (VND) <span style="color:red">*</span></label>
                    <input type="number" id="addPriceDaily" name="basePriceDaily"
                           value="1000000" min="0" step="50000" required>
                </div>
                <div class="form-row">
                    <label for="addPriceHourly">Giá thuê/Giờ (VND) <span style="color:red">*</span></label>
                    <input type="number" id="addPriceHourly" name="basePriceHourly"
                           value="100000" min="0" step="10000" required>
                </div>
                <div class="form-row">
                    <label for="addDepositAmount">Tiền cọc (VND) <span style="color:red">*</span></label>
                    <input type="number" id="addDepositAmount" name="depositAmount"
                           value="5000000" min="0" step="50000" required>
                </div>
            </div>

            <hr style="border:none; border-top:1px solid var(--border); margin:8px 0 20px;">

            <!-- ── SECTION 3: Vehicles (thực tế) ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                3. Thông tin Định danh Xe thực tế (Vehicles)
            </p>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <!-- Biển số -->
                <div class="form-row">
                    <label for="addLicensePlate">Biển số xe (License Plate) <span style="color:red">*</span></label>
                    <input type="text" id="addLicensePlate" name="licensePlate"
                           placeholder="VD: 30K-123.45" required
                           style="text-transform:uppercase;">
                </div>
                <!-- Màu sắc -->
                <div class="form-row">
                    <label for="addColor">Màu sắc (Color) <span style="color:red">*</span></label>
                    <input type="text" id="addColor" name="color"
                           placeholder="VD: Trắng Ngọc Trai" required>
                </div>
                <!-- Trạng thái -->
                <div class="form-row">
                    <label for="addStatus">Trạng thái (Status)</label>
                    <select id="addStatus" name="vehicleStatus">
                        <option value="Available">Available (Sẵn sàng)</option>
                        <option value="Maintenance">Maintenance (Bảo dưỡng)</option>
                        <option value="Inactive">Inactive (Ngừng HĐ)</option>
                    </select>
                </div>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <!-- ODO -->
                <div class="form-row">
                    <label for="addOdo">Số Km hiện tại (ODO)</label>
                    <input type="number" id="addOdo" name="currentOdo" value="0" min="0">
                </div>
                <!-- Nhiên liệu % -->
                <div class="form-row">
                    <label for="addFuel">Mức nhiên liệu/Pin (%)</label>
                    <input type="number" id="addFuel" name="currentFuelPercent"
                           value="100" min="0" max="100">
                </div>
                <!-- Bãi đỗ -->
                <div class="form-row">
                    <label for="addLocation">Bãi đỗ (Parking Location) <span style="color:red">*</span></label>
                    <div style="position:relative;">
                        <input type="text" id="addLocation" name="parkingLocation" value="Bãi xe trung tâm" readonly
                               style="background-color: #f3f4f6; color: #374151; cursor: not-allowed; border: 1px solid #d1d5db; padding-right: 32px;"
                               title="Bãi xe cố định duy nhất của hệ thống">
                        <i class="fa-solid fa-lock" style="position:absolute; right:12px; top:50%; transform:translateY(-50%); color:#9ca3af; font-size:13px;"></i>
                    </div>
                    <span style="font-size: 11px; color: #6b7280; margin-top: 3px; display: block;">
                        <i class="fa-solid fa-circle-info" style="margin-right:3px;"></i>Cố định tại Bãi xe trung tâm (hệ thống có 1 bãi xe duy nhất).
                    </span>
                </div>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <!-- Ngày đăng kiểm -->
                <div class="form-row">
                    <label for="addInspectionDate">Ngày đăng kiểm (Inspection Date)</label>
                    <input type="date" id="addInspectionDate" name="inspectionDate">
                </div>
                <!-- Số khung -->
                <div class="form-row">
                    <label for="addChassisNumber">Số khung (Chassis Number)</label>
                    <input type="text" id="addChassisNumber" name="chassisNumber" placeholder="VD: RL4FC2...">
                </div>
                <!-- Số máy -->
                <div class="form-row">
                    <label for="addEngineNumber">Số máy (Engine Number)</label>
                    <input type="text" id="addEngineNumber" name="engineNumber" placeholder="VD: 2ZR-FE...">
                </div>
            </div>

            <hr style="border:none; border-top:1px solid var(--border); margin:8px 0 20px;">

            <!-- ── SECTION 4: Hình ảnh xe ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                4. Hình ảnh xe (Vehicle Images) <span style="color:red">*</span>
            </p>

            <div class="form-row">
                <label for="addImages">Tải lên hình ảnh xe <span style="font-weight:400; color:var(--text-muted);">(chọn một hoặc nhiều ảnh)</span></label>
                <input type="file" id="addImages" name="vehicleImages"
                       accept="image/*, .png, .jpg, .jpeg, .webp, .gif, .bmp, .jfif, .avif, .svg, .heic, .tif" multiple
                       onchange="handleAddImagesSelect(this)"
                       style="padding:8px; border:1.5px solid var(--border); border-radius:8px; width:100%; font-size:13px; box-sizing:border-box;">
                <small style="color:var(--text-muted); font-size:12px; margin-top:4px; display:block;">
                    * Hỗ trợ tất cả định dạng: <strong>PNG, JPG, JPEG, WEBP, GIF, BMP, JFIF, AVIF, SVG, HEIC...</strong><br>
                    * Bạn có thể giữ phím <strong>Ctrl</strong> (hoặc Shift) khi chọn tệp để chọn nhiều ảnh cùng lúc, hoặc bấm chọn tệp nhiều lần để thêm dần.
                </small>
                <div id="addImageCount" style="margin-top:8px; font-weight:600; font-size:13px; color:#16a34a; display:none;"></div>
                <div id="addImagePreview" style="display:flex; flex-wrap:wrap; gap:10px; margin-top:12px; align-items:center;"></div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalAdd')">Hủy</button>
                <button type="submit" class="btn btn-primary">
                    <i class="fa-solid fa-floppy-disk"></i> Lưu xe vào hệ thống
                </button>
            </div>
        </form>
    </div>
</div>

<!-- ============================== -->
<!--  MODAL CHỈNH SỬA XE (UC53)   -->
<!-- ============================== -->
<div class="modal-overlay" id="modalEdit">
    <div class="modal-box" style="width:860px; max-width:96vw;">
        <div class="modal-header">
            <h3><i class="fa-solid fa-pen"></i> Cập nhật thông tin xe</h3>
            <button class="modal-close" onclick="closeModal('modalEdit')"><i class="fa-solid fa-xmark"></i></button>
        </div>
        <form method="POST" action="${pageContext.request.contextPath}/manager/vehicles"
              id="formEdit" enctype="multipart/form-data">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="vehicleId" id="editVehicleId">

            <!-- Hiển thị tên xe đang sửa -->
            <div style="background:#f4f4f5; border-radius:8px; padding:12px 16px; margin-bottom:20px; font-size:13px; color:var(--text-muted);">
                <i class="fa-solid fa-car"></i> Đang sửa: <strong id="editVehicleName" style="color:var(--text-main);"></strong>
            </div>

            <!-- ── SECTION 1: Thông tin dòng xe ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                1. Thông tin dòng xe (Vehicle Models)
            </p>

            <!-- Chọn mẫu xe (dropdown gộp toàn bộ model) -->
            <div class="form-row" style="margin-bottom:14px;">
                <label for="editModelId">Mẫu xe <span style="color:red">*</span></label>
                <select id="editModelId" name="modelId" required>
                    <option value="">-- Chọn mẫu xe --</option>
                    <c:forEach var="m" items="${modelList}">
                        <option value="${m.modelId}">${m.modelName} (${m.modelYear}) - ${m.fuelType}</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <div class="form-row">
                    <label for="editTypeId">Loại xe (Type)</label>
                    <select id="editTypeId" name="typeId">
                        <c:forEach var="t" items="${typeList}">
                            <option value="${t.typeId}">${t.typeName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-row">
                    <label for="editTransmission">Hộp số (Transmission)</label>
                    <select id="editTransmission" name="transmission">
                        <option value="Automatic">Automatic (Tự động)</option>
                        <option value="Manual">Manual (Số tay)</option>
                        <option value="CVT">CVT</option>
                        <option value="DCT">DCT</option>
                    </select>
                </div>
                <div class="form-row">
                    <label for="editFuelType">Nhiên liệu (Fuel Type)</label>
                    <select id="editFuelType" name="fuelType">
                        <option value="Gasoline">Gasoline (Xăng)</option>
                        <option value="Diesel">Diesel (Dầu)</option>
                        <option value="Electric">Electric (Điện)</option>
                        <option value="Hybrid">Hybrid</option>
                    </select>
                </div>
            </div>

            <hr style="border:none; border-top:1px solid var(--border); margin:8px 0 20px;">

            <!-- ── SECTION 2: Cấu hình Giá thuê & Tiền cọc ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                2. Cấu hình Giá thuê & Tiền cọc
            </p>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <div class="form-row">
                    <label for="editPriceDaily">Giá thuê/Ngày (VND) <span style="color:red">*</span></label>
                    <input type="number" id="editPriceDaily" name="basePriceDaily"
                           min="0" step="50000" required>
                </div>
                <div class="form-row">
                    <label for="editPriceHourly">Giá thuê/Giờ (VND) <span style="color:red">*</span></label>
                    <input type="number" id="editPriceHourly" name="basePriceHourly"
                           min="0" step="10000" required>
                </div>
                <div class="form-row">
                    <label for="editDepositAmount">Tiền cọc (VND) <span style="color:red">*</span></label>
                    <input type="number" id="editDepositAmount" name="depositAmount"
                           min="0" step="50000" required>
                </div>
            </div>

            <hr style="border:none; border-top:1px solid var(--border); margin:8px 0 20px;">

            <!-- ── SECTION 3: Thông tin định danh xe thực tế ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                3. Thông tin Định danh Xe thực tế (Vehicles)
            </p>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <div class="form-row">
                    <label for="editLicensePlate">Biển số xe (License Plate) <span style="color:red">*</span></label>
                    <input type="text" id="editLicensePlate" name="licensePlate" required
                           style="text-transform:uppercase;" placeholder="VD: 30K-123.45">
                </div>
                <div class="form-row">
                    <label for="editColor">Màu sắc (Color) <span style="color:red">*</span></label>
                    <input type="text" id="editColor" name="color" required
                           placeholder="VD: Trắng Ngọc Trai">
                </div>
                <div class="form-row">
                    <label for="editStatus">Trạng thái (Status)</label>
                    <select id="editStatus" name="vehicleStatus">
                        <option value="Available">Available (Sẵn sàng)</option>
                        <option value="Reserved">Reserved (Đã đặt trước)</option>
                        <option value="Rented">Rented (Đang cho thuê)</option>
                        <option value="Maintenance">Maintenance (Bảo dưỡng)</option>
                        <option value="Inactive">Inactive (Ngừng HĐ)</option>
                    </select>
                </div>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <div class="form-row">
                    <label for="editOdo">Số Km hiện tại (ODO)</label>
                    <input type="number" id="editOdo" name="currentOdo" min="0">
                </div>
                <div class="form-row">
                    <label for="editFuel">Mức nhiên liệu/Pin (%)</label>
                    <input type="number" id="editFuel" name="currentFuelPercent" min="0" max="100">
                </div>
                <div class="form-row">
                    <label for="editLocation">Bãi đỗ (Parking Location) <span style="color:red">*</span></label>
                    <div style="position:relative;">
                        <input type="text" id="editLocation" name="parkingLocation" value="Bãi xe trung tâm" readonly
                               style="background-color: #f3f4f6; color: #374151; cursor: not-allowed; border: 1px solid #d1d5db; padding-right: 32px;"
                               title="Bãi xe cố định duy nhất của hệ thống">
                        <i class="fa-solid fa-lock" style="position:absolute; right:12px; top:50%; transform:translateY(-50%); color:#9ca3af; font-size:13px;"></i>
                    </div>
                    <span style="font-size: 11px; color: #6b7280; margin-top: 3px; display: block;">
                        <i class="fa-solid fa-circle-info" style="margin-right:3px;"></i>Cố định tại Bãi xe trung tâm (hệ thống có 1 bãi xe duy nhất).
                    </span>
                </div>
            </div>

            <div class="form-grid-2" style="grid-template-columns:1fr 1fr 1fr; gap:14px;">
                <div class="form-row">
                    <label for="editInspectionDate">Ngày đăng kiểm (Inspection Date)</label>
                    <input type="date" id="editInspectionDate" name="inspectionDate">
                </div>
                <div class="form-row">
                    <label for="editChassisNumber">Số khung (Chassis Number)</label>
                    <input type="text" id="editChassisNumber" name="chassisNumber">
                </div>
                <div class="form-row">
                    <label for="editEngineNumber">Số máy (Engine Number)</label>
                    <input type="text" id="editEngineNumber" name="engineNumber">
                </div>
            </div>

            <hr style="border:none; border-top:1px solid var(--border); margin:8px 0 20px;">

            <!-- ── Ảnh hiện tại ── -->
            <p style="font-weight:700; font-size:13px; color:var(--text-muted); margin:0 0 14px;
                       text-transform:uppercase; letter-spacing:.05em;">
                4. Hình ảnh xe (Vehicle Images)
            </p>

            <!-- Ảnh hiện tại của xe (load động bằng JS) -->
            <div id="editCurrentImages"
                 style="display:flex; flex-wrap:wrap; gap:10px; margin-bottom:16px; min-height:56px;">
                <span style="color:var(--text-muted); font-size:13px; font-style:italic;">Đang tải ảnh...</span>
            </div>

            <!-- Upload ảnh mới -->
            <div class="form-row">
                <label for="editImages">Thêm ảnh mới <span style="font-weight:400; color:var(--text-muted);">(tuỳ chọn, có thể chọn nhiều ảnh)</span></label>
                <input type="file" id="editImages" name="vehicleImages"
                       accept="image/*, .png, .jpg, .jpeg, .webp, .gif, .bmp, .jfif, .avif, .svg, .heic, .tif" multiple
                       onchange="handleEditImagesSelect(this)"
                       style="padding:8px; border:1.5px solid var(--border); border-radius:8px; width:100%; font-size:13px; box-sizing:border-box;">
                <small style="color:var(--text-muted); font-size:12px; margin-top:4px; display:block;">
                    * Hỗ trợ tất cả định dạng: <strong>PNG, JPG, JPEG, WEBP, GIF, BMP, JFIF, AVIF, SVG, HEIC...</strong><br>
                    * Mẹo: Giữ phím <strong>Ctrl</strong> (hoặc Shift) khi chọn tệp để chọn nhiều ảnh cùng lúc, hoặc bạn có thể bấm chọn thêm nhiều lần.
                </small>
            </div>

            <!-- Preview ảnh mới trước khi upload -->
            <div id="editImagePreview"
                 style="display:flex; flex-wrap:wrap; gap:10px; margin-top:12px;"></div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalEdit')">Hủy</button>
                <button type="submit" class="btn btn-primary">
                    <i class="fa-solid fa-floppy-disk"></i> Lưu thay đổi
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    // Quản lý file chọn nhiều lần bằng DataTransfer
    var editDataTransfer = new DataTransfer();
    var addDataTransfer  = new DataTransfer();

    // Mở modal Thêm xe
    document.getElementById('btnOpenAdd').addEventListener('click', function() {
        addDataTransfer = new DataTransfer();
        var addInput = document.getElementById('addImages');
        if (addInput) addInput.value = '';
        var addPrev = document.getElementById('addImagePreview');
        if (addPrev) addPrev.innerHTML = '';
        var countEl = document.getElementById('addImageCount');
        if (countEl) countEl.style.display = 'none';
        openModal('modalAdd');
    });

    // Mở modal Sửa xe, điền sẵn dữ liệu vào form (UC53)
    function openEditModal(vehicleId, licensePlate, color, modelId, odo, fuel, status, location, name, priceDaily, priceHourly, depositAmount, inspectionDate, chassisNumber, engineNumber) {
        document.getElementById('editVehicleId').value    = vehicleId;
        document.getElementById('editVehicleName').textContent = name + ' | ' + licensePlate;
        document.getElementById('editModelId').value      = modelId;
        document.getElementById('editLicensePlate').value = licensePlate;
        document.getElementById('editColor').value        = color;
        document.getElementById('editOdo').value          = odo;
        document.getElementById('editFuel').value         = fuel;
        document.getElementById('editStatus').value       = status;
        document.getElementById('editLocation').value     = 'Bãi xe trung tâm';
        document.getElementById('editPriceDaily').value   = priceDaily  || 1000000;
        document.getElementById('editPriceHourly').value  = priceHourly || 100000;
        document.getElementById('editDepositAmount').value = depositAmount || 5000000;
        document.getElementById('editInspectionDate').value = inspectionDate || '';
        document.getElementById('editChassisNumber').value = chassisNumber || '';
        document.getElementById('editEngineNumber').value = engineNumber || '';

        // Reset preview ảnh mới
        editDataTransfer = new DataTransfer();
        document.getElementById('editImages').value = '';
        document.getElementById('editImagePreview').innerHTML = '';

        // Load ảnh hiện tại của xe từ server
        var container = document.getElementById('editCurrentImages');
        container.innerHTML = '<span style="color:var(--text-muted); font-size:13px; font-style:italic;">Đang tải ảnh...</span>';
        fetch('${pageContext.request.contextPath}/manager/vehicles/images?vehicleId=' + vehicleId)
            .then(function(r) { return r.ok ? r.json() : []; })
            .then(function(images) {
                if (!images || images.length === 0) {
                    container.innerHTML = '<span style="color:var(--text-muted); font-size:13px; font-style:italic;">Đưa chưa có ảnh nào.</span>';
                    return;
                }
                container.innerHTML = '';
                images.forEach(function(img) {
                    var wrap = document.createElement('div');
                    wrap.style.cssText = 'position:relative; display:inline-block;';
                    var el = document.createElement('img');
                    el.src = img.url;
                    el.title = img.isPrimary ? 'Ảnh đại diện' : 'Ảnh phụ';
                    el.style.cssText = 'width:90px; height:64px; object-fit:cover; border-radius:8px; border:' +
                        (img.isPrimary ? '2.5px solid #111' : '1.5px solid #e4e4e7') + ';';
                    var del = document.createElement('button');
                    del.type = 'button';
                    del.innerHTML = '×';
                    del.title = 'Xóa ảnh này';
                    del.style.cssText = 'position:absolute; top:-6px; right:-6px; background:#dc2626; color:#fff;' +
                        'border:none; border-radius:50%; width:20px; height:20px; font-size:13px;' +
                        'cursor:pointer; display:flex; align-items:center; justify-content:center; line-height:1;';
                    del.onclick = function() {
                        if (!confirm('Xóa ảnh này?')) return;
                        fetch('${pageContext.request.contextPath}/manager/vehicles/images?imageId=' + img.id, { method: 'DELETE' })
                            .then(function(r) {
                                if (r.ok) wrap.remove();
                                else alert('Không thể xóa ảnh.');
                            });
                    };
                    if (img.isPrimary) {
                        var badge = document.createElement('span');
                        badge.textContent = 'Bìa';
                        badge.style.cssText = 'position:absolute; bottom:4px; left:4px; background:rgba(0,0,0,0.65);' +
                            'color:#fff; font-size:10px; padding:1px 5px; border-radius:4px;';
                        wrap.appendChild(badge);
                    }
                    wrap.appendChild(el);
                    wrap.appendChild(del);
                    container.appendChild(wrap);
                });
            })
            .catch(function() {
                container.innerHTML = '<span style="color:#dc2626; font-size:13px;">Không tải được ảnh hiện tại.</span>';
            });

        openModal('modalEdit');
    }

    function openModal(id) {
        document.getElementById(id).classList.add('open');
        document.body.style.overflow = 'hidden';
    }

    function closeModal(id) {
        document.getElementById(id).classList.remove('open');
        document.body.style.overflow = '';
    }

    // Bấm ra ngoài modal để đóng
    document.querySelectorAll('.modal-overlay').forEach(function(overlay) {
        overlay.addEventListener('click', function(e) {
            if (e.target === this) closeModal(this.id);
        });
    });

    // Tự động viết hoa biển số khi nhập
    ['addLicensePlate', 'editLicensePlate'].forEach(function(id) {
        const el = document.getElementById(id);
        if (el) el.addEventListener('input', function() { this.value = this.value.toUpperCase(); });
    });

    // ==========================================
    // QUẢN LÝ CHỌN NHIỀU ẢNH CHO MODAL EDIT
    // ==========================================
    function handleEditImagesSelect(input) {
        if (!input.files || input.files.length === 0) return;
        for (var i = 0; i < input.files.length; i++) {
            var f = input.files[i];
            var exists = false;
            for (var j = 0; j < editDataTransfer.items.length; j++) {
                var existing = editDataTransfer.items[j].getAsFile();
                if (existing && existing.name === f.name && existing.size === f.size) {
                    exists = true;
                    break;
                }
            }
            if (!exists) editDataTransfer.items.add(f);
        }
        input.files = editDataTransfer.files;
        renderEditImagePreview();
    }

    function removeSelectedEditImage(index) {
        var newDt = new DataTransfer();
        for (var i = 0; i < editDataTransfer.files.length; i++) {
            if (i !== index) newDt.items.add(editDataTransfer.files[i]);
        }
        editDataTransfer = newDt;
        document.getElementById('editImages').files = editDataTransfer.files;
        renderEditImagePreview();
    }

    function renderEditImagePreview() {
        var container = document.getElementById('editImagePreview');
        if (!container) return;
        container.innerHTML = '';
        var files = Array.from(editDataTransfer.files);
        if (files.length === 0) return;

        files.forEach(function(file, idx) {
            var reader = new FileReader();
            reader.onload = function(e) {
                var wrap = document.createElement('div');
                wrap.style.cssText = 'position:relative; display:inline-block;';
                var img = document.createElement('img');
                img.src = e.target.result;
                img.style.cssText = 'width:90px; height:64px; object-fit:cover; border-radius:8px; border:1.5px solid #10b981;';

                var delBtn = document.createElement('button');
                delBtn.type = 'button';
                delBtn.innerHTML = '×';
                delBtn.title = 'Bỏ chọn ảnh này';
                delBtn.style.cssText = 'position:absolute; top:-6px; right:-6px; background:#dc2626; color:#fff;' +
                    'border:none; border-radius:50%; width:20px; height:20px; font-size:13px;' +
                    'cursor:pointer; display:flex; align-items:center; justify-content:center; line-height:1; z-index:2;';
                delBtn.onclick = function() { removeSelectedEditImage(idx); };

                var tag = document.createElement('span');
                tag.textContent = 'Mới ' + (idx + 1);
                tag.style.cssText = 'position:absolute; bottom:4px; left:4px; background:rgba(16,185,129,0.9);' +
                    'color:#fff; font-size:10px; padding:1px 5px; border-radius:4px; font-weight:600;';

                wrap.appendChild(img);
                wrap.appendChild(delBtn);
                wrap.appendChild(tag);
                container.appendChild(wrap);
            };
            reader.readAsDataURL(file);
        });

        // Nút "+ Thêm ảnh khác"
        var addMoreBtn = document.createElement('button');
        addMoreBtn.type = 'button';
        addMoreBtn.style.cssText = 'width:90px; height:64px; border:2px dashed #9ca3af; border-radius:8px;' +
            'background:#f9fafb; color:#4b5563; font-size:12px; font-weight:600; cursor:pointer;' +
            'display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px;';
        addMoreBtn.innerHTML = '<i class="fa-solid fa-plus" style="font-size:14px;"></i><span>Thêm ảnh</span>';
        addMoreBtn.onclick = function() {
            document.getElementById('editImages').click();
        };
        container.appendChild(addMoreBtn);
    }

    // ==========================================
    // QUẢN LÝ CHỌN NHIỀU ẢNH CHO MODAL ADD
    // ==========================================
    function handleAddImagesSelect(input) {
        if (!input.files || input.files.length === 0) return;
        for (var i = 0; i < input.files.length; i++) {
            var f = input.files[i];
            var exists = false;
            for (var j = 0; j < addDataTransfer.items.length; j++) {
                var existing = addDataTransfer.items[j].getAsFile();
                if (existing && existing.name === f.name && existing.size === f.size) {
                    exists = true;
                    break;
                }
            }
            if (!exists) addDataTransfer.items.add(f);
        }
        input.files = addDataTransfer.files;
        renderAddImagePreview();
    }

    function removeSelectedAddImage(index) {
        var newDt = new DataTransfer();
        for (var i = 0; i < addDataTransfer.files.length; i++) {
            if (i !== index) newDt.items.add(addDataTransfer.files[i]);
        }
        addDataTransfer = newDt;
        document.getElementById('addImages').files = addDataTransfer.files;
        renderAddImagePreview();
    }

    function renderAddImagePreview() {
        var container = document.getElementById('addImagePreview');
        var countEl = document.getElementById('addImageCount');
        if (!container) return;
        container.innerHTML = '';
        var files = Array.from(addDataTransfer.files);

        if (files.length === 0) {
            if (countEl) countEl.style.display = 'none';
            return;
        }

        if (countEl) {
            countEl.style.display = 'block';
            countEl.innerHTML = '<i class="fa-solid fa-circle-check"></i> Đã chọn ' + files.length + ' ảnh (Ảnh đầu tiên là Ảnh bìa đại diện)';
        }

        files.forEach(function(file, idx) {
            var reader = new FileReader();
            reader.onload = function(e) {
                var wrap = document.createElement('div');
                wrap.style.cssText = 'position:relative; display:inline-block;';
                var img = document.createElement('img');
                img.src = e.target.result;
                img.style.cssText = 'width:90px; height:64px; object-fit:cover; border-radius:8px; border:' +
                    (idx === 0 ? '2.5px solid #111' : '1.5px solid #10b981') + ';';

                var delBtn = document.createElement('button');
                delBtn.type = 'button';
                delBtn.innerHTML = '×';
                delBtn.title = 'Bỏ chọn ảnh này';
                delBtn.style.cssText = 'position:absolute; top:-6px; right:-6px; background:#dc2626; color:#fff;' +
                    'border:none; border-radius:50%; width:20px; height:20px; font-size:13px;' +
                    'cursor:pointer; display:flex; align-items:center; justify-content:center; line-height:1; z-index:2;';
                delBtn.onclick = function() { removeSelectedAddImage(idx); };

                var badge = document.createElement('span');
                if (idx === 0) {
                    badge.textContent = 'Bìa';
                    badge.style.cssText = 'position:absolute; bottom:4px; left:4px; background:rgba(0,0,0,0.75);' +
                        'color:#fff; font-size:10px; padding:1px 5px; border-radius:4px; font-weight:700;';
                } else {
                    badge.textContent = 'Ảnh ' + (idx + 1);
                    badge.style.cssText = 'position:absolute; bottom:4px; left:4px; background:rgba(16,185,129,0.9);' +
                        'color:#fff; font-size:10px; padding:1px 5px; border-radius:4px; font-weight:600;';
                }
                wrap.appendChild(badge);
                wrap.appendChild(img);
                wrap.appendChild(delBtn);
                container.appendChild(wrap);
            };
            reader.readAsDataURL(file);
        });

        // Nút "+ Thêm ảnh khác"
        var addMoreBtn = document.createElement('button');
        addMoreBtn.type = 'button';
        addMoreBtn.style.cssText = 'width:90px; height:64px; border:2px dashed #9ca3af; border-radius:8px;' +
            'background:#f9fafb; color:#4b5563; font-size:12px; font-weight:600; cursor:pointer;' +
            'display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px;';
        addMoreBtn.innerHTML = '<i class="fa-solid fa-plus" style="font-size:14px;"></i><span>Thêm ảnh</span>';
        addMoreBtn.onclick = function() {
            document.getElementById('addImages').click();
        };
        container.appendChild(addMoreBtn);
    }
</script>
</body>
</html>
