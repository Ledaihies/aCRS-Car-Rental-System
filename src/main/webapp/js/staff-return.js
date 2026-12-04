// ========================================================
// STAFF RETURN INSPECTION MODULE (Nghiệm thu & Thu hồi xe)
// ========================================================

function toggleDamageSection(chk) {
    var box = document.getElementById('damageSectionBox');
    var btnNormal = document.getElementById('btnNormalReturn');
    var btnDamage = document.getElementById('btnDamageReturn');
    var hasDamageInput = document.getElementById('hasDamageInput');

    if (!box) return;

    if (chk && chk.checked) {
        box.style.display = 'block';
        if (btnNormal) btnNormal.style.display = 'none';
        if (btnDamage) {
            btnDamage.style.display = 'inline-block';
            btnDamage.innerHTML = '<i class="fa-solid fa-check"></i> Hoàn tất nghiệm thu trả xe';
        }
        if (hasDamageInput) hasDamageInput.value = 'true';
        try {
            box.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        } catch (e) {}
    } else {
        box.style.display = 'none';
        if (btnNormal) btnNormal.style.display = 'inline-block';
        if (btnDamage) btnDamage.style.display = 'none';
        if (hasDamageInput) hasDamageInput.value = 'false';
    }

    if (typeof recalculateFees === 'function') {
        recalculateFees();
    }
}

function getDamageCostValue() {
    var chkDamage = document.getElementById('chkDamage');
    var newDamageCost = 0;
    if (chkDamage && chkDamage.checked) {
        var costEl = document.getElementById('estimatedCost') || document.getElementById('damageCostInput');
        newDamageCost = parseFloat(costEl ? costEl.value : 0) || 0;
    }
    var incidentDepEl = document.getElementById('incidentDepreciationInput');
    var incidentDepCost = parseFloat(incidentDepEl ? incidentDepEl.value : 0) || 0;
    return newDamageCost + incidentDepCost;
}

// ========================================================
// QUẢN LÝ BẢN NHÁP DỮ LIỆU ĐÃ NHẬP (DRAFT STATE PERSISTENCE)
// Đảm bảo không mất dữ liệu ODO, Xăng, Tổn thất, Chi phí khi quét VietQR
// ========================================================

function getDraftStorageKey(bookingId) {
    if (!bookingId) {
        var bIdEl = document.getElementById('bookingIdVal');
        bookingId = bIdEl ? bIdEl.value : '';
    }
    return 'returnInspectionDraft_' + (bookingId || '');
}

function collectFormDataDraft(bookingId) {
    if (!bookingId) {
        var bIdEl = document.getElementById('bookingIdVal');
        bookingId = bIdEl ? bIdEl.value : '';
    }
    var costEl = document.getElementById('estimatedCost') || document.getElementById('damageCostInput');
    var chkDamage = document.getElementById('chkDamage');
    var chkExterior = document.getElementById('chkExterior');
    var chkInterior = document.getElementById('chkInterior');
    var chkLights = document.getElementById('chkLights');
    var chkTires = document.getElementById('chkTires');
    var chkKeys = document.getElementById('chkKeys');
    var verifyEngine = document.getElementById('verifyEngineChassisReturn');
    var chkCleaning = document.getElementById('chkCleaningFee');
    var chkSmoking = document.getElementById('chkSmokingFee');
    var sigData = document.getElementById('signatureData');
    var custSig = document.getElementById('customerSignature');

    return {
        bookingId: bookingId,
        odo: document.getElementById('returnOdo') ? document.getElementById('returnOdo').value : '',
        fuelCheck: document.getElementById('returnFuelCheck') ? document.getElementById('returnFuelCheck').checked : true,
        fuel: document.getElementById('returnFuelInput') ? document.getElementById('returnFuelInput').value : '100',
        chkExterior: chkExterior ? chkExterior.checked : true,
        chkInterior: chkInterior ? chkInterior.checked : true,
        chkLights: chkLights ? chkLights.checked : true,
        chkTires: chkTires ? chkTires.checked : true,
        chkKeys: chkKeys ? chkKeys.checked : true,
        verifyEngineChassis: verifyEngine ? verifyEngine.checked : true,
        chkDamage: chkDamage ? chkDamage.checked : false,
        damageType: document.getElementById('damageType') ? document.getElementById('damageType').value : '',
        damageDesc: document.getElementById('damageDesc') ? document.getElementById('damageDesc').value : '',
        estimatedCost: costEl ? costEl.value : '',
        tollFee: document.getElementById('tollFeeInput') ? document.getElementById('tollFeeInput').value : '',
        chkCleaning: chkCleaning ? chkCleaning.checked : false,
        chkSmoking: chkSmoking ? chkSmoking.checked : false,
        incidentDepreciationFee: document.getElementById('incidentDepreciationInput') ? document.getElementById('incidentDepreciationInput').value : '',
        staffIncidentAssessment: document.getElementById('staffIncidentAssessment') ? document.getElementById('staffIncidentAssessment').value : '',
        signatureData: sigData ? sigData.value : '',
        signature: custSig ? custSig.value : '',
        updatedAt: Date.now()
    };
}

function saveReturnInspectionDraft(bookingId) {
    if (!bookingId) {
        var bIdEl = document.getElementById('bookingIdVal');
        bookingId = bIdEl ? bIdEl.value : '';
    }
    if (!bookingId) return;

    var draft = collectFormDataDraft(bookingId);
    var key = getDraftStorageKey(bookingId);
    try {
        sessionStorage.setItem(key, JSON.stringify(draft));
        localStorage.setItem(key, JSON.stringify(draft));
    } catch (e) {
        console.warn('[Draft] Storage error:', e);
    }
}

