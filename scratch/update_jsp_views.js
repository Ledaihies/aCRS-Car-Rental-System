const fs = require('fs');

// --- UPDATE MANAGER MAINTENANCE JSP ---
{
    const file = 'src/main/webapp/views/manager/manager-maintenance.jsp';
    let content = fs.readFileSync(file, 'utf8');
    const isCRLF = content.includes('\r\n');
    content = content.replace(/\r\n/g, '\n');

    // 1. Meta & Header text
    content = content.replace(
        'Quản lý giám sát danh sách xe cần bảo dưỡng theo chu kỳ 10.000 km / 6 tháng và xem báo cáo chi phí kỹ thuật do Staff thực hiện & nghiệm thu.',
        'Quản lý giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km, theo dõi hạn đăng kiểm xe và báo cáo chi phí kỹ thuật do Staff thực hiện & nghiệm thu.'
    );

    content = content.replace(
        '<p>Giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km / 6 tháng và theo dõi báo cáo chi phí kỹ thuật do Staff thực hiện &amp; nghiệm thu.</p>',
        `<p>Giám sát danh sách xe cần bảo dưỡng chu kỳ 10.000 km, theo dõi thời hạn đăng kiểm xe và kiểm soát báo cáo chi phí kỹ thuật do Staff nghiệm thu.</p>`
    );

    // 2. Page Head Buttons: Add "Cập nhật đăng kiểm"
    const oldHeadBtn = `<button id="open-create-maintenance" type="button" class="btn btn-primary" onclick="openCreate('')">
                    <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                </button>`;

    const newHeadBtn = `<div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                    <button type="button" class="btn btn-outline" onclick="openInspectionModal('', '', '', '')" style="background:#fff; border-color:#2563eb; color:#2563eb; font-weight:600;">
                        <i class="fa-solid fa-id-card"></i> Cập nhật đăng kiểm
                    </button>
                    <button id="open-create-maintenance" type="button" class="btn btn-primary" onclick="openCreate('')">
                        <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                    </button>
                </div>`;

    if (content.includes(oldHeadBtn)) {
        content = content.replace(oldHeadBtn, newHeadBtn);
        console.log('manager-maintenance.jsp: updated page head buttons');
    } else {
        console.error('manager-maintenance.jsp: could not find oldHeadBtn');
    }

    // 3. Insert Inspection Due Box before dueSoon box
    const inspectionDueBox = `            <!-- KHỐI THÔNG BÁO ĐĂNG KIỂM XE (BÁO TRƯỚC 30 NGÀY & QUÁ HẠN) -->
            <c:if test="\${not empty inspectionDue}">
                <section class="due-box" style="background:#eff6ff; border:1px solid #bfdbfe; margin-bottom:20px;" aria-labelledby="insp-title">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; flex-wrap:wrap; gap:8px;">
                        <h2 id="insp-title" style="font-size:15px; font-weight:800; color:#1e40af; margin:0; display:flex; gap:10px; align-items:center;">
                            <i class="fa-solid fa-id-card text-blue-600"></i>
                            GIÁM SÁT ĐĂNG KIỂM: Xe sắp đến hạn đăng kiểm (Báo trước 30 ngày) &amp; Quá hạn
                        </h2>
                        <span style="background:#2563eb; color:white; font-size:12px; font-weight:700; padding:2px 10px; border-radius:9999px;">
                            \${fn:length(inspectionDue)} xe cần đăng kiểm
                        </span>
                    </div>
                    <p style="font-size:12.5px; color:#1e40af; margin:0 0 12px; line-height:1.5;">
                        Theo quy định kiểm định an toàn kỹ thuật phương tiện giao thông đường bộ, hệ thống tự động thông báo trước 30 ngày để nhân viên bãi đưa xe đi kiểm định tại trung tâm đăng kiểm.
                    </p>

                    <div id="insp-items-container">
                        <c:forEach items="\${inspectionDue}" var="insp" varStatus="iloop">
                            <div class="due-item mgr-insp-item" data-index="\${iloop.index}" style="border-left: 4px solid \${insp.RemainingDays < 0 ? '#ef4444' : (insp.RemainingDays <= 7 ? '#f59e0b' : '#3b82f6')};">
                                <div>
                                    <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                        <span style="display:inline-block; background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:13px; letter-spacing:0.5px;">
                                            <c:out value="\${insp.LicensePlate}"/>
                                        </span>
                                        <strong style="font-size:14px; color:#0f172a;"><c:out value="\${insp.ModelName}"/></strong>
                                        <c:if test="\${not empty insp.ParkingLocation}">
                                            <span style="font-size:12px; color:#64748b; background:#f1f5f9; padding:2px 8px; border-radius:4px;">
                                                <i class="fa-solid fa-location-dot"></i> <c:out value="\${insp.ParkingLocation}"/>
                                            </span>
                                        </c:if>
                                    </div>
                                    <div class="hint" style="margin-top:4px;">
                                        Hạn đăng kiểm hiện tại: <strong><fmt:formatDate value="\${insp.InspectionDate}" pattern="dd/MM/yyyy"/></strong>
                                        · ODO: <strong><fmt:formatNumber value="\${insp.CurrentOdo}"/> km</strong>
                                    </div>
                                </div>
                                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap; justify-content:flex-end;">
                                    <c:choose>
                                        <c:when test="\${insp.RemainingDays < 0}">
                                            <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                <i class="fa-solid fa-triangle-exclamation"></i> ĐÃ QUÁ HẠN \${-insp.RemainingDays} NGÀY (Cấm lưu hành)
                                            </span>
                                        </c:when>
                                        <c:when test="\${insp.RemainingDays == 0}">
                                            <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                <i class="fa-solid fa-triangle-exclamation"></i> HẾT HẠN HÔM NAY
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="due-km" style="background:#dbeafe; color:#1e40af; border:1px solid #bfdbfe; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                                <i class="fa-solid fa-bell"></i> Sắp đến hạn: Còn \${insp.RemainingDays} ngày
                                            </span>
                                        </c:otherwise>
                                    </c:choose>

                                    <button type="button" class="btn btn-primary btn-sm"
                                            onclick="openInspectionModal('\${insp.VehicleId}', '\${insp.LicensePlate}', '\${insp.ModelName}', '<fmt:formatDate value="\${insp.InspectionDate}" pattern="yyyy-MM-dd"/>')">
                                        <i class="fa-solid fa-file-signature"></i> Cập nhật đăng kiểm
                                    </button>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="pagination-bar" style="border-top:1px solid #bfdbfe;">
                        <span style="font-size:12.5px; color:#1e40af; font-weight:600;">
                            Đang hiển thị xe thứ <strong id="mgr-insp-range">1 - 5</strong> / tổng số <strong>\${fn:length(inspectionDue)}</strong> xe cần đăng kiểm
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="mgr-insp-prev" onclick="changeMgrInspPage(-1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="mgr-insp-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="mgr-insp-next" onclick="changeMgrInspPage(1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </section>
            </c:if>

`;

    const oldDueBlockStart = `            <!-- KHỐI GIÁM SÁT XE ĐẾN CHU KỲ 10.000 KM / 6 THÁNG (RÚT GỌN 5 HÀNG / TRANG CÓ PHÂN TRANG) -->
            <c:if test="\${not empty dueSoon}">`;

    if (content.includes(oldDueBlockStart)) {
        content = content.replace(
            oldDueBlockStart,
            inspectionDueBox + `            <!-- KHỐI GIÁM SÁT XE ĐẾN CHU KỲ 10.000 KM (RÚT GỌN 5 HÀNG / TRANG CÓ PHÂN TRANG) -->\n            <c:if test="\${not empty dueSoon}">`
        );
        console.log('manager-maintenance.jsp: inserted inspectionDueBox');
    } else {
        console.error('manager-maintenance.jsp: could not find oldDueBlockStart');
    }

    // 4. Update dueSoon box header & description (remove 6 months)
    const oldDueTitle = `                            GIÁM SÁT: Xe sắp đến hạn bảo dưỡng (Chu kỳ 6 tháng hoặc ODO còn ≤ \${dueSoonKm} km)
                        </h2>
                        <span style="background:#b45309; color:white; font-size:12px; font-weight:700; padding:2px 10px; border-radius:9999px;">
                            \${fn:length(dueSoon)} xe cần xử lý
                        </span>
                    </div>
                    <p style="font-size:12.5px; color:#b45309; margin:0 0 12px; line-height:1.5;">
                        Hệ thống tự động tính mốc bảo dưỡng định kỳ 6 tháng sau kể cả khi chưa hết số km ODO. Nhân viên bãi (Staff) hoặc Quản lý có thể lên lịch và nghiệm thu kỹ thuật.
                    </p>`;

    const newDueTitle = `                            GIÁM SÁT BẢO DƯỠNG: Xe sắp đến mốc chu kỳ 10.000 km (ODO còn ≤ \${dueSoonKm} km hoặc đã quá mốc)
                        </h2>
                        <span style="background:#b45309; color:white; font-size:12px; font-weight:700; padding:2px 10px; border-radius:9999px;">
                            \${fn:length(dueSoon)} xe cần xử lý
                        </span>
                    </div>
                    <p style="font-size:12.5px; color:#b45309; margin:0 0 12px; line-height:1.5;">
                        Hệ thống tự động quét theo số ODO thực tế của xe (chu kỳ chuẩn 10.000 km). Nhân viên bãi (Staff) hoặc Quản lý có thể lên lịch và nghiệm thu kỹ thuật.
                    </p>`;

    if (content.includes(oldDueTitle)) {
        content = content.replace(oldDueTitle, newDueTitle);
        console.log('manager-maintenance.jsp: updated dueSoon header');
    } else {
        console.error('manager-maintenance.jsp: could not find oldDueTitle');
    }

    // 5. Remove 6-month hints and badges inside dueSoon item
    const oldNextDue6MInDue = `                                        <c:if test="\${not empty d.NextDueDate}">
                                            · Chu kỳ 6 tháng: <strong><fmt:formatDate value="\${d.NextDueDate}" pattern="dd/MM/yyyy"/></strong>
                                        </c:if>`;
    if (content.includes(oldNextDue6MInDue)) {
        content = content.replace(oldNextDue6MInDue, '');
        console.log('manager-maintenance.jsp: removed oldNextDue6MInDue');
    }

    const old6MBadgeInDue = `                                    <c:if test="\${not empty d.RemainingDays and d.RemainingDays <= (not empty dueSoonDays ? dueSoonDays : 30)}">
                                        <c:choose>
                                            <c:when test="\${d.RemainingDays < 0}">
                                                <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px;">
                                                    <i class="fa-solid fa-clock"></i> Quá hạn 6 tháng \${-d.RemainingDays} ngày
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="due-km badge-time" style="padding:4px 10px;">
                                                    <i class="fa-solid fa-clock"></i> Còn \${d.RemainingDays} ngày (Mốc 6T)
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>`;

    if (content.includes(old6MBadgeInDue)) {
        content = content.replace(old6MBadgeInDue, '');
        console.log('manager-maintenance.jsp: removed old6MBadgeInDue');
    }

    content = content.replace(
        `onclick="openCreate('\${d.VehicleId}', '<fmt:formatDate value="\${d.NextDueDate}" pattern="yyyy-MM-dd"/>')">`,
        `onclick="openCreate('\${d.VehicleId}')">`
    );

    // 6. Remove Mốc 6T in records table
    const oldTableMoc6T = `                                        <c:if test="\${r.Status == 'Completed' and not empty r.NextDueDate6Months}">
                                            <div class="hint" title="Mốc bảo dưỡng định kỳ tiếp theo sau 6 tháng" style="color:#15803d; font-size:11px;">
                                                <i class="fa-solid fa-calendar-check"></i> Mốc 6T: <fmt:formatDate value="\${r.NextDueDate6Months}" pattern="dd/MM/yyyy"/>
                                            </div>
                                        </c:if>`;

    if (content.includes(oldTableMoc6T)) {
        content = content.replace(oldTableMoc6T, '');
        console.log('manager-maintenance.jsp: removed oldTableMoc6T');
    }

    // 7. Update select options in create modal (replace 6M data with insp data)
    const oldOption6MData = `                                    data-next-6m="<fmt:formatDate value='\${v.NextDueDate6M}' pattern='yyyy-MM-dd'/>"
                                    data-next-6m-fmt="<fmt:formatDate value='\${v.NextDueDate6M}' pattern='dd/MM/yyyy'/>"
                                    data-days-6m="\${v.RemainingDays6M}">`;

    const newOption6MData = `                                    data-insp-date="<fmt:formatDate value='\${v.InspectionDate}' pattern='yyyy-MM-dd'/>"
                                    data-insp-date-fmt="<fmt:formatDate value='\${v.InspectionDate}' pattern='dd/MM/yyyy'/>"
                                    data-insp-days="\${v.RemainingInspectionDays}">`;

    if (content.includes(oldOption6MData)) {
        content = content.replace(oldOption6MData, newOption6MData);
        console.log('manager-maintenance.jsp: updated select options in create modal');
    }

    // 8. Update history modal (replace 6-month with Inspection Date)
    const oldHistCard6M = `                    <div style="background:#f0fdf4; border:1px solid #bbf7d0; border-radius:8px; padding:12px; text-align:center;">
                        <span style="font-size:11px; text-transform:uppercase; color:#166534; font-weight:600;">Chu kỳ 6 tháng tới</span>
                        <div id="hist-next-6m" style="font-size:15px; font-weight:700; color:#15803d; margin-top:6px;">—</div>
                        <span id="hist-remaining-days" style="font-size:11px; color:#166534; font-weight:600;"></span>
                    </div>`;

    const newHistCardInsp = `                    <div style="background:#eff6ff; border:1px solid #bfdbfe; border-radius:8px; padding:12px; text-align:center;">
                        <span style="font-size:11px; text-transform:uppercase; color:#1e40af; font-weight:600;">Hạn đăng kiểm xe</span>
                        <div id="hist-insp-date" style="font-size:15px; font-weight:700; color:#2563eb; margin-top:6px;">—</div>
                        <span id="hist-insp-days" style="font-size:11px; color:#1e40af; font-weight:600;"></span>
                    </div>`;

    if (content.includes(oldHistCard6M)) {
        content = content.replace(oldHistCard6M, newHistCardInsp);
        console.log('manager-maintenance.jsp: updated histCard6M');
    }

    const oldHistInfoBanner = `                <div style="background:#eff6ff; border-left:4px solid #3b82f6; padding:10px 14px; border-radius:4px; font-size:12px; color:#1e40af; margin-bottom:14px; display:flex; align-items:center; gap:8px;">
                    <i class="fa-solid fa-circle-info"></i>
                    <span>Hệ thống tự động thiết lập ngày bảo dưỡng định kỳ tiếp theo là <strong>6 tháng sau lần gần nhất</strong>, đảm bảo an toàn kỹ thuật ngay cả khi xe chưa chạy hết số km ODO.</span>
                </div>`;

    const newHistInfoBanner = `                <div style="background:#eff6ff; border-left:4px solid #3b82f6; padding:10px 14px; border-radius:4px; font-size:12px; color:#1e40af; margin-bottom:14px; display:flex; align-items:center; gap:8px;">
                    <i class="fa-solid fa-circle-info"></i>
                    <span>Xe được bảo dưỡng định kỳ mỗi <strong>10.000 km</strong> và đăng kiểm định kỳ theo tem chứng nhận an toàn kỹ thuật phương tiện.</span>
                </div>`;

    if (content.includes(oldHistInfoBanner)) {
        content = content.replace(oldHistInfoBanner, newHistInfoBanner);
        console.log('manager-maintenance.jsp: updated histInfoBanner');
    }

    // 9. Insert Modal Cập nhật đăng kiểm (before </main> or before <script>)
    const inspectionModalHtml = `
<!-- Modal Cập nhật hạn đăng kiểm xe -->
<div id="modal-update-inspection" class="modal" role="dialog" style="display:none;">
    <div class="modal-card" style="max-width:520px;">
        <div class="modal-header">
            <h3><i class="fa-solid fa-id-card text-blue-600"></i> Cập nhật hạn đăng kiểm xe</h3>
            <button type="button" class="btn-close" onclick="closeInspectionModal()">&times;</button>
        </div>
        <form method="post" action="\${pageContext.request.contextPath}/manager/maintenance" id="form-update-inspection">
            <input type="hidden" name="csrf" value="\${csrf}">
            <input type="hidden" name="action" value="updateInspection">
            <input type="hidden" name="f_status" value="\${status}"><input type="hidden" name="f_q" value="<c:out value='\${q}'/>">

            <div class="modal-body" style="display:flex; flex-direction:column; gap:16px;">
                <div class="form-group">
                    <label class="field" for="insp-vehicle-id">Xe đăng kiểm <span style="color:#ef4444;">*</span></label>
                    <select id="insp-vehicle-id" name="vehicleId" class="form-control" required onchange="onInspVehicleChange(this.value)">
                        <option value="">-- Chọn xe --</option>
                        <c:forEach items="\${vehicles}" var="v">
                            <option value="\${v.VehicleId}" data-plate="<c:out value='\${v.LicensePlate}'/>" data-model="<c:out value='\${v.ModelName}'/>" data-insp="<fmt:formatDate value='\${v.InspectionDate}' pattern='yyyy-MM-dd'/>">
                                <c:out value="\${v.LicensePlate}"/> - <c:out value="\${v.ModelName}"/> (Hạn cũ: <fmt:formatDate value="\${v.InspectionDate}" pattern="dd/MM/yyyy"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div id="insp-current-info" style="display:none; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 14px; font-size:13px;">
                    <div>Hạn đăng kiểm hiện tại: <strong id="insp-current-date-text">--</strong></div>
                </div>

                <div class="form-group">
                    <label class="field" for="insp-new-date">Hạn đăng kiểm mới <span style="color:#ef4444;">*</span></label>
                    <div style="display:flex; gap:8px; margin-bottom:8px; flex-wrap:wrap; align-items:center;">
                        <span style="font-size:12px; color:#64748b;">Gia hạn nhanh:</span>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(6)">+6 tháng</button>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(12)">+12 tháng (1 năm)</button>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(24)">+24 tháng (2 năm)</button>
                    </div>
                    <input type="date" id="insp-new-date" name="newInspectionDate" class="form-control" required min="\${today}">
                    <span class="hint" style="font-size:12px; color:#64748b; margin-top:4px; display:block;">
                        Nhập hạn có hiệu lực trên tem đăng kiểm và giấy kiểm định mới.
                    </span>
                </div>

                <div class="form-group">
                    <label class="field" for="insp-cost">Chi phí đăng kiểm &amp; phí đường bộ (VNĐ)</label>
                    <input type="text" id="insp-cost" name="cost" class="form-control" placeholder="VD: 340.000 hoặc để trống nếu 0đ" oninput="formatVndInput(this)">
                    <span class="hint" style="font-size:12px; color:#64748b; margin-top:4px; display:block;">
                        Chi phí này sẽ được ghi nhận vào báo cáo tài chính bảo dưỡng kỹ thuật.
                    </span>
                </div>

                <div class="form-group">
                    <label class="field" for="insp-note">Trạm đăng kiểm &amp; Ghi chú</label>
                    <input type="text" id="insp-note" name="note" class="form-control" maxlength="200" placeholder="VD: Trung tâm đăng kiểm 29-03V Láng Thượng - Đã dán tem mới">
                </div>
            </div>

            <div class="modal-footer" style="display:flex; justify-content:flex-end; gap:10px; padding:16px; border-top:1px solid #e2e8f0;">
                <button type="button" class="btn btn-outline" onclick="closeInspectionModal()">Hủy</button>
                <button type="submit" class="btn btn-primary"><i class="fa-solid fa-check"></i> Xác nhận &amp; Lưu đăng kiểm</button>
            </div>
        </form>
    </div>
</div>
`;

    if (content.includes('</main>')) {
        content = content.replace('</main>', inspectionModalHtml + '\n</main>');
        console.log('manager-maintenance.jsp: inserted inspectionModalHtml');
    }

    // 10. Update JavaScript in manager-maintenance.jsp
    const scriptInsert = `
    // === ĐĂNG KIỂM XE (INSPECTION) ===
    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;
        var sel = document.getElementById('insp-vehicle-id');
        if (sel && vehicleId) {
            sel.value = vehicleId;
            onInspVehicleChange(vehicleId);
        }
        if (currentInspDate) {
            var infoBox = document.getElementById('insp-current-info');
            var textElem = document.getElementById('insp-current-date-text');
            if (infoBox && textElem) {
                infoBox.style.display = 'block';
                var parts = currentInspDate.split('-');
                textElem.innerText = (parts.length === 3) ? (parts[2] + '/' + parts[1] + '/' + parts[0]) : currentInspDate;
            }
        }
        modal.style.display = 'flex';
    }

    function closeInspectionModal() {
        var modal = document.getElementById('modal-update-inspection');
        if (modal) modal.style.display = 'none';
    }

    function onInspVehicleChange(vehicleId) {
        var sel = document.getElementById('insp-vehicle-id');
        var opt = sel ? sel.options[sel.selectedIndex] : null;
        var inspDate = opt ? opt.getAttribute('data-insp') : '';
        var infoBox = document.getElementById('insp-current-info');
        var textElem = document.getElementById('insp-current-date-text');
        if (infoBox && textElem) {
            if (inspDate) {
                infoBox.style.display = 'block';
                var parts = inspDate.split('-');
                textElem.innerText = (parts.length === 3) ? (parts[2] + '/' + parts[1] + '/' + parts[0]) : inspDate;
            } else {
                infoBox.style.display = 'none';
            }
        }
    }

    function setInspQuickDate(months) {
        var input = document.getElementById('insp-new-date');
        if (!input) return;
        var d = new Date();
        d.setMonth(d.getMonth() + months);
        var yyyy = d.getFullYear();
        var mm = String(d.getMonth() + 1).padStart(2, '0');
        var dd = String(d.getDate()).padStart(2, '0');
        input.value = yyyy + '-' + mm + '-' + dd;
    }

    function formatVndInput(input) {
        var num = input.value.replace(/[^0-9]/g, '');
        input.value = num ? Number(num).toLocaleString('vi-VN') : '';
    }

    // Phân trang 5 hàng / trang cho khối ĐĂNG KIỂM (Manager)
    var currentMgrInspPage = 1;
    var mgrInspPageSize = 5;
    var mgrInspItems = Array.from(document.querySelectorAll('.mgr-insp-item'));
    var totalMgrInspItems = mgrInspItems.length;
    var totalMgrInspPages = Math.ceil(totalMgrInspItems / mgrInspPageSize);

    function renderMgrInspPage(page) {
        if (totalMgrInspItems === 0) return;
        currentMgrInspPage = Math.max(1, Math.min(page, totalMgrInspPages));
        var start = (currentMgrInspPage - 1) * mgrInspPageSize;
        var end = Math.min(start + mgrInspPageSize, totalMgrInspItems);

        mgrInspItems.forEach(function(item, idx) {
            item.style.display = (idx >= start && idx < end) ? 'flex' : 'none';
        });

        var rangeEl = document.getElementById('mgr-insp-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        var prevBtn = document.getElementById('mgr-insp-prev');
        var nextBtn = document.getElementById('mgr-insp-next');
        if (prevBtn) prevBtn.disabled = (currentMgrInspPage === 1);
        if (nextBtn) nextBtn.disabled = (currentMgrInspPage === totalMgrInspPages);

        var btnsContainer = document.getElementById('mgr-insp-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (var i = 1; i <= totalMgrInspPages; i++) {
                (function(pageIdx) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-sm ' + (pageIdx === currentMgrInspPage ? 'btn-primary' : 'btn-outline');
                    btn.style.padding = '4px 10px';
                    btn.style.minWidth = '32px';
                    btn.textContent = pageIdx;
                    btn.onclick = function() { renderMgrInspPage(pageIdx); };
                    btnsContainer.appendChild(btn);
                })(i);
            }
        }
    }

    function changeMgrInspPage(delta) {
        renderMgrInspPage(currentMgrInspPage + delta);
    }
`;

    // Replace onVehicleSelectChange JS logic to not refer to 6 months
    const oldOnVehicleSelectChange = `        var count = parseInt(opt.getAttribute('data-count'), 10) || 0;
        var plate = opt.getAttribute('data-plate') || '';
        var model = opt.getAttribute('data-model') || '';
        var lastDate = opt.getAttribute('data-last-date') || '';
        var next6m = opt.getAttribute('data-next-6m') || '';
        var next6mFmt = opt.getAttribute('data-next-6m-fmt') || '';
        var days6m = opt.getAttribute('data-days-6m');
        var odo = parseInt(opt.getAttribute('data-odo'), 10) || 0;

        if (titleEl) titleEl.textContent = plate + ' · ' + model + ' (ODO hiện tại: ' + odo.toLocaleString('vi-VN') + ' km)';
        var msg = '';
        if (count > 0) {
            msg = 'Đã bảo dưỡng ' + count + ' lần. Lần gần nhất: ' + lastDate + '. ';
            if (next6mFmt) {
                msg += 'Mốc 6 tháng tiếp theo: <strong>' + next6mFmt + '</strong>';
                if (days6m !== null && days6m !== '') {
                    var d = parseInt(days6m, 10);
                    if (d < 0) msg += ' (<span style="color:#b91c1c; font-weight:600;">Quá hạn 6 tháng ' + Math.abs(d) + ' ngày</span>)';
                    else msg += ' (<span style="color:#15803d; font-weight:600;">Còn ' + d + ' ngày</span>)';
                }
            }
        } else {
            msg = 'Xe chưa có lịch sử bảo dưỡng trước đó. ';
            if (next6mFmt) {
                msg += 'Mốc 6 tháng đầu tiên: <strong>' + next6mFmt + '</strong>';
            }
        }
        if (descEl) descEl.innerHTML = msg;
        infoBox.style.display = 'block';

        var catPeriodic = document.getElementById('cat-periodic');
        if (next6m && catPeriodic && catPeriodic.checked && dateInp) {
            dateInp.value = (next6m >= TODAY_STR) ? next6m : TODAY_STR;
        }`;

    const newOnVehicleSelectChange = `        var count = parseInt(opt.getAttribute('data-count'), 10) || 0;
        var plate = opt.getAttribute('data-plate') || '';
        var model = opt.getAttribute('data-model') || '';
        var lastDate = opt.getAttribute('data-last-date') || '';
        var inspDateFmt = opt.getAttribute('data-insp-date-fmt') || '';
        var inspDays = opt.getAttribute('data-insp-days');
        var odo = parseInt(opt.getAttribute('data-odo'), 10) || 0;

        if (titleEl) titleEl.textContent = plate + ' · ' + model + ' (ODO hiện tại: ' + odo.toLocaleString('vi-VN') + ' km)';
        var msg = '';
        if (count > 0) {
            msg = 'Đã bảo dưỡng ' + count + ' lần. Lần gần nhất: ' + lastDate + '. ';
        } else {
            msg = 'Xe chưa có lịch sử bảo dưỡng trước đó. Chu kỳ bảo dưỡng cố định 10.000 km. ';
        }
        if (inspDateFmt) {
            msg += 'Hạn đăng kiểm: <strong>' + inspDateFmt + '</strong>';
            if (inspDays !== null && inspDays !== '') {
                var d = parseInt(inspDays, 10);
                if (d < 0) msg += ' (<span style="color:#b91c1c; font-weight:600;">Đã quá hạn đăng kiểm ' + Math.abs(d) + ' ngày</span>)';
                else if (d <= 30) msg += ' (<span style="color:#b45309; font-weight:600;">Cần đăng kiểm trong ' + d + ' ngày</span>)';
                else msg += ' (<span style="color:#15803d; font-weight:600;">Còn hạn ' + d + ' ngày</span>)';
            }
        }
        if (descEl) descEl.innerHTML = msg;
        infoBox.style.display = 'block';`;

    if (content.includes(oldOnVehicleSelectChange)) {
        content = content.replace(oldOnVehicleSelectChange, newOnVehicleSelectChange);
        console.log('manager-maintenance.jsp: updated onVehicleSelectChange');
    }

    // In openVehicleHistory: update hist-insp-date
    const oldHistJs = `                var next6mStr = v.NextDueDate ? formatDate(v.NextDueDate) : '—';
                document.getElementById('hist-next-6m').textContent = next6mStr;
                currentHistNext6m = v.NextDueDate ? String(v.NextDueDate).substring(0, 10) : null;

                var remSpan = document.getElementById('hist-remaining-days');
                if (v.RemainingDays !== undefined && v.RemainingDays !== null) {
                    var rd = parseInt(v.RemainingDays, 10);
                    if (rd < 0) remSpan.innerHTML = '<span style="color:#b91c1c;">Quá hạn 6T ' + Math.abs(rd) + ' ngày</span>';
                    else remSpan.textContent = 'Còn ' + rd + ' ngày';
                } else {
                    remSpan.textContent = '';
                }`;

    const newHistJs = `                var inspDateStr = v.InspectionDate ? formatDate(v.InspectionDate) : 'Chưa có';
                document.getElementById('hist-insp-date').textContent = inspDateStr;

                var remSpan = document.getElementById('hist-insp-days');
                if (v.RemainingInspectionDays !== undefined && v.RemainingInspectionDays !== null) {
                    var rd = parseInt(v.RemainingInspectionDays, 10);
                    if (rd < 0) remSpan.innerHTML = '<span style="color:#b91c1c;">Quá hạn ' + Math.abs(rd) + ' ngày</span>';
                    else if (rd <= 30) remSpan.innerHTML = '<span style="color:#b45309;">Hết hạn sau ' + rd + ' ngày</span>';
                    else remSpan.textContent = 'Còn ' + rd + ' ngày';
                } else {
                    remSpan.textContent = '';
                }`;

    if (content.includes(oldHistJs)) {
        content = content.replace(oldHistJs, newHistJs);
        console.log('manager-maintenance.jsp: updated openVehicleHistory JS');
    }

    // Append scriptInsert before </script>
    content = content.replace('</script>', scriptInsert + '\n    if (totalMgrInspItems > 0) renderMgrInspPage(1);\n</script>');

    if (isCRLF) content = content.replace(/\n/g, '\r\n');
    fs.writeFileSync(file, content, 'utf8');
    console.log('Successfully written manager-maintenance.jsp');
}

