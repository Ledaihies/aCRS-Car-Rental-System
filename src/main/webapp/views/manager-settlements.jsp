<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quyết toán & Đóng Hợp đồng - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <style>
        .filter-tab-container {
            display: inline-flex;
            gap: 6px;
            background: #f1f5f9;
            padding: 4px;
            border-radius: 10px;
            position: relative;
            z-index: 10;
            border: 1px solid #e2e8f0;
            flex-wrap: wrap;
        }
        .settlement-status-done { color: #059669; }
        .settlement-status-pending { color: #d97706;
        }
        .filter-tab {
            padding: 7px 15px;
            border: 1px solid transparent;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            background: transparent;
            color: #64748b;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
            user-select: none;
            -webkit-user-select: none;
            outline: none;
            pointer-events: auto;
        }
        .filter-tab:hover {
            color: #0f172a;
            background: rgba(255, 255, 255, 0.7);
        }
        .filter-tab.active {
            background: #ffffff !important;
            color: #0f172a !important;
            border-color: #e2e8f0 !important;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.08), 0 1px 2px rgba(0, 0, 0, 0.04) !important;
        }
        .filter-tab-badge {
            font-size: 11px;
            font-weight: 700;
            padding: 1px 7px;
            border-radius: 9999px;
            line-height: 1.4;
        }
        .stat-card-clickable {
            cursor: pointer;
            transition: transform 0.15s ease, box-shadow 0.15s ease, border-color 0.15s ease;
        }
        .stat-card-clickable:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
            border-color: #cbd5e1;
        }
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <c:set var="managerPage" value="settlements"/>
        <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

        <!-- Main Content -->
        <main class="main-content">
            <header class="topbar">
                <div class="page-title" style="margin:0; font-size: 20px;">Hoàn tất & Đóng Hợp đồng Thuê xe (Complete Rental Contract)</div>
                <div class="user-info">
                    <span><c:out value="${sessionScope.user.fullName}" /></span>
                    <div class="user-avatar" style="background:#dc2626;">M</div>
                </div>
            </header>

            <div class="content-wrapper">
                <!-- Alert message -->
                <c:if test="${not empty successMessage or not empty sessionScope.successMessage}">
                    <div class="alert-box alert-success">
                        <i class="fa-solid fa-circle-check"></i>
                        <span><c:out value="${not empty successMessage ? successMessage : sessionScope.successMessage}" /></span>
                    </div>
                    <c:remove var="successMessage" scope="session"/>
                </c:if>
                <c:if test="${not empty errorMessage or not empty sessionScope.errorMessage}">
                    <div class="alert-box alert-danger">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                        <span><c:out value="${not empty errorMessage ? errorMessage : sessionScope.errorMessage}" /></span>
                    </div>
                    <c:remove var="errorMessage" scope="session"/>
                </c:if>

                <!-- KPI Cards -->
                <div class="grid-cards" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 16px; margin-bottom: 24px;">
                    <div class="card stat-card stat-card-clickable" onclick="filterContracts('ready')" style="padding: 18px; display: flex; align-items: center; gap: 14px;" title="Bấm để lọc: Đang chờ đóng">
                        <div style="width: 44px; height: 44px; border-radius: 10px; background: #dcfce7; color: #16a34a; display: flex; align-items: center; justify-content: center; font-size: 18px;">
                            <i class="fa-solid fa-file-circle-check"></i>
                        </div>
                        <div>
                            <h3 style="margin: 0; font-size: 20px; color: #16a34a;">${not empty readyToCompleteCount ? readyToCompleteCount : 0}</h3>
                            <p style="margin: 4px 0 0 0; color: var(--text-muted); font-size: 12px; font-weight: 600;">Đang chờ đóng</p>
                        </div>
                    </div>
                    <div class="card stat-card stat-card-clickable" onclick="filterContracts('renting')" style="padding: 18px; display: flex; align-items: center; gap: 14px;" title="Bấm để lọc: Chờ thu xe">
                        <div style="width: 44px; height: 44px; border-radius: 10px; background: #fef3c7; color: #d97706; display: flex; align-items: center; justify-content: center; font-size: 18px;">
                            <i class="fa-solid fa-clock-rotate-left"></i>
                        </div>
                        <div>
                            <h3 style="margin: 0; font-size: 20px; color: #d97706;">${not empty inRentingCount ? inRentingCount : 0}</h3>
                            <p style="margin: 4px 0 0 0; color: var(--text-muted); font-size: 12px; font-weight: 600;">Chờ thu xe</p>
                        </div>
                    </div>
                    <div class="card stat-card stat-card-clickable" onclick="filterContracts('completed')" style="padding: 18px; display: flex; align-items: center; gap: 14px;" title="Bấm để lọc: Hoàn tất">
                        <div style="width: 44px; height: 44px; border-radius: 10px; background: #f1f5f9; color: #475569; display: flex; align-items: center; justify-content: center; font-size: 18px;">
                            <i class="fa-solid fa-circle-check"></i>
                        </div>
                        <div>
                            <h3 style="margin: 0; font-size: 20px;">${not empty completedContractCount ? completedContractCount : 0}</h3>
                            <p style="margin: 4px 0 0 0; color: var(--text-muted); font-size: 12px; font-weight: 600;">Hoàn tất</p>
                        </div>
                    </div>
                </div>

                <!-- Table Card -->
                <div class="card">
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; flex-wrap: wrap; gap: 16px;">
                        <div>
                            <h2 style="font-size: 18px; margin: 0; white-space: nowrap;">Danh sách Hợp đồng thuê xe</h2>
                        </div>

                        <!-- Search Bar -->
                        <div style="position: relative; width: 340px;">
                            <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 13px;"></i>
                            <input type="text" id="contractSearchInput" class="form-control" 
                                   placeholder="Tìm kiếm theo mã Booking, biển số, tên KH..." 
                                   value="<c:out value="${searchBookingCode}" />"
                                   oninput="onContractSearchInput(this.value)"
                                   onkeyup="onContractSearchInput(this.value)"
                                   style="width: 100%; padding: 8px 32px 8px 34px; border: 1px solid var(--border); border-radius: 6px; font-size: 13px; outline: none; box-sizing: border-box;">
                            <button type="button" id="btnClearContractSearch" onclick="clearContractSearch()" 
                                    style="position: absolute; right: 10px; top: 50%; transform: translateY(-50%); background: none; border: none; color: #94a3b8; cursor: pointer; display: none; padding: 2px 4px; font-size: 13px;" title="Xóa tìm kiếm">
                                <i class="fa-solid fa-xmark"></i>
                            </button>
                        </div>

                        <!-- Filter Tabs -->
                        <div class="filter-tab-container">
                            <button type="button" class="filter-tab ${selectedFilter == 'ready' ? 'active' : ''}" data-filter="ready" onclick="filterContracts('ready', this)">
                                <i class="fa-solid fa-file-circle-check" style="color: #16a34a;"></i> Đang chờ đóng
                                <span class="filter-tab-badge" style="background: #dcfce7; color: #166534;">${not empty readyToCompleteCount ? readyToCompleteCount : 0}</span>
                            </button>
                            <button type="button" class="filter-tab ${selectedFilter == 'renting' ? 'active' : ''}" data-filter="renting" onclick="filterContracts('renting', this)">
                                <i class="fa-solid fa-clock-rotate-left" style="color: #d97706;"></i> Chờ thu xe
                                <span class="filter-tab-badge" style="background: #fef3c7; color: #92400e;">${not empty inRentingCount ? inRentingCount : 0}</span>
                            </button>
                            <button type="button" class="filter-tab ${selectedFilter == 'completed' ? 'active' : ''}" data-filter="completed" onclick="filterContracts('completed', this)">
                                <i class="fa-solid fa-circle-check" style="color: #475569;"></i> Hoàn tất
                                <span class="filter-tab-badge" style="background: #e2e8f0; color: #334155;">${not empty completedContractCount ? completedContractCount : 0}</span>
                            </button>
                        </div>
                    </div>

                    <div class="table-responsive">
                        <table style="width: 100%; border-collapse: collapse;">
                            <thead>
                                <tr style="border-bottom: 1px solid var(--border); text-align: left;">
                                    <th style="padding: 12px 14px;">Mã Booking</th>
                                    <th style="padding: 12px 14px;">Xe thuê</th>
                                    <th style="padding: 12px 14px;">Khách hàng</th>
                                    <th style="padding: 12px 14px;">Tiến độ trả xe</th>
                                    <th style="padding: 12px 14px;">Quyết toán cọc</th>
                                    <th style="padding: 12px 14px; text-align: right;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody id="contractsTableBody">
                                <c:choose>
                                    <c:when test="${not empty contractList}">
                                        <c:forEach items="${contractList}" var="c">
                                            <tr class="contract-row" 
                                                data-status="${c.booking.bookingStatus}"
                                                data-ready="${c.readyToComplete}"
                                                data-has-return="${c.hasReturn}"
                                                data-holding="${c.holdingTrafficFine}"
                                                data-booking-code="${c.booking.bookingCode}"
                                                data-search-text="<c:out value='${c.booking.bookingCode} ${c.vehicleName} ${c.licensePlate} ${c.customerName} ${c.customerPhone}' />"
                                                style="border-bottom: 1px solid var(--border);">
                                                <td style="padding: 14px;">
                                                    <strong><c:out value="${c.booking.bookingCode}" /></strong>
                                                    <c:if test="${not empty c.booking.createdAt}">
                                                        <div style="font-size: 11px; color: var(--text-muted); margin-top: 3px;">
                                                            <i class="fa-regular fa-clock" style="font-size: 10px;"></i> <fmt:formatDate value="${c.booking.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td style="padding: 14px;">
                                                    <div style="font-weight: 600; color: #0f172a;"><c:out value="${c.vehicleName}" /></div>
                                                    <div style="margin-top: 4px; display: flex; align-items: center; gap: 6px; flex-wrap: wrap;">
                                                        <c:choose>
                                                                                                                        <c:when test="${c.vehicleStatus == 'Available'}">
                                                                <span class="badge" style="background: #ecfdf5; color: #059669; border: 1px solid #a7f3d0; font-size: 11px; padding: 2px 8px; border-radius: 12px; font-weight: 600;">
                                                                    <i class="fa-solid fa-circle-check"></i> Xe sẵn sàng (Available)
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${not empty c.vehicleStatus}">
                                                                <span class="badge" style="background: #f1f5f9; color: #475569; border: 1px solid #cbd5e1; font-size: 11px; padding: 2px 8px; border-radius: 12px; font-weight: 600;">
                                                                    <i class="fa-solid fa-car"></i> Trạng thái xe: <c:out value="${c.vehicleStatus}" />
                                                                </span>
                                                            </c:when>
                                                        </c:choose>
                                                    </div>
                                                </td>
                                                <td style="padding: 14px;"><c:out value="${c.customerName}" /></td>
                                                <td style="padding: 14px;">
                                                    <c:choose>
                                                        <c:when test="${c.booking.bookingStatus == 'Completed'}">
                                                            <span class="badge badge-success"><i class="fa-solid fa-check"></i> Đã hoàn tất</span>
                                                        </c:when>
                                                        <c:when test="${c.hasReturn}">
                                                            <span class="badge badge-success" style="background: #ecfdf5; color: #059669; border: 1px solid #a7f3d0;">
                                                                <i class="fa-solid fa-circle-check"></i> Đã trả xe
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-warning" style="background: #fffbeb; color: #b45309; border: 1px solid #fde68a;">
                                                                <i class="fa-solid fa-car-side"></i> Đang thuê (Chưa trả)
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="padding: 14px;">
                                                    <span class="${c.settled ? 'settlement-status-done' : 'settlement-status-pending'}" style="font-weight: 500; font-size: 13px;">
                                                        <i class="fa-solid ${c.settled ? 'fa-check' : 'fa-hourglass-half'}"></i> <c:out value="${c.settlementStatus}" />
                                                    </span>
                                                </td>
                                                <td style="padding: 14px; text-align: right;">
                                                    <c:choose>
                                                        <%-- Hợp đồng đang chạy (InProgress) -> Chờ Staff thu xe / Duyệt sự cố / Đóng hợp đồng & Quyết toán cọc --%>
                                                        <c:when test="${c.booking.bookingStatus == 'InProgress'}">
                                                            <c:choose>
                                                                <c:when test="${!c.hasReturn}">
                                                                    <span class="badge" style="background: #f1f5f9; color: #64748b; border: 1px solid #cbd5e1; padding: 6px 12px; border-radius: 6px; font-size: 12px; font-weight: 500; display: inline-flex; align-items: center; gap: 6px;" title="Khách đang thuê xe. Cần Staff nghiệm thu xe trả tại trạm trước khi đóng hợp đồng.">
                                                                        <i class="fa-solid fa-clock-rotate-left"></i> Chờ Staff thu xe
                                                                    </span>
                                                                </c:when>
                                                                <c:when test="${c.pendingDamageCount > 0}">
                                                                    <a href="${pageContext.request.contextPath}/manager/incidents?action=list&status=Pending&bookingCode=${c.booking.bookingCode}" class="btn btn-sm" 
                                                                       style="background:#ea580c; color:#fff; border:none; padding:7px 12px; border-radius:6px; font-weight:600; text-decoration:none; display:inline-flex; align-items:center; gap:6px; font-size:12px;">
                                                                        <i class="fa-solid fa-triangle-exclamation"></i> Duyệt sự cố (${c.pendingDamageCount})
                                                                    </a>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <button type="button" class="btn btn-sm" 
                                                                            style="background:#16a34a; color:#fff; border:none; padding:8px 14px; border-radius:6px; font-weight:600; cursor:pointer;"
                                                                            data-booking-id="${c.booking.bookingId}"
                                                                            data-booking-code="${c.booking.bookingCode}"
                                                                            data-vehicle-model="<c:out value='${not empty c.vehicleModel ? c.vehicleModel : c.vehicleName}' />"
                                                                            data-license-plate="<c:out value='${c.licensePlate}' />"
                                                                            data-customer-name="<c:out value='${not empty c.customerFullName ? c.customerFullName : c.customerName}' />"
                                                                            data-customer-phone="<c:out value='${c.customerPhone}' />"
                                                                            data-has-return="${c.hasReturn}"
                                                                            data-pending-cases="${c.pendingDamageCount}"
                                                                            data-settled="${c.settled}"
                                                                            onclick="openCompleteContractModal(this)">
                                                                        <i class="fa-solid fa-file-circle-check"></i> Đóng hợp đồng
                                                                    </button>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>

                                                        <%-- Hợp đồng đã đóng (Completed) --%>
                                                        <c:when test="${c.booking.bookingStatus == 'Completed'}">
                                                            <span style="color: #16a34a; font-size: 13px; font-weight: 600;">
                                                                <i class="fa-solid fa-check-double"></i> Đã đóng HĐ
                                                            </span>
                                                        </c:when>

                                                        <c:otherwise>
                                                            <span style="color: #64748b; font-size: 13px;">
                                                                <c:out value="${c.booking.bookingStatus}" />
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                        <tr id="emptyFilterRow" style="display: none; border-bottom: 1px solid var(--border);">
                                            <td colspan="6" style="padding: 36px 20px; text-align: center; color: var(--text-muted);">
                                                <i class="fa-solid fa-filter-circle-xmark" style="font-size: 28px; margin-bottom: 10px; display: block; opacity: 0.6; color: #94a3b8;"></i>
                                                <span id="emptyFilterText" style="font-size: 14px; font-weight: 500;">Không có hợp đồng nào phù hợp với bộ lọc đã chọn.</span>
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <tr style="border-bottom: 1px solid var(--border);">
                                            <td colspan="6" style="padding: 32px; text-align: center; color: var(--text-muted);">
                                                <i class="fa-solid fa-inbox" style="font-size: 24px; margin-bottom: 8px; display: block;"></i>
                                                Hiện tại không có hợp đồng thuê xe nào trong hệ thống.
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <!-- MODAL ĐÓNG HỢP ĐỒNG THUÊ XE (COMPLETE RENTAL CONTRACT) -->
    <div id="completeContractModal" class="modal-overlay" style="display:none; z-index: 1050; align-items: flex-start; padding-top: 25px; padding-bottom: 25px;">
        <div style="background: white; border-radius: 16px; width: 880px; max-width: 95%; max-height: 90vh; overflow-y: auto; padding: 26px 30px; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);">
            <form id="completeContractForm" action="${pageContext.request.contextPath}/complete-contract" method="post" enctype="multipart/form-data" onsubmit="return handleCompleteSubmit(event)" style="margin:0;">
                <input type="hidden" name="bookingId" id="modalBookingId" value="">

                <!-- Modal Header -->
                <div style="display: flex; justify-content: space-between; align-items: flex-start; border-bottom: 1px solid #e2e8f0; padding-bottom: 14px; margin-bottom: 18px;">
                    <div>
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <h3 style="margin: 0; color: #0f172a; font-size: 20px; font-weight: 700; display: flex; align-items: center; gap: 8px;">
                                <i class="fa-solid fa-file-contract" style="color: #16a34a;"></i> Biên bản Nghiệm thu &amp; Đóng Hợp đồng
                            </h3>
                            <span id="mModalBadge" class="badge" style="background:#e0f2fe; color:#0369a1; font-weight:700; font-size:12px; padding:3px 10px; border-radius: 20px;">
                                Chờ đóng hợp đồng
                            </span>
                        </div>
                        <p style="margin: 4px 0 0 0; color: #64748b; font-size: 13px;">
                            Xem chi tiết tình trạng xe lúc bàn giao, lúc thu hồi và sự cố phát sinh trước khi đóng hợp đồng.
                        </p>
                    </div>
                    <button type="button" onclick="closeModal()" style="border: none; background: none; font-size: 26px; cursor: pointer; color: #94a3b8; line-height: 1; padding: 2px 6px;">&times;</button>
                </div>

                <!-- 1. Tóm tắt thông tin hợp đồng & khách hàng -->
                <div style="margin-bottom: 18px; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 14px 18px; font-size: 13px;">
                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 12px 18px;">
                        <div>
                            <span style="color: #64748b; display: block; font-size: 11px; text-transform: uppercase; font-weight: 700;">Mã Booking</span>
                            <span id="mBookingCode" style="color: #2563eb; font-weight: 800; font-family: monospace; font-size: 15px;"></span>
                        </div>
                        <div>
                            <span style="color: #64748b; display: block; font-size: 11px; text-transform: uppercase; font-weight: 700;">Phương tiện</span>
                            <span id="mVehicleModel" style="font-weight: 700; color: #0f172a;"></span>
                            <span id="mLicensePlate" class="badge" style="background: #e0f2fe; color: #0369a1; font-weight: 700; font-size: 12px; padding: 2px 8px; margin-left: 6px;"></span>
                            <div id="mVehicleStatusBadge" style="margin-top: 5px; font-size: 11.5px;"></div>
                        </div>
                        <div>
                            <span style="color: #64748b; display: block; font-size: 11px; text-transform: uppercase; font-weight: 700;">Khách hàng</span>
                            <span id="mCustomerName" style="font-weight: 700; color: #0f172a;"></span>
                            <span id="mCustomerPhone" style="color: #475569; font-size: 12px; display: block;"></span>
                        </div>
                        <div>
                            <span style="color: #64748b; display: block; font-size: 11px; text-transform: uppercase; font-weight: 700;">Thời gian thuê</span>
                            <span id="mRentalDuration" style="font-weight: 600; color: #334155; font-size: 12.5px;"></span>
                        </div>
                    </div>
                </div>

                <!-- 2. Phần 1: Chi tiết xe lúc giao (Biên bản bàn giao - Check-in) -->
                <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; margin-bottom: 18px; box-shadow: 0 1px 3px rgba(0,0,0,0.03);">
                    <div style="background: linear-gradient(to right, #eff6ff, #f8fafc); border-bottom: 1px solid #dbeafe; padding: 11px 16px; display: flex; justify-content: space-between; align-items: center;">
                        <div style="font-weight: 700; color: #1e40af; font-size: 13.5px; display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-car-side"></i> 1. Chi tiết xe lúc giao (Biên bản bàn giao - Check-in)
                        </div>
                        <span id="badgePreStatus" class="badge" style="background: #ecfdf5; color: #059669; font-weight: 700; font-size: 11.5px; padding: 3px 9px; border-radius: 20px; border: 1px solid #a7f3d0;">
                            <i class="fa-solid fa-circle-check"></i> Đã bàn giao xe
                        </span>
                    </div>
                    <div id="contentPreHandover" style="padding: 14px 16px;">
                        <div style="text-align: center; padding: 14px; color: #64748b;">
                            <i class="fa-solid fa-spinner fa-spin"></i> Đang tải dữ liệu bàn giao...
                        </div>
                    </div>
                </div>

                <!-- 3. Phần 2: Chi tiết xe lúc trả (Biên bản thu hồi - Check-out) -->
                <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; margin-bottom: 18px; box-shadow: 0 1px 3px rgba(0,0,0,0.03);">
                    <div style="background: linear-gradient(to right, #ecfdf5, #f8fafc); border-bottom: 1px solid #d1fae5; padding: 11px 16px; display: flex; justify-content: space-between; align-items: center;">
                        <div style="font-weight: 700; color: #065f46; font-size: 13.5px; display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-file-circle-check"></i> 2. Chi tiết xe lúc trả (Biên bản thu hồi - Check-out)
                        </div>
                        <span id="badgeReturnStatus" class="badge" style="background: #ecfdf5; color: #059669; font-weight: 700; font-size: 11.5px; padding: 3px 9px; border-radius: 20px; border: 1px solid #a7f3d0;">
                            <i class="fa-solid fa-circle-check"></i> Đã thu hồi xe
                        </span>
                    </div>
                    <div id="contentReturn" style="padding: 14px 16px;">
                        <div style="text-align: center; padding: 14px; color: #64748b;">
                            <i class="fa-solid fa-spinner fa-spin"></i> Đang tải dữ liệu thu hồi xe...
                        </div>
                    </div>
                </div>

                <!-- 4. Phần 3: Sự cố & Hư hại phát sinh trong chuyến đi -->
                <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; margin-bottom: 18px; box-shadow: 0 1px 3px rgba(0,0,0,0.03);">
                    <div style="background: linear-gradient(to right, #fff1f2, #f8fafc); border-bottom: 1px solid #ffe4e6; padding: 11px 16px; display: flex; justify-content: space-between; align-items: center;">
                        <div style="font-weight: 700; color: #9f1239; font-size: 13.5px; display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-triangle-exclamation"></i> 3. Sự cố &amp; Hư hại trong thời gian thuê
                        </div>
                        <span id="badgeDamageStatus" class="badge" style="font-weight: 700; font-size: 11.5px; padding: 3px 9px; border-radius: 20px;"></span>
                    </div>
                    <div id="contentDamage" style="padding: 14px 16px;">
                        <div style="text-align: center; padding: 14px; color: #64748b;">
                            <i class="fa-solid fa-spinner fa-spin"></i> Đang tải dữ liệu sự cố &amp; ảnh...
                        </div>
                    </div>
                </div>

                <!-- 5. Phần 4: Tóm tắt chi phí & Hoàn cọc tự động -->
                <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; margin-bottom: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.03);">
                    <div style="background: #f8fafc; border-bottom: 1px solid #e2e8f0; padding: 11px 16px; display: flex; justify-content: space-between; align-items: center;">
                        <div style="font-weight: 700; color: #334155; font-size: 13.5px; display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-receipt text-indigo-600"></i> 4. Tổng kết chi phí &amp; Hoàn cọc tự động
                        </div>
                        <span class="badge" style="background:#e0f2fe; color:#0369a1; font-weight:700; font-size:11.5px; padding:3px 9px; border-radius:20px;">
                            <i class="fa-solid fa-bolt"></i> Tự động đối soát
                        </span>
                    </div>
                    <div id="contentSettlement" style="padding: 14px 16px;">
                        <div style="text-align: center; padding: 14px; color: #64748b;">
                            <i class="fa-solid fa-spinner fa-spin"></i> Đang tải thông tin tài chính...
                        </div>
                    </div>
                </div>

                <!-- Modal Footer -->
                <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 14px; border-top: 1px solid #e2e8f0; padding-top: 16px;">
                    <div id="modalFooterNote" style="font-size: 12.5px; color: #15803d; display: flex; align-items: center; gap: 8px;">
                        <i class="fa-solid fa-circle-check" style="color: #16a34a; font-size: 16px;"></i>
                        <span>Đủ điều kiện đóng hợp đồng. Phương tiện sẽ tự động chuyển về trạng thái Sẵn sàng (Available).</span>
                    </div>
                    <div style="display: flex; gap: 10px;">
                        <button type="button" class="btn btn-outline" onclick="closeModal()" 
                                style="padding: 9px 18px; border: 1px solid #cbd5e1; border-radius: 8px; cursor: pointer; background: #fff; font-weight: 600; color: #475569; font-size: 13px;">
                            Hủy bỏ
                        </button>
                        <button type="submit" id="btnConfirmComplete" class="btn btn-primary" 
                                style="padding: 9px 22px; background: #16a34a; border: 1px solid #16a34a; border-radius: 8px; color: #fff; font-weight: 700; font-size: 13.5px; cursor: pointer; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 2px 6px rgba(22, 163, 74, 0.3);">
                            <i class="fa-solid fa-file-circle-check"></i> Xác nhận Đóng hợp đồng
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>



    <!-- Lightbox Modal phóng to ảnh tổn thất -->
    <div id="damagePhotoLightbox" class="modal-overlay" style="display:none; z-index: 9999;" onclick="closeDamageLightbox()">
        <div style="position: relative; max-width: 90%; max-height: 90%; text-align: center;" onclick="event.stopPropagation()">
            <img id="lightboxImg" src="" style="max-width: 100%; max-height: 80vh; border-radius: 8px; box-shadow: 0 10px 30px rgba(0,0,0,0.6); object-fit: contain;">
            <div id="lightboxCaption" style="color: #fff; margin-top: 10px; font-size: 14px; font-weight: 600;"></div>
            <button type="button" onclick="closeDamageLightbox()" style="position: absolute; top: -14px; right: -14px; background: #fff; color: #111; border: none; border-radius: 50%; width: 32px; height: 32px; font-size: 18px; cursor: pointer; font-weight: bold; box-shadow: 0 2px 8px rgba(0,0,0,0.3);">&times;</button>
        </div>
    </div>

    <script>
    /**
     * Lọc nhanh bảng hợp đồng theo tab hoặc thẻ thống kê
     */
    function filterContracts(filterType, btn) {
        if (!filterType || filterType === 'all') filterType = 'ready';

        // 1. Cập nhật giao diện tab active
        var tabs = document.querySelectorAll('.filter-tab');
        var foundBtn = false;
        tabs.forEach(function (tab) {
            var tabFilter = tab.getAttribute('data-filter');
            if (btn && tab === btn) {
                tab.classList.add('active');
                foundBtn = true;
            } else if (!btn && tabFilter === filterType) {
                tab.classList.add('active');
                foundBtn = true;
            } else {
                tab.classList.remove('active');
            }
        });

        if (!foundBtn && tabs.length > 0) {
            tabs.forEach(function (tab) {
                if (tab.getAttribute('data-filter') === filterType) {
                    tab.classList.add('active');
                }
            });
        }

        // Lấy từ khóa tìm kiếm mã booking
        var query = '';
        var searchInput = document.getElementById('contractSearchInput');
        if (searchInput) {
            query = (searchInput.value || '').trim().toLowerCase();
            var clearBtn = document.getElementById('btnClearContractSearch');
            if (clearBtn) {
                clearBtn.style.display = query ? 'block' : 'none';
            }
        }

        // 2. Lọc các hàng trong bảng
        var rows = document.querySelectorAll('.contract-row');
        var visibleCount = 0;

        rows.forEach(function (row) {
            var status = (row.getAttribute('data-status') || '').trim();
            var ready = row.getAttribute('data-ready') === 'true';
            var hasReturn = row.getAttribute('data-has-return') === 'true';
            var bookingCode = (row.getAttribute('data-booking-code') || '').toLowerCase();
            var searchText = (row.getAttribute('data-search-text') || row.textContent || '').toLowerCase();

            var shouldShowFilter = false;
            if (filterType === 'ready') {
                shouldShowFilter = (ready || hasReturn) && status !== 'Completed';
            } else if (filterType === 'renting') {
                shouldShowFilter = (!hasReturn && status !== 'Completed');
            } else if (filterType === 'completed') {
                shouldShowFilter = (status === 'Completed');
            }

            var matchSearch = !query || searchText.indexOf(query) !== -1;

            if (shouldShowFilter && matchSearch) {
                row.style.display = '';
                visibleCount++;
            } else {
                row.style.display = 'none';
            }
        });

        // 3. Hiển thị thông báo nếu không có dòng nào phù hợp
        var emptyRow = document.getElementById('emptyFilterRow');
        var emptyText = document.getElementById('emptyFilterText');
        if (emptyRow) {
            emptyRow.style.display = (visibleCount === 0 && rows.length > 0) ? '' : 'none';
            if (emptyText) {
                if (query) {
                    emptyText.textContent = 'Không tìm thấy hợp đồng nào khớp với từ khóa tìm kiếm "' + query + '".';
                } else {
                    emptyText.textContent = 'Không có hợp đồng nào phù hợp với bộ lọc đã chọn.';
                }
            }
        }

        // 4. Đồng bộ URL query parameter không tải lại trang
        try {
            var currentUrl = new URL(window.location.href);
            currentUrl.searchParams.set('filter', filterType);
            if (query) {
                currentUrl.searchParams.set('bookingCode', query);
            } else {
                currentUrl.searchParams.delete('bookingCode');
            }
            window.history.replaceState(null, '', currentUrl.toString());
        } catch (e) {}
    }

    function onContractSearchInput(val) {
        var activeTab = document.querySelector('.filter-tab.active');
        var currentFilter = activeTab ? activeTab.getAttribute('data-filter') : 'ready';
        filterContracts(currentFilter);
    }

    function clearContractSearch() {
        var searchInput = document.getElementById('contractSearchInput');
        if (searchInput) {
            searchInput.value = '';
            onContractSearchInput('');
            searchInput.focus();
        }
    }

    window.filterContracts = filterContracts;
    window.onContractSearchInput = onContractSearchInput;
    window.clearContractSearch = clearContractSearch;

    function initContractFilters() {
        // Gắn sự kiện click trực tiếp cho tất cả button filter-tab
        document.querySelectorAll('.filter-tab').forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                e.preventDefault();
                var filter = this.getAttribute('data-filter');
                filterContracts(filter, this);
            });
        });

        // Khởi tạo filter từ server attribute hoặc query parameter
        var initialFilter = '${selectedFilter}';
        if (!initialFilter || initialFilter === '' || initialFilter === 'all') {
            try {
                var params = new URLSearchParams(window.location.search);
                initialFilter = params.get('filter') || 'ready';
            } catch (err) {
                initialFilter = 'ready';
            }
        }
        filterContracts(initialFilter);

        // Tự động mở modal Đóng hợp đồng nếu được điều hướng từ duyệt sự cố
        try {
            var urlParams = new URLSearchParams(window.location.search);
            var autoOpen = urlParams.get('autoOpen');
            var targetCode = urlParams.get('bookingCode');
            if (autoOpen === 'true' && targetCode) {
                setTimeout(function () {
                    var rows = document.querySelectorAll('.contract-row');
                    var targetRow = null;
                    rows.forEach(function (r) {
                        var bCode = (r.getAttribute('data-booking-code') || '').trim();
                        if (bCode.toLowerCase() === targetCode.toLowerCase()) {
                            targetRow = r;
                        }
                    });
                    if (targetRow) {
                        var openBtn = targetRow.querySelector('button[onclick*="openCompleteContractModal"]');
                        if (openBtn) {
                            openBtn.click();
                        }
                    }
                    if (window.history && window.history.replaceState) {
                        var cleanUrl = new URL(window.location.href);
                        cleanUrl.searchParams.delete('autoOpen');
                        window.history.replaceState(null, '', cleanUrl.toString());
                    }
                }, 300);
            }
        } catch (e) {
            console.error('Error auto-opening contract modal:', e);
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initContractFilters);
    } else {
        initContractFilters();
    }
    window.contextPath = '${pageContext.request.contextPath}';
    </script>
    <script src="${pageContext.request.contextPath}/js/manager-settlements.js?v=<%= System.currentTimeMillis() %>"></script>
</body>
</html>