function restoreReturnInspectionDraft(bookingId) {
    if (!bookingId) {
        var bIdEl = document.getElementById('bookingIdVal');
        bookingId = bIdEl ? bIdEl.value : '';
    }
    if (!bookingId) return false;

    var key = getDraftStorageKey(bookingId);
    var raw = sessionStorage.getItem(key) || localStorage.getItem(key);
    if (!raw) return false;

    try {
        var draft = JSON.parse(raw);
        if (!draft || String(draft.bookingId) !== String(bookingId)) return false;

        // 1. Khôi phục ODO
        var odoEl = document.getElementById('returnOdo');
        if (odoEl && draft.odo !== undefined && draft.odo !== '') {
            odoEl.value = draft.odo;
            var event = new Event('input', { bubbles: true });
            odoEl.dispatchEvent(event);
        }

        // 2. Khôi phục kiểm tra mức nhiên liệu > 10%
        var fuelCheck = document.getElementById('returnFuelCheck');
        if (fuelCheck && draft.fuelCheck !== undefined) {
            fuelCheck.checked = !!draft.fuelCheck;
        }
        var fuelInput = document.getElementById('returnFuelInput');
        if (fuelInput) {
            fuelInput.value = (fuelCheck && fuelCheck.checked) ? '100' : (draft.fuel || '100');
        }

        // 3. Khôi phục Checklist kiểm tra
        if (draft.chkExterior !== undefined && document.getElementById('chkExterior')) {
            document.getElementById('chkExterior').checked = !!draft.chkExterior;
        }
        if (draft.chkInterior !== undefined && document.getElementById('chkInterior')) {
            document.getElementById('chkInterior').checked = !!draft.chkInterior;
        }
        if (draft.chkLights !== undefined && document.getElementById('chkLights')) {
            document.getElementById('chkLights').checked = !!draft.chkLights;
        }
        if (draft.chkTires !== undefined && document.getElementById('chkTires')) {
            document.getElementById('chkTires').checked = !!draft.chkTires;
        }
        if (draft.chkKeys !== undefined && document.getElementById('chkKeys')) {
            document.getElementById('chkKeys').checked = !!draft.chkKeys;
        }
        if (document.getElementById('verifyEngineChassisReturn')) {
            document.getElementById('verifyEngineChassisReturn').checked = draft.verifyEngineChassis !== undefined ? !!draft.verifyEngineChassis : true;
        }

        // 4. Khôi phục hồ sơ tổn thất
        var chkDamage = document.getElementById('chkDamage');
        if (chkDamage) {
            chkDamage.checked = !!draft.chkDamage;
            if (typeof toggleDamageSection === 'function') {
                toggleDamageSection(chkDamage);
            }
        }
        var damageType = document.getElementById('damageType');
        if (damageType && draft.damageType) {
            damageType.value = draft.damageType;
        }
        var damageDesc = document.getElementById('damageDesc');
        if (damageDesc && draft.damageDesc) {
            damageDesc.value = draft.damageDesc;
        }
        var costEl = document.getElementById('estimatedCost') || document.getElementById('damageCostInput');
        if (costEl && draft.estimatedCost !== undefined && draft.estimatedCost !== '') {
            costEl.value = draft.estimatedCost;
        }

        // 5. Khôi phục phụ phí
        var tollInput = document.getElementById('tollFeeInput');
        if (tollInput && draft.tollFee !== undefined && draft.tollFee !== '') {
            tollInput.value = draft.tollFee;
        }
        var chkCleaning = document.getElementById('chkCleaningFee');
        if (chkCleaning && draft.chkCleaning !== undefined) {
            chkCleaning.checked = !!draft.chkCleaning;
        }
        var chkSmoking = document.getElementById('chkSmokingFee');
        if (chkSmoking && draft.chkSmoking !== undefined) {
            chkSmoking.checked = !!draft.chkSmoking;
        }
        var incidentDepEl = document.getElementById('incidentDepreciationInput');
        if (incidentDepEl && draft.incidentDepreciationFee !== undefined && draft.incidentDepreciationFee !== '') {
            incidentDepEl.value = draft.incidentDepreciationFee;
        }
        var staffAssessEl = document.getElementById('staffIncidentAssessment');
        if (staffAssessEl && draft.staffIncidentAssessment !== undefined) {
            staffAssessEl.value = draft.staffIncidentAssessment;
        }

        // 6. Khôi phục chữ ký xác nhận của khách hàng
        var pad = document.getElementById('signaturePad');
        var signatureInput = document.getElementById('signatureData');
        var sigEl = document.getElementById('customerSignature');
        var sigUrl = draft.signatureData || draft.signature;
        if (sigEl && draft.signature) {
            sigEl.value = draft.signature;
        }
        if (signatureInput && draft.signatureData) {
            signatureInput.value = draft.signatureData;
        }
        if (pad && sigUrl && sigUrl.indexOf('data:image/') === 0) {
            var img = new Image();
            img.onload = function() {
                var ctx = pad.getContext('2d');
                ctx.clearRect(0, 0, pad.width, pad.height);
                ctx.drawImage(img, 0, 0, pad.width, pad.height);
                pad.style.borderColor = '#16a34a';
                var hint = document.getElementById('returnHint');
                if (hint) hint.style.display = 'none';
            };
            img.src = sigUrl;
        }

        // Kích hoạt tính toán lại các bảng tổng kết
        if (typeof recalculateFees === 'function') {
            recalculateFees();
        }
        if (typeof updateExtraPaymentUI === 'function') {
            updateExtraPaymentUI();
        }

        console.log('[Return Inspection] Đã khôi phục hoàn chỉnh dữ liệu nghiệm thu cho booking #' + bookingId);
        return true;
    } catch (e) {
        console.warn('[Draft] Error restoring return draft:', e);
        return false;
    }
}

function clearReturnInspectionDraft(bookingId) {
    if (!bookingId) {
        var bIdEl = document.getElementById('bookingIdVal');
        bookingId = bIdEl ? bIdEl.value : '';
    }
    if (!bookingId) return;
    var key = getDraftStorageKey(bookingId);
    try {
        sessionStorage.removeItem(key);
        localStorage.removeItem(key);
    } catch (e) {}
}

// ========================================================
// QUẢN LÝ XEM TRƯỚC ẢNH & DRAG AND DROP
// ========================================================

