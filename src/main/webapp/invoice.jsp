<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hóa đơn điện tử GTGT #${invoiceNumber} - aCRS Car Rental</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Playfair+Display:ital,wght@1,600&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #1e3a8a;
            --primary-light: #eff6ff;
            --accent: #059669;
            --border-color: #cbd5e1;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            --bg-page: #f1f5f9;
        }
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background-color: var(--bg-page);
            color: var(--text-dark);
            line-height: 1.5;
            padding: 24px 15px;
        }
        .action-bar {
            max-width: 950px;
            margin: 0 auto 20px auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: #ffffff;
            padding: 14px 24px;
            border-radius: 12px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.06);
            border: 1px solid #e2e8f0;
        }
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            border-radius: 8px;
            font-size: 13.5px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.2s ease;
            border: none;
        }
        .btn-back {
            background: #f1f5f9;
            color: #334155;
        }
        .btn-back:hover {
            background: #e2e8f0;
            color: #0f172a;
        }
        .btn-print {
            background: #1e40af;
            color: #ffffff;
        }
        .btn-print:hover {
            background: #1d4ed8;
        }
        .btn-pdf {
            background: #059669;
            color: #ffffff;
        }
        .btn-pdf:hover {
            background: #047857;
        }

        /* Invoice Container */
        .invoice-paper {
            max-width: 950px;
            margin: 0 auto 30px auto;
            background: #ffffff;
            padding: 42px 48px;
            border-radius: 12px;
            box-shadow: 0 10px 25px -5px rgba(0,0,0,0.08), 0 8px 10px -6px rgba(0,0,0,0.04);
            position: relative;
            border: 1.5px solid #cbd5e1;
            overflow: hidden;
        }

        /* Subtle Watermark */
        .watermark {
            position: absolute;
            top: 45%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(-30deg);
            font-size: 58px;
            font-weight: 800;
            color: rgba(30, 58, 138, 0.035);
            text-transform: uppercase;
            letter-spacing: 6px;
            pointer-events: none;
            white-space: nowrap;
            z-index: 1;
        }

        /* Header Grid */
        .inv-header {
            display: grid;
            grid-template-columns: 1fr 280px;
            gap: 24px;
            padding-bottom: 20px;
            border-bottom: 2px solid #1e3a8a;
            position: relative;
            z-index: 2;
        }
        .company-info h2 {
            font-size: 16px;
            font-weight: 800;
            color: #1e3a8a;
            text-transform: uppercase;
            margin-bottom: 6px;
            line-height: 1.35;
        }
        .company-info p {
            font-size: 12.5px;
            color: #334155;
            margin-bottom: 3px;
            line-height: 1.45;
        }
        .company-info strong {
            color: #0f172a;
        }

        .inv-meta-box {
            background: #f8fafc;
            border: 1.5px solid #cbd5e1;
            border-radius: 8px;
            padding: 12px 16px;
            text-align: left;
            font-size: 12.5px;
        }
        .meta-line {
            display: flex;
            justify-content: space-between;
            margin-bottom: 4px;
            color: #475569;
        }
        .meta-line strong {
            color: #0f172a;
            font-family: 'Inter', monospace;
        }
        .inv-number-val {
            font-size: 15px;
            font-weight: 800;
            color: #dc2626;
            letter-spacing: 1px;
        }

        /* Title Section */
        .inv-title-section {
            text-align: center;
            margin: 22px 0 16px 0;
            position: relative;
            z-index: 2;
        }
        .inv-title {
            font-size: 23px;
            font-weight: 800;
            color: #1e3a8a;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }
        .inv-subtitle {
            font-size: 12px;
            color: #64748b;
            font-style: italic;
            margin-top: 2px;
        }
        .inv-date-text {
            font-size: 13px;
            color: #334155;
            margin-top: 6px;
            font-weight: 600;
        }

        /* Tax Authority Box */
        .tax-code-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #eff6ff;
            border: 1px dashed #3b82f6;
            padding: 6px 16px;
            border-radius: 6px;
            margin-top: 8px;
            font-size: 12px;
            color: #1e40af;
        }
        .tax-code-badge strong {
            font-family: monospace;
            font-size: 13px;
            letter-spacing: 0.5px;
        }

        /* Buyer Info Section */
        .buyer-box {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 16px 20px;
            margin: 18px 0 22px 0;
            font-size: 13px;
            position: relative;
            z-index: 2;
        }
        .buyer-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 8px 24px;
        }
        .buyer-row {
            display: flex;
            gap: 8px;
        }
        .buyer-lbl {
            color: #64748b;
            min-width: 135px;
            flex-shrink: 0;
            font-weight: 500;
        }
        .buyer-val {
            color: #0f172a;
            font-weight: 600;
            flex: 1;
        }

        /* Items Table */
        .inv-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
            margin-bottom: 18px;
            position: relative;
            z-index: 2;
        }
        .inv-table th {
            background: #1e3a8a;
            color: #ffffff;
            padding: 10px 12px;
            font-weight: 700;
            font-size: 12.5px;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            border: 1px solid #1e3a8a;
        }
        .inv-table td {
            padding: 10px 12px;
            border: 1px solid #cbd5e1;
            color: #1e293b;
            vertical-align: top;
        }
        .inv-table tbody tr:nth-child(even) {
            background: #f8fafc;
        }
        .text-center { text-align: center; }
        .text-right { text-align: right; }

        .service-title {
            font-weight: 700;
            color: #0f172a;
            font-size: 13.5px;
        }
        .service-desc {
            font-size: 11.5px;
            color: #475569;
            margin-top: 3px;
            line-height: 1.4;
        }

        /* VAT Summary Box */
        .vat-summary-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
            margin-bottom: 16px;
            position: relative;
            z-index: 2;
        }
        .vat-summary-table td {
            padding: 8px 12px;
            border: 1px solid #cbd5e1;
        }
        .vat-summary-table .lbl {
            font-weight: 600;
            color: #334155;
            background: #f8fafc;
        }
        .vat-summary-table .val {
            text-align: right;
            font-weight: 700;
            color: #0f172a;
        }
        .vat-summary-table .grand-row td {
            background: #eff6ff;
            border-top: 2px solid #1e3a8a;
            padding: 12px;
        }
        .vat-summary-table .grand-lbl {
            font-size: 14px;
            font-weight: 800;
            color: #1e3a8a;
            text-transform: uppercase;
        }
        .vat-summary-table .grand-val {
            font-size: 16px;
            font-weight: 800;
            color: #1e3a8a;
        }

        /* In-words box */
        .words-section {
            background: #fafaf9;
            border: 1px dashed #cbd5e1;
            border-radius: 6px;
            padding: 10px 16px;
            font-size: 13px;
            margin-bottom: 24px;
            position: relative;
            z-index: 2;
        }
        .words-section strong {
            color: #1e3a8a;
        }
        .words-section em {
            color: #0f172a;
            font-weight: 600;
            font-style: italic;
        }

        /* Signatures Section */
        .signatures-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 32px;
            margin-top: 24px;
            text-align: center;
            position: relative;
            z-index: 2;
        }
        .sig-col h5 {
            font-size: 13.5px;
            font-weight: 800;
            color: #1e3a8a;
            text-transform: uppercase;
            margin-bottom: 2px;
        }
        .sig-col .sub {
            font-size: 11.5px;
            color: #64748b;
            font-style: italic;
        }
        .sig-box {
            min-height: 120px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            margin: 12px 0 8px 0;
        }

        /* Digital Stamp Badge */
        .digital-cert-badge {
            border: 1.5px solid #dc2626;
            background: #fff8f8;
            color: #991b1b;
            padding: 12px 18px;
            border-radius: 8px;
            text-align: left;
            font-size: 12px;
            line-height: 1.5;
            box-shadow: 0 2px 8px rgba(220, 38, 38, 0.08);
            display: inline-block;
            min-width: 280px;
            max-width: 350px;
        }
        .cert-status {
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 800;
            font-size: 13px;
            color: #16a34a;
            border-bottom: 1px dashed #fecaca;
            padding-bottom: 6px;
            margin-bottom: 6px;
            letter-spacing: 0.5px;
        }
        .cert-name {
            color: #1e293b;
            font-size: 12px;
            margin-bottom: 4px;
            line-height: 1.4;
        }
        .cert-name strong {
            color: #991b1b;
        }
        .cert-time {
            color: #64748b;
            font-size: 11.5px;
            font-family: 'Inter', monospace;
        }

        /* Footer Solution Provider */
        .inv-footer {
            margin-top: 28px;
            padding-top: 14px;
            border-top: 1px solid #cbd5e1;
            font-size: 11.5px;
            color: #64748b;
            text-align: center;
            line-height: 1.6;
            position: relative;
            z-index: 2;
        }
        .inv-footer strong {
            color: #334155;
        }

        /* Annex (Phụ lục quyết toán cọc) */
        .annex-paper {
            max-width: 950px;
            margin: 0 auto;
            background: #ffffff;
            padding: 32px 48px;
            border-radius: 12px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
            border: 1.5px dashed #94a3b8;
            margin-bottom: 40px;
        }
        .annex-header {
            text-align: center;
            margin-bottom: 18px;
        }
        .annex-title {
            font-size: 17px;
            font-weight: 800;
            color: #0f172a;
            text-transform: uppercase;
        }
        .annex-notice {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #166534;
            padding: 10px 14px;
            border-radius: 6px;
            font-size: 12px;
            margin-bottom: 18px;
            line-height: 1.5;
        }

        /* Print Settings */
        @media print {
            body {
                background: #ffffff;
                padding: 0;
            }
            .action-bar, .no-print {
                display: none !important;
            }
            .invoice-paper, .annex-paper {
                box-shadow: none;
                border: 1px solid #cbd5e1;
                padding: 24px;
                max-width: 100%;
                margin: 0 0 20px 0;
            }
            .page-break {
                page-break-before: always;
            }
        }
    </style>
