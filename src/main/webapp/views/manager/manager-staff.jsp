<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tài khoản Staff - Manager Portal</title>
    <meta name="description" content="Quản lý tài khoản nhân viên bàn giao xe và phân ca làm việc.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .page-head { display:flex; justify-content:space-between; align-items:flex-end; gap:16px; margin-bottom:24px; }
        .page-head h1 { font-size:24px; margin-bottom:6px; }
        .page-head p { color:var(--text-muted); }
        .stats { display:grid; grid-template-columns:repeat(3, 1fr); gap:16px; margin-bottom:24px; }
        .stat { background:#fff; border:1px solid var(--border); border-radius:12px; padding:18px 20px; display:flex; align-items:center; gap:14px; box-shadow:var(--shadow-sm); }
        .stat i { width:44px; height:44px; border-radius:12px; display:flex; align-items:center; justify-content:center; font-size:18px; }
        .stat strong { font-size:24px; display:block; }
        .stat span { color:var(--text-muted); font-size:13px; }
        .filters { display:flex; gap:10px; margin-bottom:16px; }
        .filters .form-control { max-width:320px; }
        .filters select.form-control { max-width:180px; }
        .actions { display:flex; gap:6px; justify-content:flex-end; flex-wrap:wrap; }
        .actions form { display:inline; }
        .btn-danger-soft { background:#fef2f2; color:#b91c1c; border:1px solid #fecaca; }
        .btn-success-soft { background:#ecfdf5; color:#047857; border:1px solid #a7f3d0; }
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
        .form-grid label, .modal-dialog label.field { display:block; font-size:13px; font-weight:600; margin-bottom:6px; }
        .form-grid .full { grid-column:1 / -1; }
        .hint { color:var(--text-muted); font-size:12px; margin-top:4px; }
        .modal-footer { display:flex; justify-content:flex-end; gap:10px; margin-top:20px; }
        .empty { text-align:center; padding:48px; color:var(--text-muted); }

        /* Form validation & input styling */
        .form-group { position: relative; }
        .form-control.is-invalid {
            border-color: #ef4444 !important;
            background-color: #fef2f2 !important;
            box-shadow: 0 0 0 1px #ef4444 !important;
        }
        .form-control.is-valid {
            border-color: #10b981 !important;
        }
        .field-error {
            display: none;
            color: #dc2626;
            font-size: 12px;
            font-weight: 500;
            margin-top: 5px;
            align-items: center;
            gap: 5px;
        }
        .field-error.show {
            display: flex;
        }
        .password-input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .password-input-wrap input {
            padding-right: 40px;
        }
        .password-toggle-btn {
            position: absolute;
            right: 10px;
            background: none;
            border: none;
            color: #64748b;
            cursor: pointer;
            padding: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            transition: color 0.15s ease;
        }
        .password-toggle-btn:hover {
            color: #0f172a;
        }

        /* Badges & Shift selector */
        .shift-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 5px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }
        .shift-morning {
            background: #fef3c7;
            color: #92400e;
            border: 1px solid #fde68a;
        }
        .shift-evening {
            background: #e0e7ff;
            color: #3730a3;
            border: 1px solid #c7d2fe;
        }
        .shift-night {
            background: #0f172a;
            color: #38bdf8;
            border: 1px solid #1e293b;
        }
        .shift-options-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 12px;
        }
        .shift-option {
            cursor: pointer;
            margin: 0;
            user-select: none;
        }
        .shift-option input[type="radio"] {
            display: none;
        }
        .shift-card {
            border: 1.5px solid var(--border);
            border-radius: 10px;
            padding: 12px 14px;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: all 0.2s ease;
            background: #fff;
            height: 100%;
        }
        .shift-card strong {
            display: block;
            font-size: 14px;
            margin-bottom: 2px;
            color: var(--text-main);
        }
        .shift-option input[type="radio"]:checked + .shift-card {
            border-color: #2563eb;
            background: #eff6ff;
            box-shadow: 0 0 0 1px #2563eb;
        }

        @media (max-width: 900px) {
            .stats { grid-template-columns:1fr; }
            .form-grid { grid-template-columns:1fr; }
            .shift-options-grid { grid-template-columns:1fr; }
        }
    </style>
</head>
<body>
<div class="app-container">
    <c:set var="managerPage" value="staff"/>
    <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

    <main class="main-content">
        <header class="topbar">
            <div class="page-title" style="margin:0; font-size:18px;">Tài khoản Staff</div>
            <div class="user-info">
                <span><c:out value="${sessionScope.fullName}"/></span>
                <div class="avatar"><c:out value="${fn:substring(sessionScope.fullName, 0, 1)}"/></div>
            </div>
        </header>

        <div class="content-area">
            <div class="page-head">
                <div>
                    <h1>Quản lý nhân viên bàn giao xe</h1>
                    <p>Tạo tài khoản, phân ca làm việc (Ca sáng / Ca tối / Ca đêm) và bật/tắt hoạt động cho Staff.</p>
                </div>
                <button id="btn-open-create" type="button" class="btn btn-primary" onclick="openCreateModal()">
                    <i class="fa-solid fa-user-plus"></i> Thêm Staff
                </button>
            </div>

            <c:if test="${not empty notice}">
                <div class="alert-box alert-success" role="status"><i class="fa-solid fa-circle-check"></i><c:out value="${notice}"/></div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert-box alert-danger" role="alert"><i class="fa-solid fa-circle-exclamation"></i><c:out value="${error}"/></div>
            </c:if>

            <div class="stats">
                <div class="stat"><i class="fa-solid fa-users" style="background:#f4f4f5;"></i>
                    <div><strong>${fn:length(staffList)}</strong><span>Staff trong danh sách</span></div></div>
                <div class="stat"><i class="fa-solid fa-user-check" style="background:#ecfdf5;color:#059669;"></i>
                    <div><strong>${empty statusCounts['Active'] ? 0 : statusCounts['Active']}</strong><span>Đang hoạt động</span></div></div>
                <div class="stat"><i class="fa-solid fa-user-lock" style="background:#fef2f2;color:#dc2626;"></i>
                    <div><strong>${empty statusCounts['Locked'] ? 0 : statusCounts['Locked']}</strong><span>Đang bị khóa</span></div></div>
            </div>

            <div class="card" style="padding:20px;">
                <form class="filters" method="get" action="${pageContext.request.contextPath}/manager/staff">
                    <input id="filter-q" class="form-control" type="search" name="q" value="<c:out value='${q}'/>" placeholder="Tìm theo tên, email, SĐT">
                    <select id="filter-status" class="form-control" name="status">
                        <option value="">Tất cả trạng thái</option>
                        <option value="Active" ${status == 'Active' ? 'selected' : ''}>Đang hoạt động</option>
                        <option value="Locked" ${status == 'Locked' ? 'selected' : ''}>Đã khóa</option>
                        <option value="Inactive" ${status == 'Inactive' ? 'selected' : ''}>Ngưng</option>
                    </select>
                    <button id="btn-filter" class="btn btn-outline" type="submit"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
                </form>

                <c:choose>
                    <c:when test="${empty staffList}">
                        <div class="empty"><i class="fa-solid fa-user-slash" style="font-size:28px;"></i><p style="margin-top:10px;">Không có nhân viên phù hợp.</p></div>
                    </c:when>
                    <c:otherwise>
                        <table>
                            <thead>
                            <tr><th>Nhân viên</th><th>Liên hệ</th><th>Ca làm việc</th><th>Trạng thái</th><th style="text-align:right;">Thao tác</th></tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${staffList}" var="s">
                                <tr>
                                    <td><strong><c:out value="${s.fullName}"/></strong><div class="hint">Tạo ngày <fmt:formatDate value="${s.createdAt}" pattern="dd/MM/yyyy"/></div></td>
                                    <td><c:out value="${s.email}"/><div class="hint"><c:out value="${s.phoneNumber}"/></div></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.workShift == 'Ca đêm'}">
                                                <span class="shift-badge shift-night">
                                                    <i class="fa-solid fa-moon"></i> Ca đêm (23:00 - 07:00)
                                                </span>
                                            </c:when>
                                            <c:when test="${s.workShift == 'Ca tối'}">
                                                <span class="shift-badge shift-evening">
                                                    <i class="fa-solid fa-cloud-moon"></i> Ca tối (15:00 - 23:00)
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="shift-badge shift-morning">
                                                    <i class="fa-solid fa-sun"></i> Ca sáng (07:00 - 15:00)
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.accountStatus == 'Active'}"><span class="badge badge-success">Hoạt động</span></c:when>
                                            <c:when test="${s.accountStatus == 'Locked'}"><span class="badge badge-danger">Đã khóa</span></c:when>
                                            <c:otherwise><span class="badge badge-warning">Ngưng</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="actions">
                                            <button id="shift-${s.userId}" type="button" class="btn btn-outline btn-sm"
                                                    data-id="${s.userId}" data-name="<c:out value='${s.fullName}'/>"
                                                    data-shift="<c:out value='${s.workShift}'/>"
                                                    onclick="openShiftModal(this)">
                                                <i class="fa-solid fa-clock-rotate-left"></i> Đổi ca
                                            </button>
                                            <form method="post" action="${pageContext.request.contextPath}/manager/staff">
                                                <input type="hidden" name="csrf" value="${csrf}">
                                                <input type="hidden" name="action" value="reset">
                                                <input type="hidden" name="userId" value="${s.userId}">
                                                <input type="hidden" name="f_q" value="<c:out value='${q}'/>"><input type="hidden" name="f_status" value="${status}">
                                                <button id="reset-${s.userId}" type="submit" class="btn btn-outline btn-sm"
                                                        onclick="return confirm('Đặt lại mật khẩu cho nhân viên này? Mật khẩu cũ sẽ không dùng được nữa.')">
                                                    <i class="fa-solid fa-key"></i> Đặt lại MK
                                                </button>
                                            </form>
                                            <c:if test="${s.accountStatus == 'Active' || s.accountStatus == 'Locked'}">
                                                <form method="post" action="${pageContext.request.contextPath}/manager/staff">
                                                    <input type="hidden" name="csrf" value="${csrf}">
                                                    <input type="hidden" name="action" value="status">
                                                    <input type="hidden" name="userId" value="${s.userId}">
                                                    <input type="hidden" name="f_q" value="<c:out value='${q}'/>"><input type="hidden" name="f_status" value="${status}">
                                                    <c:choose>
                                                        <c:when test="${s.accountStatus == 'Active'}">
                                                            <input type="hidden" name="accountStatus" value="Locked">
                                                            <button id="lock-${s.userId}" type="submit" class="btn btn-sm btn-danger-soft"
                                                                    onclick="return confirm('Khóa tài khoản này? Nhân viên sẽ không thể đăng nhập.')">
                                                                <i class="fa-solid fa-lock"></i> Khóa
                                                            </button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <input type="hidden" name="accountStatus" value="Active">
                                                            <button id="unlock-${s.userId}" type="submit" class="btn btn-sm btn-success-soft">
                                                                <i class="fa-solid fa-lock-open"></i> Mở khóa
                                                            </button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>
