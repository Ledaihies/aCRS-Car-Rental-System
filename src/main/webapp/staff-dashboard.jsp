<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Staff Portal - Dashboard</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
    </style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">

    <!-- Sidebar -->
    <aside class="w-64 bg-[#0f172a] border-r border-[#1e293b] flex flex-col justify-between shrink-0 text-white">
        <div>
            <!-- Logo -->
            <a href="${pageContext.request.contextPath}/staff/dashboard" class="h-16 flex items-center px-6 border-b border-[#1e293b] hover:opacity-80 transition-opacity">
                <svg class="w-6 h-6 mr-3 text-white" fill="currentColor" viewBox="0 0 24 24">
                    <path d="M18.92 6.01C18.72 5.42 18.16 5 17.5 5h-11c-.66 0-1.21.42-1.42 1.01L3 12v8c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-1h12v1c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-8l-2.08-5.99zM6.85 7h10.29l1.04 3H5.81l1.04-3zM19 17H5v-4.66l.12-.34h13.77l.11.34V17z"/>
                    <circle cx="7.5" cy="14.5" r="1.5"/>
                    <circle cx="16.5" cy="14.5" r="1.5"/>
                </svg>
                <span class="text-xl font-bold tracking-tight text-white">Staff Portal</span>
            </a>

            <!-- Menu -->
            <nav class="p-4 space-y-1.5">
                <a href="${pageContext.request.contextPath}/staff/dashboard" class="flex items-center px-4 py-2.5 text-sm font-semibold rounded-lg bg-[#334155] text-white">
                    <svg class="w-5 h-5 mr-3 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
                    Tra cứu Booking
                </a>
                <a href="${pageContext.request.contextPath}/staff/handover" class="flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-[#1e293b] hover:text-white transition">
                    <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                    Giao xe
                </a>
                <a href="${pageContext.request.contextPath}/staff/return-inspection" class="flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-[#1e293b] hover:text-white transition">
                    <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path></svg>
                    Trả xe
                </a>
                <a href="${pageContext.request.contextPath}/staff/lot-inspections" class="flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-[#1e293b] hover:text-white transition">
                    <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01"/></svg>
                    Xe lưu bãi lâu ngày
                </a>
            </nav>
        </div>

        <!-- Logout -->
        <div class="p-4 border-t border-[#1e293b]">
            <a href="${pageContext.request.contextPath}/logout" class="flex items-center px-4 py-2.5 text-sm font-medium text-gray-400 hover:text-red-400 hover:bg-[#1e293b] rounded-lg transition-colors">
                <svg class="w-5 h-5 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path></svg>
                Đăng xuất
            </a>
        </div>
    </aside>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#fafafa]">
        
        <!-- Header -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0">
            <h1 class="text-xl font-bold text-gray-900">Hoạt động vận hành (Operations)</h1>
            <div class="flex items-center">
                <span class="text-sm font-semibold text-gray-800 mr-3">${sessionScope.user.fullName} (Staff)</span>
                <div class="w-8 h-8 rounded bg-gray-900 flex items-center justify-center font-bold text-white text-sm uppercase">
                    ${fn:substring(sessionScope.user.fullName, 0, 1)}
                </div>
            </div>
        </header>

        <!-- Content Body -->
        <div class="flex-1 overflow-y-auto p-8">
            
            <!-- Thống kê (Stats) -->
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
                <!-- Card 1 -->
                <div class="bg-white rounded-xl border border-gray-200 p-6 flex items-center shadow-sm">
                    <div class="w-12 h-12 rounded-lg bg-gray-50 flex items-center justify-center mr-4">
                        <svg class="w-6 h-6 text-gray-800" fill="currentColor" viewBox="0 0 24 24">
                            <path d="M18.92 6.01C18.72 5.42 18.16 5 17.5 5h-11c-.66 0-1.21.42-1.42 1.01L3 12v8c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-1h12v1c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-8l-2.08-5.99zM6.85 7h10.29l1.04 3H5.81l1.04-3zM19 17H5v-4.66l.12-.34h13.77l.11.34V17z"/>
                        </svg>
                    </div>
                    <div>
                        <div class="text-2xl font-bold text-gray-900 leading-none">${pendingDeliveries != null ? pendingDeliveries : 0}</div>
                        <div class="text-sm text-gray-500 font-medium mt-1">Xe chờ giao hôm nay</div>
                    </div>
                </div>
                <!-- Card 2 -->
                <div class="bg-white rounded-xl border border-gray-200 p-6 flex items-center shadow-sm">
                    <div class="w-12 h-12 rounded-lg bg-gray-50 flex items-center justify-center mr-4">
                        <svg class="w-6 h-6 text-gray-800" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h10a8 8 0 018 8v2M3 10l6 6m-6-6l6-6"></path></svg>
                    </div>
                    <div>
                        <div class="text-2xl font-bold text-gray-900 leading-none">${pendingReturns != null ? pendingReturns : 0}</div>
                        <div class="text-sm text-gray-500 font-medium mt-1">Xe chờ trả hôm nay</div>
                    </div>
                </div>
                <!-- Card 3 -->
                <div class="bg-white rounded-xl border border-gray-200 p-6 flex items-center shadow-sm">
                    <div class="w-12 h-12 rounded-lg bg-gray-50 flex items-center justify-center mr-4">
                        <svg class="w-6 h-6 text-gray-800" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path></svg>
                    </div>
                    <div>
                        <div class="text-2xl font-bold text-gray-900 leading-none">${completedInspections != null ? completedInspections : 0}</div>
                        <div class="text-sm text-gray-500 font-medium mt-1">Đã hoàn tất kiểm tra</div>
                    </div>
                </div>
            </div>

            <!-- Block Tìm kiếm & Danh sách -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
                
                <div class="p-6 border-b border-gray-200">
                    <h2 class="text-lg font-bold text-gray-900 mb-4">Tìm kiếm Booking để Giao/Trả xe</h2>
                    
                    <form action="${pageContext.request.contextPath}/staff-dashboard" method="GET" class="flex items-center gap-3">
                        <div class="relative w-80">
                            <input type="text" name="search" value="${param.search}" placeholder="Nhập mã Booking, SĐT, hoặc Tên" 
                                   class="w-full pl-4 pr-10 py-2 border border-gray-300 rounded-md text-sm focus:outline-none focus:border-gray-900 focus:ring-1 focus:ring-gray-900">
                        </div>
                        <button type="submit" class="bg-black text-white px-5 py-2 rounded-md text-sm font-medium flex items-center hover:bg-gray-800 transition">
                            <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
                            Tìm kiếm
                        </button>
                    </form>
                </div>

                <!-- Bảng danh sách -->
                <div class="overflow-x-auto">
                    <table class="w-full text-left text-sm whitespace-nowrap">
                        <thead class="text-gray-500 font-semibold text-xs uppercase bg-white">
                            <tr>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">MÃ BOOKING</th>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">KHÁCH HÀNG</th>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">XE</th>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">THỜI GIAN</th>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">TRẠNG THÁI THANH TOÁN</th>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">TRẠNG THÁI QUY TRÌNH</th>
                                <th class="px-6 py-4 font-bold border-b border-gray-100">THAO TÁC</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-100">
                            <c:choose>
                                <c:when test="${empty bookings}">
                                    <tr>
                                        <td colspan="7" class="px-6 py-8 text-center text-gray-500">
                                            Không tìm thấy dữ liệu booking nào khớp với yêu cầu.
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="item" items="${bookings}">
                                        <tr class="hover:bg-gray-50 transition-colors">
                                            <td class="px-6 py-4 font-bold text-gray-900">${item.bookingCode}</td>
                                            <td class="px-6 py-4">
                                                <div class="font-medium text-gray-900">${item.customerName}</div>
                                                <div class="text-gray-500 text-xs mt-0.5">${item.customerPhone}</div>
                                            </td>
                                            <td class="px-6 py-4 text-gray-700">${item.carName}</td>
                                            <td class="px-6 py-4 text-gray-700">
                                                <c:if test="${item.bookingStatus == 'Confirmed'}">
                                                    Nhận: <fmt:formatDate value="${item.pickupDateTime}" pattern="dd/MM/yyyy HH:mm" />
                                                </c:if>
                                                <c:if test="${item.bookingStatus == 'InProgress'}">
                                                    Trả: <fmt:formatDate value="${item.returnDateTime}" pattern="dd/MM/yyyy HH:mm" />
                                                </c:if>
                                            </td>
                                            <td class="px-6 py-4">
                                                <!-- Để đơn giản ta hiển thị trạng thái thanh toán mặc định -->
                                                <span class="inline-flex items-center px-2 py-1 rounded text-xs font-semibold bg-green-100 text-green-700">
                                                    Đã thanh toán
                                                </span>
                                            </td>
                                            <td class="px-6 py-4">
                                                <span class="inline-flex items-center px-2 py-1 rounded text-xs font-semibold ${item.statusColorClass}">
                                                    ${item.statusText}
                                                </span>
                                            </td>
                                            <td class="px-6 py-4">
                                                <c:if test="${item.bookingStatus == 'Confirmed'}">
                                                    <a href="${pageContext.request.contextPath}/staff/handover?bookingId=${item.bookingId}" class="bg-black text-white px-3 py-1.5 rounded text-sm font-medium hover:bg-gray-800 transition flex items-center inline-block">
                                                        <svg class="w-4 h-4 mr-1.5 inline" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"></path></svg>
                                                        ${item.actionText}
                                                    </a>
                                                </c:if>
                                                <c:if test="${item.bookingStatus == 'InProgress'}">
                                                    <a href="${pageContext.request.contextPath}/staff/return-inspection?bookingId=${item.bookingId}" class="bg-white text-gray-700 border border-gray-300 px-3 py-1.5 rounded text-sm font-medium hover:bg-gray-50 transition flex items-center inline-block">
                                                        <svg class="w-4 h-4 mr-1.5 inline" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h10a8 8 0 018 8v2M3 10l6 6m-6-6l6-6"></path></svg>
                                                        ${item.actionText}
                                                    </a>
                                                </c:if>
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

</body>
</html>
