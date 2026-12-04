<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Trang chủ - aCRS Car Rental</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* ===== Navbar ===== */
        header { background: white; border-bottom: 1px solid var(--border-color); position: sticky; top: 0; z-index: 100; }
        .navbar { display: flex; justify-content: space-between; align-items: center; height: 72px; max-width: 1280px; margin: 0 auto; padding: 0 24px; }
        .logo { font-size: 22px; font-weight: 800; color: #111; letter-spacing: -0.03em; }
        .nav-user { display: flex; align-items: center; gap: 16px; }
        .user-chip { display: flex; align-items: center; gap: 10px; background: #f4f4f5; padding: 6px 14px; border-radius: 100px; font-weight: 600; font-size: 14px; }
        .user-chip .avatar { width: 28px; height: 28px; background: #111; border-radius: 50%; color: white; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; }

        /* ===== Hero ===== */
        .hero-customer {
            min-height: calc(100vh - 72px);
            display: flex; align-items: center; justify-content: center;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            text-align: center;
            padding: 60px 24px;
        }
        .hero-content { max-width: 600px; }
        .welcome-badge {
            display: inline-flex; align-items: center; gap: 8px;
            background: #ECFDF5; color: #059669; border: 1px solid #A7F3D0;
            padding: 6px 16px; border-radius: 100px;
            font-size: 13px; font-weight: 600; margin-bottom: 28px;
        }
        .hero-content h1 { font-size: 52px; line-height: 1.1; margin-bottom: 16px; color: #111; }
        .hero-content h1 span { color: #71717A; font-weight: 300; }
        .hero-content p { font-size: 17px; color: #71717A; margin-bottom: 40px; line-height: 1.7; }

        /* ===== Coming Soon Cards ===== */
        .feature-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-top: 48px; text-align: left; }
        .feature-card { background: white; border: 1px solid #e4e4e7; border-radius: 12px; padding: 20px; }
        .feature-card .icon { font-size: 24px; margin-bottom: 12px; }
        .feature-card h3 { font-size: 15px; font-weight: 700; margin-bottom: 6px; }
        .feature-card p { font-size: 13px; color: #71717A; line-height: 1.6; margin: 0; }
        .coming-soon-tag { background: #FEF3C7; color: #D97706; font-size: 11px; font-weight: 600; padding: 2px 8px; border-radius: 4px; margin-left: 8px; }

        @media (max-width: 640px) {
            .feature-grid { grid-template-columns: 1fr; }
            .hero-content h1 { font-size: 36px; }
        }
    </style>
</head>
<body>
    <!-- ===== NAVBAR ===== -->
    <header>
        <nav class="navbar">
            <a href="${pageContext.request.contextPath}/home" class="logo">
                <i class="fa-solid fa-car"></i> aCRS.
            </a>
            <div class="nav-user">
                <div class="user-chip">
                    <div class="avatar">
                        ${fn:substring(sessionScope.fullName, 0, 1)}
                    </div>
                    ${sessionScope.fullName}
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline" style="padding:8px 16px; font-size:14px;">
                    <i class="fa-solid fa-right-from-bracket"></i> Đăng xuất
                </a>
            </div>
        </nav>
    </header>

    <!-- ===== HERO ===== -->
    <section class="hero-customer">
        <div class="hero-content">
            <div class="welcome-badge">
                <i class="fa-solid fa-circle-check"></i>
                Đăng nhập thành công
            </div>

            <h1>Xin chào, <br><span>${sessionScope.fullName}</span> 👋</h1>
            <p>Chào mừng bạn đến với hệ thống cho thuê xe <strong>aCRS</strong>.<br>
               Các tính năng dành cho khách hàng đang được phát triển.</p>

            <div style="display:flex; gap:12px; justify-content:center; flex-wrap:wrap;">
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline">
                    <i class="fa-solid fa-right-from-bracket"></i> Đăng xuất
                </a>
            </div>

            <!-- Các tính năng sắp ra mắt -->
            <div class="feature-grid">
                <div class="feature-card">
                    <div class="icon">🚗</div>
                    <h3>Xem danh sách xe <span class="coming-soon-tag">UC01</span></h3>
                    <p>Khám phá hàng trăm mẫu xe đẳng cấp với đầy đủ thông số kỹ thuật.</p>
                </div>
                <div class="feature-card">
                    <div class="icon">📅</div>
                    <h3>Đặt xe <span class="coming-soon-tag">UC15</span></h3>
                    <p>Chọn xe, chọn ngày thuê và thanh toán trực tuyến qua VNPay.</p>
                </div>
                <div class="feature-card">
                    <div class="icon">📋</div>
                    <h3>Lịch sử đặt xe <span class="coming-soon-tag">UC17</span></h3>
                    <p>Theo dõi toàn bộ các chuyến thuê xe và trạng thái đơn hàng.</p>
                </div>
            </div>
        </div>
    </section>
</body>
</html>
