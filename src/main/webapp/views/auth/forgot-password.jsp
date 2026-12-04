<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quên mật khẩu - aCRS Car Rental</title>
    <meta name="description" content="Khôi phục mật khẩu tài khoản hệ thống cho thuê xe aCRS qua Email OTP.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* ===== Trang Forgot Password chia 2 cột đồng bộ với Login ===== */
        .login-page {
            display: flex;
            min-height: 100vh;
            background-color: var(--white);
        }
        .login-image {
            flex: 1;
            background-image: url('https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?ixlib=rb-4.0.3&auto=format&fit=crop&w=1200&q=80');
            background-size: cover;
            background-position: center;
            position: relative;
            min-height: 100vh;
        }
        .login-image::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(180deg, rgba(17,17,17,0.15) 0%, rgba(17,17,17,0.82) 100%);
        }
        .login-image-text {
            position: absolute;
            bottom: 60px;
            left: 60px;
            z-index: 10;
            color: var(--white);
            max-width: 420px;
        }
        .login-image-text h2 {
            font-size: 34px;
            color: white;
            margin-bottom: 12px;
        }
        .login-image-text p {
            color: #A1A1AA;
            font-size: 15px;
            line-height: 1.7;
        }
        .login-form-container {
            width: 520px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 60px 56px;
            background: var(--white);
        }
        .login-form-wrapper { max-width: 400px; width: 100%; margin: 0 auto; }

        .back-link {
            color: var(--text-muted);
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 32px;
            font-weight: 500;
            font-size: 14px;
            transition: var(--transition);
        }
        .back-link:hover { color: var(--text-dark); }

        .login-title { font-size: 28px; margin-bottom: 6px; }
        .login-subtitle { color: var(--text-muted); margin-bottom: 24px; font-size: 14.5px; line-height: 1.5; }

        /* Step indicator */
        .step-indicator {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 24px;
        }
        .step-pill {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 12px;
            border-radius: 8px;
            font-size: 12.5px;
            font-weight: 600;
            background: #F4F4F5;
            color: #71717A;
            border: 1px solid #E4E4E7;
        }
        .step-pill.active {
            background: #111827;
            color: #FFFFFF;
            border-color: #111827;
        }
        .step-pill.done {
            background: #ECFDF5;
            color: #059669;
            border-color: #A7F3D0;
        }

        /* Alert lỗi & thành công */
        .alert-error {
            background: #FEF2F2;
            border: 1px solid #FECACA;
            color: #DC2626;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 13.5px;
            display: flex;
            align-items: center;
            gap: 8px;
            line-height: 1.5;
        }
        .alert-success {
            background: #ECFDF5;
            border: 1px solid #A7F3D0;
            color: #059669;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 13.5px;
            display: flex;
            align-items: center;
            gap: 8px;
            line-height: 1.5;
        }

        .input-box { margin-bottom: 18px; }
        .input-box label { display: block; margin-bottom: 8px; font-weight: 600; font-size: 14px; }
        .input-wrap { position: relative; }
        .input-wrap i.left-icon { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: var(--text-muted); }
        .input-box input {
            width: 100%;
            padding: 13px 16px 13px 40px;
            border: 1.5px solid var(--border-color);
            border-radius: 8px;
            font-size: 15px;
            outline: none;
            transition: var(--transition);
            color: var(--text-dark);
            font-family: 'Inter', sans-serif;
            box-sizing: border-box;
        }
        .input-box input:focus { border-color: var(--primary-color); box-shadow: 0 0 0 3px rgba(17,17,17,0.06); }
        .input-box input.otp-input {
            letter-spacing: 6px;
            font-weight: 700;
            font-size: 17px;
        }

        .toggle-pw {
            position: absolute; right: 14px; top: 50%;
            transform: translateY(-50%);
            cursor: pointer; color: var(--text-muted);
            background: none; border: none; padding: 0;
        }
        .toggle-pw:hover { color: var(--text-dark); }

        .helper-links {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 16px;
            font-size: 13.5px;
        }
        .helper-links a, .helper-links button {
            color: var(--accent-color);
            font-weight: 600;
            background: none;
            border: none;
            padding: 0;
            cursor: pointer;
            font-family: inherit;
            font-size: 13.5px;
        }
        .helper-links a:hover, .helper-links button:hover {
            text-decoration: underline;
        }

        .register-prompt {
            text-align: center;
            margin-top: 32px;
            color: var(--text-muted);
            font-size: 14px;
        }
        .register-prompt a { color: var(--text-dark); font-weight: 600; }

        @media (max-width: 900px) {
            .login-image { display: none; }
            .login-form-container { width: 100%; padding: 40px 24px; }
        }
    </style>
