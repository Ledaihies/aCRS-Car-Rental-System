<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - aCRS Car Rental</title>
    <meta name="description" content="Đăng nhập vào hệ thống cho thuê xe aCRS để đặt xe và quản lý tài khoản của bạn.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* ===== Trang Login chia 2 cột ===== */
        .login-page {
            display: flex;
            min-height: 100vh;
            background-color: var(--white);
        }
        /* Cột trái: Banner ảnh xe */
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
        /* Cột phải: Form đăng nhập */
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
            margin-bottom: 44px;
            font-weight: 500;
            font-size: 14px;
            transition: var(--transition);
        }
        .back-link:hover { color: var(--text-dark); }

        .login-title { font-size: 30px; margin-bottom: 6px; }
        .login-subtitle { color: var(--text-muted); margin-bottom: 36px; font-size: 15px; }

        /* Alert lỗi */
        .alert-error {
            background: #FEF2F2;
            border: 1px solid #FECACA;
            color: #DC2626;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 24px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        /* Alert thành công (sau logout) */
        .alert-success {
            background: #ECFDF5;
            border: 1px solid #A7F3D0;
            color: #059669;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 24px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .input-box { margin-bottom: 20px; }
        .input-box label { display: block; margin-bottom: 8px; font-weight: 600; font-size: 14px; }
        .input-wrap { position: relative; }
        .input-wrap i { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); color: var(--text-muted); }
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
        }
        .input-box input:focus { border-color: var(--primary-color); box-shadow: 0 0 0 3px rgba(17,17,17,0.06); }
        .input-box input.error-field { border-color: #EF4444; }

        /* Toggle hiện/ẩn mật khẩu */
        .toggle-pw {
            position: absolute; right: 14px; top: 50%;
            transform: translateY(-50%);
            cursor: pointer; color: var(--text-muted);
            background: none; border: none; padding: 0;
        }
        .toggle-pw:hover { color: var(--text-dark); }

        .forgot-pass {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 28px;
            font-size: 14px;
        }
        .forgot-pass label { display: flex; align-items: center; gap: 8px; cursor: pointer; }
        .forgot-pass a { color: var(--accent-color); font-weight: 500; }

        .divider {
            display: flex; align-items: center;
            text-align: center; margin: 28px 0;
            color: var(--text-muted); font-size: 13px;
        }
        .divider::before, .divider::after { content: ''; flex: 1; border-bottom: 1px solid var(--border-color); }
        .divider:not(:empty)::before { margin-right: .5em; }
        .divider:not(:empty)::after { margin-left: .5em; }

        .btn-google {
            background: var(--white);
            border: 1.5px solid var(--border-color);
            color: var(--text-dark);
            width: 100%;
            justify-content: center;
            padding: 13px;
            transition: var(--transition);
        }
        .btn-google:hover { background: var(--bg-main); border-color: var(--text-dark); }
        .btn-google img, .btn-google svg { width: 18px; height: 18px; flex-shrink: 0; }

        .register-prompt {
            text-align: center;
            margin-top: 36px;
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
                <h2>Bắt đầu hành trình của bạn.</h2>
                <p>Truy cập hàng trăm mẫu xe đẳng cấp cùng dịch vụ hỗ trợ khách hàng vượt trội 24/7.</p>
            </div>
        </div>

        <!-- ===== Cột phải: Form đăng nhập ===== -->
        <div class="login-form-container">
            <div class="login-form-wrapper">
                <a href="${pageContext.request.contextPath}/" class="back-link">
                    <i class="fa-solid fa-arrow-left"></i> Quay lại trang chủ
                </a>

                <h1 class="login-title">Đăng nhập</h1>
                <p class="login-subtitle">Vui lòng nhập thông tin tài khoản của bạn.</p>

                <%-- Thông báo đặt lại mật khẩu thành công --%>
                <c:if test="${param.reset == 'success'}">
                    <div class="alert-success">
                        <i class="fa-solid fa-circle-check"></i>
                        Đặt lại mật khẩu thành công! Vui lòng đăng nhập bằng mật khẩu mới.
                    </div>
                </c:if>

                <%-- Thông báo đăng xuất thành công --%>
                <c:if test="${param.logout == 'success'}">
                    <div class="alert-success">
                        <i class="fa-solid fa-circle-check"></i>
                        Bạn đã đăng xuất thành công.
                    </div>
                </c:if>

                <%-- Thông báo yêu cầu đăng nhập khi thuê xe --%>
                <c:if test="${not empty redirect || not empty param.redirect}">
                    <div class="alert-success" style="background:#EFF6FF; border-color:#BFDBFE; color:#1D4ED8;">
                        <i class="fa-solid fa-circle-info"></i>
                        Vui lòng đăng nhập tài khoản để tiếp tục xác nhận đặt xe.
                    </div>
                </c:if>

                <%-- Thông báo lỗi từ LoginServlet --%>
                <c:if test="${not empty errorMessage}">
                    <div class="alert-error" id="error-alert">
                        <i class="fa-solid fa-circle-exclamation"></i>
                        ${errorMessage}
                    </div>
                </c:if>

                <%-- Form đăng nhập --%>
                <form action="${pageContext.request.contextPath}/login" method="POST" id="loginForm" novalidate>
                    <input type="hidden" name="redirect" value="<c:out value='${not empty redirect ? redirect : param.redirect}'/>">
                    <div class="input-box">
                        <label for="email">Email</label>
                        <div class="input-wrap">
                            <i class="fa-regular fa-envelope"></i>
                            <input type="email" id="email" name="email"
                                   placeholder="name@example.com"
                                   value="${not empty inputEmail ? inputEmail : ''}"
                                   class="${not empty errorMessage ? 'error-field' : ''}"
                                   required autocomplete="email">
                        </div>
                    </div>

                    <div class="input-box">
                        <label for="password">Mật khẩu</label>
                        <div class="input-wrap">
                            <i class="fa-solid fa-lock"></i>
                            <input type="password" id="password" name="password"
                                   placeholder="••••••••"
                                   class="${not empty errorMessage ? 'error-field' : ''}"
                                   required autocomplete="current-password">
                            <button type="button" class="toggle-pw" id="togglePw" title="Hiện/ẩn mật khẩu">
                                <i class="fa-regular fa-eye" id="pwIcon"></i>
                            </button>
                        </div>
                    </div>

                    <div class="forgot-pass">
                        <label>
                            <input type="checkbox" name="rememberMe"> Ghi nhớ đăng nhập
                        </label>
                        <a href="${pageContext.request.contextPath}/forgot-password">Quên mật khẩu?</a>
                    </div>

                    <button type="submit" class="btn btn-primary" id="loginBtn"
                            style="width:100%; justify-content:center; padding:14px; font-size:15px;">
                        <i class="fa-solid fa-right-to-bracket"></i>
                        Đăng nhập
                    </button>
                </form>

                <div class="divider">HOẶC TIẾP TỤC VỚI</div>

                <a href="${pageContext.request.contextPath}/auth/google" class="btn btn-google"
                   style="text-decoration:none; display:flex; align-items:center; justify-content:center; gap:10px; box-sizing:border-box;">
                    <svg width="18" height="18" viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
                        <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
                        <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
                        <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>
                        <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
                        <path fill="none" d="M0 0h48v48H0z"/>
                    </svg>
                    <span>Đăng nhập bằng Google</span>
                </a>

                <p class="register-prompt">
                    Chưa có tài khoản? <a href="${pageContext.request.contextPath}/register">Đăng ký ngay</a>
                </p>
            </div>
        </div>
    </div>

    <script>
        // Toggle hiện/ẩn mật khẩu
        document.getElementById('togglePw').addEventListener('click', function () {
            const pwInput = document.getElementById('password');
            const pwIcon = document.getElementById('pwIcon');
            if (pwInput.type === 'password') {
                pwInput.type = 'text';
                pwIcon.classList.replace('fa-eye', 'fa-eye-slash');
            } else {
                pwInput.type = 'password';
                pwIcon.classList.replace('fa-eye-slash', 'fa-eye');
            }
        });

        // Xóa class lỗi khi người dùng bắt đầu nhập lại
        document.getElementById('email').addEventListener('input', function () {
            this.classList.remove('error-field');
            document.getElementById('password').classList.remove('error-field');
            const alert = document.getElementById('error-alert');
            if (alert) alert.style.display = 'none';
        });

        // Hiệu ứng loading khi submit
        document.getElementById('loginForm').addEventListener('submit', function () {
            const btn = document.getElementById('loginBtn');
            btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang đăng nhập...';
            btn.disabled = true;
        });

        // Reset nút về trạng thái ban đầu nếu trang được load lại
        // (VD: bấm Back từ trang 404, hoặc server trả về lỗi)
        window.addEventListener('pageshow', function (event) {
            const btn = document.getElementById('loginBtn');
            if (btn) {
                btn.innerHTML = '<i class="fa-solid fa-right-to-bracket"></i> Đăng nhập';
                btn.disabled = false;
            }
        });
    </script>
</body>
</html>
