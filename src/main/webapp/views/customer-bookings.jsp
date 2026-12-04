<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chuyến đi của tôi - aCRS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/customer-profile.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #111111;
            --primary-hover: #27272a;
            --text-dark: #111111;
            --text-muted: #71717a;
            --white: #ffffff;
            --border-color: #e4e4e7;
            --bg-main: #fafafa;
            --danger-color: #dc2626;
            --danger-bg: #fef2f2;
            --success-color: #16a34a;
            --success-bg: #f0fdf4;
            --radius-md: 8px;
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
        .customer-menu a.logout-link { color: var(--danger-color); font-weight: 600; }

        .tabs-header { display: flex; gap: 8px; border-bottom: 1px solid var(--border-color); margin-bottom: 24px; overflow-x: auto; padding-bottom: 2px; }
        .tab-btn { padding: 12px 18px; font-size: 14px; font-weight: 600; color: var(--text-muted); text-decoration: none; border-bottom: 2px solid transparent; white-space: nowrap; display: flex; align-items: center; gap: 8px; }
        .tab-btn:hover { color: var(--text-dark); }
        .tab-btn.active { color: #0284c7; border-bottom-color: #0284c7; }
        .tab-badge { background: #f1f5f9; color: var(--text-dark); font-size: 12px; padding: 2px 8px; border-radius: 12px; font-weight: 700; }
        .tab-btn.active .tab-badge { background: #e0f2fe; color: #0369a1; }

        .trip-card { background: var(--white); border: 1px solid var(--border-color); border-radius: 16px; padding: 24px; margin-bottom: 20px; box-shadow: var(--shadow-sm); display: flex; gap: 24px; transition: transform 0.2s, box-shadow 0.2s; }
        .trip-card:hover { box-shadow: 0 6px 16px rgba(0,0,0,0.06); }
        @media (max-width: 768px) { .trip-card { flex-direction: column; } }

        .status-badge { font-weight: 700; font-size: 12px; padding: 4px 12px; border-radius: 20px; display: inline-flex; align-items: center; gap: 6px; }
        .status-pending { background: #fef3c7; color: #92400e; }
        .status-confirmed { background: #dcfce7; color: #166534; }
        .status-inprogress { background: #e0f2fe; color: #0369a1; }
        .status-completed { background: #f3f4f6; color: #374151; }
        .status-cancelled { background: #fee2e2; color: #991b1b; }

        /* Modal Styles */
        .modal-backdrop { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 1000; align-items: center; justify-content: center; }
        .modal-box { background: #ffffff; border-radius: 16px; max-width: 520px; width: 90%; padding: 28px; box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1); }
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
                    <a href="${pageContext.request.contextPath}/my-bookings" class="active">
                        <i class="fa-solid fa-calendar-check" style="width: 20px;"></i> Chuyến đi của tôi
                    </a>
                    <a href="${pageContext.request.contextPath}/customer-profile">
                        <i class="fa-regular fa-user" style="width: 20px;"></i> Hồ sơ cá nhân
                    </a>
                    <a href="${pageContext.request.contextPath}/payment-history">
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

            <!-- Main Content: Booking History List -->
            <div style="flex: 1;">
                
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; flex-wrap: wrap; gap: 16px;">
                    <div>
                        <h1 style="font-size: 26px; font-weight: 800; margin: 0 0 6px;">Chuyến đi của tôi</h1>
                        <p style="color: var(--text-muted); font-size: 14px; margin: 0;">Quản lý toàn bộ lịch trình, trạng thái đơn và chi tiết thuê xe.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-primary" style="padding: 10px 18px; font-size: 13px; font-weight: 700; border-radius: 8px; text-decoration: none; background: #000; color: #fff;">
                        <i class="fa-solid fa-plus"></i> Đặt chuyến xe mới
                    </a>
                </div>

                <!-- Tabs Navigation (UC17) -->
                <div class="tabs-header">
                    <a href="${pageContext.request.contextPath}/my-bookings?tab=all" class="tab-btn ${selectedTab == 'all' ? 'active' : ''}">
                        Tất cả <span class="tab-badge">${allCount}</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/my-bookings?tab=upcoming" class="tab-btn ${selectedTab == 'upcoming' ? 'active' : ''}">
                        Chờ nhận xe / Chờ TT <span class="tab-badge">${upcomingCount}</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/my-bookings?tab=renting" class="tab-btn ${selectedTab == 'renting' ? 'active' : ''}">
                        Đang thuê <span class="tab-badge">${rentingCount}</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/my-bookings?tab=completed" class="tab-btn ${selectedTab == 'completed' ? 'active' : ''}">
                        Đã hoàn thành <span class="tab-badge">${completedCount}</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/my-bookings?tab=cancelled" class="tab-btn ${selectedTab == 'cancelled' ? 'active' : ''}">
                        Đã hủy <span class="tab-badge">${cancelledCount}</span>
                    </a>
                </div>

                <!-- Search Input Bar -->
                <form action="${pageContext.request.contextPath}/my-bookings" method="GET" style="margin-bottom: 24px; display: flex; gap: 12px;">
                    <input type="hidden" name="tab" value="${selectedTab}">
                    <div style="position: relative; flex: 1;">
                        <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 16px; top: 14px; color: var(--text-muted);"></i>
                        <input type="text" name="keyword" value="${keyword}" placeholder="Tìm theo mã đơn (BK-...) hoặc tên xe..." 
                               style="width: 100%; padding: 12px 14px 12px 42px; border: 1px solid var(--border-color); border-radius: 10px; font-size: 14px; outline: none; background: #fff;">
                    </div>
                    <button type="submit" class="btn btn-outline" style="padding: 12px 20px; font-size: 14px; border-radius: 10px;">Tìm kiếm</button>
                    <c:if test="${not empty keyword}">
                        <a href="${pageContext.request.contextPath}/my-bookings?tab=${selectedTab}" class="btn" style="padding: 12px 16px; font-size: 14px; color: var(--text-muted); text-decoration: none;">Xóa tìm</a>
                    </c:if>
                </form>

                <!-- Bookings Card List -->
                <c:choose>
                    <c:when test="${empty bookings}">
                        <div style="background: var(--white); border: 1px solid var(--border-color); border-radius: 16px; padding: 48px; text-align: center; color: var(--text-muted);">
                            <div style="width: 64px; height: 64px; border-radius: 50%; background: #f4f4f5; display: flex; align-items: center; justify-content: center; font-size: 28px; margin: 0 auto 16px;">
                                <i class="fa-solid fa-car-side"></i>
                            </div>
                            <h3 style="font-size: 18px; font-weight: 700; color: var(--text-dark); margin-bottom: 6px;">Không tìm thấy chuyến đi nào</h3>
                            <p style="font-size: 14px; margin-bottom: 20px;">Bạn chưa có chuyến đi nào trong mục này hoặc không khớp với từ khóa tìm kiếm.</p>
                            <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-primary" style="padding: 12px 24px; font-size: 14px; font-weight: 700; border-radius: 8px; text-decoration: none; background: #000; color: #fff;">
                                Khám phá các dòng xe ngay
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="item" items="${bookings}">
                            <div class="trip-card">
                                
                                <!-- Vehicle Image -->
                                <div style="width: 180px; height: 120px; flex-shrink: 0;">
                                    <c:set var="tripImg" value="${not empty item.primaryImageUrl ? (item.primaryImageUrl.startsWith('http') || item.primaryImageUrl.startsWith('/') ? item.primaryImageUrl : (pageContext.request.contextPath.concat('/').concat(item.primaryImageUrl))) : 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=400&q=80'}"/>
                                    <img src="${tripImg}" alt="${item.modelName}" style="width: 100%; height: 100%; object-fit: cover; border-radius: 10px; border: 1px solid var(--border-color);">
                                </div>

                                <!-- Card Body -->
                                <div style="flex: 1;">
                                    <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 8px; flex-wrap: wrap; gap: 8px;">
                                        <div>
                                            <span style="font-size: 12px; font-family: monospace; font-weight: 700; color: var(--text-muted); background: #f4f4f5; padding: 2px 8px; border-radius: 4px;">
                                                #${item.bookingCode}
                                            </span>
                                            <h3 style="font-size: 18px; font-weight: 800; margin: 4px 0 2px;">
                                                ${item.modelName}
                                            </h3>
                                            <div style="font-size: 12px; color: var(--text-muted);">
                                                ${item.brandName} · ${item.typeName} ${item.seatCount} chỗ
                                            </div>
                                        </div>
                                        <div>
                                            <span class="status-badge ${item.statusBadgeClass}">
                                                ${item.statusDisplayText}
                                            </span>
                                        </div>
                                    </div>

                                    <!-- Time and Location Details -->
                                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; background: #fafafa; border-radius: 8px; padding: 10px 14px; margin: 12px 0; font-size: 13px;">
                                        <div>
                                            <span style="color: var(--text-muted); font-size: 11px; display: block;">NHẬN XE:</span>
                                            <strong><fmt:formatDate value="${item.pickupDateTime}" pattern="HH:mm - dd/MM/yyyy"/></strong>
                                        </div>
                                        <div>
                                            <span style="color: var(--text-muted); font-size: 11px; display: block;">TRẢ XE:</span>
                                            <strong><fmt:formatDate value="${item.returnDateTime}" pattern="HH:mm - dd/MM/yyyy"/></strong>
                                        </div>
                                    </div>

                                    <!-- Total and Actions Footer -->
                                    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-top: 14px;">
                                        <div>
                                            <span style="font-size: 12px; color: var(--text-muted);">Tổng thanh toán thuê:</span>
                                            <span style="font-size: 16px; font-weight: 800; color: #dc2626; margin-left: 4px;">
                                                <fmt:formatNumber value="${item.totalAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                            </span>
                                            <span style="font-size: 11px; color: #166534; margin-left: 8px; background: #f0fdf4; padding: 2px 6px; border-radius: 4px;">
                                                (Cọc <fmt:formatNumber value="${item.depositAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/> thu tại bãi)
                                            </span>
                                        </div>

                                        <div style="display: flex; gap: 8px;">
                                            <c:if test="${item.bookingStatus == 'PendingPayment'}">
                                                <a href="${pageContext.request.contextPath}/vnpay-payment?code=${item.bookingCode}" class="btn" style="padding: 8px 16px; font-size: 13px; font-weight: 700; border-radius: 6px; background: #059669; color: #fff; text-decoration: none;">
                                                    <i class="fa-solid fa-credit-card"></i> Trả VNPay ngay
                                                </a>
                                            </c:if>

                                            <a href="${pageContext.request.contextPath}/booking-details?code=${item.bookingCode}" class="btn btn-outline" style="padding: 8px 16px; font-size: 13px; font-weight: 600; border-radius: 6px; text-decoration: none; color: var(--text-dark);">
                                                <i class="fa-regular fa-file-lines"></i> Chi tiết
                                            </a>

                                            <c:if test="${item.isCanCancel()}">
                                                <button type="button" onclick="openCancelModalList('${item.bookingCode}')" class="btn" style="padding: 8px 14px; font-size: 13px; border-radius: 6px; background: #fee2e2; color: #b91c1c; border: 1px solid #fca5a5; font-weight: 600;">
                                                    Hủy
                                                </button>
                                            </c:if>
                                        </div>
                                    </div>

                                </div>

                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>

            </div>

        </div>
    </main>

    <!-- Cancel Booking Modal -->
    <div id="cancelModal" class="modal-backdrop">
        <div class="modal-box">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; border-bottom: 1px solid var(--border-color); padding-bottom: 12px;">
                <h3 style="font-size: 18px; font-weight: 700; color: #b91c1c;">
                    <i class="fa-solid fa-triangle-exclamation"></i> Xác nhận hủy chuyến đi
                </h3>
                <button type="button" onclick="closeCancelModal()" style="background: none; border: none; font-size: 18px; cursor: pointer; color: var(--text-muted);">&times;</button>
            </div>

            <!-- Cancellation Policy Summary Table (UC19) -->
            <div style="background: #f8fafc; border: 1px solid var(--border-color); border-radius: 8px; padding: 12px; margin-bottom: 16px; font-size: 12px;">
                <div style="font-weight: 700; margin-bottom: 6px; color: var(--text-dark);"><i class="fa-solid fa-file-contract"></i> Chính sách hoàn tiền thuê xe khi hủy đơn:</div>
                <ul style="margin: 0; padding-left: 18px; color: var(--text-muted); line-height: 1.6;">
                    <li><strong>Hủy trước giờ nhận &ge; 24h:</strong> Hoàn trả 100% tiền thuê xe đã thanh toán qua VNPay.</li>
                    <li><strong>Hủy từ 6h - 24h trước giờ nhận:</strong> Hoàn trả 70% tiền thuê (phí phạt hủy 30%).</li>
                    <li><strong>Hủy dưới 6h trước giờ nhận:</strong> Không hoàn tiền thuê (phạt 100%).</li>
                    <li><em>Lưu ý: Tiền cọc chưa phát sinh do thanh toán chuyển khoản tại trạm khi nhận xe.</em></li>
                </ul>
            </div>

            <form action="${pageContext.request.contextPath}/cancel-booking" method="POST">
                <input type="hidden" id="modalBookingCode" name="bookingCode" value="">
                
                <div style="margin-bottom: 16px;">
                    <label style="display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px;">Lý do hủy đơn *</label>
                    <select name="cancelReason" required style="width: 100%; padding: 10px; border: 1px solid var(--border-color); border-radius: 8px; font-size: 13px; outline: none;">
                        <option value="Thay đổi lịch trình chuyến đi">Thay đổi lịch trình chuyến đi</option>
                        <option value="Đổi sang mẫu xe khác">Đổi sang mẫu xe khác</option>
                        <option value="Lý do cá nhân / Gia đình có việc bận">Lý do cá nhân / Gia đình có việc bận</option>
                        <option value="Thời tiết xấu không tiện di chuyển">Thời tiết xấu không tiện di chuyển</option>
                        <option value="Khác">Lý do khác</option>
                    </select>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 12px; margin-top: 24px;">
                    <button type="button" onclick="closeCancelModal()" class="btn btn-outline" style="padding: 10px 18px; font-size: 14px; border-radius: 8px;">Đóng</button>
                    <button type="submit" class="btn" style="padding: 10px 18px; font-size: 14px; border-radius: 8px; background: #dc2626; color: #fff; border: none; font-weight: 700;">
                        Xác nhận Hủy Đơn
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openCancelModalList(code) {
            document.getElementById('modalBookingCode').value = code;
            document.getElementById('cancelModal').style.display = 'flex';
        }

        function closeCancelModal() {
            document.getElementById('cancelModal').style.display = 'none';
        }
    </script>
</body>
</html>