function handleFileSelect(input, containerId) {
    var container = document.getElementById(containerId);
    if (!container || !input.files) return;

    container.innerHTML = '';
    
    Array.from(input.files).forEach(function (file, index) {
        if (!file.type.startsWith('image/')) return;

        var previewItem = document.createElement('div');
        previewItem.className = 'photo-preview-item';

        var img = document.createElement('img');
        img.src = URL.createObjectURL(file);
        img.alt = file.name;
        previewItem.appendChild(img);

        var removeBtn = document.createElement('button');
        removeBtn.type = 'button';
        removeBtn.className = 'remove-btn';
        removeBtn.innerHTML = '&times;';
        removeBtn.title = 'Xóa ảnh này';
        removeBtn.onclick = function (e) {
            e.stopPropagation();
            removeFileFromInput(input, index, containerId);
        };
        previewItem.appendChild(removeBtn);

        var badge = document.createElement('div');
        badge.className = 'photo-badge';
        var sizeKb = Math.round(file.size / 1024);
        badge.textContent = sizeKb > 1024 ? (file.size / (1024 * 1024)).toFixed(1) + ' MB' : sizeKb + ' KB';
        previewItem.appendChild(badge);

        container.appendChild(previewItem);
    });
}

function removeFileFromInput(input, indexToRemove, containerId) {
    var dt = new DataTransfer();
    Array.from(input.files).forEach(function (file, idx) {
        if (idx !== indexToRemove) {
            dt.items.add(file);
        }
    });
    input.files = dt.files;
    handleFileSelect(input, containerId);
}

function setupDragAndDrop(dropzoneEl, inputId, containerId) {
    if (!dropzoneEl) return;
    var fileInput = document.getElementById(inputId);
    if (!fileInput) return;

    ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(function (eventName) {
        dropzoneEl.addEventListener(eventName, function (e) {
            e.preventDefault();
            e.stopPropagation();
        }, false);
    });

    ['dragenter', 'dragover'].forEach(function (eventName) {
        dropzoneEl.addEventListener(eventName, function () {
            dropzoneEl.classList.add('dragover');
        }, false);
    });

    ['dragleave', 'drop'].forEach(function (eventName) {
        dropzoneEl.addEventListener(eventName, function () {
            dropzoneEl.classList.remove('dragover');
        }, false);
    });

    dropzoneEl.addEventListener('drop', function (e) {
        var dt = e.dataTransfer;
        if (dt && dt.files && dt.files.length > 0) {
            var existingDt = new DataTransfer();
            if (fileInput.files) {
                Array.from(fileInput.files).forEach(function (f) {
                    existingDt.items.add(f);
                });
            }
            Array.from(dt.files).forEach(function (f) {
                if (f.type.startsWith('image/')) {
                    existingDt.items.add(f);
                }
            });
            fileInput.files = existingDt.files;
            handleFileSelect(fileInput, containerId);
        }
    }, false);
}

// ========================================================
// ĐIỀU KHIỂN NHIÊN LIỆU & ODO
// ========================================================

function onFuelCheckChange(checkbox) {
    var input = document.getElementById('returnFuelInput');
    if (checkbox.checked) {
        if (input) input.value = 100;
    } else {
        if (input) input.value = 5;
    }
    if (typeof recalculateFees === 'function') {
        recalculateFees();
    }
    if (typeof saveReturnInspectionDraft === 'function') {
        saveReturnInspectionDraft();
    }
}

function onFuelInputChange(val) {
    var num = parseInt(val, 10);
    if (isNaN(num)) num = 0;
    if (num < 0) num = 0;
    if (num > 100) num = 100;

    var slider = document.getElementById('returnFuelSlider');
    if (slider) slider.value = num;

    updateFuelStatus(num);
    recalculateFees();
}

function onFuelSliderChange(val) {
    var num = parseInt(val, 10) || 0;
    var input = document.getElementById('returnFuelInput');
    if (input) input.value = num;

    updateFuelStatus(num);
    recalculateFees();
}

function updateFuelStatus(val) {
    var badge = document.getElementById('fuelBadge');
    var alertBox = document.getElementById('fuelLowAlert');
    var diffDisplay = document.getElementById('fuelDiffDisplay');
    var preFuelInput = document.getElementById('preFuel');
    var prev = preFuelInput ? (parseInt(preFuelInput.value, 10) || 100) : 100;

    if (val <= 10) {
        if (alertBox) alertBox.style.display = 'block';
        if (badge) {
            badge.className = 'badge';
            badge.style.background = '#fee2e2';
            badge.style.color = '#dc2626';
            badge.textContent = 'Sắp hết xăng / Hết xăng';
        }
    } else if (val < prev) {
        if (alertBox) alertBox.style.display = 'none';
        if (badge) {
            badge.className = 'badge';
            badge.style.background = '#fef3c7';
            badge.style.color = '#b45309';
            badge.textContent = 'Hao hụt';
        }
    } else {
        if (alertBox) alertBox.style.display = 'none';
        if (badge) {
            badge.className = 'badge';
            badge.style.background = '#ecfdf5';
            badge.style.color = '#047857';
            badge.textContent = 'Đầy bình';
        }
    }

    if (diffDisplay) {
        var diff = prev - val;
        if (diff > 0) {
            diffDisplay.innerHTML = '(Lúc nhận: ' + prev + '% | Trả: ' + val + '% -> <strong style="color:#ea580c;">Thiếu ' + diff + '%</strong>)';
        } else {
            diffDisplay.innerHTML = '(Lúc nhận: ' + prev + '% | Trả: ' + val + '% -> <strong style="color:#059669;">Đủ nhiên liệu (+0%)</strong>)';
        }
    }
}

function formatMoneyVND(amount) {
    if (!amount || isNaN(amount)) return '0 VNĐ';
    return Number(amount).toLocaleString('vi-VN') + ' VNĐ';
}

// ========================================================
// LIVE FEE CALCULATOR (Phí trễ hạn, Phí xăng, ETC, Vệ sinh, Hút thuốc, Tổn thất)
// ========================================================