</div>

<!-- Modal tạo Staff -->
<div id="createModal" class="modal-overlay" onclick="if(event.target===this)closeModal('createModal')">
    <div class="modal-dialog" style="max-width:580px;" role="dialog" aria-labelledby="createTitle">
        <div class="modal-header">
            <h2 id="createTitle" class="modal-title"><i class="fa-solid fa-user-plus"></i> Thêm tài khoản Staff</h2>
            <button type="button" class="modal-close-btn" onclick="closeModal('createModal')">&times;</button>
        </div>
        <form id="createStaffForm" method="post" action="${pageContext.request.contextPath}/manager/staff" novalidate>
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="create">

            <c:if test="${not empty createError}">
                <div class="alert-box alert-danger" style="margin-bottom:16px;">
                    <i class="fa-solid fa-circle-exclamation"></i><span><c:out value="${createError}"/></span>
                </div>
            </c:if>

            <div class="form-grid">
                <div class="full form-group">
                    <label for="new-fullName">Họ tên <span style="color:#ef4444;">*</span></label>
                    <input id="new-fullName" class="form-control" name="fullName" required minlength="2" maxlength="100" 
                           value="<c:out value='${formFullName}'/>" placeholder="Nguyễn Văn A" autocomplete="name">
                    <div id="error-fullName" class="field-error"><i class="fa-solid fa-circle-exclamation"></i><span></span></div>
                </div>

                <div class="form-group">
                    <label for="new-email">Email <span style="color:#ef4444;">*</span></label>
                    <input id="new-email" class="form-control" type="email" name="email" required maxlength="100" 
                           value="<c:out value='${formEmail}'/>" placeholder="staff@carrental.vn" autocomplete="email">
                    <div id="error-email" class="field-error"><i class="fa-solid fa-circle-exclamation"></i><span></span></div>
                </div>

                <div class="form-group">
                    <label for="new-phone">Số điện thoại <span style="color:#ef4444;">*</span></label>
                    <input id="new-phone" class="form-control" name="phone" required maxlength="10" 
                           value="<c:out value='${formPhone}'/>" placeholder="0912345678" autocomplete="tel">
                    <div id="error-phone" class="field-error"><i class="fa-solid fa-circle-exclamation"></i><span></span></div>
                </div>

                <div class="full form-group">
                    <label for="new-password">Mật khẩu ban đầu</label>
                    <div class="password-input-wrap">
                        <input id="new-password" class="form-control" type="password" name="password" maxlength="64" autocomplete="new-password" placeholder="Tùy chọn (từ 8 ký tự, gồm cả chữ và số)">
                        <button type="button" class="password-toggle-btn" onclick="togglePasswordVisibility('new-password', this)" title="Ẩn/hiện mật khẩu">
                            <i class="fa-solid fa-eye"></i>
                        </button>
                    </div>
                    <div id="error-password" class="field-error"><i class="fa-solid fa-circle-exclamation"></i><span></span></div>
                    <div class="hint"><i class="fa-regular fa-lightbulb"></i> Để trống để hệ thống tự sinh mật khẩu tạm (hiển thị một lần sau khi tạo). Nếu tự nhập: tối thiểu 8 ký tự, gồm cả chữ và số.</div>
                </div>

                <div class="full">
                    <label class="field">Ca làm việc</label>
                    <div class="shift-options-grid">
                        <label class="shift-option">
                            <input type="radio" name="workShift" value="Ca sáng" ${empty formWorkShift or formWorkShift == 'Ca sáng' ? 'checked' : ''}>
                            <div class="shift-card">
                                <i class="fa-solid fa-sun" style="color:#d97706; font-size:22px;"></i>
                                <div>
                                    <strong>Ca sáng</strong>
                                    <span class="hint" style="margin:0;">07:00 - 15:00</span>
                                </div>
                            </div>
                        </label>
                        <label class="shift-option">
                            <input type="radio" name="workShift" value="Ca tối" ${formWorkShift == 'Ca tối' ? 'checked' : ''}>
                            <div class="shift-card">
                                <i class="fa-solid fa-cloud-moon" style="color:#4f46e5; font-size:22px;"></i>
                                <div>
                                    <strong>Ca tối</strong>
                                    <span class="hint" style="margin:0;">15:00 - 23:00 (Kiểm kê bãi)</span>
                                </div>
                            </div>
                        </label>
                        <label class="shift-option">
                            <input type="radio" name="workShift" value="Ca đêm" ${formWorkShift == 'Ca đêm' ? 'checked' : ''}>
                            <div class="shift-card">
                                <i class="fa-solid fa-moon" style="color:#0284c7; font-size:22px;"></i>
                                <div>
                                    <strong>Ca đêm</strong>
                                    <span class="hint" style="margin:0;">23:00 - 07:00</span>
                                </div>
                            </div>
                        </label>
                    </div>
                    <div class="hint" style="margin-top:6px;"><i class="fa-solid fa-circle-info"></i> Nhân viên <strong>Ca tối</strong> có nhiệm vụ thực hiện kiểm kê 1 lượt xe trong bãi cuối ngày.</div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('createModal')">Hủy</button>
                <button id="btn-create-staff" type="submit" class="btn btn-primary"><i class="fa-solid fa-check"></i> Tạo tài khoản</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal đổi ca làm việc -->
