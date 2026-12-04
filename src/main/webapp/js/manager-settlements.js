/**
 * Manager Settlements & Complete Contract Scripts
 * Thiết kế giao diện chi tiết Hợp đồng Đóng theo tiêu chuẩn Ban Giám đốc (Admin View)
 */

var currentModalState = {
    hasReturn: false,
    pendingCases: 0,
    isSettled: false,
    refundAmount: 0,
    extraCompensationNeeded: 0
};

function formatVND(num) {
    if (num === null || num === undefined || isNaN(Number(num))) return '0 VNĐ';
    return Number(num).toLocaleString('vi-VN') + ' VNĐ';
}

function formatDateTime(str) {
    if (!str) return 'Chưa ghi nhận';
    try {
        var d = new Date(str);
        if (isNaN(d.getTime())) return str.substring(0, 19).replace('T', ' ');
        var pad = function(n) { return n < 10 ? '0' + n : n; };
        return pad(d.getDate()) + '/' + pad(d.getMonth() + 1) + '/' + d.getFullYear() + ' ' + pad(d.getHours()) + ':' + pad(d.getMinutes());
    } catch (e) {
        return str;
    }
}

function resolveImageUrl(url, bookingId) {
    if (!url) return '';
    if (url.indexOf('http://') === 0 || url.indexOf('https://') === 0 || url.indexOf('data:') === 0) {
        return url;
    }
    var ctx = window.contextPath || '';
    if (url.indexOf('handover/') === 0) {
        return ctx + '/staff/handover-evidence/image?bookingId=' + (bookingId || '') + '&key=' + encodeURIComponent(url);
    }
    return ctx + (url.indexOf('/') === 0 ? '' : '/') + url;
}

function translateAngle(angle) {
    switch (angle) {
        case 'Front': return 'Đầu xe (Trước)';
        case 'Rear': return 'Đuôi xe (Sau)';
        case 'LeftSide': return 'Sườn xe bên trái';
        case 'RightSide': return 'Sườn xe bên phải';
        case 'Dashboard': return 'Mặt ODO / Taplo';
        case 'Interior': return 'Nội thất xe';
        case 'DamageDetail': return 'Vết xước chi tiết';
        default: return angle || 'Ảnh kiểm tra';
    }
}

function translateDamageType(type) {
    switch (type) {
        case 'Scratch': return 'Trầy xước thân vỏ / Sơn';
        case 'Collision': return 'Va chạm / Móp méo thân vỏ xe';
        case 'TirePuncture': return 'Thủng / Nổ / Hư hại lốp xe';
        case 'MechanicalBreakdown': return 'Hư hỏng động cơ / Cơ khí';
        case 'LostKey': return 'Mất chìa khóa thông minh / Giấy tờ';
        case 'Other': return 'Tổn thất khác';
        default: return type || 'Tổn thất';
    }
}

function translateChargeType(type) {
    switch (type) {
        case 'LateReturnFee': return 'Phí trả xe trễ hạn (Late Return Fee)';
        case 'FuelShortageFee': return 'Phí bù hao hụt nhiên liệu (Fuel Fee)';
        case 'CleaningFee': return 'Phụ phí vệ sinh đặc biệt (Cleaning Fee)';
        case 'SmokingViolationFee': return 'Phạt vi phạm hút thuốc (Smoking Fee)';
        case 'Other': return 'Phí đường bộ VETC / Khác (Toll & Other)';
        default: return type || 'Phụ phí phát sinh';
    }
}

function openDamageLightbox(url, caption) {
    var lightbox = document.getElementById('damagePhotoLightbox');
    var img = document.getElementById('lightboxImg');
    var cap = document.getElementById('lightboxCaption');
    if (lightbox && img) {
        img.src = url;
        if (cap) cap.textContent = caption || 'Hình ảnh kiểm tra thực tế';
        lightbox.style.display = 'flex';
    }
}

function closeDamageLightbox() {
    var lightbox = document.getElementById('damagePhotoLightbox');
    if (lightbox) {
        lightbox.style.display = 'none';
    }
}

/**
 * 1. Render Chi tiết xe lúc giao (PreHandover / Check-in)
 * Quy định chuẩn: Chỉ chốt ODO và kiểm tra tiêu chuẩn xe > 10% pin/nhiên liệu (không theo dõi % chi tiết)
 */