function recalculateFees() {
    // 0. Tiền thuê gia hạn thêm đã được Quản lý duyệt
    var extFeeEl = document.getElementById('extensionFeeInput');
    var extensionFee = parseFloat(extFeeEl ? extFeeEl.value : 0) || 0;

    // 1. Phí trả trễ hạn
    var lateFee = 0;
    var lateFeeNote = 'Trả đúng giờ (Không phụ thu)';
    var scheduledEndEl = document.getElementById('bookingScheduledEnd');
    var dailyRateEl = document.getElementById('dailyRentalRate');

    if (scheduledEndEl && scheduledEndEl.value) {
        var scheduledTime = new Date(scheduledEndEl.value).getTime();
        var currentTime = new Date().getTime();
        var diffMillis = currentTime - scheduledTime;
        var diffMinutes = Math.floor(diffMillis / (1000 * 60));

        if (diffMinutes > 0) {
            var hourlyRateEl = document.getElementById('hourlyRentalRate');
            var hourlyRate = parseFloat(hourlyRateEl ? hourlyRateEl.value : 0);
            if (!hourlyRate || hourlyRate <= 0) {
                var dailyRate = parseFloat(dailyRateEl ? dailyRateEl.value : 0) || 800000;
                hourlyRate = Math.round(dailyRate / 10);
            }
            var hours = Math.ceil(diffMinutes / 60);
            lateFee = hours * hourlyRate;
            lateFeeNote = 'Quá hạn ' + hours + ' giờ x ' + formatMoneyVND(hourlyRate) + '/h = ' + formatMoneyVND(lateFee);
        }
    }


    var lateFeeInput = document.getElementById('lateFeeInput');
    var lateFeeDisplay = document.getElementById('lateFeeDisplay');
    var lateFeeNoteDisplay = document.getElementById('lateFeeNoteDisplay');
    if (lateFeeInput) lateFeeInput.value = lateFee;
    if (lateFeeDisplay) lateFeeDisplay.textContent = formatMoneyVND(lateFee);
    if (lateFeeNoteDisplay) lateFeeNoteDisplay.textContent = lateFeeNote;

    // 2. Phí bù đắp nhiên liệu (Đã bỏ theo quy định: chỉ cần kiểm tra mức nhiên liệu > 10%)
    var fuelFee = 0;
    var fuelFeeInput = document.getElementById('fuelFeeInput');
    if (fuelFeeInput) fuelFeeInput.value = 0;

    // 3. Phí đường bộ ETC
    var tollFeeInput = document.getElementById('tollFeeInput');
    var tollFee = parseFloat(tollFeeInput ? tollFeeInput.value : 0) || 0;

    // 4. Phí vệ sinh
    var chkCleaning = document.getElementById('chkCleaningFee');
    var cleaningFee = (chkCleaning && chkCleaning.checked) ? 150000 : 0;
    var cleaningFeeInput = document.getElementById('cleaningFeeInput');
    var cleaningFeeDisplay = document.getElementById('cleaningFeeDisplay');
    if (cleaningFeeInput) cleaningFeeInput.value = cleaningFee;
    if (cleaningFeeDisplay) {
        cleaningFeeDisplay.textContent = formatMoneyVND(cleaningFee);
        cleaningFeeDisplay.style.color = cleaningFee > 0 ? '#dc2626' : '#475569';
        cleaningFeeDisplay.style.fontWeight = cleaningFee > 0 ? '700' : '500';
    }

    // 5. Phạt hút thuốc
    var chkSmoking = document.getElementById('chkSmokingFee');
    var smokingFee = (chkSmoking && chkSmoking.checked) ? 500000 : 0;
    var smokingFeeInput = document.getElementById('smokingFeeInput');
    var smokingFeeDisplay = document.getElementById('smokingFeeDisplay');
    if (smokingFeeInput) smokingFeeInput.value = smokingFee;
    if (smokingFeeDisplay) {
        smokingFeeDisplay.textContent = formatMoneyVND(smokingFee);
        smokingFeeDisplay.style.color = smokingFee > 0 ? '#dc2626' : '#475569';
        smokingFeeDisplay.style.fontWeight = smokingFee > 0 ? '700' : '500';
    }

    // Tổng phụ phí
    var totalIncidental = extensionFee + lateFee + fuelFee + tollFee + cleaningFee + smokingFee;
    var incidentalFees = document.getElementById('incidentalFees');
    var totalIncidentalDisplay = document.getElementById('totalIncidentalDisplay');

    if (incidentalFees) incidentalFees.value = totalIncidental;
    if (totalIncidentalDisplay) totalIncidentalDisplay.textContent = formatMoneyVND(totalIncidental);

    // Cập nhật dự toán hoàn cọc
    var depositEl = document.getElementById('staffDepositAmountVal');
    var initDeposit = parseFloat(depositEl ? depositEl.value : 5000000) || 5000000;
    var damageCost = getDamageCostValue();

    var summaryIncidental = document.getElementById('summaryTotalIncidental');
    if (summaryIncidental) summaryIncidental.textContent = '-' + formatMoneyVND(totalIncidental);

    var summaryDamage = document.getElementById('summaryDamageCost');
    if (summaryDamage) summaryDamage.textContent = '-' + formatMoneyVND(damageCost);

    var totalDeductions = totalIncidental + damageCost;
    var netRefund = 0;
    var extraCompensationNeeded = 0;

    if (totalDeductions <= initDeposit) {
        netRefund = initDeposit - totalDeductions;
        extraCompensationNeeded = 0;
    } else {
        netRefund = 0;
        extraCompensationNeeded = totalDeductions - initDeposit;
    }

    var summaryPart1 = document.getElementById('summaryNetRefundPart1');
    var labelPart1 = document.getElementById('labelNetRefundPart1');
    var boxPart1 = document.getElementById('boxNetRefundPart1');
    var serverExtraPaid = parseFloat(document.getElementById('serverExtraPaidAmount') ? document.getElementById('serverExtraPaidAmount').value : 0) || 0;
    var btnNormal = document.getElementById('btnNormalReturn');
    var btnDamage = document.getElementById('btnDamageReturn');

    if (summaryPart1) {
        summaryPart1.textContent = formatMoneyVND(netRefund);
        summaryPart1.style.color = '#16a34a';
        if (labelPart1) {
            labelPart1.innerHTML = '<strong style="color: #047857; font-size: 13px; display: block;">Dự kiến thực hoàn cọc cho khách:</strong><small style="color: #065f46; font-size: 11.5px;">Thực nhận sau khi trừ phụ phí và bồi thường hư hại (Tiền phạt do tài xế tự chịu)</small>';
        }
        if (boxPart1) {
            boxPart1.style.background = '#ecfdf5';
            boxPart1.style.borderColor = '#a7f3d0';
        }
    }

    updateExtraPaymentUI();
}

