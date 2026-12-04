<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Quản lý danh mục hãng xe, phân khúc và số chỗ ngồi của hệ thống aCRS">
    <title>Master Data - Admin Portal</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js"></script>
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="flex h-screen bg-gray-50 text-gray-900">
<c:set var="adminPage" value="master-data"/>
<%@ include file="admin-sidebar.jspf" %>
<c:url var="masterUrl" value="/admin/master-data"/>

<main class="flex-1 flex flex-col h-screen overflow-hidden bg-[#f8fafc]">
    <header class="h-16 bg-white border-b border-gray-200 flex items-center justify-between px-8 shrink-0 shadow-sm z-10">
        <h1 class="text-xl font-bold text-gray-900">Quản lý Master Data</h1>
        <span class="text-sm font-bold text-gray-900"><c:out value="${sessionScope.user.fullName}"/></span>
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

        <!-- Tabs -->
        <nav class="flex gap-2 border-b border-gray-200" aria-label="Danh mục">
            <c:forEach var="t" items="${['brands','types','capacities']}">
                <c:set var="label" value="${t == 'brands' ? 'Hãng xe' : t == 'types' ? 'Phân khúc' : 'Số chỗ ngồi'}"/>
                <c:set var="count" value="${t == 'brands' ? fn:length(brands) : t == 'types' ? fn:length(types) : fn:length(capacities)}"/>
                <a id="tab-${t}" href="${masterUrl}?tab=${t}"
                   class="px-4 py-2.5 text-sm font-semibold border-b-2 -mb-px transition ${tab == t ? 'border-slate-900 text-slate-900' : 'border-transparent text-gray-500 hover:text-gray-800'}">
                    ${label} <span class="ml-1 rounded-full bg-gray-100 px-2 py-0.5 text-xs">${count}</span>
                </a>
            </c:forEach>
        </nav>

        <section class="bg-white rounded-xl border border-gray-200 shadow-sm">
            <div class="flex items-center justify-between p-5 border-b border-gray-100">
                <p class="text-sm text-gray-500">
                    <i class="fa-solid fa-circle-info mr-1"></i>
                    Không thể xóa mục đang được mẫu xe sử dụng (BR-72).
                </p>
                <button id="open-create" type="button" onclick="openEditor(null)"
                        class="rounded-lg bg-[#0f172a] px-4 py-2 text-sm font-semibold text-white hover:bg-slate-700 shadow">
                    <i class="fa-solid fa-plus mr-1"></i> Thêm mới
                </button>
            </div>

            <div class="overflow-x-auto">
                <table class="min-w-full text-sm">
                    <thead class="bg-gray-50 text-left text-xs font-semibold uppercase tracking-wide text-gray-500">
                    <tr>
                        <th class="px-5 py-3">ID</th>
                        <c:choose>
                            <c:when test="${tab == 'brands'}"><th class="px-5 py-3">Tên hãng</th><th class="px-5 py-3">Quốc gia</th><th class="px-5 py-3">Logo</th></c:when>
                            <c:when test="${tab == 'types'}"><th class="px-5 py-3">Phân khúc</th><th class="px-5 py-3">Mô tả</th></c:when>
                            <c:otherwise><th class="px-5 py-3">Số chỗ ngồi</th></c:otherwise>
                        </c:choose>
                        <th class="px-5 py-3">Mẫu xe sử dụng</th>
                        <th class="px-5 py-3 text-right">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-100">
                    <c:set var="rows" value="${tab == 'brands' ? brands : tab == 'types' ? types : capacities}"/>
                    <c:forEach var="r" items="${rows}">
                        <c:set var="rid" value="${tab == 'brands' ? r.BrandId : tab == 'types' ? r.TypeId : r.CapacityId}"/>
                        <tr class="hover:bg-gray-50">
                            <td class="px-5 py-4 font-mono text-gray-500">#${rid}</td>
                            <c:choose>
                                <c:when test="${tab == 'brands'}">
                                    <td class="px-5 py-4 font-semibold"><c:out value="${r.BrandName}"/></td>
                                    <td class="px-5 py-4"><c:out value="${r.Country}"/></td>
                                    <td class="px-5 py-4">
                                        <c:if test="${not empty r.LogoUrl}">
                                            <img src="<c:out value='${r.LogoUrl}'/>" alt="Logo <c:out value='${r.BrandName}'/>" class="h-8 w-8 object-contain" onerror="this.style.display='none'; if(this.nextElementSibling) this.nextElementSibling.style.display='inline-flex';">
                                            <span class="inline-flex items-center justify-center h-8 w-8 rounded-full bg-slate-100 text-slate-700 font-bold text-xs shadow-sm" style="display:none;"><c:out value='${fn:substring(r.BrandName, 0, 1)}'/></span>
                                        </c:if>
                                    </td>
                                </c:when>
                                <c:when test="${tab == 'types'}">
                                    <td class="px-5 py-4 font-semibold"><c:out value="${r.TypeName}"/></td>
                                    <td class="px-5 py-4 text-gray-600"><c:out value="${r.Description}"/></td>
                                </c:when>
                                <c:otherwise>
                                    <td class="px-5 py-4 font-semibold">${r.SeatCount} chỗ</td>
                                </c:otherwise>
                            </c:choose>
                            <td class="px-5 py-4">
                                <span class="rounded-full px-2.5 py-1 text-xs font-semibold ${r.UsageCount > 0 ? 'bg-indigo-50 text-indigo-700' : 'bg-gray-100 text-gray-500'}">${r.UsageCount} mẫu</span>
                            </td>
                            <td class="px-5 py-4 text-right whitespace-nowrap">
                                <button id="edit-${rid}" type="button"
                                        data-id="${rid}"
                                        data-a="<c:out value='${tab == "brands" ? r.BrandName : tab == "types" ? r.TypeName : r.SeatCount}'/>"
                                        data-b="<c:out value='${tab == "brands" ? r.Country : tab == "types" ? r.Description : ""}'/>"
                                        data-c="<c:out value='${tab == "brands" ? r.LogoUrl : ""}'/>"
                                        onclick="openEditor(this)"
                                        class="rounded-md border border-gray-300 px-3 py-1.5 text-xs font-semibold hover:bg-gray-100">
                                    <i class="fa-solid fa-pen mr-1"></i>Sửa
                                </button>
                                <form method="post" action="${masterUrl}" class="inline">
                                    <input type="hidden" name="csrf" value="${csrf}">
                                    <input type="hidden" name="entity" value="${tab}">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${rid}">
                                    <button id="delete-${rid}" type="submit" ${r.UsageCount > 0 ? 'disabled title="Đang được mẫu xe sử dụng"' : ''}
                                            onclick="return confirm('Xóa bản ghi này?')"
                                            class="rounded-md bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-100 disabled:opacity-40 disabled:cursor-not-allowed">
                                        <i class="fa-solid fa-trash mr-1"></i>Xóa
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="6" class="px-5 py-10 text-center text-gray-500">Chưa có dữ liệu.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</main>