function renderPreHandoverDetails(data) {
    var container = document.getElementById('contentPreHandover');
    var badge = document.getElementById('badgePreStatus');
    if (!container) return;

    var pre = data.preHandover;
    var b = data.booking || {};
    var bookingId = b.bookingId;

    if (!pre) {
        if (badge) {
            badge.style.background = '#fef3c7';
            badge.style.color = '#b45309';
            badge.style.borderColor = '#fde68a';
            badge.innerHTML = '<i class="fa-solid fa-clock"></i> Chưa bàn giao xe';
        }
        container.innerHTML = '<div style="background:#fffbeb; border:1px solid #fde68a; border-radius:8px; padding:12px 16px; color:#b45309; font-size:13px;">' +
            '<i class="fa-solid fa-triangle-exclamation"></i> Phương tiện chưa thực hiện biên bản bàn giao xe (Check-in).' +
            '</div>';
        return;
    }

    if (badge) {
        badge.style.background = '#ecfdf5';
        badge.style.color = '#059669';
        badge.style.borderColor = '#a7f3d0';
        badge.innerHTML = '<i class="fa-solid fa-circle-check"></i> Đã bàn giao xe';
    }

    var html = '';
    // 3 KPI Cards (Bỏ mức nhiên liệu/pin theo quy định mới)
    html += '<div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:12px; margin-bottom:14px;">' +
        '  <div style="background:#eff6ff; border:1px solid #dbeafe; border-radius:8px; padding:12px 14px;">' +
        '    <span style="font-size:11.5px; color:#1e40af; font-weight:600; display:block;">Nhân viên giao xe:</span>' +
        '    <strong style="font-size:13.5px; color:#0f172a; display:block; margin-top:2px;"><i class="fa-solid fa-user-gear text-blue-600" style="margin-right:4px;"></i>' + (pre.staffName || 'Nhân viên trạm') + '</strong>' +
        '  </div>' +
        '  <div style="background:#eff6ff; border:1px solid #dbeafe; border-radius:8px; padding:12px 14px;">' +
        '    <span style="font-size:11.5px; color:#1e40af; font-weight:600; display:block;">Thời gian bàn giao:</span>' +
        '    <strong style="font-size:13.5px; color:#0f172a; display:block; margin-top:2px; font-family:monospace;">' + formatDateTime(pre.inspectedAt) + '</strong>' +
        '  </div>' +
        '  <div style="background:#eff6ff; border:1px solid #dbeafe; border-radius:8px; padding:12px 14px;">' +
        '    <span style="font-size:11.5px; color:#1e40af; font-weight:600; display:block;">Số ODO lúc giao:</span>' +
        '    <strong style="font-size:14px; color:#1d4ed8; display:block; margin-top:2px; font-family:monospace;">' + (pre.odo ? Number(pre.odo).toLocaleString('vi-VN') + ' km' : '0 km') + '</strong>' +
        '  </div>' +
        '</div>';

    // Detailed Condition Checklist (2 boxes)
    html += '<div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:12px;">' +
        '  <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 12px;">' +
        '    <div style="font-size:11.5px; font-weight:700; color:#475569; text-transform:uppercase; margin-bottom:4px;"><i class="fa-solid fa-car-side text-blue-600" style="margin-right:4px;"></i> Ngoại thất lúc giao:</div>' +
        '    <div style="font-size:12.5px; color:#1e293b; line-height:1.4;">' + (pre.exterior || 'Xe nguyên vẹn, sạch sẽ, lốp và đèn chiếu sáng hoạt động tốt.') + '</div>' +
        '  </div>' +
        '  <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 12px;">' +
        '    <div style="font-size:11.5px; font-weight:700; color:#475569; text-transform:uppercase; margin-bottom:4px;"><i class="fa-solid fa-chair text-indigo-600" style="margin-right:4px;"></i> Nội thất & trang thiết bị lúc giao:</div>' +
        '    <div style="font-size:12.5px; color:#1e293b; line-height:1.4;">' + (pre.interior || 'Nội thất tinh tươm, điều hòa mát sâu, đầy đủ phụ kiện cứu hộ.') + '</div>' +
        '  </div>' +
        '</div>';

    // Existing Damage Box
    html += '<div style="background:#fffbeb; border:1px solid #fde68a; border-radius:8px; padding:10px 12px; margin-bottom:12px;">' +
        '  <div style="font-size:11.5px; font-weight:700; color:#92400e; text-transform:uppercase; margin-bottom:4px;"><i class="fa-solid fa-triangle-exclamation text-amber-600" style="margin-right:4px;"></i> Hư hại / Vết trầy xước có sẵn trước khi giao:</div>' +
        '  <div style="font-size:12.5px; color:#78350f; line-height:1.4;">' + (pre.existingDamage || 'Không có vết trầy xước hay móp méo có sẵn nào được ghi nhận.') + '</div>' +
        '</div>';

    // Angle photos
    if (pre.images && pre.images.length > 0) {
        html += '<div style="margin-bottom:12px;">' +
            '  <div style="font-size:12px; font-weight:700; color:#475569; margin-bottom:6px; display:flex; align-items:center; gap:6px;">' +
            '    <i class="fa-solid fa-camera text-blue-600"></i> Bộ ảnh kiểm tra lúc giao xe (' + pre.images.length + ' góc chụp - nhấn ảnh để phóng to):' +
            '  </div>' +
            '  <div class="damage-thumbnail-grid">';
        pre.images.forEach(function (img) {
            var fullUrl = resolveImageUrl(img.url, bookingId);
            var safeCap = (translateAngle(img.angle)).replace(/'/g, "\\'");
            html += '<div class="damage-thumb-item" onclick="openDamageLightbox(\'' + fullUrl + '\', \'Ảnh bàn giao: ' + safeCap + '\')" title="Nhấn để phóng to ảnh">' +
                '  <img src="' + fullUrl + '" alt="' + safeCap + '" onerror="this.onerror=null; this.src=\'https://placehold.co/100x100?text=' + encodeURIComponent(img.angle || 'Giao') + '\';">' +
                '  <div class="thumb-zoom-icon"><i class="fa-solid fa-magnifying-glass-plus"></i></div>' +
                '</div>';
        });
        html += '  </div>' +
            '</div>';
    }

    // Customer signature at handover
    var sigHtml = '<strong>' + (pre.customerSignature || 'Đã ký xác nhận') + '</strong>';
    if (pre.customerSignature && (pre.customerSignature.indexOf('.png') !== -1 || pre.customerSignature.indexOf('uploads/') !== -1 || pre.customerSignature.indexOf('handover/') !== -1 || pre.customerSignature.indexOf('data:') === 0)) {
        var sigSrc = resolveImageUrl(pre.customerSignature, bookingId);
        sigHtml = '<img src="' + sigSrc + '" style="max-height:36px; vertical-align:middle; background:#fff; padding:2px 8px; border-radius:4px; border:1px solid #cbd5e1;" alt="Chữ ký" onerror="this.onerror=null; this.outerHTML=\'<strong>Đã ký xác nhận</strong>\';">';
    }
    html += '<div style="border-top:1px dashed #cbd5e1; padding-top:10px; font-size:12px; color:#475569; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">' +
        '  <div><i class="fa-solid fa-signature text-blue-600" style="margin-right:4px;"></i> Chữ ký khách lúc nhận xe: ' + sigHtml + '</div>' +
        '  <div style="color:#059669; font-weight:600;"><i class="fa-solid fa-circle-check" style="margin-right:4px;"></i> Đã xác nhận biên bản bàn giao</div>' +
        '</div>';

    container.innerHTML = html;
}

/**
 * 2. Render Chi tiết xe lúc trả (ReturnReport / Check-out)
 * Quy định chuẩn: Chỉ chốt ODO và tính quãng đường đã đi (không theo dõi % chi tiết mức nhiên liệu/pin)
 */
function renderReturnDetails(data) {
    var container = document.getElementById('contentReturn');
    var badge = document.getElementById('badgeReturnStatus');
    if (!container) return;

    var ret = data.returnInspection;
    var pre = data.preHandover;
    var b = data.booking || {};
    var bookingId = b.bookingId;

    if (!ret) {
        if (badge) {
            badge.style.background = '#fef2f2';
            badge.style.color = '#dc2626';
            badge.style.borderColor = '#fecaca';
            badge.innerHTML = '<i class="fa-solid fa-clock"></i> Chưa nghiệm thu trả xe';
        }
        container.innerHTML = '<div style="background:#fef2f2; border:1px solid #fecaca; border-radius:8px; padding:12px 16px; color:#991b1b; font-size:13px;">' +
            '<i class="fa-solid fa-triangle-exclamation"></i> Xe chưa có biên bản nghiệm thu trả xe tại trạm. Nhân viên trạm cần lập biên bản nghiệm thu trước khi đóng hợp đồng.' +
            '</div>';
        return;
    }

    if (badge) {
        badge.style.background = '#ecfdf5';
        badge.style.color = '#059669';
        badge.style.borderColor = '#a7f3d0';
        badge.innerHTML = '<i class="fa-solid fa-circle-check"></i> Đã thu hồi xe';
    }

    var kmDriven = b.kmDriven || (pre && ret.odo && pre.odo ? (ret.odo - pre.odo) : 0);

    var html = '';
    // 3 KPI Cards (Bỏ mức nhiên liệu/pin theo quy định mới)
    html += '<div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:12px; margin-bottom:14px;">' +
        '  <div style="background:#ecfdf5; border:1px solid #d1fae5; border-radius:8px; padding:12px 14px;">' +
        '    <span style="font-size:11.5px; color:#065f46; font-weight:600; display:block;">Nhân viên nhận xe:</span>' +
        '    <strong style="font-size:13.5px; color:#0f172a; display:block; margin-top:2px;"><i class="fa-solid fa-user-check text-emerald-600" style="margin-right:4px;"></i>' + (ret.staffName || 'Nhân viên trạm') + '</strong>' +
        '  </div>' +
        '  <div style="background:#ecfdf5; border:1px solid #d1fae5; border-radius:8px; padding:12px 14px;">' +
        '    <span style="font-size:11.5px; color:#065f46; font-weight:600; display:block;">Thời gian nhận lại thực tế:</span>' +
        '    <strong style="font-size:13.5px; color:#0f172a; display:block; margin-top:2px; font-family:monospace;">' + formatDateTime(ret.inspectedAt) + '</strong>' +
        '  </div>' +
        '  <div style="background:#ecfdf5; border:1px solid #d1fae5; border-radius:8px; padding:12px 14px;">' +
        '    <span style="font-size:11.5px; color:#065f46; font-weight:600; display:block;">Số ODO lúc nhận lại:</span>' +
        '    <strong style="font-size:14px; color:#059669; display:block; margin-top:2px; font-family:monospace;">' + (ret.odo ? Number(ret.odo).toLocaleString('vi-VN') + ' km' : '0 km') + '</strong>' +
        '  </div>' +
        '</div>';

    // Trip Calculation Banner (Tổng kết quãng đường di chuyển thực tế)
    html += '<div style="background:#f0fdf4; border:1px solid #bbf7d0; border-radius:8px; padding:12px 16px; margin-bottom:12px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">' +
        '  <div style="display:flex; align-items:center; gap:10px;">' +
        '    <div style="width:36px; height:36px; border-radius:50%; background:#16a34a; color:#fff; display:flex; align-items:center; justify-content:center; font-size:16px;">' +
        '      <i class="fa-solid fa-route"></i>' +
        '    </div>' +
        '    <div>' +
        '      <span style="font-size:11px; text-transform:uppercase; font-weight:700; color:#166534; display:block;">Tổng quãng đường di chuyển thực tế:</span>' +
        '      <span style="font-size:12.5px; color:#475569;">Từ ODO giao <strong>' + (pre && pre.odo ? Number(pre.odo).toLocaleString('vi-VN') + ' km' : '0 km') + '</strong> đến ODO trả <strong>' + (ret.odo ? Number(ret.odo).toLocaleString('vi-VN') + ' km' : '0 km') + '</strong></span>' +
        '    </div>' +
        '  </div>' +
        '  <div style="text-align:right;">' +
        '    <span style="font-size:11px; text-transform:uppercase; font-weight:700; color:#166534; display:block;">Đã đi:</span>' +
        '    <span style="font-size:17px; font-weight:800; color:#15803d; font-family:monospace;">+' + Number(kmDriven).toLocaleString('vi-VN') + ' km</span>' +
        '  </div>' +
        '</div>';

    // Detailed Condition Checklist (2 boxes)
    var extStatusHtml = ret.exterior === 'Damaged'
        ? '<span style="color:#dc2626; font-weight:700;"><i class="fa-solid fa-triangle-exclamation"></i> Có tổn thất mới</span>'
        : '<span style="color:#16a34a; font-weight:700;"><i class="fa-solid fa-check"></i> Bình thường / Đạt chuẩn</span>';

    var intStatusHtml = ret.interior === 'Clean'
        ? '<span style="color:#16a34a; font-weight:700;"><i class="fa-solid fa-check"></i> Sạch sẽ</span>'
        : '<span style="color:#d97706; font-weight:700;"><i class="fa-solid fa-broom"></i> Cần vệ sinh lại</span>';

    html += '<div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:12px;">' +
        '  <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 12px;">' +
        '    <div style="font-size:11.5px; font-weight:700; color:#475569; text-transform:uppercase; margin-bottom:4px;"><i class="fa-solid fa-car-side text-emerald-600" style="margin-right:4px;"></i> Ngoại thất lúc trả xe:</div>' +
        '    <div style="font-size:12.5px; color:#1e293b; line-height:1.4;">' + extStatusHtml + '</div>' +
        '  </div>' +
        '  <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:10px 12px;">' +
        '    <div style="font-size:11.5px; font-weight:700; color:#475569; text-transform:uppercase; margin-bottom:4px;"><i class="fa-solid fa-chair text-emerald-600" style="margin-right:4px;"></i> Khoang nội thất & vệ sinh:</div>' +
        '    <div style="font-size:12.5px; color:#1e293b; line-height:1.4;">' + intStatusHtml + '</div>' +
        '  </div>' +
        '</div>';

    // Existing / New Damage Note Box
    if (ret.existingDamage) {
        html += '<div style="background:#fff1f2; border:1px solid #fecdd3; border-radius:8px; padding:10px 12px; margin-bottom:12px;">' +
            '  <div style="font-size:11.5px; font-weight:700; color:#9f1239; text-transform:uppercase; margin-bottom:4px;"><i class="fa-solid fa-triangle-exclamation text-rose-600" style="margin-right:4px;"></i> Ghi nhận tổn thất phát sinh lúc trả xe:</div>' +
            '  <div style="font-size:12.5px; color:#881337; line-height:1.4;">' + ret.existingDamage + '</div>' +
            '</div>';
    }

    // Angle photos at Return
    if (ret.images && ret.images.length > 0) {
        html += '<div style="margin-bottom:12px;">' +
            '  <div style="font-size:12px; font-weight:700; color:#475569; margin-bottom:6px; display:flex; align-items:center; gap:6px;">' +
            '    <i class="fa-solid fa-camera text-emerald-600"></i> Bộ ảnh kiểm tra lúc thu hồi xe (' + ret.images.length + ' góc chụp - nhấn ảnh để phóng to):' +
            '  </div>' +
            '  <div class="damage-thumbnail-grid">';
        ret.images.forEach(function (img) {
            var fullUrl = resolveImageUrl(img.url, bookingId);
            var safeCap = (translateAngle(img.angle)).replace(/'/g, "\\'");
            html += '<div class="damage-thumb-item" onclick="openDamageLightbox(\'' + fullUrl + '\', \'Ảnh thu hồi: ' + safeCap + '\')" title="Nhấn để phóng to ảnh">' +
                '  <img src="' + fullUrl + '" alt="' + safeCap + '" onerror="this.onerror=null; this.src=\'https://placehold.co/100x100?text=' + encodeURIComponent(img.angle || 'Tra') + '\';">' +
                '  <div class="thumb-zoom-icon"><i class="fa-solid fa-magnifying-glass-plus"></i></div>' +
                '</div>';
        });
        html += '  </div>' +
            '</div>';
    }

    // Customer signature at return
    var cleanSigText = (ret.customerSignature && ret.customerSignature.indexOf('?') === -1) ? ret.customerSignature : 'Đã xác nhận nghiệm thu trả xe';
    var sigHtml = '<strong>' + cleanSigText + '</strong>';
    if (ret.customerSignature && (ret.customerSignature.indexOf('.png') !== -1 || ret.customerSignature.indexOf('uploads/') !== -1 || ret.customerSignature.indexOf('handover/') !== -1 || ret.customerSignature.indexOf('data:') === 0)) {
        var sigSrc = resolveImageUrl(ret.customerSignature, bookingId);
        sigHtml = '<img src="' + sigSrc + '" style="max-height:36px; vertical-align:middle; background:#fff; padding:2px 8px; border-radius:4px; border:1px solid #cbd5e1;" alt="Chữ ký" onerror="this.onerror=null; this.outerHTML=\'<strong>Đã ký xác nhận</strong>\';">';
    }
    html += '<div style="border-top:1px dashed #cbd5e1; padding-top:10px; font-size:12px; color:#475569; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">' +
        '  <div><i class="fa-solid fa-signature text-emerald-600" style="margin-right:4px;"></i> Chữ ký khách lúc trả xe: ' + sigHtml + '</div>' +
        '  <div style="color:#059669; font-weight:600;"><i class="fa-solid fa-circle-check" style="margin-right:4px;"></i> Đã xác nhận biên bản thu hồi</div>' +
        '</div>';

    container.innerHTML = html;
}

/**
 * 3. Render Sự cố & Hư hại phát sinh (Damages)
 */
function renderDamageDetails(data) {
    var container = document.getElementById('contentDamage');
    var badge = document.getElementById('badgeDamageStatus');
    if (!container) return;

    var cases = data.damageCases;
    var b = data.booking || {};
    var bookingId = b.bookingId;

    if (!cases || cases.length === 0) {
        if (badge) {
            badge.style.background = '#ecfdf5';
            badge.style.color = '#059669';
            badge.style.border = '1px solid #a7f3d0';
            badge.innerHTML = '<i class="fa-solid fa-shield-halved"></i> 0 sự cố - Xe an toàn';
        }
        container.innerHTML = '<div style="background:#f0fdf4; border:1px solid #bbf7d0; border-radius:8px; padding:14px 16px; color:#166534; display:flex; align-items:center; gap:12px;">' +
            '<i class="fa-solid fa-shield-halved" style="font-size:28px; color:#16a34a; flex-shrink:0;"></i>' +
            '<div>' +
            '<strong style="font-size:13.5px; display:block;">Hành trình an toàn - Xe nguyên vẹn (0 tổn thất)</strong>' +
            '<div style="font-size:12px; color:#15803d; margin-top:2px; line-height:1.4;">Khách hàng hoàn trả xe trong tình trạng an toàn, không phát sinh bất kỳ sự cố va chạm hay chi phí sửa chữa nào trong suốt thời gian thuê.</div>' +
            '</div>' +
            '</div>';
        return;
    }

    if (badge) {
        badge.style.background = '#fff1f2';
        badge.style.color = '#e11d48';
        badge.style.border = '1px solid #fecdd3';
        badge.innerHTML = '<i class="fa-solid fa-triangle-exclamation"></i> ' + cases.length + ' sự cố ghi nhận';
    }

    var html = '<div style="display:flex; flex-direction:column; gap:12px;">';
    cases.forEach(function (c) {
        var statusBadge = '';
        if (c.status === 'Pending') {
            statusBadge = '<span class="badge" style="background:#fef3c7; color:#b45309; padding:3px 9px; border-radius:4px; font-size:11.5px; font-weight:700;"><i class="fa-solid fa-hourglass-half"></i> Chờ Quản lý duyệt</span>';
        } else if (c.status === 'ManagerApproved') {
            statusBadge = '<span class="badge" style="background:#ecfdf5; color:#059669; padding:3px 9px; border-radius:4px; font-size:11.5px; font-weight:700;"><i class="fa-solid fa-circle-check"></i> Đã duyệt bồi thường</span>';
        } else {
            statusBadge = '<span class="badge" style="background:#f1f5f9; color:#475569; padding:3px 9px; border-radius:4px; font-size:11.5px; font-weight:700;">' + (c.status || '') + '</span>';
        }

        html += '<div style="border:1.5px solid #fecdd3; border-radius:8px; padding:14px; background:#fff1f2;">' +
            '<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px; flex-wrap:wrap; gap:6px;">' +
            '  <strong style="color:#be123c; font-size:13.5px;"><i class="fa-solid fa-car-burst"></i> Vụ việc #' + c.caseId + ' - ' + translateDamageType(c.incidentType) + '</strong>' +
            '  <div>' + statusBadge + '</div>' +
            '</div>' +
            '<p style="margin:0 0 8px 0; font-size:12.5px; color:#334155; line-height:1.5;"><strong>Mô tả tổn thất:</strong> ' + (c.description || 'Không có mô tả') + '</p>' +
            '<div style="display:flex; gap:16px; font-size:12.5px; margin-bottom:10px; background:#fff; padding:8px 12px; border-radius:6px; border:1px solid #fecdd3; flex-wrap:wrap;">' +
            '  <div>Chi phí ước tính: <strong style="color:#d97706;">' + formatVND(c.estimatedCost) + '</strong></div>' +
            '  <div>Số tiền duyệt bồi thường: <strong style="color:#dc2626; font-size:13.5px;">' + formatVND(c.approvedCost) + '</strong></div>' +
            '</div>';

        // Render gallery ảnh hư hại
        if (c.images && c.images.length > 0) {
            html += '<div style="margin-top:6px;">' +
                '  <span style="font-size:12px; font-weight:600; color:#475569; display:flex; align-items:center; gap:6px; margin-bottom:6px;">' +
                '    <i class="fa-solid fa-camera" style="color:#be123c;"></i> Ảnh hiện trường tổn thất (' + c.images.length + ' ảnh - nhấn vào ảnh để phóng to):' +
                '  </span>' +
                '  <div class="damage-thumbnail-grid">';

            c.images.forEach(function (img) {
                var fullUrl = resolveImageUrl(img.photoUrl, bookingId);
                var safeCap = (img.description || 'Ảnh tổn thất').replace(/'/g, "\\'");
                html += '<div class="damage-thumb-item" onclick="openDamageLightbox(\'' + fullUrl + '\', \'' + safeCap + '\')" title="Nhấn để phóng to ảnh">' +
                    '  <img src="' + fullUrl + '" alt="' + (img.description || 'Ảnh tổn thất') + '" onerror="this.onerror=null; this.src=\'https://placehold.co/100x100?text=Anh+ton+that\';">' +
                    '  <div class="thumb-zoom-icon"><i class="fa-solid fa-magnifying-glass-plus"></i></div>' +
                    '</div>';
            });

            html += '  </div>' +
                '</div>';
        } else {
            html += '<div style="font-size:12px; color:#94a3b8; font-style:italic;"><i class="fa-regular fa-image"></i> Chưa có ảnh hiện trường tổn thất đính kèm.</div>';
        }

        html += '</div>';
    });
    html += '</div>';
    container.innerHTML = html;
}

/**
 * 4. Render Tổng kết chi phí & Hoàn cọc tự động (Settlement)
 */
function renderSettlementDetails(data) {
    var container = document.getElementById('contentSettlement');
    if (!container) return;

    var s = data.settlement || {};
    var b = data.booking || {};
    var extraCharges = data.extraCharges || [];
    var totalExtraCharges = 0;
    extraCharges.forEach(function (ec) {
        totalExtraCharges += (parseFloat(ec.amount) || 0);
    });

    var cases = data.damageCases || [];
    var totalApprovedDamage = 0;
    cases.forEach(function (c) {
        if (c.status === 'ManagerApproved' || c.status === 'Settled') {
            totalApprovedDamage += (parseFloat(c.approvedCost) || 0);
        }
    });

    var initialDeposit = parseFloat(s.initialDeposit) || parseFloat(b.depositAmount) || 0;
    var deductedDamageFromDB = parseFloat(s.deductedDamage) || 0;
    var deductedDamage = totalApprovedDamage > 0 ? totalApprovedDamage : deductedDamageFromDB;
    var deductedChargesFromDB = parseFloat(s.deductedCharges) || 0;
    var otherCharges = totalExtraCharges > 0 ? totalExtraCharges : deductedChargesFromDB;

    var totalDeductions = deductedDamage + otherCharges;
    var netRefund = 0;
    var extraCompensationNeeded = 0;

    if (totalDeductions <= initialDeposit) {
        netRefund = initialDeposit - totalDeductions;
        extraCompensationNeeded = 0;
    } else {
        netRefund = 0;
        extraCompensationNeeded = totalDeductions - initialDeposit;
    }

    currentModalState.refundAmount = netRefund;
    currentModalState.extraCompensationNeeded = extraCompensationNeeded;

    var html = '<div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; padding:14px; font-size:13px;">' +
        '<div style="margin-bottom:12px; padding-bottom:8px; border-bottom:1px solid #e2e8f0; display:flex; justify-content:space-between; flex-wrap:wrap; gap:8px; align-items:center;">' +
        '  <div>' +
        '    <strong>Tổng chi phí tiền thuê:</strong> <span style="font-weight:700; color:#2563eb;">' + formatVND(b.totalAmount) + '</span>' +
        '  </div>' +
        '  <div><strong>Trạng thái hoàn cọc:</strong> <span class="badge" style="background:#ecfdf5; color:#059669; font-weight:700;"><i class="fa-solid fa-bolt"></i> Tự động hoàn qua cổng Napas 24/7</span></div>' +
        '</div>' +
        '<div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(140px, 1fr)); gap:10px; margin-bottom:12px;">' +
        '  <div style="background:#fff; padding:10px; border-radius:6px; border:1px solid #e2e8f0;">' +
        '    <span style="color:#64748b; font-size:11.5px; display:block;">1. Cọc ban đầu:</span>' +
        '    <strong style="font-size:13.5px; color:#0f172a;">' + formatVND(initialDeposit) + '</strong>' +
        '  </div>' +
        '  <div style="background:#fff; padding:10px; border-radius:6px; border:1px solid #e2e8f0;">' +
        '    <span style="color:#64748b; font-size:11.5px; display:block;">2. Trừ hư hại:</span>' +
        '    <strong style="font-size:13.5px; color:#dc2626;">-' + formatVND(deductedDamage) + '</strong>' +
        '  </div>' +
        '  <div style="background:#fff; padding:10px; border-radius:6px; border:1px solid #e2e8f0;">' +
        '    <span style="color:#64748b; font-size:11.5px; display:block;">3. Trừ phụ phí:</span>' +
        '    <strong style="font-size:13.5px; color:#d97706;">-' + formatVND(otherCharges) + '</strong>' +
        '  </div>' +
        '  <div style="background:#fff; padding:10px; border-radius:6px; border:1px solid #e2e8f0;">' +
        '    <span style="color:#64748b; font-size:11.5px; display:block;">4. Hoàn cọc tự động:</span>' +
        '    <strong style="font-size:13.5px; color:#16a34a;">' + formatVND(netRefund) + '</strong>' +
        '  </div>' +
        '</div>';

    // Hộp Thực tế hoàn cọc HOẶC Tiền đền bù cần bổ sung
    if (extraCompensationNeeded > 0) {
        html += '<div style="background:#fef2f2; padding:12px 14px; border-radius:6px; border:1.5px solid #fca5a5; margin-bottom:12px; display:flex; justify-content:space-between; align-items:center;">' +
            '  <div>' +
            '    <span style="color:#b91c1c; font-size:12.5px; display:block; font-weight:700;">' +
            '      <i class="fa-solid fa-triangle-exclamation"></i> Chi phí bồi thường vượt mức cọc:' +
            '    </span>' +
            '    <small style="color:#991b1b; font-size:11.5px;">Tổng thiệt hại và phụ phí vượt mức cọc ban đầu (' + formatVND(initialDeposit) + '). Khách hàng cần thanh toán bù số tiền này.</small>' +
            '  </div>' +
            '  <strong style="font-size:18px; color:#dc2626;">' + formatVND(extraCompensationNeeded) + '</strong>' +
            '</div>';
    } else {
        html += '<div style="background:#ecfdf5; padding:12px 14px; border-radius:6px; border:1.5px solid #a7f3d0; margin-bottom:12px; display:flex; justify-content:space-between; align-items:center;">' +
            '  <div>' +
            '    <span style="color:#047857; font-size:12.5px; display:block; font-weight:700;"><i class="fa-solid fa-circle-check"></i> Tiền cọc hoàn trả tự động cho khách:</span>' +
            '    <small style="color:#065f46; font-size:11.5px;">Hệ thống tự động kích hoạt chuyển tiền hoàn cọc qua Napas 24/7 / VNPay Payout sau khi khấu trừ tổn thất & phụ phí.</small>' +
            '  </div>' +
            '  <strong style="font-size:18px; color:#16a34a;">' + formatVND(netRefund) + '</strong>' +
            '</div>';
    }

    // Bảng kê chi tiết các khoản phụ thu phát sinh lúc thu hồi xe
    if (extraCharges.length > 0) {
        html += '<div style="margin-top:10px; margin-bottom:12px; background:#fff; border:1.5px solid #fed7aa; border-radius:8px; padding:12px;">' +
            '<div style="font-weight:700; color:#c2410c; margin-bottom:8px; font-size:13px; display:flex; align-items:center; gap:6px;">' +
            '  <i class="fa-solid fa-receipt"></i> Bảng kê chi tiết các khoản phụ phí phát sinh:' +
            '</div>' +
            '<table style="width:100%; border-collapse:collapse; font-size:12.5px;">' +
            '  <thead><tr style="background:#fff7ed; border-bottom:1px solid #fed7aa; text-align:left;">' +
            '    <th style="padding:6px 10px;">Khoản phụ phí</th>' +
            '    <th style="padding:6px 10px; text-align:right;">Số tiền</th>' +
            '    <th style="padding:6px 10px;">Ghi chú / Căn cứ tính</th>' +
            '  </tr></thead>' +
            '  <tbody>';
        extraCharges.forEach(function (ec) {
            var cleanDesc = (ec.description || 'Theo biên bản nghiệm thu trả xe')
                .replace(/\s*\(?(?:theo\s+quy\s+định\s+)?(?:UC|BR)[-\w\d]*\)?/gi, '')
                .trim();
            html += '<tr style="border-bottom:1px dashed #fed7aa;">' +
                '  <td style="padding:7px 10px; font-weight:600; color:#334155;">' + translateChargeType(ec.chargeType) + '</td>' +
                '  <td style="padding:7px 10px; text-align:right; color:#dc2626; font-weight:700;">' + formatVND(ec.amount) + '</td>' +
                '  <td style="padding:7px 10px; color:#64748b;">' + cleanDesc + '</td>' +
                '</tr>';
        });
        html += '  </tbody>' +
            '  <tfoot><tr style="background:#ffedd5; font-weight:700;">' +
            '    <td style="padding:7px 10px; color:#9a3412;">Tổng phụ phí khấu trừ:</td>' +
            '    <td style="padding:7px 10px; text-align:right; color:#ea580c; font-size:13.5px;">' + formatVND(totalExtraCharges) + '</td>' +
            '    <td style="padding:7px 10px; font-size:11.5px; color:#7c2d12;">Khấu trừ trực tiếp vào tiền cọc hoàn trả</td>' +
            '  </tr></tfoot>' +
            '</table>' +
            '</div>';
    }

    // Automated Process Notice Banner
    html += '<div style="background:#eff6ff; border:1px solid #bfdbfe; border-radius:8px; padding:10px 14px; font-size:12px; color:#1e40af; display:flex; align-items:center; gap:8px;">' +
        '  <i class="fa-solid fa-circle-info" style="color:#2563eb; font-size:15px; flex-shrink:0;"></i>' +
        '  <span>Đối soát tự động: Khấu trừ hư hại (' + formatVND(deductedDamage) + ') + phụ phí (' + formatVND(otherCharges) + '). Tiền cọc hoàn trả sẽ tự động chuyển về tài khoản ban đầu của khách hàng qua Napas 24/7 ngay khi hoàn tất đóng hợp đồng.</span>' +
        '</div>';

    html += '</div>';
    container.innerHTML = html;
}

/**
 * Kiểm tra điều kiện đóng hợp đồng (Chỉ cần có biên bản trả xe và không còn sự cố chờ duyệt)
 */
function checkAndVerifyCompletion() {
    var hasReturn = currentModalState.hasReturn;
    var pendingCases = currentModalState.pendingCases;

    var btnSubmit = document.getElementById('btnConfirmComplete');
    var note = document.getElementById('modalFooterNote');

    var canComplete = hasReturn && (pendingCases === 0);

    if (btnSubmit) {
        if (canComplete) {
            btnSubmit.disabled = false;
            btnSubmit.style.opacity = "1";
            btnSubmit.style.cursor = "pointer";
            btnSubmit.style.background = "#16a34a";
            btnSubmit.style.borderColor = "#16a34a";
            btnSubmit.title = "Sẵn sàng đóng hợp đồng";
        } else {
            btnSubmit.disabled = true;
            btnSubmit.style.opacity = "0.5";
            btnSubmit.style.cursor = "not-allowed";
            btnSubmit.style.background = "#94a3b8";
            btnSubmit.style.borderColor = "#94a3b8";
            btnSubmit.title = "Chưa đủ điều kiện đóng hợp đồng";
        }
    }

    if (note) {
        if (!hasReturn) {
            note.innerHTML = '<i class="fa-solid fa-triangle-exclamation" style="color: #dc2626; font-size: 16px;"></i>' +
                '<span style="color:#dc2626; font-weight:600;">Chưa thể đóng hợp đồng: Phương tiện chưa có biên bản nghiệm thu thu hồi tại trạm.</span>';
        } else if (pendingCases > 0) {
            note.innerHTML = '<i class="fa-solid fa-triangle-exclamation" style="color: #dc2626; font-size: 16px;"></i>' +
                '<span style="color:#dc2626; font-weight:600;">Chưa thể đóng hợp đồng: Còn ' + pendingCases + ' sự cố hư hại chưa được Quản lý duyệt bồi thường.</span>';
        } else {
            note.innerHTML = '<i class="fa-solid fa-circle-check" style="color: #16a34a; font-size: 16px;"></i>' +
                '<span style="color:#15803d; font-weight:600;">Đủ điều kiện đóng hợp đồng. Phương tiện sẽ tự động chuyển về trạng thái Sẵn sàng (Available).</span>';
        }
    }
}

/**
 * Mở modal Đóng hợp đồng
 */
function openCompleteContractModal(arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9) {
    var bookingId, code, carModel, licensePlate, customer, customerPhone, hasReturn, pendingCases, isSettled;

    if (arg1 && typeof arg1 === 'object' && arg1.getAttribute) {
        var btn = arg1;
        bookingId = btn.getAttribute('data-booking-id') || '';
        code = btn.getAttribute('data-booking-code') || '';
        carModel = btn.getAttribute('data-vehicle-model') || '';
        licensePlate = btn.getAttribute('data-license-plate') || '';
        customer = btn.getAttribute('data-customer-name') || '';
        customerPhone = btn.getAttribute('data-customer-phone') || '';
        hasReturn = (btn.getAttribute('data-has-return') === 'true');
        pendingCases = parseInt(btn.getAttribute('data-pending-cases'), 10) || 0;
        isSettled = (btn.getAttribute('data-settled') === 'true');
    } else if (arguments.length >= 8) {
        bookingId = arg1;
        code = arg2;
        carModel = arg3;
        licensePlate = arg4;
        customer = arg5;
        customerPhone = arg6;
        hasReturn = (arg7 === true || arg7 === 'true');
        pendingCases = parseInt(arg8, 10) || 0;
        isSettled = (arg9 === true || arg9 === 'true');
    } else {
        bookingId = arg1;
        code = arg2;
        carModel = arg3;
        customer = arg4;
        licensePlate = '';
        customerPhone = '';
        hasReturn = (arg5 === true || arg5 === 'true');
        pendingCases = parseInt(arg6, 10) || 0;
        isSettled = (arg7 === true || arg7 === 'true');
    }

    var modalBookingId = document.getElementById('modalBookingId');
    var mBookingCode = document.getElementById('mBookingCode');
    var mVehicleModel = document.getElementById('mVehicleModel');
    var mLicensePlate = document.getElementById('mLicensePlate');
    var mCustomerName = document.getElementById('mCustomerName');
    var mCustomerPhone = document.getElementById('mCustomerPhone');
    var mRentalDuration = document.getElementById('mRentalDuration');

    if (modalBookingId) modalBookingId.value = bookingId;
    if (mBookingCode) mBookingCode.innerText = code || ('BK-#' + bookingId);
    if (mVehicleModel) mVehicleModel.innerText = carModel || 'Phương tiện hợp đồng';
    if (mLicensePlate) mLicensePlate.innerText = licensePlate || 'Chưa có BS';
    if (mCustomerName) mCustomerName.innerText = customer || 'Khách vãng lai';
    if (mCustomerPhone) mCustomerPhone.innerText = customerPhone || 'Chưa có SĐT';
    if (mRentalDuration) mRentalDuration.innerText = 'Đang tải thông tin thời gian...';

    currentModalState.hasReturn = !!hasReturn;
    currentModalState.pendingCases = parseInt(pendingCases, 10) || 0;
    currentModalState.isSettled = !!isSettled;

    // Reset spinners
    var cPre = document.getElementById('contentPreHandover');
    var cReturn = document.getElementById('contentReturn');
    var cDamage = document.getElementById('contentDamage');
    var cSettlement = document.getElementById('contentSettlement');

    var spinnerHtml = '<div style="text-align:center; padding:14px; color:#64748b;"><i class="fa-solid fa-spinner fa-spin"></i> Đang tải dữ liệu...</div>';
    if (cPre) cPre.innerHTML = spinnerHtml;
    if (cReturn) cReturn.innerHTML = spinnerHtml;
    if (cDamage) cDamage.innerHTML = spinnerHtml;
    if (cSettlement) cSettlement.innerHTML = spinnerHtml;

    // Initial check
    checkAndVerifyCompletion();

    // Open modal
    var modal = document.getElementById('completeContractModal');
    if (modal) {
        modal.style.display = 'flex';
    }

    // Fetch details
    var ctx = window.contextPath || '';
    fetch(ctx + '/complete-contract?action=get_contract_details&bookingId=' + bookingId)
        .then(function (res) { return res.json(); })
        .then(function (data) {
            if (!data || !data.success) {
                var errMsg = '<div style="color:#dc2626; font-size:12px;"><i class="fa-solid fa-triangle-exclamation"></i> Không thể tải dữ liệu chi tiết hợp đồng.</div>';
                if (cPre) cPre.innerHTML = errMsg;
                if (cReturn) cReturn.innerHTML = errMsg;
                if (cDamage) cDamage.innerHTML = errMsg;
                if (cSettlement) cSettlement.innerHTML = errMsg;
                return;
            }

            if (data.booking) {
                if (data.booking.vehicleModel && mVehicleModel) mVehicleModel.innerText = data.booking.vehicleModel;
                if (data.booking.licensePlate && mLicensePlate) mLicensePlate.innerText = data.booking.licensePlate;
                var mVehicleStatusBadge = document.getElementById('mVehicleStatusBadge');
                if (mVehicleStatusBadge) {
                    var vs = data.booking.vehicleStatus || 'Available';
                    if (vs === 'Cleaning') {
                        mVehicleStatusBadge.innerHTML = '<span style="background:#fef3c7; color:#b45309; border:1px solid #fde68a; padding:2px 8px; border-radius:12px; font-weight:600; display:inline-block;"><i class="fa-solid fa-broom"></i> Đang dọn xe (Cleaning) &rarr; Tự động về Available khi đóng HĐ (BR-76)</span>';
                    } else if (vs === 'Available') {
                        mVehicleStatusBadge.innerHTML = '<span style="background:#ecfdf5; color:#059669; border:1px solid #a7f3d0; padding:2px 8px; border-radius:12px; font-weight:600; display:inline-block;"><i class="fa-solid fa-circle-check"></i> Đã dọn sạch &mdash; Sẵn sàng (Available - BR-76)</span>';
                    } else {
                        mVehicleStatusBadge.innerHTML = '<span style="background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; padding:2px 8px; border-radius:12px; font-weight:600; display:inline-block;"><i class="fa-solid fa-car"></i> Trạng thái: ' + vs + ' &rarr; Tự động về Available (BR-76)</span>';
                    }
                }
                if (data.booking.customerName && mCustomerName) mCustomerName.innerText = data.booking.customerName;
                if (data.booking.customerPhone && mCustomerPhone) mCustomerPhone.innerText = data.booking.customerPhone;
                if (mRentalDuration) {
                    var pTime = data.booking.pickupTime ? formatDateTime(data.booking.pickupTime) : 'N/A';
                    var rTime = data.booking.returnTime ? formatDateTime(data.booking.returnTime) : 'N/A';
                    mRentalDuration.innerText = pTime + ' → ' + rTime;
                }
            }

            // Real pending count from DB
            var realPending = 0;
            if (data.damageCases && data.damageCases.length > 0) {
                data.damageCases.forEach(function (c) {
                    if (c.status === 'Pending') realPending++;
                });
            }
            currentModalState.pendingCases = realPending;
            currentModalState.hasReturn = !!data.returnInspection;

            renderPreHandoverDetails(data);
            renderReturnDetails(data);
            renderDamageDetails(data);
            renderSettlementDetails(data);
            checkAndVerifyCompletion();
        })
        .catch(function (err) {
            console.error('Lỗi khi tải chi tiết hợp đồng:', err);
            var errMsg = '<div style="color:#dc2626; font-size:12px;"><i class="fa-solid fa-triangle-exclamation"></i> Lỗi kết nối khi tải chi tiết.</div>';
            if (cPre) cPre.innerHTML = errMsg;
            if (cReturn) cReturn.innerHTML = errMsg;
            if (cDamage) cDamage.innerHTML = errMsg;
            if (cSettlement) cSettlement.innerHTML = errMsg;
        });
}

function closeModal() {
    var modal = document.getElementById('completeContractModal');
    if (modal) {
        modal.style.display = 'none';
    }
}

function handleCompleteSubmit(e) {
    var hasReturn = currentModalState.hasReturn;
    var pendingCases = currentModalState.pendingCases;

    if (!hasReturn || pendingCases > 0) {
        if (e) e.preventDefault();
        alert('Chưa đủ điều kiện đóng hợp đồng! Vui lòng đảm bảo xe đã có biên bản thu hồi tại trạm và không còn sự cố chờ duyệt.');
        return false;
    }

    var btn = document.getElementById('btnConfirmComplete');
    if (btn) {
        btn.disabled = true;
        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang xử lý đóng hợp đồng...';
    }
    return true;
}

// Stubs for traffic fines
function openTrafficFineModal() {}
function closeTrafficFineModal() {}
function calculatePart2Refund() {}
function handleTrafficFineEvidence() {}
function useSamplePart2Evidence() {}
function handleTrafficFineSubmit() { return true; }
function toggleAccordion() {}

window.openDamageLightbox = openDamageLightbox;
window.closeDamageLightbox = closeDamageLightbox;
window.openCompleteContractModal = openCompleteContractModal;
window.closeModal = closeModal;
window.handleCompleteSubmit = handleCompleteSubmit;
window.openTrafficFineModal = openTrafficFineModal;
window.closeTrafficFineModal = closeTrafficFineModal;
window.calculatePart2Refund = calculatePart2Refund;
window.handleTrafficFineEvidence = handleTrafficFineEvidence;
window.useSamplePart2Evidence = useSamplePart2Evidence;
window.handleTrafficFineSubmit = handleTrafficFineSubmit;
window.toggleAccordion = toggleAccordion;