<div id="shiftModal" class="modal-overlay" onclick="if(event.target===this)closeModal('shiftModal')">
    <div class="modal-dialog" style="max-width:580px;" role="dialog" aria-labelledby="shiftTitle">
        <div class="modal-header">
            <h2 id="shiftTitle" class="modal-title"><i class="fa-solid fa-clock-rotate-left"></i> Đổi ca làm việc</h2>
            <button type="button" class="modal-close-btn" onclick="closeModal('shiftModal')">&times;</button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/manager/staff">
            <input type="hidden" name="csrf" value="${csrf}">
            <input type="hidden" name="action" value="shift">
            <input type="hidden" name="userId" id="shift-userId">
            <input type="hidden" name="f_q" value="<c:out value='${q}'/>"><input type="hidden" name="f_status" value="${status}">
            <p style="margin-bottom:14px; font-size:14px;">Nhân viên: <strong id="shift-staffName" style="color:var(--text-main);"></strong></p>
            <label class="field" style="margin-bottom:8px;">Chọn ca làm việc mới:</label>
            <div class="shift-options-grid" style="margin-bottom:12px;">
                <label class="shift-option">
                    <input type="radio" name="workShift" id="shift-opt-morning" value="Ca sáng">
                    <div class="shift-card">
                        <i class="fa-solid fa-sun" style="color:#d97706; font-size:22px;"></i>
                        <div>
                            <strong>Ca sáng</strong>
                            <div class="hint" style="margin:0;">07:00 - 15:00</div>
                        </div>
                    </div>
                </label>
                <label class="shift-option">
                    <input type="radio" name="workShift" id="shift-opt-evening" value="Ca tối">
                    <div class="shift-card">
                        <i class="fa-solid fa-cloud-moon" style="color:#4f46e5; font-size:22px;"></i>
                        <div>
                            <strong>Ca tối</strong>
                            <div class="hint" style="margin:0;">15:00 - 23:00</div>
                        </div>
                    </div>
                </label>
                <label class="shift-option">
                    <input type="radio" name="workShift" id="shift-opt-night" value="Ca đêm">
                    <div class="shift-card">
                        <i class="fa-solid fa-moon" style="color:#0284c7; font-size:22px;"></i>
                        <div>
                            <strong>Ca đêm</strong>
                            <div class="hint" style="margin:0;">23:00 - 07:00</div>
                        </div>
                    </div>
                </label>
            </div>
            <div class="hint" style="line-height:1.5;"><i class="fa-solid fa-circle-info"></i> <strong>Quy định ca trực:</strong> Nhân viên phân công <strong>Ca tối</strong> có nhiệm vụ bắt buộc đi kiểm tra & ghi nhận biên bản kiểm kê 1 lượt toàn bộ xe trong bãi cuối ngày.</div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('shiftModal')">Hủy</button>
                <button id="btn-save-shift" type="submit" class="btn btn-primary"><i class="fa-solid fa-floppy-disk"></i> Lưu thay đổi ca</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openModal(id) { document.getElementById(id).style.display = 'flex'; }
    function closeModal(id) { document.getElementById(id).style.display = 'none'; }

    function openCreateModal() {
        openModal('createModal');
    }

    function showError(inputEl, errorEl, message) {
        inputEl.classList.add('is-invalid');
        inputEl.classList.remove('is-valid');
        errorEl.querySelector('span').textContent = message;
        errorEl.classList.add('show');
    }

    function clearError(inputEl, errorEl) {
        inputEl.classList.remove('is-invalid');
        inputEl.classList.add('is-valid');
        errorEl.querySelector('span').textContent = '';
        errorEl.classList.remove('show');
    }

    function resetFieldValidation(inputEl, errorEl) {
        inputEl.classList.remove('is-invalid', 'is-valid');
        errorEl.querySelector('span').textContent = '';
        errorEl.classList.remove('show');
    }

    function validateFullName() {
        var el = document.getElementById('new-fullName');
        var err = document.getElementById('error-fullName');
        var val = (el.value || '').trim();
        if (!val) {
            showError(el, err, 'Vui lòng nhập họ và tên nhân viên.');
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
        var createForm = document.getElementById('createStaffForm');
        if (createForm) {
            var nameInput = document.getElementById('new-fullName');
            var emailInput = document.getElementById('new-email');
            var phoneInput = document.getElementById('new-phone');
            var passInput = document.getElementById('new-password');

            nameInput.addEventListener('blur', validateFullName);
            nameInput.addEventListener('input', function () {
                if (this.classList.contains('is-invalid')) validateFullName();
            });

            emailInput.addEventListener('blur', validateEmail);
            emailInput.addEventListener('input', function () {
                if (this.classList.contains('is-invalid')) validateEmail();
            });

            phoneInput.addEventListener('blur', validatePhone);
            phoneInput.addEventListener('input', function () {
                this.value = this.value.replace(/\D/g, '').substring(0, 10);
                if (this.classList.contains('is-invalid')) validatePhone();
            });

            passInput.addEventListener('blur', validatePassword);
            passInput.addEventListener('input', function () {
                if (this.classList.contains('is-invalid')) validatePassword();
            });

            createForm.addEventListener('submit', function (e) {
                var vName = validateFullName();
                var vEmail = validateEmail();
                var vPhone = validatePhone();
                var vPass = validatePassword();

                if (!vName || !vEmail || !vPhone || !vPass) {
                    e.preventDefault();
                    if (!vName) nameInput.focus();
                    else if (!vEmail) emailInput.focus();
                    else if (!vPhone) phoneInput.focus();
                    else if (!vPass) passInput.focus();
                    return false;
                }
            });
        }
    });

    function openShiftModal(btn) {
        var shift = btn.getAttribute('data-shift') || 'Ca sáng';
        document.getElementById('shift-userId').value = btn.getAttribute('data-id');
        document.getElementById('shift-staffName').textContent = btn.getAttribute('data-name');
        if (shift === 'Ca đêm') {
            document.getElementById('shift-opt-night').checked = true;
        } else if (shift === 'Ca tối') {
            document.getElementById('shift-opt-evening').checked = true;
        } else {
            document.getElementById('shift-opt-morning').checked = true;
        }
        openModal('shiftModal');
    }

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') { closeModal('createModal'); closeModal('shiftModal'); }
    });

    document.addEventListener('DOMContentLoaded', function () {
        if (document.body.dataset.openCreate === 'true') openModal('createModal');
    });
</script>
<c:if test="${not empty createError}">
<script>document.body.dataset.openCreate = 'true';</script>
</c:if>
</body>
</html>