// ========================================================
// THANH TOÁN BỔ SUNG VIETQR (EXTRA PAYMENT HANDLING)
// ========================================================

function goToExtraPayment(amount) {
    var bIdEl = document.getElementById('bookingIdVal');
    var ctxEl = document.getElementById('contextPathVal');
    var bookingId = bIdEl ? bIdEl.value : '';
    var contextPath = ctxEl ? ctxEl.value : '';
    if (!bookingId) {
        alert('Vui lòng chọn thông tin đơn đặt xe!');
        return;
    }

    // 1. Lưu bản nháp vào client storage (sessionStorage & localStorage)
    saveReturnInspectionDraft(bookingId);

    // 2. Đồng thời gửi bản nháp về server session qua fetch POST
    var draftData = collectFormDataDraft(bookingId);
    var formData = new URLSearchParams();
    formData.append('action', 'save_return_draft');
    formData.append('bookingId', bookingId);
    formData.append('odoReading', draftData.odo || '');
    formData.append('fuelPercent', draftData.fuel || '');
    formData.append('hasDamage', draftData.chkDamage ? 'true' : 'false');
    formData.append('damageType', draftData.damageType || '');
    formData.append('damageDescription', draftData.damageDesc || '');
    formData.append('estimatedRepairCost', draftData.estimatedCost || '');
    formData.append('tollFee', draftData.tollFee || '');
    formData.append('cleaningFee', draftData.chkCleaning ? '150000' : '0');
    formData.append('smokingFee', draftData.chkSmoking ? '500000' : '0');
    formData.append('extensionFee', (document.getElementById('extensionFeeInput') ? document.getElementById('extensionFeeInput').value : '0'));
    formData.append('incidentDepreciationFee', draftData.incidentDepreciationFee || '');
    formData.append('staffIncidentAssessment', draftData.staffIncidentAssessment || '');
    formData.append('customerSignature', draftData.signature || '');
    formData.append('signatureData', draftData.signatureData || '');

    var targetAmount = Math.max(1, Math.round(Number(amount) || 0));

    fetch(contextPath + '/staff/return-inspection', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
        body: formData.toString()
    }).catch(function(e) {
        console.warn('Draft sync warning:', e);
    }).finally(function() {
        window.location.href = contextPath + '/staff/return-inspection?bookingId=' + encodeURIComponent(bookingId) + '&step=extra_payment&amount=' + targetAmount;
    });
}

function goToExtraPaymentFromSummary() {
    var odoInput = document.getElementById('returnOdo');
    var preOdoInput = document.getElementById('preOdo');
    var curr = parseInt(odoInput ? odoInput.value : 0) || 0;
    var prev = parseInt(preOdoInput ? preOdoInput.value : 0) || 0;
    if (curr < prev) {
        alert('Số Km ODO khi trả (' + curr + ' Km) không được nhỏ hơn lúc nhận (' + prev + ' Km)!');
        if (odoInput) odoInput.focus();
        return;
    }

    var chkDamage = document.getElementById('chkDamage');
    if (chkDamage && chkDamage.checked) {
        var damageType = document.getElementById('damageType');
        if (!damageType || !damageType.value) {
            alert('Vui lòng chọn phân loại tổn thất phát sinh!');
            if (damageType) damageType.focus();
            return;
        }
        var damageDesc = document.getElementById('damageDesc');
        if (!damageDesc || !damageDesc.value.trim()) {
            alert('Vui lòng nhập mô tả chi tiết tổn thất!');
            if (damageDesc) damageDesc.focus();
            return;
        }
        var estimatedCost = document.getElementById('estimatedCost') || document.getElementById('damageCostInput');
        if (!estimatedCost || !estimatedCost.value || parseFloat(estimatedCost.value) < 0) {
            alert('Vui lòng nhập chi phí sửa chữa ước tính hợp lệ!');
            if (estimatedCost) estimatedCost.focus();
            return;
        }
    }

    var depositEl = document.getElementById('staffDepositAmountVal');
    var initDeposit = parseFloat(depositEl ? depositEl.value : 5000000) || 5000000;
    var damageCost = getDamageCostValue();
    var incidentalFees = document.getElementById('incidentalFees');
    var totalIncidental = parseFloat(incidentalFees ? incidentalFees.value : 0) || 0;
    var totalDeductions = totalIncidental + damageCost;
    var serverExtraPaid = parseFloat(document.getElementById('serverExtraPaidAmount') ? document.getElementById('serverExtraPaidAmount').value : 0) || 0;
    var needed = (totalDeductions > initDeposit) ? (totalDeductions - initDeposit) : 0;
    var remaining = (needed > serverExtraPaid) ? (needed - serverExtraPaid) : needed;
    goToExtraPayment(remaining > 0 ? remaining : needed);
}

