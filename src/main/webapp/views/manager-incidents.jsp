<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Phê duyệt sự cố & Thiệt hại - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <c:set var="managerPage" value="incidents"/>
        <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

        <!-- Main Content -->
        <main class="main-content">
            <header class="topbar">
                <div class="page-title" style="margin:0; font-size: 20px;">Hồ sơ Sự cố & Tổn thất Xe (Damage Cases)</div>
                <div class="user-info">
                    <span><c:out value="${sessionScope.user.fullName}" /></span>
                    <div class="user-avatar" style="background:#dc2626;">M</div>
                </div>
            </header>

            <div class="content-wrapper">
                <!-- Alert message -->
                <c:if test="${not empty successMessage}">
                    <div class="alert-box alert-success">
                        <i class="fa-solid fa-circle-check"></i>
                        <span><c:out value="${successMessage}" /></span>
                    </div>
                </c:if>
                <c:if test="${not empty errorMessage}">
                    <div class="alert-box alert-danger">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                        <span><c:out value="${errorMessage}" /></span>
                    </div>
                </c:if>

                <div class="card">
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; flex-wrap: wrap; gap: 14px;">
                        <div>
                            <h2 style="font-size: 20px; margin: 0 0 4px 0;">Danh sách Tổn thất & Sự cố Xe chờ xử lý</h2>
                            <p style="margin: 0; color: var(--text-muted); font-size: 13px;">Quản lý ghi nhận các sự cố phát sinh trong thời gian thuê xe</p>
                        </div>
                        <div style="display: flex; gap: 10px; align-items: center; flex-wrap: wrap;">
                            <!-- Tìm kiếm theo Mã Booking -->
                            <div style="position: relative; width: 280px;">
                                <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 13px;"></i>
                                <input type="text" name="bookingCode" id="incidentSearchInput" 
                                       placeholder="Tìm theo mã Booking..." 
                                       value="<c:out value="${bookingCode}" />"
                                       onkeyup="filterIncidentsLive(this.value)"
                                       style="width: 100%; padding: 8px 32px 8px 34px; border: 1px solid var(--border); border-radius: 6px; font-size: 13px; outline: none; box-sizing: border-box;">
                                <button type="button" id="btnClearIncidentSearch" onclick="clearIncidentSearch()" 
                                        style="position: absolute; right: 10px; top: 50%; transform: translateY(-50%); background: none; border: none; color: #94a3b8; cursor: pointer; display: ${not empty bookingCode ? 'block' : 'none'}; padding: 2px 4px; font-size: 13px;" title="Xóa tìm kiếm">
                                    <i class="fa-solid fa-xmark"></i>
                                </button>
                            </div>

                            <a href="${pageContext.request.contextPath}/manager/incidents?action=list&status=Pending<c:if test='${not empty bookingCode}'>&bookingCode=${bookingCode}</c:if>" class="btn btn-outline btn-sm" style="padding: 8px 14px; border-radius: 6px; text-decoration: none; border: 1px solid var(--border); ${selectedStatus == 'Pending' ? 'background: #f1f5f9; font-weight: 600;' : ''}">
                                <i class="fa-solid fa-clock"></i> Chờ ghi nhận (Pending)
                            </a>
                            <a href="${pageContext.request.contextPath}/manager/incidents?action=list<c:if test='${not empty bookingCode}'>&bookingCode=${bookingCode}</c:if>" class="btn btn-sm" style="background:#111; color:#fff; padding: 8px 14px; border-radius: 6px; text-decoration: none; ${empty selectedStatus ? 'font-weight: 600;' : ''}">
                                Tất cả sự cố
                            </a>
                        </div>
                    </div>

                    <div class="table-responsive">
                        <table style="width: 100%; border-collapse: collapse;">
                            <thead>
                                <tr style="border-bottom: 1px solid var(--border); text-align: left;">
                                    <th style="padding: 12px 14px;">Mã Sự cố</th>
                                    <th style="padding: 12px 14px;">Mã Booking</th>
                                    <th style="padding: 12px 14px;">Loại sự cố</th>
                                    <th style="padding: 12px 14px;">Mô tả sự cố / tổn thất</th>
                                    <th style="padding: 12px 14px;">Trạng thái</th>
                                    <th style="padding: 12px 14px; text-align: right;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty damageCases}">
                                        <c:forEach items="${damageCases}" var="c">
                                            <tr class="incident-row" data-booking-code="${fn:toLowerCase(not empty c.bookingCode ? c.bookingCode : ('BK-#' += c.bookingId))}" style="border-bottom: 1px solid var(--border);">
                                                <td style="padding: 14px;"><strong>#CASE-${c.caseId}</strong></td>
                                                <td style="padding: 14px;">
                                                    <strong style="color: #2563eb; font-family: monospace; font-size: 14px;">
                                                        <c:out value="${not empty c.bookingCode ? c.bookingCode : ('BK-#' += c.bookingId)}" />
                                                    </strong>
                                                    <c:if test="${not empty c.carName}">
                                                        <div style="font-size: 12px; color: #475569; margin-top: 2px;">
                                                            <c:out value="${c.carName}" /> 
                                                            <c:if test="${not empty c.licensePlate}">
                                                                (<c:out value="${c.licensePlate}" />)
                                                            </c:if>
                                                        </div>
                                                    </c:if>
                                                    <c:if test="${c.resolutionType == 'SelfResolved'}">
                                                        <div style="margin-top: 4px;">
                                                            <span class="badge" style="background:#e0f2fe; color:#0369a1; font-size: 11px; padding: 2px 6px;">
                                                                <i class="fa-solid fa-wrench"></i> Khách tự sửa
                                                            </span>
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td style="padding: 14px;">
                                                    <c:choose>
                                                        <c:when test="${c.incidentType == 'Scratch'}"><span class="badge" style="background:#fee2e2; color:#be123c; font-weight:600;">Trầy xước (Scratch)</span></c:when>
                                                        <c:when test="${c.incidentType == 'Collision'}"><span class="badge" style="background:#fee2e2; color:#be123c; font-weight:600;">Va chạm (Collision)</span></c:when>
                                                        <c:when test="${c.incidentType == 'TirePuncture'}"><span class="badge" style="background:#fef3c7; color:#b45309; font-weight:600;">Hư lốp (TirePuncture)</span></c:when>
                                                        <c:when test="${c.incidentType == 'MechanicalBreakdown'}"><span class="badge" style="background:#fef3c7; color:#b45309; font-weight:600;">Hỏng máy (MechanicalBreakdown)</span></c:when>
                                                        <c:when test="${c.incidentType == 'LostKey'}"><span class="badge" style="background:#f1f5f9; color:#475569; font-weight:600;">Mất chìa (LostKey)</span></c:when>
                                                        <c:when test="${c.incidentType == 'Other'}"><span class="badge" style="background:#f1f5f9; color:#475569; font-weight:600;">Khác (Other)</span></c:when>
                                                        <c:otherwise><span style="font-weight: 500;"><c:out value="${c.incidentType}" /></span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="padding: 14px; max-width: 380px;">
                                                    <c:out value="${c.description}" />
                                                </td>
                                                <td style="padding: 14px;">
                                                    <c:choose>
                                                        <c:when test="${c.status == 'Pending'}">
                                                            <span class="badge badge-pending"><i class="fa-solid fa-clock"></i> Chờ ghi nhận</span>
                                                        </c:when>
                                                        <c:when test="${c.status == 'ManagerApproved'}">
                                                            <span class="badge badge-approved"><i class="fa-solid fa-circle-check"></i> Đã ghi nhận</span>
                                                        </c:when>
                                                        <c:when test="${c.status == 'Settled'}">
                                                            <span class="badge badge-settled"><i class="fa-solid fa-receipt"></i> Đã quyết toán</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-rejected"><c:out value="${c.status}" /></span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="padding: 14px; text-align: right;">
                                                    <a href="${pageContext.request.contextPath}/manager/incidents?action=detail&caseId=${c.caseId}" 
                                                       class="btn btn-outline btn-sm" style="padding: 6px 12px; border: 1px solid var(--border); border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 500;">
                                                        <i class="fa-solid fa-clipboard-check"></i> Chi tiết &amp; Ghi nhận
                                                    </a>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr style="border-bottom: 1px solid var(--border);">
                                            <td colspan="7" style="padding: 32px; text-align: center; color: var(--text-muted);">
                                                <i class="fa-solid fa-folder-open" style="font-size: 24px; margin-bottom: 8px; display: block;"></i>
                                                Không có hồ sơ sự cố / tổn thất xe nào trong hệ thống.
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                                <tr id="incidentEmptyLive" style="display: none; border-bottom: 1px solid var(--border);">
                                    <td colspan="7" style="padding: 32px; text-align: center; color: var(--text-muted);">
                                        <i class="fa-solid fa-magnifying-glass" style="font-size: 24px; margin-bottom: 8px; display: block; color: #94a3b8;"></i>
                                        Không tìm thấy sự cố nào với mã booking vừa nhập.
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <script>
    function filterIncidentsLive(query) {
        query = (query || '').trim().toLowerCase();
        var clearBtn = document.getElementById('btnClearIncidentSearch');
        if (clearBtn) {
            clearBtn.style.display = query ? 'block' : 'none';
        }
        var rows = document.querySelectorAll('.incident-row');
        var visible = 0;
        rows.forEach(function(row) {
            var code = (row.getAttribute('data-booking-code') || '').toLowerCase();
            if (!query || code.indexOf(query) !== -1) {
                row.style.display = '';
                visible++;
            } else {
                row.style.display = 'none';
            }
        });
        var emptyEl = document.getElementById('incidentEmptyLive');
        if (emptyEl) {
            emptyEl.style.display = (visible === 0 && rows.length > 0) ? '' : 'none';
        }
    }

    function clearIncidentSearch() {
        var input = document.getElementById('incidentSearchInput');
        if (input) {
            input.value = '';
            filterIncidentsLive('');
            input.focus();
        }
    }
    </script>
</body>
</html>
