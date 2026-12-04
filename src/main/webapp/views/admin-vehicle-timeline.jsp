<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch Trình & Timeline Đội Xe - ACRS</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Inter', sans-serif; }
        /* Custom scrollbar for horizontal timeline */
        .timeline-scroll::-webkit-scrollbar {
            height: 8px;
        }
        .timeline-scroll::-webkit-scrollbar-track {
            background: #f1f5f9;
            border-radius: 4px;
        }
        .timeline-scroll::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 4px;
        }
        .timeline-scroll::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }
        .sticky-col {
            position: sticky;
            left: 0;
            z-index: 20;
        }
    </style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">

    <c:choose>
        <c:when test="${portalRole == 'manager'}">
            <c:set var="managerPage" value="timeline"/>
            <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>
        </c:when>
        <c:otherwise>
            <!-- Admin Sidebar -->
            <c:set var="adminPage" value="timeline"/>
            <%@ include file="admin-sidebar.jspf" %>
        </c:otherwise>
    </c:choose>

    <!-- Main Workspace -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        
        <!-- Header -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div class="flex items-center gap-3">
                <div class="w-10 h-10 rounded-lg bg-blue-50 text-blue-600 flex items-center justify-center text-lg">
                    <i class="fa-solid fa-calendar-days"></i>
                </div>
                <div>
                    <h1 class="text-xl font-bold text-gray-900 leading-tight">Lịch Trình Đội Xe (Fleet Schedule & Timeline)</h1>
                    <p class="text-xs text-gray-500">Giám sát xe đang thuê, phát hiện xe quá hạn chưa trả, lịch đặt trước và tình trạng gia hạn</p>
                </div>
            </div>
            
            <div class="flex items-center gap-4">
                <a href="${pageContext.request.contextPath}/${portalRole == 'manager' ? 'manager' : 'admin'}/vehicles" 
                   class="inline-flex items-center gap-2 px-3.5 py-1.5 text-xs font-semibold text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-lg transition border border-gray-300">
                    <i class="fa-solid fa-list-ul"></i> Xem dạng bảng vòng đời
                </a>
                <div class="h-5 w-px bg-gray-200"></div>
                <div class="flex items-center gap-3">
                    <span class="text-sm font-bold text-gray-900">${sessionScope.user != null ? sessionScope.user.fullName : 'Admin'}</span>
                    <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase">
                        ${sessionScope.user != null ? fn:substring(sessionScope.user.fullName, 0, 1) : 'A'}
                    </div>
                </div>
            </div>
        </header>

        <!-- Body Area -->
        <div class="flex-1 overflow-y-auto p-6 space-y-5">

            <!-- KPI Metric Cards (6 Cards) -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-6 gap-3.5">
                <div class="bg-white p-4 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-[11px] font-semibold text-gray-500 uppercase tracking-wider">Tổng số xe</p>
                        <h3 class="text-2xl font-bold text-gray-900 mt-0.5">${totalVehicles}</h3>
                    </div>
                    <div class="w-10 h-10 bg-slate-100 text-slate-700 rounded-xl flex items-center justify-center text-base">
                        <i class="fa-solid fa-car"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-blue-200 shadow-sm flex items-center justify-between ring-1 ring-blue-100">
                    <div>
                        <p class="text-[11px] font-semibold text-blue-700 uppercase tracking-wider">Đang cho thuê</p>
                        <h3 class="text-2xl font-bold text-blue-600 mt-0.5">${currentlyRented}</h3>
                    </div>
                    <div class="w-10 h-10 bg-blue-50 text-blue-600 rounded-xl flex items-center justify-center text-base">
                        <i class="fa-solid fa-key"></i>
                    </div>
                </div>

                <!-- OVERDUE / UNRETURNED KPI CARD (CRUCIAL) -->
                <div class="bg-white p-4 rounded-xl border border-rose-300 shadow-sm flex items-center justify-between ring-1 ring-rose-200">
                    <div>
                        <p class="text-[11px] font-bold text-rose-700 uppercase tracking-wider">Quá hạn chưa trả</p>
                        <h3 class="text-2xl font-black text-rose-600 mt-0.5">${overdueCount}</h3>
                    </div>
                    <div class="w-10 h-10 bg-rose-50 text-rose-600 rounded-xl flex items-center justify-center text-base ${overdueCount > 0 ? 'animate-bounce' : ''}">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-purple-200 shadow-sm flex items-center justify-between ring-1 ring-purple-100">
                    <div>
                        <p class="text-[11px] font-semibold text-purple-700 uppercase tracking-wider">Có gia hạn thuê</p>
                        <h3 class="text-2xl font-bold text-purple-700 mt-0.5">${extendedCount}</h3>
                    </div>
                    <div class="w-10 h-10 bg-purple-50 text-purple-600 rounded-xl flex items-center justify-center text-base">
                        <i class="fa-solid fa-clock-rotate-left"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-[11px] font-semibold text-gray-500 uppercase tracking-wider">Đặt trước (Tương lai)</p>
                        <h3 class="text-2xl font-bold text-amber-600 mt-0.5">${futureBooked}</h3>
                    </div>
                    <div class="w-10 h-10 bg-amber-50 text-amber-600 rounded-xl flex items-center justify-center text-base">
                        <i class="fa-regular fa-calendar-check"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-[11px] font-semibold text-gray-500 uppercase tracking-wider">Sẵn sàng tại bãi</p>
                        <h3 class="text-2xl font-bold text-emerald-600 mt-0.5">${availableCount}</h3>
                    </div>
                    <div class="w-10 h-10 bg-emerald-50 text-emerald-600 rounded-xl flex items-center justify-center text-base">
                        <i class="fa-solid fa-circle-check"></i>
                    </div>
                </div>
            </div>

            <!-- Toolbar: Navigation, Date Picker, Range & Filters -->
            <div class="bg-white p-4 rounded-xl border border-gray-200 shadow-sm flex flex-wrap items-center justify-between gap-4">
                
                <!-- Left: Time Window Navigation -->
                <div class="flex items-center gap-2 flex-wrap">
                    <a href="?startDate=${prevStartDate}&days=${days}&search=${search}&status=${statusFilter}" 
                       class="px-3 py-1.5 text-xs font-semibold bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-lg border border-gray-300 transition flex items-center gap-1.5"
                       title="Lùi lại ${days} ngày">
                        <i class="fa-solid fa-chevron-left text-[10px]"></i> Trước
                    </a>

                    <a href="?startDate=${thisWeekStartDate}&days=${days}&search=${search}&status=${statusFilter}" 
                       class="px-3 py-1.5 text-xs font-bold ${startDate == thisWeekStartDate ? 'bg-blue-600 text-white' : 'bg-gray-100 hover:bg-gray-200 text-gray-700'} rounded-lg border border-gray-300 transition">
                        <i class="fa-solid fa-crosshairs mr-1"></i> Hôm nay
                    </a>

                    <a href="?startDate=${nextStartDate}&days=${days}&search=${search}&status=${statusFilter}" 
                       class="px-3 py-1.5 text-xs font-semibold bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-lg border border-gray-300 transition flex items-center gap-1.5"
                       title="Tiến lên ${days} ngày">
                        Sau <i class="fa-solid fa-chevron-right text-[10px]"></i>
                    </a>

                    <!-- Direct Date Picker Form -->
                    <form action="" method="get" class="flex items-center gap-1.5 ml-2">
                        <input type="hidden" name="days" value="${days}">
                        <input type="hidden" name="search" value="${search}">
                        <input type="hidden" name="status" value="${statusFilter}">
                        <span class="text-xs font-medium text-gray-500">Từ:</span>
                        <input type="date" name="startDate" value="${startDate}" onchange="this.form.submit()" 
                               class="text-xs border border-gray-300 rounded-lg px-2.5 py-1.5 focus:outline-none focus:ring-2 focus:ring-blue-500">
                    </form>

                    <!-- Days View Toggle -->
                    <div class="inline-flex rounded-lg border border-gray-300 bg-gray-100 p-0.5 ml-2">
                        <a href="?startDate=${startDate}&days=7&search=${search}&status=${statusFilter}" 
                           class="px-2.5 py-1 text-xs font-medium rounded-md transition ${days == 7 ? 'bg-white shadow text-blue-600 font-bold' : 'text-gray-600 hover:text-gray-900'}">
                            7 ngày
                        </a>
                        <a href="?startDate=${startDate}&days=14&search=${search}&status=${statusFilter}" 
                           class="px-2.5 py-1 text-xs font-medium rounded-md transition ${days == 14 ? 'bg-white shadow text-blue-600 font-bold' : 'text-gray-600 hover:text-gray-900'}">
                            14 ngày
                        </a>
                        <a href="?startDate=${startDate}&days=30&search=${search}&status=${statusFilter}" 
                           class="px-2.5 py-1 text-xs font-medium rounded-md transition ${days == 30 ? 'bg-white shadow text-blue-600 font-bold' : 'text-gray-600 hover:text-gray-900'}">
                            30 ngày
                        </a>
                    </div>
                </div>

                <!-- Right: Search & Filter Form -->
                <form action="" method="get" class="flex items-center gap-2 flex-wrap">
                    <input type="hidden" name="startDate" value="${startDate}">
                    <input type="hidden" name="days" value="${days}">

                    <div class="relative">
                        <i class="fa-solid fa-magnifying-glass absolute left-3 top-2.5 text-gray-400 text-xs"></i>
                        <input type="text" name="search" value="${search}" placeholder="Biển số, tên xe, hãng..." 
                               class="pl-8 pr-3 py-1.5 text-xs border border-gray-300 rounded-lg w-48 sm:w-60 focus:outline-none focus:ring-2 focus:ring-blue-500">
                    </div>

                    <select name="status" class="text-xs border border-gray-300 rounded-lg px-2.5 py-1.5 focus:outline-none focus:ring-2 focus:ring-blue-500">
                        <option value="all" ${statusFilter == 'all' ? 'selected' : ''}>-- Tất cả xe --</option>
                        <option value="Overdue" ${statusFilter == 'Overdue' ? 'selected' : ''}>🔴 Xe quá hạn trả (Chưa trả)</option>
                        <option value="Extended" ${statusFilter == 'Extended' ? 'selected' : ''}>🟣 Có gia hạn thêm giờ</option>
                        <option value="Rented" ${statusFilter == 'Rented' ? 'selected' : ''}>🔵 Đang cho thuê</option>
                        <option value="Available" ${statusFilter == 'Available' ? 'selected' : ''}>🟢 Sẵn sàng tại bãi</option>
                        <option value="Maintenance" ${statusFilter == 'Maintenance' ? 'selected' : ''}>🟠 Đang bảo dưỡng</option>
                    </select>

                    <button type="submit" class="px-3.5 py-1.5 text-xs font-bold text-white bg-blue-600 hover:bg-blue-700 rounded-lg transition shadow-sm">
                        <i class="fa-solid fa-filter mr-1"></i> Lọc
                    </button>
                    <c:if test="${not empty search or statusFilter != 'all'}">
                        <a href="?startDate=${startDate}&days=${days}" class="text-xs text-gray-500 hover:text-red-600 px-2 py-1">
                            <i class="fa-solid fa-rotate-left"></i> Xóa lọc
                        </a>
                    </c:if>
                </form>
            </div>

            <!-- Legend Bar -->
            <div class="flex items-center justify-between text-xs bg-white px-4 py-2.5 rounded-lg border border-gray-200 text-gray-600 flex-wrap gap-3">
                <span class="font-bold text-gray-700"><i class="fa-solid fa-circle-info mr-1 text-blue-500"></i> Chú thích màu sắc:</span>
                <div class="flex items-center gap-4 flex-wrap">
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-3.5 h-3.5 rounded bg-blue-600 shadow-sm inline-block"></span>
                        <strong class="text-blue-900">Đang thuê (Hợp lệ)</strong>
                    </span>
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-3.5 h-3.5 rounded bg-rose-600 text-white text-[9px] flex items-center justify-center font-bold">!</span>
                        <strong class="text-rose-700 font-bold">Quá hạn trả (Chưa trả)</strong>
                    </span>
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-3.5 h-3.5 rounded bg-purple-600 text-white text-[9px] flex items-center justify-center font-bold">
                            <i class="fa-solid fa-clock"></i>
                        </span>
                        <strong class="text-purple-700 font-bold">Có gia hạn (+giờ)</strong>
                    </span>
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-3.5 h-3.5 rounded bg-amber-400 inline-block"></span>
                        <strong class="text-amber-900">Đặt trước (Tương lai)</strong>
                    </span>
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-3.5 h-3.5 rounded border border-dashed border-rose-400 bg-rose-50/70 inline-flex items-center justify-center text-[9px] text-rose-600">
                            <i class="fa-solid fa-lock"></i>
                        </span>
                        <strong class="text-rose-700">Chưa về bãi (Khóa lịch)</strong>
                    </span>
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-3.5 h-3.5 rounded border border-dashed border-emerald-400 bg-emerald-50 inline-block"></span>
                        <span class="text-emerald-700 font-medium">Trống (Sẵn sàng đón khách)</span>
                    </span>
                </div>
                <div class="text-[11px] text-gray-400 italic">
                    * Nhấp vào ô lịch để xem thông tin chi tiết & gia hạn
                </div>
            </div>

            <!-- Timeline Gantt Grid Container -->
            <div class="bg-white rounded-xl border border-gray-200 shadow-sm overflow-hidden flex flex-col">
                <div class="timeline-scroll overflow-x-auto">
                    <table class="w-full text-left border-collapse" style="min-width: 1050px;">
                        <!-- Header Row -->
                        <thead>
                            <tr class="bg-gray-100 text-gray-700 text-xs uppercase tracking-wider border-b border-gray-200">
                                <!-- Sticky Vehicle Column Header -->
                                <th class="sticky-col bg-gray-100 px-4 py-3.5 font-bold min-w-[270px] max-w-[270px] border-r border-gray-200 shadow-[2px_0_4px_rgba(0,0,0,0.04)]">
                                    <div class="flex items-center justify-between">
                                        <span>Phương tiện & Biển số</span>
                                        <span class="text-[11px] font-normal text-gray-500 lowercase">(${vehicles.size()} xe)</span>
                                    </div>
                                </th>

                                <!-- Dynamic Date Headers -->
                                <c:forEach var="dateInfo" items="${timelineDates}">
                                    <th class="px-2 py-3 text-center border-r border-gray-200 min-w-[135px] ${dateInfo.today ? 'bg-blue-600 text-white font-extrabold' : (dateInfo.past ? 'bg-gray-50 text-gray-500' : 'bg-white text-gray-800')}">
                                        <div class="flex flex-col items-center justify-center">
                                            <span class="text-[11px] font-medium leading-none mb-1 ${dateInfo.today ? 'text-blue-100' : ''}">
                                                ${dateInfo.dayOfWeek}
                                            </span>
                                            <span class="text-sm font-bold leading-none ${dateInfo.today ? 'text-white' : ''}">
                                                ${dateInfo.formattedDate}
                                            </span>
                                            <c:if test="${dateInfo.today}">
                                                <span class="mt-1 bg-white text-blue-700 text-[9px] font-extrabold px-1.5 py-0.2 rounded-full uppercase tracking-tighter">
                                                    HÔM NAY
                                                </span>
                                            </c:if>
                                        </div>
                                    </th>
                                </c:forEach>
                            </tr>
                        </thead>

                        <!-- Table Body -->
                        <tbody class="divide-y divide-gray-200 text-xs">
                            <c:choose>
                                <c:when test="${empty vehicles}">
                                    <tr>
                                        <td colspan="${timelineDates.size() + 1}" class="text-center py-12 text-gray-500">
                                            <i class="fa-solid fa-car-tunnel text-4xl text-gray-300 mb-3 block"></i>
                                            <p class="font-semibold text-gray-600">Không tìm thấy xe nào phù hợp với bộ lọc</p>
                                            <p class="text-xs text-gray-400 mt-1">Vui lòng điều chỉnh từ khóa tìm kiếm hoặc trạng thái lọc</p>
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="v" items="${vehicles}">
                                        <tr class="hover:bg-slate-50/70 transition-colors">
                                            
                                            <!-- Sticky Left Column: Vehicle Info -->
                                            <td class="sticky-col bg-white px-4 py-3 border-r border-gray-200 shadow-[2px_0_4px_rgba(0,0,0,0.04)] align-top">
                                                <div class="flex items-start gap-3">
                                                    <div class="w-12 h-12 rounded-lg bg-gray-100 overflow-hidden border border-gray-200 shrink-0 flex items-center justify-center">
                                                        <c:choose>
                                                            <c:when test="${not empty v.primaryImageUrl}">
                                                                <img src="${pageContext.request.contextPath}${fn:startsWith(v.primaryImageUrl, '/') ? '' : '/'}${v.primaryImageUrl}" alt="${v.modelName}" class="w-full h-full object-cover">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <i class="fa-solid fa-car text-gray-400 text-xl"></i>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <div class="flex-1 min-w-0">
                                                        <div class="flex items-center gap-1.5">
                                                            <span class="font-bold text-gray-900 truncate" title="${v.brandName} ${v.modelName}">
                                                                ${v.modelName}
                                                            </span>
                                                        </div>
                                                        <div class="mt-0.5 flex items-center gap-1.5">
                                                            <span class="inline-block px-1.5 py-0.5 bg-gray-900 text-white font-mono font-bold text-[10px] rounded">
                                                                ${v.licensePlate}
                                                            </span>
                                                            <span class="text-[11px] text-gray-500 truncate">${v.color}</span>
                                                        </div>
                                                        <div class="mt-1 flex items-center justify-between text-[10px] text-gray-400">
                                                            <span><i class="fa-solid fa-gauge-simple"></i> ${v.currentOdo} km</span>
                                                            <c:choose>
                                                                <c:when test="${v.isCurrentlyOverdue()}">
                                                                    <span class="text-rose-600 font-bold animate-pulse">● Quá hạn trả</span>
                                                                </c:when>
                                                                <c:when test="${v.vehicleStatus == 'Available'}">
                                                                    <span class="text-emerald-600 font-semibold">● Sẵn sàng</span>
                                                                </c:when>
                                                                <c:when test="${v.vehicleStatus == 'Reserved'}">
                                                                    <span class="text-amber-600 font-semibold">● Đã đặt</span>
                                                                </c:when>
                                                                <c:when test="${v.vehicleStatus == 'Rented'}">
                                                                    <span class="text-blue-600 font-semibold">● Đang thuê</span>
                                                                </c:when>
                                                                <c:when test="${v.vehicleStatus == 'Maintenance'}">
                                                                    <span class="text-rose-600 font-semibold">● Bảo dưỡng</span>
                                                                </c:when>
                                                                <c:when test="${v.vehicleStatus == 'Inactive'}">
                                                                    <span class="text-gray-500 font-semibold">● Ngừng HĐ</span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="text-gray-600 font-semibold">● ${v.vehicleStatus}</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </div>
                                                </div>
                                            </td>

                                            <!-- Timeline Day Cells -->
                                            <c:forEach var="dateInfo" items="${timelineDates}">
                                                <c:set var="dayBookings" value="${v.getBookingsOnDate(dateInfo.date)}"/>
                                                
                                                <td class="px-1.5 py-2 border-r border-gray-200 align-top ${dateInfo.today ? 'bg-blue-50/20' : (dateInfo.past ? 'bg-gray-50/40' : '')}">
                                                    
                                                    <c:choose>
                                                        <c:when test="${not empty dayBookings}">
                                                            <!-- Render Booking Blocks for this day -->
                                                            <div class="space-y-1.5">
                                                                <c:forEach var="b" items="${dayBookings}">
                                                                    <c:set var="cat" value="${b.timeCategory}"/>
                                                                    <c:set var="isOverdue" value="${b.isOverdueOnDate(dateInfo.date) || (dateInfo.today && b.isOverdue())}"/>
                                                                    
                                                                    <!-- Interactive Booking Card -->
                                                                    <div onclick="openBookingDetailModal(this)"
                                                                         class="cursor-pointer rounded-lg p-2 transition hover:shadow-md select-none border-l-4
                                                                                ${isOverdue ? 'bg-rose-50 border-rose-600 text-rose-950 shadow-sm ring-1 ring-rose-300' : 
                                                                                  (cat == 'current' ? 'bg-blue-50 border-blue-600 text-blue-950 shadow-sm ring-1 ring-blue-200/60' : 
                                                                                  (cat == 'future' ? 'bg-amber-50 border-amber-500 text-amber-950 ring-1 ring-amber-200/60' : 
                                                                                  'bg-slate-100 border-slate-400 text-slate-700 opacity-90'))}"
                                                                         data-booking-id="${b.bookingId}"
                                                                         data-booking-code="${b.bookingCode}"
                                                                         data-customer-name="${b.customerName}"
                                                                         data-customer-phone="${b.customerPhone}"
                                                                         data-vehicle="${v.modelName} (${v.licensePlate})"
                                                                         data-vehicle-plate="${v.licensePlate}"
                                                                         data-status="${b.bookingStatus}"
                                                                         data-category="${isOverdue ? 'overdue' : cat}"
                                                                         data-is-overdue="${isOverdue}"
                                                                         data-overdue-days="${b.overdueDays}"
                                                                         data-pickup="<fmt:formatDate value="${b.pickupDateTime}" pattern="dd/MM/yyyy HH:mm"/>"
                                                                         data-return="<fmt:formatDate value="${b.returnDateTime}" pattern="dd/MM/yyyy HH:mm"/>"
                                                                         data-extended="${b.extended}"
                                                                         data-extra-hours="${b.extraHours}"
                                                                         data-extra-amount="<fmt:formatNumber value="${b.extraAmount}" pattern="#,###"/> đ"
                                                                         data-extended-return="<fmt:formatDate value="${b.extendedReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/>"
                                                                         data-customer-note="${b.customerNote}"
                                                                         data-manager-note="${b.managerNote}"
                                                                         data-total="<fmt:formatNumber value="${b.totalAmount}" pattern="#,###"/> đ"
                                                                         data-deposit="<fmt:formatNumber value="${b.depositAmount}" pattern="#,###"/> đ">
                                                                        
                                                                        <!-- Card Top: Category badge + Extension Badge -->
                                                                        <div class="flex items-center justify-between gap-1 mb-1">
                                                                            <c:choose>
                                                                                <c:when test="${isOverdue}">
                                                                                    <span class="text-[9px] font-extrabold uppercase px-1 rounded bg-rose-600 text-white animate-pulse">
                                                                                        <i class="fa-solid fa-triangle-exclamation"></i> Quá hạn trả
                                                                                    </span>
                                                                                </c:when>
                                                                                <c:otherwise>
                                                                                    <span class="text-[9px] font-extrabold uppercase px-1 rounded 
                                                                                        ${cat == 'current' ? 'bg-blue-600 text-white' : 
                                                                                          (cat == 'future' ? 'bg-amber-500 text-white' : 'bg-slate-300 text-slate-700')}">
                                                                                        <c:choose>
                                                                                            <c:when test="${cat == 'current'}">Đang chạy</c:when>
                                                                                            <c:when test="${cat == 'future'}">Đặt trước</c:when>
                                                                                            <c:otherwise>Hoàn tất</c:otherwise>
                                                                                        </c:choose>
                                                                                    </span>
                                                                                </c:otherwise>
                                                                            </c:choose>

                                                                            <!-- Extension Pill if active -->
                                                                            <c:if test="${b.extended}">
                                                                                <span class="inline-flex items-center gap-0.5 bg-purple-600 text-white font-extrabold text-[9px] px-1 py-0.2 rounded shadow-sm" title="Có gia hạn thêm ${b.extraHours} giờ">
                                                                                    <i class="fa-solid fa-clock-rotate-left text-[8px]"></i> +${b.extraHours}h
                                                                                </span>
                                                                            </c:if>
                                                                            <c:if test="${isOverdue && !b.extended}">
                                                                                <span class="inline-flex items-center text-[9px] font-bold text-rose-700 bg-rose-100 px-1 py-0.2 rounded">
                                                                                    Chưa gia hạn
                                                                                </span>
                                                                            </c:if>
                                                                        </div>

                                                                        <!-- Customer Name -->
                                                                        <div class="font-bold text-[11px] truncate leading-tight ${isOverdue ? 'text-rose-950 font-extrabold' : 'text-gray-900'}">
                                                                            ${b.customerName}
                                                                        </div>

                                                                        <!-- Booking Code -->
                                                                        <div class="text-[9px] font-mono text-gray-500 truncate mt-0.5">
                                                                            ${b.bookingCode}
                                                                        </div>

                                                                        <!-- Direction Indicators & Overdue Info -->
                                                                        <div class="mt-1 flex flex-col gap-0.5 text-[9px]">
                                                                            <c:choose>
                                                                                <c:when test="${isOverdue}">
                                                                                    <span class="text-rose-700 font-bold flex items-center gap-1">
                                                                                        <i class="fa-solid fa-clock-rotate-left text-[8px]"></i> Quá hạn ${b.overdueDays} ngày (Chưa trả)
                                                                                    </span>
                                                                                    <span class="text-gray-500">
                                                                                        Hạn trả: <fmt:formatDate value="${b.extended ? b.extendedReturnDateTime : b.returnDateTime}" pattern="dd/MM HH:mm"/>
                                                                                    </span>
                                                                                </c:when>
                                                                                <c:otherwise>
                                                                                    <c:if test="${b.isStartOnDate(dateInfo.date)}">
                                                                                        <span class="text-emerald-700 font-semibold flex items-center gap-1">
                                                                                            <i class="fa-solid fa-arrow-down-left text-[8px]"></i> Nhận: <fmt:formatDate value="${b.pickupDateTime}" pattern="HH:mm"/>
                                                                                        </span>
                                                                                    </c:if>
                                                                                    <c:if test="${b.isEndOnDate(dateInfo.date)}">
                                                                                        <span class="text-red-700 font-semibold flex items-center gap-1">
                                                                                            <i class="fa-solid fa-arrow-up-right-from-square text-[8px]"></i> Trả: <fmt:formatDate value="${b.extended ? b.extendedReturnDateTime : b.returnDateTime}" pattern="HH:mm"/>
                                                                                        </span>
                                                                                    </c:if>
                                                                                </c:otherwise>
                                                                            </c:choose>
                                                                        </div>

                                                                    </div>
                                                                </c:forEach>
                                                            </div>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <!-- Empty Date Cell: Handle Rented / Maintenance / Available -->
                                                            <c:choose>
                                                                <c:when test="${v.hasActiveOrOverdueRental() && (dateInfo.future || dateInfo.today)}">
                                                                    <!-- Vehicle is rented and unreturned! LOCKED from future bookings! -->
                                                                    <div class="h-16 flex flex-col items-center justify-center rounded-lg border border-dashed border-rose-300 bg-rose-50/60 text-rose-800 p-1 text-center select-none shadow-sm"
                                                                         title="Xe đang được thuê và chưa trả về bãi. Lịch tạm khóa, chưa thể mở cho khách khác thuê!">
                                                                        <span class="text-[10px] font-bold text-rose-700 flex items-center gap-1">
                                                                            <i class="fa-solid fa-lock text-[9px] text-rose-600"></i> Chưa về bãi
                                                                        </span>
                                                                        <span class="text-[9px] text-rose-600/90 font-medium">Chờ thu hồi xe</span>
                                                                    </div>
                                                                </c:when>
                                                                <c:when test="${v.vehicleStatus == 'Maintenance'}">
                                                                    <!-- Vehicle in Maintenance: LOCKED -->
                                                                    <div class="h-16 flex flex-col items-center justify-center rounded-lg border border-dashed border-amber-300 bg-amber-50/50 text-amber-800 p-1 text-center select-none"
                                                                         title="Xe đang bảo dưỡng kỹ thuật tại xưởng, không thể nhận khách">
                                                                        <span class="text-[10px] font-bold text-amber-700 flex items-center gap-1">
                                                                            <i class="fa-solid fa-screwdriver-wrench text-[9px]"></i> Bảo dưỡng
                                                                        </span>
                                                                        <span class="text-[9px] text-amber-600/80 font-medium">Tạm khóa lịch</span>
                                                                    </div>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <!-- Truly Available in Lot -->
                                                                    <div class="h-16 flex flex-col items-center justify-center rounded-lg border border-dashed border-gray-200 text-gray-300 hover:border-emerald-300 hover:bg-emerald-50/30 transition group select-none">
                                                                        <c:choose>
                                                                            <c:when test="${dateInfo.today && v.vehicleStatus == 'Available'}">
                                                                                <span class="text-[10px] text-emerald-600 font-bold flex items-center gap-1">
                                                                                    <span class="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-ping"></span> Sẵn sàng
                                                                                </span>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <span class="text-[10px] text-gray-400 group-hover:text-emerald-600 transition">
                                                                                    <i class="fa-solid fa-check text-[9px] opacity-0 group-hover:opacity-100"></i> Trống
                                                                                </span>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                    </div>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:otherwise>
                                                    </c:choose>

                                                </td>
                                            </c:forEach>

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

    <!-- Interactive Detail Modal -->
    <div id="bookingModal" class="fixed inset-0 bg-black/50 z-50 flex items-center justify-center p-4 hidden backdrop-blur-sm">
        <div class="bg-white rounded-2xl shadow-2xl max-w-lg w-full overflow-hidden transform transition-all animate-in fade-in zoom-in duration-150">
            
            <!-- Modal Header -->
            <div class="px-6 py-4 bg-gradient-to-r from-[#0f172a] to-[#1e293b] text-white flex items-center justify-between">
                <div class="flex items-center gap-3">
                    <div class="w-9 h-9 rounded-lg bg-blue-500/20 border border-blue-400/30 flex items-center justify-center text-blue-400">
                        <i class="fa-solid fa-file-contract text-lg"></i>
                    </div>
                    <div>
                        <h3 class="text-base font-bold flex items-center gap-2">
                            <span id="modalBookingCode">BK-2026xxxx</span>
                            <span id="modalStatusBadge" class="text-[10px] font-bold px-2 py-0.5 rounded-full bg-blue-600 text-white uppercase">
                                Đang thuê
                            </span>
                        </h3>
                        <p class="text-xs text-gray-400" id="modalVehicleText">Mercedes-Benz C300 (29AC-71195)</p>
                    </div>
                </div>
                <button onclick="closeBookingModal()" class="w-8 h-8 rounded-full bg-white/10 hover:bg-white/20 text-gray-300 hover:text-white flex items-center justify-center transition">
                    <i class="fa-solid fa-xmark text-sm"></i>
                </button>
            </div>

            <!-- Modal Body -->
            <div class="p-6 space-y-4 max-h-[75vh] overflow-y-auto text-sm">
                
                <!-- Overdue Warning Banner (Shown only when overdue) -->
                <div id="modalOverdueBox" class="hidden bg-rose-50 border border-rose-300 rounded-xl p-3.5 space-y-1.5 text-xs text-rose-900">
                    <div class="flex items-center justify-between font-bold text-rose-700">
                        <span class="flex items-center gap-1.5 text-sm">
                            <i class="fa-solid fa-triangle-exclamation text-rose-600"></i> CẢNH BÁO: XE QUÁ HẠN CHƯA TRẢ
                        </span>
                        <span id="modalOverdueDaysBadge" class="bg-rose-600 text-white px-2 py-0.5 rounded text-[10px] font-extrabold">
                            Quá hạn 0 ngày
                        </span>
                    </div>
                    <p class="text-rose-800 text-[11px] leading-relaxed">
                        Xe đã quá thời hạn trả dự kiến nhưng khách hàng chưa làm thủ tục hoàn trả xe về bãi và chưa gửi yêu cầu gia hạn hợp lệ. Toàn bộ các ngày sau đó được tạm khóa (Chưa về bãi) để ngăn khách khác đặt trùng xe!
                    </p>
                </div>

                <!-- Customer Box -->
                <div class="bg-gray-50 p-3.5 rounded-xl border border-gray-200">
                    <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-2">Thông tin khách hàng</p>
                    <div class="flex items-center justify-between">
                        <div>
                            <p class="font-bold text-gray-900" id="modalCustomerName">Nguyễn Văn A</p>
                            <p class="text-xs text-gray-500 mt-0.5"><i class="fa-solid fa-phone mr-1"></i> <span id="modalCustomerPhone">0988777666</span></p>
                        </div>
                        <span id="modalCategoryBadge" class="text-xs font-bold px-2.5 py-1 rounded-lg bg-blue-100 text-blue-800">
                            Đang trong hành trình
                        </span>
                    </div>
                </div>

                <!-- Schedule Box -->
                <div class="border border-gray-200 rounded-xl p-3.5 space-y-2">
                    <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Lịch trình thuê xe</p>
                    <div class="grid grid-cols-2 gap-3 text-xs">
                        <div class="bg-gray-50 p-2.5 rounded-lg border border-gray-100">
                            <span class="text-gray-500 block mb-0.5"><i class="fa-solid fa-arrow-down-left text-emerald-600 mr-1"></i> Nhận xe:</span>
                            <strong class="text-gray-900 text-[13px]" id="modalPickupTime">--</strong>
                        </div>
                        <div class="bg-gray-50 p-2.5 rounded-lg border border-gray-100">
                            <span class="text-gray-500 block mb-0.5"><i class="fa-solid fa-arrow-up-right-from-square text-red-600 mr-1"></i> Trả ban đầu:</span>
                            <strong class="text-gray-900 text-[13px]" id="modalReturnTime">--</strong>
                        </div>
                    </div>
                </div>

                <!-- Extension Box (Crucial Highlight when extended = true) -->
                <div id="modalExtensionBox" class="hidden bg-purple-50 border border-purple-200 rounded-xl p-3.5 space-y-2 text-xs">
                    <div class="flex items-center justify-between">
                        <span class="font-bold text-purple-900 text-sm flex items-center gap-1.5">
                            <i class="fa-solid fa-clock-rotate-left text-purple-600"></i> Đã được duyệt gia hạn thêm giờ
                        </span>
                        <span id="modalExtraHoursBadge" class="bg-purple-600 text-white font-extrabold px-2 py-0.5 rounded-md text-xs">
                            +12h
                        </span>
                    </div>
                    <div class="grid grid-cols-2 gap-2 pt-1 text-gray-700">
                        <div>
                            <span class="text-gray-500 block text-[11px]">Hạn trả mới (Sau gia hạn):</span>
                            <strong class="text-purple-900 font-bold text-xs" id="modalExtendedReturn">--</strong>
                        </div>
                        <div>
                            <span class="text-gray-500 block text-[11px]">Phí gia hạn thêm:</span>
                            <strong class="text-purple-700 font-bold text-xs" id="modalExtraAmount">--</strong>
                        </div>
                    </div>
                    <div id="modalExtensionNotes" class="pt-2 border-t border-purple-200/60 text-[11px] text-gray-600 space-y-1">
                        <p><strong>Lý do khách hàng:</strong> <span id="modalCustomerNote">--</span></p>
                        <p><strong>Ghi chú duyệt:</strong> <span id="modalManagerNote">--</span></p>
                    </div>
                </div>

                <!-- Financial Summary Box -->
                <div class="bg-gray-50 p-3.5 rounded-xl border border-gray-200 flex items-center justify-between text-xs">
                    <div>
                        <span class="text-gray-500 block">Tổng tiền hợp đồng:</span>
                        <strong class="text-blue-700 text-base font-bold" id="modalTotalAmount">--</strong>
                    </div>
                    <div class="text-right">
                        <span class="text-gray-500 block">Tiền cọc giữ xe:</span>
                        <strong class="text-gray-800 text-sm font-semibold" id="modalDepositAmount">--</strong>
                    </div>
                </div>

            </div>

            <!-- Modal Footer -->
            <div class="px-6 py-4 bg-gray-50 border-t border-gray-200 flex items-center justify-between gap-3">
                <a id="modalDetailLink" href="#" 
                   class="inline-flex items-center gap-2 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-xs font-bold rounded-xl transition shadow-sm">
                    <i class="fa-solid fa-arrow-up-right-from-square"></i> Xem chi tiết hợp đồng
                </a>
                <button onclick="closeBookingModal()" 
                        class="px-4 py-2 bg-white hover:bg-gray-100 text-gray-700 border border-gray-300 text-xs font-semibold rounded-xl transition">
                    Đóng
                </button>
            </div>

        </div>
    </div>

    <!-- Modal Interaction Script -->
    <script>
        function openBookingDetailModal(el) {
            const bId = el.getAttribute('data-booking-id');
            const bCode = el.getAttribute('data-booking-code');
            const cName = el.getAttribute('data-customer-name');
            const cPhone = el.getAttribute('data-customer-phone');
            const vehicle = el.getAttribute('data-vehicle');
            const status = el.getAttribute('data-status');
            const category = el.getAttribute('data-category');
            const isOverdue = el.getAttribute('data-is-overdue') === 'true';
            const overdueDays = el.getAttribute('data-overdue-days') || '0';
            const pickup = el.getAttribute('data-pickup');
            const ret = el.getAttribute('data-return');
            const extended = el.getAttribute('data-extended') === 'true';
            const extraHours = el.getAttribute('data-extra-hours');
            const extraAmount = el.getAttribute('data-extra-amount');
            const extendedReturn = el.getAttribute('data-extended-return');
            const cNote = el.getAttribute('data-customer-note') || '--';
            const mNote = el.getAttribute('data-manager-note') || '--';
            const total = el.getAttribute('data-total');
            const deposit = el.getAttribute('data-deposit');

            document.getElementById('modalBookingCode').textContent = bCode;
            document.getElementById('modalVehicleText').textContent = vehicle;
            document.getElementById('modalCustomerName').textContent = cName;
            document.getElementById('modalCustomerPhone').textContent = cPhone || 'Chưa cập nhật';
            document.getElementById('modalPickupTime').textContent = pickup;
            document.getElementById('modalReturnTime').textContent = ret;
            document.getElementById('modalTotalAmount').textContent = total;
            document.getElementById('modalDepositAmount').textContent = deposit;

            // Status Badge
            const statusBadge = document.getElementById('modalStatusBadge');
            if (isOverdue) {
                statusBadge.textContent = 'Quá hạn trả xe';
                statusBadge.className = 'text-[10px] font-bold px-2 py-0.5 rounded-full bg-rose-600 text-white uppercase';
            } else {
                statusBadge.textContent = status;
                statusBadge.className = 'text-[10px] font-bold px-2 py-0.5 rounded-full bg-blue-600 text-white uppercase';
            }

            // Category Badge
            const catBadge = document.getElementById('modalCategoryBadge');
            if (isOverdue) {
                catBadge.textContent = 'Quá hạn trả (Chưa về bãi)';
                catBadge.className = 'text-xs font-bold px-2.5 py-1 rounded-lg bg-rose-100 text-rose-800';
            } else if (category === 'current') {
                catBadge.textContent = 'Đang lưu hành trên đường';
                catBadge.className = 'text-xs font-bold px-2.5 py-1 rounded-lg bg-blue-100 text-blue-800';
            } else if (category === 'future') {
                catBadge.textContent = 'Đặt trước trong tương lai';
                catBadge.className = 'text-xs font-bold px-2.5 py-1 rounded-lg bg-amber-100 text-amber-800';
            } else {
                catBadge.textContent = 'Hành trình đã hoàn tất';
                catBadge.className = 'text-xs font-bold px-2.5 py-1 rounded-lg bg-slate-100 text-slate-800';
            }

            // Overdue warning box handling
            const overdueBox = document.getElementById('modalOverdueBox');
            if (isOverdue) {
                overdueBox.classList.remove('hidden');
                document.getElementById('modalOverdueDaysBadge').textContent = 'Quá hạn ' + overdueDays + ' ngày';
            } else {
                overdueBox.classList.add('hidden');
            }

            // Extension box handling
            const extBox = document.getElementById('modalExtensionBox');
            if (extended) {
                extBox.classList.remove('hidden');
                document.getElementById('modalExtraHoursBadge').textContent = '+' + extraHours + ' giờ';
                document.getElementById('modalExtendedReturn').textContent = extendedReturn;
                document.getElementById('modalExtraAmount').textContent = extraAmount;
                document.getElementById('modalCustomerNote').textContent = cNote;
                document.getElementById('modalManagerNote').textContent = mNote;
            } else {
                extBox.classList.add('hidden');
            }

            // Detail link
            const link = document.getElementById('modalDetailLink');
            link.href = '${pageContext.request.contextPath}/admin/contract/detail?id=' + bId;

            document.getElementById('bookingModal').classList.remove('hidden');
        }

        function closeBookingModal() {
            document.getElementById('bookingModal').classList.add('hidden');
        }

        // Close on ESC or backdrop click
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') closeBookingModal();
        });
        document.getElementById('bookingModal').addEventListener('click', function(e) {
            if (e.target === this) closeBookingModal();
        });
    </script>
</body>
</html>
