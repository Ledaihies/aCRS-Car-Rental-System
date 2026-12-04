<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="managerPage" value="revenue"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đối soát &amp; Doanh thu - Manager Portal</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/manager-portal.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
    <style>
        .kpi-grid { display:grid; grid-template-columns:repeat(5, minmax(0, 1fr)); gap:14px; margin-bottom:24px; }
        .kpi { position:relative; overflow:hidden; border-radius:12px; padding:18px 20px; color:#fff; box-shadow:0 8px 20px -8px rgba(0,0,0,.25); }
        .kpi.dark { background:linear-gradient(135deg,#18181b 0%,#27272a 100%); }
        .kpi.purple { background:linear-gradient(135deg,#581c87 0%,#7c3aed 100%); }
        .kpi.blue { background:linear-gradient(135deg,#1d4ed8 0%,#3b82f6 100%); }
        .kpi.amber { background:linear-gradient(135deg,#c2410c 0%,#f97316 100%); }
        .kpi.green { background:linear-gradient(135deg,#047857 0%,#10b981 100%); }
        .kpi-label { font-size:12px; opacity:.92; font-weight:600; display:flex; gap:8px; align-items:center; }
        .kpi-value { font-size:clamp(17px, 1.6vw, 22px); font-weight:800; margin:8px 0 4px; letter-spacing:-.02em; white-space:nowrap; }
        .kpi-sub { font-size:11px; opacity:.85; line-height:1.4; }
        
        .charts-row { display:grid; grid-template-columns:2fr 1fr; gap:20px; margin-bottom:24px; }
        .chart-card { background:#fff; border:1px solid #e5e7eb; border-radius:12px; padding:20px 22px; box-shadow:0 1px 3px rgba(0,0,0,.04); }
        
        .table-card { background:#fff; border:1px solid #e5e7eb; border-radius:12px; overflow:hidden; box-shadow:0 1px 3px rgba(0,0,0,.04); }
        .table-header { padding:18px 20px; border-bottom:1px solid #f3f4f6; display:flex; justify-content:space-between; align-items:center; }
        .table-responsive { overflow-x:auto; }
        table.tbl { width:100%; border-collapse:collapse; font-size:13px; }
        table.tbl th { background:#f9fafb; padding:12px 16px; text-align:left; font-weight:600; color:#4b5563; border-bottom:1px solid #e5e7eb; font-size:11.5px; text-transform:uppercase; letter-spacing:.04em; white-space:nowrap; }
        table.tbl td { padding:14px 16px; border-bottom:1px solid #f3f4f6; color:#1f2937; }
        table.tbl tr:hover { background:#f9fafb; }
        
        .badge { display:inline-flex; align-items:center; gap:4px; padding:3px 8px; border-radius:6px; font-size:11.5px; font-weight:600; white-space:nowrap; }
        .badge-rental { background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe; }
        .badge-deposit { background:#fffbeb; color:#b45309; border:1px solid #fde68a; }
        .badge-refund { background:#ecfdf5; color:#047857; border:1px solid #a7f3d0; }
        .badge-maint { background:#ffedd5; color:#c2410c; border:1px solid #fed7aa; }
        .badge-insp { background:#f3e8ff; color:#6d28d9; border:1px solid #ddd6fe; }

        .expense-grid { display:grid; grid-template-columns:repeat(3, minmax(0, 1fr)); gap:14px; margin-bottom:24px; }
        .expense-grid-5 { display:grid; grid-template-columns:repeat(5, minmax(0, 1fr)); gap:12px; margin-bottom:24px; }
        .expense-card { background:#fff; border:1px solid #e5e7eb; border-radius:12px; padding:16px 18px; box-shadow:0 1px 3px rgba(0,0,0,.04); }
        .fleet-filter-btn { padding:5px 12px; font-size:12px; font-weight:600; border-radius:6px; border:1px solid #d1d5db; background:#fff; color:#4b5563; cursor:pointer; transition:all 0.15s; }
        .fleet-filter-btn:hover { background:#f3f4f6; color:#111827; }
        .fleet-filter-btn.active { background:#2563eb; color:#fff; border-color:#2563eb; }
        .recon-tabs { display:flex; gap:8px; border-bottom:1px solid #e5e7eb; padding:0 20px; background:#fff; }
        .recon-tab { padding:14px 18px; font-size:13.5px; font-weight:700; color:#6b7280; text-decoration:none; border-bottom:2px solid transparent; cursor:pointer; display:inline-flex; align-items:center; gap:8px; transition:all 0.15s; }
        .recon-tab:hover { color:#111827; }
        .recon-tab.active { color:#2563eb; border-bottom-color:#2563eb; }
        .recon-tab-content { display:none; }
        .recon-tab-content.active { display:block; }

        .img-modal-overlay { position:fixed; inset:0; background:rgba(15,23,42,0.7); backdrop-filter:blur(3px); display:none; align-items:center; justify-content:center; z-index:1000; padding:20px; }
        .img-modal-overlay.active { display:flex; }
        .img-modal-box { background:#fff; border-radius:12px; max-width:650px; width:100%; max-height:90vh; overflow:hidden; display:flex; flex-direction:column; box-shadow:0 25px 50px -12px rgba(0,0,0,0.3); }

        @media (max-width: 1400px) {
            .expense-grid-5 { grid-template-columns: repeat(3, 1fr); }
        }
        @media (max-width: 1280px) {
            .kpi-grid { grid-template-columns: repeat(3, 1fr); }
            .charts-row { grid-template-columns: 1fr; }
            .expense-grid { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 900px) {
            .expense-grid-5 { grid-template-columns: 1fr; }
        }
        @media (max-width: 768px) {
            .kpi-grid { grid-template-columns: 1fr; }
            .expense-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="app-container">
    <c:set var="managerPage" value="revenue"/>
    <%@ include file="/WEB-INF/views/manager/manager-sidebar.jspf" %>

    <main class="main-content">
        <%@ include file="/WEB-INF/views/manager/manager-topbar.jspf" %>

        <div class="content-area">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
                <div>
                    <h1 style="font-size:22px; font-weight:800; margin:0; color:#111827;">Báo cáo Đối soát &amp; Doanh thu</h1>
                    <p style="margin:4px 0 0; color:#6b7280; font-size:13px;">Quản lý toàn bộ dòng tiền: Thuê xe online (VNPay), cọc tại trạm (VietQR) và hoàn cọc tự động (Napas 24/7)</p>
                </div>
                <div style="display:flex; gap:10px;">
                    <a href="${pageContext.request.contextPath}/complete-contract" class="btn btn-outline" style="padding:8px 14px; font-size:13px; font-weight:600; text-decoration:none; display:inline-flex; align-items:center; gap:6px; border:1px solid #d1d5db; background:#fff; border-radius:8px; color:#374151;">
                        <i class="fa-regular fa-credit-card"></i> Màn hình Quyết toán cọc
                    </a>
                </div>
            </div>

            <!-- 5 KPI Cards -->
            <div class="kpi-grid">
                <div class="kpi dark">
                    <div class="kpi-label"><i class="fa-solid fa-sack-dollar"></i> Doanh thu đặt xe Tháng ${currentMonth}</div>
                    <div class="kpi-value"><fmt:formatNumber value="${thisMonthGMV}" type="number" maxFractionDigits="0"/> VNĐ</div>
                    <div class="kpi-sub">Tổng giá trị hợp đồng thuê phát sinh trong tháng (GMV)</div>
                </div>

                <div class="kpi purple">
                    <div class="kpi-label"><i class="fa-solid fa-chart-line"></i> Lợi nhuận ròng Tháng ${currentMonth}</div>
                    <div class="kpi-value"><fmt:formatNumber value="${thisMonthNetProfit}" type="number" maxFractionDigits="0"/> VNĐ</div>
                    <div class="kpi-sub">Đã khấu trừ toàn bộ chi phí bảo dưỡng &amp; đăng kiểm xe</div>
                </div>

                <div class="kpi blue">
                    <div class="kpi-label"><i class="fa-solid fa-receipt"></i> Doanh thu Cho thuê xe</div>
                    <div class="kpi-value"><fmt:formatNumber value="${totalRentalRevenue}" type="number" maxFractionDigits="0"/> VNĐ</div>
                    <div class="kpi-sub">Thanh toán trực tuyến qua cổng VNPay</div>
                </div>

                <div class="kpi amber">
                    <div class="kpi-label"><i class="fa-solid fa-vault"></i> Tiền cọc đang giữ</div>
                    <div class="kpi-value"><fmt:formatNumber value="${totalDepositsHeld}" type="number" maxFractionDigits="0"/> VNĐ</div>
                    <div class="kpi-sub">Tiền cọc của các phương tiện đang cho thuê</div>
                </div>

                <div class="kpi green">
                    <div class="kpi-label"><i class="fa-solid fa-bolt"></i> Tiền cọc đã hoàn</div>
                    <div class="kpi-value"><fmt:formatNumber value="${totalDepositsRefunded}" type="number" maxFractionDigits="0"/> VNĐ</div>
                    <div class="kpi-sub">Chi hộ tự động qua hệ thống Napas 24/7</div>
                </div>
            </div>

            <!-- Thống kê Chi phí Vận hành & Thu đền bù Sự cố Đội xe -->
            <div style="margin-bottom: 24px;">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                    <h2 style="font-size:15px; font-weight:700; margin:0; color:#111827; display:flex; align-items:center; gap:8px;">
                        <i class="fa-solid fa-wrench" style="color:#f59e0b;"></i> Thống kê Chi phí Vận hành &amp; Thu đền bù Sự cố Đội xe
                    </h2>
                    <span style="font-size:12px; color:#6b7280;">Dữ liệu đối soát thực tế: Đền bù thiệt hại khách trả, Chi phí bảo dưỡng sự cố, Định kỳ &amp; Đăng kiểm</span>
                </div>
                <div class="expense-grid-5">
                    <!-- 1. Tiền khách đền bù thiệt hại -->
                    <div class="expense-card" style="border-left: 4px solid #10b981; background:linear-gradient(to bottom, #ffffff, #f0fdf4);">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12px; font-weight:700; color:#065f46; display:flex; align-items:center; gap:5px;">
                                <i class="fa-solid fa-shield-halved" style="color:#10b981;"></i> Khách đền bù thiệt hại
                            </span>
                            <span style="font-size:10.5px; font-weight:700; background:#dcfce7; color:#15803d; padding:2px 6px; border-radius:999px;">Thu từ khách</span>
                        </div>
                        <div style="font-size:19px; font-weight:800; color:#065f46; letter-spacing:-0.02em;">
                            +<fmt:formatNumber value="${thisMonthDamageCompensation}" type="number" maxFractionDigits="0"/> VNĐ
                        </div>
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px; font-size:11.5px; color:#6b7280; border-top:1px dashed #bbf7d0; padding-top:6px;">
                            <span>Lũy kế đã thu:</span>
                            <strong style="color:#065f46;">+<fmt:formatNumber value="${totalDamageCompensation}" type="number" maxFractionDigits="0"/> VNĐ</strong>
                        </div>
                    </div>

                    <!-- 2. Tiền đi bảo dưỡng sự cố của khách -->
                    <div class="expense-card" style="border-left: 4px solid #ef4444; background:linear-gradient(to bottom, #ffffff, #fef2f2);">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12px; font-weight:700; color:#991b1b; display:flex; align-items:center; gap:5px;">
                                <i class="fa-solid fa-car-burst" style="color:#ef4444;"></i> Chi sửa sự cố khách
                            </span>
                            <span style="font-size:10.5px; font-weight:700; background:#fee2e2; color:#b91c1c; padding:2px 6px; border-radius:999px;">Chi xưởng/gara</span>
                        </div>
                        <div style="font-size:19px; font-weight:800; color:#991b1b; letter-spacing:-0.02em;">
                            -<fmt:formatNumber value="${thisMonthIncidentRepair}" type="number" maxFractionDigits="0"/> VNĐ
                        </div>
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px; font-size:11.5px; color:#6b7280; border-top:1px dashed #fecaca; padding-top:6px;">
                            <span>Lũy kế sửa sự cố:</span>
                            <strong style="color:#991b1b;">-<fmt:formatNumber value="${totalIncidentRepair}" type="number" maxFractionDigits="0"/> VNĐ</strong>
                        </div>
                    </div>

                    <!-- 3. Chi phí bảo dưỡng định kỳ -->
                    <div class="expense-card" style="border-left: 4px solid #f97316;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12px; font-weight:700; color:#c2410c; display:flex; align-items:center; gap:5px;">
                                <i class="fa-solid fa-screwdriver-wrench"></i> Bảo dưỡng định kỳ
                            </span>
                            <span style="font-size:10.5px; font-weight:700; background:#ffedd5; color:#c2410c; padding:2px 6px; border-radius:999px;">Theo ODO/lịch</span>
                        </div>
                        <div style="font-size:19px; font-weight:800; color:#111827; letter-spacing:-0.02em;">
                            <fmt:formatNumber value="${thisMonthRegularMaintenance}" type="number" maxFractionDigits="0"/> VNĐ
                        </div>
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px; font-size:11.5px; color:#6b7280; border-top:1px dashed #f3f4f6; padding-top:6px;">
                            <span>Lũy kế định kỳ:</span>
                            <strong style="color:#374151;"><fmt:formatNumber value="${totalRegularMaintenance}" type="number" maxFractionDigits="0"/> VNĐ</strong>
                        </div>
                    </div>

                    <!-- 4. Chi phí đăng kiểm xe -->
                    <div class="expense-card" style="border-left: 4px solid #8b5cf6;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12px; font-weight:700; color:#6d28d9; display:flex; align-items:center; gap:5px;">
                                <i class="fa-solid fa-stamp"></i> Chi phí Đăng kiểm
                            </span>
                            <span style="font-size:10.5px; font-weight:700; background:#f3e8ff; color:#6d28d9; padding:2px 6px; border-radius:999px;">Kiểm định TT</span>
                        </div>
                        <div style="font-size:19px; font-weight:800; color:#111827; letter-spacing:-0.02em;">
                            <fmt:formatNumber value="${thisMonthInspection}" type="number" maxFractionDigits="0"/> VNĐ
                        </div>
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px; font-size:11.5px; color:#6b7280; border-top:1px dashed #f3f4f6; padding-top:6px;">
                            <span>Lũy kế kiểm định:</span>
                            <strong style="color:#374151;"><fmt:formatNumber value="${totalInspection}" type="number" maxFractionDigits="0"/> VNĐ</strong>
                        </div>
                    </div>

                    <!-- 5. Tổng chi phí vận hành -->
                    <div class="expense-card" style="border-left: 4px solid #3b82f6; background:#eff6ff;">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                            <span style="font-size:12px; font-weight:700; color:#1d4ed8; display:flex; align-items:center; gap:5px;">
                                <i class="fa-solid fa-calculator"></i> Tổng Chi phí Vận hành
                            </span>
                            <span style="font-size:10.5px; font-weight:700; background:#dbeafe; color:#1e40af; padding:2px 6px; border-radius:999px;">Trừ lợi nhuận</span>
                        </div>
                        <div style="font-size:19px; font-weight:800; color:#1e40af; letter-spacing:-0.02em;">
                            <fmt:formatNumber value="${thisMonthFleetCost}" type="number" maxFractionDigits="0"/> VNĐ
                        </div>
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px; font-size:11.5px; color:#6b7280; border-top:1px dashed #bfdbfe; padding-top:6px;">
                            <span>Lũy kế toàn hệ thống:</span>
                            <strong style="color:#1e40af;"><fmt:formatNumber value="${totalFleetCost}" type="number" maxFractionDigits="0"/> VNĐ</strong>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts Row (Combo Bar + Line Chart & Doughnut Chart) -->
            <div class="charts-row">
                <!-- Chart 1: Xu hướng Doanh thu & Lợi nhuận ròng -->
                <div class="chart-card">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px;">
                        <div>
                            <h2 style="font-size:15.5px; font-weight:700; margin:0; color:#111;">
                                <i class="fa-solid fa-chart-column mr-2" style="color:#2563eb;"></i> Xu hướng Doanh thu &amp; Lợi nhuận ròng Năm ${currentYear}
                            </h2>
                            <small style="color:#6b7280; font-size:12px;">Dữ liệu Tổng doanh thu đặt xe, Chi phí bảo dưỡng, Đăng kiểm và Lợi nhuận ròng thực tế</small>
                        </div>
                        <span style="font-size:11.5px; font-weight:600; background:#f9fafb; color:#374151; padding:4px 10px; border-radius:6px; border:1px solid #e5e7eb; display:inline-flex; align-items:center; gap:5px;">
                            <i class="fa-solid fa-calculator" style="color:#6b7280;"></i> Lợi nhuận ròng = Doanh thu - (Bảo dưỡng + Đăng kiểm)
                        </span>
                    </div>
                    <div style="height:290px; position:relative;">
                        <canvas id="revenueTrendChart"></canvas>
                    </div>
                </div>

                <!-- Chart 2: Tỷ trọng doanh thu theo phân khúc dòng xe -->
                <div class="chart-card">
                    <div style="margin-bottom:14px;">
                        <h2 style="font-size:15.5px; font-weight:700; margin:0; color:#111;">
                            <i class="fa-solid fa-chart-pie mr-2" style="color:#10b981;"></i> Doanh thu theo Phân khúc Dòng xe
                        </h2>
                        <small style="color:#6b7280; font-size:12px;">Tỷ trọng cơ cấu doanh thu theo từng phân khúc phương tiện</small>
                    </div>
                    <div style="height:290px; position:relative; display:flex; align-items:center; justify-content:center;">
                        <canvas id="vehicleSegmentChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Reconciliation & Audit Tables (Khách hàng & Đội xe & Đền bù sự cố) -->
            <div class="table-card">
                <div class="recon-tabs">
                    <button type="button" class="recon-tab active" id="tab-btn-customer" onclick="switchReconTab('customer')">
                        <i class="fa-solid fa-receipt"></i> Đối soát Giao dịch Khách hàng
                        <span style="background:#eff6ff; color:#1d4ed8; font-size:11.5px; padding:2px 8px; border-radius:10px; margin-left:4px;">${fn:length(transactions)}</span>
                    </button>
                    <button type="button" class="recon-tab" id="tab-btn-fleet" onclick="switchReconTab('fleet')">
                        <i class="fa-solid fa-wrench"></i> Đối soát Chi phí Đội xe (Bảo dưỡng &amp; Đăng kiểm)
                        <span style="background:#fef3c7; color:#b45309; font-size:11.5px; padding:2px 8px; border-radius:10px; margin-left:4px;">${fn:length(fleetExpenses)}</span>
                    </button>
                    <button type="button" class="recon-tab" id="tab-btn-damage" onclick="switchReconTab('damage')">
                        <i class="fa-solid fa-shield-halved"></i> Đối soát Tiền Khách Đền bù Thiệt hại
                        <span style="background:#dcfce7; color:#15803d; font-size:11.5px; padding:2px 8px; border-radius:10px; margin-left:4px;">${fn:length(damageSettlements)}</span>
                    </button>
                </div>

                <!-- TAB 1: Giao dịch khách hàng -->
                <div id="tab-content-customer" class="recon-tab-content active">
                    <div class="table-header" style="border-top:none;">
                        <div>
                            <h2 style="font-size:15px; font-weight:700; margin:0; color:#111;">
                                <i class="fa-solid fa-list-check" style="color:#2563eb; margin-right:6px;"></i> Số nhật ký giao dịch tài chính khách hàng
                            </h2>
                            <small style="color:#6b7280; font-size:12px;">Lưu vết toàn bộ giao dịch thanh toán trực tuyến, tiền cọc tại trạm và chi hộ hoàn tiền</small>
                        </div>
                        <span style="font-size:12px; font-weight:600; background:#f3f4f6; padding:4px 10px; border-radius:6px; color:#374151;">
                            Tổng số: ${fn:length(transactions)} giao dịch
                        </span>
                    </div>
                    <div class="table-responsive">
                        <table class="tbl">
                            <thead>
                                <tr>
                                    <th>MÃ GIAO DỊCH</th>
                                    <th>MÃ ĐẶT XE &amp; PHƯƠNG TIỆN</th>
                                    <th>LOẠI GIAO DỊCH</th>
                                    <th>KÊNH THANH TOÁN</th>
                                    <th style="text-align:right;">SỐ TIỀN GIAO DỊCH</th>
                                    <th style="text-align:center;">TRẠNG THÁI</th>
                                    <th>THỜI GIAN GIAO DỊCH</th>
                                    <th style="text-align:center;">HÓA ĐƠN ĐIỆN TỬ</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty transactions}">
                                        <tr><td colspan="8" style="text-align:center; padding:30px; color:#9ca3af;">Chưa có giao dịch thanh toán nào được ghi nhận.</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="tx" items="${transactions}">
                                            <tr>
                                                <td style="font-family:monospace; font-size:12px; font-weight:700; color:#111827;">${tx.transactionRef}</td>
                                                <td style="font-weight:600;">
                                                    <a href="${pageContext.request.contextPath}/booking-details?code=${not empty tx.bookingCode ? tx.bookingCode : tx.bookingId}" style="color:#2563eb; text-decoration:none; font-weight:700;">
                                                        <c:out value="${not empty tx.bookingCode ? tx.bookingCode : '#BK-'.concat(tx.bookingId)}"/>
                                                    </a>
                                                    <c:if test="${not empty tx.vehicleName}">
                                                        <div style="font-size:11px; color:#6b7280; margin-top:2px;">${tx.vehicleName}</div>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${tx.transactionType == 'RENTAL_PAYMENT' || tx.transactionType == 'Full_Pay'}">
                                                            <span class="badge badge-rental"><i class="fa-solid fa-arrow-down-left"></i> Tiền thuê xe</span>
                                                        </c:when>
                                                        <c:when test="${tx.transactionType == 'DEPOSIT_PAYMENT' || tx.transactionType == 'Deposit_Pay'}">
                                                            <span class="badge badge-deposit"><i class="fa-solid fa-qrcode"></i> Cọc xe tại trạm</span>
                                                        </c:when>
                                                        <c:when test="${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' || tx.transactionType == 'REFUND'}">
                                                            <span class="badge badge-refund"><i class="fa-solid fa-arrow-up-right"></i> Hoàn cọc Napas</span>
                                                        </c:when>
                                                        <c:when test="${tx.transactionType == 'Extra_Charge_Pay' || tx.transactionType == 'EXTRA_COMPENSATION' || tx.transactionType == 'COMPENSATION_PAYMENT'}">
                                                            <span class="badge" style="background:#ffedd5; color:#c2410c; border:1px solid #fed7aa;"><i class="fa-solid fa-qrcode"></i> Thu bổ sung phát sinh</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge" style="background:#f3f4f6; color:#4b5563;">${tx.transactionType}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="font-size:12.5px; font-weight:500;">
                                                    <c:choose>
                                                        <c:when test="${fn:contains(tx.paymentMethod, 'VNPay Payout') || fn:contains(tx.paymentMethod, 'Napas')}">
                                                            <span style="color:#059669; font-weight:600;"><i class="fa-solid fa-bolt"></i> Chi hộ Napas 24/7</span>
                                                        </c:when>
                                                        <c:when test="${fn:contains(tx.paymentMethod, 'VietQR')}">
                                                            <span style="color:#4f46e5; font-weight:600;"><i class="fa-solid fa-qrcode"></i> VietQR MBBank</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span style="color:#2563eb; font-weight:600;"><i class="fa-solid fa-credit-card"></i> Cổng VNPay</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="text-align:right; font-weight:700; ${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' || tx.transactionType == 'REFUND' ? 'color:#059669;' : 'color:#111827;'}">
                                                    ${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' || tx.transactionType == 'REFUND' ? '-' : '+'}<fmt:formatNumber value="${tx.amount}" type="number" maxFractionDigits="0"/> VNĐ
                                                </td>
                                                <td style="text-align:center;">
                                                    <span class="badge" style="background:#ecfdf5; color:#065f46; font-size:11px;">
                                                        <i class="fa-solid fa-check"></i> Thành công
                                                    </span>
                                                </td>
                                                <td style="font-size:12px; color:#6b7280;">
                                                    <fmt:formatDate value="${tx.payDate}" pattern="dd/MM/yyyy HH:mm:ss"/>
                                                </td>
                                                <td style="text-align:center;">
                                                    <a href="${pageContext.request.contextPath}/invoice?code=${not empty tx.bookingCode ? tx.bookingCode : tx.bookingId}" target="_blank" style="display:inline-flex; align-items:center; gap:4px; padding:4px 8px; border-radius:6px; background:#f0fdf4; color:#166534; font-size:11.5px; font-weight:700; text-decoration:none; border:1px solid #bbf7d0;" title="Xem Hóa đơn điện tử">
                                                        <i class="fa-solid fa-file-invoice"></i> Hóa đơn
                                                    </a>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- TAB 2: Chi phí Đội xe (Bảo dưỡng & Đăng kiểm) -->
                <div id="tab-content-fleet" class="recon-tab-content">
                    <div class="table-header" style="border-top:none; border-bottom:1px solid #f3f4f6;">
                        <div>
                            <h2 style="font-size:15px; font-weight:700; margin:0; color:#111;">
                                <i class="fa-solid fa-file-invoice-dollar" style="color:#f59e0b; margin-right:6px;"></i> Nhật ký chi phí Bảo dưỡng &amp; Đăng kiểm xe hoàn tất
                            </h2>
                            <small style="color:#6b7280; font-size:12px;">Các khoản chi phí thực tế nghiệm thu đã được tính trừ vào Lợi nhuận ròng của đội xe</small>
                        </div>
                        <span style="font-size:12px; font-weight:600; background:#fef3c7; padding:4px 10px; border-radius:6px; color:#92400e;">
                            Tổng số: ${fn:length(fleetExpenses)} phiếu chi
                        </span>
                    </div>

                    <!-- Thanh bộ lọc phân loại nhanh -->
                    <div style="display:flex; justify-content:space-between; align-items:center; padding:10px 20px; background:#f9fafb; border-bottom:1px solid #e5e7eb; flex-wrap:wrap; gap:8px;">
                        <div style="display:flex; gap:6px; align-items:center; flex-wrap:wrap;">
                            <span style="font-size:12px; font-weight:700; color:#4b5563; margin-right:4px;">Bộ lọc:</span>
                            <button type="button" class="fleet-filter-btn active" onclick="filterFleetExpenses('all', this)">
                                Tất cả (${fn:length(fleetExpenses)})
                            </button>
                            <button type="button" class="fleet-filter-btn" onclick="filterFleetExpenses('regular', this)">
                                <i class="fa-solid fa-screwdriver-wrench" style="margin-right:4px;"></i> Bảo dưỡng định kỳ
                            </button>
                            <button type="button" class="fleet-filter-btn" onclick="filterFleetExpenses('incident', this)">
                                <i class="fa-solid fa-car-burst" style="margin-right:4px;"></i> Sửa chữa sự cố
                            </button>
                            <button type="button" class="fleet-filter-btn" onclick="filterFleetExpenses('inspection', this)">
                                <i class="fa-solid fa-stamp" style="margin-right:4px;"></i> Đăng kiểm xe
                            </button>
                        </div>
                        <div style="font-size:12px; color:#6b7280;">
                            Hiển thị chi phí thực tế đã thanh toán cho gara &amp; trạm kiểm định
                        </div>
                    </div>

                    <div class="table-responsive">
                        <table class="tbl">
                            <thead>
                                <tr>
                                    <th>MÃ PHIẾU</th>
                                    <th>BIỂN SỐ &amp; PHƯƠNG TIỆN</th>
                                    <th>PHÂN LOẠI CHI PHÍ</th>
                                    <th>HẠNG MỤC THỰC HIỆN</th>
                                    <th style="text-align:right;">CHI PHÍ THỰC TẾ</th>
                                    <th>NGÀY NGHIỆM THU</th>
                                    <th>NHÂN VIÊN XỬ LÝ</th>
                                    <th style="text-align:center;">HÓA ĐƠN / CHỨNG TỪ</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty fleetExpenses}">
                                        <tr><td colspan="8" style="text-align:center; padding:30px; color:#9ca3af;">Chưa có chi phí bảo dưỡng hoặc đăng kiểm hoàn tất nào.</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="fe" items="${fleetExpenses}">
                                            <tr class="fleet-expense-row" data-cat="${fe.isInspection || fe.category == 'Đăng kiểm xe' ? 'inspection' : (fe.isIncidentRepair || fe.category == 'Sửa chữa sự cố' ? 'incident' : 'regular')}">
                                                <td style="font-family:monospace; font-size:12px; font-weight:700; color:#111827;">
                                                    #BD-${not empty fe.maintenanceId ? fe.maintenanceId : fe.MaintenanceId}
                                                </td>
                                                <td>
                                                    <span style="font-weight:700; color:#1d4ed8; font-family:monospace; font-size:13px; background:#eff6ff; padding:2px 6px; border-radius:4px; border:1px solid #bfdbfe;">
                                                        ${not empty fe.licensePlate ? fe.licensePlate : fe.LicensePlate}
                                                    </span>
                                                    <c:if test="${not empty fe.modelName || not empty fe.ModelName}">
                                                        <div style="font-size:11.5px; color:#4b5563; margin-top:3px; font-weight:600;">
                                                            ${not empty fe.modelName ? fe.modelName : fe.ModelName}
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${fe.isInspection || fe.category == 'Đăng kiểm xe'}">
                                                            <span class="badge badge-insp">
                                                                <i class="fa-solid fa-stamp"></i> Đăng kiểm xe
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${fe.isIncidentRepair || fe.category == 'Sửa chữa sự cố'}">
                                                            <span class="badge" style="background:#fee2e2; color:#991b1b; border:1px solid #fecaca;">
                                                                <i class="fa-solid fa-car-burst"></i> Sửa chữa sự cố
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge badge-maint">
                                                                <i class="fa-solid fa-screwdriver-wrench"></i> Bảo dưỡng định kỳ
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="max-width:280px;">
                                                    <div style="font-size:12.5px; font-weight:600; color:#111827; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="${not empty fe.maintenanceType ? fe.maintenanceType : fe.MaintenanceType}">
                                                        ${not empty fe.maintenanceType ? fe.maintenanceType : fe.MaintenanceType}
                                                    </div>
                                                    <c:if test="${not empty fe.notes || not empty fe.Notes}">
                                                        <div style="font-size:11px; color:#6b7280; margin-top:2px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="${not empty fe.notes ? fe.notes : fe.Notes}">
                                                            <i class="fa-regular fa-comment-dots"></i> ${not empty fe.notes ? fe.notes : fe.Notes}
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td style="text-align:right; font-weight:700; color:#dc2626;">
                                                    -<fmt:formatNumber value="${not empty fe.cost ? fe.cost : fe.Cost}" type="number" maxFractionDigits="0"/> VNĐ
                                                </td>
                                                <td style="font-size:12px; color:#374151;">
                                                    <fmt:formatDate value="${not empty fe.serviceDate ? fe.serviceDate : fe.ServiceDate}" pattern="dd/MM/yyyy"/>
                                                </td>
                                                <td style="font-size:12px; color:#4b5563;">
                                                    <i class="fa-solid fa-user-check" style="color:#9ca3af; margin-right:4px;"></i>
                                                    <c:out value="${not empty fe.staffName ? fe.staffName : (not empty fe.StaffName ? fe.StaffName : 'Hệ thống')}"/>
                                                </td>
                                                <td style="text-align:center;">
                                                    <c:choose>
                                                        <c:when test="${not empty fe.invoiceImageUrl || not empty fe.InvoiceImageUrl}">
                                                            <button type="button" onclick="openInvoiceModal('${pageContext.request.contextPath}/${not empty fe.invoiceImageUrl ? fe.invoiceImageUrl : fe.InvoiceImageUrl}', 'Hóa đơn #${not empty fe.maintenanceId ? fe.maintenanceId : fe.MaintenanceId} - ${not empty fe.licensePlate ? fe.licensePlate : fe.LicensePlate}')" style="display:inline-flex; align-items:center; gap:4px; padding:4px 9px; border-radius:6px; background:#fef2f2; color:#991b1b; font-size:11.5px; font-weight:700; border:1px solid #fecaca; cursor:pointer;" title="Xem Hóa đơn chi phí">
                                                                <i class="fa-solid fa-receipt"></i> Xem hóa đơn
                                                            </button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span style="font-size:11.5px; color:#9ca3af; font-style:italic;">Không có file</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- TAB 3: Đối soát Tiền Khách Đền bù Thiệt hại -->
                <div id="tab-content-damage" class="recon-tab-content">
                    <div class="table-header" style="border-top:none;">
                        <div>
                            <h2 style="font-size:15px; font-weight:700; margin:0; color:#111;">
                                <i class="fa-solid fa-shield-halved" style="color:#10b981; margin-right:6px;"></i> Sổ theo dõi Tiền Khách Đền bù Thiệt hại xe
                            </h2>
                            <small style="color:#6b7280; font-size:12px;">Các khoản tiền khách bồi thường hư hỏng, sự cố phát sinh qua cọc hoặc thanh toán bù khi trả xe</small>
                        </div>
                        <span style="font-size:12px; font-weight:600; background:#dcfce7; padding:4px 10px; border-radius:6px; color:#15803d;">
                            Tổng số: ${fn:length(damageSettlements)} vụ bồi thường
                        </span>
                    </div>
                    <div class="table-responsive">
                        <table class="tbl">
                            <thead>
                                <tr>
                                    <th>MÃ QUYẾT TOÁN</th>
                                    <th>MÃ ĐẶT XE &amp; KHÁCH HÀNG</th>
                                    <th>BIỂN SỐ &amp; PHƯƠNG TIỆN</th>
                                    <th style="text-align:right;">MỨC CỌC BAN ĐẦU</th>
                                    <th style="text-align:right;">TIỀN KHÁCH ĐỀN BÙ</th>
                                    <th style="text-align:right;">HOÀN CỌC / CÒN LẠI</th>
                                    <th style="text-align:center;">TRẠNG THÁI</th>
                                    <th>THỜI GIAN QUYẾT TOÁN</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty damageSettlements}">
                                        <tr><td colspan="8" style="text-align:center; padding:30px; color:#9ca3af;">Chưa ghi nhận khoản đền bù thiệt hại xe nào từ khách hàng.</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="ds" items="${damageSettlements}">
                                            <tr>
                                                <td style="font-family:monospace; font-size:12px; font-weight:700; color:#111827;">
                                                    #QT-${ds.settlementId}
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/booking-details?code=${ds.bookingCode}" style="color:#2563eb; text-decoration:none; font-weight:700;">
                                                        <c:out value="${not empty ds.bookingCode ? ds.bookingCode : '#BK-'.concat(ds.bookingId)}"/>
                                                    </a>
                                                    <div style="font-size:11.5px; color:#4b5563; margin-top:2px;">
                                                        <i class="fa-solid fa-user" style="font-size:10px; color:#9ca3af;"></i> ${ds.customerName}
                                                    </div>
                                                </td>
                                                <td>
                                                    <span style="font-weight:700; color:#1d4ed8; font-family:monospace; font-size:13px; background:#eff6ff; padding:2px 6px; border-radius:4px; border:1px solid #bfdbfe;">
                                                        ${ds.licensePlate}
                                                    </span>
                                                    <div style="font-size:11.5px; color:#4b5563; margin-top:2px; font-weight:500;">
                                                        ${ds.modelName}
                                                    </div>
                                                </td>
                                                <td style="text-align:right; font-size:12.5px; color:#4b5563;">
                                                    <fmt:formatNumber value="${ds.initialDeposit}" type="number" maxFractionDigits="0"/> VNĐ
                                                </td>
                                                <td style="text-align:right; font-weight:700; color:#15803d; font-size:13.5px;">
                                                    +<fmt:formatNumber value="${ds.deductedDamage}" type="number" maxFractionDigits="0"/> VNĐ
                                                </td>
                                                <td style="text-align:right; font-size:12.5px; font-weight:600; color:#374151;">
                                                    <fmt:formatNumber value="${ds.refundAmount}" type="number" maxFractionDigits="0"/> VNĐ
                                                </td>
                                                <td style="text-align:center;">
                                                    <c:choose>
                                                        <c:when test="${ds.settlementStatus == 'RefundedByManager'}">
                                                            <span class="badge" style="background:#ecfdf5; color:#065f46; border:1px solid #a7f3d0;">
                                                                <i class="fa-solid fa-check"></i> Đã hoàn tất quyết toán
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${ds.settlementStatus == 'HoldingForTrafficFine'}">
                                                            <span class="badge" style="background:#fffbeb; color:#92400e; border:1px solid #fde68a;">
                                                                <i class="fa-solid fa-clock"></i> Giữ phạt nguội
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge" style="background:#fee2e2; color:#991b1b; border:1px solid #fecaca;">
                                                                <i class="fa-solid fa-circle-exclamation"></i> Thu bù vượt cọc
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td style="font-size:12px; color:#6b7280;">
                                                    <fmt:formatDate value="${ds.settledDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<script>
    const formatVND = (val) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(val);

    // 1. Dữ liệu xu hướng các tháng (Combo Bar + Line Chart)
    const monthLabels = [
        <c:forEach var="entry" items="${monthlyGMV}" varStatus="loop">
            "Tháng ${entry.key}"${!loop.last ? ',' : ''}
        </c:forEach>
    ];
    const gmvData = [
        <c:forEach var="entry" items="${monthlyGMV}" varStatus="loop">
            ${entry.value}${!loop.last ? ',' : ''}
        </c:forEach>
    ];
    const maintData = [
        <c:forEach var="entry" items="${monthlyMaintenance}" varStatus="loop">
            ${entry.value}${!loop.last ? ',' : ''}
        </c:forEach>
    ];
    const inspData = [
        <c:forEach var="entry" items="${monthlyInspection}" varStatus="loop">
            ${entry.value}${!loop.last ? ',' : ''}
        </c:forEach>
    ];
    const netProfitData = [
        <c:forEach var="entry" items="${monthlyNetProfit}" varStatus="loop">
            ${entry.value}${!loop.last ? ',' : ''}
        </c:forEach>
    ];

    const trendCtx = document.getElementById('revenueTrendChart');
    if (trendCtx) {
        new Chart(trendCtx.getContext('2d'), {
            data: {
                labels: monthLabels,
                datasets: [
                    {
                        type: 'line',
                        label: 'Lợi nhuận ròng thực tế',
                        data: netProfitData,
                        borderColor: '#10b981',
                        backgroundColor: 'rgba(16, 185, 129, 0.12)',
                        borderWidth: 3,
                        tension: 0.35,
                        fill: true,
                        pointRadius: 5,
                        pointHoverRadius: 7,
                        pointBackgroundColor: '#10b981',
                        order: 1
                    },
                    {
                        type: 'bar',
                        label: 'Tổng doanh thu đặt xe (GMV)',
                        data: gmvData,
                        backgroundColor: 'rgba(59, 130, 246, 0.85)',
                        borderColor: '#2563eb',
                        borderWidth: 1,
                        borderRadius: 6,
                        order: 2
                    },
                    {
                        type: 'bar',
                        label: 'Chi phí bảo dưỡng xe',
                        data: maintData,
                        backgroundColor: 'rgba(249, 115, 22, 0.85)',
                        borderColor: '#ea580c',
                        borderWidth: 1,
                        borderRadius: 6,
                        order: 3
                    },
                    {
                        type: 'bar',
                        label: 'Chi phí đăng kiểm xe',
                        data: inspData,
                        backgroundColor: 'rgba(168, 85, 247, 0.85)',
                        borderColor: '#9333ea',
                        borderWidth: 1,
                        borderRadius: 6,
                        order: 4
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                interaction: { mode: 'index', intersect: false },
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function(ctx) {
                                return ctx.dataset.label + ': ' + formatVND(ctx.parsed.y);
                            }
                        }
                    },
                    legend: {
                        position: 'top',
                        labels: { font: { family: 'Inter', size: 12, weight: 600 } }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(val) {
                                return (val / 1000000).toLocaleString('vi-VN') + ' Triệu VNĐ';
                            },
                            font: { family: 'Inter', size: 11 }
                        },
                        grid: { color: '#f3f4f6' }
                    },
                    x: {
                        grid: { display: false },
                        ticks: { font: { family: 'Inter', size: 12, weight: 600 } }
                    }
                }
            }
        });
    }

    // 2. Dữ liệu phân bổ theo dòng xe (Doughnut Chart)
    let segmentLabels = [
        <c:forEach var="entry" items="${segmentRevenue}" varStatus="loop">
            "${entry.key}"${!loop.last ? ',' : ''}
        </c:forEach>
    ];
    let segmentData = [
        <c:forEach var="entry" items="${segmentRevenue}" varStatus="loop">
            ${entry.value}${!loop.last ? ',' : ''}
        </c:forEach>
    ];

    let totalSegmentVal = segmentData.reduce((acc, curr) => acc + curr, 0);
    if (totalSegmentVal === 0) {
        segmentLabels = ['Sedan', 'SUV', 'Crossover', 'Hatchback', 'MPV', 'Bán tải / Pickup'];
        segmentData = [35, 25, 15, 10, 10, 5];
    }

    const segmentCtx = document.getElementById('vehicleSegmentChart');
    if (segmentCtx) {
        new Chart(segmentCtx.getContext('2d'), {
            type: 'doughnut',
            data: {
                labels: segmentLabels,
                datasets: [{
                    data: segmentData,
                    backgroundColor: [
                        '#3b82f6', '#10b981', '#f59e0b', '#8b5cf6', '#ec4899', '#06b6d4', '#64748b'
                    ],
                    borderWidth: 2,
                    borderColor: '#fff'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function(ctx) {
                                return ' ' + ctx.label + (totalSegmentVal > 0 ? (': ' + formatVND(ctx.parsed)) : '');
                            }
                        }
                    },
                    legend: {
                        position: 'bottom',
                        labels: { boxWidth: 12, font: { family: 'Inter', size: 11 } }
                    }
                },
                cutout: '65%'
            }
        });
    }

    // 3. Tab switching function
    function switchReconTab(tab) {
        ['customer', 'fleet', 'damage'].forEach(t => {
            const btn = document.getElementById('tab-btn-' + t);
            const content = document.getElementById('tab-content-' + t);
            if (btn) btn.classList.remove('active');
            if (content) content.classList.remove('active');
        });

        const activeBtn = document.getElementById('tab-btn-' + tab);
        const activeContent = document.getElementById('tab-content-' + tab);
        if (activeBtn) activeBtn.classList.add('active');
        if (activeContent) activeContent.classList.add('active');
    }

    // Filter fleet expenses by category
    function filterFleetExpenses(cat, btn) {
        document.querySelectorAll('.fleet-filter-btn').forEach(b => b.classList.remove('active'));
        if (btn) btn.classList.add('active');

        const rows = document.querySelectorAll('.fleet-expense-row');
        rows.forEach(r => {
            if (cat === 'all' || r.getAttribute('data-cat') === cat) {
                r.style.display = '';
            } else {
                r.style.display = 'none';
            }
        });
    }

    // 4. Lightbox Modal functions for fleet invoice
    function openInvoiceModal(url, title) {
        const modal = document.getElementById('invoiceModalOverlay');
        const img = document.getElementById('invoiceModalImg');
        const titleEl = document.getElementById('invoiceModalTitle');
        if (img) img.src = url;
        if (titleEl) titleEl.innerText = title || 'Hóa đơn chứng từ';
        if (modal) modal.classList.add('active');
    }

    function closeInvoiceModal(e) {
        if (e && e.target && e.target !== document.getElementById('invoiceModalOverlay')) {
            return;
        }
        const modal = document.getElementById('invoiceModalOverlay');
        const img = document.getElementById('invoiceModalImg');
        if (modal) modal.classList.remove('active');
        if (img) img.src = '';
    }
</script>

<!-- Fleet Invoice Lightbox Modal -->
<div id="invoiceModalOverlay" class="img-modal-overlay" onclick="closeInvoiceModal(event)">
    <div class="img-modal-box" onclick="event.stopPropagation()">
        <div style="display:flex; justify-content:space-between; align-items:center; padding:14px 18px; border-bottom:1px solid #e5e7eb;">
            <h3 id="invoiceModalTitle" style="margin:0; font-size:14.5px; font-weight:700; color:#111827;">Hóa đơn chứng từ</h3>
            <button type="button" onclick="closeInvoiceModal()" style="border:none; background:transparent; font-size:18px; color:#6b7280; cursor:pointer; padding:4px 8px; border-radius:4px;">
                <i class="fa-solid fa-xmark"></i>
            </button>
        </div>
        <div style="padding:16px; text-align:center; background:#f8fafc; overflow:auto;">
            <img id="invoiceModalImg" src="" alt="Hóa đơn" style="max-width:100%; max-height:70vh; object-fit:contain; border-radius:6px; box-shadow:0 2px 8px rgba(0,0,0,0.1);" />
        </div>
        <div style="padding:12px 18px; border-top:1px solid #e5e7eb; display:flex; justify-content:flex-end;">
            <button type="button" onclick="closeInvoiceModal()" class="btn" style="padding:6px 16px; font-size:12.5px; font-weight:600; background:#f3f4f6; color:#374151; border:1px solid #d1d5db; border-radius:6px; cursor:pointer;">
                Đóng
            </button>
        </div>
    </div>
</div>

</body>
</html>
