"use strict";
(() => {
    const form = document.getElementById("verification-form");
    if (!form) return;
    const result = document.getElementById("verification-result");
    const value = id => document.getElementById(id).value.trim();
    const normalized = text => text.normalize("NFC").trim().replace(/\s+/g, " ").toLocaleLowerCase("vi");
    const next = document.getElementById("verification-next");
    const show = (text, ok = false) => {
        if (next) next.hidden = !ok;
        result.textContent = text;
        result.className = ok ? "verification-success" : "error";
        result.hidden = false;
        result.focus();
    };
    // No submission or storage of identity data in this UI-only verification step.
    form.addEventListener("submit", event => event.preventDefault());
    form.addEventListener("input", () => { result.hidden = true; if (next) next.hidden = true; });
    document.getElementById("check-verification").addEventListener("click", () => {
        if (form.querySelector("fieldset").disabled) return;
        if (form.querySelector('input[name="decision"]:checked').value === "rejected") {
            if (!value("reason")) return show("Vui lòng ghi lý do từ chối xác minh.");
            return show("Đã kiểm tra nội dung từ chối. Không tiếp tục giao xe. Kết quả này chưa được lưu.");
        }
        const errors = [];
        if (!value("document-name") || normalized(value("document-name")) !== normalized(form.dataset.customerName)) errors.push("Họ tên trên giấy tờ phải trùng với khách hàng của booking.");
        if (!value("citizen") || value("citizen").toUpperCase() !== document.getElementById("stored-citizen").textContent.trim().toUpperCase()) errors.push("Số CCCD/Hộ chiếu chưa trùng với hồ sơ booking.");
        if (!document.getElementById("identity-original").checked) errors.push("Cần đối chiếu bản gốc giấy tờ tùy thân và ảnh chân dung.");
        if (!value("license-number") || !value("license-class")) errors.push("Nhập số GPLX và hạng GPLX.");
        const expiry = value("license-expiry");
        if (!expiry || !document.getElementById("license-expiry").validity.valid || expiry < form.dataset.returnDate) errors.push("GPLX phải còn hiệu lực đến hết ngày trả xe.");
        if (!document.getElementById("license-original").checked || !document.getElementById("license-compatible").checked) errors.push("Cần xác nhận GPLX bản gốc trùng khớp và hạng bằng phù hợp với xe thuê.");
        if (errors.length) return show(errors.join("\n"));
        show("Thông tin đối chiếu hợp lệ. Tiếp tục kiểm tra xe; ảnh giấy tờ sẽ được lưu vào hồ sơ ở bước bàn giao.", true);
    });
    [["identity-photo", "identity-preview"], ["license-photo", "license-preview"]].forEach(([inputId, previewId]) => {
        const input = document.getElementById(inputId), preview = document.getElementById(previewId);
        let url;
        input.addEventListener("change", () => {
            if (url) URL.revokeObjectURL(url);
            preview.hidden = true; preview.removeAttribute("src");
            const file = input.files[0];
            if (!file) return;
            if (!["image/jpeg", "image/png"].includes(file.type) || file.size > 5 * 1024 * 1024) {
                input.value = ""; return show("Chọn ảnh JPG hoặc PNG, tối đa 5 MB mỗi ảnh.");
            }
            url = URL.createObjectURL(file);
            preview.onload = () => { preview.hidden = false; };
            preview.onerror = () => { input.value = ""; preview.hidden = true; show("Không đọc được ảnh. Vui lòng chọn ảnh khác."); URL.revokeObjectURL(url); };
            preview.src = url;
        });
        window.addEventListener("pagehide", () => { if (url) URL.revokeObjectURL(url); });
    });
})();
