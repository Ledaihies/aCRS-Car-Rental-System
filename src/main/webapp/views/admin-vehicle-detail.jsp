<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ sơ Vòng đời Xe: ${vehicle.LicensePlate} - Admin</title>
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
            <div class="flex items-center gap-4">
                <a href="${pageContext.request.contextPath}/admin/vehicles" class="p-2 text-gray-400 hover:text-gray-900 hover:bg-gray-100 rounded-lg transition">
                    <i class="fa-solid fa-arrow-left text-lg"></i>
                </a>
                <div>
                    <h1 class="text-xl font-bold text-gray-900">Hồ sơ & Vòng đời Xe</h1>
                </div>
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

            <!-- Vehicle Identity Card -->
            <div class="bg-white rounded-2xl border border-gray-200 shadow-sm p-6">
                <div class="flex flex-col lg:flex-row items-start lg:items-center justify-between gap-6">
                    <div class="flex flex-col sm:flex-row items-start sm:items-center gap-6">
                        <div class="w-32 h-24 rounded-xl bg-gray-100 border border-gray-200 overflow-hidden shrink-0 flex items-center justify-center">
                            <c:choose>
                                <c:when test="${not empty vehicle.PrimaryImageUrl}">
                                    <img src="${vehicle.PrimaryImageUrl}" alt="${vehicle.ModelName}" class="w-full h-full object-cover">
                                </c:when>
                                <c:otherwise>
                                    <i class="fa-solid fa-car text-4xl text-gray-400"></i>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div>
                            <div class="flex items-center gap-3">
                                <h2 class="text-2xl font-bold text-gray-900">${vehicle.ModelName}</h2>
                                <span class="px-3 py-1 bg-gray-900 text-white font-mono font-bold text-sm rounded-lg shadow-sm">
                                    ${vehicle.LicensePlate}
                                </span>
                                <c:choose>
                                    <c:when test="${vehicle.VehicleStatus == 'Available'}">
                                        <span class="px-3 py-1 bg-emerald-50 text-emerald-700 text-xs font-semibold rounded-full border border-emerald-200">
                                            Sẵn sàng tại bãi
                                        </span>
                                    </c:when>
                                    <c:when test="${vehicle.VehicleStatus == 'Reserved'}">
                                        <span class="px-3 py-1 bg-amber-50 text-amber-700 text-xs font-semibold rounded-full border border-amber-200">
                                            Đã đặt trước
                                        </span>
                                    </c:when>
                                    <c:when test="${vehicle.VehicleStatus == 'Rented'}">
                                        <span class="px-3 py-1 bg-blue-50 text-blue-700 text-xs font-semibold rounded-full border border-blue-200">
                                            Đang cho thuê
                                        </span>
                                    </c:when>
                                                                        <c:when test="${vehicle.VehicleStatus == 'Maintenance'}">
                                        <span class="px-3 py-1 bg-rose-50 text-rose-700 text-xs font-semibold rounded-full border border-rose-200">
                                            Bảo dưỡng / Đăng kiểm
                                        </span>
                                    </c:when>
                                    <c:when test="${vehicle.VehicleStatus == 'Inactive'}">
                                        <span class="px-3 py-1 bg-gray-100 text-gray-600 text-xs font-semibold rounded-full border border-gray-200">
                                            Ngừng kinh doanh
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="px-3 py-1 bg-gray-100 text-gray-700 text-xs font-semibold rounded-full border border-gray-200">
                                            ${vehicle.VehicleStatus}
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="grid grid-cols-2 sm:grid-cols-4 gap-x-6 gap-y-1 mt-3 text-sm text-gray-600">
                                <div><span class="text-gray-400">Hãng:</span> <strong class="text-gray-800">${vehicle.BrandName}</strong></div>
                                <div><span class="text-gray-400">Dòng:</span> <strong class="text-gray-800">${vehicle.TypeName}</strong></div>
                                <div><span class="text-gray-400">Số chỗ:</span> <strong class="text-gray-800">${vehicle.SeatCount} chỗ</strong></div>
                                <div><span class="text-gray-400">Năm SX:</span> <strong class="text-gray-800">${vehicle.ModelYear}</strong></div>
                                <div><span class="text-gray-400">Màu sơn:</span> <strong class="text-gray-800">${vehicle.Color}</strong></div>
                                <div><span class="text-gray-400">Hộp số:</span> <strong class="text-gray-800">${vehicle.Transmission}</strong></div>
                                <div><span class="text-gray-400">Nhiên liệu:</span> <strong class="text-gray-800">${vehicle.FuelType}</strong></div>
                                <div><span class="text-gray-400">Bãi xe:</span> <strong class="text-gray-800">${vehicle.ParkingLocation}</strong></div>
                            </div>
                        </div>
                    </div>

                    <!-- Tech specs box -->
                    <div class="w-full lg:w-auto bg-gray-50 border border-gray-200 rounded-xl p-4 text-xs font-mono space-y-1.5 shrink-0">
                        <div class="flex justify-between gap-6">
                            <span class="text-gray-500 font-sans">Số khung (Chassis):</span>
                            <span class="font-bold text-gray-900">${not empty vehicle.ChassisNumber ? vehicle.ChassisNumber : '---'}</span>
                        </div>
                        <div class="flex justify-between gap-6">
                            <span class="text-gray-500 font-sans">Số máy (Engine):</span>
                            <span class="font-bold text-gray-900">${not empty vehicle.EngineNumber ? vehicle.EngineNumber : '---'}</span>
                        </div>
                        <div class="flex justify-between gap-6">
                            <span class="text-gray-500 font-sans">Hạn đăng kiểm:</span>
                            <span class="font-bold text-gray-900">
                                <c:choose>
                                    <c:when test="${not empty vehicle.InspectionDate}">
                                        <fmt:formatDate value="${vehicle.InspectionDate}" pattern="dd/MM/yyyy"/>
                                    </c:when>
                                    <c:otherwise>---</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="flex justify-between gap-6 pt-1 border-t border-gray-200">
                            <span class="text-gray-500 font-sans">ODO hiện tại:</span>
                            <span class="font-bold text-blue-600"><fmt:formatNumber value="${vehicle.CurrentOdo}" type="number"/> km</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 4 KPI Metrics for this Vehicle -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm">
                    <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Tổng số lượt thuê</p>
                    <div class="flex items-center justify-between mt-2">
                        <span class="text-2xl font-bold text-gray-900">${vehicle.TotalRentals} lượt</span>
                        <div class="w-10 h-10 rounded-lg bg-blue-50 text-blue-600 flex items-center justify-center">
                            <i class="fa-solid fa-receipt"></i>
                        </div>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm">
                    <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Doanh thu mang lại</p>
                    <div class="flex items-center justify-between mt-2">
                        <span class="text-2xl font-bold text-emerald-600">
                            <fmt:formatNumber value="${vehicle.TotalRevenue}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                        </span>
                        <div class="w-10 h-10 rounded-lg bg-emerald-50 text-emerald-600 flex items-center justify-center">
                            <i class="fa-solid fa-coins"></i>
                        </div>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm">
                    <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Sự cố / Hư hại</p>
                    <div class="flex items-center justify-between mt-2">
                        <span class="text-2xl font-bold ${vehicle.TotalIncidents > 0 ? 'text-red-600' : 'text-gray-900'}">
                            ${vehicle.TotalIncidents} vụ
                        </span>
                        <div class="w-10 h-10 rounded-lg bg-red-50 text-red-600 flex items-center justify-center">
                            <i class="fa-solid fa-triangle-exclamation"></i>
                        </div>
                    </div>
                </div>

                <div class="bg-white p-5 rounded-xl border border-gray-200 shadow-sm">
                    <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Chi phí sửa chữa đã duyệt</p>
                    <div class="flex items-center justify-between mt-2">
                        <span class="text-2xl font-bold text-amber-600">
                            <fmt:formatNumber value="${vehicle.TotalRepairCost}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                        </span>
                        <div class="w-10 h-10 rounded-lg bg-amber-50 text-amber-600 flex items-center justify-center">
                            <i class="fa-solid fa-screwdriver-wrench"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Tabs Navigation -->
            <div class="bg-white rounded-2xl border border-gray-200 shadow-sm overflow-hidden">
                <div class="flex border-b border-gray-200 bg-gray-50/50 px-6 pt-3 gap-8">
                    <button type="button" onclick="switchTab('rentals')" id="tab-btn-rentals" 
                            class="pb-3 text-sm font-bold border-b-2 border-[#0f172a] text-[#0f172a] flex items-center gap-2 transition">
                        <i class="fa-solid fa-history"></i> Lịch sử khách thuê (${fn:length(rentals)})
                    </button>
                    <button type="button" onclick="switchTab('incidents')" id="tab-btn-incidents" 
                            class="pb-3 text-sm font-medium border-b-2 border-transparent text-gray-500 hover:text-gray-800 flex items-center gap-2 transition">
                        <i class="fa-solid fa-car-burst"></i> Sự cố & Hư hỏng (${fn:length(incidents)})
                    </button>
                    <button type="button" onclick="switchTab('maintenances')" id="tab-btn-maintenances" 
                            class="pb-3 text-sm font-medium border-b-2 border-transparent text-gray-500 hover:text-gray-800 flex items-center gap-2 transition">
                        <i class="fa-solid fa-screwdriver-wrench"></i> Lịch sử bảo dưỡng & Đăng kiểm (${fn:length(maintenances)})
                    </button>
                </div>

                <!-- Tab 1: Rentals History -->
                <div id="tab-pane-rentals" class="p-6">
                    <c:choose>
                        <c:when test="${not empty rentals}">
                            <div class="overflow-x-auto">
                                <table class="w-full text-left border-collapse text-sm">
                                    <thead>
                                        <tr class="border-b border-gray-200 text-xs font-bold text-gray-500 uppercase tracking-wider">
                                            <th class="py-3 px-4">Mã Booking</th>
                                            <th class="py-3 px-4">Khách hàng</th>
                                            <th class="py-3 px-4">Thời gian nhận - trả</th>
                                            <th class="py-3 px-4">Nhân viên phục vụ</th>
                                            <th class="py-3 px-4 text-right">Tổng tiền</th>
                                            <th class="py-3 px-4 text-center">Trạng thái</th>
                                        </tr>
                                    </thead>
                                    <tbody class="divide-y divide-gray-100">
                                        <c:forEach var="r" items="${rentals}">
                                            <tr class="hover:bg-gray-50 transition">
                                                <td class="py-4 px-4 font-mono font-bold text-gray-900">
                                                    ${r.BookingCode}
                                                </td>
                                                <td class="py-4 px-4">
                                                    <div class="font-bold text-gray-900">${r.CustomerName}</div>
                                                    <div class="text-xs text-gray-500">${r.PhoneNumber} • CCCD: ${r.CitizenId}</div>
                                                </td>
                                                <td class="py-4 px-4 text-xs text-gray-600">
                                                    <div><strong>Nhận:</strong> <fmt:formatDate value="${r.PickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></div>
                                                    <div><strong>Trả:</strong> <fmt:formatDate value="${r.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></div>
                                                    <c:if test="${not empty r.ActualReturnDateTime}">
                                                        <div class="text-emerald-600"><strong>Thực tế trả:</strong> <fmt:formatDate value="${r.ActualReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></div>
                                                    </c:if>
                                                </td>
                                                <td class="py-4 px-4 text-xs text-gray-600">
                                                    <div>Giao: <span class="font-medium text-gray-800">${not empty r.HandoverStaff ? r.HandoverStaff : '---'}</span></div>
                                                    <div>Nhận: <span class="font-medium text-gray-800">${not empty r.ReturnStaff ? r.ReturnStaff : '---'}</span></div>
                                                </td>
                                                <td class="py-4 px-4 text-right font-bold text-gray-900">
                                                    <fmt:formatNumber value="${r.TotalAmount}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                </td>
                                                <td class="py-4 px-4 text-center">
                                                    <c:choose>
                                                        <c:when test="${r.BookingStatus == 'Completed'}">
                                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 border border-emerald-200">
                                                                Hoàn tất
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${r.BookingStatus == 'InProgress' && not empty r.ActualReturnDateTime}">
                                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-purple-50 text-purple-700 border border-purple-200">
                                                                Đã trả xe
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${r.BookingStatus == 'InProgress'}">
                                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-blue-50 text-blue-700 border border-blue-200">
                                                                Đang thuê
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-700">
                                                                ${r.BookingStatus}
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <c:if test="${r.HasIncidents > 0}">
                                                        <span class="block mt-1 text-[11px] font-bold text-red-600">
                                                            <i class="fa-solid fa-triangle-exclamation"></i> Có sự cố
                                                        </span>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="py-12 text-center text-gray-400">
                                <i class="fa-solid fa-receipt text-4xl mb-3 block"></i>
                                Chiếc xe này chưa có lịch sử cho thuê nào.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Tab 2: Danh sách sự cố & Hư hỏng -->
                <div id="tab-pane-incidents" class="p-6 hidden">
                    <c:choose>
                        <c:when test="${not empty incidents}">
                            <div class="overflow-x-auto">
                                <table class="w-full text-left border-collapse text-sm">
                                    <thead>
                                        <tr class="border-b border-gray-200 text-xs font-bold text-gray-500 uppercase tracking-wider bg-gray-50/70">
                                            <th class="py-3 px-4">Mã Booking / Thời điểm</th>
                                            <th class="py-3 px-4">Khách thuê</th>
                                            <th class="py-3 px-4">Loại sự cố</th>
                                            <th class="py-3 px-4">Chi tiết sự cố</th>
                                            <th class="py-3 px-4 text-center">Trạng thái</th>
                                        </tr>
                                    </thead>
                                    <tbody class="divide-y divide-gray-100">
                                        <c:forEach var="inc" items="${incidents}">
                                            <tr class="hover:bg-gray-50 transition">
                                                <td class="py-3.5 px-4 whitespace-nowrap">
                                                    <div class="font-mono font-bold text-gray-900"><c:out value="${inc.BookingCode}"/></div>
                                                    <div class="text-xs text-gray-500 mt-0.5">
                                                        <fmt:formatDate value="${inc.IncidentDateTime}" pattern="dd/MM/yyyy HH:mm"/>
                                                    </div>
                                                </td>
                                                <td class="py-3.5 px-4 whitespace-nowrap">
                                                    <div class="font-bold text-gray-900 text-xs"><c:out value="${inc.CustomerName}"/></div>
                                                    <div class="text-[11px] text-gray-500 mt-0.5"><c:out value="${inc.CustomerPhone}"/></div>
                                                </td>
                                                <td class="py-3.5 px-4 whitespace-nowrap">
                                                    <c:choose>
                                                        <c:when test="${inc.IncidentType == 'TirePuncture'}">
                                                            <span class="inline-flex items-center gap-1 rounded bg-amber-50 px-2 py-0.5 text-xs font-bold text-amber-800 border border-amber-200">
                                                                <i class="fa-solid fa-circle-dot"></i> Thủng / Hư lốp
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${inc.IncidentType == 'Scratch'}">
                                                            <span class="inline-flex items-center gap-1 rounded bg-orange-50 px-2 py-0.5 text-xs font-bold text-orange-800 border border-orange-200">
                                                                <i class="fa-solid fa-car-burst"></i> Trầy xước thân vỏ
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${inc.IncidentType == 'Collision'}">
                                                            <span class="inline-flex items-center gap-1 rounded bg-red-50 px-2 py-0.5 text-xs font-bold text-red-800 border border-red-200">
                                                                <i class="fa-solid fa-car-crash"></i> Va chạm / Tai nạn
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${inc.IncidentType == 'EngineIssue'}">
                                                            <span class="inline-flex items-center gap-1 rounded bg-red-50 px-2 py-0.5 text-xs font-bold text-red-800 border border-red-200">
                                                                <i class="fa-solid fa-triangle-exclamation"></i> Hỏng hóc động cơ
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center gap-1 rounded bg-rose-50 px-2 py-0.5 text-xs font-bold text-rose-800 border border-rose-200">
                                                                <c:out value="${inc.IncidentType}"/>
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="py-3.5 px-4">
                                                    <p class="text-xs text-gray-800 font-medium whitespace-pre-line leading-relaxed"><c:out value="${inc.Description}"/></p>
                                                </td>
                                                <td class="py-3.5 px-4 text-center whitespace-nowrap">
                                                    <c:choose>
                                                        <c:when test="${inc.Status == 'ManagerApproved' || inc.Status == 'Approved'}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 border border-emerald-200">
                                                                Đã duyệt bồi thường
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${inc.Status == 'Resolved'}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-blue-50 text-blue-700 border border-blue-200">
                                                                Đã giải quyết
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${inc.Status == 'Pending'}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-amber-50 text-amber-700 border border-amber-200">
                                                                Chờ duyệt
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${inc.Status == 'Rejected'}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-600">
                                                                Từ chối
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-700">
                                                                ${inc.Status}
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="py-12 text-center text-gray-400">
                                <i class="fa-solid fa-shield-halved text-4xl text-emerald-400 mb-3 block"></i>
                                <span class="text-emerald-700 font-semibold">Tình trạng hoàn hảo!</span> Chiếc xe này chưa từng ghi nhận sự cố hay va quẹt nào.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Tab 3: Lịch sử bảo dưỡng & Đăng kiểm xe -->
                <div id="tab-pane-maintenances" class="p-6 hidden">
                    <c:choose>
                        <c:when test="${not empty maintenances}">
                            <div class="overflow-x-auto">
                                <table class="w-full text-left border-collapse text-sm">
                                    <thead>
                                        <tr class="border-b border-gray-200 text-xs font-bold text-gray-500 uppercase tracking-wider bg-gray-50/70">
                                            <th class="py-3 px-4">Ngày thực hiện</th>
                                            <th class="py-3 px-4">Phân loại & Hạng mục</th>
                                            <th class="py-3 px-4">Nhân viên phụ trách</th>
                                            <th class="py-3 px-4">Số ODO</th>
                                            <th class="py-3 px-4 text-right">Chi phí</th>
                                            <th class="py-3 px-4 text-center">Chứng từ</th>
                                            <th class="py-3 px-4 text-center">Trạng thái</th>
                                        </tr>
                                    </thead>
                                    <tbody class="divide-y divide-gray-100">
                                        <c:forEach var="m" items="${maintenances}">
                                            <tr class="hover:bg-gray-50 transition">
                                                <td class="py-3.5 px-4 text-xs font-medium text-gray-900 whitespace-nowrap">
                                                    <fmt:formatDate value="${m.ServiceDate}" pattern="dd/MM/yyyy"/>
                                                </td>
                                                <td class="py-3.5 px-4">
                                                    <div class="flex items-center gap-2 flex-wrap">
                                                        <c:choose>
                                                            <c:when test="${fn:containsIgnoreCase(m.MaintenanceType, 'Đăng kiểm')}">
                                                                <span class="inline-flex items-center gap-1 rounded bg-indigo-50 px-2 py-0.5 text-[11px] font-bold text-indigo-700 border border-indigo-200">
                                                                    <i class="fa-solid fa-id-badge"></i> Đăng kiểm
                                                                </span>
                                                            </c:when>
                                                            <c:when test="${fn:containsIgnoreCase(m.MaintenanceType, 'Đột xuất')}">
                                                                <span class="inline-flex items-center gap-1 rounded bg-amber-50 px-2 py-0.5 text-[11px] font-bold text-amber-700 border border-amber-200">
                                                                    <i class="fa-solid fa-triangle-exclamation"></i> Đột xuất
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="inline-flex items-center gap-1 rounded bg-emerald-50 px-2 py-0.5 text-[11px] font-bold text-emerald-700 border border-emerald-200">
                                                                    <i class="fa-solid fa-wrench"></i> Định kỳ
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <span class="font-semibold text-gray-900 text-xs"><c:out value="${m.MaintenanceType}"/></span>
                                                    </div>
                                                    <c:if test="${not empty m.Notes}">
                                                        <div class="text-[11px] text-gray-500 mt-1 italic">
                                                            Ghi chú: <c:out value="${m.Notes}"/>
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td class="py-3.5 px-4 text-xs text-gray-700 whitespace-nowrap">
                                                    <c:out value="${not empty m.StaffName ? m.StaffName : '---'}"/>
                                                </td>
                                                <td class="py-3.5 px-4 text-xs font-mono whitespace-nowrap">
                                                    <div><strong class="text-gray-900"><fmt:formatNumber value="${m.OdoAtService}" type="number"/> km</strong></div>
                                                    <c:if test="${not empty m.NextDueOdo && m.NextDueOdo > 0}">
                                                        <div class="text-[11px] text-gray-400">Kỳ tới: <fmt:formatNumber value="${m.NextDueOdo}" type="number"/> km</div>
                                                    </c:if>
                                                </td>
                                                <td class="py-3.5 px-4 text-right whitespace-nowrap">
                                                    <div class="font-bold text-gray-900 text-xs">
                                                        <fmt:formatNumber value="${m.Cost}" type="number"/> đ
                                                    </div>
                                                    <c:if test="${not empty m.ExtraCost && m.ExtraCost > 0}">
                                                        <div class="text-[11px] text-amber-600 font-medium">
                                                            + <fmt:formatNumber value="${m.ExtraCost}" type="number"/> đ
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td class="py-3.5 px-4 text-center whitespace-nowrap">
                                                    <c:choose>
                                                        <c:when test="${not empty m.InvoiceImageUrl}">
                                                            <a href="${pageContext.request.contextPath}/${m.InvoiceImageUrl}" target="_blank"
                                                               class="inline-flex items-center gap-1 text-xs text-blue-600 hover:text-blue-800 font-semibold hover:underline">
                                                                <i class="fa-regular fa-image"></i> Xem hóa đơn
                                                            </a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-xs text-gray-400">---</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="py-3.5 px-4 text-center whitespace-nowrap">
                                                    <c:choose>
                                                        <c:when test="${m.Status == 'Completed'}">
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 border border-emerald-200">
                                                                Hoàn tất
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-semibold bg-gray-100 text-gray-700">
                                                                ${m.Status}
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="py-12 text-center text-gray-400">
                                <i class="fa-solid fa-screwdriver-wrench text-4xl mb-3 block text-gray-300"></i>
                                Chưa có nhật ký bảo dưỡng hoặc đăng kiểm nào được ghi nhận cho xe này.
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

            </div>

        </div>
    </main>

    <script>
        function switchTab(tabName) {
            const tabs = ['rentals', 'incidents', 'maintenances'];
            tabs.forEach(t => {
                const btn = document.getElementById('tab-btn-' + t);
                const pane = document.getElementById('tab-pane-' + t);
                if (t === tabName) {
                    btn.classList.add('border-[#0f172a]', 'text-[#0f172a]', 'font-bold');
                    btn.classList.remove('border-transparent', 'text-gray-500', 'font-medium');
                    pane.classList.remove('hidden');
                } else {
                    btn.classList.remove('border-[#0f172a]', 'text-[#0f172a]', 'font-bold');
                    btn.classList.add('border-transparent', 'text-gray-500', 'font-medium');
                    pane.classList.add('hidden');
                }
            });
        }
    </script>
</body>
</html>
