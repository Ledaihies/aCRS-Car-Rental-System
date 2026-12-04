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
    <title>Staff Portal - Biên bản chăm sóc xe lưu bãi</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">

    <c:set var="staffPage" value="lot-inspections"/><%@ include file="staff-sidebar.jspf" %>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        <!-- Topbar -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
            <div class="flex items-center">
                <a href="${pageContext.request.contextPath}/staff/lot-inspections" class="text-gray-400 hover:text-gray-900 transition mr-4 flex items-center gap-1.5 text-xs font-semibold">
                    <i class="fa-solid fa-arrow-left"></i> Quay lại
                </a>
                <h1 class="text-lg font-bold text-gray-900">Biên Bản Kiểm Tra & Chăm Sóc Xe Lưu Bãi: V<fmt:formatNumber value="${vehicle.vehicleId}" pattern="000"/> - ${vehicle.licensePlate}</h1>
            </div>
            <div class="flex items-center gap-3">
                <span class="text-sm font-bold text-gray-900">${sessionScope.user.fullName} (${sessionScope.user.workShift != null ? sessionScope.user.workShift : 'Staff'})</span>
                <div class="w-8 h-8 rounded-full bg-gray-900 text-white flex items-center justify-center font-bold text-xs uppercase">
                    ${fn:substring(sessionScope.user.fullName, 0, 1)}
                </div>
            </div>
        </header>

        <div class="flex-1 overflow-y-auto p-6">
            <div class="max-w-3xl mx-auto space-y-5">
                
                <!-- Vehicle Info Banner -->
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-5 flex items-center justify-between flex-wrap gap-4">
                    <div class="flex items-center gap-4">
                        <div class="w-14 h-14 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center text-2xl shrink-0">
                            <i class="fa-solid fa-car-side"></i>
                        </div>
                        <div>
                            <h2 class="text-lg font-extrabold text-gray-900">${vehicle.modelName}</h2>
                            <div class="flex items-center gap-2 mt-1">
                                <span class="px-2 py-0.5 bg-gray-900 text-white font-mono font-bold text-xs rounded">
                                    ${vehicle.licensePlate}
                                </span>
                                <span class="text-xs text-gray-500">Màu: <strong>${vehicle.color}</strong></span>
                                <span class="text-xs text-gray-400">|</span>
                                <span class="text-xs text-gray-500"><i class="fa-solid fa-location-dot text-gray-400 mr-0.5"></i> ${vehicle.parkingLocation}</span>
                            </div>
                        </div>
                    </div>

                    <div class="text-right">
                        <c:choose>
                            <c:when test="${vehicle.daysInLot > 14}">
                                <div class="px-3 py-1 rounded-lg bg-rose-100 text-rose-800 font-extrabold text-xs inline-flex items-center gap-1.5 animate-pulse">
                                    <i class="fa-solid fa-triangle-exclamation text-rose-600"></i> Đã lưu bãi ${vehicle.daysInLot} ngày (Khẩn cấp)
                                </div>
                            </c:when>
                            <c:when test="${vehicle.daysInLot >= 7}">
                                <div class="px-3 py-1 rounded-lg bg-amber-100 text-amber-900 font-bold text-xs inline-flex items-center gap-1.5">
                                    <i class="fa-solid fa-clock text-amber-600"></i> Đã lưu bãi ${vehicle.daysInLot} ngày (Cần bảo dưỡng)
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="px-3 py-1 rounded-lg bg-emerald-100 text-emerald-800 font-medium text-xs inline-flex items-center gap-1.5">
                                    <i class="fa-solid fa-circle-check text-emerald-600"></i> Lưu bãi ${vehicle.daysInLot} ngày
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <p class="text-[11px] text-gray-400 mt-1">Lần hoạt động gần nhất: <fmt:formatDate value="${vehicle.lastActiveDate}" pattern="dd/MM/yyyy HH:mm"/></p>
                    </div>
                </div>

                <!-- Inspection & Care Form -->
                <form id="lotCareForm" action="${pageContext.request.contextPath}/staff/lot-inspections" method="POST" enctype="multipart/form-data" class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
                    <input type="hidden" name="vehicleId" value="${vehicle.vehicleId}">
                    
                    <div class="px-6 py-4 border-b border-gray-200 bg-gray-50">
                        <h3 class="font-bold text-gray-900 text-sm">Hạng mục kiểm tra & chăm sóc định kỳ xe lưu bãi</h3>
                        <p class="text-xs text-gray-500 mt-0.5">Thực hiện các thao tác kiểm tra bên dưới trước khi ký xác nhận cập nhật xe an toàn.</p>
                    </div>

                    <div class="p-6 space-y-5 text-xs">
                        
                        <!-- 1. Tình trạng ắc quy / Nổ máy -->
                        <div class="bg-slate-50 p-4 rounded-xl border border-slate-200 space-y-2">
                            <label class="font-bold text-gray-900 block text-sm flex items-center gap-2">
                                <i class="fa-solid fa-car-battery text-blue-600"></i> 1. Tình trạng ắc quy 12V & Động cơ (Khởi động nổ máy sạc bình)
                            </label>
                            <p class="text-gray-500">Khởi động động cơ và để nổ máy tại chỗ 15 - 20 phút để sạc bổ sung ắc quy, kiểm tra tiếng máy êm ái.</p>
                            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 pt-1">
                                <label class="flex items-center gap-2 p-2.5 bg-white border border-gray-200 rounded-lg cursor-pointer hover:bg-blue-50/50 transition">
                                    <input type="radio" name="batteryStatus" value="Nổ máy sạc bình 15-20p đạt chuẩn" checked class="text-blue-600 focus:ring-blue-500">
                                    <span class="font-semibold text-gray-800">✓ Đã nổ máy sạc bình đạt chuẩn (Bình tốt)</span>
                                </label>
                                <label class="flex items-center gap-2 p-2.5 bg-white border border-gray-200 rounded-lg cursor-pointer hover:bg-amber-50/50 transition">
                                    <input type="radio" name="batteryStatus" value="Bình yếu, đã kích nổ sạc lại" class="text-blue-600 focus:ring-blue-500">
                                    <span class="font-semibold text-amber-800">⚠️ Bình yếu, đã kích bình nổ sạc lại</span>
                                </label>
                                <label class="flex items-center gap-2 p-2.5 bg-white border border-gray-200 rounded-lg cursor-pointer hover:bg-blue-50/50 transition">
                                    <input type="radio" name="batteryStatus" value="Xe điện: Đã cắm sạc bổ sung pin" class="text-blue-600 focus:ring-blue-500">
                                    <span class="font-semibold text-blue-800">⚡ Xe điện: Đã cắm sạc pin bổ sung</span>
                                </label>
                                <label class="flex items-center gap-2 p-2.5 bg-white border border-red-200 rounded-lg cursor-pointer hover:bg-red-50/50 transition group">
                                    <input type="radio" name="batteryStatus" value="Ắc quy hỏng/chết bình, cần thay" class="text-red-600 focus:ring-red-500">
                                    <span class="font-semibold text-red-700 group-hover:text-red-900">✕ Ắc quy chết bình, cần thay thế</span>
                                </label>
                            </div>

                            <!-- Dynamic Dead Battery System Warning -->
                            <div id="deadBatteryAlert" class="hidden mt-3 p-3.5 bg-rose-50 border border-rose-300 rounded-xl text-rose-900 transition-all duration-300">
                                <div class="flex items-start gap-2.5">
                                    <div class="w-7 h-7 rounded-lg bg-rose-100 text-rose-600 flex items-center justify-center shrink-0 mt-0.5">
                                        <i class="fa-solid fa-triangle-exclamation text-sm"></i>
                                    </div>
                                    <div class="text-xs space-y-1">
                                        <p class="font-bold text-rose-800 uppercase tracking-wide">Quy tắc tự động khóa xe khi chết ắc quy:</p>
                                        <p class="text-rose-700 leading-relaxed">
                                            Khi chọn <strong>"Ắc quy chết bình, cần thay thế"</strong>, hệ thống sẽ tự động thực hiện:
                                        </p>
                                        <ul class="list-disc list-inside space-y-0.5 text-rose-800 font-medium ml-1">
                                            <li>Chuyển trạng thái xe sang <strong>Bảo dưỡng (Maintenance)</strong>.</li>
                                            <li><strong>Khóa xe hoàn toàn trên hệ thống</strong> — Khách hàng KHÔNG thể tìm kiếm hoặc thuê xe này.</li>
                                            <li>Tự động tạo phiếu bảo dưỡng xưởng kỹ thuật để thay thế bình ắc quy mới.</li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- 2. Kiểm tra áp suất lốp -->
                        <div class="bg-slate-50 p-4 rounded-xl border border-slate-200 space-y-2">
                            <label class="font-bold text-gray-900 block text-sm flex items-center gap-2">
                                <i class="fa-solid fa-gauge text-blue-600"></i> 2. Áp suất 4 lốp xe (Tire Pressure)
                            </label>
                            <p class="text-gray-500">Kiểm tra độ căng của 4 lốp, tránh tình trạng đỗ lâu ngày bị biến dạng lốp (Flat-spotting) hoặc xì hơi.</p>
                            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 pt-1">
                                <label class="flex items-center gap-2 p-2.5 bg-white border border-gray-200 rounded-lg cursor-pointer hover:bg-blue-50/50 transition">
                                    <input type="radio" name="tireStatus" value="4 lốp đủ áp suất tiêu chuẩn" checked class="text-blue-600 focus:ring-blue-500">
                                    <span class="font-semibold text-gray-800">✓ Cả 4 lốp đủ áp suất tiêu chuẩn</span>
                                </label>
                                <label class="flex items-center gap-2 p-2.5 bg-white border border-gray-200 rounded-lg cursor-pointer hover:bg-amber-50/50 transition">
                                    <input type="radio" name="tireStatus" value="Lốp non hơi, đã bơm bổ sung" class="text-blue-600 focus:ring-blue-500">
                                    <span class="font-semibold text-amber-800">⚠️ Lốp non hơi - Đã bơm bổ sung đủ</span>
                                </label>
                            </div>
                        </div>

                        <!-- 3. Cập nhật ODO & Mức Nhiên liệu / Pin hiện tại -->
                        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                            <div>
                                <label class="block font-bold text-gray-700 mb-1">Số ODO hiện tại (Km) <span class="text-red-500">*</span></label>
                                <input type="number" name="odoReading" required value="${vehicle.currentOdo}" 
                                       class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 font-mono text-sm">
                            </div>
                            <div>
                                <label class="block font-bold text-gray-700 mb-1">Mức Xăng / Pin (%) sau khi sạc/nổ máy <span class="text-red-500">*</span></label>
                                <input type="number" name="fuelPercent" required min="0" max="100" value="${vehicle.currentFuelPercent}" 
                                       class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 font-mono text-sm">
                            </div>
                        </div>

                        <!-- 4. Vệ sinh & Ngoại quan -->
                        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                            <div>
                                <label class="block font-bold text-gray-700 mb-1">Tình trạng Ngoại thất & Bụi bẩn</label>
                                <input type="text" name="exteriorCondition" value="Sạch sẽ, sơn bóng, không trầy xước phát sinh" 
                                       class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 text-xs">
                            </div>
                            <div>
                                <label class="block font-bold text-gray-700 mb-1">Tình trạng Nội thất & Mùi</label>
                                <input type="text" name="interiorCondition" value="Khô ráo, sạch sẽ, không mùi ẩm mốc" 
                                       class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 text-xs">
                            </div>
                        </div>

                        <!-- 5. Ghi chú chung & Kiểm tra khoang máy -->
                        <div>
                            <label class="block font-bold text-gray-700 mb-1">Ghi chú bổ sung (Khoang máy, chuột bọ, vệ sinh...)</label>
                            <textarea id="issuesNotedArea" name="issuesNoted" rows="2" 
                                      class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 text-xs" 
                                      placeholder="Ví dụ: Đã nổ máy sạc bình 20 phút, xe khởi động êm ái, khoang máy sạch sẽ sẵn sàng đón khách."></textarea>
                        </div>

                        <!-- 6. Đánh giá tình trạng & Kết luận sau kiểm tra -->
                        <div class="bg-slate-50 p-4 rounded-xl border border-slate-200 space-y-3">
                            <label class="font-bold text-gray-900 block text-sm flex items-center gap-2">
                                <i class="fa-solid fa-clipboard-check text-blue-600"></i> 6. Đánh giá tình trạng & Hướng xử lý sau kiểm tra <span class="text-red-500">*</span>
                            </label>
                            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                                <label id="lblStatusSafe" class="flex items-start gap-3 p-3.5 bg-white border-2 border-emerald-500 rounded-xl cursor-pointer hover:bg-emerald-50/40 transition shadow-sm">
                                    <input type="radio" name="overallStatus" id="radSafe" value="SAFE" checked class="mt-1 text-emerald-600 focus:ring-emerald-500" onchange="onOverallStatusChange('SAFE')">
                                    <div>
                                        <span class="font-bold text-emerald-950 block text-xs uppercase tracking-wide">✓ Xe bình thường — Tiếp tục SẴN SÀNG</span>
                                        <span class="text-[11px] text-gray-600 block mt-1 leading-relaxed">
                                            Xe nổ máy êm, ắc quy khỏe, 4 lốp chuẩn, không hư hại. Trạng thái xe tiếp tục là <strong>Sẵn sàng (Available)</strong> đón khách và được gia hạn an toàn 7 ngày.
                                        </span>
                                    </div>
                                </label>
                                <label id="lblStatusIssue" class="flex items-start gap-3 p-3.5 bg-white border border-gray-300 rounded-xl cursor-pointer hover:bg-rose-50/40 transition">
                                    <input type="radio" name="overallStatus" id="radIssue" value="ISSUE" class="mt-1 text-rose-600 focus:ring-rose-500" onchange="onOverallStatusChange('ISSUE')">
                                    <div>
                                        <span class="font-bold text-rose-900 block text-xs uppercase tracking-wide">⚠️ Phát hiện sự cố — Chuyển sang BẢO DƯỠNG</span>
                                        <span class="text-[11px] text-gray-600 block mt-1 leading-relaxed">
                                            Phát hiện chết bình 12V, thủng lốp, chuột cắn, móp méo hoặc lỗi máy. Xe sẽ tự động chuyển sang <strong>Bảo dưỡng (Maintenance)</strong> và khóa khỏi hệ thống đặt xe.
                                        </span>
                                    </div>
                                </label>
                            </div>

                            <!-- Chi tiết sự cố nếu chọn ISSUE -->
                            <div id="issueDetailBox" class="hidden mt-3 p-3.5 bg-rose-50 border border-rose-300 rounded-xl space-y-2.5">
                                <div>
                                    <label class="block font-bold text-rose-950 text-xs mb-1">Loại sự cố phát hiện <span class="text-red-500">*</span></label>
                                    <select name="incidentType" id="issueIncidentType" class="w-full px-3 py-2 border border-rose-300 rounded-lg text-xs font-semibold focus:ring-2 focus:ring-rose-500 bg-white">
                                        <option value="Chết bình ắc quy 12V">Ắc quy 12V: Chết bình, sụt áp không thể đề nổ</option>
                                        <option value="Thủng lốp / Rách lốp">Lốp xe: Thủng đinh, rách lốp, xẹp hơi nghiêm trọng</option>
                                        <option value="Khoang máy / Chuột cắn phá">Khoang máy: Chuột cắn đứt dây, rò rỉ dầu nhớt / nước làm mát</option>
                                        <option value="Động cơ / Cơ khí bất thường">Động cơ: Tiếng nổ bất thường, rung giật, báo lỗi đèn Check Engine</option>
                                        <option value="Thân vỏ / Ngoại thất phát sinh">Thân vỏ: Va quẹt, trầy xước sâu, móp méo, vỡ gương đèn</option>
                                        <option value="Nội thất / Ẩm mốc">Nội thất: Nước rò rỉ sàn xe, ẩm mốc, mùi hôi</option>
                                        <option value="Sự cố kỹ thuật khác">Sự cố kỹ thuật khác</option>
                                    </select>
                                </div>
                                <div class="p-2.5 bg-white/80 rounded-lg border border-rose-200 flex items-start gap-2 text-[11px] text-rose-800">
                                    <i class="fa-solid fa-circle-exclamation text-rose-600 mt-0.5 shrink-0"></i>
                                    <span>Hệ thống sẽ tự động lập phiếu kỹ thuật sửa chữa chuyển cho Quản lý & Kỹ thuật xưởng, đồng thời ẩn xe khỏi danh sách thuê của khách hàng ngay lập tức.</span>
                                </div>
                            </div>
                        </div>

                        <!-- 7. Ảnh chụp minh chứng xe tại bãi -->
                        <div>
                            <label class="block font-bold text-gray-700 mb-1 flex items-center gap-1.5">
                                <i class="fa-solid fa-camera text-gray-500"></i> 7. Ảnh chụp xe tại bãi (Tùy chọn)
                            </label>
                            <input type="file" name="images" multiple accept="image/*" 
                                   class="block w-full text-xs text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-lg file:border-0 file:text-xs file:font-bold file:bg-gray-100 file:text-gray-700 hover:file:bg-gray-200 cursor-pointer border border-gray-300 rounded-lg p-1">
                        </div>

                    </div>

                    <!-- Footer Actions -->
                    <div class="px-6 py-4 border-t border-gray-200 bg-gray-50 flex items-center justify-between gap-3">
                        <a href="${pageContext.request.contextPath}/staff/lot-inspections" 
                            class="px-4 py-2 text-xs font-semibold text-gray-600 bg-white border border-gray-300 rounded-lg hover:bg-gray-100 transition">
                            Hủy
                        </a>
                        <button id="submitCareBtn" type="submit" 
                                class="px-5 py-2.5 text-xs font-bold text-white bg-emerald-600 hover:bg-emerald-700 rounded-lg shadow-sm transition flex items-center gap-2">
                            <i class="fa-solid fa-check"></i> Lưu biên bản & Xe tiếp tục Sẵn sàng (7 ngày)
                        </button>
                    </div>

                </form>
            </div>
        </div>
    </main>

    <script>
        function onOverallStatusChange(status) {
            const isIssue = status === 'ISSUE';
            const issueBox = document.getElementById('issueDetailBox');
            const submitBtn = document.getElementById('submitCareBtn');
            const lblSafe = document.getElementById('lblStatusSafe');
            const lblIssue = document.getElementById('lblStatusIssue');
            const radSafe = document.getElementById('radSafe');
            const radIssue = document.getElementById('radIssue');

            if (isIssue) {
                issueBox.classList.remove('hidden');
                lblIssue.className = 'flex items-start gap-3 p-3.5 bg-rose-50/60 border-2 border-rose-500 rounded-xl cursor-pointer transition shadow-sm';
                lblSafe.className = 'flex items-start gap-3 p-3.5 bg-white border border-gray-300 rounded-xl cursor-pointer hover:bg-gray-50 transition';
                radIssue.checked = true;

                if (submitBtn) {
                    submitBtn.innerHTML = '<i class="fa-solid fa-triangle-exclamation"></i> Xác nhận sự cố & Khóa xe vào Bảo dưỡng';
                    submitBtn.className = 'px-5 py-2.5 text-xs font-bold text-white bg-rose-600 hover:bg-rose-700 rounded-lg shadow-sm transition flex items-center gap-2 animate-pulse';
                }
            } else {
                issueBox.classList.add('hidden');
                lblSafe.className = 'flex items-start gap-3 p-3.5 bg-white border-2 border-emerald-500 rounded-xl cursor-pointer transition shadow-sm';
                lblIssue.className = 'flex items-start gap-3 p-3.5 bg-white border border-gray-300 rounded-xl cursor-pointer hover:bg-gray-50 transition';
                radSafe.checked = true;

                if (submitBtn) {
                    submitBtn.innerHTML = '<i class="fa-solid fa-check"></i> Lưu biên bản & Xe tiếp tục Sẵn sàng (7 ngày)';
                    submitBtn.className = 'px-5 py-2.5 text-xs font-bold text-white bg-emerald-600 hover:bg-emerald-700 rounded-lg shadow-sm transition flex items-center gap-2';
                }
            }
        }

        document.querySelectorAll('input[name="batteryStatus"]').forEach(radio => {
            radio.addEventListener('change', function() {
                const noteArea = document.getElementById('issuesNotedArea');
                const issueSelect = document.getElementById('issueIncidentType');
                
                if (this.value.includes('chết bình') || this.value.includes('cần thay') || this.value.includes('hỏng')) {
                    onOverallStatusChange('ISSUE');
                    if (issueSelect) issueSelect.value = 'Chết bình ắc quy 12V';
                    if (noteArea && (!noteArea.value || noteArea.value.trim() === '')) {
                        noteArea.value = 'Ắc quy không thể nổ máy, đã kích bình không lên, cần chuyển xưởng thay mới ắc quy 12V.';
                    }
                } else {
                    if (document.getElementById('radSafe').checked) {
                        onOverallStatusChange('SAFE');
                    }
                    if (noteArea && noteArea.value.includes('Ắc quy không thể nổ máy')) {
                        noteArea.value = '';
                    }
                }
            });
        });
    </script>
</body>
</html>
