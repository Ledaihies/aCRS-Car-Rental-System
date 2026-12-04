<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chính sách thuê xe & Câu hỏi thường gặp (FAQ) - aCRS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-blue: #1e40af;
            --primary-dark: #0f172a;
            --accent-green: #16a34a;
            --accent-orange: #ea580c;
            --bg-card: #ffffff;
            --border-light: #e2e8f0;
        }
        body {
            background-color: #f8fafc;
            color: #1e293b;
            font-family: 'Inter', sans-serif;
            line-height: 1.6;
            margin: 0;
            padding: 0;
        }
        .policy-hero {
            background: linear-gradient(135deg, #0f172a 0%, #1e3a8a 100%);
            color: #fff;
            padding: 60px 0 45px 0;
            text-align: center;
        }
        .policy-hero h1 {
            font-size: 34px;
            font-weight: 800;
            margin-bottom: 12px;
            letter-spacing: -0.5px;
        }
        .policy-hero p {
            font-size: 16px;
            color: #94a3b8;
            max-width: 650px;
            margin: 0 auto;
        }
        .policy-nav-tabs {
            display: flex;
            justify-content: center;
            gap: 12px;
            margin-top: 30px;
            flex-wrap: wrap;
        }
        .tab-btn {
            background: rgba(255, 255, 255, 0.12);
            color: #e2e8f0;
            border: 1px solid rgba(255, 255, 255, 0.2);
            padding: 10px 22px;
            border-radius: 9999px;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.2s ease;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .tab-btn:hover, .tab-btn.active {
            background: #ffffff;
            color: #0f172a;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }
        .policy-container {
            max-width: 1050px;
            margin: 40px auto 70px auto;
            padding: 0 20px;
        }
        .section-box {
            background: var(--bg-card);
            border-radius: 16px;
            border: 1px solid var(--border-light);
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
            padding: 32px;
            margin-bottom: 32px;
        }
        .section-header {
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 2px solid #f1f5f9;
            padding-bottom: 16px;
            margin-bottom: 24px;
        }
        .section-header i {
            font-size: 24px;
            color: #2563eb;
            background: #eff6ff;
            width: 48px;
            height: 48px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 12px;
        }
        .section-header h2 {
            font-size: 20px;
            font-weight: 800;
            color: #0f172a;
            margin: 0;
        }
        .grid-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
        }
        .rule-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px;
        }
        .rule-card h3 {
            font-size: 16px;
            font-weight: 700;
            color: #1e293b;
            margin: 0 0 10px 0;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .rule-card p, .rule-card li {
            font-size: 13.5px;
            color: #475569;
            margin: 0;
        }
        .rule-card ul {
            padding-left: 20px;
            margin: 8px 0 0 0;
        }

        /* Bảng biểu phí */
        .policy-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
            margin-top: 14px;
        }
        .policy-table th {
            background: #f1f5f9;
            color: #334155;
            font-weight: 700;
            padding: 12px 16px;
            text-align: left;
            border-bottom: 2px solid #cbd5e1;
        }
        .policy-table td {
            padding: 14px 16px;
            border-bottom: 1px solid #e2e8f0;
            color: #1e293b;
        }
        .policy-table tr:hover {
            background: #f8fafc;
        }
        .badge-refund {
            background: #dcfce7;
            color: #166534;
            padding: 4px 10px;
            border-radius: 6px;
            font-weight: 700;
            font-size: 12.5px;
            display: inline-block;
        }
        .badge-charge {
            background: #fee2e2;
            color: #991b1b;
            padding: 4px 10px;
            border-radius: 6px;
            font-weight: 700;
            font-size: 12.5px;
            display: inline-block;
        }

        /* FAQ Accordion */
        .faq-item {
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            margin-bottom: 12px;
            overflow: hidden;
            background: #ffffff;
            transition: all 0.2s ease;
        }
        .faq-item.active {
            border-color: #93c5fd;
            box-shadow: 0 4px 12px rgba(37,99,235,0.06);
        }
        .faq-question {
            padding: 16px 20px;
            cursor: pointer;
            font-weight: 700;
            font-size: 15px;
            color: #0f172a;
            display: flex;
            justify-content: space-between;
            align-items: center;
            user-select: none;
            background: #fff;
        }
        .faq-question:hover {
            background: #f8fafc;
        }
        .faq-question i {
            transition: transform 0.3s ease;
            color: #64748b;
        }
        .faq-item.active .faq-question i {
            transform: rotate(180deg);
            color: #2563eb;
        }
        .faq-answer {
            max-height: 0;
            overflow: hidden;
            transition: max-height 0.3s ease-out;
            padding: 0 20px;
            background: #f8fafc;
            color: #334155;
            font-size: 14px;
            line-height: 1.6;
        }
        .faq-item.active .faq-answer {
            padding: 16px 20px 20px 20px;
            max-height: 500px;
            border-top: 1px solid #f1f5f9;
        }

        /* Search Box FAQ */
        .faq-search-box {
            position: relative;
            margin-bottom: 24px;
        }
        .faq-search-box input {
            width: 100%;
            padding: 14px 20px 14px 44px;
            border-radius: 10px;
            border: 1.5px solid #cbd5e1;
            font-size: 14.5px;
            outline: none;
            box-sizing: border-box;
            transition: border-color 0.2s;
        }
        .faq-search-box input:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37,99,235,0.1);
        }
        .faq-search-box i {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 16px;
        }
    </style>
