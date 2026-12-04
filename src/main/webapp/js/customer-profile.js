/**
 * Customer Profile Client-side logic (UC11)
 * Handles client-side validation for profile and password change.
 */

document.addEventListener("DOMContentLoaded", function () {
    const profileForm = document.getElementById("profileForm");

    if (profileForm) {
        profileForm.addEventListener("submit", function (e) {
            let isValid = true;

            // Clear previous errors
            document.querySelectorAll(".field-error").forEach(el => el.textContent = "");
            document.querySelectorAll(".form-control-input").forEach(el => el.classList.remove("has-error"));

            // 1. Full name validation
            const fullNameInput = document.querySelector("input[name='fullName']");
            if (fullNameInput) {
                const val = fullNameInput.value.trim();
                if (!val) {
                    showFieldError("fullName", "Họ và tên không được để trống.");
                    fullNameInput.classList.add("has-error");
                    isValid = false;
                } else if (val.length > 100) {
                    showFieldError("fullName", "Họ và tên tối đa 100 ký tự.");
                    fullNameInput.classList.add("has-error");
                    isValid = false;
                }
            }

            // 2. Phone validation (10 digits starting with 0)
            const phoneInput = document.querySelector("input[name='phone']");
            if (phoneInput) {
                const val = phoneInput.value.trim();
                const phoneRegex = /^0[0-9]{9}$/;
                if (!phoneRegex.test(val)) {
                    showFieldError("phone", "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng số 0.");
                    phoneInput.classList.add("has-error");
                    isValid = false;
                }
            }

            // 3. Citizen ID / Passport validation (BR-16)
            const citizenIdInput = document.querySelector("input[name='citizenId']");
            if (citizenIdInput) {
                const val = citizenIdInput.value.trim();
                const cccdRegex = /^[0-9]{12}$/;
                const passportRegex = /^[A-Za-z0-9]{8,12}$/;
                if (!val) {
                    showFieldError("citizenId", "Số CCCD hoặc Hộ chiếu không được để trống.");
                    citizenIdInput.classList.add("has-error");
                    isValid = false;
                } else if (!cccdRegex.test(val) && !passportRegex.test(val)) {
                    showFieldError("citizenId", "Số định danh phải gồm 12 chữ số CCCD hoặc mã Hộ chiếu hợp lệ (8-12 ký tự).");
                    citizenIdInput.classList.add("has-error");
                    isValid = false;
                }
            }

            // 4. Password validation (if user typed currentPassword)
            const curPass = document.querySelector("input[name='currentPassword']");
            const newPass = document.querySelector("input[name='newPassword']");
            const confirmPass = document.querySelector("input[name='confirmPassword']");

            if (curPass && curPass.value.trim() !== "") {
                if (!newPass || newPass.value.length < 6) {
                    showFieldError("newPassword", "Mật khẩu mới phải có ít nhất 6 ký tự.");
                    if (newPass) newPass.classList.add("has-error");
                    isValid = false;
                } else if (curPass.value === newPass.value) {
                    showFieldError("newPassword", "Mật khẩu mới không được trùng với mật khẩu hiện tại.");
                    newPass.classList.add("has-error");
                    isValid = false;
                }

                if (!confirmPass || confirmPass.value !== newPass.value) {
                    showFieldError("confirmPassword", "Xác nhận mật khẩu mới không khớp.");
                    if (confirmPass) confirmPass.classList.add("has-error");
                    isValid = false;
                }
            }

            if (!isValid) {
                e.preventDefault();
                // Scroll to first error
                const firstError = document.querySelector(".has-error");
                if (firstError) {
                    firstError.scrollIntoView({ behavior: "smooth", block: "center" });
                    firstError.focus();
                }
            }
        });
    }
});

function showFieldError(fieldName, message) {
    const errContainer = document.getElementById("error-" + fieldName);
    if (errContainer) {
        errContainer.textContent = message;
    }
}
