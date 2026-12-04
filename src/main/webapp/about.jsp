<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Về chúng tôi - ThueNhanh</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .about-hero {
            background-image: linear-gradient(rgba(17, 17, 17, 0.7), rgba(17, 17, 17, 0.7)), url('https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=1600&q=80');
            background-size: cover;
            background-position: center;
            color: #fff;
            padding: 100px 0;
            text-align: center;
        }
        .about-hero h1 { font-size: 48px; font-weight: 800; margin-bottom: 20px; }
        .about-hero p { font-size: 18px; max-width: 700px; margin: 0 auto; line-height: 1.6; color: #e4e4e7; }
        
        .section-title { font-size: 32px; font-weight: 700; text-align: center; margin-bottom: 40px; color: #111; }
        .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 40px; align-items: center; }
        
        .team-card { background: #fff; border: 1px solid #e4e4e7; border-radius: 12px; padding: 24px; text-align: center; transition: transform 0.3s; }
        .team-card:hover { transform: translateY(-5px); box-shadow: 0 10px 30px rgba(0,0,0,0.05); }
        .team-avatar { width: 100px; height: 100px; border-radius: 50%; background: #f4f4f5; margin: 0 auto 16px; display: flex; align-items: center; justify-content: center; font-size: 32px; color: #111; font-weight: 700; }
        .team-role { color: #059669; font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 8px; }
        .team-name { font-size: 18px; font-weight: 700; color: #111; margin-bottom: 4px; }
        .team-id { color: #71717a; font-size: 14px; }
    </style>
</head>
<body>

    <!-- Synchronized Customer Header Navigation -->
    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <!-- Hero -->
    <div class="about-hero">
        <div class="container">
            <h1>Về ThueNhanh (aCRS)</h1>
            <p>Hệ thống Quản lý & Cho thuê xe tự lái trực tuyến được xây dựng với mục tiêu mang lại trải nghiệm di chuyển dễ dàng, minh bạch và an toàn nhất cho người Việt.</p>
        </div>
    </div>

    <!-- Sứ mệnh -->
    <div style="padding: 80px 0; background: #fff;">
        <div class="container grid-2">
            <div>
                <h2 style="font-size: 32px; font-weight: 700; margin-bottom: 20px; color: #111;">Sứ mệnh của chúng tôi</h2>
                <p style="font-size: 16px; color: #52525b; line-height: 1.8; margin-bottom: 16px;">
                    Dự án <strong>aCRS - Car Rental Booking System</strong> được khởi nguồn từ đồ án môn học SWP391. Chúng tôi nhận thấy thị trường thuê xe truyền thống còn nhiều bất cập về thủ tục rườm rà, thiếu minh bạch về giá cả và tình trạng xe.
                </p>
                <p style="font-size: 16px; color: #52525b; line-height: 1.8; margin-bottom: 24px;">
                    Chính vì vậy, ThueNhanh ra đời mang theo giải pháp số hóa toàn diện: từ việc tra cứu xe, đặt cọc trực tuyến qua VNPay, cho đến quy trình nhận/trả xe siêu tốc tại các bãi đỗ trung tâm. Mọi thứ đều được thiết kế để phục vụ bạn một cách trọn vẹn nhất.
                </p>
                <div style="display: flex; gap: 20px;">
                    <div style="background: #f4f4f5; padding: 16px; border-radius: 8px; flex: 1;">
                        <i class="fa-solid fa-shield-halved" style="font-size: 24px; color: #111; margin-bottom: 12px;"></i>
                        <h4 style="font-weight: 700; margin-bottom: 6px;">Minh bạch 100%</h4>
                        <p style="font-size: 13px; color: #71717a;">Không phí ẩn, rõ ràng lịch sử bảo dưỡng.</p>
                    </div>
                    <div style="background: #f4f4f5; padding: 16px; border-radius: 8px; flex: 1;">
                        <i class="fa-solid fa-bolt" style="font-size: 24px; color: #111; margin-bottom: 12px;"></i>
                        <h4 style="font-weight: 700; margin-bottom: 6px;">Nhanh gọn</h4>
                        <p style="font-size: 13px; color: #71717a;">Nhận xe chỉ trong 5 phút tại các trạm dịch vụ.</p>
                    </div>
                </div>
            </div>
            <div style="border-radius: 16px; overflow: hidden; box-shadow: 0 20px 40px rgba(0,0,0,0.1);">
                <img src="https://images.unsplash.com/photo-1541899481282-d53bffe3c35d?auto=format&fit=crop&w=800&q=80" alt="Sứ mệnh" style="width: 100%; display: block;">
            </div>
        </div>
    </div>

    <!-- Chính sách & Quy định -->
    <div style="padding: 80px 0; background: #fafafa; border-top: 1px solid #e4e4e7; border-bottom: 1px solid #e4e4e7;">
        <div class="container">
            <h2 class="section-title">Quy định & Chính sách vận hành (Mô hình B2C)</h2>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 30px;">
                <div style="background: #fff; padding: 30px; border-radius: 12px; border: 1px solid #e4e4e7; box-shadow: 0 4px 6px rgba(0,0,0,0.02);">
                    <div style="width: 48px; height: 48px; background: #e0e7ff; color: #4f46e5; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 24px; margin-bottom: 20px;">
                        <i class="fa-solid fa-file-contract"></i>
                    </div>
                    <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 12px; color: #111;">Thủ tục nhận xe</h3>
                    <ul style="color: #52525b; font-size: 14px; line-height: 1.8; padding-left: 18px; margin: 0;">
                        <li>Khách hàng bắt buộc xuất trình <strong>CCCD (hoặc CMND)</strong> bản gốc và <strong>Giấy phép lái xe (B1/B2)</strong> hợp lệ.</li>
                        <li>Ký biên bản bàn giao và đối chiếu hình ảnh tình trạng xe trước khi rời bãi.</li>
                    </ul>
                </div>
                
                <div style="background: #fff; padding: 30px; border-radius: 12px; border: 1px solid #e4e4e7; box-shadow: 0 4px 6px rgba(0,0,0,0.02);">
                    <div style="width: 48px; height: 48px; background: #dcfce7; color: #16a34a; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 24px; margin-bottom: 20px;">
                        <i class="fa-solid fa-money-bill-transfer"></i>
                    </div>
                    <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 12px; color: #111;">Đặt cọc & Thanh toán</h3>
                    <ul style="color: #52525b; font-size: 14px; line-height: 1.8; padding-left: 18px; margin: 0;">
                        <li>Toàn bộ chi phí thuê xe và tiền đặt cọc phải được thanh toán 100% qua cổng VNPay khi đặt đơn.</li>
                        <li>Tiền cọc sẽ được hoàn trả tự động sau khi trừ đi các phụ phí phát sinh (nếu có).</li>
                    </ul>
                </div>

                <div style="background: #fff; padding: 30px; border-radius: 12px; border: 1px solid #e4e4e7; box-shadow: 0 4px 6px rgba(0,0,0,0.02);">
                    <div style="width: 48px; height: 48px; background: #fee2e2; color: #dc2626; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 24px; margin-bottom: 20px;">
                        <i class="fa-solid fa-triangle-exclamation"></i>
                    </div>
                    <h3 style="font-size: 18px; font-weight: 700; margin-bottom: 12px; color: #111;">Phụ phí phát sinh</h3>
                    <ul style="color: #52525b; font-size: 14px; line-height: 1.8; padding-left: 18px; margin: 0;">
                        <li><strong>Trả xe muộn:</strong> Phạt theo block mỗi giờ tùy thuộc vào dòng xe.</li>
                        <li><strong>Vệ sinh/Hư hỏng:</strong> Khấu trừ trực tiếp vào tiền cọc dựa trên biên bản giám định của nhân viên.</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>

    <!-- Đội ngũ phát triển -->
    <div style="padding: 80px 0; background: #fff;">
        <div class="container">
            <h2 class="section-title">Đội ngũ phát triển (Nhóm SWP391)</h2>
            <p style="text-align: center; color: #52525b; margin-bottom: 40px; max-width: 600px; margin-left: auto; margin-right: auto;">
                Dự án được xây dựng và phát triển bởi 5 sinh viên nhiệt huyết, áp dụng mô hình kiến trúc MVC và các công nghệ Java Servlet hiện đại.
            </p>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 24px;">
                
                <div class="team-card" style="border: 2px solid #111;">
                    <div class="team-avatar">H</div>
                    <div class="team-role">⭐ Trưởng nhóm</div>
                    <div class="team-name">Lê Đại Hiếu</div>
                    <div class="team-id">HE180153</div>
                </div>

                <div class="team-card">
                    <div class="team-avatar">L</div>
                    <div class="team-role">Thành viên</div>
                    <div class="team-name">Phạm Thành Long</div>
                    <div class="team-id">HE194930</div>
                </div>

                <div class="team-card">
                    <div class="team-avatar">L</div>
                    <div class="team-role">Thành viên</div>
                    <div class="team-name">Vũ Đức Lực</div>
                    <div class="team-id">HE186800</div>
                </div>

                <div class="team-card">
                    <div class="team-avatar">B</div>
                    <div class="team-role">Thành viên</div>
                    <div class="team-name">Hoàng Phúc Bình</div>
                    <div class="team-id">HE181897</div>
                </div>

                <div class="team-card">
                    <div class="team-avatar">S</div>
                    <div class="team-role">Thành viên</div>
                    <div class="team-name">Phan Trung Sơn</div>
                    <div class="team-id">HE191342</div>
                </div>

            </div>
        </div>
    </div>

        <!-- Footer -->
    <footer style="background: #0f172a; color: #f8fafc; padding: 42px 0 22px 0; margin-top: 60px;">
        <div class="container">
            <div style="display: grid; grid-template-columns: 1.5fr 1fr 1fr 1.2fr; gap: 32px; margin-bottom: 28px;">
                <div>
                    <a href="${pageContext.request.contextPath}/home" style="color: #fff; font-size: 22px; font-weight: 800; text-decoration: none; display: inline-flex; align-items: center; gap: 8px; margin-bottom: 12px;">
                        <i class="fa-solid fa-car" style="color: #38bdf8;"></i> ThueNhanh.
                    </a>
                    <p style="color: #94a3b8; font-size: 13.5px; line-height: 1.6; margin: 0; max-width: 300px;">
                        Nền tảng thuê xe tự lái trực tuyến chuẩn mực mới. Trải nghiệm đặt giữ chỗ minh bạch, nhận và trả xe nhanh chóng tại bãi xe trung tâm.
                    </p>
                </div>

                <div>
                    <h4 style="font-size: 14px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #cbd5e1; margin-bottom: 14px;">Điều hướng</h4>
                    <ul style="list-style: none; padding: 0; margin: 0; font-size: 13.5px; line-height: 2;">
                        <li><a href="${pageContext.request.contextPath}/home" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Trang chủ</a></li>
                        <li><a href="${pageContext.request.contextPath}/vehicles" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Danh mục xe</a></li>
                        <c:if test="${not empty sessionScope.user}">
                            <li><a href="${pageContext.request.contextPath}/my-bookings" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Chuyến đi của tôi</a></li>
                        </c:if>
                        <li><a href="${pageContext.request.contextPath}/policies" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Chính sách & FAQ</a></li>
                    </ul>
                </div>

                <div>
                    <h4 style="font-size: 14px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #cbd5e1; margin-bottom: 14px;">Chính sách</h4>
                    <ul style="list-style: none; padding: 0; margin: 0; font-size: 13.5px; line-height: 2;">
                        <li><a href="${pageContext.request.contextPath}/about.jsp" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Về chúng tôi</a></li>
                        <li><a href="${pageContext.request.contextPath}/about.jsp" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Chính sách cọc & hoàn tiền</a></li>
                        <li><a href="${pageContext.request.contextPath}/about.jsp" style="color: #94a3b8; text-decoration: none; transition: color 0.2s;">Cam kết trách nhiệm</a></li>
                    </ul>
                </div>

                <div>
                    <h4 style="font-size: 14px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #cbd5e1; margin-bottom: 14px;">Hỗ trợ trạm</h4>
                    <div style="color: #94a3b8; font-size: 13.5px; line-height: 1.8;">
                        <p style="margin: 0 0 6px 0;"><i class="fa-solid fa-location-dot" style="color: #38bdf8; width: 18px;"></i> Bãi xe Trung tâm aCRS, Hà Nội</p>
                        <p style="margin: 0 0 6px 0;"><i class="fa-solid fa-phone" style="color: #38bdf8; width: 18px;"></i> Hotline: <strong style="color: #fff;">1900 6868</strong></p>
                        <p style="margin: 0;"><i class="fa-solid fa-envelope" style="color: #38bdf8; width: 18px;"></i> support@carrental.vn</p>
                    </div>
                </div>
            </div>

            <div style="border-top: 1px solid rgba(255, 255, 255, 0.1); padding-top: 18px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; color: #64748b; font-size: 12.5px;">
                <div>© 2026 ThueNhanh - Hệ thống cho thuê xe tự lái (aCRS).</div>
                <div>Đồ án tốt nghiệp / Chuyên ngành KTPM (SWP391)</div>
            </div>
        </div>
    </footer>

</body>
</html>
