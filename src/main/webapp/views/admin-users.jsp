<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%
    // Bảo đảm luôn tải đầy đủ toàn bộ nhân sự (Manager & Staff) trong 1 bảng duy nhất
    java.util.List<com.swp391.acrs.model.User> _uList = (java.util.List<com.swp391.acrs.model.User>) request.getAttribute("users");
    boolean _needsDirectLoad = false;
    if (_uList == null || _uList.isEmpty()) {
        _needsDirectLoad = true;
    } else {
        for (com.swp391.acrs.model.User _chk : _uList) {
            if (_chk.getRoleId() != 2 && _chk.getRoleId() != 3) {
                _needsDirectLoad = true;
                break;
            }
        }
    }

    if (_needsDirectLoad) {
        try {
            com.swp391.acrs.dao.AdminUserDAO _dao = new com.swp391.acrs.dao.AdminUserDAO();
            String _filterQ = request.getParameter("q");
            String _filterRoleStr = request.getParameter("role");
            Integer _filterRole = null;
            try {
                if (_filterRoleStr != null && !_filterRoleStr.isBlank()) {
                    int _parsedR = Integer.parseInt(_filterRoleStr.trim());
                    if (_parsedR == 2 || _parsedR == 3) _filterRole = _parsedR;
                }
            } catch (Exception ignored) {}
            String _filterStatus = request.getParameter("status");

            com.swp391.acrs.dao.AdminUserDAO.Page _pg = _dao.search(_filterQ, _filterRole, _filterStatus, 1);
            java.util.List<com.swp391.acrs.model.User> _cleanUsers = new java.util.ArrayList<>();
            for (com.swp391.acrs.model.User _uRow : _pg.rows()) {
                if (_uRow.getRoleId() == 2 || _uRow.getRoleId() == 3) {
                    _cleanUsers.add(_uRow);
                }
            }
            request.setAttribute("users", _cleanUsers);
            request.setAttribute("totalItems", _cleanUsers.size());
            request.setAttribute("totalPages", 1);
            request.setAttribute("page", 1);
        } catch (Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Quản lý nhân sự nội bộ (Manager & Staff) và phân công ca làm việc">
    <title>Quản lý Nhân sự (Manager &amp; Staff) - Admin Portal</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .field-error {
            color: #dc2626;
            font-size: 12px;
            margin-top: 4px;
            display: none;
            line-height: 1.3;
        }
        .field-error.show {
            display: block;
        }
        .form-control-input.is-invalid {
            border-color: #dc2626 !important;
            background-color: #fef2f2 !important;
        }
        .form-control-input.is-valid {
            border-color: #16a34a !important;
        }
        .password-input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .password-input-wrap input {
            padding-right: 40px !important;
        }
        .password-toggle-btn {
            position: absolute;
            right: 10px;
            background: none;
            border: none;
            color: #64748b;
            cursor: pointer;
            padding: 4px 6px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .password-toggle-btn:hover {
            color: #1e293b;
        }
        .shift-card-radio {
            border: 1.5px solid #e2e8f0;
            border-radius: 10px;
            padding: 10px 12px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 10px;
            transition: all 0.2s ease;
            background: #fff;
        }
        .shift-card-radio:hover {
            border-color: #cbd5e1;
            background-color: #f8fafc;
        }
        .shift-radio-input:checked + .shift-card-radio {
            border-color: #2563eb;
            background-color: #eff6ff;
            box-shadow: 0 0 0 1px #2563eb;
        }
    </style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">
<c:set var="adminPage" value="users"/>
<%@ include file="admin-sidebar.jspf" %>

<c:url var="usersUrl" value="/admin/users"/>

<%-- Tính toán thống kê nhân sự chính xác theo danh sách hiển thị --%>
<c:set var="mgrTotal" value="0"/>
<c:set var="staffTotal" value="0"/>
<c:set var="morningTotal" value="0"/>
<c:set var="otherShiftTotal" value="0"/>
<c:forEach var="u" items="${users}">
    <c:if test="${u.roleId == 2}">
        <c:set var="mgrTotal" value="${mgrTotal + 1}"/>
    </c:if>
    <c:if test="${u.roleId == 3}">
        <c:set var="staffTotal" value="${staffTotal + 1}"/>
    </c:if>
    <c:if test="${u.roleId == 2 || u.roleId == 3}">
        <c:choose>
            <c:when test="${u.workShift == 'Ca tối' || u.workShift == 'Ca đêm'}">
                <c:set var="otherShiftTotal" value="${otherShiftTotal + 1}"/>
            </c:when>
            <c:otherwise>
                <c:set var="morningTotal" value="${morningTotal + 1}"/>
            </c:otherwise>
        </c:choose>
    </c:if>
</c:forEach>

<main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
    <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
        <div>
            <h1 class="text-xl font-bold text-gray-900">Quản lý Nhân sự (Manager &amp; Staff)</h1>
            <p class="text-xs text-gray-500">Danh sách nhân viên (Staff) &amp; quản lý (Manager) trực thuộc hệ thống</p>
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
               class="inline-flex items-center gap-2 rounded-lg bg-white px-4 py-2 text-sm font-bold text-slate-900 shadow-sm">
                <i class="fa-solid fa-users-gear text-indigo-600"></i>
                1. Quản lý Tài khoản Nội bộ (Manager &amp; Staff)
            </a>
            <a href="${pageContext.request.contextPath}/admin/customers"
               class="inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold text-gray-600 hover:text-gray-900 hover:bg-white/60 transition">
                <i class="fa-solid fa-address-card text-emerald-600"></i>
                2. Quản lý Tài khoản Khách hàng (Customer)
            </a>
        </div>

        <!-- Thống kê nhân sự nội bộ (Manager & Staff) -->
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
            <!-- Manager Card -->
            <a href="${usersUrl}?role=2" class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4 hover:shadow-md hover:-translate-y-0.5 transition">
                <div class="w-12 h-12 rounded-xl bg-indigo-50 text-indigo-600 flex items-center justify-center text-xl"><i class="fa-solid fa-user-tie"></i></div>
                <div>
                    <div class="text-2xl font-extrabold">${empty roleCounts['Manager'] ? mgrTotal : roleCounts['Manager']}</div>
                    <div class="text-sm text-gray-500 font-medium">Manager (Quản lý)</div>
                </div>
            </a>
            <!-- Staff Card -->
            <a href="${usersUrl}?role=3" class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4 hover:shadow-md hover:-translate-y-0.5 transition">
                <div class="w-12 h-12 rounded-xl bg-amber-50 text-amber-600 flex items-center justify-center text-xl"><i class="fa-solid fa-id-badge"></i></div>
                <div>
                    <div class="text-2xl font-extrabold">${empty roleCounts['Staff'] ? staffTotal : roleCounts['Staff']}</div>
                    <div class="text-sm text-gray-500 font-medium">Staff (Nhân viên)</div>
                </div>
            </a>
            <!-- Ca sáng Card -->
            <div class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4">
                <div class="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center text-xl"><i class="fa-regular fa-sun"></i></div>
                <div>
                    <div class="text-2xl font-extrabold">${(empty shiftCounts || empty shiftCounts['Ca sáng'] || shiftCounts['Ca sáng'] == 0) ? morningTotal : shiftCounts['Ca sáng']}</div>
                    <div class="text-sm text-gray-500 font-medium">Ca sáng (06h - 14h)</div>
                </div>
            </div>
            <!-- Ca tối & Ca đêm Card -->
            <div class="bg-white rounded-xl border border-gray-200 p-5 shadow-sm flex items-center gap-4">
                <div class="w-12 h-12 rounded-xl bg-purple-50 text-purple-600 flex items-center justify-center text-xl"><i class="fa-solid fa-cloud-moon"></i></div>
                <div>
                    <div class="text-2xl font-extrabold">${(empty shiftCounts) ? otherShiftTotal : ((empty shiftCounts['Ca tối'] ? 0 : shiftCounts['Ca tối']) + (empty shiftCounts['Ca đêm'] ? 0 : shiftCounts['Ca đêm']))}</div>
                    <div class="text-sm text-gray-500 font-medium">Ca tối &amp; Ca đêm</div>
                </div>
            </div>
        </div>

        <!-- Bộ lọc + danh sách nhân viên & quản lý (HIỂN THỊ MỘT BẢNG DUY NHẤT) -->
        <section class="bg-white rounded-xl border border-gray-200 shadow-sm">
            <div class="p-5 border-b border-gray-100 flex flex-wrap items-center justify-between gap-4">
                <form id="user-filter-form" method="get" action="${usersUrl}" class="flex flex-wrap items-center gap-3">
                    <input id="filter-q" type="search" name="q" value="<c:out value='${q}'/>" maxlength="100"
                           placeholder="Tìm theo tên, email, SĐT..."
                           class="w-64 rounded-lg border border-gray-300 px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-slate-400">
                    <select id="filter-role" name="role" class="rounded-lg border border-gray-300 px-3 py-2 text-sm">
                        <option value="">Tất cả (Quản lý &amp; Nhân viên)</option>
                        <option value="2" ${role == 2 ? 'selected' : ''}>Manager (Quản lý)</option>
                        <option value="3" ${role == 3 ? 'selected' : ''}>Staff (Nhân viên)</option>
                    </select>
                    <select id="filter-status" name="status" class="rounded-lg border border-gray-300 px-3 py-2 text-sm">
                        <option value="">Tất cả trạng thái</option>
                        <option value="Active" ${status == 'Active' ? 'selected' : ''}>Đang hoạt động</option>
                        <option value="Locked" ${status == 'Locked' ? 'selected' : ''}>Đã khóa</option>
                    </select>
                    <button id="filter-submit" type="submit" class="rounded-lg bg-slate-800 px-4 py-2 text-sm font-semibold text-white hover:bg-slate-700">
                        <i class="fa-solid fa-filter mr-1"></i> Lọc
                    </button>
                    <a href="${usersUrl}" class="text-sm text-gray-500 hover:text-gray-800">Xóa lọc</a>
                </form>
                <button id="open-create-user" type="button" onclick="toggleModal(true)"
                        class="rounded-lg bg-[#0f172a] px-4 py-2 text-sm font-semibold text-white hover:bg-slate-700 shadow flex items-center gap-2">
                    <i class="fa-solid fa-user-plus"></i> Tạo tài khoản
                </button>
            </div>

            <div class="overflow-x-auto">
                <table class="min-w-full text-sm">
                    <thead class="bg-gray-50 text-left text-xs font-semibold uppercase tracking-wide text-gray-500">
                    <tr>
                        <th class="px-5 py-3">ID</th>
                        <th class="px-5 py-3">Họ tên / Liên hệ</th>
                        <th class="px-5 py-3">Vai trò &amp; Ca làm việc</th>
                        <th class="px-5 py-3">Trạng thái</th>
                        <th class="px-5 py-3">Ngày tạo</th>
                        <th class="px-5 py-3 text-right">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-100">
                    <c:set var="renderedStaffOrManagerCount" value="0"/>
                    <c:forEach var="u" items="${users}">
                        <%-- CHỈ HIỂN THỊ TÀI KHOẢN CỦA QUẢN LÝ (RoleId=2) VÀ NHÂN VIÊN (RoleId=3) --%>
                        <c:if test="${u.roleId == 2 || u.roleId == 3}">
                            <c:set var="renderedStaffOrManagerCount" value="${renderedStaffOrManagerCount + 1}"/>
                            <c:set var="isSelf" value="${u.userId == sessionScope.user.userId}"/>
                            <tr class="hover:bg-gray-50">
                                <td class="px-5 py-4 font-mono text-gray-500">#${u.userId}</td>
                                <td class="px-5 py-4">
                                    <div class="font-semibold text-gray-900">
                                        <c:out value="${u.fullName}"/>
                                        <c:if test="${isSelf}"><span class="ml-1 rounded bg-slate-100 px-1.5 py-0.5 text-[11px] text-slate-600">Bạn</span></c:if>
                                    </div>
                                    <div class="text-xs text-gray-500"><c:out value="${u.email}"/> · <c:out value="${u.phoneNumber}"/></div>
                                </td>
                                <td class="px-5 py-4">
                                    <div class="space-y-2">
                                        <!-- Hiển thị vai trò rõ ràng dạng badge -->
                                        <div class="flex items-center gap-2">
                                            <span class="inline-flex items-center px-2.5 py-1 rounded-md text-xs font-bold ${u.roleId == 2 ? 'bg-indigo-50 text-indigo-700 border border-indigo-200' : 'bg-amber-50 text-amber-700 border border-amber-200'}">
                                                <i class="fa-solid ${u.roleId == 2 ? 'fa-user-tie' : 'fa-id-badge'} mr-1.5"></i>
                                                <c:out value="${u.roleId == 2 ? 'Manager (Quản lý)' : 'Staff (Nhân viên)'}"/>
                                            </span>
                                            <c:if test="${not isSelf}">
                                                <form method="post" action="${usersUrl}" class="inline-flex items-center">
                                                    <input type="hidden" name="csrf" value="${csrf}">
                                                    <input type="hidden" name="action" value="role">
                                                    <input type="hidden" name="userId" value="${u.userId}">
                                                    <input type="hidden" name="roleId" value="${u.roleId == 2 ? 3 : 2}">
                                                    <input type="hidden" name="f_q" value="<c:out value='${q}'/>"><input type="hidden" name="f_role" value="${role}">
                                                    <input type="hidden" name="f_status" value="${status}">
                                                    <button type="submit"
                                                            data-confirm="Chuyển đổi vai trò sang ${u.roleId == 2 ? 'Staff (Nhân viên)' : 'Manager (Quản lý)'}?"
                                                            onclick="return confirm(this.dataset.confirm)"
                                                            class="rounded border border-gray-200 bg-white px-2 py-0.5 text-[11px] text-gray-600 hover:bg-gray-100 font-medium transition">
                                                        <i class="fa-solid fa-arrows-rotate mr-1 text-[10px]"></i>Đổi sang ${u.roleId == 2 ? 'Staff' : 'Manager'}
                                                    </button>
                                                </form>
                                            </c:if>
                                        </div>

                                        <!-- Ca làm việc -->
                                        <div class="flex items-center gap-1.5 pt-0.5">
                                            <form method="post" action="${usersUrl}" class="flex items-center gap-1.5">
                                                <input type="hidden" name="csrf" value="${csrf}">
                                                <input type="hidden" name="action" value="shift">
                                                <input type="hidden" name="userId" value="${u.userId}">
                                                <input type="hidden" name="f_q" value="<c:out value='${q}'/>"><input type="hidden" name="f_role" value="${role}">
                                                <input type="hidden" name="f_status" value="${status}">
                                                <select name="workShift" class="rounded-md border border-gray-300 px-2 py-1 text-xs bg-slate-50 text-slate-700 font-medium">
                                                    <option value="Ca sáng" ${u.workShift == 'Ca sáng' || empty u.workShift ? 'selected' : ''}>☀️ Ca sáng (06:00 - 14:00)</option>
                                                    <option value="Ca tối" ${u.workShift == 'Ca tối' ? 'selected' : ''}>🌙 Ca tối (14:00 - 22:00)</option>
                                                    <option value="Ca đêm" ${u.workShift == 'Ca đêm' ? 'selected' : ''}>🌌 Ca đêm (22:00 - 06:00)</option>
                                                </select>
                                                <button type="submit" onclick="return confirm('Xác nhận đổi ca làm việc cho tài khoản này?')"
                                                        class="rounded border border-gray-300 px-2 py-1 text-xs hover:bg-gray-100 text-slate-600 font-medium transition">Đổi ca</button>
                                            </form>
                                        </div>
                                    </div>
                                </td>
                                <td class="px-5 py-4">
                                    <c:choose>
                                        <c:when test="${u.accountStatus == 'Active'}"><span class="rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700">Hoạt động</span></c:when>
                                        <c:when test="${u.accountStatus == 'Locked'}"><span class="rounded-full bg-red-50 px-2.5 py-1 text-xs font-semibold text-red-700">Đã khóa</span></c:when>
                                        <c:otherwise><span class="rounded-full bg-gray-100 px-2.5 py-1 text-xs font-semibold text-gray-600">Ngưng</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="px-5 py-4 text-gray-500"><fmt:formatDate value="${u.createdAt}" pattern="dd/MM/yyyy"/></td>
                                <td class="px-5 py-4 text-right">
                                    <c:if test="${not isSelf}">
                                        <form method="post" action="${usersUrl}" class="inline">
                                            <input type="hidden" name="csrf" value="${csrf}">
                                            <input type="hidden" name="action" value="status">
                                            <input type="hidden" name="userId" value="${u.userId}">
                                            <input type="hidden" name="f_q" value="<c:out value='${q}'/>"><input type="hidden" name="f_role" value="${role}">
                                            <input type="hidden" name="f_status" value="${status}">
                                            <c:choose>
                                                <c:when test="${u.accountStatus == 'Active'}">
                                                    <input type="hidden" name="accountStatus" value="Locked">
                                                    <button id="lock-${u.userId}" type="submit" onclick="return confirm('Khóa tài khoản này? Người dùng sẽ không thể đăng nhập.')"
                                                            class="rounded-md bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-100">
                                                        <i class="fa-solid fa-lock mr-1"></i>Khóa
                                                    </button>
                                                </c:when>
                                                <c:otherwise>
                                                    <input type="hidden" name="accountStatus" value="Active">
                                                    <button id="unlock-${u.userId}" type="submit"
                                                            class="rounded-md bg-emerald-50 px-3 py-1.5 text-xs font-semibold text-emerald-700 hover:bg-emerald-100">
                                                        <i class="fa-solid fa-lock-open mr-1"></i>Mở khóa
                                                    </button>
                                                </c:otherwise>
                                            </c:choose>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:if>
                    </c:forEach>
                    <c:if test="${renderedStaffOrManagerCount == 0}">
                        <tr><td colspan="6" class="px-5 py-10 text-center text-gray-500">Không có tài khoản Quản lý hoặc Nhân viên nào phù hợp với bộ lọc.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>

            <!-- CHÂN BẢNG: HIỂN THỊ TOÀN BỘ TRÊN 1 BẢNG DUY NHẤT (KHÔNG CHIA TRANG TRƯỚC / SAU) -->
            <div class="flex items-center justify-between border-t border-gray-100 px-5 py-3 text-sm text-gray-500">
                <span>Tổng cộng: <strong class="text-gray-900 font-semibold">${renderedStaffOrManagerCount}</strong> nhân sự (Manager &amp; Staff)</span>
            </div>
        </section>
    </div>
</main>

<!-- Modal tạo tài khoản mới (Chỉ Manager & Staff) -->
<div id="create-user-modal" class="fixed inset-0 z-50 hidden items-center justify-center bg-black/50 backdrop-blur-sm p-4 overflow-y-auto">
    <div class="w-full max-w-lg rounded-2xl bg-white p-6 sm:p-7 shadow-2xl space-y-4 my-8">
        <div class="flex items-center justify-between border-b border-gray-100 pb-3">
            <div>
                <h2 class="text-lg font-bold text-gray-900">Tạo tài khoản Manager / Staff</h2>
                <p class="text-xs text-gray-500 mt-0.5">Thêm tài khoản Quản lý hoặc Nhân viên và phân công ca làm việc (3 ca).</p>
            </div>
            <button type="button" onclick="toggleModal(false)" class="text-gray-400 hover:text-gray-700 p-1" aria-label="Đóng">
                <i class="fa-solid fa-xmark text-lg"></i>
            </button>
        </div>

        <c:if test="${not empty createError}">
            <div class="rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-700 flex items-start gap-2" role="alert">
                <i class="fa-solid fa-circle-exclamation mt-0.5 shrink-0"></i>
                <div><c:out value="${createError}"/></div>
            </div>
        </c:if>

        <form id="create-user-form" method="post" action="${usersUrl}" class="space-y-4" novalidate>
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="create">

            <!-- Chọn vai trò (Chỉ Manager hoặc Staff) -->
            <div>
                <label for="new-role" class="block text-sm font-semibold text-gray-700 mb-1">
                    Vai trò <span class="text-red-500">*</span>
                </label>
                <select id="new-role" name="roleId" onchange="onRoleChange(this.value)"
                        class="form-control-input w-full rounded-lg border border-gray-300 px-3.5 py-2 text-sm font-medium focus:ring-2 focus:ring-slate-400 focus:outline-none">
                    <option value="2" ${formRoleId == '2' ? 'selected' : ''}>Manager (Quản lý)</option>
                    <option value="3" ${empty formRoleId || formRoleId == '3' ? 'selected' : ''}>Staff (Nhân viên)</option>
                </select>
            </div>

            <!-- Phân chia 3 ca làm việc (áp dụng cho cả Manager và Staff) -->
            <div id="shift-container" class="space-y-2">
                <div class="flex items-center justify-between">
                    <label class="block text-sm font-semibold text-gray-700">
                        Ca làm việc <span class="text-red-500">*</span>
                    </label>
                    <span class="text-xs text-gray-500">Phân theo 3 ca</span>
                </div>

                <!-- Ghi chú rõ ràng cho Quản lý -->
                <div id="manager-shift-hint" class="rounded-lg border border-blue-200 bg-blue-50/80 p-2.5 text-xs text-blue-800 flex items-start gap-2 ${formRoleId == '3' ? 'hidden' : ''}">
                    <i class="fa-solid fa-circle-info text-blue-600 mt-0.5 shrink-0"></i>
                    <div><strong>Lưu ý:</strong> Quản lý (Manager) có các quyền và chức năng quản lý tương tự nhau ở tất cả các ca làm việc.</div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
                    <label class="shift-option block cursor-pointer">
                        <input type="radio" name="workShift" value="Ca sáng" class="shift-radio-input sr-only"
                               ${empty formWorkShift || formWorkShift == 'Ca sáng' ? 'checked' : ''}>
                        <div class="shift-card-radio h-full">
                            <div class="text-base text-amber-500 shrink-0"><i class="fa-regular fa-sun"></i></div>
                            <div>
                                <div class="text-xs font-bold text-gray-900">Ca sáng</div>
                                <div class="text-[11px] text-gray-500">06:00 - 14:00</div>
                            </div>
                        </div>
                    </label>
                    <label class="shift-option block cursor-pointer">
                        <input type="radio" name="workShift" value="Ca tối" class="shift-radio-input sr-only"
                               ${formWorkShift == 'Ca tối' ? 'checked' : ''}>
                        <div class="shift-card-radio h-full">
                            <div class="text-base text-indigo-500 shrink-0"><i class="fa-regular fa-moon"></i></div>
                            <div>
                                <div class="text-xs font-bold text-gray-900">Ca tối</div>
                                <div class="text-[11px] text-gray-500">14:00 - 22:00</div>
                            </div>
                        </div>
                    </label>
                    <label class="shift-option block cursor-pointer">
                        <input type="radio" name="workShift" value="Ca đêm" class="shift-radio-input sr-only"
                               ${formWorkShift == 'Ca đêm' ? 'checked' : ''}>
                        <div class="shift-card-radio h-full">
                            <div class="text-base text-purple-600 shrink-0"><i class="fa-solid fa-cloud-moon"></i></div>
                            <div>
                                <div class="text-xs font-bold text-gray-900">Ca đêm</div>
                                <div class="text-[11px] text-gray-500">22:00 - 06:00</div>
                            </div>
                        </div>
                    </label>
                </div>
            </div>

            <!-- Họ và tên -->
            <div>
                <label for="new-fullName" class="block text-sm font-semibold text-gray-700 mb-1">
                    Họ và tên <span class="text-red-500">*</span>
                </label>
                <input id="new-fullName" name="fullName" type="text" maxlength="100"
                       placeholder="Ví dụ: Nguyễn Văn Quản Lý"
                       value="<c:out value='${formFullName}'/>"
                       class="form-control-input w-full rounded-lg border border-gray-300 px-3.5 py-2 text-sm focus:ring-2 focus:ring-slate-400 focus:outline-none">
                <div id="error-fullName" class="field-error"></div>
            </div>

            <!-- Email -->
            <div>
                <label for="new-email" class="block text-sm font-semibold text-gray-700 mb-1">
                    Email đăng nhập <span class="text-red-500">*</span>
                </label>
                <input id="new-email" name="email" type="email" maxlength="100"
                       placeholder="Ví dụ: manager@carrental.vn"
                       value="<c:out value='${formEmail}'/>"
                       class="form-control-input w-full rounded-lg border border-gray-300 px-3.5 py-2 text-sm focus:ring-2 focus:ring-slate-400 focus:outline-none">
                <div id="error-email" class="field-error"></div>
            </div>

            <!-- Số điện thoại -->
            <div>
                <label for="new-phone" class="block text-sm font-semibold text-gray-700 mb-1">
                    Số điện thoại <span class="text-red-500">*</span>
                </label>
                <input id="new-phone" name="phone" type="tel" maxlength="10"
                       placeholder="0912345678"
                       value="<c:out value='${formPhone}'/>"
                       class="form-control-input w-full rounded-lg border border-gray-300 px-3.5 py-2 text-sm focus:ring-2 focus:ring-slate-400 focus:outline-none">
                <div id="error-phone" class="field-error"></div>
            </div>

            <!-- Mật khẩu ban đầu -->
            <div>
                <div class="flex items-center justify-between mb-1">
                    <label for="new-password" class="block text-sm font-semibold text-gray-700">Mật khẩu ban đầu</label>
                    <span class="text-xs text-gray-400 font-normal">Tùy chọn (tự sinh ngẫu nhiên nếu để trống)</span>
                </div>
                <div class="password-input-wrap">
                    <input id="new-password" name="password" type="password" minlength="8" maxlength="64"
                           placeholder="Để trống hệ thống sẽ tự sinh mật khẩu an toàn" autocomplete="new-password"
                           class="form-control-input w-full rounded-lg border border-gray-300 px-3.5 py-2 text-sm focus:ring-2 focus:ring-slate-400 focus:outline-none">
                    <button type="button" class="password-toggle-btn" onclick="togglePasswordVisibility('new-password', this)" title="Hiện/ẩn mật khẩu">
                        <i class="fa-regular fa-eye"></i>
                    </button>
                </div>
                <p class="mt-1 text-xs text-gray-500">Nếu nhập: từ 8 đến 64 ký tự, bắt buộc chứa cả chữ và số.</p>
                <div id="error-password" class="field-error"></div>
            </div>

            <!-- Nút bấm thao tác -->
            <div class="flex justify-end gap-3 pt-3 border-t border-gray-100">
                <button type="button" onclick="toggleModal(false)" class="rounded-lg border border-gray-300 px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100 transition">
                    Hủy
                </button>
                <button id="create-user-submit" type="submit" class="rounded-lg bg-[#0f172a] px-5 py-2 text-sm font-semibold text-white hover:bg-slate-700 shadow flex items-center gap-2 transition">
                    <i class="fa-solid fa-user-plus"></i> Tạo tài khoản
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    function toggleModal(show) {
        var m = document.getElementById('create-user-modal');
        if (!m) return;
        m.classList.toggle('hidden', !show);
        m.classList.toggle('flex', show);
        if (show) {
            var roleSelect = document.getElementById('new-role');
            if (roleSelect) onRoleChange(roleSelect.value);
            var nameInput = document.getElementById('new-fullName');
            if (nameInput) setTimeout(function () { nameInput.focus(); }, 100);
        }
    }

    function onRoleChange(roleId) {
        var managerHint = document.getElementById('manager-shift-hint');
        if (managerHint) {
            if (roleId === '2') {
                managerHint.classList.remove('hidden');
            } else {
                managerHint.classList.add('hidden');
            }
        }
    }

    function showError(inputEl, errorEl, message) {
        if (!inputEl || !errorEl) return;
        inputEl.classList.add('is-invalid');
        inputEl.classList.remove('is-valid');
        errorEl.textContent = message;
        errorEl.classList.add('show');
    }

    function clearError(inputEl, errorEl) {
        if (!inputEl || !errorEl) return;
        inputEl.classList.remove('is-invalid');
        inputEl.classList.add('is-valid');
        errorEl.textContent = '';
        errorEl.classList.remove('show');
    }

    function resetFieldValidation(inputEl, errorEl) {
        if (!inputEl || !errorEl) return;
        inputEl.classList.remove('is-invalid');
        inputEl.classList.remove('is-valid');
        errorEl.textContent = '';
        errorEl.classList.remove('show');
    }

    function validateFullName() {
        var el = document.getElementById('new-fullName');
        var err = document.getElementById('error-fullName');
        var val = (el.value || '').trim();
        if (!val) {
            showError(el, err, 'Vui lòng nhập họ và tên.');
            return false;
        }
        if (val.length < 2 || val.length > 100) {
            showError(el, err, 'Họ tên phải từ 2 đến 100 ký tự.');
            return false;
        }
        var namePattern = /^[\p{L}\s'-]+$/u;
        if (!namePattern.test(val)) {
            showError(el, err, 'Họ tên chỉ được chứa chữ cái và khoảng trắng, không chứa số hoặc ký tự đặc biệt.');
            return false;
        }
        clearError(el, err);
        return true;
    }

    function validateEmail() {
        var el = document.getElementById('new-email');
        var err = document.getElementById('error-email');
        var val = (el.value || '').trim();
        if (!val) {
            showError(el, err, 'Vui lòng nhập địa chỉ email.');
            return false;
        }
        var emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
        if (!emailPattern.test(val) || val.length > 100) {
            showError(el, err, 'Email không đúng định dạng (ví dụ: staff@carrental.vn).');
            return false;
        }
        clearError(el, err);
        return true;
    }

    function validatePhone() {
        var el = document.getElementById('new-phone');
        var err = document.getElementById('error-phone');
        var val = (el.value || '').trim();
        if (!val) {
            showError(el, err, 'Vui lòng nhập số điện thoại.');
            return false;
        }
        var phonePattern = /^0\d{9}$/;
        if (!phonePattern.test(val)) {
            showError(el, err, 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.');
            return false;
        }
        clearError(el, err);
        return true;
    }

    function validatePassword() {
        var el = document.getElementById('new-password');
        var err = document.getElementById('error-password');
        var val = el.value || '';
        // Mật khẩu là tùy chọn; để trống hệ thống sẽ tự sinh ngẫu nhiên an toàn
        if (!val || val.trim() === '') {
            resetFieldValidation(el, err);
            return true;
        }
        if (val.length < 8 || val.length > 64) {
            showError(el, err, 'Mật khẩu phải từ 8 đến 64 ký tự.');
            return false;
        }
        var hasLetter = /[a-zA-Z]/.test(val);
        var hasDigit = /\d/.test(val);
        if (!hasLetter || !hasDigit) {
            showError(el, err, 'Mật khẩu phải chứa cả chữ cái và chữ số (ví dụ: Matkhau123).');
            return false;
        }
        clearError(el, err);
        return true;
    }

    function togglePasswordVisibility(inputId, btn) {
        var input = document.getElementById(inputId);
        var icon = btn.querySelector('i');
        if (input.type === 'password') {
            input.type = 'text';
            icon.classList.remove('fa-eye');
            icon.classList.add('fa-eye-slash');
        } else {
            input.type = 'password';
            icon.classList.remove('fa-eye-slash');
            icon.classList.add('fa-eye');
        }
    }

    document.addEventListener('DOMContentLoaded', function () {
        var createForm = document.getElementById('create-user-form');
        if (createForm) {
            var nameInput = document.getElementById('new-fullName');
            var emailInput = document.getElementById('new-email');
            var phoneInput = document.getElementById('new-phone');
            var passInput = document.getElementById('new-password');
            var roleSelect = document.getElementById('new-role');

            if (roleSelect) {
                onRoleChange(roleSelect.value);
            }

            if (nameInput) {
                nameInput.addEventListener('blur', validateFullName);
                nameInput.addEventListener('input', function () {
                    if (this.classList.contains('is-invalid')) validateFullName();
                });
            }

            if (emailInput) {
                emailInput.addEventListener('blur', validateEmail);
                emailInput.addEventListener('input', function () {
                    if (this.classList.contains('is-invalid')) validateEmail();
                });
            }

            if (phoneInput) {
                phoneInput.addEventListener('input', function () {
                    this.value = this.value.replace(/\D/g, '').slice(0, 10);
                    if (this.classList.contains('is-invalid')) validatePhone();
                });
                phoneInput.addEventListener('blur', validatePhone);
            }

            if (passInput) {
                passInput.addEventListener('blur', validatePassword);
                passInput.addEventListener('input', function () {
                    if (this.classList.contains('is-invalid')) validatePassword();
                });
            }

            createForm.addEventListener('submit', function (e) {
                var v1 = validateFullName();
                var v2 = validateEmail();
                var v3 = validatePhone();
                var v4 = validatePassword();

                if (!v1 || !v2 || !v3 || !v4) {
                    e.preventDefault();
                    var firstInvalid = createForm.querySelector('.is-invalid');
                    if (firstInvalid) firstInvalid.focus();
                }
            });
        }

        // Tự động mở lại modal nếu có thông báo lỗi từ server
        <c:if test="${not empty createError}">
            toggleModal(true);
        </c:if>
    });
</script>
</body>
</html>
