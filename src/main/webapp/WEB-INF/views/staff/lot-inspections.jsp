<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:url var="searchUrl" value="/staff/bookings"/>
<c:url var="handoverMenuUrl" value="/staff/handover"/>
<c:url var="returnMenuUrl" value="/staff/return-inspection"/>
<c:url var="logoutUrl" value="/logout"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Staff Portal - Kiểm tra & Báo cáo sự cố xe tại bãi</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">

    <c:set var="staffPage" value="lot-inspections"/><%@ include file="staff-sidebar.jspf" %>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        <!-- Topbar -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div class="flex items-center gap-3">
                <div class="w-10 h-10 rounded-lg bg-blue-50 text-blue-600 flex items-center justify-center text-lg">
                    <i class="fa-solid fa-car-battery"></i>
                </div>
                <div>
                    <h1 class="text-xl font-bold text-gray-900 leading-tight">Kiểm Tra Xe Tại Bãi & Báo Cáo Sự Cố Đột Xuất (Available Fleet Incident Report)</h1>
                    <p class="text-xs text-gray-500">Theo dõi toàn bộ phương tiện đang sẵn sàng tại bãi; khi bất ngờ phát hiện sự cố (ắc quy, lốp, thân vỏ, cơ khí...), nhân viên báo cáo để khóa xe chuyển sang bảo dưỡng</p>
                </div>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-sm font-bold text-gray-900">${sessionScope.user.fullName} (${sessionScope.user.workShift != null ? sessionScope.user.workShift : 'Staff'})</span>
                <div class="w-9 h-9 rounded-full bg-gray-900 text-white flex items-center justify-center font-bold text-sm uppercase">
                    ${fn:substring(sessionScope.user.fullName, 0, 1)}
                </div>
            </div>
        </header>

        <div class="flex-1 overflow-y-auto p-6 space-y-5">
            <c:if test="${not empty sessionScope.successMessage}">
                <div class="p-4 bg-emerald-50 border border-emerald-200 text-emerald-800 rounded-xl flex items-center shadow-sm">
                    <i class="fa-solid fa-circle-check text-emerald-600 text-lg mr-3"></i>
                    <span class="text-sm font-medium">${sessionScope.successMessage}</span>
                </div>
                <c:remove var="successMessage" scope="session"/>
            </c:if>

            <c:if test="${not empty sessionScope.warningMessage}">
                <div class="p-4 bg-amber-50 border border-amber-300 text-amber-900 rounded-xl flex items-start shadow-sm">
                    <i class="fa-solid fa-triangle-exclamation text-amber-600 text-lg mr-3 mt-0.5"></i>
                    <span class="text-sm font-medium leading-relaxed">${sessionScope.warningMessage}</span>
                </div>
                <c:remove var="warningMessage" scope="session"/>
            </c:if>

            <c:if test="${not empty sessionScope.errorMessage}">
                <div class="p-4 bg-red-50 border border-red-200 text-red-800 rounded-xl flex items-center shadow-sm">
                    <i class="fa-solid fa-circle-exclamation text-red-600 text-lg mr-3"></i>
                    <span class="text-sm font-medium">${sessionScope.errorMessage}</span>
                </div>
                <c:remove var="errorMessage" scope="session"/>
            </c:if>


            <!-- KPI Metric Cards (4 Cards) -->
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                <div class="bg-white p-4 rounded-xl border border-gray-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-gray-500 uppercase tracking-wider">Tổng xe sẵn sàng tại bãi</p>
                        <h3 class="text-2xl font-bold text-gray-900 mt-1">${totalInLot} xe</h3>
                    </div>
                    <div class="w-11 h-11 bg-slate-100 text-slate-700 rounded-xl flex items-center justify-center text-lg">
                        <i class="fa-solid fa-car"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-amber-200 shadow-sm flex items-center justify-between ring-1 ring-amber-100">
                    <div>
                        <p class="text-xs font-bold text-amber-700 uppercase tracking-wider">Cần kiểm tra (≥ 7 ngày)</p>
                        <h3 class="text-2xl font-extrabold text-amber-600 mt-1">${stagnantCount} xe</h3>
                    </div>
                    <div class="w-11 h-11 bg-amber-50 text-amber-600 rounded-xl flex items-center justify-center text-lg">
                        <i class="fa-solid fa-clock-rotate-left"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-rose-200 shadow-sm flex items-center justify-between ring-1 ring-rose-100">
                    <div>
                        <p class="text-xs font-bold text-rose-700 uppercase tracking-wider">Khẩn cấp (> 14 ngày)</p>
                        <h3 class="text-2xl font-black text-rose-600 mt-1">${urgentCount} xe</h3>
                    </div>
                    <div class="w-11 h-11 bg-rose-50 text-rose-600 rounded-xl flex items-center justify-center text-lg ${urgentCount > 0 ? 'animate-pulse' : ''}">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                    </div>
                </div>

                <div class="bg-white p-4 rounded-xl border border-emerald-200 shadow-sm flex items-center justify-between">
                    <div>
                        <p class="text-xs font-semibold text-emerald-700 uppercase tracking-wider">Mới về bãi (< 7 ngày)</p>
                        <h3 class="text-2xl font-bold text-emerald-600 mt-1">${safeCount} xe</h3>
                    </div>
                    <div class="w-11 h-11 bg-emerald-50 text-emerald-600 rounded-xl flex items-center justify-center text-lg">
                        <i class="fa-solid fa-shield-halved"></i>
                    </div>
                </div>
            </div>

            <!-- Explanatory Banner -->
            <div class="bg-blue-50 border border-blue-200 rounded-xl p-4 flex items-start gap-3.5 text-xs text-blue-900 leading-relaxed">
                <i class="fa-solid fa-circle-info text-blue-600 text-base mt-0.5 shrink-0"></i>
                <div>
                    <strong class="font-bold">Nghiệp vụ phát hiện sự cố bất ngờ:</strong> 
                    Toàn bộ xe hiển thị dưới đây đều đang ở trạng thái <strong>Sẵn sàng (Available)</strong> tại bãi. 
                    Khi nhân viên đi kiểm tra hoặc chuẩn bị xe mà <strong>bất ngờ phát hiện sự cố hư hỏng</strong> (chết bình 12V, thủng lốp, móp méo va quẹt, chuột cắn...): 
                    Bấm nút <strong class="text-rose-700">"Báo sự cố"</strong> để hệ thống tự động khóa xe, chuyển trạng thái sang <strong>Bảo dưỡng (Maintenance)</strong> và ẩn khỏi danh sách thuê của khách hàng.
                </div>
            </div>

            <!-- Table Container -->
            <div class="bg-white border border-gray-200 rounded-xl shadow-sm overflow-hidden flex flex-col">
                <!-- Toolbar & Filter Tabs -->
                <div class="px-6 py-4 border-b border-gray-200 flex flex-wrap justify-between items-center bg-gray-50 gap-3">
                    <div class="flex items-center gap-2">
                        <a href="?filter=all" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 ${filter == 'all' ? 'bg-gray-900 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-car"></i> Tất cả xe sẵn sàng (${totalInLot})
                        </a>
                        <a href="?filter=stagnant" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 ${filter == 'stagnant' ? 'bg-amber-500 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-clock"></i> Cần kiểm tra (≥ 7 ngày) (${stagnantCount})
                        </a>
                        <a href="?filter=urgent" 
                           class="px-3 py-1.5 rounded-lg text-xs font-bold transition flex items-center gap-1.5 ${filter == 'urgent' ? 'bg-rose-600 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-triangle-exclamation"></i> Khẩn cấp (> 14 ngày) (${urgentCount})
                        </a>
                        <a href="?filter=safe" 
                           class="px-3 py-1.5 rounded-lg text-xs font-medium transition flex items-center gap-1.5 ${filter == 'safe' ? 'bg-emerald-600 text-white shadow-sm' : 'bg-white border border-gray-300 text-gray-700 hover:bg-gray-100'}">
                            <i class="fa-solid fa-shield-halved"></i> Mới về bãi (< 7 ngày) (${safeCount})
                        </a>
                    </div>
                    <div class="flex items-center gap-3">
                        <button type="button" onclick="openQuickIncidentModal()" 
                                class="inline-flex items-center gap-1.5 px-3.5 py-1.5 bg-rose-600 hover:bg-rose-700 text-white font-bold rounded-lg text-xs shadow-sm transition cursor-pointer">
                            <i class="fa-solid fa-triangle-exclamation"></i> Báo cáo sự cố xe bãi
                        </button>
                        <span class="text-xs text-gray-500 font-medium">Hiển thị: <strong>${vehicles.size()}</strong> xe</span>
                    </div>
                </div>
                
                <div class="overflow-x-auto">
                    <table class="w-full text-left text-sm">
                        <thead class="bg-gray-100/70 border-b border-gray-200 text-[11px] text-gray-500 uppercase tracking-wider font-semibold">
                            <tr>
                                <th class="px-6 py-3.5">Mã xe / Biển số</th>
                                <th class="px-6 py-3.5">Dòng xe & Màu sắc</th>
                                <th class="px-6 py-3.5">Thời gian lưu bãi</th>
                                <th class="px-6 py-3.5">Lần hoạt động gần nhất</th>
                                <th class="px-6 py-3.5">ODO / Nhiên liệu</th>
                                <th class="px-6 py-3.5">Vị trí bãi đỗ</th>
                                <th class="px-6 py-3.5 text-right">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-100 bg-white text-xs">
                            <c:forEach items="${vehicles}" var="v">
                                <tr class="hover:bg-gray-50/80 transition-colors">
                                    <td class="px-6 py-4">
                                        <div class="font-bold text-gray-900 text-sm">V<fmt:formatNumber value="${v.vehicleId}" pattern="000"/></div>
                                        <div class="inline-block mt-1 px-1.5 py-0.5 bg-gray-900 text-white font-mono font-bold text-[10px] rounded">
                                            ${v.licensePlate}
                                        </div>
                                    </td>
                                    <td class="px-6 py-4">
                                        <div class="font-bold text-gray-800 text-sm">${v.modelName}</div>
                                        <div class="text-gray-500 text-xs mt-0.5">Màu: ${v.color}</div>
                                    </td>
                                    <td class="px-6 py-4">
                                        <c:choose>
                                            <c:when test="${v.daysInLot > 14}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-rose-100 text-rose-800 font-extrabold text-[11px]">
                                                    <i class="fa-solid fa-triangle-exclamation text-rose-600"></i> Lưu bãi ${v.daysInLot} ngày (Nguy cơ kiệt ắc quy)
                                                </span>
                                            </c:when>
                                            <c:when test="${v.daysInLot >= 7}">
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-amber-100 text-amber-900 font-bold text-[11px]">
                                                    <i class="fa-solid fa-clock text-amber-600"></i> Lưu bãi ${v.daysInLot} ngày (Cần nổ máy/sạc)
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 font-medium text-[11px] border border-emerald-200">
                                                    <i class="fa-solid fa-circle-check text-emerald-600"></i> Mới về (${v.daysInLot} ngày)
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="px-6 py-4 text-gray-600">
                                        <c:choose>
                                            <c:when test="${not empty v.lastActiveDate}">
                                                <div class="font-medium text-gray-800"><fmt:formatDate value="${v.lastActiveDate}" pattern="dd/MM/yyyy"/></div>
                                                <div class="text-[11px] text-gray-400"><fmt:formatDate value="${v.lastActiveDate}" pattern="HH:mm"/></div>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-gray-400 italic">Chưa có dữ liệu</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="px-6 py-4 text-gray-700">
                                        <div class="flex items-center gap-1.5 font-medium"><i class="fa-solid fa-gauge text-gray-400"></i> ${v.currentOdo} km</div>
                                        <div class="flex items-center gap-1.5 text-xs text-gray-500 mt-0.5"><i class="fa-solid fa-gas-pump text-gray-400"></i> ${v.currentFuelPercent}%</div>
                                    </td>
                                    <td class="px-6 py-4 text-gray-600 font-medium">
                                        <i class="fa-solid fa-location-dot text-gray-400 mr-1"></i> ${v.parkingLocation}
                                    </td>
                                    <td class="px-6 py-4 text-right">
                                        <div class="flex items-center justify-end gap-2">
                                            <c:choose>
                                                <c:when test="${v.daysInLot >= 7}">
                                                    <a href="${pageContext.request.contextPath}/staff/lot-inspections/inspect?vehicleId=${v.vehicleId}" 
                                                       class="inline-flex items-center gap-1.5 px-3 py-1.5 bg-blue-600 hover:bg-blue-700 text-white font-bold rounded-lg text-xs shadow-sm transition">
                                                        <i class="fa-solid fa-wrench"></i> Chăm sóc xe
                                                    </a>
                                                </c:when>
                                                <c:otherwise>
                                                    <a href="${pageContext.request.contextPath}/staff/lot-inspections/inspect?vehicleId=${v.vehicleId}" 
                                                       class="inline-flex items-center gap-1 px-3 py-1.5 bg-gray-100 hover:bg-gray-200 text-gray-600 rounded-lg text-xs font-medium transition" title="Kiểm tra bổ sung nếu cần">
                                                        Kiểm tra thêm
                                                    </a>
                                                </c:otherwise>
                                            </c:choose>
                                            <button type="button" 
                                                    onclick="openIncidentModal('${v.vehicleId}', '${v.licensePlate}', '${v.modelName}', '${v.currentOdo}', '${v.currentFuelPercent}')"
                                                    class="inline-flex items-center gap-1 px-2.5 py-1.5 bg-rose-50 hover:bg-rose-100 text-rose-700 border border-rose-200 font-bold rounded-lg text-xs shadow-sm transition cursor-pointer"
                                                    title="Báo cáo sự cố bất ngờ phát hiện cho xe này">
                                                <i class="fa-solid fa-triangle-exclamation text-rose-600"></i> Báo sự cố
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty vehicles}">
                                <tr>
                                    <td colspan="7" class="px-6 py-12 text-center text-gray-500">
                                        <div class="w-12 h-12 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center text-xl mx-auto mb-3">
                                            <i class="fa-solid fa-shield-heart"></i>
                                        </div>
                                        <p class="font-bold text-gray-800 text-sm">Tuyệt vời! Không có xe nào cần kiểm tra định kỳ trong danh mục này.</p>
                                        <p class="text-xs text-gray-400 mt-1">Toàn bộ xe trong bãi đều được luân chuyển đều đặn hoặc đã được kiểm tra an toàn trong 7 ngày qua.</p>
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>

    <!-- MODAL BÁO CÁO SỰ CỐ BẤT THƯỜNG XE BÃI (STAFF) -->
    <div id="incidentModal" class="fixed inset-0 bg-slate-900/60 backdrop-blur-sm z-50 hidden items-center justify-center p-4">
        <div class="bg-white rounded-2xl shadow-2xl max-w-lg w-full border border-gray-100 overflow-hidden transform transition-all">
            <form action="${pageContext.request.contextPath}/staff/lot-inspections" method="POST" enctype="multipart/form-data" id="incidentReportForm" onsubmit="return validateIncidentForm();">
                <input type="hidden" name="action" value="reportIncident">
                <input type="hidden" name="vehicleId" id="incVehicleId">

                <!-- Header -->
                <div class="p-5 border-b border-gray-100 flex items-center justify-between bg-rose-50/70">
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-xl bg-rose-100 text-rose-600 flex items-center justify-center text-lg">
                            <i class="fa-solid fa-triangle-exclamation"></i>
                        </div>
                        <div>
                            <h3 class="font-bold text-base text-gray-900">Báo Cáo Sự Cố Bất Thường Cho Xe</h3>
                            <p class="text-xs text-rose-700">Ghi nhận hư hại đột xuất tại bãi & tự động khóa xe chuyển bảo dưỡng</p>
                        </div>
                    </div>
                    <button type="button" onclick="closeIncidentModal()" class="w-8 h-8 rounded-lg text-gray-400 hover:text-gray-600 hover:bg-gray-200/50 flex items-center justify-center transition">
                        <i class="fa-solid fa-xmark text-sm"></i>
                    </button>
                </div>

                <!-- Body -->
                <div class="p-6 space-y-4 text-xs">
                    <!-- Vehicle Info or Vehicle Select -->
                    <div id="incVehicleInfoBox" class="bg-slate-50 border border-slate-200 rounded-xl p-3.5 flex items-center justify-between">
                        <div>
                            <span class="text-gray-500 font-medium block text-[11px]">Phương tiện phát hiện sự cố</span>
                            <span class="font-bold text-gray-900 text-sm" id="incModelName">Mẫu xe</span>
                        </div>
                        <div class="text-right">
                            <span class="text-gray-500 font-medium block text-[11px]">Biển số</span>
                            <span class="font-mono font-black text-gray-900 px-2 py-0.5 bg-white border border-gray-200 rounded text-xs" id="incLicensePlate">Biển số</span>
                        </div>
                    </div>

                    <!-- Dropdown for Quick Mode (when vehicleId not set via row) -->
                    <div id="incVehicleSelectBox" class="hidden">
                        <label class="block font-bold text-gray-700 mb-1.5">Chọn xe trong bãi phát hiện sự cố <span class="text-red-500">*</span></label>
                        <select id="incVehicleSelect" onchange="onSelectVehicleChanged(this)" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 focus:outline-none bg-white">
                            <option value="">-- Chọn phương tiện đang sẵn sàng tại bãi (${totalInLot} xe) --</option>
                            <c:forEach items="${not empty allAvailableVehicles ? allAvailableVehicles : vehicles}" var="veh">
                                <option value="${veh.vehicleId}" data-plate="${veh.licensePlate}" data-model="${veh.modelName}" data-odo="${veh.currentOdo}" data-fuel="${veh.currentFuelPercent}">
                                    ${veh.licensePlate} - ${veh.modelName} (Sẵn sàng · ${veh.parkingLocation} · ODO: ${veh.currentOdo} km)
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <!-- Metrics: ODO and Fuel -->
                    <div class="grid grid-cols-2 gap-3">
                        <div>
                            <label class="block font-bold text-gray-700 mb-1">Số ODO hiện tại (km) <span class="text-red-500">*</span></label>
                            <input type="number" name="odoReading" id="incOdoReading" required min="0" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 focus:outline-none">
                        </div>
                        <div>
                            <label class="block font-bold text-gray-700 mb-1">Mức Pin / Nhiên liệu (%)</label>
                            <input type="number" name="fuelPercent" id="incFuelPercent" min="0" max="100" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 focus:outline-none">
                        </div>
                    </div>

                    <!-- Incident Type -->
                    <div>
                        <label class="block font-bold text-gray-700 mb-1">Phân loại sự cố phát hiện <span class="text-red-500">*</span></label>
                        <select name="incidentType" id="incIncidentType" required class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 focus:outline-none bg-white">
                            <option value="Chết bình ắc quy 12V">Ắc quy / Điện: Chết bình 12V, tụt áp không đề nổ được</option>
                            <option value="Thủng lốp / Rách lốp">Lốp xe: Thủng lốp, rách lốp, non hơi nghiêm trọng</option>
                            <option value="Va quẹt / Móp xước thân vỏ">Thân vỏ: Va quẹt, trầy xước sâu, móp méo, vỡ gương đèn</option>
                            <option value="Khoang máy / Chuột cắn phá">Khoang máy: Rò rỉ dầu nhớt, chuột cắn đứt dây điện</option>
                            <option value="Lỗi động cơ / Cơ khí">Động cơ / Cơ khí: Không khởi động được, tiếng động bất thường</option>
                            <option value="Nội thất / Ẩm mốc">Nội thất: Nước rò rỉ vào sàn xe, ẩm mốc, mùi hôi lạ</option>
                            <option value="Sự cố kỹ thuật khác">Sự cố kỹ thuật khác</option>
                        </select>
                    </div>

                    <!-- Severity -->
                    <div>
                        <label class="block font-bold text-gray-700 mb-1">Mức độ nghiêm trọng & Hướng xử lý</label>
                        <div class="grid grid-cols-2 gap-2">
                            <label class="border border-rose-300 bg-rose-50/50 rounded-lg p-2.5 flex items-start gap-2 cursor-pointer hover:bg-rose-50">
                                <input type="radio" name="severity" value="emergency" checked class="mt-0.5 text-rose-600 focus:ring-rose-500">
                                <div>
                                    <span class="font-bold text-rose-900 block">Khẩn cấp - Khóa xe</span>
                                    <span class="text-[10px] text-rose-700 block mt-0.5">Chuyển sang Maintenance, khóa khách thuê để xưởng bảo dưỡng.</span>
                                </div>
                            </label>
                            <label class="border border-gray-200 bg-white rounded-lg p-2.5 flex items-start gap-2 cursor-pointer hover:bg-gray-50">
                                <input type="radio" name="severity" value="warning" class="mt-0.5 text-blue-600 focus:ring-blue-500">
                                <div>
                                    <span class="font-bold text-gray-800 block">Sự cố nhẹ - Theo dõi</span>
                                    <span class="text-[10px] text-gray-500 block mt-0.5">Ghi nhận biên bản theo dõi, xe vẫn tạm thời cho thuê.</span>
                                </div>
                            </label>
                        </div>
                    </div>

                    <!-- Description -->
                    <div>
                        <label class="block font-bold text-gray-700 mb-1">Mô tả cụ thể sự cố <span class="text-red-500">*</span></label>
                        <textarea name="description" id="incDescription" rows="3" required placeholder="Ghi nhận cụ thể vị trí hư hại (vd: Lốp sau bên phụ bị xẹp hoàn toàn, phát hiện đinh cắm; hoặc xe đề không nổ, màn hình báo lỗi bình 12V...)" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-xs focus:ring-2 focus:ring-rose-500 focus:outline-none"></textarea>
                    </div>

                    <!-- Photos -->
                    <div>
                        <label class="block font-bold text-gray-700 mb-1">Ảnh chụp hiện trường sự cố / hư hỏng</label>
                        <input type="file" name="images" multiple accept="image/*" class="w-full text-xs text-gray-500 file:mr-3 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:text-xs file:font-bold file:bg-gray-100 file:text-gray-700 hover:file:bg-gray-200">
                        <span class="text-[10px] text-gray-400 mt-0.5 block">Hỗ trợ tải lên nhiều ảnh (chụp vết trầy xước, bảng đồng hồ taplo, bình ắc quy...)</span>
                    </div>

                    <!-- Warning box -->
                    <div class="p-3 bg-rose-50 border border-rose-200 rounded-xl flex items-start gap-2.5 text-xs text-rose-800">
                        <i class="fa-solid fa-lock text-rose-600 text-sm mt-0.5 shrink-0"></i>
                        <span>Sau khi gửi báo cáo mức <strong>Khẩn cấp</strong>, hệ thống sẽ lập tức khóa xe, đưa vào danh sách bảo dưỡng và tạo phiếu theo dõi cho Quản lý & Staff nghiệm thu lại sau khi sửa xong.</span>
                    </div>
                </div>

                <!-- Footer -->
                <div class="p-4 bg-gray-50 border-t border-gray-100 flex items-center justify-end gap-3">
                    <button type="button" onclick="closeIncidentModal()" class="px-4 py-2 text-xs font-bold text-gray-600 hover:bg-gray-200/50 rounded-lg transition">Hủy</button>
                    <button type="submit" class="px-5 py-2 bg-rose-600 hover:bg-rose-700 text-white text-xs font-bold rounded-lg shadow-sm flex items-center gap-2 transition cursor-pointer">
                        <i class="fa-solid fa-paper-plane"></i> Gửi Báo Cáo Sự Cố
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openIncidentModal(vehicleId, plate, model, odo, fuel) {
            document.getElementById('incVehicleId').value = vehicleId;
            document.getElementById('incLicensePlate').innerText = plate;
            document.getElementById('incModelName').innerText = model;
            document.getElementById('incOdoReading').value = odo || '0';
            document.getElementById('incFuelPercent').value = fuel || '100';
            document.getElementById('incDescription').value = '';
            document.getElementById('incVehicleInfoBox').classList.remove('hidden');
            document.getElementById('incVehicleSelectBox').classList.add('hidden');
            const modal = document.getElementById('incidentModal');
            modal.classList.remove('hidden');
            modal.classList.add('flex');
        }

        function openQuickIncidentModal() {
            document.getElementById('incVehicleId').value = '';
            document.getElementById('incOdoReading').value = '0';
            document.getElementById('incFuelPercent').value = '100';
            document.getElementById('incDescription').value = '';
            document.getElementById('incVehicleInfoBox').classList.add('hidden');
            document.getElementById('incVehicleSelectBox').classList.remove('hidden');
            document.getElementById('incVehicleSelect').value = '';
            const modal = document.getElementById('incidentModal');
            modal.classList.remove('hidden');
            modal.classList.add('flex');
        }

        function onSelectVehicleChanged(selectElem) {
            const selectedOption = selectElem.options[selectElem.selectedIndex];
            if (selectedOption && selectedOption.value) {
                document.getElementById('incVehicleId').value = selectedOption.value;
                document.getElementById('incOdoReading').value = selectedOption.getAttribute('data-odo') || '0';
                document.getElementById('incFuelPercent').value = selectedOption.getAttribute('data-fuel') || '100';
            } else {
                document.getElementById('incVehicleId').value = '';
            }
        }

        function closeIncidentModal() {
            const modal = document.getElementById('incidentModal');
            modal.classList.add('hidden');
            modal.classList.remove('flex');
        }
    </script>

</body>

</html>