<!-- Modal thêm/sửa -->
<div id="editor-modal" class="fixed inset-0 z-50 hidden items-center justify-center bg-black/40 backdrop-blur-sm">
    <form id="editor-form" method="post" action="${masterUrl}" class="w-full max-w-md rounded-2xl bg-white p-6 shadow-2xl space-y-4">
        <input type="hidden" name="csrf" value="${csrf}">
        <input type="hidden" name="entity" value="${tab}">
        <input type="hidden" name="action" value="save">
        <input type="hidden" name="id" id="editor-id">
        <div class="flex items-center justify-between">
            <h2 id="editor-title" class="text-lg font-bold">Thêm mới</h2>
            <button type="button" onclick="closeEditor()" class="text-gray-400 hover:text-gray-700" aria-label="Đóng"><i class="fa-solid fa-xmark"></i></button>
        </div>
        <c:choose>
            <c:when test="${tab == 'brands'}">
                <div><label for="field-a" class="block text-sm font-medium mb-1">Tên hãng</label>
                    <input id="field-a" name="brandName" required maxlength="100" class="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"></div>
                <div><label for="field-b" class="block text-sm font-medium mb-1">Quốc gia</label>
                    <input id="field-b" name="country" required maxlength="100" class="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"></div>
                <div><label for="field-c" class="block text-sm font-medium mb-1">Đường dẫn logo (không bắt buộc)</label>
                    <input id="field-c" name="logoUrl" maxlength="500" placeholder="https://..." class="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"></div>
            </c:when>
            <c:when test="${tab == 'types'}">
                <div><label for="field-a" class="block text-sm font-medium mb-1">Tên phân khúc</label>
                    <input id="field-a" name="typeName" required maxlength="50" class="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"></div>
                <div><label for="field-b" class="block text-sm font-medium mb-1">Mô tả</label>
                    <textarea id="field-b" name="description" maxlength="255" rows="3" class="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"></textarea></div>
            </c:when>
            <c:otherwise>
                <div><label for="field-a" class="block text-sm font-medium mb-1">Số chỗ ngồi</label>
                    <input id="field-a" name="seatCount" type="number" required min="2" max="50" class="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"></div>
            </c:otherwise>
        </c:choose>
        <div class="flex justify-end gap-2 pt-2">
            <button type="button" onclick="closeEditor()" class="rounded-lg border border-gray-300 px-4 py-2 text-sm hover:bg-gray-100">Hủy</button>
            <button id="editor-submit" type="submit" class="rounded-lg bg-[#0f172a] px-4 py-2 text-sm font-semibold text-white hover:bg-slate-700">Lưu</button>
        </div>
    </form>
</div>

<script>
    function openEditor(btn) {
        const set = (id, v) => { const el = document.getElementById(id); if (el) el.value = v || ''; };
        document.getElementById('editor-title').textContent = btn ? 'Cập nhật' : 'Thêm mới';
        set('editor-id', btn ? btn.dataset.id : '');
        set('field-a', btn ? btn.dataset.a : '');
        set('field-b', btn ? btn.dataset.b : '');
        set('field-c', btn ? btn.dataset.c : '');
        const m = document.getElementById('editor-modal');
        m.classList.remove('hidden'); m.classList.add('flex');
        document.getElementById('field-a').focus();
    }
    function closeEditor() {
        const m = document.getElementById('editor-modal');
        m.classList.add('hidden'); m.classList.remove('flex');
    }
</script>
</body>
</html>
