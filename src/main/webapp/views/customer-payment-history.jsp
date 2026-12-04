<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch sử thanh toán - ThueNhanh aCRS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/customer-profile.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #111111;
            --text-dark: #111111;
            --text-muted: #71717a;
            --white: #ffffff;
            --border-color: #e4e4e7;
            --bg-main: #fafafa;
            --radius-lg: 14px;
            --shadow-sm: 0 1px 3px rgba(0, 0, 0, 0.05);
        }
        * { box-sizing: border-box; font-family: 'Inter', sans-serif; }
        body { margin: 0; background: var(--bg-main); color: var(--text-dark); }
        .container { max-width: 1200px; margin: 0 auto; padding: 0 20px; }
        .customer-layout { display: flex; gap: 36px; padding: 40px 0; min-height: 75vh; align-items: flex-start; }
        @media (max-width: 900px) { .customer-layout { flex-direction: column; } .customer-sidebar { width: 100% !important; position: static !important; } }
        .customer-sidebar { width: 260px; flex-shrink: 0; position: sticky; top: 90px; align-self: flex-start; }
        .customer-menu { background: var(--white); border: 1px solid var(--border-color); border-radius: var(--radius-lg); overflow: hidden; box-shadow: var(--shadow-sm); }
        .customer-menu a { display: flex; align-items: center; gap: 12px; padding: 16px 20px; color: var(--text-muted); font-weight: 500; font-size: 14px; text-decoration: none; border-bottom: 1px solid var(--border-color); transition: all 0.2s ease; }
        .customer-menu a:last-child { border-bottom: none; }
        .customer-menu a:hover { background: #f4f4f5; color: var(--text-dark); }
        .customer-menu a.active { color: var(--text-dark); font-weight: 600; background: #f4f4f5; border-left: 3px solid var(--primary-color); }
        .customer-menu a.logout-link { color: #dc2626; font-weight: 600; }

        .customer-content { flex: 1; }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 16px;
            margin-bottom: 28px;
        }
        .stat-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: 12px;
            padding: 20px;
            box-shadow: var(--shadow-sm);
        }
        .stat-card .label {
            font-size: 12px;
            color: var(--text-muted);
            text-transform: uppercase;
            font-weight: 700;
            margin-bottom: 6px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .stat-card .val {
            font-size: 22px;
            font-weight: 800;
            color: var(--text-dark);
        }
        .stat-card .note {
            font-size: 12px;
            margin-top: 4px;
            color: #64748b;
        }

        /* Filter Toolbar */
        .toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 20px;
            background: var(--white);
            padding: 14px 20px;
            border: 1px solid var(--border-color);
            border-radius: 12px;
        }
        .filter-tabs {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }
        .filter-tab {
            padding: 8px 14px;
            font-size: 13px;
            font-weight: 600;
            border-radius: 8px;
            text-decoration: none;
            color: var(--text-muted);
            background: #f4f4f5;
            transition: all 0.2s;
        }
        .filter-tab:hover {
            color: var(--text-dark);
            background: #e4e4e7;
        }
        .filter-tab.active {
            color: #ffffff;
            background: #111111;
        }
        .search-box {
            display: flex;
            align-items: center;
            gap: 8px;
            background: #f4f4f5;
            border-radius: 8px;
            padding: 6px 12px;
            border: 1px solid var(--border-color);
        }
        .search-box input {
            border: none;
            background: transparent;
            outline: none;
            font-size: 13px;
            width: 180px;
        }

        /* Table Card */
        .table-card {
            background: var(--white);
            border: 1px solid var(--border-color);
            border-radius: 14px;
            overflow: hidden;
            box-shadow: var(--shadow-sm);
        }
        .table-responsive {
            overflow-x: auto;
        }
        .tx-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
            text-align: left;
        }
        .tx-table th {
            background: #f8fafc;
            color: #475569;
            font-weight: 700;
            padding: 12px 16px;
            border-bottom: 1px solid var(--border-color);
            white-space: nowrap;
        }
        .tx-table td {
            padding: 14px 16px;
            border-bottom: 1px solid #f1f5f9;
            vertical-align: middle;
        }
        .tx-table tr:hover {
            background: #fafafa;
        }

        .badge-type {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            font-size: 11px;
            font-weight: 700;
            padding: 3px 8px;
            border-radius: 6px;
            white-space: nowrap;
        }
        .badge-rental { background: #e0f2fe; color: #0369a1; }
        .badge-deposit { background: #fef3c7; color: #92400e; }
        .badge-refund { background: #dcfce7; color: #166534; }

        .btn-invoice {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            background: #059669;
            color: #ffffff;
            font-size: 12px;
            font-weight: 700;
            border-radius: 6px;
            text-decoration: none;
            transition: all 0.2s;
            white-space: nowrap;
        }
        .btn-invoice:hover {
            background: #047857;
            box-shadow: 0 2px 6px rgba(5,150,105,0.3);
        }
        .btn-detail {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 6px 10px;
            background: #f1f5f9;
            color: #334155;
            font-size: 12px;
            font-weight: 600;
            border-radius: 6px;
            text-decoration: none;
            margin-right: 4px;
        }
        .btn-detail:hover {
            background: #e2e8f0;
        }
    </style>
</head>
<body>

    <%@ include file="/WEB-INF/views/common/customer-header.jspf" %>

    <main>
        <div class="container customer-layout">

            <!-- Left Sidebar Navigation -->
            <aside class="customer-sidebar">
                <h2 style="font-size: 22px; font-weight: 700; margin: 0 0 20px 0; color: var(--text-dark);">Tài khoản</h2>
                <div class="customer-menu">
                    <a href="${pageContext.request.contextPath}/my-bookings">
                        <i class="fa-solid fa-calendar-check" style="width: 20px;"></i> Chuyến đi của tôi
                    </a>
                    <a href="${pageContext.request.contextPath}/customer-profile">
                        <i class="fa-regular fa-user" style="width: 20px;"></i> Hồ sơ cá nhân
                    </a>
                    <a href="${pageContext.request.contextPath}/payment-history" class="active">
                        <i class="fa-regular fa-file-lines" style="width: 20px;"></i> Lịch sử thanh toán
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/rental-extension">
                        <i class="fa-solid fa-business-time" style="width: 20px;"></i> Gia hạn thuê xe
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-report">
                        <i class="fa-solid fa-triangle-exclamation" style="width: 20px;"></i> Báo cáo sự cố
                    </a>
                    <a href="${pageContext.request.contextPath}/customer/incident-history">
                        <i class="fa-solid fa-clipboard-list" style="width: 20px;"></i> Lịch sử sự cố
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-link">
                        <i class="fa-solid fa-right-from-bracket" style="width: 20px;"></i> Đăng xuất
                    </a>
                </div>
            </aside>

            <!-- Main Content Area -->
            <div class="customer-content">

                <!-- Header Title -->
                <div style="margin-bottom: 24px;">
                    <h1 style="font-size: 24px; font-weight: 800; color: var(--text-dark); margin: 0 0 6px 0;">
                        Lịch sử giao dịch & Thanh toán
                    </h1>
                    <p style="font-size: 14px; color: var(--text-muted); margin: 0;">
                        Hệ thống áp dụng <strong>100% không dùng tiền mặt (Cashless)</strong> qua cổng VNPay, VietQR và Napas 24/7.
                    </p>
                </div>

                <!-- Financial Stats -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="label" style="color: #0369a1;"><i class="fa-solid fa-receipt"></i> Đã thanh toán thuê xe</div>
                        <div class="val" style="color: #0369a1;"><fmt:formatNumber value="${totalRentalPaid}" type="number" groupingUsed="true"/> đ</div>
                        <div class="note">Qua Cổng VNPay</div>
                    </div>
                    <div class="stat-card">
                        <div class="label" style="color: #b45309;"><i class="fa-solid fa-shield-halved"></i> Tiền cọc đã nộp tại trạm</div>
                        <div class="val" style="color: #b45309;"><fmt:formatNumber value="${totalDepositPaid}" type="number" groupingUsed="true"/> đ</div>
                        <div class="note">Qua mã VietQR MBBank</div>
                    </div>
                    <div class="stat-card" style="border-color: #86efac; background: #f0fdf4;">
                        <div class="label" style="color: #15803d;"><i class="fa-solid fa-arrow-down-left"></i> Tiền cọc đã được hoàn trả</div>
                        <div class="val" style="color: #15803d;"><fmt:formatNumber value="${totalRefundReceived}" type="number" groupingUsed="true"/> đ</div>
                        <div class="note" style="color: #166534; font-weight: 600;"><i class="fa-solid fa-check"></i> Chuyển khoản Napas 24/7</div>
                    </div>
                </div>

                <!-- Toolbar (Filter & Search) -->
                <div class="toolbar">
                    <div class="filter-tabs">
                        <a href="${pageContext.request.contextPath}/payment-history?type=all" class="filter-tab ${currentTypeFilter == 'all' ? 'active' : ''}">
                            Tất cả (${totalCount})
                        </a>
                        <a href="${pageContext.request.contextPath}/payment-history?type=rental" class="filter-tab ${currentTypeFilter == 'rental' ? 'active' : ''}">
                            Tiền thuê xe
                        </a>
                        <a href="${pageContext.request.contextPath}/payment-history?type=deposit" class="filter-tab ${currentTypeFilter == 'deposit' ? 'active' : ''}">
                            Tiền cọc tại trạm
                        </a>
                        <a href="${pageContext.request.contextPath}/payment-history?type=refund" class="filter-tab ${currentTypeFilter == 'refund' ? 'active' : ''}">
                            Hoàn cọc Napas 24/7
                        </a>
                    </div>
                    <form action="${pageContext.request.contextPath}/payment-history" method="GET" class="search-box">
                        <input type="hidden" name="type" value="${currentTypeFilter}">
                        <i class="fa-solid fa-magnifying-glass" style="color: var(--text-muted); font-size: 13px;"></i>
                        <input type="text" name="keyword" value="${searchKeyword}" placeholder="Tìm mã GD / mã đơn...">
                    </form>
                </div>

                <!-- Transaction Table -->
                <div class="table-card">
                    <div class="table-responsive">
                        <table class="tx-table">
                            <thead>
                                <tr>
                                    <th>Mã đối soát giao dịch</th>
                                    <th>Chuyến xe & Đơn hàng</th>
                                    <th>Loại giao dịch</th>
                                    <th>Cổng / Ngân hàng</th>
                                    <th style="text-align: right;">Số tiền</th>
                                    <th style="text-align: center;">Thời gian</th>
                                    <th style="text-align: center;">Trạng thái</th>
                                    <th style="text-align: center;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty transactions && transactions.size() > 0}">
                                        <c:forEach var="tx" items="${transactions}">
                                            <tr>
                                                <td>
                                                    <span style="font-family: monospace; font-weight: 700; color: #1e293b;">${tx.transactionRef}</span>
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/booking-details?code=${tx.bookingCode}" style="font-weight: 700; color: #1e40af; text-decoration: none;">
                                                        #${tx.bookingCode}
                                                    </a>
                                                    <c:if test="${not empty tx.vehicleName}">
                                                        <div style="font-size: 12px; color: var(--text-muted); margin-top: 2px;">
                                                            ${tx.vehicleName}
                                                        </div>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' || tx.transactionType == 'REFUND'}">
                                                            <span class="badge-type badge-refund">
                                                                <i class="fa-solid fa-arrow-down-left"></i> Hoàn cọc Napas 24/7
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${tx.transactionType == 'DEPOSIT_PAYMENT' || tx.transactionType == 'Deposit_Pay'}">
                                                            <span class="badge-type badge-deposit">
                                                                <i class="fa-solid fa-shield"></i> Cọc xe tại trạm
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${tx.transactionType == 'Extra_Charge_Pay' || tx.transactionType == 'EXTRA_COMPENSATION' || tx.transactionType == 'COMPENSATION_PAYMENT'}">
                                                            <span class="badge-type" style="background: #ffedd5; color: #c2410c;">
                                                                <i class="fa-solid fa-qrcode"></i> Bồi thường / Phụ phí xe
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge-type badge-rental">
                                                                <i class="fa-solid fa-credit-card"></i> Tiền thuê xe
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <span style="font-weight: 600; color: #334155;">${tx.paymentMethod}</span>
                                                    <c:if test="${not empty tx.bankCode}">
                                                        <span style="color: var(--text-muted); font-size: 11px;">(${tx.bankCode})</span>
                                                    </c:if>
                                                </td>
                                                <td style="text-align: right; font-weight: 700; color: ${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' || tx.transactionType == 'REFUND' ? '#166534' : '#1e293b'};">
                                                    <c:if test="${tx.transactionType == 'DEPOSIT_REFUND' || tx.transactionType == 'Settlement_Refund' || tx.transactionType == 'REFUND'}">+</c:if>
                                                    <fmt:formatNumber value="${tx.amount}" type="number" groupingUsed="true"/> đ
                                                </td>
                                                <td style="text-align: center; color: var(--text-muted); font-size: 12px;">
                                                    <fmt:formatDate value="${tx.payDate}" pattern="HH:mm dd/MM/yyyy"/>
                                                </td>
                                                <td style="text-align: center;">
                                                    <span style="color: #16a34a; font-weight: 700; font-size: 12px; display: inline-flex; align-items: center; gap: 4px;">
                                                        <i class="fa-solid fa-circle-check"></i> Thành công
                                                    </span>
                                                </td>
                                                <td style="text-align: center;">
                                                    <div style="display: inline-flex; align-items: center; gap: 6px;">
                                                        <a href="${pageContext.request.contextPath}/booking-details?code=${tx.bookingCode}" class="btn-detail" title="Xem chi tiết đơn">
                                                            <i class="fa-regular fa-eye"></i> Chi tiết
                                                        </a>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="8" style="text-align: center; padding: 48px 20px; color: var(--text-muted);">
                                                <i class="fa-regular fa-credit-card" style="font-size: 36px; color: #cbd5e1; margin-bottom: 12px; display: block;"></i>
                                                <div style="font-size: 15px; font-weight: 600; color: var(--text-dark);">Không tìm thấy giao dịch thanh toán nào</div>
                                                <p style="font-size: 13px; margin: 4px 0 0 0;">Bạn chưa có giao dịch nào phù hợp với bộ lọc hiện tại.</p>
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>

            </div>

        </div>
    </main>

</body>
</html>