</head>
<body>

    <!-- Synchronized Header Navigation -->
    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <!-- Hero Section -->
    <section class="policy-hero">
        <div class="container" style="max-width: 900px; margin: 0 auto; padding: 0 20px;">
            <h1>Chính Sách Thuê Xe & Giải Đáp Thắc Mắc</h1>
            <p>Minh bạch 100% về điều kiện nhận xe, quy định cọc thế chân, biểu phí hủy đơn và các câu hỏi thường gặp.</p>
            
            <div class="policy-nav-tabs">
                <a href="#section-identity" class="tab-btn"><i class="fa-solid fa-id-card"></i> Giấy tờ nhận xe</a>
                <a href="#section-cancellation" class="tab-btn"><i class="fa-solid fa-calendar-xmark"></i> Biểu phí hủy đơn</a>
                <a href="#section-deposit" class="tab-btn"><i class="fa-solid fa-qrcode"></i> Tiền cọc VietQR</a>
                <a href="#section-surcharges" class="tab-btn"><i class="fa-solid fa-clock"></i> Phạt quá giờ & Phụ phí</a>
                <a href="#section-terms" class="tab-btn"><i class="fa-solid fa-file-contract"></i> Điều khoản pháp lý</a>
                <a href="#section-faq" class="tab-btn"><i class="fa-solid fa-circle-question"></i> Câu hỏi thường gặp</a>
                <a href="${pageContext.request.contextPath}/policies.html" class="tab-btn" target="_blank" style="background: rgba(37,99,235,0.25); border-color: #60a5fa;"><i class="fa-solid fa-up-right-from-square"></i> Toàn văn Hợp đồng (Bản in)</a>
            </div>
        </div>
    </section>

    <!-- Main Content -->
    <div class="policy-container">

        <!-- 1. Điều kiện nhận xe & Giấy tờ gốc -->
        <div class="section-box" id="section-identity">
            <div class="section-header">
                <i class="fa-solid fa-id-card"></i>
                <div>
                    <h2>1. Điều kiện người lái & Hồ sơ nhận xe tại trạm</h2>
                    <small style="color: #64748b;">Quy định đối chiếu thực tế khi nhân viên bàn giao xe</small>
                </div>
            </div>

            <div class="grid-cards">
                <div class="rule-card">
                    <h3><i class="fa-solid fa-address-card" style="color: #2563eb;"></i> Căn cước công dân (CCCD)</h3>
                    <p>Khách hàng cần mang <strong>CCCD gắn chip chính chủ</strong> (bản gốc còn hạn sử dụng) trùng khớp với thông tin đã đăng ký trên hệ thống để nhân viên kiểm tra, chụp ảnh lưu hồ sơ bàn giao.</p>
                </div>
                <div class="rule-card">
                    <h3><i class="fa-solid fa-id-badge" style="color: #16a34a;"></i> Giấy phép lái xe (GPLX)</h3>
                    <p>Yêu cầu <strong>GPLX bản gốc Hạng B1, B2 trở lên</strong> còn hiệu lực pháp luật. Người lái xe phải đảm bảo đủ sức khỏe và điều kiện điều khiển phương tiện theo Luật Giao thông Đường bộ.</p>
                </div>
                <div class="rule-card">
                    <h3><i class="fa-solid fa-signature" style="color: #ea580c;"></i> Ký biên bản & Chụp ảnh đối chiếu</h3>
                    <p>Nhân viên tại trạm sẽ đối chiếu người thực tế nhận xe, kiểm tra chỉ số ODO, mức xăng và chụp ảnh 4 góc xe. Khách hàng ký xác nhận điện tử trên Canvas trước khi nhận chìa khóa.</p>
                </div>
            </div>
        </div>

        <!-- 2. Biểu phí hủy đơn đặt xe (Cancellation Policy) -->
        <div class="section-box" id="section-cancellation">
            <div class="section-header">
                <i class="fa-solid fa-calendar-xmark" style="color: #dc2626; background: #fef2f2;"></i>
                <div>
                    <h2>2. Chính sách & Biểu phí hủy đơn đặt xe</h2>
                    <small style="color: #64748b;">Áp dụng cho đơn đã thanh toán tiền thuê xe online qua VNPay</small>
                </div>
            </div>

            <p style="font-size: 14.5px; color: #475569; margin-bottom: 16px;">
                Nhằm đảm bảo quyền lợi giữ xe cho khách hàng và tính khả dụng của xe tại bãi, hệ thống áp dụng cơ chế hoàn tiền tự động theo mốc thời gian khách hàng thực hiện thao tác Hủy đơn trên trang chi tiết chuyến đi:
            </p>

            <table class="policy-table">
                <thead>
                    <tr>
                        <th style="width: 25%;">Thời điểm gửi yêu cầu hủy</th>
                        <th style="width: 25%;">Tỷ lệ hoàn tiền thuê</th>
                        <th style="width: 25%;">Phí phạt hủy đơn</th>
                        <th>Hình thức hoàn trả</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><strong>Hủy trước giờ nhận ≥ 24 giờ</strong></td>
                        <td><span class="badge-refund"><i class="fa-solid fa-check"></i> Hoàn 100% tiền thuê</span></td>
                        <td><strong style="color: #166534;">Miễn phí (0%)</strong></td>
                        <td>Tự động hoàn về tài khoản thanh toán ban đầu qua VNPay.</td>
                    </tr>
                    <tr>
                        <td><strong>Hủy từ 6 giờ đến 24 giờ trước giờ nhận</strong></td>
                        <td><span class="badge-refund">Hoàn 70% tiền thuê</span></td>
                        <td><span class="badge-charge">Phạt 30% tiền thuê</span></td>
                        <td>Khấu trừ 30% chi phí chuẩn bị xe, hoàn 70% còn lại trong 24h.</td>
                    </tr>
                    <tr>
                        <td><strong>Hủy dưới 6 giờ trước giờ nhận</strong></td>
                        <td><span class="badge-charge"><i class="fa-solid fa-xmark"></i> Không hoàn tiền (0%)</span></td>
                        <td><strong style="color: #dc2626;">Phạt 100% tiền thuê</strong></td>
                        <td>Do xe đã được chuẩn bị và giữ cố định không thể phân bổ cho khách khác.</td>
                    </tr>
                </tbody>
            </table>

            <div style="margin-top: 18px; background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 12px 16px; font-size: 13px; color: #166534;">
                <i class="fa-solid fa-circle-info"></i> <strong>Lưu ý:</strong> Tiền cọc xe (Deposit) chỉ thu khi khách đến nhận xe tại bãi. Trường hợp hủy đơn trước khi nhận xe, khách hàng chưa nộp cọc nên không phát sinh trừ cọc.
            </div>
        </div>

        <!-- 3. Quy định Tiền cọc VietQR & Hoàn cọc Napas 24/7 -->
        <div class="section-box" id="section-deposit">
            <div class="section-header">
                <i class="fa-solid fa-qrcode" style="color: #0284c7; background: #f0f9ff;"></i>
                <div>
                    <h2>3. Quy định Tiền cọc thế chân 100% Không dùng tiền mặt </h2>
                    <small style="color: #64748b;">Thu cọc qua VietQR MBBank - Hoàn cọc tự động qua cổng Napas 24/7 Payout</small>
                </div>
            </div>

            <div class="grid-cards">
                <div class="rule-card">
                    <h3><i class="fa-solid fa-arrow-right-to-bracket" style="color: #0284c7;"></i> Nộp cọc lúc nhận xe</h3>
                    <p>Khi đến bãi nhận xe, khách hàng quét mã <strong>VietQR MBBank</strong> động hiển thị tại màn hình nhân viên. Nội dung chuyển khoản định dạng <code>COC XE [Mã đơn]</code>. Tiền cọc vào thẳng tài khoản công ty, không thu tiền mặt.</p>
                </div>
                <div class="rule-card">
                    <h3><i class="fa-solid fa-building-columns" style="color: #16a34a;"></i> Đăng ký STK nhận hoàn cọc</h3>
                    <p>Nhân viên nhập thông tin ngân hàng thụ hưởng của khách (Số tài khoản, Tên chủ tài khoản, Tên ngân hàng) vào hệ thống đối soát biên bản quyết toán cọc.</p>
                </div>
                <div class="rule-card">
                    <h3><i class="fa-solid fa-money-bill-transfer" style="color: #8b5cf6;"></i> Hoàn cọc tức thì khi trả xe</h3>
                    <p>Sau khi kết thúc nghiệm thu xe và khấu trừ các phụ phí (nếu có), lệnh chuyển tiền <strong>Napas 24/7 Payout</strong> tự động hoàn trả số dư cọc về đúng STK khách đã khai báo.</p>
                </div>
            </div>
        </div>

        <!-- 4. Chính sách Phụ phí & Phạt trả xe quá giờ -->
        <div class="section-box" id="section-surcharges">
            <div class="section-header">
                <i class="fa-solid fa-clock-rotate-left" style="color: #ea580c; background: #fff7ed;"></i>
                <div>
                    <h2>4. Biểu phí phụ thu trả xe quá giờ & Phụ phí dịch vụ</h2>
                    <small style="color: #64748b;">Các khoản chi phí phát sinh nếu bàn giao xe sai lệch so với hợp đồng ban đầu</small>
                </div>
            </div>

            <table class="policy-table">
                <thead>
                    <tr>
                        <th>Loại phụ thu phát sinh</th>
                        <th>Mức phụ thu tiêu chuẩn</th>
                        <th>Ghi chú nghiệp vụ</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><strong>Trả xe quá giờ quy định (Late Fee)</strong></td>
                        <td><strong style="color: #dc2626;">100.000 VNĐ / giờ</strong></td>
                        <td>Hệ thống tính tự động theo chênh lệch giờ thực trả so với giờ trên hợp đồng. Nếu trả quá 5 giờ sẽ tính tròn thêm 1 ngày thuê.</td>
                    </tr>
                    <tr>
                        <td><strong>Vệ sinh xe bẩn / Hút thuốc trên xe</strong></td>
                        <td><strong>150.000 VNĐ</strong></td>
                        <td>Áp dụng khi xe có mùi thuốc lá, thức ăn nặng mùi hoặc bám bùn đất nội thất cần đem rửa dịch vụ.</td>
                    </tr>
                    <tr>
                        <td><strong>Chi phí hư hại vượt cọc (Extra Deficit)</strong></td>
                        <td><strong>Tính theo báo giá thực tế</strong></td>
                        <td>Nếu tổng phụ phí + tiền bồi thường va chạm vượt tiền cọc, khách hàng quét mã VietQR nộp bù tại trạm trước khi đóng hợp đồng.</td>
                    </tr>
                </tbody>
            </table>
        </div>

        <!-- 5. Tóm tắt Điều khoản Hợp đồng & Trách nhiệm pháp lý -->
        <div class="section-box" id="section-terms">
            <div class="section-header">
                <i class="fa-solid fa-file-contract" style="color: #1e40af; background: #dbeafe;"></i>
                <div style="flex-grow: 1;">
                    <h2>5. Điều khoản Hợp đồng điện tử &amp; Quy định trách nhiệm pháp lý</h2>
                    <small style="color: #64748b;">Trích yếu các quy định cốt lõi có giá trị pháp lý ràng buộc giữa Bên Thuê và ThueNhanh</small>
                </div>
                <div>
                    <a href="${pageContext.request.contextPath}/policies.html" target="_blank" class="btn" style="background: #0f172a; color: #fff; padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 6px;">
                        <i class="fa-solid fa-arrow-up-right-from-square"></i> Xem toàn văn 10 Điều khoản
                    </a>
                </div>
            </div>

            <div class="grid-cards">
                <div class="rule-card">
                    <h3><i class="fa-solid fa-shield-halved" style="color: #dc2626;"></i> Trách nhiệm Phạt nguội vi phạm</h3>
                    <p>Khách hàng chịu <strong>100% trách nhiệm</strong> đối với mọi vi phạm Luật Giao thông và biên bản phạt nguội phát sinh trong suốt thời gian nhận - trả xe. Trách nhiệm này có hiệu lực ngay cả khi hợp đồng đã hoàn tất và đã hoàn cọc.</p>
                </div>
                <div class="rule-card">
                    <h3><i class="fa-solid fa-handshake" style="color: #2563eb;"></i> Hiệu lực Hợp đồng điện tử</h3>
                    <p>Theo Luật Giao dịch điện tử 2023, việc tích chọn "Tôi đồng ý với Điều khoản thuê xe" và thanh toán trực tuyến có <strong>giá trị pháp lý tương đương hợp đồng văn bản có chữ ký</strong> giữa hai bên.</p>
                </div>
                <div class="rule-card">
                    <h3><i class="fa-solid fa-car-burst" style="color: #ea580c;"></i> Bồi thường sự cố &amp; Xe nằm xưởng</h3>
                    <p>Trường hợp va chạm hỏng hóc, ngoài chi phí sửa chữa thay thế phụ tùng, khách hàng có trách nhiệm bồi thường <strong>tiền thuê xe những ngày xe nằm xưởng chờ phục hồi</strong> theo giá thuê niêm yết.</p>
                </div>
            </div>

            <div style="margin-top: 20px; background: #f8fafc; border: 1px dashed #cbd5e1; border-radius: 10px; padding: 16px 20px; display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap;">
                <div>
                    <strong style="color: #0f172a; font-size: 14.5px;"><i class="fa-solid fa-print"></i> Cần in hoặc xem toàn văn bản hợp đồng pháp lý đầy đủ?</strong>
                    <div style="font-size: 13px; color: #64748b; margin-top: 2px;">Văn bản bao gồm đầy đủ 10 điều khoản chi tiết, căn cứ pháp lý và mẫu biên bản nghiệm thu xe.</div>
                </div>
                <a href="${pageContext.request.contextPath}/policies.html" target="_blank" style="background: #2563eb; color: #fff; padding: 10px 20px; border-radius: 8px; font-size: 13.5px; font-weight: 700; text-decoration: none; white-space: nowrap; display: inline-flex; align-items: center; gap: 8px;">
                    Xem Hợp đồng đầy đủ <i class="fa-solid fa-arrow-right"></i>
                </a>
            </div>
        </div>

        <!-- 6. Câu hỏi thường gặp (FAQ) Accordion -->
        <div class="section-box" id="section-faq">
            <div class="section-header">
                <i class="fa-solid fa-circle-question" style="color: #6366f1; background: #eef2ff;"></i>
                <div>
                    <h2>6. Câu hỏi thường gặp (FAQ)</h2>
                    <small style="color: #64748b;">Giải đáp nhanh những thắc mắc phổ biến nhất của khách hàng</small>
                </div>
            </div>

            <div class="faq-search-box">
                <i class="fa-solid fa-magnifying-glass"></i>
                <input type="text" id="faqSearchInput" placeholder="Tìm kiếm nhanh câu hỏi (Ví dụ: đặt cọc, bằng lái, hủy xe, phạt nguội...)..." onkeyup="filterFaq()">
            </div>

            <div id="faqList">
                <div class="faq-item active">
                    <div class="faq-question" onclick="toggleFaq(this)">
                        <span>1. Tôi có thể nhận xe thay cho người đứng tên trên hợp đồng không?</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </div>
                    <div class="faq-answer">
                        Không. Nhằm đảm bảo an toàn và tính pháp lý cao nhất cho phương tiện, người đến nhận xe bắt buộc phải là người đứng tên trên hợp đồng, xuất trình bản gốc CCCD và Giấy phép lái xe hợp lệ để nhân viên trạm đối chiếu và ký biên bản điện tử.
                    </div>
                </div>

                <div class="faq-item">
                    <div class="faq-question" onclick="toggleFaq(this)">
                        <span>2. Tôi có thể nộp tiền cọc bằng tiền mặt tại bãi xe không?</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </div>
                    <div class="faq-answer">
                        Hệ thống aCRS áp dụng quy trình 100% Cashless (Không dùng tiền mặt) để đảm bảo an toàn tài chính và minh bạch sổ sách. Khách hàng nộp cọc bằng cách quét mã VietQR MBBank trực tiếp qua App ngân hàng bất kỳ, và nhận lại tiền hoàn cọc tự động qua Napas 24/7.
                    </div>
                </div>

                <div class="faq-item">
                    <div class="faq-question" onclick="toggleFaq(this)">
                        <span>3. Sau khi trả xe, bao lâu thì tôi nhận lại được tiền hoàn cọc?</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </div>
                    <div class="faq-answer">
                        Ngay sau khi nhân viên kiểm tra xe đạt chuẩn và chốt biên bản nghiệm thu trả xe, hệ thống sẽ kích hoạt lệnh chuyển khoản tự động Napas 24/7 hoàn tiền cọc về STK ngân hàng của Quý khách chỉ trong vòng vài giây đến vài phút.
                    </div>
                </div>

                <div class="faq-item">
                    <div class="faq-question" onclick="toggleFaq(this)">
                        <span>4. Trách nhiệm xử lý phạt nguội vi phạm giao thông được quy định thế nào?</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </div>
                    <div class="faq-answer">
                        Theo quy định tại Điều khoản thuê xe của aCRS, khách hàng tự chịu trách nhiệm hoàn toàn đối với mọi lỗi vi phạm giao thông hoặc phạt nguội phát sinh trong khoảng thời gian lăn bánh của chuyến đi. Doanh nghiệp sẽ trích xuất hợp đồng và cung cấp thông tin người lái cho cơ quan Công an/CSGT theo đúng quy định pháp luật.
                    </div>
                </div>

                <div class="faq-item">
                    <div class="faq-question" onclick="toggleFaq(this)">
                        <span>5. Tôi muốn gia hạn thêm thời gian thuê xe thì phải làm thế nào?</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </div>
                    <div class="faq-answer">
                        Quý khách có thể vào mục "Chuyến đi của tôi" -> "Chi tiết đơn đặt xe" và bấm nút "Yêu cầu gia hạn thuê xe", chọn thời gian gia hạn mong muốn. Hệ thống sẽ kiểm tra lịch đặt của xe và chuyển yêu cầu tới Quản lý để phê duyệt nhanh chóng.
                    </div>
                </div>

                <div class="faq-item">
                    <div class="faq-question" onclick="toggleFaq(this)">
                        <span>6. Nếu xe gặp sự cố va quệt trên đường đi thì tôi cần xử lý ra sao?</span>
                        <i class="fa-solid fa-chevron-down"></i>
                    </div>
                    <div class="faq-answer">
                        Quý khách hãy giữ nguyên hiện trường, chụp ảnh chi tiết các góc hư hại và bấm "Báo cáo sự cố trên đường" trong ứng dụng, hoặc liên hệ Hotline trạm 1900 6868. Khách hàng có thể chọn tự đem xe đến garage uy tín khắc phục hoặc mang về trạm để bộ phận kỹ thuật đánh giá phương án xử lý tốt nhất.
                    </div>
                </div>
            </div>
        </div>

    </div>

    <!-- Footer -->
    <footer style="background: #0f172a; color: #f8fafc; padding: 40px 0 20px 0;">
        <div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px; text-align: center;">
            <p style="color: #94a3b8; font-size: 14px; margin-bottom: 12px;">© 2026 ThueNhanh - Hệ thống Quản lý &amp; Cho thuê xe tự lái trực tuyến (aCRS).</p>
            <p style="color: #64748b; font-size: 13px; margin: 0;">Mọi thắc mắc cần hỗ trợ khẩn cấp, vui lòng liên hệ Hotline: <strong style="color: #38bdf8;">1900 6868</strong></p>
        </div>
    </footer>

    <script>
        function toggleFaq(elem) {
            const item = elem.parentElement;
            item.classList.toggle('active');
        }

        function filterFaq() {
            const input = document.getElementById('faqSearchInput').value.toLowerCase();
            const items = document.querySelectorAll('#faqList .faq-item');
            items.forEach(item => {
                const qText = item.querySelector('.faq-question span').innerText.toLowerCase();
                const aText = item.querySelector('.faq-answer').innerText.toLowerCase();
                if (qText.includes(input) || aText.includes(input)) {
                    item.style.display = 'block';
                } else {
                    item.style.display = 'none';
                }
            });
        }
    </script>
</body>
</html>