</head>
<body>

    <!-- Action Bar (Hidden when printed) -->
    <div class="action-bar no-print">
        <a href="${pageContext.request.contextPath}/booking-details?code=${booking.bookingCode}" class="btn btn-back">
            <i class="fa-solid fa-arrow-left"></i> Quay lại chi tiết đơn đặt xe
        </a>
        <div style="display: flex; gap: 12px;">
            <button onclick="window.print()" class="btn btn-print">
                <i class="fa-solid fa-print"></i> In hóa đơn (Ctrl + P)
            </button>
            <button onclick="window.print()" class="btn btn-pdf">
                <i class="fa-solid fa-file-pdf"></i> Tải bản thể hiện điện tử PDF
            </button>
        </div>
    </div>

    <!-- MAIN VAT INVOICE CONTAINER -->
    <div class="invoice-paper">
        <div class="watermark">HÓA ĐƠN GTGT aCRS</div>

        <!-- Header -->
        <div class="inv-header">
            <div class="company-info">
                <h2>CÔNG TY CỔ PHẦN CÔNG NGHỆ VÀ DỊCH VỤ THUÊ XE aCRS VIỆT NAM</h2>
                <p><strong>Mã số thuế (Tax ID):</strong> 0109886688</p>
                <p><strong>Địa chỉ trụ sở:</strong> Tầng 5, Tòa nhà FPT, Phố Duy Tân, Phường Dịch Vọng Hậu, Quận Cầu Giấy, TP. Hà Nội</p>
                <p><strong>Điện thoại:</strong> 1900 6868 · <strong>Hotline:</strong> 024.7300.8866 · <strong>Email:</strong> hoadon@thuenhanh.vn</p>
                <p><strong>Số tài khoản:</strong> 0334972189 tại Ngân hàng TMCP Quân Đội (MBBank) - CN Cầu Giấy</p>
            </div>
            <div class="inv-meta-box">
                <div class="meta-line">
                    <span>Mẫu số (Form):</span>
                    <strong>${invoiceFormNo}</strong>
                </div>
                <div class="meta-line">
                    <span>Ký hiệu (Serial):</span>
                    <strong>${invoiceSerial}</strong>
                </div>
                <div class="meta-line">
                    <span>Số hóa đơn (No.):</span>
                    <span class="inv-number-val">${invoiceNumber}</span>
                </div>
                <div class="meta-line" style="margin-top: 6px; padding-top: 6px; border-top: 1px dashed #cbd5e1; font-size: 11.5px;">
                    <span>Ngày lập:</span>
                    <span><fmt:formatDate value="${invoiceIssueDate}" pattern="dd/MM/yyyy"/></span>
                </div>
            </div>
        </div>

        <!-- Title Section -->
        <div class="inv-title-section">
            <h1 class="inv-title">HÓA ĐƠN GIÁ TRỊ GIA TĂNG</h1>
            <div class="inv-subtitle">
                (Bản thể hiện của hóa đơn điện tử khởi tạo từ hệ thống quản lý thuê xe theo Nghị định 123/2020/NĐ-CP & Thông tư 78/2021/TT-BTC)
            </div>
            <div class="inv-date-text">
                Ngày <fmt:formatDate value="${invoiceIssueDate}" pattern="dd"/> tháng <fmt:formatDate value="${invoiceIssueDate}" pattern="MM"/> năm <fmt:formatDate value="${invoiceIssueDate}" pattern="yyyy"/>
            </div>

            <!-- Tax Authority Hash Code -->
            <div>
                <div class="tax-code-badge">
                    <i class="fa-solid fa-shield-check" style="color: #16a34a; font-size: 14px;"></i>
                    <span>Mã của Cơ quan Thuế:</span>
                    <strong>${taxAuthorityCode}</strong>
                </div>
            </div>
        </div>

        <!-- Buyer Information -->
        <div class="buyer-box">
            <div class="buyer-grid">
                <div class="buyer-row">
                    <span class="buyer-lbl">Họ tên người mua hàng:</span>
                    <span class="buyer-val">${customerUser.fullName}</span>
                </div>
                <div class="buyer-row">
                    <span class="buyer-lbl">Tên đơn vị:</span>
                    <span class="buyer-val">Khách hàng cá nhân (Thuê xe tự lái)</span>
                </div>
                <div class="buyer-row">
                    <span class="buyer-lbl">Mã định danh / CCCD:</span>
                    <span class="buyer-val">${not empty customerProfile.citizenId ? customerProfile.citizenId : 'Đã xác thực tài khoản định danh'}</span>
                </div>
                <div class="buyer-row">
                    <span class="buyer-lbl">Mã số thuế:</span>
                    <span class="buyer-val" style="color: #64748b;">(Không áp dụng)</span>
                </div>
                <div class="buyer-row" style="grid-column: span 2;">
                    <span class="buyer-lbl">Địa chỉ người mua:</span>
                    <span class="buyer-val">${not empty customerProfile.address ? customerProfile.address : 'Theo thông tin đăng ký định danh cá nhân trên hệ thống aCRS'}</span>
                </div>
                <div class="buyer-row">
                    <span class="buyer-lbl">Số điện thoại / Email:</span>
                    <span class="buyer-val">${customerUser.phoneNumber} · ${customerUser.email}</span>
                </div>
                <div class="buyer-row">
                    <span class="buyer-lbl">Hình thức thanh toán:</span>
                    <span class="buyer-val">Chuyển khoản điện tử (100% Cashless / VietQR / VNPay)</span>
                </div>
            </div>
        </div>



        <!-- Detail Table of Taxable Goods & Services -->
        <table class="inv-table">
            <thead>
                <tr>
                    <th style="width: 45px;" class="text-center">STT</th>
                    <th>Tên hàng hóa, dịch vụ</th>
                    <th style="width: 75px;" class="text-center">ĐVT</th>
                    <th style="width: 70px;" class="text-center">Số lượng</th>
                    <th style="width: 140px;" class="text-right">Đơn giá (VNĐ)</th>
                    <th style="width: 155px;" class="text-right">Thành tiền (VNĐ)</th>
                </tr>
            </thead>
            <tbody>
                <!-- 1. Dịch vụ thuê xe gốc (Line Item 1) -->
                <tr>
                    <td class="text-center">1</td>
                    <td>
                        <div class="service-title">
                            Dịch vụ thuê xe tự lái: ${vehicle.brandName} ${vehicle.modelName} - BKS: ${vehicle.licensePlate}
                        </div>
                        <div class="service-desc">
                            • <strong>Thời gian sử dụng:</strong> Từ <fmt:formatDate value="${booking.pickupDateTime}" pattern="HH:mm dd/MM/yyyy"/> đến <fmt:formatDate value="${not empty booking.actualReturnDateTime ? booking.actualReturnDateTime : booking.returnDateTime}" pattern="HH:mm dd/MM/yyyy"/> (Tổng tính: ${rentalDays} ngày)<br>
                            • <strong>Chỉ số Odometer:</strong> ${not empty pickupInspection ? pickupInspection.odoReading : vehicle.currentOdo} km (Bắt đầu bàn giao) ➔ ${not empty returnInspection ? returnInspection.odoReading : vehicle.currentOdo} km (Khi kết thúc hợp đồng)<br>
                            • <strong>Mã hợp đồng / Đơn đặt:</strong> ${booking.bookingCode}
                        </div>
                    </td>
                    <td class="text-center">Ngày</td>
                    <td class="text-center">${rentalDays}</td>
                    <td class="text-right"><fmt:formatNumber value="${vehicle.basePriceDaily}" type="number" groupingUsed="true"/> đ</td>
                    <td class="text-right" style="font-weight: 700;"><fmt:formatNumber value="${rentalAmountPreTax}" type="number" groupingUsed="true"/> đ</td>
                </tr>

                <!-- 2. Phí giao nhận xe tận nơi (nếu có) -->
                <c:if test="${not empty deliveryFeePreTax && deliveryFeePreTax > 0}">
                    <tr>
                        <td class="text-center">2</td>
                        <td>
                            <div class="service-title">Dịch vụ giao nhận phương tiện tận nơi theo yêu cầu</div>
                            <div class="service-desc">Phục vụ bàn giao hoặc thu hồi xe ngoài phạm vi bãi xe trung tâm theo thỏa thuận</div>
                        </td>
                        <td class="text-center">Lần</td>
                        <td class="text-center">1</td>
                        <td class="text-right"><fmt:formatNumber value="${deliveryFeePreTax}" type="number" groupingUsed="true"/> đ</td>
                        <td class="text-right" style="font-weight: 700;"><fmt:formatNumber value="${deliveryFeePreTax}" type="number" groupingUsed="true"/> đ</td>
                    </tr>
                </c:if>

                <!-- 3. Các phụ phí dịch vụ chịu thuế phát sinh (Overtime, Rửa xe...) -->
                <c:if test="${not empty taxableExtraCharges}">
                    <c:forEach var="tec" items="${taxableExtraCharges}" varStatus="loop">
                        <tr>
                            <td class="text-center">${(not empty deliveryFeePreTax && deliveryFeePreTax > 0 ? 3 : 2) + loop.index}</td>
                            <td>
                                <div class="service-title">
                                    <c:choose>
                                        <c:when test="${tec.chargeType == 'LateReturnFee'}">Phụ phí thời gian thuê xe quá giờ quy định (Overtime)</c:when>
                                        <c:when test="${tec.chargeType == 'CleaningFee'}">Dịch vụ vệ sinh nội thất và rửa xe dịch vụ</c:when>
                                        <c:when test="${tec.chargeType == 'SmokingViolationFee'}">Phí xử lý vi sinh và khử mùi khoang xe chuyên sâu</c:when>
                                        <c:otherwise>${tec.chargeType}: ${tec.description}</c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="service-desc">${tec.description}</div>
                            </td>
                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${tec.chargeType == 'LateReturnFee'}">Giờ</c:when>
                                    <c:otherwise>Lần</c:otherwise>
                                </c:choose>
                            </td>
                            <td class="text-center">1</td>
                            <td class="text-right"><fmt:formatNumber value="${tec.amount}" type="number" groupingUsed="true"/> đ</td>
                            <td class="text-right" style="font-weight: 700;"><fmt:formatNumber value="${tec.amount}" type="number" groupingUsed="true"/> đ</td>
                        </tr>
                    </c:forEach>
                </c:if>
            </tbody>
        </table>

        <!-- VAT Calculation and Grand Total -->
        <table class="vat-summary-table">
            <tbody>
                <tr>
                    <td style="width: 70%;" class="lbl text-right">Cộng tiền dịch vụ (chưa có thuế GTGT):</td>
                    <td class="val"><fmt:formatNumber value="${subtotalServices}" type="number" groupingUsed="true"/> đ</td>
                </tr>
                <tr>
                    <td class="lbl text-right">Thuế suất thuế GTGT: <strong>10%</strong> · Tiền thuế GTGT:</td>
                    <td class="val"><fmt:formatNumber value="${vatAmount}" type="number" groupingUsed="true"/> đ</td>
                </tr>
                <tr class="grand-row">
                    <td class="grand-lbl text-right">TỔNG CỘNG TIỀN THANH TOÁN (ĐÃ BAO GỒM THUẾ GTGT):</td>
                    <td class="grand-val"><fmt:formatNumber value="${totalInvoiceAmount}" type="number" groupingUsed="true"/> đ</td>
                </tr>
            </tbody>
        </table>

        <!-- Total In Words -->
        <div class="words-section">
            <strong>Số tiền viết bằng chữ:</strong> <em>${totalInvoiceWords}</em>
        </div>

        <!-- Signatures & Certificate Status -->
        <div class="signatures-grid">
            <div class="sig-col">
                <h5>NGƯỜI MUA HÀNG (BUYER)</h5>
                <div class="sub">(Ký, ghi rõ họ tên)</div>
                <div class="sig-box">
                    <div style="font-size: 12px; color: #64748b; font-style: italic; padding: 24px 0;">
                        (Người mua không nhất thiết phải ký theo Nghị định 123/2020/NĐ-CP)
                    </div>
                </div>
                <div style="font-weight: 600; color: #334155;">${customerUser.fullName}</div>
            </div>

            <div class="sig-col">
                <h5>NGƯỜI BÁN HÀNG (SELLER)</h5>
                <div class="sub">(Ký số điện tử)</div>
                <div class="sig-box">
                    <!-- Standard Digital Signature Badge (Gọn gàng theo chuẩn Viettel S-Invoice / VNPT) -->
                    <div class="digital-cert-badge">
                        <div class="cert-status">
                            <i class="fa-solid fa-circle-check"></i>
                            <span>Signature Valid</span>
                        </div>
                        <div class="cert-name">
                            Ký bởi: <strong>CÔNG TY CP CÔNG NGHỆ VÀ DỊCH VỤ THUÊ XE aCRS VIỆT NAM</strong>
                        </div>
                        <div class="cert-time">
                            Ngày ký: <fmt:formatDate value="${invoiceSignedDate}" pattern="dd/MM/yyyy HH:mm:ss"/>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Footer Provider & Verification -->
        <div class="inv-footer">
            <p>
                Đơn vị cung cấp giải pháp HĐĐT: <strong>${solutionProvider}</strong> (MST: ${providerTaxId})<br>
                Tra cứu hóa đơn điện tử gốc tại Cổng TCT: <strong>${gdtPortal}</strong> hoặc Hệ thống S-Invoice: <strong>${solutionWebsite}</strong><br>
                Mã tra cứu bảo mật (Search Code): <strong>HD-${booking.bookingCode}</strong>
            </p>
        </div>
    </div>

</body>
</html>
