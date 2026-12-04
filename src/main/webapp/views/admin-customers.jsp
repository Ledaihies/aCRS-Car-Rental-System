<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%
    // Đảm bảo luôn tải đầy đủ dữ liệu khách hàng nếu truy cập trực tiếp
    if (request.getAttribute("customers") == null) {
        try {
            com.swp391.acrs.dao.AdminUserDAO _dao = new com.swp391.acrs.dao.AdminUserDAO();
            String _q = request.getParameter("q");
            String _status = request.getParameter("status");
            String _kyc = request.getParameter("kyc");
            request.setAttribute("customers", _dao.searchCustomers(_q, _status, _kyc));
            request.setAttribute("kpiCounts", _dao.getCustomerKpiCounts());
        } catch (Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Quản lý tài khoản khách hàng (Customer), hồ sơ định danh CCCD/GPLX và lịch sử thuê xe">
    <title>Quản lý Tài khoản Khách hàng (Customer) - Admin Portal</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Inter', sans-serif; }
    </style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">
<c:set var="adminPage" value="customers"/>
<%@ include file="admin-sidebar.jspf" %>

<c:url var="customersUrl" value="/admin/customers"/>

<main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
    <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
        <div>
            <h1 class="text-xl font-bold text-gray-900">Quản lý Tài khoản Khách hàng (Customer)</h1>
            <p class="text-xs text-gray-500">Giám sát hồ sơ pháp lý (CCCD / GPLX), lịch sử thuê xe, độ uy tín và khóa tài khoản vi phạm</p>
        </div>
        <div class="flex items-center gap-3">
            <span class="text-sm font-bold text-gray-900"><c:out value="${sessionScope.user.fullName}"/></span>
            <div class="w-9 h-9 rounded-full bg-[#0f172a] flex items-center justify-center font-bold text-white text-sm uppercase">
                <c:out value="${fn:substring(sessionScope.user.fullName, 0, 1)}"/>
            </div>
        </div>
    </header>

    <div class="flex-1 overflow-y-auto p-8 space-y-6">
        <c:if test="${not empty notice}">
            <div class="rounded-lg border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800" role="status">
                <i class="fa-solid fa-circle-check mr-2"></i><c:out value="${notice}"/>
            </div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700" role="alert">
                <i class="fa-solid fa-triangle-exclamation mr-2"></i><c:out value="${error}"/>
            </div>
        </c:if>

        <!-- Thanh chuyển đổi 2 màn hình: Tài khoản Nội bộ & Tài khoản Khách hàng -->
        <div class="inline-flex rounded-xl bg-gray-200/80 p-1 gap-1">
            <a href="${pageContext.request.contextPath}/admin/users"
               class="inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold text-gray-600 hover:text-gray-900 hover:bg-white/60 transition">
                <i class="fa-solid fa-users-gear text-indigo-600"></i>
                1. Quản lý Tài khoản Nội bộ (Manager &amp; Staff)
            </a>
            <a href="${pageContext.request.contextPath}/admin/customers"
               class="inline-flex items-center gap-2 rounded-lg bg-white px-4 py-2 text-sm font-bold text-slate-900 shadow-sm">
                <i class="fa-solid fa-address-card text-emerald-600"></i>
                2. Quản lý Tài khoản Khách hàng (Customer)
            </a>
        </div>

        <!-- 4 Thẻ KPI Khách hàng -->
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
            <!-- Tổng khách hàng -->
            <a href="${customersUrl}" class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4 hover:shadow-md hover:-translate-y-0.5 transition">
                <div class="w-12 h-12 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center text-xl">
                    <i class="fa-solid fa-users"></i>
                </div>
                <div>
                    <div class="text-2xl font-extrabold">${empty kpiCounts['total'] ? fn:length(customers) : kpiCounts['total']}</div>
                    <div class="text-sm text-gray-500 font-medium">Tổng Khách hàng</div>
                </div>
            </a>

            <!-- Đang hoạt động -->
            <a href="${customersUrl}?status=Active" class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4 hover:shadow-md hover:-translate-y-0.5 transition">
                <div class="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center text-xl">
                    <i class="fa-solid fa-user-check"></i>
                </div>
                <div>
                    <div class="text-2xl font-extrabold">${empty kpiCounts['active'] ? 0 : kpiCounts['active']}</div>
                    <div class="text-sm text-gray-500 font-medium">Đang hoạt động</div>
                </div>
            </a>

            <!-- Đã cập nhật CCCD / KYC -->
            <a href="${customersUrl}?kyc=verified" class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4 hover:shadow-md hover:-translate-y-0.5 transition">
                <div class="w-12 h-12 rounded-xl bg-indigo-50 text-indigo-600 flex items-center justify-center text-xl">
                    <i class="fa-solid fa-id-card"></i>
                </div>
                <div>
                    <div class="text-2xl font-extrabold">${empty kpiCounts['kycVerified'] ? 0 : kpiCounts['kycVerified']}</div>
                    <div class="text-sm text-gray-500 font-medium">Đã cập nhật CCCD (KYC)</div>
                </div>
            </a>

            <!-- Đang bị khóa / Vi phạm -->
            <a href="${customersUrl}?status=Locked" class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4 hover:shadow-md hover:-translate-y-0.5 transition">
                <div class="w-12 h-12 rounded-xl bg-red-50 text-red-600 flex items-center justify-center text-xl">
                    <i class="fa-solid fa-user-lock"></i>
                </div>
                <div>
                    <div class="text-2xl font-extrabold">${empty kpiCounts['locked'] ? 0 : kpiCounts['locked']}</div>
                    <div class="text-sm text-gray-500 font-medium">Tài khoản bị khóa</div>
                </div>
            </a>
        </div>

        <!-- Bộ lọc + Danh sách Khách hàng -->
        <section class="bg-white rounded-xl border border-gray-200 shadow-sm">
            <div class="p-5 border-b border-gray-100 flex flex-wrap items-center justify-between gap-4">
                <form method="get" action="${customersUrl}" class="flex flex-wrap items-center gap-3">
                    <input type="search" name="q" value="<c:out value='${q}'/>" maxlength="100"
                           placeholder="Tìm theo tên, email, SĐT, số CCCD..."
                           class="w-72 rounded-lg border border-gray-300 px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-slate-400">
                    <select name="kyc" class="rounded-lg border border-gray-300 px-3 py-2 text-sm">
                        <option value="">Tất cả hồ sơ định danh</option>
                        <option value="verified" ${kyc == 'verified' ? 'selected' : ''}>Đã cập nhật CCCD (KYC)</option>
                        <option value="unverified" ${kyc == 'unverified' ? 'selected' : ''}>Chưa cập nhật CCCD</option>
                    </select>
                    <select name="status" class="rounded-lg border border-gray-300 px-3 py-2 text-sm">
                        <option value="">Tất cả trạng thái</option>
                        <option value="Active" ${status == 'Active' ? 'selected' : ''}>Đang hoạt động</option>
                        <option value="Locked" ${status == 'Locked' ? 'selected' : ''}>Đã khóa (Blacklist)</option>
                    </select>
                    <button type="submit" class="rounded-lg bg-slate-800 px-4 py-2 text-sm font-semibold text-white hover:bg-slate-700">
                        <i class="fa-solid fa-filter mr-1"></i> Lọc
                    </button>
                    <a href="${customersUrl}" class="text-sm text-gray-500 hover:text-gray-800">Xóa lọc</a>
                </form>
                <div class="text-xs text-gray-500 flex items-center gap-1.5">
                    <i class="fa-solid fa-circle-info text-blue-500"></i>
                    <span>Khách hàng tự đăng ký tài khoản ngoài trang chủ hoặc qua Google OAuth.</span>
                </div>
            </div>

            <div class="overflow-x-auto">
                <table class="min-w-full text-sm">
                    <thead class="bg-gray-50 text-left text-xs font-semibold uppercase tracking-wide text-gray-500">
                    <tr>
                        <th class="px-5 py-3">ID</th>
                        <th class="px-5 py-3">Khách hàng / Liên hệ</th>
                        <th class="px-5 py-3">Hồ sơ pháp lý (CCCD &amp; GPLX)</th>
                        <th class="px-5 py-3">Lịch sử thuê xe &amp; Uy tín</th>
                        <th class="px-5 py-3">Trạng thái</th>
                        <th class="px-5 py-3">Ngày đăng ký</th>
                        <th class="px-5 py-3 text-right">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-100">
                    <c:forEach var="c" items="${customers}">
                        <tr class="hover:bg-gray-50">
                            <td class="px-5 py-4 font-mono text-gray-500">#${c.userId}</td>

                            <!-- Họ tên / Liên hệ -->
                            <td class="px-5 py-4">
                                <div class="flex items-center gap-2 flex-wrap">
                                    <span class="font-semibold text-gray-900"><c:out value="${c.fullName}"/></span>
                                    <c:if test="${not empty c.googleId}">
                                        <span class="inline-flex items-center gap-1 rounded bg-blue-50 px-1.5 py-0.5 text-[11px] font-semibold text-blue-700 border border-blue-200">
                                            <i class="fa-brands fa-google text-[10px]"></i> Google
                                        </span>
                                    </c:if>
                                </div>
                                <div class="text-xs text-gray-500 mt-0.5">
                                    <c:out value="${c.email}"/> · <c:out value="${not empty c.phoneNumber ? c.phoneNumber : 'Chưa có SĐT'}"/>
                                </div>
                            </td>

                            <!-- Hồ sơ pháp lý (CCCD & GPLX) -->
                            <td class="px-5 py-4">
                                <div class="space-y-1">
                                    <c:choose>
                                        <c:when test="${c.kycVerified}">
                                            <div class="inline-flex items-center gap-1.5 rounded-md bg-indigo-50 px-2.5 py-1 text-xs font-semibold text-indigo-700 border border-indigo-200">
                                                <i class="fa-regular fa-id-card"></i>
                                                <span>CCCD: <c:out value="${c.citizenId}"/></span>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="inline-flex items-center gap-1 rounded-md bg-amber-50 px-2.5 py-1 text-xs font-medium text-amber-700 border border-amber-200">
                                                <i class="fa-solid fa-circle-exclamation"></i> Chưa cập nhật CCCD
                                            </span>
                                        </c:otherwise>
                                    </c:choose>

                                    <c:if test="${not empty c.driverLicenseNumber}">
                                        <div class="text-xs text-gray-600">
                                            <i class="fa-solid fa-car-rear text-gray-400 mr-1"></i>GPLX: <strong><c:out value="${c.driverLicenseNumber}"/></strong>
                                        </div>
                                    </c:if>
                                    <c:if test="${not empty c.citizenIdImageUrl || not empty c.licenseImageUrl}">
                                        <div class="text-[11px] text-emerald-600 font-medium">
                                            <i class="fa-solid fa-camera-retro mr-1"></i>Đã lưu ảnh chứng từ bàn giao
                                        </div>
                                    </c:if>
                                </div>
                            </td>

                            <!-- Lịch sử thuê xe & Uy tín -->
                            <td class="px-5 py-4">
                                <div class="space-y-1">
                                    <div class="flex items-center gap-2 flex-wrap">
                                        <span class="font-semibold text-gray-900">${c.totalBookings} chuyến</span>
                                        <span class="text-xs text-gray-500">
                                            (${c.completedBookings} hoàn tất<c:if test="${c.activeBookings > 0}">, <strong class="text-blue-600">${c.activeBookings} đang thuê</strong></c:if><c:if test="${c.cancelledBookings > 0}">, ${c.cancelledBookings} hủy</c:if>)
                                        </span>
                                    </div>
                                    <div class="text-xs text-gray-600">
                                        Tổng chi tiêu:
                                        <strong class="text-emerald-700">
                                            <fmt:formatNumber value="${c.totalSpent}" type="number" groupingUsed="true"/>đ
                                        </strong>
                                    </div>
                                    <c:if test="${c.incidentCount > 0}">
                                        <div class="inline-flex items-center gap-1 rounded bg-red-50 px-2 py-0.5 text-[11px] font-semibold text-red-700 border border-red-200">
                                            <i class="fa-solid fa-car-burst"></i> ${c.incidentCount} biên bản sự cố / hư hại
                                        </div>
                                    </c:if>
                                </div>
                            </td>

                            <!-- Trạng thái -->
                            <td class="px-5 py-4">
                                <c:choose>
                                    <c:when test="${c.accountStatus == 'Active'}">
                                        <span class="rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700">Hoạt động</span>
                                    </c:when>
                                    <c:when test="${c.accountStatus == 'Locked'}">
                                        <span class="rounded-full bg-red-50 px-2.5 py-1 text-xs font-semibold text-red-700">Đã khóa</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="rounded-full bg-gray-100 px-2.5 py-1 text-xs font-semibold text-gray-600"><c:out value="${c.accountStatus}"/></span>
                                    </c:otherwise>
                                </c:choose>
                            </td>

                            <!-- Ngày đăng ký -->
                            <td class="px-5 py-4 text-gray-500">
                                <fmt:formatDate value="${c.createdAt}" pattern="dd/MM/yyyy"/>
                            </td>

                            <!-- Thao tác -->
                            <td class="px-5 py-4 text-right">
                                <!-- Form Khóa / Mở khóa -->
                                <form method="post" action="${customersUrl}" class="inline">
                                    <input type="hidden" name="csrf" value="${csrf}">
                                    <input type="hidden" name="action" value="status">
                                    <input type="hidden" name="userId" value="${c.userId}">
                                    <input type="hidden" name="f_q" value="<c:out value='${q}'/>">
                                    <input type="hidden" name="f_status" value="<c:out value='${status}'/>">
                                    <input type="hidden" name="f_kyc" value="<c:out value='${kyc}'/>">
                                    <c:choose>
                                        <c:when test="${c.accountStatus == 'Active'}">
                                            <input type="hidden" name="accountStatus" value="Locked">
                                            <button type="submit"
                                                    onclick="return confirm('Xác nhận KHÓA tài khoản khách hàng này? Khách hàng sẽ không thể đăng nhập và đặt xe mới.')"
                                                    class="rounded-md bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-100 transition">
                                                <i class="fa-solid fa-lock mr-1"></i>Khóa
                                            </button>
                                        </c:when>
                                        <c:otherwise>
                                            <input type="hidden" name="accountStatus" value="Active">
                                            <button type="submit"
                                                    onclick="return confirm('Xác nhận MỞ KHÓA tài khoản khách hàng này?')"
                                                    class="rounded-md bg-emerald-50 px-3 py-1.5 text-xs font-semibold text-emerald-700 hover:bg-emerald-100 transition">
                                                <i class="fa-solid fa-lock-open mr-1"></i>Mở khóa
                                            </button>
                                        </c:otherwise>
                                    </c:choose>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty customers}">
                        <tr>
                            <td colspan="7" class="px-5 py-10 text-center text-gray-500">
                                Không có tài khoản khách hàng nào phù hợp với bộ lọc.
                            </td>
                        </tr>
                    </c:if>
                    </tbody>
                </table>
            </div>

            <div class="px-5 py-4 border-t border-gray-100 flex items-center justify-between text-xs text-gray-500 bg-gray-50/50 rounded-b-xl">
                <span>Hiển thị tất cả <strong>${fn:length(customers)}</strong> tài khoản khách hàng (Customer)</span>
                <span>Phân hệ Quản trị Khách hàng &amp; Hồ sơ KYC</span>
            </div>
        </section>
    </div>
</main>
</body>
</html>