function updateExtraPaymentUI() {
    var depositEl = document.getElementById('staffDepositAmountVal');
    var initDeposit = parseFloat(depositEl ? depositEl.value : 5000000) || 5000000;
    var damageCost = getDamageCostValue();
    var incidentalFees = document.getElementById('incidentalFees');
    var totalIncidental = parseFloat(incidentalFees ? incidentalFees.value : 0) || 0;
    var totalDeductions = totalIncidental + damageCost;
    var extraNeeded = (totalDeductions > initDeposit) ? (totalDeductions - initDeposit) : 0;
    var serverExtraPaid = parseFloat(document.getElementById('serverExtraPaidAmount') ? document.getElementById('serverExtraPaidAmount').value : 0) || 0;

    var boxExtraAction = document.getElementById('boxExtraPaymentAction');
    var boxExtraPaid = document.getElementById('boxExtraPaymentPaid');
    var textExtraNeeded = document.getElementById('textExtraAmountNeeded');
    var textExtraPaid = document.getElementById('textExtraAmountPaid');
    var btnBottomExtraPay = document.getElementById('btnBottomExtraPay');
    var btnNormal = document.getElementById('btnNormalReturn');
    var btnDamage = document.getElementById('btnDamageReturn');
    var chkDamage = document.getElementById('chkDamage');

    if (extraNeeded > 0) {
        if (serverExtraPaid >= extraNeeded) {
            // ĐÃ THANH TOÁN ĐỦ -> Ẩn nút thanh toán, hiện thông báo đã thanh toán và cho phép hoàn tất nghiệm thu
            if (boxExtraAction) boxExtraAction.style.display = 'none';
            if (boxExtraPaid) {
                boxExtraPaid.style.display = 'block';
                if (textExtraPaid) textExtraPaid.textContent = (Number(serverExtraPaid).toLocaleString('vi-VN') + ' VNĐ');
            }
            if (btnBottomExtraPay) btnBottomExtraPay.style.display = 'none';
            if (chkDamage && chkDamage.checked) {
                if (btnDamage) {
                    btnDamage.style.display = 'inline-block';
                    btnDamage.innerHTML = '<i class="fa-solid fa-check"></i> Hoàn tất nghiệm thu trả xe';
                    btnDamage.style.background = '#dc2626';
                }
                if (btnNormal) btnNormal.style.display = 'none';
            } else {
                if (btnNormal) btnNormal.style.display = 'inline-block';
                if (btnDamage) btnDamage.style.display = 'none';
            }
        } else {
            // CHƯA THANH TOÁN ĐỦ -> Hiện nút thanh toán bổ sung, ẨN nút hoàn tất nghiệm thu để bắt buộc thanh toán trước
            var remaining = extraNeeded - serverExtraPaid;
            var remainingText = Number(remaining).toLocaleString('vi-VN') + ' VNĐ';
            if (boxExtraPaid) boxExtraPaid.style.display = 'none';
            if (boxExtraAction) {
                boxExtraAction.style.display = 'block';
                if (textExtraNeeded) textExtraNeeded.textContent = remainingText;
            }
            if (btnBottomExtraPay) {
                btnBottomExtraPay.style.display = 'inline-flex';
                btnBottomExtraPay.innerHTML = '<i class="fa-solid fa-qrcode"></i> Thanh toán và hoàn tất trả xe (' + remainingText + ')';
            }
            if (btnNormal) btnNormal.style.display = 'none';
            if (btnDamage) btnDamage.style.display = 'none';
        }
    } else {
        // Không vượt cọc -> Bình thường
        if (boxExtraAction) boxExtraAction.style.display = 'none';
        if (boxExtraPaid) boxExtraPaid.style.display = 'none';
        if (btnBottomExtraPay) btnBottomExtraPay.style.display = 'none';
        if (chkDamage && chkDamage.checked) {
            if (btnDamage) {
                btnDamage.style.display = 'inline-block';
                btnDamage.innerHTML = '<i class="fa-solid fa-check"></i> Hoàn tất nghiệm thu trả xe';
                btnDamage.style.background = '#dc2626';
            }
            if (btnNormal) btnNormal.style.display = 'none';
        } else {
            if (btnNormal) btnNormal.style.display = 'inline-block';
            if (btnDamage) btnDamage.style.display = 'none';
        }
    }
}

// ========================================================
// KHỞI TẠO DOM & LẮNG NGHE SỰ KIỆN TOÀN BỘ TRANG
// ========================================================

