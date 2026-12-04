<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="dashboardUrl" value="/staff/dashboard"/>
<fmt:formatDate var="todayKey" value="${today}" pattern="yyyyMMdd"/>
<c:set var="hasAdvancedFilter" value="${not empty param.status or not empty param.from or not empty param.to}"/>
<c:set var="activeTabParam" value="${not empty param.tab ? param.tab : (searched or not empty param.q or hasAdvancedFilter ? 'search' : 'handovers')}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Bảng điều khiển trạm (Dashboard) · Staff Portal</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js"></script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-layout.css?v=2">
    <style>
        body { font-family: 'Inter', system-ui, -apple-system, sans-serif; }
        .toast-hide { opacity: 0; transform: translateY(-8px); }
        details > summary { list-style: none; }
        details > summary::-webkit-details-marker { display: none; }
    </style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900 overflow-hidden">
<div class="flex h-screen w-full overflow-hidden">
    <c:set var="staffPage" value="dashboard"/>
    <%@ include file="staff-sidebar.jspf" %>

    <main class="flex-1 min-w-0 flex flex-col h-screen overflow-hidden bg-[#fafafa]">
        <%@ include file="staff-topbar.jspf" %>

        <div class="flex-1 overflow-y-auto p-4 md:p-8">

            <!-- Toast thông báo giao xe thành công -->
            <c:if test="${not empty handoverSuccess}">
                <div id="handoverToast" role="status" aria-live="polite"
                     class="fixed top-5 right-5 z-50 flex items-start gap-3 max-w-sm p-4 bg-emerald-50 border border-emerald-300 border-l-4 border-l-emerald-600 rounded-lg shadow-lg transition-all duration-300">
                    <i class="fa-solid fa-circle-check text-emerald-600 mt-0.5 text-lg shrink-0"></i>
                    <div class="text-sm">
                        <strong class="block text-emerald-800 font-semibold">Giao xe thành công!</strong>
                        <span class="text-emerald-700">Booking <c:out value="${handoverSuccess}"/> đã được chuyển sang trạng thái Đang thuê.</span>
                    </div>
                    <button type="button" aria-label="Đóng" onclick="this.parentElement.remove()" class="ml-auto text-emerald-700 hover:text-emerald-900">&times;</button>
                </div>
                <script>setTimeout(function () { var t = document.getElementById('handoverToast'); if (t) { t.classList.add('toast-hide'); setTimeout(function () { t.remove(); }, 300); } }, 5000);</script>
            </c:if>

            <!-- Tiêu đề ngày & Phạm vi trạm -->
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mb-6">
                <div>
                    <h2 class="text-2xl font-bold text-gray-900 tracking-tight">Bảng điều phối trạm hôm nay</h2>
                    <div class="flex flex-wrap items-center gap-3 mt-1 text-sm text-gray-500">
                        <span class="inline-flex items-center">
                            <i class="fa-regular fa-calendar mr-1.5 text-gray-400"></i>
                            <fmt:formatDate value="${today}" pattern="EEEE, dd/MM/yyyy"/>
                        </span>
                        <c:if test="${not empty scopeLabel}">
                            <span class="text-gray-300">·</span>
                            <span class="inline-flex items-center text-gray-700 font-medium">
                                <i class="fa-solid fa-location-dot mr-1.5 text-indigo-600"></i>
                                Phạm vi: <c:out value="${scopeLabel}"/>
                            </span>
                        </c:if>
                    </div>
                </div>
                <div class="flex items-center gap-2">
                    <a href="${dashboardUrl}" class="inline-flex items-center px-4 py-2 border border-gray-300 rounded-lg text-sm font-medium text-gray-700 bg-white hover:bg-gray-50 transition shadow-sm">
                        <i class="fa-solid fa-arrows-rotate mr-2 text-xs text-gray-500"></i> Làm mới dữ liệu
                    </a>
                </div>
            </div>

            <!-- Banners cảnh báo nếu có -->
            <c:if test="${not empty error}">
                <div class="mb-6 p-4 rounded-xl border border-red-200 bg-red-50 text-sm text-red-800 flex items-center justify-between" role="alert">
                    <div class="flex items-center">
                        <i class="fa-solid fa-circle-exclamation mr-2.5 text-red-600 text-base"></i>
                        <span><c:out value="${error}"/></span>
                    </div>
                    <c:if test="${retryable}"><a href="${dashboardUrl}" class="font-semibold underline ml-3">Thử lại</a></c:if>
                </div>
            </c:if>
            <c:if test="${not empty notice}">
                <div class="mb-6 p-4 rounded-xl border border-blue-200 bg-blue-50 text-sm text-blue-800 flex items-center" role="status">
                    <i class="fa-solid fa-circle-info mr-2.5 text-blue-600 text-base"></i>
                    <span><c:out value="${notice}"/></span>
                </div>
            </c:if>

            <!-- Banner nhắc nhở nhiệm vụ: Kiểm tra & Chăm sóc xe lưu bãi (Mọi nhân viên Staff đều thực hiện) -->
            <div class="mb-6 p-4 rounded-xl border border-blue-200 bg-blue-50/80 text-sm text-blue-950 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 shadow-sm">
                <div class="flex items-center gap-3.5">
                    <div class="w-11 h-11 rounded-xl bg-blue-600 text-white flex items-center justify-center shrink-0 text-lg shadow-sm">
                        <i class="fa-solid fa-car-battery"></i>
                    </div>
                    <div>
                        <div class="flex items-center gap-2">
                            <strong class="text-blue-950 font-bold text-base">Kiểm tra & Chăm sóc xe lưu bãi lâu ngày (≥ 7 ngày)</strong>
                            <span class="px-2 py-0.5 rounded-full text-xs font-semibold bg-blue-200 text-blue-800">Tất cả ca trực</span>
                        </div>
                        <p class="text-blue-700 text-xs sm:text-sm mt-0.5">Nhân viên trong ca trực thực hiện nổ máy sạc bình ắc quy, kiểm tra áp suất 4 lốp và vệ sinh định kỳ cho các xe nằm bãi lâu ngày.</p>
                    </div>
                </div>
                <a href="${pageContext.request.contextPath}/staff/lot-inspections" class="inline-flex items-center justify-center px-4 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs sm:text-sm rounded-lg transition-colors whitespace-nowrap shadow-sm hover:shadow">
                    <i class="fa-solid fa-wrench mr-2"></i> Xe lưu bãi lâu ngày
                </a>
            </div>

            <!-- 1. Bốn thẻ Thống Kê Tổng Quan -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5 mb-6" aria-label="Thống kê vận hành hôm nay">
                <!-- Thẻ 1: Xe cần giao hôm nay -->
                <button type="button" onclick="switchTab('handovers')" class="stat-card bg-white rounded-xl border border-gray-200 p-5 shadow-sm text-left hover:border-gray-900 transition-all cursor-pointer group">
                    <div class="flex items-center justify-between">
                        <div class="w-11 h-11 rounded-lg bg-blue-50 text-blue-700 flex items-center justify-center font-bold text-lg group-hover:scale-105 transition-transform">
                            <i class="fa-solid fa-car-side"></i>
                        </div>
                        <c:if test="${overdueHandovers > 0}">
                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-bold bg-red-100 text-red-700 animate-pulse">
                                ${overdueHandovers} trễ hẹn
                            </span>
                        </c:if>
                    </div>
                    <div class="mt-3">
                        <div class="text-2xl font-bold text-gray-900 leading-tight">
                            ${fn:length(handovers) > 0 ? fn:length(handovers) : (stats.pickups != null ? stats.pickups : 0)}
                        </div>
                        <div class="text-xs text-gray-500 font-medium mt-0.5">Xe cần giao hôm nay</div>
                    </div>
                </button>

                <!-- Thẻ 2: Xe cần trả hôm nay -->
                <button type="button" onclick="switchTab('returns')" class="stat-card bg-white rounded-xl border border-gray-200 p-5 shadow-sm text-left hover:border-gray-900 transition-all cursor-pointer group">
                    <div class="flex items-center justify-between">
                        <div class="w-11 h-11 rounded-lg bg-emerald-50 text-emerald-700 flex items-center justify-center font-bold text-lg group-hover:scale-105 transition-transform">
                            <i class="fa-solid fa-arrow-rotate-left"></i>
                        </div>
                        <c:if test="${overdueReturns > 0}">
                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-bold bg-red-100 text-red-700 animate-pulse">
                                ${overdueReturns} quá hạn
                            </span>
                        </c:if>
                    </div>
                    <div class="mt-3">
                        <div class="text-2xl font-bold text-gray-900 leading-tight">
                            ${fn:length(returns) > 0 ? fn:length(returns) : (stats.returns != null ? stats.returns : 0)}
                        </div>
                        <div class="text-xs text-gray-500 font-medium mt-0.5">Xe cần trả hôm nay</div>
                    </div>
                </button>

                <!-- Thẻ 3: Xe đang trễ hẹn -->
                <button type="button" onclick="switchTab('overdue')" class="stat-card bg-white rounded-xl border ${totalOverdue > 0 ? 'border-red-300 bg-red-50/20' : 'border-gray-200'} p-5 shadow-sm text-left hover:border-gray-900 transition-all cursor-pointer group">
                    <div class="flex items-center justify-between">
                        <div class="w-11 h-11 rounded-lg ${totalOverdue > 0 ? 'bg-red-100 text-red-700' : 'bg-orange-50 text-orange-600'} flex items-center justify-center font-bold text-lg group-hover:scale-105 transition-transform">
                            <i class="fa-solid fa-triangle-exclamation"></i>
                        </div>
                        <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-bold ${totalOverdue > 0 ? 'bg-red-600 text-white animate-pulse' : 'bg-gray-100 text-gray-600'}">
                            ${totalOverdue > 0 ? 'Cần xử lý gấp' : 'Ổn định'}
                        </span>
                    </div>
                    <div class="mt-3">
                        <div class="text-2xl font-bold ${totalOverdue > 0 ? 'text-red-700' : 'text-gray-900'} leading-tight">
                            ${totalOverdue != null ? totalOverdue : (overdueHandovers + overdueReturns)}
                        </div>
                        <div class="text-xs text-gray-500 font-medium mt-0.5">Xe đang trễ hẹn</div>
                    </div>
                </button>

                <!-- Thẻ 4: Xe nhàn rỗi hôm nay -->
                <button type="button" onclick="switchTab('idle')" class="stat-card bg-white rounded-xl border border-gray-200 p-5 shadow-sm text-left hover:border-gray-900 transition-all cursor-pointer group">
                    <div class="flex items-center justify-between">
                        <div class="w-11 h-11 rounded-lg bg-gray-100 text-gray-800 flex items-center justify-center font-bold text-lg group-hover:scale-105 transition-transform">
                            <i class="fa-solid fa-square-parking"></i>
                        </div>
                        <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-600">
                            Sẵn sàng tại bãi
                        </span>
                    </div>
                    <div class="mt-3">
                        <div class="text-2xl font-bold text-gray-900 leading-tight">
                            ${fn:length(idleVehicles)}
                        </div>
                        <div class="text-xs text-gray-500 font-medium mt-0.5">Xe nhàn rỗi hôm nay</div>
                    </div>
                </button>
            </div>

            <!-- 2. Thanh Tìm Kiếm & Bộ Lọc Nhanh Booking -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-5 mb-6">
                <form action="${dashboardUrl}" method="GET" id="searchForm">
                    <input type="hidden" name="tab" id="formActiveTab" value="${activeTabParam}">
                    <div class="flex flex-col md:flex-row gap-3 items-stretch md:items-center">
                        <div class="relative flex-1">
                            <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-gray-400">
                                <i class="fa-solid fa-magnifying-glass text-sm"></i>
                            </div>
                            <input type="search" name="q" id="searchInput" value="<c:out value='${param.q}'/>"
                                   placeholder="Nhập mã Booking, số điện thoại, tên khách hàng, CCCD hoặc biển số xe..."
                                   class="w-full pl-10 pr-4 py-2.5 bg-gray-50/60 border border-gray-300 rounded-lg text-sm text-gray-900 placeholder-gray-400 focus:outline-none focus:border-gray-900 focus:bg-white focus:ring-1 focus:ring-gray-900 transition">
                        </div>
                        <div class="flex items-center gap-2 shrink-0">
                            <button type="submit" onclick="document.getElementById('formActiveTab').value='search'" class="px-5 py-2.5 bg-gray-900 text-white rounded-lg text-sm font-semibold hover:bg-black transition flex items-center justify-center shadow-sm">
                                <i class="fa-solid fa-filter mr-2 text-xs"></i> Tra cứu
                            </button>
                            <button type="button" onclick="toggleAdvancedFilter()" class="px-3.5 py-2.5 border border-gray-300 rounded-lg text-sm font-medium text-gray-700 bg-white hover:bg-gray-50 transition flex items-center justify-center" title="Bộ lọc nâng cao">
                                <i class="fa-solid fa-sliders mr-1.5 text-xs text-gray-500"></i> Bộ lọc
                            </button>
                            <c:if test="${not empty param.q or not empty param.status or not empty param.from or not empty param.to}">
                                <a href="${dashboardUrl}" class="px-3 py-2.5 text-sm text-red-600 hover:text-red-800 font-medium underline whitespace-nowrap">
                                    Xóa lọc
                                </a>
                            </c:if>
                        </div>
                    </div>

                    <!-- Bộ lọc nâng cao (Collapsible) -->
                    <div id="advancedFilterBox" class="${hasAdvancedFilter ? '' : 'hidden'} mt-4 pt-4 border-t border-gray-100 grid grid-cols-1 sm:grid-cols-3 gap-3">
                        <div>
                            <label for="statusFilter" class="block text-xs font-semibold text-gray-600 mb-1">Trạng thái Booking</label>
                            <select name="status" id="statusFilter" class="w-full px-3 py-2 border border-gray-300 rounded-md text-sm bg-white focus:outline-none focus:border-gray-900">
                                <option value="">Tất cả trạng thái</option>
                                <option value="Confirmed" ${param.status == 'Confirmed' ? 'selected' : ''}>Chờ giao xe (Confirmed)</option>
                                <option value="InProgress" ${param.status == 'InProgress' ? 'selected' : ''}>Đang thuê (Chưa trả)</option>
                                <option value="Returned" ${param.status == 'Returned' ? 'selected' : ''}>Đã trả xe (Chờ hoàn cọc)</option>
                                <option value="Completed" ${param.status == 'Completed' ? 'selected' : ''}>Hoàn tất (Completed)</option>
                                <option value="PendingPayment" ${param.status == 'PendingPayment' ? 'selected' : ''}>Chờ thanh toán (PendingPayment)</option>
                                <option value="Cancelled" ${param.status == 'Cancelled' ? 'selected' : ''}>Đã hủy (Cancelled)</option>
                            </select>
                        </div>
                        <div>
                            <label for="fromDate" class="block text-xs font-semibold text-gray-600 mb-1">Ngày nhận từ</label>
                            <input type="date" name="from" id="fromDate" value="<c:out value='${param.from}'/>" class="w-full px-3 py-2 border border-gray-300 rounded-md text-sm">
                        </div>
                        <div>
                            <label for="toDate" class="block text-xs font-semibold text-gray-600 mb-1">Đến ngày</label>
                            <input type="date" name="to" id="toDate" value="<c:out value='${param.to}'/>" class="w-full px-3 py-2 border border-gray-300 rounded-md text-sm">
                        </div>
                    </div>
                </form>
            </div>

            <!-- 3. Thanh Chuyển Tab (Tab Navigation) -->
            <div class="border-b border-gray-200 mb-6 bg-white rounded-t-xl px-4 pt-2 shadow-sm">
                <nav class="flex space-x-2 overflow-x-auto" aria-label="Tabs">
                    <!-- Tab 1: Xe cần giao -->
                    <button type="button" onclick="switchTab('handovers')" id="tab-btn-handovers" class="tab-button inline-flex items-center py-3 px-4 border-b-2 font-semibold text-sm border-gray-900 text-gray-900 whitespace-nowrap">
                        <i class="fa-solid fa-car-side mr-2 text-blue-600"></i>
                        Xe cần giao
                        <span class="ml-2 px-2 py-0.5 rounded-full text-xs font-bold bg-blue-100 text-blue-800">${fn:length(handovers)}</span>
                        <c:if test="${overdueHandovers > 0}">
                            <span class="ml-1.5 w-2 h-2 rounded-full bg-red-500 animate-ping" title="${overdueHandovers} đơn trễ hẹn giao"></span>
                        </c:if>
                    </button>

                    <!-- Tab 2: Xe cần trả -->
                    <button type="button" onclick="switchTab('returns')" id="tab-btn-returns" class="tab-button inline-flex items-center py-3 px-4 border-b-2 font-medium text-sm border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300 whitespace-nowrap">
                        <i class="fa-solid fa-arrow-rotate-left mr-2 text-emerald-600"></i>
                        Xe cần trả
                        <span class="ml-2 px-2 py-0.5 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800">${fn:length(returns)}</span>
                        <c:if test="${overdueReturns > 0}">
                            <span class="ml-1.5 w-2 h-2 rounded-full bg-red-500 animate-ping" title="${overdueReturns} đơn quá hạn trả"></span>
                        </c:if>
                    </button>

                    <!-- Tab 3: Xe đang trễ hẹn -->
                    <button type="button" onclick="switchTab('overdue')" id="tab-btn-overdue" class="tab-button inline-flex items-center py-3 px-4 border-b-2 font-medium text-sm border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300 whitespace-nowrap">
                        <i class="fa-solid fa-triangle-exclamation mr-2 text-red-500"></i>
                        Xe đang trễ hẹn
                        <span class="ml-2 px-2 py-0.5 rounded-full text-xs font-bold ${totalOverdue > 0 ? 'bg-red-600 text-white' : 'bg-gray-100 text-gray-600'}">
                            ${totalOverdue != null ? totalOverdue : (overdueHandovers + overdueReturns)}
                        </span>
                    </button>

                    <!-- Tab 4: Xe nhàn rỗi hôm nay -->
                    <button type="button" onclick="switchTab('idle')" id="tab-btn-idle" class="tab-button inline-flex items-center py-3 px-4 border-b-2 font-medium text-sm border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300 whitespace-nowrap">
                        <i class="fa-solid fa-square-parking mr-2 text-gray-600"></i>
                        Xe nhàn rỗi hôm nay
                        <span class="ml-2 px-2 py-0.5 rounded-full text-xs font-bold bg-gray-100 text-gray-800">${fn:length(idleVehicles)}</span>
                    </button>

                    <!-- Tab 5: Tra cứu & Tất cả Booking -->
                    <button type="button" onclick="switchTab('search')" id="tab-btn-search" class="tab-button inline-flex items-center py-3 px-4 border-b-2 font-medium text-sm border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300 whitespace-nowrap">
                        <i class="fa-solid fa-list-check mr-2 text-indigo-600"></i>
                        Tra cứu &amp; Tất cả Booking
                        <span class="ml-2 px-2 py-0.5 rounded-full text-xs font-bold bg-gray-800 text-white">${total != null ? total : fn:length(rows)}</span>
                    </button>
                </nav>
            </div>

            <!-- 4. Nội Dung Từng Tab (Tab Panels) -->

            <!-- PANEL 1: Xe cần bàn giao -->
            <div id="panel-handovers" class="tab-panel">
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
                    <div class="px-6 py-4 border-b border-gray-200 bg-gray-50/50 flex flex-wrap items-center justify-between gap-3">
                        <div>
                            <h3 class="font-bold text-gray-900 text-base">Danh sách Xe cần bàn giao</h3>
                            <p class="text-xs text-gray-500 mt-0.5">Booking đã xác nhận, hẹn lấy xe trong hôm nay hoặc đã trễ hẹn chưa đến nhận</p>
                        </div>
                        <span class="text-xs font-semibold px-2.5 py-1 rounded-full bg-blue-50 text-blue-700 border border-blue-200">
                            ${fn:length(handovers)} đơn chờ giao
                        </span>
                    </div>

                    <div class="overflow-x-auto">
                        <table class="w-full text-left text-sm whitespace-nowrap">
                            <thead class="text-gray-500 font-semibold text-xs uppercase bg-white border-b border-gray-200">
                                <tr>
                                    <th class="px-6 py-3.5 font-bold">GIỜ NHẬN</th>
                                    <th class="px-6 py-3.5 font-bold">MÃ BOOKING</th>
                                    <th class="px-6 py-3.5 font-bold">KHÁCH HÀNG</th>
                                    <th class="px-6 py-3.5 font-bold">XE ĐẶT &amp; TRẠM</th>
                                    <th class="px-6 py-3.5 font-bold">TÌNH TRẠNG</th>
                                    <th class="px-6 py-3.5 font-bold text-right">THAO TÁC</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-gray-100">
                                <c:choose>
                                    <c:when test="${empty handovers}">
                                        <tr>
                                            <td colspan="6" class="px-6 py-12 text-center text-gray-500">
                                                <i class="fa-solid fa-circle-check text-emerald-500 text-3xl mb-2 block"></i>
                                                Hiện tại không có đơn nào cần bàn giao hôm nay.
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="b" items="${handovers}">
                                            <fmt:formatDate var="dayKey" value="${b.PickupDateTime}" pattern="yyyyMMdd"/>
                                            <tr class="hover:bg-gray-50 transition-colors ${b.Overdue ? 'bg-red-50/30' : ''}">
                                                <td class="px-6 py-4 font-semibold text-gray-900">
                                                    <fmt:formatDate value="${b.PickupDateTime}" pattern="${dayKey == todayKey ? 'HH:mm' : 'HH:mm dd/MM'}"/>
                                                </td>
                                                <td class="px-6 py-4 font-bold text-gray-900 font-mono">
                                                    <c:out value="${b.BookingCode}"/>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${b.FullName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5">
                                                        <a href="tel:${b.PhoneNumber}" class="hover:text-indigo-600">
                                                            <i class="fa-solid fa-phone text-[10px] mr-1"></i><c:out value="${b.PhoneNumber}"/>
                                                        </a>
                                                    </div>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${b.ModelName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5 font-mono">
                                                        <c:out value="${b.LicensePlate}"/> · <c:out value="${b.PickupLocation}"/>
                                                    </div>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="flex flex-col gap-1 items-start">
                                                        <c:if test="${b.Overdue}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-bold bg-red-100 text-red-700">
                                                                <i class="fa-solid fa-clock mr-1 text-[10px]"></i> Trễ hẹn nhận xe
                                                            </span>
                                                        </c:if>
                                                        <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold ${b.HasPreHandover ? 'bg-emerald-100 text-emerald-800' : 'bg-gray-100 text-gray-700'}">
                                                            <i class="fa-solid ${b.HasPreHandover ? 'fa-check' : 'fa-hourglass-half'} mr-1 text-[10px]"></i>
                                                            ${b.HasPreHandover ? 'Đã kiểm tra xe' : 'Chưa kiểm tra xe'}
                                                        </span>
                                                        <c:if test="${b.VehicleStatus != 'Available' and b.VehicleStatus != 'Reserved'}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-amber-100 text-amber-800">
                                                                Xe đang <c:out value="${b.VehicleStatus}"/>
                                                            </span>
                                                        </c:if>
                                                    </div>
                                                </td>
                                                <td class="px-6 py-4 text-right">
                                                    <c:url var="handoverUrl" value="/staff/handover"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                    <a href="<c:out value='${handoverUrl}'/>" class="inline-flex items-center px-3.5 py-1.5 bg-gray-900 text-white rounded-lg text-xs font-semibold hover:bg-black transition shadow-sm">
                                                        <i class="fa-solid fa-clipboard-check mr-1.5"></i> Làm thủ tục giao
                                                    </a>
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

            <!-- PANEL 2: Xe cần nhận trả -->
            <div id="panel-returns" class="tab-panel hidden">
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
                    <div class="px-6 py-4 border-b border-gray-200 bg-gray-50/50 flex flex-wrap items-center justify-between gap-3">
                        <div>
                            <h3 class="font-bold text-gray-900 text-base">Danh sách Xe cần nhận trả</h3>
                            <p class="text-xs text-gray-500 mt-0.5">Xe đang thuê, hẹn trả trong hôm nay hoặc đã quá hạn trả cần thu hồi</p>
                        </div>
                        <span class="text-xs font-semibold px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 border border-emerald-200">
                            ${fn:length(returns)} đơn chờ trả
                        </span>
                    </div>

                    <div class="overflow-x-auto">
                        <table class="w-full text-left text-sm whitespace-nowrap">
                            <thead class="text-gray-500 font-semibold text-xs uppercase bg-white border-b border-gray-200">
                                <tr>
                                    <th class="px-6 py-3.5 font-bold">HẠN TRẢ XE</th>
                                    <th class="px-6 py-3.5 font-bold">MÃ BOOKING</th>
                                    <th class="px-6 py-3.5 font-bold">KHÁCH HÀNG</th>
                                    <th class="px-6 py-3.5 font-bold">XE &amp; TRẠM TRẢ</th>
                                    <th class="px-6 py-3.5 font-bold">TÌNH TRẠNG</th>
                                    <th class="px-6 py-3.5 font-bold text-right">THAO TÁC</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-gray-100">
                                <c:choose>
                                    <c:when test="${empty returns}">
                                        <tr>
                                            <td colspan="6" class="px-6 py-12 text-center text-gray-500">
                                                <i class="fa-solid fa-circle-check text-emerald-500 text-3xl mb-2 block"></i>
                                                Hiện tại không có xe nào cần nhận trả hôm nay.
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="b" items="${returns}">
                                            <fmt:formatDate var="dayKey" value="${b.ReturnDateTime}" pattern="yyyyMMdd"/>
                                            <tr class="hover:bg-gray-50 transition-colors ${b.Overdue ? 'bg-red-50/30' : ''}">
                                                <td class="px-6 py-4 font-semibold text-gray-900">
                                                    <fmt:formatDate value="${b.ReturnDateTime}" pattern="${dayKey == todayKey ? 'HH:mm' : 'HH:mm dd/MM'}"/>
                                                    <c:if test="${b.ExtraHours > 0}">
                                                        <div class="mt-1 inline-flex items-center gap-1 px-1.5 py-0.5 rounded text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                                                            <i class="fa-solid fa-clock-rotate-left text-amber-600 text-[10px]"></i> Đã gia hạn +<c:out value="${b.ExtraHours}"/>h
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td class="px-6 py-4 font-bold text-gray-900 font-mono">
                                                    <c:out value="${b.BookingCode}"/>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${b.FullName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5">
                                                        <a href="tel:${b.PhoneNumber}" class="hover:text-indigo-600">
                                                            <i class="fa-solid fa-phone text-[10px] mr-1"></i><c:out value="${b.PhoneNumber}"/>
                                                        </a>
                                                    </div>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${b.ModelName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5 font-mono">
                                                        <c:out value="${b.LicensePlate}"/> · <c:out value="${b.ReturnLocation}"/>
                                                    </div>
                                                    <c:if test="${b.ExtraHours > 0}">
                                                        <div class="mt-1 text-[11px] text-amber-700 font-semibold flex items-center gap-1">
                                                            <i class="fa-solid fa-clock-rotate-left text-[10px]"></i> Đơn đã gia hạn thêm ${b.ExtraHours} giờ
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <c:choose>
                                                        <c:when test="${b.Overdue}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-bold bg-red-100 text-red-700">
                                                                <i class="fa-solid fa-triangle-exclamation mr-1 text-[10px]"></i> Quá hạn trả xe
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-blue-100 text-blue-700">
                                                                Đang thuê (Hôm nay trả)
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="px-6 py-4 text-right">
                                                    <div class="inline-flex items-center gap-2">
                                                        <c:url var="returnUrl" value="/staff/return-inspection"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                        <a href="<c:out value='${returnUrl}'/>" class="inline-flex items-center px-3.5 py-1.5 bg-emerald-600 text-white rounded-lg text-xs font-semibold hover:bg-emerald-700 transition shadow-sm">
                                                            <i class="fa-solid fa-arrow-rotate-left mr-1.5"></i> Nhận trả xe
                                                        </a>
                                                        <c:url var="evidenceUrl" value="/staff/handover-evidence"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                        <a href="<c:out value='${evidenceUrl}'/>" class="inline-flex items-center px-2.5 py-1.5 border border-gray-300 rounded-lg text-xs font-medium text-gray-700 bg-white hover:bg-gray-50 transition" title="Xem biên bản giao xe">
                                                            <i class="fa-solid fa-file-invoice"></i>
                                                        </a>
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

            <!-- PANEL 3: Xe đang trễ hẹn (Cần xử lý khẩn cấp) -->
            <div id="panel-overdue" class="tab-panel hidden">
                <div class="bg-white rounded-xl shadow-sm border border-red-200 overflow-hidden">
                    <div class="px-6 py-4 border-b border-red-200 bg-red-50/40 flex flex-wrap items-center justify-between gap-3">
                        <div>
                            <h3 class="font-bold text-red-900 text-base flex items-center">
                                <i class="fa-solid fa-triangle-exclamation mr-2 text-red-600"></i>
                                Danh sách Xe &amp; Đơn đang trễ hẹn
                            </h3>
                            <p class="text-xs text-red-700 mt-0.5">Bao gồm khách trễ giờ đến nhận xe và khách quá hạn trả xe chưa mang xe về trạm</p>
                        </div>
                        <span class="text-xs font-bold px-3 py-1 rounded-full ${totalOverdue > 0 ? 'bg-red-600 text-white' : 'bg-gray-100 text-gray-700'}">
                            ${totalOverdue} đơn trễ hạn
                        </span>
                    </div>

                    <c:choose>
                        <c:when test="${totalOverdue == 0}">
                            <div class="p-12 text-center text-gray-500">
                                <div class="w-16 h-16 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center mx-auto mb-3 text-2xl">
                                    <i class="fa-solid fa-shield-heart"></i>
                                </div>
                                <h4 class="text-base font-bold text-gray-900">Trạm đang vận hành rất tốt!</h4>
                                <p class="text-sm text-gray-500 mt-1 max-w-md mx-auto">Hiện tại không có đơn nào bị trễ hẹn nhận xe hoặc quá hạn trả xe. Mọi quy trình đều diễn ra đúng tiến độ.</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- 1. Trễ hẹn nhận xe -->
                            <c:if test="${not empty overdueHandoversList}">
                                <div class="p-5 border-b border-gray-100">
                                    <h4 class="text-xs font-bold uppercase tracking-wider text-amber-800 mb-3 flex items-center">
                                        <i class="fa-solid fa-clock mr-1.5"></i> Khách trễ hẹn nhận xe (${fn:length(overdueHandoversList)})
                                    </h4>
                                    <div class="overflow-x-auto">
                                        <table class="w-full text-left text-sm whitespace-nowrap">
                                            <thead class="text-gray-500 font-semibold text-xs uppercase bg-gray-50">
                                                <tr>
                                                    <th class="px-4 py-2.5">HẸN NHẬN</th>
                                                    <th class="px-4 py-2.5">MÃ BOOKING</th>
                                                    <th class="px-4 py-2.5">KHÁCH HÀNG</th>
                                                    <th class="px-4 py-2.5">XE ĐẶT</th>
                                                    <th class="px-4 py-2.5">TRẠM</th>
                                                    <th class="px-4 py-2.5 text-right">HÀNH ĐỘNG</th>
                                                </tr>
                                            </thead>
                                            <tbody class="divide-y divide-gray-100">
                                                <c:forEach var="b" items="${overdueHandoversList}">
                                                    <tr class="hover:bg-amber-50/30">
                                                        <td class="px-4 py-3 font-semibold text-red-600">
                                                            <fmt:formatDate value="${b.PickupDateTime}" pattern="HH:mm dd/MM"/>
                                                        </td>
                                                        <td class="px-4 py-3 font-bold font-mono"><c:out value="${b.BookingCode}"/></td>
                                                        <td class="px-4 py-3">
                                                            <div class="font-medium text-gray-900"><c:out value="${b.FullName}"/></div>
                                                            <a href="tel:${b.PhoneNumber}" class="text-xs text-indigo-600 hover:underline">
                                                                <i class="fa-solid fa-phone text-[10px] mr-1"></i><c:out value="${b.PhoneNumber}"/>
                                                            </a>
                                                        </td>
                                                        <td class="px-4 py-3">
                                                            <div><c:out value="${b.ModelName}"/></div>
                                                            <div class="text-xs text-gray-500 font-mono"><c:out value="${b.LicensePlate}"/></div>
                                                        </td>
                                                        <td class="px-4 py-3 text-gray-600"><c:out value="${b.PickupLocation}"/></td>
                                                        <td class="px-4 py-3 text-right">
                                                            <c:url var="handoverUrl" value="/staff/handover"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='${handoverUrl}'/>" class="px-3 py-1.5 bg-gray-900 text-white rounded-md text-xs font-semibold hover:bg-black">
                                                                Giao xe ngay
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </c:if>

                            <!-- 2. Quá hạn trả xe -->
                            <c:if test="${not empty overdueReturnsList}">
                                <div class="p-5">
                                    <h4 class="text-xs font-bold uppercase tracking-wider text-red-800 mb-3 flex items-center">
                                        <i class="fa-solid fa-triangle-exclamation mr-1.5 text-red-600"></i> Khách quá hạn trả xe (${fn:length(overdueReturnsList)})
                                    </h4>
                                    <div class="overflow-x-auto">
                                        <table class="w-full text-left text-sm whitespace-nowrap">
                                            <thead class="text-gray-500 font-semibold text-xs uppercase bg-gray-50">
                                                <tr>
                                                    <th class="px-4 py-2.5">HẠN TRẢ</th>
                                                    <th class="px-4 py-2.5">MÃ BOOKING</th>
                                                    <th class="px-4 py-2.5">KHÁCH HÀNG</th>
                                                    <th class="px-4 py-2.5">XE ĐANG THUÊ</th>
                                                    <th class="px-4 py-2.5">TRẠM TRẢ</th>
                                                    <th class="px-4 py-2.5 text-right">HÀNH ĐỘNG</th>
                                                </tr>
                                            </thead>
                                            <tbody class="divide-y divide-gray-100">
                                                <c:forEach var="b" items="${overdueReturnsList}">
                                                    <tr class="hover:bg-red-50/40">
                                                        <td class="px-4 py-3 font-semibold text-red-600">
                                                            <fmt:formatDate value="${b.ReturnDateTime}" pattern="HH:mm dd/MM"/>
                                                            <c:if test="${b.ExtraHours > 0}">
                                                                <div class="text-[10px] font-bold text-amber-700 mt-0.5">
                                                                    (Đã gia hạn +${b.ExtraHours}h)
                                                                </div>
                                                            </c:if>
                                                        </td>
                                                        <td class="px-4 py-3 font-bold font-mono"><c:out value="${b.BookingCode}"/></td>
                                                        <td class="px-4 py-3">
                                                            <div class="font-medium text-gray-900"><c:out value="${b.FullName}"/></div>
                                                            <a href="tel:${b.PhoneNumber}" class="text-xs text-indigo-600 hover:underline">
                                                                <i class="fa-solid fa-phone text-[10px] mr-1"></i><c:out value="${b.PhoneNumber}"/>
                                                            </a>
                                                        </td>
                                                        <td class="px-4 py-3">
                                                            <div><c:out value="${b.ModelName}"/></div>
                                                            <div class="text-xs text-gray-500 font-mono"><c:out value="${b.LicensePlate}"/></div>
                                                        </td>
                                                        <td class="px-4 py-3 text-gray-600"><c:out value="${b.ReturnLocation}"/></td>
                                                        <td class="px-4 py-3 text-right">
                                                            <c:url var="returnUrl" value="/staff/return-inspection"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='${returnUrl}'/>" class="px-3 py-1.5 bg-red-600 text-white rounded-md text-xs font-semibold hover:bg-red-700">
                                                                Nhận trả xe
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- PANEL 4: Xe nhàn rỗi hôm nay -->
            <div id="panel-idle" class="tab-panel hidden">
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
                    <div class="px-6 py-4 border-b border-gray-200 bg-gray-50/50 flex flex-wrap items-center justify-between gap-3">
                        <div>
                            <h3 class="font-bold text-gray-900 text-base">Danh sách Xe nhàn rỗi hôm nay</h3>
                            <p class="text-xs text-gray-500 mt-0.5">Xe sẵn sàng tại bãi, không có lịch thuê nào diễn ra trong hôm nay</p>
                        </div>
                        <span class="text-xs font-semibold px-2.5 py-1 rounded-full bg-gray-100 text-gray-800 border border-gray-200">
                            ${fn:length(idleVehicles)} xe sẵn sàng
                        </span>
                    </div>

                    <div class="overflow-x-auto">
                        <table class="w-full text-left text-sm whitespace-nowrap">
                            <thead class="text-gray-500 font-semibold text-xs uppercase bg-white border-b border-gray-200">
                                <tr>
                                    <th class="px-6 py-3.5 font-bold">BIỂN SỐ</th>
                                    <th class="px-6 py-3.5 font-bold">MẪU XE</th>
                                    <th class="px-6 py-3.5 font-bold">BÃI ĐỖ / TRẠM</th>
                                    <th class="px-6 py-3.5 font-bold">ODO · NHIÊN LIỆU</th>
                                    <th class="px-6 py-3.5 font-bold">LỊCH THUÊ TIẾP THEO</th>
                                    <th class="px-6 py-3.5 font-bold text-right">THAO TÁC</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-gray-100">
                                <c:choose>
                                    <c:when test="${empty idleVehicles}">
                                        <tr>
                                            <td colspan="6" class="px-6 py-12 text-center text-gray-500">
                                                <i class="fa-solid fa-car text-gray-400 text-3xl mb-2 block"></i>
                                                Hiện tại không có xe nhàn rỗi tại trạm hôm nay (tất cả xe đã kín lịch).
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="v" items="${idleVehicles}">
                                            <tr class="hover:bg-gray-50 transition-colors">
                                                <td class="px-6 py-4 font-bold text-gray-900 font-mono">
                                                    <c:out value="${v.LicensePlate}"/>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${v.ModelName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5"><c:out value="${v.Color}"/></div>
                                                </td>
                                                <td class="px-6 py-4 text-gray-700">
                                                    <i class="fa-solid fa-location-dot text-xs text-gray-400 mr-1"></i>
                                                    <c:out value="${v.ParkingLocation}"/>
                                                </td>
                                                <td class="px-6 py-4 text-gray-700">
                                                    <fmt:formatNumber value="${v.CurrentOdo}" groupingUsed="true"/> km
                                                    <span class="text-gray-400 mx-1">·</span>
                                                    <span class="font-medium text-gray-900">${v.CurrentFuelPercent}%</span>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <c:choose>
                                                        <c:when test="${empty v.NextPickupDateTime}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-emerald-50 text-emerald-700 border border-emerald-200">
                                                                Chưa có lịch tiếp
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-xs font-semibold text-gray-700">
                                                                <i class="fa-regular fa-clock mr-1 text-gray-400"></i>
                                                                <fmt:formatDate value="${v.NextPickupDateTime}" pattern="HH:mm dd/MM/yyyy"/>
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="px-6 py-4 text-right">
                                                    <button type="button" onclick="searchByPlate('${v.LicensePlate}')" class="inline-flex items-center px-3 py-1.5 border border-gray-300 rounded-lg text-xs font-medium text-gray-700 bg-white hover:bg-gray-50 transition">
                                                        <i class="fa-solid fa-magnifying-glass mr-1.5 text-gray-400"></i> Xem booking
                                                    </button>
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

            <!-- PANEL 5: Tra cứu & Tất cả Booking -->
            <div id="panel-search" class="tab-panel hidden">
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
                    <div class="px-6 py-4 border-b border-gray-200 bg-gray-50/50 flex flex-wrap items-center justify-between gap-3">
                        <div>
                            <h3 class="font-bold text-gray-900 text-base">Kết quả Tra cứu &amp; Tất cả Booking</h3>
                            <p class="text-xs text-gray-500 mt-0.5">Tìm kiếm theo mã, khách hàng, số điện thoại, biển số và khoảng ngày</p>
                        </div>
                        <span class="text-xs font-semibold px-2.5 py-1 rounded-full bg-gray-900 text-white">
                            Tổng cộng: <c:out value="${total != null ? total : fn:length(rows)}"/> booking
                        </span>
                    </div>

                    <div class="overflow-x-auto">
                        <table class="w-full text-left text-sm whitespace-nowrap">
                            <thead class="text-gray-500 font-semibold text-xs uppercase bg-white border-b border-gray-200">
                                <tr>
                                    <th class="px-6 py-3.5 font-bold">MÃ BOOKING</th>
                                    <th class="px-6 py-3.5 font-bold">KHÁCH HÀNG</th>
                                    <th class="px-6 py-3.5 font-bold">XE ĐẶT</th>
                                    <th class="px-6 py-3.5 font-bold">THỜI GIAN THUÊ</th>
                                    <th class="px-6 py-3.5 font-bold">THANH TOÁN</th>
                                    <th class="px-6 py-3.5 font-bold">TRẠNG THÁI</th>
                                    <th class="px-6 py-3.5 font-bold text-right">THAO TÁC</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-gray-100">
                                <c:choose>
                                    <c:when test="${empty rows}">
                                        <tr>
                                            <td colspan="7" class="px-6 py-12 text-center text-gray-500">
                                                <i class="fa-solid fa-inbox text-gray-400 text-3xl mb-2 block"></i>
                                                <c:choose>
                                                    <c:when test="${searched}">Không tìm thấy booking nào khớp với điều kiện tìm kiếm.</c:when>
                                                    <c:otherwise>Không có booking nào hiển thị.</c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="b" items="${rows}">
                                            <tr class="hover:bg-gray-50 transition-colors">
                                                <td class="px-6 py-4 font-bold text-gray-900 font-mono">
                                                    <c:out value="${b.BookingCode}"/>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${b.FullName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5">
                                                        <a href="tel:${b.PhoneNumber}" class="hover:text-indigo-600">
                                                            <i class="fa-solid fa-phone text-[10px] mr-1"></i><c:out value="${b.PhoneNumber}"/>
                                                        </a>
                                                    </div>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <div class="font-medium text-gray-900"><c:out value="${b.ModelName}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5 font-mono"><c:out value="${b.LicensePlate}"/></div>
                                                </td>
                                                <td class="px-6 py-4 text-xs text-gray-700">
                                                    <div><span class="text-gray-400">Nhận:</span> <fmt:formatDate value="${b.PickupDateTime}" pattern="HH:mm dd/MM/yyyy"/></div>
                                                    <div class="mt-0.5"><span class="text-gray-400">Trả:</span> <fmt:formatDate value="${b.ReturnDateTime}" pattern="HH:mm dd/MM/yyyy"/></div>
                                                    <c:if test="${b.ExtraHours > 0}">
                                                        <div class="mt-1 inline-flex items-center gap-1 px-1.5 py-0.5 rounded text-[11px] font-bold bg-amber-100 text-amber-800 border border-amber-200">
                                                            <i class="fa-solid fa-clock-rotate-left text-amber-600 text-[10px]"></i> Đã gia hạn +<c:out value="${b.ExtraHours}"/>h
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <c:choose>
                                                        <c:when test="${b.PaymentComplete}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-emerald-100 text-emerald-800">
                                                                <i class="fa-solid fa-circle-check mr-1 text-[10px]"></i> Đã thanh toán
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-amber-100 text-amber-800">
                                                                Chưa đủ cọc/tiền
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="px-6 py-4">
                                                    <c:choose>
                                                        <c:when test="${b.BookingStatus == 'Confirmed'}">
                                                            <c:choose>
                                                                <c:when test="${not empty b.ReturnDateTime and b.ReturnDateTime.time < currNow.time}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800" title="Quá ngày trả xe mà khách không đến nhận">
                                                                        <i class="fa-solid fa-triangle-exclamation mr-1 text-[10px]"></i> Quá ngày trả (Đã hủy)
                                                                    </span>
                                                                </c:when>
                                                                <c:when test="${not empty b.PickupDateTime and b.PickupDateTime.time <= currNow.time}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-indigo-100 text-indigo-800" title="Khách chưa đến nhận xe, xe đang được đặt trước trong thời hạn hợp đồng">
                                                                        <i class="fa-solid fa-bookmark mr-1 text-[10px]"></i> Đặt trước (Chờ nhận)
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-blue-100 text-blue-800">
                                                                        <i class="fa-solid fa-calendar mr-1 text-[10px]"></i> Đặt trước
                                                                    </span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:when test="${b.BookingStatus == 'InProgress'}">
                                                            <c:choose>
                                                                <c:when test="${not empty b.ActualReturnDateTime or not empty b.ReturnSignature}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-800">
                                                                        <i class="fa-solid fa-circle-check text-emerald-600 mr-1 text-[10px]"></i> Đã trả xe
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-emerald-100 text-emerald-800">Đang thuê</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:when test="${b.BookingStatus == 'Completed'}"><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-800">Hoàn tất</span></c:when>
                                                        <c:when test="${b.BookingStatus == 'Cancelled'}">
                                                            <c:choose>
                                                                <c:when test="${not empty b.ReturnDateTime and b.ReturnDateTime.time < currNow.time}">
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800" title="Tự động hủy do quá ngày trả mà khách không đến nhận xe (No-show)">
                                                                        <i class="fa-solid fa-ban mr-1 text-[10px]"></i> Đã hủy (Quá hạn nhận)
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-red-100 text-red-800">Đã hủy</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:when>
                                                        <c:otherwise><span class="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-gray-100 text-gray-700">Chờ thanh toán</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="px-6 py-4 text-right">
                                                    <div class="inline-flex items-center gap-2">
                                                        <c:if test="${b.BookingStatus == 'Confirmed' and (empty b.ReturnDateTime or b.ReturnDateTime.time >= currNow.time)}">
                                                            <c:url var="handoverUrl" value="/staff/handover"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='${handoverUrl}'/>" class="px-3 py-1.5 bg-gray-900 text-white rounded-md text-xs font-semibold hover:bg-black">
                                                                Giao xe
                                                            </a>
                                                        </c:if>
                                                        <c:if test="${b.BookingStatus == 'InProgress' and empty b.ActualReturnDateTime and empty b.ReturnSignature}">
                                                            <c:url var="returnUrl" value="/staff/return-inspection"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='${returnUrl}'/>" class="px-3 py-1.5 bg-emerald-600 text-white rounded-md text-xs font-semibold hover:bg-emerald-700">
                                                                Trả xe
                                                            </a>
                                                        </c:if>
                                                        <c:if test="${b.BookingStatus == 'InProgress' or b.BookingStatus == 'Completed'}">
                                                            <c:url var="evidenceUrl" value="/staff/handover-evidence"><c:param name="bookingId" value="${b.BookingId}"/></c:url>
                                                            <a href="<c:out value='${evidenceUrl}'/>" class="px-2.5 py-1.5 border border-gray-300 rounded-md text-xs font-medium text-gray-700 bg-white hover:bg-gray-50" title="Biên bản giao xe">
                                                                Biên bản
                                                            </a>
                                                        </c:if>
                                                        <details class="text-xs relative">
                                                            <summary class="cursor-pointer px-2 py-1.5 text-gray-500 hover:text-gray-900 underline">Chi tiết</summary>
                                                            <div class="absolute right-0 mt-2 p-3 rounded-lg border border-gray-200 bg-white shadow-xl z-20 text-xs text-gray-700 space-y-1 w-64 text-left">
                                                                <p><span class="text-gray-500">Trạm nhận:</span> <c:out value="${b.PickupLocation}"/></p>
                                                                <p><span class="text-gray-500">Trạm trả:</span> <c:out value="${b.ReturnLocation}"/></p>
                                                                <p><span class="text-gray-500">Tổng tiền:</span> <strong><fmt:formatNumber value="${b.TotalAmount}" maxFractionDigits="0"/> ₫</strong></p>
                                                                <p><span class="text-gray-500">Đã trả:</span> <fmt:formatNumber value="${b.RentalPaid}" maxFractionDigits="0"/> ₫</p>
                                                                <p><span class="text-gray-500">Cọc yêu cầu:</span> <strong><fmt:formatNumber value="${b.DepositAmount}" maxFractionDigits="0"/> ₫</strong></p>
                                                                <p><span class="text-gray-500">Cọc đã thu:</span> <fmt:formatNumber value="${b.DepositPaid}" maxFractionDigits="0"/> ₫</p>
                                                            </div>
                                                        </details>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>

                    <!-- Phân trang -->
                    <c:if test="${pages > 1}">
                        <nav class="px-6 py-4 flex items-center justify-between border-t border-gray-100 text-sm bg-gray-50/30" aria-label="Phân trang">
                            <span class="text-gray-500 text-xs">Trang <strong class="text-gray-900 font-semibold"><c:out value="${page}"/></strong> / <c:out value="${pages}"/> (Tổng <c:out value="${total}"/> kết quả)</span>
                            <div class="flex gap-2">
                                <c:if test="${page > 1}">
                                    <c:url var="prevUrl" value="/staff/dashboard"><c:param name="tab" value="search"/><c:param name="q" value="${param.q}"/><c:param name="status" value="${param.status}"/><c:param name="from" value="${param.from}"/><c:param name="to" value="${param.to}"/><c:param name="page" value="${page - 1}"/></c:url>
                                    <a href="<c:out value='${prevUrl}'/>" class="px-3 py-1.5 border border-gray-300 rounded-md text-xs font-semibold text-gray-700 bg-white hover:bg-gray-50">← Trước</a>
                                </c:if>
                                <c:if test="${page < pages}">
                                    <c:url var="nextUrl" value="/staff/dashboard"><c:param name="tab" value="search"/><c:param name="q" value="${param.q}"/><c:param name="status" value="${param.status}"/><c:param name="from" value="${param.from}"/><c:param name="to" value="${param.to}"/><c:param name="page" value="${page + 1}"/></c:url>
                                    <a href="<c:out value='${nextUrl}'/>" class="px-3 py-1.5 border border-gray-300 rounded-md text-xs font-semibold text-gray-700 bg-white hover:bg-gray-50">Sau →</a>
                                </c:if>
                            </div>
                        </nav>
                    </c:if>
                </div>
            </div>

        </div>
    </main>
</div>

<script>
    function toggleAdvancedFilter() {
        var box = document.getElementById('advancedFilterBox');
        if (box) {
            box.classList.toggle('hidden');
        }
    }

    function switchTab(tabId) {
        // Ẩn tất cả tab panels
        var panels = document.querySelectorAll('.tab-panel');
        panels.forEach(function (panel) {
            panel.classList.add('hidden');
        });

        // Đặt lại style tất cả tab buttons
        var buttons = document.querySelectorAll('.tab-button');
        buttons.forEach(function (btn) {
            btn.classList.remove('border-gray-900', 'text-gray-900');
            btn.classList.add('border-transparent', 'text-gray-500');
        });

        // Hiện panel được chọn
        var activePanel = document.getElementById('panel-' + tabId);
        if (activePanel) {
            activePanel.classList.remove('hidden');
        }

        // Đánh dấu button được chọn
        var activeBtn = document.getElementById('tab-btn-' + tabId);
        if (activeBtn) {
            activeBtn.classList.add('border-gray-900', 'text-gray-900');
            activeBtn.classList.remove('border-transparent', 'text-gray-500');
        }

        // Cập nhật input ẩn và URL hash
        var inputTab = document.getElementById('formActiveTab');
        if (inputTab) {
            inputTab.value = tabId;
        }
        if (history.replaceState) {
            history.replaceState(null, null, '#' + tabId);
        } else {
            window.location.hash = tabId;
        }
    }

    function searchByPlate(plate) {
        var input = document.getElementById('searchInput');
        if (input) {
            input.value = plate;
        }
        var form = document.getElementById('searchForm');
        var inputTab = document.getElementById('formActiveTab');
        if (inputTab) {
            inputTab.value = 'search';
        }
        if (form) {
            form.submit();
        }
    }

    // Khởi tạo tab khi tải trang
    window.addEventListener('DOMContentLoaded', function () {
        var hash = window.location.hash ? window.location.hash.replace('#', '') : '';
        var serverTab = '${activeTabParam}';
        var tabToOpen = 'handovers';

        if (hash && document.getElementById('panel-' + hash)) {
            tabToOpen = hash;
        } else if (serverTab && document.getElementById('panel-' + serverTab)) {
            tabToOpen = serverTab;
        }
        switchTab(tabToOpen);
    });
</script>
</body>
</html>
