<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Xe Gia hạn Thuê - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <style>
        .stat-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        .stat-card {
            background: #fff;
            border: 1px solid var(--border, #e2e8f0);
            border-radius: 12px;
            padding: 18px 20px;
            display: flex;
            align-items: center;
            gap: 16px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }
        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            flex-shrink: 0;
        }
        .stat-icon.blue { background: #eff6ff; color: #2563eb; }
        .stat-icon.green { background: #f0fdf4; color: #16a34a; }
        .stat-icon.purple { background: #faf5ff; color: #9333ea; }
        .stat-icon.orange { background: #fff7ed; color: #ea580c; }
        .stat-info .stat-value {
            font-size: 20px;
            font-weight: 700;
            color: #0f172a;
            line-height: 1.2;
        }
        .stat-info .stat-label {
            font-size: 12.5px;
            color: #64748b;
            margin-top: 4px;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 4px 10px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
        }
        .badge-auto-approved {
            background: #dcfce7;
            color: #15803d;
            border: 1px solid #bbf7d0;
        }
        .badge-in-progress {
            background: #dbeafe;
            color: #1d4ed8;
            border: 1px solid #bfdbfe;
        }
        .badge-completed {
            background: #f1f5f9;
            color: #475569;
            border: 1px solid #cbd5e1;
        }

        .plate-badge {
            display: inline-block;
            background: #fff;
            border: 1.5px solid #0f172a;
            color: #0f172a;
            font-family: monospace;
            font-weight: 800;
            font-size: 12px;
            padding: 2px 7px;
            border-radius: 4px;
            letter-spacing: 0.5px;
        }

        .shift-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            padding: 6px 10px;
            border-radius: 6px;
            font-size: 12.5px;
        }

        .btn-view-detail {
            background: #f8fafc;
            color: #0f172a;
            border: 1px solid #cbd5e1;
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s;
        }
        .btn-view-detail:hover {
            background: #0f172a;
            color: #fff;
            border-color: #0f172a;
        }

        /* Modal */
        .modal-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(3px);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 1000;
            padding: 20px;
        }
        .modal-overlay.show { display: flex; }
        .modal-box {
            background: #fff;
            width: 100%;
            max-width: 680px;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.2);
            animation: fadeIn 0.15s ease-out;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: scale(0.97); }
            to { opacity: 1; transform: scale(1); }
        }
        .modal-box-header {
            padding: 16px 20px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #f8fafc;
        }
        .modal-box-body { padding: 22px; max-height: 80vh; overflow-y: auto; }
        .modal-box-footer {
            padding: 14px 20px;
            border-top: 1px solid #e2e8f0;
            background: #f8fafc;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }
        .detail-section {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 14px 16px;
            margin-bottom: 16px;
        }
        .detail-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
            font-size: 13.5px;
        }
        .detail-row:last-child { margin-bottom: 0; }
        .detail-row .label { color: #64748b; font-weight: 500; }
        .detail-row .val { color: #0f172a; font-weight: 600; text-align: right; }
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <c:set var="managerPage" value="extensions"/>
        <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

        <!-- Main Content -->
        <main class="main-content">
            <header class="topbar">
                <div class="page-title" style="margin:0; font-size: 20px; font-weight: 700;">
                    <i class="fa-solid fa-clock-rotate-left" style="color:#2563eb; margin-right: 8px;"></i> Quản lý Xe Gia hạn Thuê
                </div>
                <div class="user-info">
                    <span><c:out value="${sessionScope.user.fullName}" /></span>
                    <div class="user-avatar" style="background:#111;">M</div>
                </div>
            </header>

            <div class="content-wrapper">
                <!-- Flash messages -->
                <c:if test="${not empty successMessage}">
                    <div class="alert-box alert-success" style="padding: 12px 18px; border-radius: 8px; margin-bottom: 20px; background: #f0fdf4; color: #16a34a; border: 1px solid #bbf7d0; display: flex; align-items: center; gap: 10px;">
                        <i class="fa-solid fa-circle-check"></i>
                        <span><c:out value="${successMessage}" /></span>
                    </div>
                </c:if>
                <c:if test="${not empty errorMessage}">
                    <div class="alert-box alert-danger" style="padding: 12px 18px; border-radius: 8px; margin-bottom: 20px; background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; display: flex; align-items: center; gap: 10px;">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                        <span><c:out value="${errorMessage}" /></span>
                    </div>
                </c:if>

                <!-- Stat Cards Overview -->
                <div class="stat-grid">
                    <div class="stat-card">
                        <div class="stat-icon blue">
                            <i class="fa-solid fa-car-side"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value">${totalExtensions}</div>
                            <div class="stat-label">Tổng lượt xe gia hạn</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon green">
                            <i class="fa-solid fa-route"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value">${inProgressCount}</div>
                            <div class="stat-label">Xe đang trong hạn gia hạn</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon orange">
                            <i class="fa-solid fa-hand-holding-dollar"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value">
                                <fmt:formatNumber value="${totalExtraAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0" />
                            </div>
                            <div class="stat-label">Tổng phụ phí gia hạn trừ cọc</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon purple">
                            <i class="fa-solid fa-calendar-plus"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value">+${totalExtraHours} giờ</div>
                            <div class="stat-label">Tổng thời gian gia hạn thêm</div>
                        </div>
                    </div>
                </div>

                <!-- Main Data Card -->
                <div class="card" style="background:#fff; border: 1px solid var(--border, #e2e8f0); border-radius: 12px; padding: 24px;">
                    
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 22px; flex-wrap: wrap; gap: 16px;">
                        <div>
                            <h2 style="font-size: 19px; margin: 0 0 4px 0; font-weight: 700; color: #0f172a;">
                                Danh sách xe đã gia hạn chuyến đi (Tự động xác nhận)
                            </h2>
                            <p style="margin: 0; color: #64748b; font-size: 13px;">
                                Các xe được hệ thống tự động xác nhận dời hạn trả. Tiền thuê thêm sẽ được khấu trừ vào tiền cọc khi nghiệm thu trả xe.
                            </p>
                        </div>

                        <!-- Search Form -->
                        <form method="get" action="${pageContext.request.contextPath}/manager/extensions" style="display: flex; gap: 8px; align-items: center;">
                            <input type="hidden" name="status" value="${currentStatus}">
                            <div style="position: relative;">
                                <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 12px; top: 11px; color: #94a3b8; font-size: 13px;"></i>
                                <input type="text" name="keyword" value="${fn:escapeXml(keyword)}" 
                                       placeholder="Tìm Booking, biển số, xe, khách..." 
                                       style="padding: 8px 14px 8px 34px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; width: 250px;">
                            </div>
                            <button type="submit" class="btn btn-sm" style="background: #0f172a; color: #fff; padding: 8px 14px; border-radius: 6px; font-weight: 600; cursor: pointer; border: none;">
                                Tìm
                            </button>
                            <c:if test="${not empty keyword}">
                                <a href="${pageContext.request.contextPath}/manager/extensions?status=${currentStatus}" 
                                   style="color: #64748b; font-size: 12px; text-decoration: underline; margin-left: 4px;">Xóa lọc</a>
                            </c:if>
                        </form>
                    </div>

                    <!-- Filter Tabs -->
                    <div style="display: flex; gap: 8px; margin-bottom: 18px; border-bottom: 1px solid #e2e8f0; padding-bottom: 12px;">
                        <a href="${pageContext.request.contextPath}/manager/extensions?status=all${not empty keyword ? '&keyword='.concat(keyword) : ''}" 
                           class="btn btn-sm" 
                           style="padding: 7px 14px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600; ${currentStatus == 'all' ? 'background: #0f172a; color: #fff;' : 'background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0;'}">
                            Tất cả (${totalExtensions})
                        </a>
                        <a href="${pageContext.request.contextPath}/manager/extensions?status=in_progress${not empty keyword ? '&keyword='.concat(keyword) : ''}" 
                           class="btn btn-sm" 
                           style="padding: 7px 14px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600; ${currentStatus == 'in_progress' ? 'background: #2563eb; color: #fff;' : 'background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0;'}">
                            <i class="fa-solid fa-spinner"></i> Đang thuê (${inProgressCount})
                        </a>
                        <a href="${pageContext.request.contextPath}/manager/extensions?status=completed${not empty keyword ? '&keyword='.concat(keyword) : ''}" 
                           class="btn btn-sm" 
                           style="padding: 7px 14px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600; ${currentStatus == 'completed' ? 'background: #0f172a; color: #fff;' : 'background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0;'}">
                            <i class="fa-solid fa-check-double"></i> Đã trả xe (${completedCount})
                        </a>
                    </div>

                    <!-- Table of Extended Vehicles -->
                    <div class="table-responsive" style="overflow-x: auto;">
                        <table style="width: 100%; border-collapse: collapse; font-size: 13.5px;">
                            <thead>
                                <tr style="border-bottom: 2px solid #e2e8f0; text-align: left; background: #f8fafc; color: #475569;">
                                    <th style="padding: 12px 14px;">Xe thuê &amp; Biển số</th>
                                    <th style="padding: 12px 14px;">Khách hàng thuê</th>
                                    <th style="padding: 12px 14px;">Lịch trình &amp; Dời hạn trả</th>
                                    <th style="padding: 12px 14px;">Thời gian thêm</th>
                                    <th style="padding: 12px 14px;">Phí thuê phát sinh</th>
                                    <th style="padding: 12px 14px;">Trạng thái</th>
                                    <th style="padding: 12px 14px; text-align: right;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty extensions}">
                                        <c:forEach items="${extensions}" var="ext">
                                            <tr style="border-bottom: 1px solid #f1f5f9; transition: background 0.15s;" onmouseover="this.style.background='#f8fafc'" onmouseout="this.style.background='transparent'">
                                                <!-- Xe & Booking -->
                                                <td style="padding: 14px;">
                                                    <div style="font-weight: 700; color: #0f172a; font-size: 14px;">${ext.carName}</div>
                                                    <div style="display: flex; align-items: center; gap: 8px; margin-top: 4px;">
                                                        <span class="plate-badge">${ext.licensePlate}</span>
                                                        <span style="font-family: monospace; color: #2563eb; font-weight: 700; font-size: 12px;">#${ext.bookingCode}</span>
                                                    </div>
                                                </td>

                                                <!-- Customer Info -->
                                                <td style="padding: 14px;">
                                                    <div style="font-weight: 600; color: #0f172a;">${ext.customerName}</div>
                                                    <div style="font-size: 12.5px; color: #64748b; margin-top: 2px;">
                                                        <i class="fa-solid fa-phone" style="font-size: 11px;"></i> ${ext.customerPhone}
                                                    </div>
                                                    <c:if test="${not empty ext.customerEmail}">
                                                        <div style="font-size: 11.5px; color: #94a3b8;">${ext.customerEmail}</div>
                                                    </c:if>
                                                </td>

                                                <!-- Schedule shift -->
                                                <td style="padding: 14px;">
                                                    <div class="shift-badge">
                                                        <span style="color: #64748b;">
                                                            <fmt:formatDate value="${ext.initialReturnDateTime}" pattern="dd/MM HH:mm" />
                                                        </span>
                                                        <i class="fa-solid fa-arrow-right-long" style="color: #2563eb; font-size: 11px;"></i>
                                                        <span style="color: #2563eb; font-weight: 700;">
                                                            <fmt:formatDate value="${ext.requestedReturnDateTime}" pattern="dd/MM HH:mm" />
                                                        </span>
                                                    </div>
                                                    <div style="font-size: 11.5px; color: #94a3b8; margin-top: 4px;">
                                                        Gia hạn lúc: <fmt:formatDate value="${ext.requestedAt}" pattern="dd/MM/yyyy HH:mm" />
                                                    </div>
                                                </td>

                                                <!-- Extension details -->
                                                <td style="padding: 14px;">
                                                    <div style="font-weight: 700; color: #0f172a; font-size: 14px;">
                                                        +${ext.durationDisplay}
                                                    </div>
                                                    <c:if test="${not empty ext.customerNote}">
                                                        <div style="font-size: 11.5px; color: #64748b; margin-top: 3px; max-width: 170px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="${ext.customerNote}">
                                                            <i class="fa-regular fa-comment-dots"></i> "${ext.customerNote}"
                                                        </div>
                                                    </c:if>
                                                </td>

                                                <!-- Amount -->
                                                <td style="padding: 14px;">
                                                    <div style="font-weight: 700; color: #16a34a; font-size: 14.5px;">
                                                        +<fmt:formatNumber value="${ext.extraAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0" />
                                                    </div>
                                                    <div style="font-size: 11px; color: #64748b; margin-top: 2px;">
                                                        Trừ cọc khi trả xe
                                                    </div>
                                                </td>

                                                <!-- Status badges -->
                                                <td style="padding: 14px;">
                                                    <div style="margin-bottom: 4px;">
                                                        <span class="badge badge-auto-approved">
                                                            <i class="fa-solid fa-bolt"></i> Tự động xác nhận
                                                        </span>
                                                    </div>
                                                    <div>
                                                        <c:choose>
                                                            <c:when test="${ext.status == 'Cancelled'}">
                                                                <span class="badge" style="background: #f1f5f9; color: #64748b; border: 1px solid #cbd5e1;">
                                                                    <i class="fa-solid fa-ban"></i> Đã hủy
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${ext.bookingStatus == 'InProgress'}">
                                                                <span class="badge badge-in-progress">
                                                                    <i class="fa-solid fa-car"></i> Đang thuê
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${ext.bookingStatus == 'Completed'}">
                                                                <span class="badge badge-completed">
                                                                    <i class="fa-solid fa-circle-check"></i> Đã trả xe
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge badge-completed">${ext.bookingStatus}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>

                                                <!-- Action -->
                                                <td style="padding: 14px; text-align: right;">
                                                    <button type="button" class="btn-view-detail" 
                                                            onclick="showExtensionDetail(
                                                                '${ext.extensionId}',
                                                                '${fn:escapeXml(ext.carName)}',
                                                                '${ext.licensePlate}',
                                                                '${ext.bookingCode}',
                                                                '${fn:escapeXml(ext.customerName)}',
                                                                '${ext.customerPhone}',
                                                                '${fn:escapeXml(ext.customerEmail)}',
                                                                '${ext.citizenId}',
                                                                '<fmt:formatDate value="${ext.pickupDateTime}" pattern="dd/MM/yyyy HH:mm" />',
                                                                '<fmt:formatDate value="${ext.initialReturnDateTime}" pattern="dd/MM/yyyy HH:mm" />',
                                                                '<fmt:formatDate value="${ext.requestedReturnDateTime}" pattern="dd/MM/yyyy HH:mm" />',
                                                                '+${ext.durationDisplay}',
                                                                '<fmt:formatNumber value="${ext.extraAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0" />',
                                                                '<fmt:formatDate value="${ext.requestedAt}" pattern="dd/MM/yyyy HH:mm" />',
                                                                '${fn:escapeXml(ext.customerNote)}',
                                                                '${ext.bookingStatus}'
                                                            )">
                                                        <i class="fa-regular fa-eye"></i> Chi tiết
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="7" style="text-align: center; padding: 48px 20px; color: #94a3b8;">
                                                <i class="fa-solid fa-clock-rotate-left" style="font-size: 38px; margin-bottom: 12px; display: block; color: #cbd5e1;"></i>
                                                <div style="font-size: 15px; font-weight: 600; color: #64748b; margin-bottom: 4px;">Chưa có phương tiện nào gia hạn chuyến đi</div>
                                                <div style="font-size: 13px;">Khi khách hàng thực hiện gia hạn thêm thời gian thuê xe trên cổng khách hàng, xe sẽ được tự động cập nhật và hiển thị tại đây.</div>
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

    <!-- Extension Detail Modal -->
    <div id="detailModal" class="modal-overlay" onclick="handleDetailOverlay(event)">
        <div class="modal-box">
            <div class="modal-box-header">
                <h3 style="margin: 0; font-size: 16px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px;">
                    <i class="fa-solid fa-circle-info" style="color: #2563eb;"></i>
                    Chi tiết Hồ sơ Gia hạn #<span id="dtlExtId">-</span>
                </h3>
                <button type="button" onclick="closeDetailModal()" style="background: none; border: none; font-size: 18px; color: #94a3b8; cursor: pointer;">
                    <i class="fa-solid fa-xmark"></i>
                </button>
            </div>
            
            <div class="modal-box-body">
                <!-- Vehicle & Customer Section -->
                <div class="detail-section">
                    <div style="font-weight: 700; color: #0f172a; font-size: 14px; margin-bottom: 10px; display: flex; align-items: center; gap: 6px;">
                        <i class="fa-solid fa-car" style="color: #2563eb;"></i> Thông tin Phương tiện &amp; Người thuê
                    </div>
                    <div class="detail-row">
                        <span class="label">Xe thuê:</span>
                        <span class="val" id="dtlCarName">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Biển số xe:</span>
                        <span class="val"><span class="plate-badge" id="dtlPlate">-</span></span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Mã đơn đặt xe:</span>
                        <span class="val" id="dtlBookingCode" style="color: #2563eb;">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Khách hàng thuê xe:</span>
                        <span class="val" id="dtlCustomerName">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Số điện thoại liên hệ:</span>
                        <span class="val" id="dtlCustomerPhone">-</span>
                    </div>
                    <div class="detail-row" id="dtlEmailRow">
                        <span class="label">Email khách hàng:</span>
                        <span class="val" id="dtlCustomerEmail">-</span>
                    </div>
                </div>

                <!-- Schedule & Extension Details -->
                <div class="detail-section">
                    <div style="font-weight: 700; color: #0f172a; font-size: 14px; margin-bottom: 10px; display: flex; align-items: center; gap: 6px;">
                        <i class="fa-solid fa-calendar-check" style="color: #16a34a;"></i> Lịch trình &amp; Thời gian gia hạn
                    </div>
                    <div class="detail-row">
                        <span class="label">Thời điểm nhận xe:</span>
                        <span class="val" id="dtlPickupTime">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Hạn trả ban đầu:</span>
                        <span class="val" id="dtlInitialReturn" style="color: #64748b;">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Hạn trả mới sau gia hạn:</span>
                        <span class="val" id="dtlNewReturn" style="color: #2563eb; font-size: 14px; font-weight: 700;">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Thời gian thuê thêm:</span>
                        <span class="val" id="dtlDuration" style="font-weight: 700;">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Thời điểm hệ thống xác nhận:</span>
                        <span class="val" id="dtlRequestedAt">-</span>
                    </div>
                    <div class="detail-row">
                        <span class="label">Trạng thái chuyến đi:</span>
                        <span class="val" id="dtlBookingStatus">-</span>
                    </div>
                </div>

                <!-- Financial settlement info -->
                <div class="detail-section" style="background: #f0fdf4; border-color: #bbf7d0;">
                    <div style="font-weight: 700; color: #166534; font-size: 14px; margin-bottom: 8px; display: flex; align-items: center; justify-content: space-between;">
                        <span><i class="fa-solid fa-coins"></i> Phí thuê phát sinh:</span>
                        <span id="dtlExtraAmount" style="font-size: 16px; font-weight: 800; color: #15803d;">-</span>
                    </div>
                    <p style="margin: 0; font-size: 12.5px; color: #166534; line-height: 1.5;">
                        <i class="fa-solid fa-circle-check"></i> Khoản phí này đã được hệ thống tự động xác nhận và ghi nhận vào phụ thu của hợp đồng. Nhân viên làm thủ tục thu hồi xe sẽ đối soát và <strong>khấu trừ trực tiếp vào tiền cọc hoàn trả</strong> cho khách hàng.
                    </p>
                </div>

                <!-- Customer Note -->
                <div id="dtlNoteWrapper" class="detail-section" style="display: none; background: #fff;">
                    <div style="font-size: 12.5px; color: #64748b; font-weight: 600; margin-bottom: 4px;">Lý do gia hạn của khách hàng:</div>
                    <div id="dtlCustomerNote" style="font-size: 13.5px; color: #0f172a; font-style: italic;"></div>
                </div>
            </div>

            <div class="modal-box-footer">
                <button type="button" class="btn" style="background: #0f172a; color: #fff; padding: 8px 18px; border-radius: 6px; font-weight: 600; cursor: pointer; border: none;" onclick="closeDetailModal()">
                    Đóng
                </button>
            </div>
        </div>
    </div>

    <script>
        function showExtensionDetail(extId, carName, plate, code, custName, phone, email, citizenId, pickup, initialReturn, newReturn, duration, fee, reqAt, note, bookingStatus) {
            document.getElementById('dtlExtId').innerText = extId;
            document.getElementById('dtlCarName').innerText = carName;
            document.getElementById('dtlPlate').innerText = plate;
            document.getElementById('dtlBookingCode').innerText = '#' + code;
            document.getElementById('dtlCustomerName').innerText = custName;
            document.getElementById('dtlCustomerPhone').innerText = phone;
            
            if (email && email.trim() !== '') {
                document.getElementById('dtlCustomerEmail').innerText = email;
                document.getElementById('dtlEmailRow').style.display = 'flex';
            } else {
                document.getElementById('dtlEmailRow').style.display = 'none';
            }

            document.getElementById('dtlPickupTime').innerText = pickup || 'Chưa cập nhật';
            document.getElementById('dtlInitialReturn').innerText = initialReturn || '-';
            document.getElementById('dtlNewReturn').innerText = newReturn || '-';
            document.getElementById('dtlDuration').innerText = duration;
            document.getElementById('dtlExtraAmount').innerText = fee;
            document.getElementById('dtlRequestedAt').innerText = reqAt;

            let statusText = bookingStatus;
            if (bookingStatus === 'InProgress') statusText = 'Đang thuê (Gia hạn)';
            else if (bookingStatus === 'Completed') statusText = 'Đã hoàn tất trả xe';
            document.getElementById('dtlBookingStatus').innerText = statusText;

            if (note && note.trim() !== '') {
                document.getElementById('dtlCustomerNote').innerText = '"' + note + '"';
                document.getElementById('dtlNoteWrapper').style.display = 'block';
            } else {
                document.getElementById('dtlNoteWrapper').style.display = 'none';
            }

            document.getElementById('detailModal').classList.add('show');
        }

        function closeDetailModal() {
            document.getElementById('detailModal').classList.remove('show');
        }

        function handleDetailOverlay(e) {
            if (e.target === document.getElementById('detailModal')) {
                closeDetailModal();
            }
        }
    </script>
</body>
</html>