document.addEventListener('DOMContentLoaded', function () {
    var bIdEl = document.getElementById('bookingIdVal');
    var bookingId = bIdEl ? bIdEl.value : '';

    // 1. Phục hồi bản nháp đã nhập trước đó (nếu có)
    if (bookingId) {
        restoreReturnInspectionDraft(bookingId);
    }

    // 2. Thiết lập ODO
    var returnOdo = document.getElementById('returnOdo');
    var preOdo = document.getElementById('preOdo');
    var mileageDiff = document.getElementById('mileageDiff');
    if (returnOdo && preOdo && mileageDiff) {
        function updateMileage() {
            var curr = parseInt(returnOdo.value) || 0;
            var prev = parseInt(preOdo.value) || 0;
            var diff = curr - prev;
            if (diff >= 0) {
                mileageDiff.textContent = 'Quãng đường đã đi: +' + diff.toLocaleString('vi-VN') + ' Km';
                mileageDiff.style.color = '#059669';
            } else {
                mileageDiff.textContent = 'Lỗi: Số Km ODO (' + curr + ') nhỏ hơn lúc nhận (' + prev + ' Km)';
                mileageDiff.style.color = '#dc2626';
            }
        }
        returnOdo.addEventListener('input', updateMileage);
        updateMileage();
    }

    // 3. Khởi tạo trạng thái nhiên liệu
    var returnFuelInput = document.getElementById('returnFuelInput');
    if (returnFuelInput) {
        updateFuelStatus(parseInt(returnFuelInput.value, 10) || 100);
    }

    // 4. Lắng nghe thay đổi tổn thất
    var chkDamage = document.getElementById('chkDamage');
    if (chkDamage) {
        chkDamage.addEventListener('change', function () {
            toggleDamageSection(this);
            saveReturnInspectionDraft(bookingId);
        });
        toggleDamageSection(chkDamage);
    }

    var chkInterior = document.getElementById('chkInterior');
    var interiorCondition = document.getElementById('interiorCondition');
    if (chkInterior && interiorCondition) {
        chkInterior.addEventListener('change', function () {
            interiorCondition.value = this.checked ? 'Clean' : 'NeedsCleaning';
            saveReturnInspectionDraft(bookingId);
        });
    }

    // 5. Thiết lập Drag & Drop cho ảnh
    setupDragAndDrop(document.getElementById('taploDropzone'), 'taploPhotosInput', 'taploPreviewList');
    setupDragAndDrop(document.getElementById('frontDropzone'), 'frontPhotosInput', 'frontPreviewList');
    setupDragAndDrop(document.getElementById('rearDropzone'), 'rearPhotosInput', 'rearPreviewList');
    setupDragAndDrop(document.getElementById('leftDropzone'), 'leftPhotosInput', 'leftPreviewList');
    setupDragAndDrop(document.getElementById('rightDropzone'), 'rightPhotosInput', 'rightPreviewList');
    setupDragAndDrop(document.getElementById('interiorDropzone'), 'interiorPhotosInput', 'interiorPreviewList');
    setupDragAndDrop(document.getElementById('underDropzone'), 'underPhotosInput', 'underPreviewList');
    setupDragAndDrop(document.getElementById('engineDropzone'), 'enginePhotosInput', 'enginePreviewList');
    setupDragAndDrop(document.getElementById('damageDropzone'), 'damagePhotosInput', 'damagePreviewList');

    // === CHỮ KÝ TRÊN CANVAS XÁC NHẬN TRẢ XE (Tương thích giao diện & lưu nháp) ===
    var pad = document.getElementById('signaturePad');
    var signatureInput = document.getElementById('signatureData');
    var customerSig = document.getElementById('customerSignature');
    var clearBtn = document.getElementById('signatureClear');

    if (pad && signatureInput) {
        var ctx = pad.getContext('2d');
        var drawing = false;
        var inkLength = 0;
        var last = null;

        function resetPad() {
            ctx.fillStyle = '#fff';
            ctx.fillRect(0, 0, pad.width, pad.height);
            ctx.strokeStyle = '#111827';
            ctx.lineWidth = 2.5;
            ctx.lineCap = 'round';
            ctx.lineJoin = 'round';
            inkLength = 0;
            signatureInput.value = '';
            pad.style.borderColor = '#94a3b8';
            updateSubmitState();
        }

        function point(e) {
            var r = pad.getBoundingClientRect();
            return {
                x: (e.clientX - r.left) * pad.width / r.width,
                y: (e.clientY - r.top) * pad.height / r.height
            };
        }

        pad.addEventListener('pointerdown', function (e) {
            drawing = true;
            last = point(e);
            pad.setPointerCapture(e.pointerId);
            pad.style.borderColor = '#2563eb';
            e.preventDefault();
        });

        pad.addEventListener('pointermove', function (e) {
            if (!drawing) return;
            var p = point(e);
            ctx.beginPath();
            ctx.moveTo(last.x, last.y);
            ctx.lineTo(p.x, p.y);
            ctx.stroke();
            inkLength += Math.hypot(p.x - last.x, p.y - last.y);
            last = p;
        });

        function endStroke() {
            if (!drawing) return;
            drawing = false;
            if (inkLength >= 40) {
                var dataUrl = pad.toDataURL('image/png');
                signatureInput.value = dataUrl;
                if (customerSig) customerSig.value = dataUrl;
                pad.style.borderColor = '#16a34a';
                saveReturnInspectionDraft(bookingId);
            } else {
                signatureInput.value = '';
                if (customerSig && customerSig.value.startsWith('data:image/')) {
                    customerSig.value = '';
                }
            }
            updateSubmitState();
        }

        pad.addEventListener('pointerup', endStroke);
        pad.addEventListener('pointercancel', endStroke);

        if (clearBtn) {
            clearBtn.addEventListener('click', function () {
                resetPad();
                saveReturnInspectionDraft(bookingId);
            });
        }

        function updateSubmitState() {
            var hint = document.getElementById('returnHint');
            if (hint) {
                hint.textContent = '';
                hint.style.display = 'none';
            }
        }

        // Nếu chưa có chữ ký được khôi phục thì reset khung trắng
        if (!signatureInput.value) {
            resetPad();
        }
    }

    // 6. Lắng nghe mọi thay đổi dữ liệu để tự động lưu nháp
    var watchedIds = [
        'returnOdo', 'returnFuelInput', 'returnFuelSlider', 
        'chkExterior', 'chkInterior', 'chkLights', 'chkTires', 'chkKeys', 'verifyEngineChassisReturn',
        'chkDamage', 'damageType', 'damageDesc', 'estimatedCost', 
        'tollFeeInput', 'chkCleaningFee', 'chkSmokingFee', 'customerSignature'
    ];
    watchedIds.forEach(function(id) {
        var el = document.getElementById(id);
        if (el) {
            el.addEventListener('input', function() {
                saveReturnInspectionDraft(bookingId);
                updateExtraPaymentUI();
            });
            el.addEventListener('change', function() {
                saveReturnInspectionDraft(bookingId);
                updateExtraPaymentUI();
            });
        }
    });

    var incidentDepEl = document.getElementById('incidentDepreciationInput');
    if (incidentDepEl) {
        incidentDepEl.addEventListener('input', function() {
            recalculateFees();
            saveReturnInspectionDraft(bookingId);
            updateExtraPaymentUI();
        });
    }
    var staffAssessEl = document.getElementById('staffIncidentAssessment');
    if (staffAssessEl) {
        staffAssessEl.addEventListener('input', function() {
            saveReturnInspectionDraft(bookingId);
        });
    }

    // 7. Tính toán phụ phí và cập nhật UI thanh toán
    recalculateFees();
    updateExtraPaymentUI();

    // 8. Bắt sự kiện submit form kiểm tra tính hợp lệ & xóa nháp khi hoàn tất
    var form = document.getElementById('returnInspectionForm');
    if (form) {
        form.addEventListener('submit', function (e) {
            var odoInput = document.getElementById('returnOdo');
            var preOdoInput = document.getElementById('preOdo');
            var curr = parseInt(odoInput ? odoInput.value : 0) || 0;
            var prev = parseInt(preOdoInput ? preOdoInput.value : 0) || 0;

            if (curr < prev) {
                alert('Số Km ODO khi trả (' + curr + ' Km) không được nhỏ hơn lúc nhận (' + prev + ' Km)!');
                if (odoInput) odoInput.focus();
                e.preventDefault();
                return false;
            }

            var chkDamage = document.getElementById('chkDamage');
            if (chkDamage && chkDamage.checked) {
                var damageType = document.getElementById('damageType');
                if (!damageType || !damageType.value) {
                    alert('Vui lòng chọn phân loại tổn thất phát sinh!');
                    if (damageType) damageType.focus();
                    e.preventDefault();
                    return false;
                }

                var damageDesc = document.getElementById('damageDesc');
                if (!damageDesc || !damageDesc.value.trim()) {
                    alert('Vui lòng nhập mô tả chi tiết tổn thất!');
                    if (damageDesc) damageDesc.focus();
                    e.preventDefault();
                    return false;
                }

                var estimatedCost = document.getElementById('estimatedCost') || document.getElementById('damageCostInput');
                if (!estimatedCost || !estimatedCost.value || parseFloat(estimatedCost.value) < 0) {
                    alert('Vui lòng nhập chi phí sửa chữa ước tính hợp lệ!');
                    if (estimatedCost) estimatedCost.focus();
                    e.preventDefault();
                    return false;
                }
            }

            // Bỏ kiểm tra chữ ký canvas của khách hàng tại bãi

            // Kiểm tra thanh toán bổ sung trước khi chốt
            var depositEl = document.getElementById('staffDepositAmountVal');
            var initDeposit = parseFloat(depositEl ? depositEl.value : 5000000) || 5000000;
            var damageCost = getDamageCostValue();
            var incidentalFees = document.getElementById('incidentalFees');
            var totalIncidental = parseFloat(incidentalFees ? incidentalFees.value : 0) || 0;
            var totalDeductions = totalIncidental + damageCost;
            var extraCompensationNeeded = (totalDeductions > initDeposit) ? (totalDeductions - initDeposit) : 0;
            var serverExtraPaid = parseFloat(document.getElementById('serverExtraPaidAmount') ? document.getElementById('serverExtraPaidAmount').value : 0) || 0;

            if (extraCompensationNeeded > 0 && serverExtraPaid < extraCompensationNeeded) {
                e.preventDefault();
                var remaining = extraCompensationNeeded - serverExtraPaid;
                alert('Đơn đặt xe này có chi phí đền bù và phụ phí phát sinh vượt cọc cần thanh toán bổ sung: ' + formatMoneyVND(remaining) + '.\n\nVui lòng bấm nút "Thanh toán và hoàn tất trả xe" để khách hàng quét mã chuyển khoản trước khi hoàn tất nghiệm thu trả xe!');
                return false;
            }

            // Hợp lệ hoàn toàn -> xóa draft
            clearReturnInspectionDraft(bookingId);
        });
    }
});

