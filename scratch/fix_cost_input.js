const fs = require('fs');

function updateFile(path, updater) {
    let content = fs.readFileSync(path, 'utf8');
    const isCRLF = content.includes('\r\n');
    content = content.replace(/\r\n/g, '\n');
    content = updater(content);
    if (isCRLF) content = content.replace(/\n/g, '\r\n');
    fs.writeFileSync(path, content, 'utf8');
    console.log('Updated ' + path);
}

// 1. staff-maintenance.jsp
updateFile('src/main/webapp/WEB-INF/views/staff/staff-maintenance.jsp', c => {
    const oldHtml = `                <div class="form-group">
                    <label for="insp-cost">Chi phí đăng kiểm &amp; phí bảo trì đường bộ (VNĐ)</label>
                    <input type="text" id="insp-cost" name="cost" class="form-control" placeholder="VD: 340.000 hoặc để trống nếu 0đ" oninput="formatVndInput(this)">
                    <div class="hint">Chi phí này sẽ được tự động đồng bộ vào Báo cáo chi phí kỹ thuật của Quản lý.</div>
                </div>`;

    const newHtml = `                <div class="form-group">
                    <label for="insp-cost">Chi phí đăng kiểm &amp; phí bảo trì đường bộ</label>
                    <div style="position:relative;">
                        <input type="number" id="insp-cost" name="cost" class="form-control" min="0" step="1000" placeholder="VD: 340000 hoặc để trống nếu 0đ" oninput="updateInspCostPreview(this)">
                        <span style="position:absolute; right:12px; top:50%; transform:translateY(-50%); color:#64748b; font-size:12px; font-weight:700; pointer-events:none;">VNĐ</span>
                    </div>
                    <div id="insp-cost-preview" class="hint" style="font-size:12px; color:#2563eb; font-weight:600; margin-top:4px;"></div>
                    <div class="hint" style="font-size:12px; color:#64748b; margin-top:2px;">Chi phí này sẽ được tự động đồng bộ vào Báo cáo chi phí kỹ thuật của Quản lý.</div>
                </div>`;

    if (c.includes(oldHtml)) {
        c = c.replace(oldHtml, newHtml);
    } else {
        console.error('staff-maintenance.jsp: oldHtml not found');
    }

    const oldFn = `    function formatVndInput(input) {
        var num = input.value.replace(/[^0-9]/g, '');
        input.value = num ? Number(num).toLocaleString('vi-VN') : '';
    }`;

    const newFn = `    function updateInspCostPreview(input) {
        var preview = document.getElementById('insp-cost-preview');
        if (!preview) return;
        var val = input.value ? Number(input.value) : 0;
        if (val > 0) {
            preview.textContent = '= ' + val.toLocaleString('vi-VN') + ' VNĐ';
        } else {
            preview.textContent = '';
        }
    }`;

    if (c.includes(oldFn)) {
        c = c.replace(oldFn, newFn);
    } else {
        console.error('staff-maintenance.jsp: oldFn not found');
    }

    // Also clear preview when opening modal
    const oldOpen = `    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;`;

    const newOpen = `    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;
        var costInp = document.getElementById('insp-cost');
        if (costInp) costInp.value = '';
        var costPrev = document.getElementById('insp-cost-preview');
        if (costPrev) costPrev.textContent = '';`;

    if (c.includes(oldOpen)) {
        c = c.replace(oldOpen, newOpen);
    }

    return c;
});

// 2. manager-maintenance.jsp
updateFile('src/main/webapp/views/manager/manager-maintenance.jsp', c => {
    const oldHtml = `                <div class="form-group">
                    <label class="field" for="insp-cost">Chi phí đăng kiểm &amp; phí đường bộ (VNĐ)</label>
                    <input type="text" id="insp-cost" name="cost" class="form-control" placeholder="VD: 340.000 hoặc để trống nếu 0đ" oninput="formatVndInput(this)">
                    <span class="hint" style="font-size:12px; color:#64748b; margin-top:4px; display:block;">
                        Chi phí này sẽ được ghi nhận vào báo cáo tài chính bảo dưỡng kỹ thuật.
                    </span>
                </div>`;

    const newHtml = `                <div class="form-group">
                    <label class="field" for="insp-cost">Chi phí đăng kiểm &amp; phí đường bộ</label>
                    <div style="position:relative;">
                        <input type="number" id="insp-cost" name="cost" class="form-control" min="0" step="1000" placeholder="VD: 340000 hoặc để trống nếu 0đ" oninput="updateInspCostPreview(this)">
                        <span style="position:absolute; right:12px; top:50%; transform:translateY(-50%); color:#64748b; font-size:12px; font-weight:700; pointer-events:none;">VNĐ</span>
                    </div>
                    <div id="insp-cost-preview" class="hint" style="font-size:12px; color:#2563eb; font-weight:600; margin-top:4px;"></div>
                    <span class="hint" style="font-size:12px; color:#64748b; margin-top:2px; display:block;">
                        Chi phí này sẽ được ghi nhận vào báo cáo tài chính bảo dưỡng kỹ thuật.
                    </span>
                </div>`;

    if (c.includes(oldHtml)) {
        c = c.replace(oldHtml, newHtml);
    } else {
        console.error('manager-maintenance.jsp: oldHtml not found');
    }

    const oldFn = `    function formatVndInput(input) {
        var num = input.value.replace(/[^0-9]/g, '');
        input.value = num ? Number(num).toLocaleString('vi-VN') : '';
    }`;

    const newFn = `    function updateInspCostPreview(input) {
        var preview = document.getElementById('insp-cost-preview');
        if (!preview) return;
        var val = input.value ? Number(input.value) : 0;
        if (val > 0) {
            preview.textContent = '= ' + val.toLocaleString('vi-VN') + ' VNĐ';
        } else {
            preview.textContent = '';
        }
    }`;

    if (c.includes(oldFn)) {
        c = c.replace(oldFn, newFn);
    } else {
        console.error('manager-maintenance.jsp: oldFn not found');
    }

    const oldOpen = `    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;`;

    const newOpen = `    function openInspectionModal(vehicleId, plate, model, currentInspDate) {
        var modal = document.getElementById('modal-update-inspection');
        if (!modal) return;
        var costInp = document.getElementById('insp-cost');
        if (costInp) costInp.value = '';
        var costPrev = document.getElementById('insp-cost-preview');
        if (costPrev) costPrev.textContent = '';`;

    if (c.includes(oldOpen)) {
        c = c.replace(oldOpen, newOpen);
    }

    return c;
});
