<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo xe lưu bãi & Nghiệm thu - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">
    <c:set var="adminPage" value="lot-reports"/>
    <%@ include file="admin-sidebar.jspf" %>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-gray-50">
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div>
                <h1 class="text-xl font-extrabold text-gray-900">Báo cáo Kiểm tra & Chăm sóc xe lưu bãi</h1>
                <p class="text-xs text-gray-500">Nhật ký nổ máy sạc bình ắc quy, đo áp suất lốp và nghiệm thu kỹ thuật mở xe sẵn sàng phục vụ</p>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-sm font-bold text-gray-900">${sessionScope.user != null ? sessionScope.user.fullName : 'Admin'}</span>
                <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase">
                    A
                </div>
            </div>
        </header>

        <div class="flex-1 overflow-y-auto p-8 space-y-6">
            
            <!-- Flash Messages -->
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="p-4 bg-emerald-50 border border-emerald-200 text-emerald-800 rounded-xl flex items-center gap-3 text-sm font-semibold shadow-sm">
                    <i class="fa-solid fa-circle-check text-emerald-600 text-lg"></i>
                    <span>${sessionScope.successMessage}</span>
                </div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <c:if test="${not empty sessionScope.errorMessage}">
                <div class="p-4 bg-red-50 border border-red-200 text-red-800 rounded-xl flex items-center gap-3 text-sm font-semibold shadow-sm">
                    <i class="fa-solid fa-triangle-exclamation text-red-600 text-lg"></i>
                    <span>${sessionScope.errorMessage}</span>
                </div>
                <c:remove var="errorMessage" scope="session"/>
            </c:if>

            <!-- SECTION 1: XE CHỜ NGHIỆM THU (Đang bảo dưỡng do chết bình/hư hỏng) -->
            <c:if test="${not empty pendingMaintenances}">
                <div class="bg-gradient-to-r from-rose-50 to-white border border-rose-200 rounded-2xl p-5 shadow-sm">
                    <div class="flex items-center justify-between mb-3">
                        <div class="flex items-center gap-2 text-rose-900 font-extrabold text-base">
                            <i class="fa-solid fa-triangle-exclamation text-rose-600 text-lg"></i>
                            Danh sách xe đang bảo dưỡng kỹ thuật (Theo dõi tiến độ)
                        </div>
                        <span class="px-3 py-1 rounded-full bg-rose-600 text-white font-bold text-xs">
                            ${fn:length(pendingMaintenances)} xe đang xử lý
                        </span>
                    </div>
                    <p class="text-xs text-rose-700 mb-3">
                        Các xe này do nhân viên phát hiện chết bình/lỗi trong ca chăm sóc xe bãi và hệ thống đã tự động khóa chuyển bảo dưỡng. Nhân viên bãi (Staff) sẽ trực tiếp kiểm tra thực tế sau khi gara sửa xong và bấm <strong>Nghiệm thu & Mở xe</strong> trên Staff Portal. Quản trị viên/Quản lý theo dõi tiến độ xử lý.
                    </p>

                    <div class="overflow-x-auto bg-white rounded-xl border border-rose-200">
                        <table class="w-full text-left text-xs border-collapse">
                            <thead class="bg-rose-100 text-rose-950 font-bold uppercase text-[11px]">
                                <tr>
                                    <th class="py-2.5 px-3">Mã / Biển số xe</th>
                                    <th class="py-2.5 px-3">Mẫu xe</th>
                                    <th class="py-2.5 px-3">Vấn đề phát hiện</th>
                                    <th class="py-2.5 px-3">Người báo cáo</th>
                                    <th class="py-2.5 px-3">Thời gian</th>
                                    <th class="py-2.5 px-3">Số ODO</th>
                                    <th class="py-2.5 px-3 text-center">Trạng thái xử lý</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-rose-100">
                                <c:forEach items="${pendingMaintenances}" var="p">
                                    <tr class="hover:bg-rose-50/50 transition">
                                        <td class="py-2.5 px-3">
                                            <span class="px-2 py-0.5 bg-gray-900 text-white font-mono font-bold rounded">
                                                ${p.LicensePlate}
                                            </span>
                                        </td>
                                        <td class="py-2.5 px-3 font-semibold text-gray-900">${p.ModelName} (${p.Color})</td>
                                        <td class="py-2.5 px-3 text-rose-700 font-semibold">
                                            <c:out value="${empty p.IssuesNoted ? p.MaintenanceType : p.IssuesNoted}"/>
                                        </td>
                                        <td class="py-2.5 px-3 text-gray-600">${empty p.StaffName ? 'Nhân viên bãi' : p.StaffName}</td>
                                        <td class="py-2.5 px-3 text-gray-500"><fmt:formatDate value="${p.InspectedAt != null ? p.InspectedAt : p.ServiceDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                        <td class="py-2.5 px-3 font-mono font-bold">${p.CurrentOdo} km</td>
                                        <td class="py-2.5 px-3 text-center">
                                            <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-amber-50 text-amber-800 border border-amber-200 font-semibold text-xs">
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

            <!-- SECTION 2: BỘ LỌC NGÀY -->
            <div class="bg-white p-4 rounded-xl shadow-sm border border-gray-200 flex items-center justify-between gap-4">
                <form action="${pageContext.request.contextPath}/admin/lot-reports" method="GET" class="flex items-center gap-4">
                    <label class="font-bold text-xs text-gray-700">Xem ngày kiểm tra:</label>
                    <input type="date" name="filterDate" value="${filterDate}" required class="px-3 py-1.5 text-xs border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#0f172a] outline-none">
                    <button type="submit" class="px-4 py-1.5 bg-[#0f172a] text-white text-xs rounded-lg font-bold hover:bg-gray-800 transition flex items-center gap-1.5">
                        <i class="fa-solid fa-filter"></i> Lọc báo cáo
                    </button>
                </form>
                <div class="text-gray-500 font-medium text-xs">Tổng số: <strong>${fn:length(reports)}</strong> biên bản trong ngày</div>
            </div>

            <!-- SECTION 3: DANH SÁCH BIÊN BẢN -->
            <c:if test="${empty reports}">
                <div class="text-center p-12 bg-white rounded-xl shadow-sm border border-gray-200 text-gray-500">
                    <i class="fa-solid fa-clipboard-list text-4xl mb-3 text-gray-300"></i>
                    <h4 class="font-bold text-gray-700 text-base mb-1">Không có biên bản kiểm tra nào cho ngày ${filterDate}</h4>
                    <p class="text-xs text-gray-400">Nhân viên chưa tạo biên bản chăm sóc xe cho ngày này hoặc bạn có thể chọn ngày khác để tra cứu.</p>
                </div>
            </c:if>

            <div class="space-y-4">
                <c:forEach items="${reports}" var="r">
                    <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
                        <div class="flex justify-between items-start border-b border-gray-100 pb-4 mb-4">
                            <div>
                                <div class="flex items-center gap-2 mb-1.5">
                                    <h3 class="text-base font-extrabold text-gray-900">
                                        <i class="fa-solid fa-car-side text-blue-600 mr-1"></i> ${r.vehicleName}
                                    </h3>
                                    <span class="px-2 py-0.5 bg-gray-900 text-white font-mono font-bold text-xs rounded">
                                        ${r.licensePlate}
                                    </span>

                                    <!-- Vehicle Status Badge -->
                                    <c:choose>
                                        <c:when test="${r.vehicleStatus == 'Maintenance'}">
                                            <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-xs font-bold bg-rose-100 text-rose-800 border border-rose-200">
                                                <i class="fa-solid fa-screwdriver-wrench text-[10px]"></i> Đang bảo dưỡng (Tạm khóa thuê)
                                            </span>
                                        </c:when>
                                        <c:when test="${r.vehicleStatus == 'Available'}">
                                            <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-200">
                                                <i class="fa-solid fa-circle-check text-[10px]"></i> Sẵn sàng phục vụ (Đạt chuẩn)
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-xs font-bold bg-gray-100 text-gray-700">
                                                ● ${r.vehicleStatus}
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <p class="text-gray-400 text-xs">Mã phương tiện: V<fmt:formatNumber value="${r.vehicleId}" pattern="000"/></p>
                            </div>

                            <div class="text-right flex flex-col items-end gap-1.5">
                                <p class="text-xs"><span class="text-gray-500">Nhân viên thực hiện:</span> <strong class="text-gray-900">${r.staffName}</strong></p>
                                <p class="text-gray-400 text-xs"><i class="fa-regular fa-clock mr-1"></i> <fmt:formatDate value="${r.inspectedAt}" pattern="HH:mm dd/MM/yyyy"/></p>
                                
                                <c:if test="${r.vehicleStatus == 'Maintenance'}">
                                    <button type="button" 
                                            onclick="openAcceptModal('${r.vehicleId}', '${r.licensePlate}', '${r.vehicleName}', '${r.odoReading}', '${r.maintenanceId}')"
                                            class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs shadow-sm transition mt-1">
                                        <i class="fa-solid fa-check"></i> Nghiệm thu & Mở xe
                                    </button>
                                </c:if>
                            </div>
                        </div>
                        
                        <div class="grid grid-cols-2 gap-6 mb-4">
                            <div>
                                <p class="text-[11px] text-gray-500 uppercase font-bold tracking-wider mb-2">Thông số kỹ thuật kiểm tra</p>
                                <div class="bg-gray-50 p-3 rounded-lg border border-gray-100 flex gap-6 text-xs">
                                    <span><strong class="text-gray-700">ODO:</strong> <span class="font-mono font-bold">${r.odoReading}</span> km</span>
                                    <span><strong class="text-gray-700">Pin / Xăng:</strong> <strong class="text-blue-600">${r.fuelPercent}%</strong></span>
                                </div>
                            </div>
                            <div>
                                <p class="text-[11px] text-gray-500 uppercase font-bold tracking-wider mb-2">Tình trạng ắc quy & Hư hỏng phát hiện</p>
                                <div class="p-3 rounded-lg border text-xs font-semibold
                                            ${fn:contains(r.issuesNoted, 'chết bình') || fn:contains(r.issuesNoted, 'cần thay') ? 'bg-rose-50 border-rose-200 text-rose-800' : 'bg-emerald-50 border-emerald-200 text-emerald-800'}">
                                    <c:out value="${empty r.issuesNoted ? '✓ Xe nổ máy sạc bình đạt chuẩn, không phát hiện lỗi' : r.issuesNoted}"/>
                                </div>
                            </div>
                        </div>
                        
                        <div class="grid grid-cols-2 gap-6 mb-4 text-xs">
                            <div>
                                <p class="text-[11px] text-gray-500 uppercase font-bold tracking-wider mb-1">Ngoại thất</p>
                                <p class="text-gray-700"><c:out value="${empty r.exteriorCondition ? 'Sạch sẽ' : r.exteriorCondition}"/></p>
                            </div>
                            <div>
                                <p class="text-[11px] text-gray-500 uppercase font-bold tracking-wider mb-1">Nội thất</p>
                                <p class="text-gray-700"><c:out value="${empty r.interiorCondition ? 'Sạch sẽ' : r.interiorCondition}"/></p>
                            </div>
                        </div>

                        <c:if test="${not empty reportImages[r.inspectionId]}">
                            <div class="mt-4 pt-4 border-t border-gray-100">
                                <p class="text-[11px] text-gray-500 uppercase font-bold tracking-wider mb-2">Hình ảnh xe tại bãi</p>
                                <div class="flex gap-3 overflow-x-auto pb-2">
                                    <c:forEach items="${reportImages[r.inspectionId]}" var="img">
                                        <img src="${pageContext.request.contextPath}/files/${img}" onclick="window.open(this.src)" class="w-32 h-24 object-cover rounded-lg border border-gray-200 cursor-pointer hover:opacity-90 transition">
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>
                    </div>
                </c:forEach>
            </div>
        </div>
    </main>

    
</body>
</html>
