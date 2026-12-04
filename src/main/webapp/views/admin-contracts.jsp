<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Hợp Đồng - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js"></script>
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">
    <c:set var="adminPage" value="contracts"/>
    <%@ include file="admin-sidebar.jspf" %>

        <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        
        <!-- Header -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div>
                <h1 class="text-xl font-bold text-gray-900 leading-tight">Quản lý Hợp đồng</h1>
                <p class="text-xs text-gray-500">Danh sách xe đang cho thuê và đã trả xe (chỉ bao gồm các xe đã giao)</p>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-sm font-bold text-gray-900">${sessionScope.user != null ? sessionScope.user.fullName : 'Admin'}</span>
                <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase">
                    ${sessionScope.user != null ? fn:substring(sessionScope.user.fullName, 0, 1) : 'A'}
                </div>
            </div>
        </header>

        <!-- Content Body -->
        <div class="flex-1 overflow-y-auto p-8">
            <div class="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
                <!-- Filters -->
                <div class="p-5 border-b border-gray-100 bg-gray-50">
                    <form action="${pageContext.request.contextPath}/admin/contracts" method="get" class="flex flex-wrap items-center gap-4">
                        <div class="flex-1 min-w-[180px]">
                            <label class="block text-xs font-medium text-gray-500 mb-1">Tìm kiếm</label>
                            <input type="text" name="q" value="${criteria.keyword()}" placeholder="Mã booking, tên khách, SĐT..." class="w-full px-3 py-2 border rounded-md text-sm">
                        </div>
                        <div class="w-36">
                            <label class="block text-xs font-medium text-gray-500 mb-1">Biển số xe</label>
                            <input type="text" name="plate" value="${criteria.plate()}" placeholder="VD: 30K-88888..." class="w-full px-3 py-2 border rounded-md text-sm">
                        </div>
                        <div>
                            <label class="block text-xs font-medium text-gray-500 mb-1">Trạng thái</label>
                            <select name="status" class="w-full px-3 py-2 border rounded-md text-sm">
                                <option value="">Tất cả trạng thái hợp đồng</option>
                                <option value="InProgress" ${criteria.status() == 'InProgress' ? 'selected' : ''}>Đang thuê (Đã nhận xe)</option>
                                <option value="Returned" ${criteria.status() == 'Returned' ? 'selected' : ''}>Đã trả xe (Chờ hoàn cọc)</option>
                                <option value="Completed" ${criteria.status() == 'Completed' ? 'selected' : ''}>Hoàn tất (Đã đóng HĐ)</option>
                            </select>
                        </div>
                        <div>
                            <label class="block text-xs font-medium text-gray-500 mb-1">Từ ngày</label>
                            <input type="date" name="from" value="${criteria.from()}" class="w-full px-3 py-2 border rounded-md text-sm">
                        </div>
                        <div>
                            <label class="block text-xs font-medium text-gray-500 mb-1">Đến ngày</label>
                            <input type="date" name="to" value="${criteria.to()}" class="w-full px-3 py-2 border rounded-md text-sm">
                        </div>
                        <div class="flex items-end space-x-2">
                            <button type="submit" class="bg-[#0f172a] text-white px-4 py-2 rounded-md text-sm font-medium hover:bg-slate-800 transition"><i class="fa-solid fa-filter mr-2"></i>Lọc</button>
                            <c:if test="${not empty criteria.keyword() or not empty criteria.plate() or not empty criteria.status() or not empty criteria.from() or not empty criteria.to()}">
                                <a href="${pageContext.request.contextPath}/admin/contracts" class="text-xs text-gray-500 hover:text-red-500 underline self-center ml-1">Xóa lọc</a>
                            </c:if>
                        </div>
                    </form>
                </div>

                <!-- Table -->
                <div class="overflow-x-auto">
                    <table class="w-full text-sm text-left">
                        <thead class="bg-gray-50 text-gray-500 text-xs uppercase font-semibold">
                            <tr>
                                <th class="px-4 py-3">Mã HĐ</th>
                                <th class="px-4 py-3">Khách hàng</th>
                                <th class="px-4 py-3">Xe</th>
                                <th class="px-4 py-3">Thời gian</th>
                                <th class="px-4 py-3">Chi phí</th>
                                <th class="px-4 py-3">Trạng thái</th>
                                <th class="px-4 py-3">Chữ ký</th>
                                <th class="px-4 py-3 text-right">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-200">
                            <c:forEach items="${results}" var="r">
                                <tr class="hover:bg-gray-50">
                                    <td class="px-4 py-3 font-semibold text-gray-900"><c:out value="${r.BookingCode}"/></td>
                                    <td class="px-4 py-3">
                                        <c:out value="${r.FullName}"/><br>
                                        <span class="text-gray-500"><c:out value="${r.PhoneNumber}"/></span>
                                    </td>
                                    <td class="px-4 py-3">
                                        <c:out value="${r.ModelName}"/><br>
                                        <span class="text-gray-500"><c:out value="${r.LicensePlate}"/></span>
                                    </td>
                                    <td class="px-4 py-3 text-xs">
                                        Từ: <fmt:formatDate value="${r.PickupDateTime}" pattern="dd/MM/yyyy HH:mm"/><br>
                                        Đến: <fmt:formatDate value="${r.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/>
                                        <c:if test="${r.ExtraHours > 0}">
                                            <span class="text-amber-700 font-bold block mt-0.5 text-[11px]">(Đã gia hạn +${r.ExtraHours}h)</span>
                                        </c:if>
                                    </td>
                                    <td class="px-4 py-3">
                                        Tổng: <fmt:formatNumber value="${r.TotalAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/><br>
                                        Cọc: <fmt:formatNumber value="${r.DepositAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                    </td>
                                    <td class="px-4 py-3 whitespace-nowrap">
                                        <c:choose>
                                            <c:when test="${r.BookingStatus == 'Completed'}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-800 border border-emerald-200">
                                                    <i class="fa-solid fa-circle-check text-emerald-600"></i> Hoàn tất
                                                </span>
                                            </c:when>
                                            <c:when test="${r.BookingStatus == 'InProgress' && (not empty r.ActualReturnDateTime || not empty r.ReturnSignature)}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-purple-100 text-purple-800 border border-purple-200" title="Xe đã trả tại trạm, đang chờ quản lý quyết toán cọc và đóng hợp đồng">
                                                    <i class="fa-solid fa-car-side text-purple-600"></i> Đã trả xe (Chờ cọc)
                                                </span>
                                            </c:when>
                                            <c:when test="${r.BookingStatus == 'InProgress'}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-blue-100 text-blue-800 border border-blue-200">
                                                    <i class="fa-solid fa-spinner fa-spin text-blue-600"></i> Đang thuê
                                                </span>
                                            </c:when>
                                            <c:when test="${r.BookingStatus == 'Confirmed'}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-amber-100 text-amber-800 border border-amber-200">
                                                    <i class="fa-solid fa-calendar-check text-amber-600"></i> Chờ giao xe
                                                </span>
                                            </c:when>
                                            <c:when test="${r.BookingStatus == 'PendingPayment'}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-gray-100 text-gray-800 border border-gray-200">
                                                    <i class="fa-solid fa-clock text-gray-500"></i> Chờ thanh toán
                                                </span>
                                            </c:when>
                                            <c:when test="${r.BookingStatus == 'Cancelled'}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-rose-100 text-rose-800 border border-rose-200">
                                                    <i class="fa-solid fa-ban text-rose-600"></i> Đã hủy
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-gray-100 text-gray-800">
                                                    <c:out value="${r.BookingStatus}"/>
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="px-4 py-3 whitespace-nowrap">
                                        <c:choose>
                                            <c:when test="${not empty r.ContractImageUrl}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 border border-emerald-200">
                                                    <i class="fa-solid fa-file-contract text-emerald-600"></i> Đã ký hợp đồng
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-500 border border-gray-200">
                                                    <i class="fa-regular fa-circle text-[10px]"></i> Chưa ký
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="px-4 py-3 text-right whitespace-nowrap">
                                        <div class="flex items-center justify-end space-x-3">
                                            <a href="${pageContext.request.contextPath}/admin/contract/detail?id=${r.BookingId}&print=true" target="_blank" class="text-red-600 hover:text-red-800 font-medium text-sm border border-red-200 bg-red-50 px-3 py-1.5 rounded transition whitespace-nowrap">
                                                <i class="fa-solid fa-file-pdf mr-1"></i> Xuất PDF
                                            </a>
                                            <a href="${pageContext.request.contextPath}/admin/contract/detail?id=${r.BookingId}" class="text-[#0f172a] hover:text-gray-600 font-bold text-sm transition whitespace-nowrap">
                                                Xem chi tiết <i class="fa-solid fa-arrow-right ml-1"></i>
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty results}">
                                <tr><td colspan="8" class="text-center py-8 text-gray-500">Không tìm thấy hợp đồng nào</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
                        </div>
        </div>
    </main>
</body>
</html>