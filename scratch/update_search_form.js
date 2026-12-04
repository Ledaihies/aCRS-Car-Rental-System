const fs = require('fs');

const path = 'src/main/webapp/views/manager/manager-maintenance.jsp';
let content = fs.readFileSync(path, 'utf8');
let norm = content.replace(/\r\n/g, '\n');

// Update search form
const oldSearch = `<form method="get" action="\${pageContext.request.contextPath}/manager/maintenance">
                        <input type="hidden" name="status" value="\${status}">
                        <input class="form-control" type="search" name="q" value="<c:out value='\${q}'/>" placeholder="Tìm biển số, mẫu xe, staff, nội dung...">
                        <button class="btn btn-outline" type="submit"><i class="fa-solid fa-magnifying-glass"></i></button>
                    </form>`;

const newSearch = `<form method="get" action="\${pageContext.request.contextPath}/manager/maintenance" style="display:flex; gap:8px; align-items:center;">
                        <input type="hidden" name="status" value="\${status}">
                        <div class="search-wrap">
                            <i class="fa-solid fa-magnifying-glass"></i>
                            <input type="search" name="q" value="<c:out value='\${q}'/>" placeholder="Tìm biển số, mẫu xe, staff, nội dung...">
                        </div>
                        <c:if test="\${not empty q}">
                            <a href="\${pageContext.request.contextPath}/manager/maintenance?status=\${status}" class="btn btn-outline btn-sm">Xóa tìm</a>
                        </c:if>
                    </form>`;

if (norm.includes(oldSearch)) {
    norm = norm.replace(oldSearch, newSearch);
    console.log('Search form updated');
} else {
    console.log('oldSearch not matched');
}

const updated = norm.replace(/\r?\n/g, '\r\n');
fs.writeFileSync(path, updated, 'utf8');
console.log('Done!');
