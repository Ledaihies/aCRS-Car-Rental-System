<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Vòng đời & Đội xe - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js"></script>
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">

    <c:set var="adminPage" value="vehicles"/>
    <%@ include file="admin-sidebar.jspf" %>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        
        <!-- Header -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div>
                <h1 class="text-xl font-bold text-gray-900">Quản lý Vòng đời & Đội xe (Fleet Lifecycle)</h1>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-sm font-bold text-gray-900">${sessionScope.user != null ? sessionScope.user.fullName : 'Admin'}</span>
                <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase">
                    ${sessionScope.user != null ? fn:substring(sessionScope.user.fullName, 0, 1) : 'A'}
                </div>
            </div>
        </header>

        <!-- Body Area -->
        <div class="flex-1 overflow-y-auto p-8 space-y-6">

            <!-- KPI Cards -->
            <div class="grid grid-cols-1 md:grid-cols-5 gap-4">
                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Tổng số xe</p>
                        <h3 class="text-2xl font-bold text-gray-900 mt-1">${totalVehicles}</h3>
                    </div>
                    <div class="w-12 h-12 bg-blue-50 text-blue-600 rounded-xl flex items-center justify-center text-xl">
                        <i class="fa-solid fa-car"></i>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Đang cho thuê</p>
                        <h3 class="text-2xl font-bold text-blue-600 mt-1">${rentedCount}</h3>
                    </div>
                    <div class="w-12 h-12 bg-blue-50 text-blue-600 rounded-xl flex items-center justify-center text-xl">
                        <i class="fa-solid fa-key"></i>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Sẵn sàng tại bãi</p>
                        <h3 class="text-2xl font-bold text-emerald-600 mt-1">${availableCount}</h3>
                    </div>
                    <div class="w-12 h-12 bg-emerald-50 text-emerald-600 rounded-xl flex items-center justify-center text-xl">
                        <i class="fa-solid fa-circle-check"></i>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Bảo dưỡng / Sự cố</p>
                        <h3 class="text-2xl font-bold text-amber-600 mt-1">${maintenanceCount}</h3>
                    </div>
                    <div class="w-12 h-12 bg-amber-50 text-amber-600 rounded-xl flex items-center justify-center text-xl">
                        <i class="fa-solid fa-wrench"></i>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Tổng lượt thuê đội</p>
                        <h3 class="text-2xl font-bold text-purple-600 mt-1">${totalFleetRentals}</h3>
                    </div>
                    <div class="w-12 h-12 bg-purple-50 text-purple-600 rounded-xl flex items-center justify-center text-xl">
                        <i class="fa-solid fa-route"></i>
                    </div>
                </div>
            </div>

            <!-- Filter & Search Bar -->
            <div class="bg-white p-4 rounded-xl border border-gray-200 shadow-sm">
                <form action="${pageContext.request.contextPath}/admin/vehicles" method="GET" class="flex flex-wrap items-center justify-between gap-4">
                    <div class="flex items-center gap-3 flex-1 min-w-[280px]">
                        <div class="relative w-full max-w-md">
                            <i class="fa-solid fa-magnifying-glass absolute left-3.5 top-3 text-gray-400"></i>
                            <input type="text" name="search" value="${search}" placeholder="Tìm theo biển số, tên xe, hãng, số khung..." 
                                   class="w-full pl-10 pr-4 py-2 bg-gray-50 border border-gray-200 rounded-lg text-sm focus:bg-white focus:ring-2 focus:ring-[#0f172a] focus:outline-none transition">
                        </div>
                        <select name="status" class="px-3 py-2 bg-gray-50 border border-gray-200 rounded-lg text-sm focus:bg-white focus:ring-2 focus:ring-[#0f172a] focus:outline-none">
                            <option value="all" ${status == 'all' ? 'selected' : ''}>-- Tất cả trạng thái --</option>
                            <option value="Available" ${status == 'Available' ? 'selected' : ''}>Sẵn sàng (Available)</option>
                            <option value="Rented" ${status == 'Rented' ? 'selected' : ''}>Đang thuê (Rented)</option>
                            <option value="Maintenance" ${status == 'Maintenance' ? 'selected' : ''}>Bảo dưỡng (Maintenance)</option>
                        </select>
                        <button type="submit" class="px-4 py-2 bg-[#0f172a] text-white rounded-lg text-sm font-semibold hover:bg-gray-800 transition">
                            <i class="fa-solid fa-filter mr-1"></i> Lọc
                        </button>
                        <c:if test="${not empty search or (status != 'all' and not empty status)}">
                            <a href="${pageContext.request.contextPath}/admin/vehicles" class="text-xs text-gray-500 hover:text-red-500 underline">Xóa lọc</a>
                        </c:if>
                    </div>
                    <div class="text-sm text-gray-500 font-medium">
                        Hiển thị <span class="font-bold text-gray-900">${fn:length(vehicles)}</span> chiếc xe
                    </div>
                </form>
            </div>

            <!-- Vehicles Table -->
            <div class="bg-white rounded-xl border border-gray-200 shadow-sm overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full text-left border-collapse">
                        <thead>
                            <tr class="bg-gray-50/80 border-b border-gray-200 text-xs font-bold text-gray-500 uppercase tracking-wider">
                                <th class="py-4 px-6">Xe & Biển số</th>
                                <th class="py-4 px-6">Phân khúc / Đời</th>
                                <th class="py-4 px-6">Thông số hiện tại</th>
                                <th class="py-4 px-6">Số khung / Số máy</th>
                                <th class="py-4 px-6">Đăng kiểm</th>
                                <th class="py-4 px-6 text-center">Lượt thuê</th>
                                <th class="py-4 px-6 text-center">Sự cố</th>
                                <th class="py-4 px-6">Trạng thái</th>
                                <th class="py-4 px-6 text-right">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-100 text-sm">
                            <c:forEach var="v" items="${vehicles}">
                                <tr class="hover:bg-gray-50/60 transition">
                                    <td class="py-4 px-6">
                                        <div class="flex items-center gap-3">
                                            <div class="w-14 h-10 rounded-lg bg-gray-100 border border-gray-200 overflow-hidden shrink-0 flex items-center justify-center">
                                                <c:choose>
                                                    <c:when test="${not empty v.PrimaryImageUrl}">
                                                        <img src="${v.PrimaryImageUrl}" alt="${v.ModelName}" class="w-full h-full object-cover">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <i class="fa-solid fa-car text-gray-400"></i>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                            <div>
                                                <div class="font-bold text-gray-900 hover:text-blue-600">
                                                    <a href="${pageContext.request.contextPath}/admin/vehicles/detail?id=${v.VehicleId}">
                                                        ${v.ModelName}
                                                    </a>
                                                </div>
                                                <div class="inline-block mt-0.5 px-2 py-0.5 bg-gray-100 border border-gray-300 rounded text-xs font-mono font-bold text-gray-800">
                                                    ${v.LicensePlate}
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="py-4 px-6 text-gray-600">
                                        <div><span class="font-medium text-gray-800">${v.BrandName}</span> - ${v.TypeName}</div>
                                        <div class="text-xs text-gray-400 mt-0.5">${v.SeatCount} chỗ | Năm ${v.ModelYear}</div>
                                    </td>
                                    <td class="py-4 px-6 text-gray-600">
                                        <div class="font-semibold text-gray-900"><fmt:formatNumber value="${v.CurrentOdo}" type="number"/> km</div>
                                        <div class="text-xs text-gray-400 mt-0.5">Xăng/Pin: <span class="font-medium text-gray-700">${v.CurrentFuelPercent}%</span></div>
                                    </td>
                                    <td class="py-4 px-6 text-xs font-mono text-gray-600">
                                        <div>SK: <span class="text-gray-900">${not empty v.ChassisNumber ? v.ChassisNumber : '---'}</span></div>
                                        <div>SM: <span class="text-gray-900">${not empty v.EngineNumber ? v.EngineNumber : '---'}</span></div>
                                    </td>
                                    <td class="py-4 px-6 text-xs text-gray-600">
                                        <c:choose>
                                            <c:when test="${not empty v.InspectionDate}">
                                                <fmt:formatDate value="${v.InspectionDate}" pattern="dd/MM/yyyy"/>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-gray-400">Chưa ghi nhận</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="py-4 px-6 text-center">
                                        <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-bold bg-blue-50 text-blue-700 border border-blue-200">
                                            ${v.TotalRentals} lượt
                                        </span>
                                    </td>
                                    <td class="py-4 px-6 text-center">
                                        <c:choose>
                                            <c:when test="${v.TotalIncidents > 0}">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-bold bg-red-50 text-red-700 border border-red-200">
                                                    <i class="fa-solid fa-triangle-exclamation mr-1"></i> ${v.TotalIncidents} vụ
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-xs text-emerald-600 font-semibold">0 vụ</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="py-4 px-6">
                                        <c:choose>
                                            <c:when test="${v.VehicleStatus == 'Available'}">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 border border-emerald-200">
                                                    Sẵn sàng
                                                </span>
                                            </c:when>
                                            <c:when test="${v.VehicleStatus == 'Reserved'}">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-amber-50 text-amber-700 border border-amber-200">
                                                    Đã đặt trước
                                                </span>
                                            </c:when>
                                            <c:when test="${v.VehicleStatus == 'Rented'}">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-blue-50 text-blue-700 border border-blue-200">
                                                    Đang thuê
                                                </span>
                                            </c:when>
                                            <c:when test="${v.VehicleStatus == 'Maintenance'}">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-rose-50 text-rose-700 border border-rose-200">
                                                    Bảo dưỡng / Đăng kiểm
                                                </span>
                                            </c:when>
                                            <c:when test="${v.VehicleStatus == 'Inactive'}">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-gray-100 text-gray-600 border border-gray-200">
                                                    Ngừng HĐ
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-gray-100 text-gray-700 border border-gray-200">
                                                    ${v.VehicleStatus}
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="py-4 px-6 text-right">
                                        <a href="${pageContext.request.contextPath}/admin/vehicles/detail?id=${v.VehicleId}" 
                                           class="inline-flex items-center gap-1.5 px-3 py-1.5 bg-[#0f172a] text-white hover:bg-gray-800 rounded-lg text-xs font-semibold shadow-sm transition">
                                            <i class="fa-solid fa-timeline"></i>
                                            Vòng đời
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty vehicles}">
                                <tr>
                                    <td colspan="9" class="py-12 text-center text-gray-500">
                                        <i class="fa-solid fa-car-tunnel text-4xl text-gray-300 mb-3 block"></i>
                                        Không tìm thấy phương tiện nào phù hợp với bộ lọc.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </main>
</body>
</html>
