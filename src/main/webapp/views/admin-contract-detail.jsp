<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết Hợp Đồng: ${contract.BookingCode} - Quản trị viên</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js"></script>
    <style>
        body { font-family: 'Inter', sans-serif; }
        @media print {
            aside, header, .print-hide, #imageModal { display: none !important; }
            html, body { height: auto !important; overflow: visible !important; background: white !important; display: block !important; }
            main { height: auto !important; overflow: visible !important; display: block !important; background: white !important; padding: 0 !important; }
            .overflow-y-auto { overflow: visible !important; height: auto !important; padding: 0 !important; display: block !important; }
            .bg-\[\#f8fafc\] { background: white !important; }
            .bg-white { background: white !important; }
            .shadow-sm, .shadow-md, .shadow-lg { box-shadow: none !important; border: 1px solid #e2e8f0 !important; }
            * { -webkit-print-color-adjust: exact !important; print-color-adjust: exact !important; }
            .page-break-avoid { page-break-inside: avoid !important; break-inside: avoid !important; }
        }
    </style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">
    <c:set var="adminPage" value="contracts"/>
    <%@ include file="admin-sidebar.jspf" %>

    <!-- Main Content -->
    <main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
        
        <!-- Header -->
        <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10 print-hide">
            <div class="flex items-center">
                <a href="${pageContext.request.contextPath}/admin/contracts" class="text-gray-400 hover:text-[#0f172a] transition-colors mr-4 p-2 rounded-lg hover:bg-gray-100" title="Quay lại danh sách">
                    <i class="fa-solid fa-arrow-left text-lg"></i>
                </a>
                <div>
                    <div class="flex items-center gap-3">
                        <h1 class="text-xl font-bold text-gray-900">Chi tiết Hợp đồng: <c:out value="${contract.BookingCode}"/></h1>
                        <c:choose>
                            <c:when test="${contract.BookingStatus == 'Completed'}">
                                <span class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">
                                    <i class="fa-solid fa-circle-check mr-1"></i> Đã hoàn thành
                                </span>
                            </c:when>
                            <c:when test="${contract.BookingStatus == 'InProgress' && (not empty contract.ReturnReport || not empty contract.ActualReturnDateTime)}">
                                <span class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-purple-100 text-purple-800 border border-purple-300" title="Khách đã hoàn tất trả xe tại trạm, đang chờ quản lý quyết toán cọc và đóng hợp đồng">
                                    <i class="fa-solid fa-car-side mr-1"></i> Đã trả xe (Chờ hoàn cọc)
                                </span>
                            </c:when>
                            <c:when test="${contract.BookingStatus == 'InProgress'}">
                                <span class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-blue-100 text-blue-800 border border-blue-300">
                                    <i class="fa-solid fa-spinner fa-spin mr-1"></i> Đang lưu hành
                                </span>
                            </c:when>
                            <c:when test="${contract.BookingStatus == 'Confirmed'}">
                                <span class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-amber-100 text-amber-800 border border-amber-300">
                                    <i class="fa-solid fa-calendar-check mr-1"></i> Đã xác nhận cọc
                                </span>
                            </c:when>
                            <c:when test="${contract.BookingStatus == 'Cancelled'}">
                                <span class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-rose-100 text-rose-800 border border-rose-300">
                                    <i class="fa-solid fa-ban mr-1"></i> Đã hủy
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-gray-100 text-gray-800 border border-gray-300">
                                    <c:out value="${contract.BookingStatus}"/>
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <p class="text-xs text-gray-500 mt-0.5">Ngày tạo hợp đồng: <fmt:formatDate value="${contract.CreatedAt}" pattern="dd/MM/yyyy HH:mm"/></p>
                </div>
            </div>
            <div class="flex items-center gap-3">
                <button onclick="window.print()" class="px-4 py-2 rounded-lg text-sm font-semibold border border-gray-300 bg-white text-gray-700 hover:bg-gray-50 hover:text-gray-900 transition shadow-sm flex items-center gap-2">
                    <i class="fa-solid fa-print text-gray-500"></i> Xuất / In Hợp đồng
                </button>
                <div class="h-6 w-px bg-gray-200 mx-1"></div>
                <div class="text-right">
                    <span class="text-xs text-gray-400 block">Đang đăng nhập</span>
                    <span class="text-sm font-bold text-gray-900">${sessionScope.user != null ? sessionScope.user.fullName : 'Quản trị viên'}</span>
                </div>
                <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase shadow-sm">
                    ${sessionScope.user != null ? fn:substring(sessionScope.user.fullName, 0, 1) : 'A'}
                </div>
            </div>
        </header>

        <!-- Content Body -->
        <div class="flex-1 overflow-y-auto p-6 md:p-8 space-y-6">

            <!-- Progress Tracker -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 p-5 page-break-avoid">
                <h3 class="text-xs font-bold uppercase tracking-wider text-gray-400 mb-4">Tiến trình thực hiện hợp đồng</h3>
                <div class="grid grid-cols-2 md:grid-cols-4 gap-4 relative">
                    <!-- Step 1 -->
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm bg-emerald-500 text-white shrink-0 shadow">
                            <i class="fa-solid fa-check"></i>
                        </div>
                        <div>
                            <p class="text-xs text-gray-500">Bước 1</p>
                            <p class="font-bold text-sm text-gray-900">Đặt cọc & Xác nhận</p>
                            <span class="text-[11px] text-emerald-600 font-medium">Đã thanh toán cọc</span>
                        </div>
                    </div>
                    <!-- Step 2 -->
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm ${not empty contract.PreHandover ? 'bg-emerald-500 text-white' : 'bg-amber-500 text-white animate-pulse'} shrink-0 shadow">
                            <c:choose>
                                <c:when test="${not empty contract.PreHandover}"><i class="fa-solid fa-check"></i></c:when>
                                <c:otherwise><i class="fa-solid fa-key"></i></c:otherwise>
                            </c:choose>
                        </div>
                        <div>
                            <p class="text-xs text-gray-500">Bước 2</p>
                            <p class="font-bold text-sm text-gray-900">Bàn giao xe (Đi)</p>
                            <c:choose>
                                <c:when test="${not empty contract.PreHandover}"><span class="text-[11px] text-emerald-600 font-medium">Đã giao xe</span></c:when>
                                <c:otherwise><span class="text-[11px] text-amber-600 font-medium">Chờ bàn giao</span></c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    <!-- Step 3 -->
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm ${contract.BookingStatus == 'InProgress' || contract.BookingStatus == 'Completed' ? (not empty contract.Damages && contract.Damages.size() > 0 ? 'bg-rose-500 text-white' : 'bg-emerald-500 text-white') : 'bg-gray-200 text-gray-500'} shrink-0">
                            <c:choose>
                                <c:when test="${not empty contract.Damages && contract.Damages.size() > 0}"><i class="fa-solid fa-triangle-exclamation"></i></c:when>
                                <c:when test="${contract.BookingStatus == 'InProgress' || contract.BookingStatus == 'Completed'}"><i class="fa-solid fa-shield-halved"></i></c:when>
                                <c:otherwise><i class="fa-solid fa-car"></i></c:otherwise>
                            </c:choose>
                        </div>
                        <div>
                            <p class="text-xs text-gray-500">Bước 3</p>
                            <p class="font-bold text-sm text-gray-900">Lưu hành & Giám sát</p>
                            <c:choose>
                                <c:when test="${not empty contract.Damages && contract.Damages.size() > 0}">
                                    <span class="text-[11px] text-rose-600 font-semibold">${contract.Damages.size()} sự cố ghi nhận</span>
                                </c:when>
                                <c:when test="${contract.BookingStatus == 'InProgress'}">
                                    <c:choose>
                                        <c:when test="${not empty contract.ReturnReport || not empty contract.ActualReturnDateTime}">
                                            <span class="text-[11px] text-purple-600 font-medium">Đã trả xe tại trạm</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-[11px] text-blue-600 font-medium">Đang lưu hành bình thường</span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:when>
                                <c:when test="${contract.BookingStatus == 'Completed'}">
                                    <span class="text-[11px] text-emerald-600 font-medium">Đã kết thúc hành trình</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="text-[11px] text-gray-400">Chưa bắt đầu</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    <!-- Step 4 -->
                    <div class="flex items-center gap-3">
                        <div class="w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm ${not empty contract.ReturnReport || not empty contract.ActualReturnDateTime ? 'bg-emerald-500 text-white' : (contract.BookingStatus == 'InProgress' ? 'bg-blue-100 text-blue-600 border border-blue-400' : 'bg-gray-200 text-gray-500')} shrink-0">
                            <c:choose>
                                <c:when test="${not empty contract.ReturnReport || not empty contract.ActualReturnDateTime}"><i class="fa-solid fa-check"></i></c:when>
                                <c:when test="${contract.BookingStatus == 'InProgress'}"><i class="fa-solid fa-clock"></i></c:when>
                                <c:otherwise><i class="fa-solid fa-flag-checkered"></i></c:otherwise>
                            </c:choose>
                        </div>
                        <div>
                            <p class="text-xs text-gray-500">Bước 4</p>
                            <p class="font-bold text-sm text-gray-900">Trả xe & Quyết toán</p>
                            <c:choose>
                                <c:when test="${contract.BookingStatus == 'Completed'}"><span class="text-[11px] text-emerald-600 font-medium">Đã thu hồi & quyết toán</span></c:when>
                                <c:when test="${not empty contract.ReturnReport || not empty contract.ActualReturnDateTime}"><span class="text-[11px] text-purple-600 font-medium">Đã thu hồi (Chờ cọc)</span></c:when>
                                <c:when test="${contract.BookingStatus == 'InProgress'}"><span class="text-[11px] text-blue-600 font-medium">Chờ hoàn tất trả xe</span></c:when>
                                <c:otherwise><span class="text-[11px] text-gray-400">Chưa trả xe</span></c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Section 1: Thông tin Xe & Đặt Xe -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-gray-50 to-slate-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-car text-blue-600"></i>
                        <span>1. Thông tin Phương Tiện & Chi Tiết Hợp Đồng</span>
                    </div>
                    <span class="text-xs font-mono text-gray-500">Mã Booking: #<c:out value="${contract.BookingId}"/></span>
                </div>
                <div class="p-6 grid grid-cols-1 lg:grid-cols-3 gap-6">
                    <!-- Col 1: Xe -->
                    <div class="space-y-3">
                        <div>
                            <p class="text-xs uppercase font-bold text-gray-400">Xe cho thuê</p>
                            <p class="font-extrabold text-lg text-gray-900 mt-0.5"><c:out value="${contract.ModelName}"/></p>
                            <div class="inline-flex items-center gap-1.5 px-3 py-1 rounded-md bg-amber-50 border border-amber-300 text-amber-900 font-mono font-bold text-sm mt-1 shadow-xs">
                                <i class="fa-solid fa-id-card-clip text-amber-600 text-xs"></i>
                                <span><c:out value="${contract.LicensePlate}"/></span>
                            </div>
                        </div>
                        <div class="grid grid-cols-2 gap-2 pt-2 text-xs text-gray-600 border-t border-gray-100">
                            <div>
                                <span class="text-gray-400 block">Số khung (VIN):</span>
                                <span class="font-mono font-medium text-gray-900"><c:out value="${empty contract.ChassisNumber ? 'Chưa cập nhật' : contract.ChassisNumber}"/></span>
                            </div>
                            <div>
                                <span class="text-gray-400 block">Số máy:</span>
                                <span class="font-mono font-medium text-gray-900"><c:out value="${empty contract.EngineNumber ? 'Chưa cập nhật' : contract.EngineNumber}"/></span>
                            </div>
                            <div>
                                <span class="text-gray-400 block">Màu sơn:</span>
                                <span class="font-medium text-gray-900"><c:out value="${empty contract.Color ? 'Tiêu chuẩn' : contract.Color}"/></span>
                            </div>
                            <div>
                                <span class="text-gray-400 block">Bãi đỗ hiện tại:</span>
                                <span class="font-medium text-gray-900"><c:out value="${empty contract.ParkingLocation ? 'Bãi trung tâm' : contract.ParkingLocation}"/></span>
                            </div>
                        </div>
                    </div>

                    <!-- Col 2: Lịch trình & Địa điểm -->
                    <div class="space-y-3 border-t lg:border-t-0 lg:border-l border-gray-100 lg:pl-6">
                        <p class="text-xs uppercase font-bold text-gray-400">Lịch trình thuê xe</p>
                        
                        <div class="bg-gray-50 rounded-lg p-3 space-y-2 border border-gray-100">
                            <div class="flex items-start gap-2">
                                <i class="fa-solid fa-circle-arrow-up text-blue-600 mt-1 text-xs"></i>
                                <div>
                                    <span class="text-xs text-gray-500 font-medium">Nhận xe:</span>
                                    <p class="text-xs text-gray-700">Dự kiến: <span class="font-semibold text-gray-900"><fmt:formatDate value="${contract.PickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></span></p>
                                    <c:if test="${not empty contract.ActualPickupDateTime}">
                                        <p class="text-xs text-emerald-700 font-bold">Thực tế: <fmt:formatDate value="${contract.ActualPickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></p>
                                    </c:if>
                                    <p class="text-xs text-gray-500 mt-0.5"><i class="fa-solid fa-location-dot text-gray-400 mr-1"></i><c:out value="${contract.PickupLocation}"/></p>
                                </div>
                            </div>
                            <hr class="border-gray-200">
                            <div class="flex items-start gap-2">
                                <i class="fa-solid fa-circle-arrow-down text-emerald-600 mt-1 text-xs"></i>
                                <div>
                                    <span class="text-xs text-gray-500 font-medium">Trả xe:</span>
                                    <p class="text-xs text-gray-700">Dự kiến: <span class="font-semibold text-gray-900"><fmt:formatDate value="${contract.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></span></p>
                                    <c:choose>
                                        <c:when test="${not empty contract.ActualReturnDateTime}">
                                            <p class="text-xs text-emerald-700 font-bold">Thực tế: <fmt:formatDate value="${contract.ActualReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></p>
                                        </c:when>
                                        <c:otherwise>
                                            <p class="text-xs text-amber-600 font-medium italic">Chưa hoàn tất trả xe</p>
                                        </c:otherwise>
                                    </c:choose>
                                    <p class="text-xs text-gray-500 mt-0.5"><i class="fa-solid fa-location-dot text-gray-400 mr-1"></i><c:out value="${contract.ReturnLocation}"/></p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Col 3: Giá trị Hợp đồng -->
                    <div class="space-y-3 border-t lg:border-t-0 lg:border-l border-gray-100 lg:pl-6">
                        <p class="text-xs uppercase font-bold text-gray-400">Tài chính hợp đồng</p>
                        
                        <div class="bg-slate-50 rounded-lg p-4 border border-slate-200 space-y-2.5">
                            <div class="flex justify-between items-center text-xs">
                                <span class="text-gray-500">Tiền thuê xe:</span>
                                <span class="font-medium text-gray-800"><fmt:formatNumber value="${contract.RentalAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                            </div>
                            <c:if test="${not empty contract.DeliveryFee && contract.DeliveryFee > 0}">
                                <div class="flex justify-between items-center text-xs">
                                    <span class="text-gray-500">Phí giao nhận tận nơi:</span>
                                    <span class="font-medium text-gray-800"><fmt:formatNumber value="${contract.DeliveryFee}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                </div>
                            </c:if>
                            <div class="flex justify-between items-center text-xs pt-1 border-t border-gray-200">
                                <span class="font-semibold text-gray-700">Tổng tiền thuê (A):</span>
                                <span class="font-bold text-blue-700 text-sm"><fmt:formatNumber value="${contract.TotalAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                            </div>
                            <div class="flex justify-between items-center text-xs">
                                <span class="font-semibold text-amber-800">Tiền đặt cọc giữ xe (B):</span>
                                <span class="font-bold text-amber-700 text-sm"><fmt:formatNumber value="${contract.DepositAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                            </div>
                            <div class="flex justify-between items-center text-xs pt-2 border-t border-dashed border-gray-300">
                                <span class="text-gray-600">Tổng tiền đã thanh toán:</span>
                                <span class="font-extrabold text-emerald-700 text-sm"><fmt:formatNumber value="${contract.TotalPaid}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Section 2: Thông tin Người thuê & Giấy tờ thẩm định -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-gray-50 to-indigo-50/40 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-id-card text-indigo-600"></i>
                        <span>2. Thông tin Khách Hàng & Giấy Tờ Pháp Lý</span>
                    </div>
                    <span class="text-xs text-emerald-700 font-semibold bg-emerald-50 px-2.5 py-0.5 rounded-full border border-emerald-200">
                        <i class="fa-solid fa-shield-check mr-1"></i> Hồ sơ hợp lệ
                    </span>
                </div>
                <div class="p-6 grid grid-cols-1 lg:grid-cols-3 gap-6">
                    <div class="space-y-3">
                        <p class="text-xs uppercase font-bold text-gray-400">Người đại diện thuê xe</p>
                        <div>
                            <span class="text-xs text-gray-400 block">Họ và tên khách hàng:</span>
                            <p class="text-base font-bold text-gray-900"><c:out value="${contract.CustomerName}"/></p>
                        </div>
                        <div>
                            <span class="text-xs text-gray-400 block">Số điện thoại:</span>
                            <p class="font-semibold text-gray-900"><c:out value="${contract.PhoneNumber}"/></p>
                        </div>
                        <div>
                            <span class="text-xs text-gray-400 block">Số Căn cước công dân (CCCD):</span>
                            <p class="font-mono font-bold text-gray-900 text-sm"><c:out value="${contract.CitizenId}"/></p>
                        </div>
                        <c:if test="${not empty contract.EvidenceUploadedByName}">
                            <div class="pt-2 text-xs text-gray-500 border-t border-gray-100">
                                <span>Nhân viên thẩm định: <strong><c:out value="${contract.EvidenceUploadedByName}"/></strong></span>
                                <c:if test="${not empty contract.EvidenceUploadedAt}">
                                    <br><span>Thời gian: <fmt:formatDate value="${contract.EvidenceUploadedAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                                </c:if>
                            </div>
                        </c:if>
                    </div>

                    <!-- Chứng từ ảnh -->
                    <div class="col-span-1 lg:col-span-2 grid grid-cols-2 sm:grid-cols-3 gap-4">
                        <!-- CCCD Image -->
                        <div class="bg-gray-50 rounded-lg p-3 border border-gray-200 flex flex-col justify-between">
                            <p class="text-xs font-semibold text-gray-700 mb-2 flex items-center justify-between">
                                <span>Ảnh Căn cước (CCCD)</span>
                                <i class="fa-solid fa-magnifying-glass-plus text-gray-400 text-xs"></i>
                            </p>
                            <c:choose>
                                <c:when test="${not empty contract.CitizenIdImageUrl}">
                                    <c:set var="cccdSrc" value="${fn:startsWith(contract.CitizenIdImageUrl, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(contract.CitizenIdImageUrl) : pageContext.request.contextPath.concat('/').concat(contract.CitizenIdImageUrl)}"/>
                                    <div class="h-32 rounded-md overflow-hidden bg-gray-100 border cursor-pointer group relative" onclick="openImageModal('${cccdSrc}', 'Căn cước công dân (CCCD)')">
                                        <img src="${cccdSrc}" alt="Ảnh CCCD" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                        <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-xs font-semibold">
                                            <i class="fa-solid fa-eye mr-1"></i> Xem to
                                        </div>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="h-32 rounded-md bg-gray-100 border border-dashed border-gray-300 flex items-center justify-center text-xs text-gray-400">
                                        Chưa tải ảnh CCCD
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- License Image -->
                        <div class="bg-gray-50 rounded-lg p-3 border border-gray-200 flex flex-col justify-between">
                            <p class="text-xs font-semibold text-gray-700 mb-2 flex items-center justify-between">
                                <span>Ảnh Giấy phép lái xe</span>
                                <i class="fa-solid fa-magnifying-glass-plus text-gray-400 text-xs"></i>
                            </p>
                            <c:choose>
                                <c:when test="${not empty contract.LicenseImageUrl}">
                                    <c:set var="licSrc" value="${fn:startsWith(contract.LicenseImageUrl, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(contract.LicenseImageUrl) : pageContext.request.contextPath.concat('/').concat(contract.LicenseImageUrl)}"/>
                                    <div class="h-32 rounded-md overflow-hidden bg-gray-100 border cursor-pointer group relative" onclick="openImageModal('${licSrc}', 'Giấy phép lái xe (GPLX)')">
                                        <img src="${licSrc}" alt="Ảnh Giấy phép lái xe" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                        <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-xs font-semibold">
                                            <i class="fa-solid fa-eye mr-1"></i> Xem to
                                        </div>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="h-32 rounded-md bg-gray-100 border border-dashed border-gray-300 flex items-center justify-center text-xs text-gray-400">
                                        Chưa tải ảnh GPLX
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- Deposit Receipt / Paper Contract Image -->
                        <div class="bg-gray-50 rounded-lg p-3 border border-gray-200 flex flex-col justify-between">
                            <p class="text-xs font-semibold text-gray-700 mb-2 flex items-center justify-between">
                                <span>Hợp đồng thuê xe đã ký</span>
                                <i class="fa-solid fa-magnifying-glass-plus text-gray-400 text-xs"></i>
                            </p>
                            <c:choose>
                                <c:when test="${not empty contract.ContractImageUrl}">
                                    <c:set var="docSrc" value="${fn:startsWith(contract.ContractImageUrl, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(contract.ContractImageUrl) : pageContext.request.contextPath.concat('/').concat(contract.ContractImageUrl)}"/>
                                    <div class="h-32 rounded-md overflow-hidden bg-gray-100 border cursor-pointer group relative" onclick="openImageModal('${docSrc}', 'Chứng từ Hợp đồng / Biên lai')">
                                        <img src="${docSrc}" alt="Chứng từ hợp đồng" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                        <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-xs font-semibold">
                                            <i class="fa-solid fa-eye mr-1"></i> Xem to
                                        </div>
                                    </div>
                                </c:when>
                                <c:when test="${not empty contract.DepositReceiptImageUrl and contract.DepositReceiptImageUrl ne 'CASHLESS_VIETQR'}">
                                    <c:set var="recSrc" value="${fn:startsWith(contract.DepositReceiptImageUrl, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(contract.DepositReceiptImageUrl) : pageContext.request.contextPath.concat('/').concat(contract.DepositReceiptImageUrl)}"/>
                                    <div class="h-32 rounded-md overflow-hidden bg-gray-100 border cursor-pointer group relative" onclick="openImageModal('${recSrc}', 'Biên lai giao dịch cọc VietQR')">
                                        <img src="${recSrc}" alt="Biên lai cọc" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                        <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-xs font-semibold">
                                            <i class="fa-solid fa-eye mr-1"></i> Xem to
                                        </div>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="h-32 rounded-md bg-gray-100 border border-dashed border-gray-300 flex items-center justify-center text-xs text-gray-400">
                                        Đã ký kết điện tử
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Section 3: CHI TIẾT BÀN GIAO XE (LÚC ĐI / CHECK-IN) -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-blue-50 to-indigo-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-clipboard-check text-blue-600 text-lg"></i>
                        <span>3. Chi Tiết Biên Bản Bàn Giao Xe (Lúc Giao Xe - Check-in)</span>
                    </div>
                    <div>
                        <c:choose>
                            <c:when test="${not empty contract.PreHandover}">
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">
                                    <i class="fa-solid fa-circle-check mr-1"></i> ĐÃ BÀN GIAO XE THÀNH CÔNG
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-amber-100 text-amber-800 border border-amber-300">
                                    <i class="fa-solid fa-clock mr-1"></i> CHƯA THỰC HIỆN BÀN GIAO
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="p-6">
                    <c:choose>
                        <c:when test="${not empty contract.PreHandover}">
                            <!-- 3 Key Handover Metrics -->
                            <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 mb-6">
                                <div class="bg-blue-50/60 p-4 rounded-xl border border-blue-100">
                                    <span class="text-xs text-blue-700 font-medium block">Nhân viên phụ trách giao:</span>
                                    <p class="font-bold text-gray-900 text-base mt-1">
                                        <i class="fa-solid fa-user-gear text-blue-600 mr-1 text-xs"></i>
                                        <c:out value="${empty contract.PreHandover.StaffName ? 'Nhân viên trạm' : contract.PreHandover.StaffName}"/>
                                    </p>
                                </div>
                                <div class="bg-blue-50/60 p-4 rounded-xl border border-blue-100">
                                    <span class="text-xs text-blue-700 font-medium block">Thời gian giao thực tế:</span>
                                    <p class="font-bold text-gray-900 text-base mt-1 font-mono">
                                        <fmt:formatDate value="${contract.PreHandover.InspectedAt}" pattern="dd/MM/yyyy HH:mm"/>
                                    </p>
                                </div>
                                <div class="bg-blue-50/60 p-4 rounded-xl border border-blue-100">
                                    <span class="text-xs text-blue-700 font-medium block">Chỉ số công-tơ-mét (ODO lúc giao):</span>
                                    <p class="font-extrabold text-blue-800 text-lg mt-1 font-mono">
                                        <fmt:formatNumber value="${contract.PreHandover.OdoReading}"/> <span class="text-xs font-normal text-gray-600">km</span>
                                    </p>
                                </div>

                            </div>
                            <!-- Detailed Condition Checklist -->
                            <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
                                <div class="bg-gray-50 rounded-lg p-4 border border-gray-200">
                                    <p class="text-xs font-bold uppercase text-gray-700 mb-2 flex items-center">
                                        <i class="fa-solid fa-car-side text-blue-600 mr-2"></i> Tình trạng ngoại thất xe lúc giao
                                    </p>
                                    <div class="p-3 bg-white rounded border border-gray-200 text-sm text-gray-800 min-h-[70px] whitespace-pre-wrap leading-relaxed">
                                        <c:out value="${empty contract.PreHandover.ExteriorCondition ? 'Xe nguyên vẹn, sạch sẽ, lốp và đèn chiếu sáng hoạt động tốt.' : contract.PreHandover.ExteriorCondition}"/>
                                    </div>
                                </div>
                                <div class="bg-gray-50 rounded-lg p-4 border border-gray-200">
                                    <p class="text-xs font-bold uppercase text-gray-700 mb-2 flex items-center">
                                        <i class="fa-solid fa-chair text-indigo-600 mr-2"></i> Tình trạng nội thất & Trang thiết bị lúc giao
                                    </p>
                                    <div class="p-3 bg-white rounded border border-gray-200 text-sm text-gray-800 min-h-[70px] whitespace-pre-wrap leading-relaxed">
                                        <c:out value="${empty contract.PreHandover.InteriorCondition ? 'Nội thất tinh tươm, điều hòa mát sâu, đầy đủ phụ kiện cứu hộ.' : contract.PreHandover.InteriorCondition}"/>
                                    </div>
                                </div>
                                <div class="col-span-1 md:col-span-2 bg-amber-50/50 rounded-lg p-4 border border-amber-200">
                                    <p class="text-xs font-bold uppercase text-amber-900 mb-2 flex items-center">
                                        <i class="fa-solid fa-triangle-exclamation text-amber-600 mr-2"></i> Hư hại / Vết trầy xước có sẵn được ghi nhận trước khi giao
                                    </p>
                                    <div class="p-3 bg-white rounded border border-amber-200 text-sm text-gray-800 whitespace-pre-wrap leading-relaxed">
                                        <c:out value="${empty contract.PreHandover.ExistingDamage ? 'Không có vết trầy xước hay móp méo có sẵn nào được ghi nhận.' : contract.PreHandover.ExistingDamage}"/>
                                    </div>
                                </div>
                            </div>

                            <!-- 5 Angle Photos at Handover -->
                            <div class="mb-6">
                                <p class="text-xs font-bold uppercase tracking-wider text-gray-500 mb-3 flex items-center">
                                    <i class="fa-solid fa-camera mr-2 text-gray-600"></i> Bộ ảnh kiểm tra hiện trạng xe lúc bàn giao (Nhấp ảnh để xem to)
                                </p>
                                <c:choose>
                                    <c:when test="${not empty contract.PreHandover.images && contract.PreHandover.images.size() > 0}">
                                        <div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-5 gap-3">
                                            <c:forEach items="${contract.PreHandover.images}" var="img">
                                                <c:set var="fullImgSrc" value="${fn:startsWith(img.url, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(img.url) : pageContext.request.contextPath.concat('/').concat(img.url)}"/>
                                                <div class="bg-gray-50 rounded-lg p-2 border border-gray-200 hover:shadow-md transition">
                                                    <div class="h-28 rounded overflow-hidden bg-gray-200 relative group cursor-pointer" onclick="openImageModal('${fullImgSrc}', 'Ảnh bàn giao: ${img.angle}')">
                                                        <img src="${fullImgSrc}" alt="${img.angle}" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                                        <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-xs font-bold">
                                                            <i class="fa-solid fa-magnifying-glass-plus mr-1"></i> Phóng to
                                                        </div>
                                                    </div>
                                                    <p class="text-center text-xs font-medium text-gray-700 mt-2 truncate">
                                                        <c:choose>
                                                            <c:when test="${img.angle == 'Front'}">Đầu xe (Trước)</c:when>
                                                            <c:when test="${img.angle == 'Rear'}">Đuôi xe (Sau)</c:when>
                                                            <c:when test="${img.angle == 'LeftSide'}">Sườn xe bên trái</c:when>
                                                            <c:when test="${img.angle == 'RightSide'}">Sườn xe bên phải</c:when>
                                                            <c:when test="${img.angle == 'Dashboard'}">Mặt ODO / Taplo</c:when>
                                                            <c:when test="${img.angle == 'Interior'}">Nội thất xe</c:when>
                                                            <c:when test="${img.angle == 'DamageDetail'}">Vết xước chi tiết</c:when>
                                                            <c:otherwise><c:out value="${img.angle}"/></c:otherwise>
                                                        </c:choose>
                                                    </p>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="p-4 bg-gray-50 rounded-lg border border-dashed border-gray-300 text-center text-xs text-gray-500">
                                            Chưa có ảnh góc chụp bàn giao được lưu trên hệ thống.
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- Customer Confirmation at Handover -->
                            <div class="p-4 bg-emerald-50/60 rounded-xl border border-emerald-200 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                                <div class="flex items-center gap-3">
                                    <div class="w-10 h-10 rounded-full bg-emerald-100 text-emerald-700 flex items-center justify-center text-lg shrink-0">
                                        <i class="fa-solid fa-clipboard-check"></i>
                                    </div>
                                    <div>
                                        <p class="text-xs text-emerald-800 font-bold uppercase">Xác nhận nhận xe của khách hàng</p>
                                        <p class="text-sm text-gray-900 font-medium">Khách hàng đã kiểm tra thực tế xe và ký văn bản hợp đồng nhận bàn giao.</p>
                                    </div>
                                </div>
                                <div>
                                    <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-white border border-emerald-300 text-xs font-semibold text-emerald-700 shadow-xs">
                                        <i class="fa-solid fa-circle-check text-emerald-600"></i> Đã hoàn tất bàn giao
                                    </span>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- Empty State for Handover -->
                            <div class="p-8 text-center bg-gray-50/80 rounded-xl border border-dashed border-gray-300">
                                <div class="w-14 h-14 rounded-full bg-amber-100 text-amber-600 flex items-center justify-center text-2xl mx-auto mb-3">
                                    <i class="fa-solid fa-clock"></i>
                                </div>
                                <h4 class="font-bold text-gray-900 text-base">Hợp đồng chưa thực hiện bàn giao xe</h4>
                                <p class="text-xs text-gray-500 max-w-lg mx-auto mt-1 leading-relaxed">
                                    Xe đang sẵn sàng bàn giao cho khách hàng tại <strong><c:out value="${contract.PickupLocation}"/></strong> vào lúc <strong><fmt:formatDate value="${contract.PickupDateTime}" pattern="dd/MM/yyyy HH:mm"/></strong>. Nhân viên trạm sẽ tiến hành kiểm tra xe, chụp 5 góc ảnh và ký biên bản giao xe trực tiếp khi khách nhận xe.
                                </p>
                                <div class="mt-4 inline-flex items-center gap-2 px-3 py-1.5 rounded-md bg-white border border-gray-200 text-xs text-gray-700 shadow-2xs">
                                    <i class="fa-solid fa-car text-blue-600"></i>
                                    <span>Xe chỉ định: <strong><c:out value="${contract.ModelName}"/> (<c:out value="${contract.LicensePlate}"/>)</strong></span>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Section 4: CHI TIẾT THU HỒI XE (LÚC VỀ / CHECK-OUT) -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-emerald-50 to-teal-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-car-side text-emerald-600 text-lg"></i>
                        <span>4. Chi Tiết Biên Bản Thu Hồi Xe (Lúc Trả Xe - Check-out)</span>
                    </div>
                    <div>
                        <c:choose>
                            <c:when test="${not empty contract.ReturnReport}">
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">
                                    <i class="fa-solid fa-circle-check mr-1"></i> ĐÃ HOÀN TẤT THU HỒI XE
                                </span>
                            </c:when>
                            <c:when test="${contract.BookingStatus == 'InProgress'}">
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-blue-100 text-blue-800 border border-blue-300">
                                    <i class="fa-solid fa-spinner fa-spin mr-1"></i> XE ĐANG TRONG THỜI GIAN THUÊ
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-gray-100 text-gray-700 border border-gray-300">
                                    <i class="fa-solid fa-clock mr-1"></i> CHƯA ĐẾN HẠN TRẢ XE
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="p-6">
                    <c:choose>
                        <c:when test="${not empty contract.ReturnReport}">
                            <!-- 4 Key Return Metrics + Trip Calculation -->
                            <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 mb-6">
                                <div class="bg-emerald-50/60 p-4 rounded-xl border border-emerald-100">
                                    <span class="text-xs text-emerald-800 font-medium block">Nhân viên nhận xe:</span>
                                    <p class="font-bold text-gray-900 text-base mt-1">
                                        <i class="fa-solid fa-user-check text-emerald-600 mr-1 text-xs"></i>
                                        <c:out value="${empty contract.ReturnReport.StaffName ? 'Nhân viên trạm' : contract.ReturnReport.StaffName}"/>
                                    </p>
                                </div>
                                <div class="bg-emerald-50/60 p-4 rounded-xl border border-emerald-100">
                                    <span class="text-xs text-emerald-800 font-medium block">Thời gian nhận lại thực tế:</span>
                                    <p class="font-bold text-gray-900 text-base mt-1 font-mono">
                                        <fmt:formatDate value="${contract.ReturnReport.InspectedAt}" pattern="dd/MM/yyyy HH:mm"/>
                                    </p>
                                </div>
                                <div class="bg-emerald-50/60 p-4 rounded-xl border border-emerald-100">
                                    <span class="text-xs text-emerald-800 font-medium block">Số ODO lúc nhận lại xe:</span>
                                    <p class="font-extrabold text-emerald-800 text-lg mt-1 font-mono">
                                        <fmt:formatNumber value="${contract.ReturnReport.OdoReading}"/> <span class="text-xs font-normal text-gray-600">km</span>
                                    </p>
                                </div>

                            </div>
                            <!-- Trip Calculation Banner (Km Driven & Fuel Balance) -->
                            <c:if test="${not empty contract.PreHandover}">
                                <div class="p-4 bg-gradient-to-r from-blue-50 to-indigo-50 rounded-xl border border-blue-200 mb-6 flex flex-wrap items-center justify-between gap-4">
                                    <div class="flex items-center gap-3">
                                        <div class="w-10 h-10 rounded-full bg-blue-600 text-white flex items-center justify-center font-bold text-base shadow">
                                            <i class="fa-solid fa-route"></i>
                                        </div>
                                        <div>
                                            <p class="text-xs font-bold uppercase tracking-wider text-blue-900">Tổng kết quãng đường di chuyển thực tế</p>
                                            <p class="text-xs text-gray-600 mt-0.5">Từ ODO giao <strong><fmt:formatNumber value="${contract.PreHandover.OdoReading}"/> km</strong> đến ODO trả <strong><fmt:formatNumber value="${contract.ReturnReport.OdoReading}"/> km</strong></p>
                                        </div>
                                    </div>
                                    <div class="flex items-center gap-6">
                                        <div class="text-right">
                                            <span class="text-xs text-gray-500 block">Số Km đã chạy:</span>
                                            <span class="text-xl font-extrabold text-blue-700 font-mono">
                                                <fmt:formatNumber value="${contract.KmDriven != null ? contract.KmDriven : (contract.ReturnReport.OdoReading - contract.PreHandover.OdoReading)}"/> km
                                            </span>
                                        </div>
                                    </div>
                                </div>
                            </c:if>

                            <!-- Detailed Return Checklist -->
                            <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
                                <div class="bg-gray-50 rounded-lg p-4 border border-gray-200">
                                    <p class="text-xs font-bold uppercase text-gray-700 mb-2 flex items-center">
                                        <i class="fa-solid fa-car-side text-emerald-600 mr-2"></i> Ngoại thất khi nhận lại xe
                                    </p>
                                    <div class="p-3 bg-white rounded border border-gray-200 text-sm text-gray-800 min-h-[70px] whitespace-pre-wrap leading-relaxed">
                                        <c:out value="${empty contract.ReturnReport.ExteriorCondition ? 'Xe nguyên vẹn, bề mặt sạch sẽ, không có va chạm mới.' : contract.ReturnReport.ExteriorCondition}"/>
                                    </div>
                                </div>
                                <div class="bg-gray-50 rounded-lg p-4 border border-gray-200">
                                    <p class="text-xs font-bold uppercase text-gray-700 mb-2 flex items-center">
                                        <i class="fa-solid fa-chair text-emerald-600 mr-2"></i> Nội thất khi nhận lại xe
                                    </p>
                                    <div class="p-3 bg-white rounded border border-gray-200 text-sm text-gray-800 min-h-[70px] whitespace-pre-wrap leading-relaxed">
                                        <c:out value="${empty contract.ReturnReport.InteriorCondition ? 'Nội thất sạch sẽ, các thiết bị hoạt động bình thường, không bám mùi.' : contract.ReturnReport.InteriorCondition}"/>
                                    </div>
                                </div>
                                <div class="col-span-1 md:col-span-2 bg-gray-50 rounded-lg p-4 border border-gray-200">
                                    <p class="text-xs font-bold uppercase text-gray-700 mb-2 flex items-center">
                                        <i class="fa-solid fa-note-sticky text-gray-600 mr-2"></i> Ghi nhận tổn thất / Vết xước mới phát sinh khi trả
                                    </p>
                                    <div class="p-3 bg-white rounded border border-gray-200 text-sm text-gray-800 whitespace-pre-wrap leading-relaxed">
                                        <c:out value="${empty contract.ReturnReport.ExistingDamage ? 'Xe hoàn trả đúng tình trạng ban đầu, không phát sinh tổn thất mới.' : contract.ReturnReport.ExistingDamage}"/>
                                    </div>
                                </div>
                            </div>

                            <!-- Photos at Return -->
                            <c:if test="${not empty contract.ReturnReport.images && contract.ReturnReport.images.size() > 0}">
                                <div class="mb-6">
                                    <p class="text-xs font-bold uppercase tracking-wider text-gray-500 mb-3 flex items-center">
                                        <i class="fa-solid fa-camera mr-2 text-gray-600"></i> Bộ ảnh kiểm tra xe lúc nhận lại (Nhấp ảnh để phóng to)
                                    </p>
                                    <div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-5 gap-3">
                                        <c:forEach items="${contract.ReturnReport.images}" var="img">
                                            <c:set var="fullImgSrc" value="${fn:startsWith(img.url, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(img.url) : pageContext.request.contextPath.concat('/').concat(img.url)}"/>
                                            <div class="bg-gray-50 rounded-lg p-2 border border-gray-200 hover:shadow-md transition">
                                                <div class="h-28 rounded overflow-hidden bg-gray-200 relative group cursor-pointer" onclick="openImageModal('${fullImgSrc}', 'Ảnh nhận lại xe: ${img.angle}')">
                                                    <img src="${fullImgSrc}" alt="${img.angle}" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                                    <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-xs font-bold">
                                                        <i class="fa-solid fa-magnifying-glass-plus mr-1"></i> Phóng to
                                                    </div>
                                                </div>
                                                <p class="text-center text-xs font-medium text-gray-700 mt-2 truncate">
                                                    <c:choose>
                                                        <c:when test="${img.angle == 'Front'}">Đầu xe (Trước)</c:when>
                                                        <c:when test="${img.angle == 'Rear'}">Đuôi xe (Sau)</c:when>
                                                        <c:when test="${img.angle == 'LeftSide'}">Sườn xe bên trái</c:when>
                                                        <c:when test="${img.angle == 'RightSide'}">Sườn xe bên phải</c:when>
                                                        <c:when test="${img.angle == 'Dashboard'}">Mặt ODO / Taplo lúc trả</c:when>
                                                        <c:when test="${img.angle == 'Interior'}">Nội thất xe</c:when>
                                                        <c:otherwise><c:out value="${img.angle}"/></c:otherwise>
                                                    </c:choose>
                                                </p>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </div>
                            </c:if>

                            <!-- Customer Confirmation at Return -->
                            <div class="p-4 bg-emerald-50/60 rounded-xl border border-emerald-200 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                                <div class="flex items-center gap-3">
                                    <div class="w-10 h-10 rounded-full bg-emerald-100 text-emerald-700 flex items-center justify-center text-lg shrink-0">
                                        <i class="fa-solid fa-file-circle-check"></i>
                                    </div>
                                    <div>
                                        <p class="text-xs text-emerald-800 font-bold uppercase">Xác nhận hoàn tất trả xe của khách hàng</p>
                                        <p class="text-sm text-gray-900 font-medium">Khách hàng đã đồng ý với biên bản kiểm tra và chốt số km (ODO) khi hoàn trả xe.</p>
                                    </div>
                                </div>
                                <div>
                                    <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-white border border-emerald-300 text-xs font-semibold text-emerald-700 shadow-xs">
                                        <i class="fa-solid fa-circle-check text-emerald-600"></i> Đã hoàn tất nghiệm thu
                                    </span>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- Empty State for Return -->
                            <div class="p-8 text-center bg-gray-50/80 rounded-xl border border-dashed border-gray-300">
                                <div class="w-14 h-14 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center text-2xl mx-auto mb-3">
                                    <i class="fa-solid fa-car-tunnel"></i>
                                </div>
                                <h4 class="font-bold text-gray-900 text-base">Xe đang trong hành trình thuê của khách hàng</h4>
                                <p class="text-xs text-gray-500 max-w-lg mx-auto mt-1 leading-relaxed">
                                    Thời gian hẹn hoàn trả xe: <strong><fmt:formatDate value="${contract.ReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></strong> tại <strong><c:out value="${contract.ReturnLocation}"/></strong>. Khi khách hàng mang xe về trả tại trạm, biên bản thu hồi, chỉ số ODO thực tế và bộ ảnh đối chiếu sẽ được cập nhật tại đây.
                                </p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Section 5: HỒ SƠ SỰ CỐ, HƯ HỎNG & LỖI XE TRONG THỜI GIAN THUÊ -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-red-50 to-orange-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-triangle-exclamation text-red-600 text-lg"></i>
                        <span>5. Hồ Sơ Sự Cố &amp; Hư Hỏng Trong Thời Gian Thuê Xe</span>
                    </div>
                    <div>
                        <c:choose>
                            <c:when test="${not empty contract.Damages && contract.Damages.size() > 0}">
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-rose-100 text-rose-800 border border-rose-300">
                                    <i class="fa-solid fa-circle-exclamation mr-1"></i> Có ${contract.Damages.size()} sự cố được ghi nhận
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">
                                    <i class="fa-solid fa-circle-check mr-1"></i> Không có sự cố phát sinh
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="p-6">
                    <c:choose>
                        <c:when test="${not empty contract.Damages && contract.Damages.size() > 0}">
                            <div class="space-y-6">
                                <c:forEach items="${contract.Damages}" var="d" varStatus="loop">
                                    <div class="bg-gray-50/80 rounded-xl p-5 border border-red-200/80 space-y-4">
                                        <!-- Header of Incident -->
                                        <div class="flex flex-wrap items-center justify-between gap-3 border-b border-gray-200 pb-3">
                                            <div class="flex items-center gap-2.5">
                                                <span class="w-7 h-7 rounded-full bg-red-600 text-white flex items-center justify-center font-bold text-xs">
                                                    #${loop.count}
                                                </span>
                                                <div>
                                                    <span class="font-bold text-gray-900 text-base">
                                                        <c:choose>
                                                            <c:when test="${d.IncidentType == 'TirePuncture'}"><i class="fa-solid fa-circle-dot text-amber-600 mr-1"></i> Thủng lốp / Sự cố săm lốp (Tire Puncture)</c:when>
                                                            <c:when test="${d.IncidentType == 'Scratch'}"><i class="fa-solid fa-wand-magic-sparkles text-amber-600 mr-1"></i> Trầy xước thân vỏ xe (Scratch)</c:when>
                                                            <c:when test="${d.IncidentType == 'Collision'}"><i class="fa-solid fa-car-burst text-rose-600 mr-1"></i> Va chạm thân vỏ / Cản xe (Collision)</c:when>
                                                            <c:when test="${d.IncidentType == 'Mechanical'}"><i class="fa-solid fa-gears text-indigo-600 mr-1"></i> Lỗi kỹ thuật / Động cơ / Ắc quy (Mechanical)</c:when>
                                                            <c:when test="${d.IncidentType == 'Glass'}"><i class="fa-solid fa-shield-virus text-blue-600 mr-1"></i> Nứt vỡ kính chắn gió (Glass)</c:when>
                                                            <c:otherwise><c:out value="${d.IncidentType}"/></c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <span class="text-xs text-gray-500 block font-mono">
                                                        Thời điểm xảy ra: <fmt:formatDate value="${d.IncidentDateTime}" pattern="dd/MM/yyyy HH:mm"/>
                                                    </span>
                                                </div>
                                            </div>
                                            <div>
                                                <c:choose>
                                                    <c:when test="${d.Status == 'Approved'}">
                                                        <span class="px-3 py-1 rounded-full text-xs font-bold bg-blue-100 text-blue-800 border border-blue-200">
                                                            <i class="fa-solid fa-check mr-1"></i> Đã phê duyệt chi phí
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${d.Status == 'Pending'}">
                                                        <span class="px-3 py-1 rounded-full text-xs font-bold bg-amber-100 text-amber-800 border border-amber-200">
                                                            <i class="fa-solid fa-hourglass-half mr-1"></i> Đang chờ Manager duyệt
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${d.Status == 'Resolved' || d.Status == 'SelfResolved'}">
                                                        <span class="px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-200">
                                                            <i class="fa-solid fa-circle-check mr-1"></i> Đã khắc phục / Giải quyết xong
                                                        </span>
                                                    </c:when>
                                                    <c:when test="${d.Status == 'InRepair'}">
                                                        <span class="px-3 py-1 rounded-full text-xs font-bold bg-purple-100 text-purple-800 border border-purple-200">
                                                            <i class="fa-solid fa-wrench mr-1"></i> Đang sửa chữa tại gara
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="px-3 py-1 rounded-full text-xs font-bold bg-gray-100 text-gray-800 border border-gray-200">
                                                            <c:out value="${d.Status}"/>
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>

                                        <!-- Description & Incident Details -->
                                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                            <div>
                                                <span class="text-xs font-bold uppercase text-gray-500 block mb-1">Mô tả hiện trạng sự cố từ khách / staff:</span>
                                                <div class="p-3 bg-white rounded-lg border border-gray-200 text-sm text-gray-800 min-h-[70px] whitespace-pre-wrap leading-relaxed">
                                                    <c:out value="${d.Description}"/>
                                                </div>
                                            </div>
                                            <div>
                                                <span class="text-xs font-bold uppercase text-gray-500 block mb-1">Phương án &amp; Thẩm định của Quản lý:</span>
                                                <div class="p-3 bg-white rounded-lg border border-gray-200 text-sm text-gray-800 min-h-[70px] space-y-1">
                                                    <p class="text-xs text-gray-500">Hình thức xử lý: <strong class="text-gray-900"><c:out value="${empty d.ResolutionType ? 'Khấu trừ tiền cọc' : d.ResolutionType}"/></strong></p>
                                                    <p class="text-xs text-gray-500">Ghi chú quản lý: <span class="text-gray-800"><c:out value="${empty d.ManagerNote ? 'Chưa có ghi chú' : d.ManagerNote}"/></span></p>
                                                    <c:if test="${not empty d.ApprovedByManagerName}">
                                                        <p class="text-[11px] text-gray-400 mt-1">Người duyệt: <strong><c:out value="${d.ApprovedByManagerName}"/></strong></p>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Photos of Incident -->
                                        <c:if test="${not empty d.images && d.images.size() > 0}">
                                            <div>
                                                <span class="text-xs font-bold uppercase text-gray-500 block mb-2">
                                                    <i class="fa-solid fa-camera mr-1 text-red-500"></i> Ảnh chụp hiện trường &amp; Vết hỏng xe:
                                                </span>
                                                <div class="flex flex-wrap gap-3">
                                                    <c:forEach items="${d.images}" var="incImg">
                                                        <c:set var="incSrc" value="${fn:startsWith(incImg.url, 'http') ? incImg.url : pageContext.request.contextPath.concat('/').concat(incImg.url)}"/>
                                                        <div class="w-36 bg-white p-1.5 rounded-lg border border-gray-200 shadow-2xs group cursor-pointer" onclick="openImageModal('${incSrc}', 'Ảnh hiện trường sự cố')">
                                                            <div class="h-24 rounded overflow-hidden relative">
                                                                <img src="${incSrc}" alt="Ảnh sự cố" class="w-full h-full object-cover group-hover:scale-105 transition duration-200">
                                                                <div class="absolute inset-0 bg-black/20 opacity-0 group-hover:opacity-100 transition flex items-center justify-center text-white text-[11px] font-bold">
                                                                    <i class="fa-solid fa-eye mr-1"></i> Xem to
                                                                </div>
                                                            </div>
                                                            <c:if test="${not empty incImg.description}">
                                                                <p class="text-[11px] text-gray-600 truncate mt-1 text-center"><c:out value="${incImg.description}"/></p>
                                                            </c:if>
                                                        </div>
                                                    </c:forEach>
                                                </div>
                                            </div>
                                        </c:if>

                                        <!-- Cost Summary Bar -->
                                        <div class="p-3 bg-red-50/60 rounded-lg border border-red-200/80 flex flex-wrap items-center justify-between text-xs">
                                            <div class="flex items-center gap-6">
                                                <div>
                                                    <span class="text-gray-500 block">Dự toán sửa chữa:</span>
                                                    <span class="font-bold text-gray-900 text-sm"><fmt:formatNumber value="${d.EstimatedRepairCost}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                                </div>
                                                <div class="border-l border-red-200 pl-6">
                                                    <span class="text-red-700 block font-semibold">Chi phí Manager duyệt khấu trừ:</span>
                                                    <span class="font-extrabold text-red-700 text-base"><fmt:formatNumber value="${d.ApprovedRepairCost}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                                </div>
                                            </div>
                                            <div class="text-right text-gray-500">
                                                <span>Khoản khấu trừ được đưa vào biên bản quyết toán cọc hoàn trả</span>
                                            </div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- Empty State for Damages (Safe Trip) -->
                            <div class="p-8 text-center bg-emerald-50/50 rounded-xl border border-dashed border-emerald-300">
                                <div class="w-14 h-14 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center text-2xl mx-auto mb-3 shadow-xs">
                                    <i class="fa-solid fa-shield-halved"></i>
                                </div>
                                <h4 class="font-bold text-emerald-900 text-base">Hành trình an toàn - Không ghi nhận sự cố</h4>
                                <p class="text-xs text-gray-600 max-w-lg mx-auto mt-1 leading-relaxed">
                                    Trong suốt thời gian thuê, phương tiện vận hành ổn định, không có báo cáo sự cố va chạm, hư hại thân vỏ hay sự cố kỹ thuật nào từ khách hàng hoặc nhân viên kiểm tra.
                                </p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Section 6: CHI TIẾT PHỤ PHÍ PHÁT SINH & GIA HẠN (NẾU CÓ) -->
            <c:if test="${(not empty contract.ExtraCharges && contract.ExtraCharges.size() > 0) || (not empty contract.Extensions && contract.Extensions.size() > 0)}">
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                    <div class="bg-gradient-to-r from-amber-50 to-orange-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                        <div class="flex items-center gap-2">
                            <i class="fa-solid fa-receipt text-amber-600 text-lg"></i>
                            <span>6. Phụ Phí Phát Sinh &amp; Yêu Cầu Gia Hạn Thuê</span>
                        </div>
                    </div>
                    <div class="p-6 space-y-4">
                        <c:if test="${not empty contract.ExtraCharges && contract.ExtraCharges.size() > 0}">
                            <div>
                                <h4 class="text-xs font-bold uppercase tracking-wider text-gray-500 mb-2">Các khoản phụ phí phát sinh</h4>
                                <table class="w-full text-sm text-left border rounded-lg overflow-hidden">
                                    <thead class="bg-gray-50 text-gray-600 text-xs uppercase">
                                        <tr>
                                            <th class="px-4 py-3">Loại phụ phí</th>
                                            <th class="px-4 py-3">Số tiền</th>
                                            <th class="px-4 py-3">Mô tả lý do</th>
                                            <th class="px-4 py-3">Người ghi nhận</th>
                                            <th class="px-4 py-3">Thời gian</th>
                                        </tr>
                                    </thead>
                                    <tbody class="divide-y divide-gray-100">
                                        <c:forEach items="${contract.ExtraCharges}" var="ec">
                                            <tr>
                                                <td class="px-4 py-3 font-semibold text-gray-900"><c:out value="${ec.ChargeType}"/></td>
                                                <td class="px-4 py-3 font-bold text-red-600"><fmt:formatNumber value="${ec.Amount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></td>
                                                <td class="px-4 py-3 text-gray-600"><c:out value="${ec.Description}"/></td>
                                                <td class="px-4 py-3 text-gray-600"><c:out value="${ec.StaffName}"/></td>
                                                <td class="px-4 py-3 text-gray-500 font-mono text-xs"><fmt:formatDate value="${ec.CreatedAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:if>

                        <c:if test="${not empty contract.Extensions && contract.Extensions.size() > 0}">
                            <div>
                                <h4 class="text-xs font-bold uppercase tracking-wider text-gray-500 mb-2">Lịch sử xin gia hạn hợp đồng</h4>
                                <table class="w-full text-sm text-left border rounded-lg overflow-hidden">
                                    <thead class="bg-gray-50 text-gray-600 text-xs uppercase">
                                        <tr>
                                            <th class="px-4 py-3">Hạn trả xin gia hạn</th>
                                            <th class="px-4 py-3">Số giờ thêm</th>
                                            <th class="px-4 py-3">Phí gia hạn</th>
                                            <th class="px-4 py-3">Lý do khách gửi</th>
                                            <th class="px-4 py-3">Trạng thái duyệt</th>
                                        </tr>
                                    </thead>
                                    <tbody class="divide-y divide-gray-100">
                                        <c:forEach items="${contract.Extensions}" var="ext">
                                            <tr>
                                                <td class="px-4 py-3 font-semibold text-gray-900"><fmt:formatDate value="${ext.RequestedReturnDateTime}" pattern="dd/MM/yyyy HH:mm"/></td>
                                                <td class="px-4 py-3 font-mono"><c:out value="${ext.ExtraHours}"/> giờ</td>
                                                <td class="px-4 py-3 font-bold text-blue-600"><fmt:formatNumber value="${ext.ExtraAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></td>
                                                <td class="px-4 py-3 text-gray-600"><c:out value="${ext.CustomerNote}"/></td>
                                                <td class="px-4 py-3">
                                                    <span class="px-2 py-0.5 rounded text-xs font-bold ${ext.Status == 'Approved' ? 'bg-emerald-100 text-emerald-800' : (ext.Status == 'Rejected' ? 'bg-rose-100 text-rose-800' : 'bg-amber-100 text-amber-800')}">
                                                        <c:out value="${ext.Status}"/>
                                                    </span>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:if>
                    </div>
                </div>
            </c:if>

            <!-- Section 7: QUYẾT TOÁN TIỀN CỌC & TÀI CHÍNH (DEPOSIT SETTLEMENT) -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-teal-50 to-emerald-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-wallet text-teal-700 text-lg"></i>
                        <span>7. Chi Tiết Quyết Toán Tiền Cọc &amp; Hoàn Trả Khách Hàng</span>
                    </div>
                    <div>
                        <c:choose>
                            <c:when test="${not empty contract.Settlement}">
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">
                                    <i class="fa-solid fa-circle-check mr-1"></i> <c:out value="${contract.Settlement.SettlementStatus}"/>
                                </span>
                            </c:when>
                            <c:otherwise>
                                <span class="px-3 py-1 rounded-full text-xs font-bold bg-amber-100 text-amber-800 border border-amber-300">
                                    <i class="fa-solid fa-clock mr-1"></i> ĐANG GIỮ CỌC BẢO ĐẢM
                                </span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="p-6">
                    <c:choose>
                        <c:when test="${not empty contract.Settlement}">
                            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                                <!-- Settlement Info -->
                                <div class="space-y-3">
                                    <p class="text-xs uppercase font-bold text-gray-400">Thông tin biên bản quyết toán</p>
                                    <div class="bg-gray-50 rounded-lg p-4 border border-gray-200 space-y-2 text-xs">
                                        <div class="flex justify-between">
                                            <span class="text-gray-500">Trạng thái quyết toán:</span>
                                            <span class="font-bold text-gray-900"><c:out value="${contract.Settlement.SettlementStatus}"/></span>
                                        </div>
                                        <div class="flex justify-between">
                                            <span class="text-gray-500">Nhân viên lập biên bản:</span>
                                            <span class="font-semibold text-gray-900"><c:out value="${empty contract.Settlement.StaffName ? 'Nhân viên trạm' : contract.Settlement.StaffName}"/></span>
                                        </div>
                                        <div class="flex justify-between">
                                            <span class="text-gray-500">Thời gian Staff gửi quyết toán:</span>
                                            <span class="font-mono text-gray-800"><fmt:formatDate value="${contract.Settlement.StaffSettledAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                                        </div>
                                        <c:if test="${not empty contract.Settlement.ManagerName}">
                                            <div class="flex justify-between pt-1 border-t border-gray-200">
                                                <span class="text-gray-500">Quản lý duyệt hoàn cọc:</span>
                                                <span class="font-semibold text-gray-900"><c:out value="${contract.Settlement.ManagerName}"/></span>
                                            </div>
                                            <div class="flex justify-between">
                                                <span class="text-gray-500">Thời gian duyệt:</span>
                                                <span class="font-mono text-gray-800"><fmt:formatDate value="${contract.Settlement.ManagerRefundedAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                                            </div>
                                        </c:if>
                                    </div>

                                    <!-- Bank Account for Refund -->
                                    <c:if test="${not empty contract.Settlement.RefundAccountNumber || not empty contract.Settlement.RefundBankName}">
                                        <div class="bg-blue-50/60 rounded-lg p-4 border border-blue-200 space-y-1.5 text-xs">
                                            <p class="font-bold text-blue-900 uppercase text-[11px] mb-1">
                                                <i class="fa-solid fa-building-columns mr-1"></i> Tài khoản nhận tiền cọc của khách hàng:
                                            </p>
                                            <p class="text-gray-600">Ngân hàng: <strong class="text-gray-900"><c:out value="${contract.Settlement.RefundBankName}"/></strong></p>
                                            <p class="text-gray-600">Số tài khoản: <strong class="text-gray-900 font-mono text-sm"><c:out value="${contract.Settlement.RefundAccountNumber}"/></strong></p>
                                            <p class="text-gray-600">Chủ tài khoản: <strong class="text-gray-900 uppercase"><c:out value="${contract.Settlement.RefundAccountHolder}"/></strong></p>
                                            <c:if test="${not empty contract.Settlement.RefundTransactionRef}">
                                                <p class="text-gray-600">Mã giao dịch hoàn tiền: <strong class="font-mono text-emerald-700"><c:out value="${contract.Settlement.RefundTransactionRef}"/></strong></p>
                                            </c:if>
                                        </div>
                                    </c:if>
                                </div>

                                <!-- Financial Breakdown -->
                                <div class="bg-gray-50 rounded-xl p-5 border border-gray-200 flex flex-col justify-between">
                                    <p class="text-xs uppercase font-bold text-gray-500 mb-3">Bảng kê chi tiết khấu trừ tiền cọc</p>
                                    <div class="bg-white rounded-lg p-4 border border-gray-200 space-y-2.5">
                                        <div class="flex justify-between text-sm">
                                            <span class="font-semibold text-gray-800">1. Tiền cọc ban đầu:</span>
                                            <span class="font-bold text-gray-900"><fmt:formatNumber value="${contract.Settlement.InitialDeposit}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                        </div>
                                        <hr class="border-gray-100">
                                        <div class="flex justify-between text-sm text-red-600">
                                            <span>2. Trừ Phụ phí (Vệ sinh/Xăng xe/Quá giờ):</span>
                                            <span class="font-semibold">-<fmt:formatNumber value="${contract.Settlement.DeductedCharges}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                        </div>
                                        <div class="flex justify-between text-sm text-red-600">
                                            <span>3. Trừ Đền bù Hư hỏng / Sự cố:</span>
                                            <span class="font-semibold">-<fmt:formatNumber value="${contract.Settlement.DeductedDamage}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                        </div>
                                        <div class="flex justify-between text-sm text-red-600">
                                            <span>4. Trừ Vi phạm Phạt nguội:</span>
                                            <span class="font-semibold">-<fmt:formatNumber value="${contract.Settlement.DeductedTrafficFine}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></span>
                                        </div>
                                        <c:if test="${not empty contract.Settlement.TrafficFineDetails}">
                                            <div class="p-2 bg-red-50 rounded text-xs text-red-700 border border-red-200">
                                                Lỗi phạt nguội: <c:out value="${contract.Settlement.TrafficFineDetails}"/>
                                            </div>
                                        </c:if>
                                        <hr class="my-2 border-gray-300">
                                        <div class="flex justify-between items-center text-base pt-1">
                                            <span class="font-bold text-emerald-800">SỐ TIỀN THỰC TẾ HOÀN TRẢ:</span>
                                            <span class="text-xl font-extrabold text-emerald-600 font-mono">
                                                <fmt:formatNumber value="${contract.Settlement.RefundAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/>
                                            </span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- Empty State for Settlement -->
                            <div class="p-6 bg-slate-50/80 rounded-xl border border-gray-200 flex flex-wrap items-center justify-between gap-4">
                                <div class="flex items-center gap-3">
                                    <div class="w-12 h-12 rounded-full bg-amber-100 text-amber-700 flex items-center justify-center text-xl shrink-0">
                                        <i class="fa-solid fa-vault"></i>
                                    </div>
                                    <div>
                                        <h4 class="font-bold text-gray-900 text-sm">Tiền cọc <fmt:formatNumber value="${contract.DepositAmount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/> đang được lưu giữ bảo đảm</h4>
                                        <p class="text-xs text-gray-500 mt-0.5">Biên bản quyết toán cọc và hoàn trả tài chính sẽ được nhân viên trạm lập ngay khi kết thúc thu hồi và thẩm định phương tiện.</p>
                                    </div>
                                </div>
                                <div class="text-right">
                                    <span class="text-xs text-gray-400 block">Quy định hoàn cọc:</span>
                                    <span class="text-xs font-semibold text-gray-700">Trong vòng 1 - 3 ngày làm việc sau khi trả xe</span>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Section 8: LỊCH SỬ GIAO DỊCH THANH TOÁN -->
            <c:if test="${not empty contract.Payments && contract.Payments.size() > 0}">
                <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                    <div class="bg-gradient-to-r from-gray-50 to-slate-50 px-6 py-4 border-b font-semibold text-[#0f172a] flex items-center justify-between">
                        <div class="flex items-center gap-2">
                            <i class="fa-solid fa-credit-card text-emerald-600 text-lg"></i>
                            <span>8. Lịch Sử Giao Dịch Thanh Toán &amp; Thu Phí</span>
                        </div>
                        <span class="text-xs text-gray-500">${contract.Payments.size()} giao dịch thành công</span>
                    </div>
                    <div class="p-0 overflow-x-auto">
                        <table class="w-full text-sm text-left">
                            <thead class="bg-gray-50 text-gray-600 text-xs uppercase border-b">
                                <tr>
                                    <th class="px-6 py-3">Mã GD (Ref)</th>
                                    <th class="px-6 py-3">Ngày Giao dịch</th>
                                    <th class="px-6 py-3">Loại giao dịch</th>
                                    <th class="px-6 py-3">Hình thức</th>
                                    <th class="px-6 py-3">Số tiền</th>
                                    <th class="px-6 py-3">Trạng thái</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-gray-100">
                                <c:forEach items="${contract.Payments}" var="p">
                                    <tr class="hover:bg-gray-50/50">
                                        <td class="px-6 py-3.5 font-mono font-medium text-gray-900"><c:out value="${p.TransactionRef}"/></td>
                                        <td class="px-6 py-3.5 text-gray-600 font-mono text-xs"><fmt:formatDate value="${p.PayDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                        <td class="px-6 py-3.5 font-semibold text-gray-800">
                                            <c:choose>
                                                <c:when test="${p.TransactionType == 'Deposit_Pay'}">Đặt cọc giữ xe</c:when>
                                                <c:when test="${p.TransactionType == 'Full_Pay' || p.TransactionType == 'Rental_Pay'}">Thanh toán tiền thuê</c:when>
                                                <c:when test="${p.TransactionType == 'Extra_Pay'}">Thanh toán phụ phí</c:when>
                                                <c:otherwise><c:out value="${p.TransactionType}"/></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="px-6 py-3.5 text-gray-600"><c:out value="${p.PaymentMethod}"/></td>
                                        <td class="px-6 py-3.5 font-bold text-emerald-700"><fmt:formatNumber value="${p.Amount}" type="currency" currencySymbol="đ" maxFractionDigits="0"/></td>
                                        <td class="px-6 py-3.5">
                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-800">
                                                <i class="fa-solid fa-check mr-1 text-[10px]"></i> Thành công
                                            </span>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </c:if>

            <!-- Section 9: XÁC NHẬN & KÝ KẾT HỢP ĐỒNG ĐIỆN TỬ -->
            <div class="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden page-break-avoid">
                <div class="bg-gradient-to-r from-gray-100 to-slate-100 px-6 py-4 border-b font-semibold text-gray-900 flex items-center justify-between">
                    <div class="flex items-center gap-2">
                        <i class="fa-solid fa-file-signature text-indigo-600 text-lg"></i>
                        <span>9. Xác Nhận &amp; Ký Kết Hợp Đồng Cho Thuê Xe Tự Lái Điện Tử</span>
                    </div>
                    <span class="text-xs text-gray-500">Giá trị pháp lý theo Luật Giao dịch điện tử Việt Nam</span>
                </div>
                <div class="p-6 md:p-8">
                    <!-- Customer Agreement & Consent Banner -->
                    <div class="mb-6 p-4 rounded-xl bg-gradient-to-r from-blue-50/80 via-indigo-50/60 to-emerald-50/70 border border-blue-200">
                        <div class="flex items-start gap-3">
                            <div class="w-10 h-10 rounded-full bg-emerald-600 text-white flex items-center justify-center shrink-0 shadow-sm mt-0.5">
                                <i class="fa-solid fa-file-circle-check text-lg"></i>
                            </div>
                            <div class="space-y-1">
                                <div class="flex flex-wrap items-center gap-2">
                                    <span class="text-xs font-extrabold uppercase tracking-wider text-emerald-800 bg-emerald-100 px-2.5 py-0.5 rounded-full border border-emerald-300">
                                        <i class="fa-solid fa-check mr-1"></i> Khách hàng đã đồng thuận &amp; Chấp nhận toàn bộ điều khoản
                                    </span>
                                    <span class="text-xs text-gray-500 font-mono">Hợp đồng điện tử: <c:out value="${contract.BookingCode}"/></span>
                                </div>
                                <p class="text-sm text-gray-800 leading-relaxed font-medium">
                                    Bằng việc khởi tạo đơn đặt xe, thực hiện thanh toán và ký nhận bàn giao phương tiện, Khách hàng <strong><c:out value="${contract.CustomerName}"/></strong> (Số CCCD/Định danh: <strong class="font-mono text-gray-900"><c:out value="${contract.CitizenId}"/></strong>, SĐT: <strong class="font-mono text-gray-900"><c:out value="${contract.PhoneNumber}"/></strong>) xác nhận đã đọc kỹ, hiểu rõ, đồng ý và tự nguyện cam kết tuân thủ đầy đủ các điều khoản hợp đồng chi tiết dưới đây:
                                </p>
                            </div>
                        </div>
                    </div>

                    <!-- Detailed Terms & Conditions Accordion / Grid -->
                    <div class="mb-8">
                        <div class="flex items-center justify-between mb-3 border-b border-gray-200 pb-2">
                            <h4 class="text-xs font-bold uppercase tracking-wider text-gray-700 flex items-center gap-2">
                                <i class="fa-solid fa-scale-balanced text-indigo-600"></i>
                                Chi Tiết Các Điều Khoản Khách Hàng Đã Đồng Ý &amp; Cam Kết Thực Hiện
                            </h4>
                            <span class="text-[11px] text-gray-500 italic">Áp dụng theo Quy chế vận hành aCRS 2026</span>
                        </div>

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5 text-xs">
                            <!-- Điều 1 -->
                            <div class="p-3.5 rounded-lg border border-gray-200 bg-white hover:border-blue-300 transition space-y-1.5 shadow-2xs">
                                <div class="flex items-center gap-2 font-bold text-gray-900 text-xs">
                                    <span class="w-5 h-5 rounded-full bg-blue-100 text-blue-700 flex items-center justify-center text-[10px] shrink-0 font-mono">1</span>
                                    <span>Mục đích sử dụng &amp; Năng lực người lái</span>
                                </div>
                                <ul class="list-disc list-inside text-gray-600 space-y-1 pl-1 leading-relaxed">
                                    <li>Khách hàng cam kết có Giấy phép lái xe hợp lệ, còn hạn sử dụng phù hợp với hạng xe.</li>
                                    <li>Chỉ sử dụng xe vào mục đích đi lại hợp pháp; tuyệt đối không chở hàng cấm, vũ khí, chất cháy nổ.</li>
                                    <li>Không cầm cố, thế chấp, sang nhượng hoặc cho bên thứ ba thuê lại xe dưới bất kỳ hình thức nào.</li>
                                </ul>
                            </div>

                            <!-- Điều 2 -->
                            <div class="p-3.5 rounded-lg border border-gray-200 bg-white hover:border-blue-300 transition space-y-1.5 shadow-2xs">
                                <div class="flex items-center gap-2 font-bold text-gray-900 text-xs">
                                    <span class="w-5 h-5 rounded-full bg-blue-100 text-blue-700 flex items-center justify-center text-[10px] shrink-0 font-mono">2</span>
                                    <span>Quy định Giao - Nhận xe &amp; Chỉ số ODO</span>
                                </div>
                                <ul class="list-disc list-inside text-gray-600 space-y-1 pl-1 leading-relaxed">
                                    <li>Hai bên đồng kiểm và chốt số km (ODO) qua bộ ảnh 5 góc lúc nhận và trả xe.</li>
                                    <li>Hoàn trả xe đúng giờ và địa điểm theo hợp đồng; chậm trả phải báo trước và chịu phí quá giờ theo biểu phí.</li>
                                    <li>Trả xe trong tình trạng sạch sẽ, nguyên vẹn các thiết bị và phụ kiện kèm theo (lốp phụ, tẩu sạc...).</li>
                                </ul>
                            </div>

                            <!-- Điều 3 -->
                            <div class="p-3.5 rounded-lg border border-amber-200 bg-amber-50/30 hover:border-amber-300 transition space-y-1.5 shadow-2xs">
                                <div class="flex items-center gap-2 font-bold text-amber-900 text-xs">
                                    <span class="w-5 h-5 rounded-full bg-amber-200 text-amber-800 flex items-center justify-center text-[10px] shrink-0 font-mono">3</span>
                                    <span>Trách nhiệm Giao thông &amp; Phạt nguội (Ràng buộc pháp lý)</span>
                                </div>
                                <ul class="list-disc list-inside text-gray-700 space-y-1 pl-1 leading-relaxed">
                                    <li>Khách hàng chịu toàn bộ trách nhiệm dân sự, hình sự và hành chính đối với các vi phạm luật giao thông.</li>
                                    <li>Kể cả sau khi đã hoàn tất hợp đồng và nhận lại cọc, nếu có biên bản phạt nguội trong khoảng thời gian thuê, khách hàng có nghĩa vụ thanh toán 100% tiền phạt theo thông báo của CSGT.</li>
                                </ul>
                            </div>

                            <!-- Điều 4 -->
                            <div class="p-3.5 rounded-lg border border-red-200 bg-red-50/20 hover:border-red-300 transition space-y-1.5 shadow-2xs">
                                <div class="flex items-center gap-2 font-bold text-red-900 text-xs">
                                    <span class="w-5 h-5 rounded-full bg-red-200 text-red-800 flex items-center justify-center text-[10px] shrink-0 font-mono">4</span>
                                    <span>Xử lý Sự cố kỹ thuật &amp; Bồi thường tổn thất</span>
                                </div>
                                <ul class="list-disc list-inside text-gray-700 space-y-1 pl-1 leading-relaxed">
                                    <li>Khi gặp sự cố (va quệt, thủng lốp, hỏng hóc), khách hàng bắt buộc giữ hiện trường an toàn và báo ngay hotline aCRS.</li>
                                    <li>Bồi thường chi phí sửa chữa theo báo giá thực tế của hãng/gara được chỉ định và tiền thuê xe gián đoạn kinh doanh trong những ngày xe nằm xưởng sửa chữa.</li>
                                </ul>
                            </div>

                            <!-- Điều 5 -->
                            <div class="p-3.5 rounded-lg border border-gray-200 bg-white hover:border-blue-300 transition space-y-1.5 shadow-2xs">
                                <div class="flex items-center gap-2 font-bold text-gray-900 text-xs">
                                    <span class="w-5 h-5 rounded-full bg-blue-100 text-blue-700 flex items-center justify-center text-[10px] shrink-0 font-mono">5</span>
                                    <span>Quy định Tiền đặt cọc &amp; Quyết toán hoàn tiền</span>
                                </div>
                                <ul class="list-disc list-inside text-gray-600 space-y-1 pl-1 leading-relaxed">
                                    <li>Tiền đặt cọc giữ xe được phong tỏa bảo đảm trong suốt thời gian khách thuê phương tiện.</li>
                                    <li>Sau khi hoàn trả xe, tiền cọc sẽ được hoàn trả qua tài khoản ngân hàng chính chủ của khách hàng sau khi đã khấu trừ các phụ phí (vệ sinh, xăng xe, tổn thất hoặc phạt nguội nếu có).</li>
                                </ul>
                            </div>

                            <!-- Điều 6 -->
                            <div class="p-3.5 rounded-lg border border-gray-200 bg-white hover:border-blue-300 transition space-y-1.5 shadow-2xs">
                                <div class="flex items-center gap-2 font-bold text-gray-900 text-xs">
                                    <span class="w-5 h-5 rounded-full bg-blue-100 text-blue-700 flex items-center justify-center text-[10px] shrink-0 font-mono">6</span>
                                    <span>Giá trị pháp lý của Hợp đồng điện tử</span>
                                </div>
                                <ul class="list-disc list-inside text-gray-600 space-y-1 pl-1 leading-relaxed">
                                    <li>Hợp đồng được xác lập dưới dạng dữ liệu điện tử theo Luật Giao dịch điện tử số 20/2023/QH15.</li>
                                    <li>Chữ ký số, chữ ký điện tử hoặc dữ liệu xác thực giao kết của các bên có giá trị pháp lý ràng buộc tương đương văn bản hợp đồng giấy truyền thống.</li>
                                </ul>
                            </div>
                        </div>
                    </div>

                    <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
                        <!-- Bên A: Đại diện aCRS -->
                        <div class="border border-gray-200 rounded-xl p-6 bg-gray-50/60 flex flex-col justify-between text-center min-h-[280px]">
                            <div>
                                <h3 class="font-extrabold text-gray-900 uppercase text-sm tracking-wide">ĐẠI DIỆN BÊN CHO THUÊ (BÊN A)</h3>
                                <p class="text-xs text-gray-500 mt-0.5">CÔNG TY DỊCH VỤ CHO THUÊ XE aCRS</p>
                            </div>

                            <div class="my-4 flex flex-col items-center justify-center">
                                <div class="relative inline-flex items-center justify-center p-3.5 border-2 border-emerald-600 rounded-xl bg-emerald-50/70 shadow-xs">
                                    <div class="text-center">
                                        <div class="text-xs font-extrabold text-emerald-800 tracking-wider uppercase">
                                            <i class="fa-solid fa-shield-halved text-emerald-600 mr-1"></i> aCRS DIGITAL SIGNED
                                        </div>
                                        <div class="text-[10px] text-emerald-700 font-mono mt-0.5">Mã HĐ: <c:out value="${contract.BookingCode}"/></div>
                                        <div class="text-[9px] text-emerald-600 font-mono">Chữ ký số doanh nghiệp được xác thực</div>
                                    </div>
                                </div>
                                <p class="text-[11px] text-gray-500 mt-2 font-mono">
                                    Ngày ký: <fmt:formatDate value="${contract.CreatedAt}" pattern="dd/MM/yyyy HH:mm"/>
                                </p>
                            </div>

                            <div>
                                <p class="font-bold text-gray-900 text-sm">HỆ THỐNG aCRS VIỆT NAM</p>
                                <p class="text-[11px] text-gray-500">(Ký số &amp; Đóng dấu điện tử tự động)</p>
                            </div>
                        </div>

                        <!-- Bên B: Đại diện Bên Thuê (Khách hàng) -->
                        <div class="border border-gray-200 rounded-xl p-6 bg-gray-50/60 flex flex-col justify-between text-center min-h-[300px]">
                            <div>
                                <h3 class="font-extrabold text-gray-900 uppercase text-sm tracking-wide">ĐẠI DIỆN BÊN THUÊ XE (BÊN B)</h3>
                                <p class="text-xs text-gray-500 mt-0.5">Khách hàng thuê xe tự lái</p>
                            </div>

                            <div class="my-4 flex flex-col items-center justify-center">
                                <c:set var="finalContractImg" value="${not empty contract.ContractImageUrl ? contract.ContractImageUrl : (contract.SignatureType == 'ContractEvidence' ? contract.CustomerSignature : '')}"/>
                                <c:choose>
                                    <c:when test="${not empty finalContractImg}">
                                        <c:set var="signImgUrl" value="${fn:startsWith(finalContractImg, 'handover/') ? pageContext.request.contextPath.concat('/staff/handover-evidence/image?bookingId=').concat(contract.BookingId).concat('&key=').concat(finalContractImg) : pageContext.request.contextPath.concat('/').concat(finalContractImg)}"/>
                                        <div class="bg-white p-2 rounded-lg border border-gray-200 inline-block shadow-xs group relative cursor-pointer" onclick="openImageModal('${signImgUrl}', 'Ảnh hợp đồng có chữ ký Bên B')">
                                            <img src="${signImgUrl}" alt="Ảnh hợp đồng có chữ ký Bên B" class="h-28 max-w-[280px] object-cover rounded border border-gray-100">
                                            <div class="absolute inset-0 bg-black/40 text-white opacity-0 group-hover:opacity-100 transition flex items-center justify-center rounded gap-1.5 text-xs font-semibold">
                                                <i class="fa-solid fa-magnifying-glass-plus"></i> Xem chữ ký / HĐ
                                            </div>
                                        </div>
                                        <div class="flex flex-col items-center justify-center gap-1 mt-2">
                                            <span class="inline-flex items-center text-[11px] font-semibold text-emerald-700 bg-emerald-50 border border-emerald-200 px-2.5 py-0.5 rounded-full">
                                                <i class="fa-solid fa-circle-check text-emerald-600 mr-1"></i>
                                                Đã ký hợp đồng thuê xe
                                            </span>
                                            <p class="text-[10px] text-gray-500 italic">✓ Chữ ký thực tế trên văn bản hợp đồng đã tải lên</p>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="h-24 flex items-center justify-center text-xs text-gray-400 border border-dashed border-gray-300 rounded-lg bg-white px-4">
                                            (Chưa có ảnh hợp đồng ký kết từ khách hàng)
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <div>
                                <p class="font-bold text-gray-900 text-sm"><c:out value="${contract.CustomerName}"/></p>
                                <p class="text-[11px] text-gray-500 font-mono">CCCD: <c:out value="${contract.CitizenId}"/></p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </main>

    <!-- Modal Xem Ảnh To (Lightbox Modal) -->
    <div id="imageModal" class="fixed inset-0 z-50 bg-black/80 hidden flex flex-col items-center justify-center p-4 print-hide" onclick="closeImageModal()">
        <div class="relative max-w-4xl max-h-[90vh] bg-white rounded-xl overflow-hidden shadow-2xl flex flex-col" onclick="event.stopPropagation()">
            <div class="flex items-center justify-between px-5 py-3 border-b bg-gray-50">
                <h3 id="modalImageTitle" class="font-bold text-gray-800 text-sm">Xem hình ảnh chi tiết</h3>
                <button type="button" onclick="closeImageModal()" class="w-8 h-8 rounded-full hover:bg-gray-200 flex items-center justify-center text-gray-500 hover:text-gray-900 transition">
                    <i class="fa-solid fa-xmark text-lg"></i>
                </button>
            </div>
            <div class="p-4 overflow-auto flex items-center justify-center bg-gray-900/5 min-h-[300px]">
                <img id="modalImageSrc" src="" alt="Hình ảnh phóng to" class="max-h-[75vh] max-w-full object-contain rounded shadow">
            </div>
        </div>
    </div>

    <script>
        function openImageModal(src, title) {
            document.getElementById('modalImageSrc').src = src;
            document.getElementById('modalImageTitle').innerText = title || 'Chi tiết hình ảnh';
            document.getElementById('imageModal').classList.remove('hidden');
        }

        function closeImageModal() {
            document.getElementById('imageModal').classList.add('hidden');
            document.getElementById('modalImageSrc').src = '';
        }

        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closeImageModal();
            }
        });
    </script>
</body>
</html>