</head>
<body>
    <div class="login-page">
        <!-- ===== Cột trái: Banner ===== -->
        <div class="login-image">
            <div class="login-image-text">
                <a href="${pageContext.request.contextPath}/" class="logo" style="color:white; font-size:28px; margin-bottom:20px; display:block;">
                    <i class="fa-solid fa-car"></i> aCRS.
                </a>
                <h2>Khôi phục quyền truy cập.</h2>
                <p>Xác thực email tài khoản qua mã OTP được gửi trực tiếp vào hộp thư của bạn để thiết lập lại mật khẩu an toàn.</p>
            </div>
        </div>

        <!-- ===== Cột phải: Form Quên mật khẩu ===== -->
        <div class="login-form-container">
            <div class="login-form-wrapper">
                <a href="${pageContext.request.contextPath}/login" class="back-link">
                    <i class="fa-solid fa-arrow-left"></i> Quay lại đăng nhập
                </a>

                <h1 class="login-title">Quên mật khẩu?</h1>
                <c:choose>
                    <c:when test="${step == 2}">
                        <p class="login-subtitle">
                            Chúng tôi đã gửi mã OTP gồm 6 chữ số đến hộp thư <strong><c:out value="${sessionScope.fpEmail}"/></strong>. Vui lòng nhập mã và mật khẩu mới bên dưới.
                        </p>
                    </c:when>
                    <c:otherwise>
                        <p class="login-subtitle">
                            Nhập địa chỉ email đã đăng ký tài khoản của bạn để nhận mã xác thực OTP qua email.
                        </p>
                    </c:otherwise>
                </c:choose>

                <!-- Step Indicator -->
                <div class="step-indicator">
                    <div class="step-pill ${step == 2 ? 'done' : 'active'}">
                        <i class="fa-solid ${step == 2 ? 'fa-circle-check' : 'fa-envelope'}"></i>
                        <span>1. Nhận OTP qua Email</span>
                    </div>
                    <div class="step-pill ${step == 2 ? 'active' : ''}">
                        <i class="fa-solid fa-key"></i>
                        <span>2. Đặt mật khẩu mới</span>
                    </div>
                </div>

                <%-- Thông báo thành công --%>
                <c:if test="${not empty successMessage}">
                    <div class="alert-success">
                        <i class="fa-solid fa-circle-check"></i>
                        <span><c:out value="${successMessage}"/></span>
                    </div>
                </c:if>

                <%-- Thông báo lỗi --%>
                <c:if test="${not empty errorMessage}">
                    <div class="alert-error" id="error-alert">
                        <i class="fa-solid fa-circle-exclamation"></i>
                        <span><c:out value="${errorMessage}"/></span>
                    </div>
                </c:if>

                <c:choose>
                    <%-- ================= BƯỚC 2: NHẬP OTP TỪ EMAIL & MẬT KHẨU MỚI ================= --%>
                    <c:when test="${step == 2}">
                        <form action="${pageContext.request.contextPath}/forgot-password" method="POST" id="resetPasswordForm">
                            <input type="hidden" name="action" value="resetPassword">

                            <div class="input-box">
                                <label for="otp">Mã xác thực OTP trong Email (6 chữ số)</label>
                                <div class="input-wrap">
                                    <i class="fa-solid fa-shield-halved left-icon"></i>
                                    <input type="text" id="otp" name="otp" class="otp-input"
                                           maxlength="6" placeholder="••••••"
                                           value="<c:out value='${not empty inputOtp ? inputOtp : ""}'/>"
                                           required autocomplete="one-time-code" autofocus>
                                </div>
                            </div>

                            <div class="input-box">
                                <label for="newPassword">Mật khẩu mới</label>
                                <div class="input-wrap">
                                    <i class="fa-solid fa-lock left-icon"></i>
                                    <input type="password" id="newPassword" name="newPassword"
                                           placeholder="Tối thiểu 6 ký tự" minlength="6"
                                           required autocomplete="new-password">
                                    <button type="button" class="toggle-pw" onclick="togglePass('newPassword', 'pwIcon1')" title="Hiện/ẩn mật khẩu">
                                        <i class="fa-regular fa-eye" id="pwIcon1"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="input-box">
                                <label for="confirmPassword">Xác nhận mật khẩu mới</label>
                                <div class="input-wrap">
                                    <i class="fa-solid fa-lock left-icon"></i>
                                    <input type="password" id="confirmPassword" name="confirmPassword"
                                           placeholder="Nhập lại mật khẩu mới" minlength="6"
                                           required autocomplete="new-password">
                                    <button type="button" class="toggle-pw" onclick="togglePass('confirmPassword', 'pwIcon2')" title="Hiện/ẩn mật khẩu">
                                        <i class="fa-regular fa-eye" id="pwIcon2"></i>
                                    </button>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary"
                                    style="width:100%; justify-content:center; padding:14px; font-size:15px; margin-top:8px;">
                                <i class="fa-solid fa-check-double"></i>
                                Đặt lại mật khẩu
                            </button>
                        </form>

                        <div class="helper-links">
                            <a href="${pageContext.request.contextPath}/forgot-password?step=1">
                                <i class="fa-solid fa-rotate-left"></i> Đổi email khác
                            </a>
                            <form action="${pageContext.request.contextPath}/forgot-password" method="POST" style="display:inline;">
                                <input type="hidden" name="action" value="resendOtp">
                                <button type="submit">
                                    <i class="fa-solid fa-paper-plane"></i> Gửi lại mã OTP qua Email
                                </button>
                            </form>
                        </div>
                    </c:when>

                    <%-- ================= BƯỚC 1: NHẬP EMAIL ================= --%>
                    <c:otherwise>
                        <form action="${pageContext.request.contextPath}/forgot-password" method="POST" id="verifyEmailForm">
                            <input type="hidden" name="action" value="verifyEmail">

                            <div class="input-box">
                                <label for="email">Địa chỉ Email đã đăng ký</label>
                                <div class="input-wrap">
                                    <i class="fa-regular fa-envelope left-icon"></i>
                                    <input type="email" id="email" name="email"
                                           placeholder="name@example.com"
                                           value="<c:out value='${not empty inputEmail ? inputEmail : ""}'/>"
                                           required autocomplete="email" autofocus>
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary" id="sendOtpBtn"
                                    style="width:100%; justify-content:center; padding:14px; font-size:15px; margin-top:8px;">
                                <i class="fa-solid fa-paper-plane"></i>
                                Gửi mã OTP qua Email
                            </button>
                        </form>
                    </c:otherwise>
                </c:choose>

                <p class="register-prompt">
                    Đã nhớ lại mật khẩu? <a href="${pageContext.request.contextPath}/login">Đăng nhập ngay</a>
                </p>
            </div>
        </div>
    </div>

    <script>
        function togglePass(inputId, iconId) {
            const pwInput = document.getElementById(inputId);
            const pwIcon = document.getElementById(iconId);
            if (!pwInput || !pwIcon) return;
            if (pwInput.type === 'password') {
                pwInput.type = 'text';
                pwIcon.classList.replace('fa-eye', 'fa-eye-slash');
            } else {
                pwInput.type = 'password';
                pwIcon.classList.replace('fa-eye-slash', 'fa-eye');
            }
        }

        const verifyForm = document.getElementById('verifyEmailForm');
        if (verifyForm) {
            verifyForm.addEventListener('submit', function () {
                const btn = document.getElementById('sendOtpBtn');
                if (btn) {
                    btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang gửi email OTP...';
                    btn.disabled = true;
                }
            });
        }
    </script>
</body>
</html>