// --- UPDATE STAFF MAINTENANCE JSP ---
{
    const file = 'src/main/webapp/WEB-INF/views/staff/staff-maintenance.jsp';
    let content = fs.readFileSync(file, 'utf8');
    const isCRLF = content.includes('\r\n');
    content = content.replace(/\r\n/g, '\n');

    // 1. Page Head Buttons: Add "Cập nhật đăng kiểm"
    const oldStaffHeadBtn = `                <button type="button" class="btn btn-primary" onclick="openCreate('')">
                    <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                </button>`;

    const newStaffHeadBtn = `                <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                    <button type="button" class="btn btn-outline" onclick="openInspectionModal('', '', '', '')" style="background:#fff; border-color:#2563eb; color:#2563eb; font-weight:600;">
                        <i class="fa-solid fa-id-card"></i> Cập nhật đăng kiểm
                    </button>
                    <button type="button" class="btn btn-primary" onclick="openCreate('')">
                        <i class="fa-solid fa-plus"></i> Tạo lịch bảo dưỡng
                    </button>
                </div>`;

    if (content.includes(oldStaffHeadBtn)) {
        content = content.replace(oldStaffHeadBtn, newStaffHeadBtn);
        console.log('staff-maintenance.jsp: updated page head buttons');
    }

    // 2. Insert Inspection Due Box before dueSoon box
    const staffInspectionDueBox = `            <!-- KHỐI THÔNG BÁO TỰ ĐỘNG ĐĂNG KIỂM XE (BÁO TRƯỚC 30 NGÀY) -->
            <c:if test="\${not empty inspectionDue}">
                <section class="due-box" style="background:#eff6ff; border-color:#bfdbfe; margin-bottom:20px;" aria-labelledby="staff-insp-title">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; flex-wrap:wrap; gap:8px;">
                        <h2 id="staff-insp-title" style="font-size:16px; font-weight:800; color:#1e40af; margin:0; display:flex; gap:10px; align-items:center;">
                            <i class="fa-solid fa-id-card text-blue-600"></i>
                            THÔNG BÁO ĐĂNG KIỂM XE: Xe sắp đến hạn đăng kiểm (Báo trước 30 ngày) &amp; Quá hạn
                        </h2>
                        <span style="background:#2563eb; color:white; font-size:12px; font-weight:700; padding:3px 12px; border-radius:9999px;">
                            \${fn:length(inspectionDue)} xe cần đăng kiểm
                        </span>
                    </div>
                    <p style="font-size:13px; color:#1e40af; margin:0 0 14px; line-height:1.5;">
                        Theo quy định an toàn kỹ thuật phương tiện, hệ thống tự động thông báo trước 30 ngày để nhân viên bãi đưa xe đi kiểm định tại trung tâm đăng kiểm. Sau khi kiểm định xong, nhân viên bấm <strong>Cập nhật đăng kiểm</strong> để lưu hạn mới và ghi nhận chi phí vào báo cáo.
                    </p>
                    <div id="staff-insp-container">
                    <c:forEach items="\${inspectionDue}" var="insp" varStatus="inploop">
                        <div class="due-item staff-insp-item" data-index="\${inploop.index}" style="border-left: 4px solid \${insp.RemainingDays < 0 ? '#ef4444' : (insp.RemainingDays <= 7 ? '#f59e0b' : '#3b82f6')};">
                            <div>
                                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                                    <span style="display:inline-block; background:#0f172a; color:#fff; font-weight:700; padding:2px 8px; border-radius:6px; font-size:13px; letter-spacing:0.5px;">
                                        <c:out value="\${insp.LicensePlate}"/>
                                    </span>
                                    <strong style="font-size:14px; color:#0f172a;"><c:out value="\${insp.ModelName}"/></strong>
                                    <c:if test="\${not empty insp.ParkingLocation}">
                                        <span style="font-size:12px; color:#64748b; background:#f1f5f9; padding:2px 8px; border-radius:4px;">
                                            <i class="fa-solid fa-location-dot"></i> <c:out value="\${insp.ParkingLocation}"/>
                                        </span>
                                    </c:if>
                                </div>
                                <div class="hint" style="margin-top:4px;">
                                    Hạn đăng kiểm hiện tại: <strong><fmt:formatDate value="\${insp.InspectionDate}" pattern="dd/MM/yyyy"/></strong>
                                    · ODO: <strong><fmt:formatNumber value="\${insp.CurrentOdo}"/> km</strong>
                                </div>
                            </div>
                            <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap; justify-content:flex-end;">
                                <c:choose>
                                    <c:when test="\${insp.RemainingDays < 0}">
                                        <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                            <i class="fa-solid fa-triangle-exclamation"></i> ĐÃ QUÁ HẠN \${-insp.RemainingDays} NGÀY (Cấm lưu hành)
                                        </span>
                                    </c:when>
                                    <c:when test="\${insp.RemainingDays == 0}">
                                        <span class="due-km over" style="background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                            <i class="fa-solid fa-triangle-exclamation"></i> HẾT HẠN HÔM NAY
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="due-km" style="background:#dbeafe; color:#1e40af; border:1px solid #bfdbfe; padding:4px 10px; border-radius:6px; font-weight:700; font-size:12px;">
                                            <i class="fa-solid fa-bell"></i> Sắp đến hạn: Còn \${insp.RemainingDays} ngày
                                        </span>
                                    </c:otherwise>
                                </c:choose>

                                <button type="button" class="btn btn-sm btn-primary" style="font-weight:700;"
                                        onclick="openInspectionModal('\${insp.VehicleId}', '\${insp.LicensePlate}', '\${insp.ModelName}', '<fmt:formatDate value="\${insp.InspectionDate}" pattern="yyyy-MM-dd"/>')">
                                    <i class="fa-solid fa-id-card"></i> Cập nhật đăng kiểm
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                    </div>

                    <div class="pagination-bar" style="border-top:1px solid #bfdbfe;">
                        <span style="font-size:12.5px; color:#1e40af; font-weight:600;">
                            Đang hiển thị xe thứ <strong id="staff-insp-range">1 - 5</strong> / tổng số <strong>\${fn:length(inspectionDue)}</strong> xe cần đăng kiểm
                        </span>
                        <div style="display:flex; gap:6px; align-items:center;">
                            <button type="button" class="btn btn-sm btn-outline" id="staff-insp-prev" onclick="changeStaffInspPage(-1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                <i class="fa-solid fa-chevron-left"></i> Trước
                            </button>
                            <div id="staff-insp-page-buttons" style="display:flex; gap:4px;"></div>
                            <button type="button" class="btn btn-sm btn-outline" id="staff-insp-next" onclick="changeStaffInspPage(1)" style="background:#fff; border-color:#93c5fd; color:#1e40af;">
                                Sau <i class="fa-solid fa-chevron-right"></i>
                            </button>
                        </div>
                    </div>
                </section>
            </c:if>

`;

    const oldStaffDueBlockStart = `            <c:if test="\${not empty dueSoon}">\n                <section class="due-box" aria-labelledby="due-title">`;

    if (content.includes(oldStaffDueBlockStart)) {
        content = content.replace(
            oldStaffDueBlockStart,
            staffInspectionDueBox + oldStaffDueBlockStart
        );
        console.log('staff-maintenance.jsp: inserted staffInspectionDueBox');
    }

    // 3. Insert Modal Cập nhật đăng kiểm for Staff
    const staffInspectionModalHtml = `
<!-- Modal Cập nhật hạn đăng kiểm xe cho Staff -->
<div id="modal-update-inspection" class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-insp-title">
    <div class="modal-box" style="max-width:520px;">
        <div class="modal-header">
            <h3 id="modal-insp-title">
                <i class="fa-solid fa-id-card text-blue-600"></i> Cập nhật hạn đăng kiểm xe
            </h3>
            <button type="button" class="modal-close-btn" onclick="closeModal('modal-update-inspection')">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>
        <form method="post" action="\${pageContext.request.contextPath}/staff/maintenance" style="display:flex; flex-direction:column; flex:1; overflow:hidden; margin:0;">
            <input type="hidden" name="csrf" value="\${csrf}">
            <input type="hidden" name="action" value="updateInspection">
            <input type="hidden" name="f_status" value="\${status}"><input type="hidden" name="f_q" value="<c:out value='\${q}'/>">

            <div class="modal-body" style="display:flex; flex-direction:column; gap:16px;">
                <div class="form-group">
                    <label for="insp-vehicle-id">Xe đưa đi đăng kiểm <span style="color:#ef4444;">*</span></label>
                    <select id="insp-vehicle-id" name="vehicleId" class="form-control" required onchange="onInspVehicleChange(this.value)">
                        <option value="">-- Chọn xe --</option>
                        <c:forEach items="\${vehicles}" var="v">
                            <option value="\${v.VehicleId}" data-plate="<c:out value='\${v.LicensePlate}'/>" data-model="<c:out value='\${v.ModelName}'/>" data-insp="<fmt:formatDate value='\${v.InspectionDate}' pattern='yyyy-MM-dd'/>">
                                <c:out value="\${v.LicensePlate}"/> - <c:out value="\${v.ModelName}"/> (Hạn cũ: <fmt:formatDate value="\${v.InspectionDate}" pattern="dd/MM/yyyy"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div id="insp-current-info" style="display:none; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 14px; font-size:13px;">
                    <div>Hạn đăng kiểm hiện tại: <strong id="insp-current-date-text">--</strong></div>
                </div>

                <div class="form-group">
                    <label for="insp-new-date">Hạn đăng kiểm mới (trên tem kiểm định) <span style="color:#ef4444;">*</span></label>
                    <div style="display:flex; gap:8px; margin-bottom:8px; flex-wrap:wrap; align-items:center;">
                        <span style="font-size:12px; color:#64748b;">Chọn nhanh:</span>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(6)">+6 tháng</button>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(12)">+12 tháng (1 năm)</button>
                        <button type="button" class="btn btn-outline btn-sm" onclick="setInspQuickDate(24)">+24 tháng (2 năm)</button>
                    </div>
                    <input type="date" id="insp-new-date" name="newInspectionDate" class="form-control" required min="\${today}">
                    <div class="hint">Nhập chính xác ngày hết hạn ghi trên Giấy chứng nhận và Tem kiểm định vừa cấp.</div>
                </div>

                <div class="form-group">
                    <label for="insp-cost">Chi phí đăng kiểm &amp; phí bảo trì đường bộ (VNĐ)</label>
                    <input type="text" id="insp-cost" name="cost" class="form-control" placeholder="VD: 340.000 hoặc để trống nếu 0đ" oninput="formatVndInput(this)">
                    <div class="hint">Chi phí này sẽ được tự động đồng bộ vào Báo cáo chi phí kỹ thuật của Quản lý.</div>
                </div>

                <div class="form-group">
                    <label for="insp-note">Trạm đăng kiểm &amp; Ghi chú nghiệm thu</label>
                    <input type="text" id="insp-note" name="note" class="form-control" maxlength="200" placeholder="VD: Trung tâm đăng kiểm 29-03V Láng Thượng - Đã dán tem mới">
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modal-update-inspection')">Hủy</button>
                <button type="submit" class="btn btn-primary"><i class="fa-solid fa-check"></i> Xác nhận &amp; Lưu hạn đăng kiểm</button>
            </div>
        </form>
    </div>
</div>
`;

    const oldEndCreateModal = `<!-- Modal Tạo lịch / Bảo dưỡng đột xuất -->`;
    if (content.includes(oldEndCreateModal)) {
        content = content.replace(oldEndCreateModal, staffInspectionModalHtml + '\n' + oldEndCreateModal);
        console.log('staff-maintenance.jsp: inserted staffInspectionModalHtml');
    }

    // 4. JavaScript for Staff Inspection
    const staffJs = `
    // === ĐĂNG KIỂM XE (STAFF) ===
    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;
        var sel = document.getElementById('insp-vehicle-id');
        if (sel && vehicleId) {
            sel.value = vehicleId;
            onInspVehicleChange(vehicleId);
        }
        if (currentInspDate) {
            var infoBox = document.getElementById('insp-current-info');
            var textElem = document.getElementById('insp-current-date-text');
            if (infoBox && textElem) {
                infoBox.style.display = 'block';
                var parts = currentInspDate.split('-');
                textElem.innerText = (parts.length === 3) ? (parts[2] + '/' + parts[1] + '/' + parts[0]) : currentInspDate;
            }
        }
        modal.classList.add('open');
    }

    function onInspVehicleChange(vehicleId) {
        var sel = document.getElementById('insp-vehicle-id');
        var opt = sel ? sel.options[sel.selectedIndex] : null;
        var inspDate = opt ? opt.getAttribute('data-insp') : '';
        var infoBox = document.getElementById('insp-current-info');
        var textElem = document.getElementById('insp-current-date-text');
        if (infoBox && textElem) {
            if (inspDate) {
                infoBox.style.display = 'block';
                var parts = inspDate.split('-');
                textElem.innerText = (parts.length === 3) ? (parts[2] + '/' + parts[1] + '/' + parts[0]) : inspDate;
            } else {
                infoBox.style.display = 'none';
            }
        }
    }

    function setInspQuickDate(months) {
        var input = document.getElementById('insp-new-date');
        if (!input) return;
        var d = new Date();
        d.setMonth(d.getMonth() + months);
        var yyyy = d.getFullYear();
        var mm = String(d.getMonth() + 1).padStart(2, '0');
        var dd = String(d.getDate()).padStart(2, '0');
        input.value = yyyy + '-' + mm + '-' + dd;
    }

    function formatVndInput(input) {
        var num = input.value.replace(/[^0-9]/g, '');
        input.value = num ? Number(num).toLocaleString('vi-VN') : '';
    }

    // Phân trang 5 hàng / trang cho khối ĐĂNG KIỂM (Staff)
    var currentStaffInspPage = 1;
    var staffInspPageSize = 5;
    var staffInspItems = Array.from(document.querySelectorAll('.staff-insp-item'));
    var totalStaffInspItems = staffInspItems.length;
    var totalStaffInspPages = Math.ceil(totalStaffInspItems / staffInspPageSize);

    function renderStaffInspPage(page) {
        if (totalStaffInspItems === 0) return;
        currentStaffInspPage = Math.max(1, Math.min(page, totalStaffInspPages));
        var start = (currentStaffInspPage - 1) * staffInspPageSize;
        var end = Math.min(start + staffInspPageSize, totalStaffInspItems);

        staffInspItems.forEach(function(item, idx) {
            item.style.display = (idx >= start && idx < end) ? 'flex' : 'none';
        });

        var rangeEl = document.getElementById('staff-insp-range');
        if (rangeEl) rangeEl.textContent = (start + 1) + ' - ' + end;

        var prevBtn = document.getElementById('staff-insp-prev');
        var nextBtn = document.getElementById('staff-insp-next');
        if (prevBtn) prevBtn.disabled = (currentStaffInspPage === 1);
        if (nextBtn) nextBtn.disabled = (currentStaffInspPage === totalStaffInspPages);

        var btnsContainer = document.getElementById('staff-insp-page-buttons');
        if (btnsContainer) {
            btnsContainer.innerHTML = '';
            for (var i = 1; i <= totalStaffInspPages; i++) {
                (function(pageIdx) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-sm ' + (pageIdx === currentStaffInspPage ? 'btn-primary' : 'btn-outline');
                    btn.style.padding = '4px 10px';
                    btn.style.minWidth = '32px';
                    btn.textContent = pageIdx;
                    btn.onclick = function() { renderStaffInspPage(pageIdx); };
                    btnsContainer.appendChild(btn);
                })(i);
            }
        }
    }

    function changeStaffInspPage(delta) {
        renderStaffInspPage(currentStaffInspPage + delta);
    }
`;

    // Insert staffJs before closing script
    const oldDomReady = `    document.addEventListener('DOMContentLoaded', function() {
        if (totalStaffDueItems > 0) renderStaffDuePage(1);
        if (totalStaffRecordRows > 0) renderStaffRecordPage(1);
    });`;

    const newDomReady = staffJs + `\n    document.addEventListener('DOMContentLoaded', function() {
        if (totalStaffInspItems > 0) renderStaffInspPage(1);
        if (totalStaffDueItems > 0) renderStaffDuePage(1);
        if (totalStaffRecordRows > 0) renderStaffRecordPage(1);
    });`;

    if (content.includes(oldDomReady)) {
        content = content.replace(oldDomReady, newDomReady);
        console.log('staff-maintenance.jsp: inserted staffJs and updated DOMContentLoaded');
    }

    if (isCRLF) content = content.replace(/\n/g, '\r\n');
    fs.writeFileSync(file, content, 'utf8');
    console.log('Successfully written staff-maintenance.jsp');
}