// ========================================================
// BỘ LỌC DANH SÁCH XE (TẤT CẢ / QUÁ HẠN)
// ========================================================

function filterReturnDropdown(type) {
    var dropdown = document.getElementById('activeBookingDropdown');
    var btnAll = document.getElementById('btnFilterAll');
    var btnOverdue = document.getElementById('btnFilterOverdue');

    if (dropdown) {
        var options = dropdown.options;
        for (var i = 1; i < options.length; i++) {
            var opt = options[i];
            var isOverdue = opt.getAttribute('data-overdue') === 'true';
            if (type === 'overdue') {
                opt.style.display = isOverdue ? '' : 'none';
            } else {
                opt.style.display = '';
            }
        }
    }

    var rows = document.querySelectorAll('.return-booking-row');
    var visibleCount = 0;
    rows.forEach(function(row) {
        var isOverdue = row.getAttribute('data-overdue') === 'true';
        if (type === 'overdue') {
            if (isOverdue) {
                row.style.display = '';
                visibleCount++;
            } else {
                row.style.display = 'none';
            }
        } else {
            row.style.display = '';
            visibleCount++;
        }
    });

    var emptyMsgRow = document.getElementById('noOverdueRow');
    if (emptyMsgRow) {
        emptyMsgRow.style.display = (visibleCount === 0 && rows.length > 0) ? '' : 'none';
    }

    if (btnAll && btnOverdue) {
        if (type === 'overdue') {
            btnAll.style.background = '#fff';
            btnAll.style.color = '#1e293b';
            btnAll.style.border = '1.5px solid #cbd5e1';
            btnOverdue.style.background = '#fef2f2';
            btnOverdue.style.color = '#dc2626';
            btnOverdue.style.border = '1.5px solid #ef4444';
        } else {
            btnAll.style.background = '#eff6ff';
            btnAll.style.color = '#1d4ed8';
            btnAll.style.border = '1.5px solid #2563eb';
            btnOverdue.style.background = '#fff';
            btnOverdue.style.color = '#dc2626';
            btnOverdue.style.border = '1.5px solid #f87171';
        }
    }
}

// Đưa các hàm lên window để gọi từ các sự kiện inline trong JSP
window.handleFileSelect = handleFileSelect;
window.removeFileFromInput = removeFileFromInput;
window.setupDragAndDrop = setupDragAndDrop;
window.toggleDamageSection = toggleDamageSection;
window.getDamageCostValue = getDamageCostValue;
window.saveReturnInspectionDraft = saveReturnInspectionDraft;
window.restoreReturnInspectionDraft = restoreReturnInspectionDraft;
window.clearReturnInspectionDraft = clearReturnInspectionDraft;
window.goToExtraPayment = goToExtraPayment;
window.goToExtraPaymentFromSummary = goToExtraPaymentFromSummary;
window.updateExtraPaymentUI = updateExtraPaymentUI;
window.recalculateFees = recalculateFees;
window.onFuelCheckChange = onFuelCheckChange;
window.filterReturnDropdown = filterReturnDropdown;
