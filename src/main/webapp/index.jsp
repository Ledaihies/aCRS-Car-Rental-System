<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%
    // Nếu đã đăng nhập và là Manager/Staff/Admin -> redirect thẳng về trang portal của họ
    // Customer và chưa đăng nhập -> ở lại trang chủ này
    Object userObj = session.getAttribute("user");
    if (userObj != null) {
        com.swp391.acrs.model.User loggedUser = (com.swp391.acrs.model.User) userObj;
        switch (loggedUser.getRoleId()) {
            case 1: response.sendRedirect(request.getContextPath() + "/admin"); return;
            case 2: response.sendRedirect(request.getContextPath() + "/manager/vehicles"); return;
            case 3: response.sendRedirect(request.getContextPath() + "/staff"); return;
            // RoleId=4 (Customer) -> ở lại trang chủ bình thường
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ThueNhanh - Nền tảng thuê xe tự lái chuẩn mực mới (SWP391)</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body>

    <!-- Header Navigation -->
    <header style="background: var(--white); border-bottom: 1px solid var(--border-color); position: sticky; top: 0; z-index: 1000;">
        <div class="container">
            <nav class="navbar" style="display: flex; justify-content: space-between; align-items: center; height: 72px; gap: 20px;">
                <a href="${pageContext.request.contextPath}/home" class="logo" style="font-size: 22px; font-weight: 800; color: var(--text-dark); text-decoration: none; display: flex; align-items: center; gap: 8px; white-space: nowrap; flex-shrink: 0;">
                    <i class="fa-solid fa-car" style="color: var(--primary-color);"></i> ThueNhanh.
                </a>

                <ul class="nav-links" style="display: flex; gap: 24px; list-style: none; margin: 0; padding: 0; align-items: center; white-space: nowrap;">
                    <li><a href="${pageContext.request.contextPath}/home" style="font-weight: 600; color: var(--primary-color); text-decoration: none; font-size: 14.5px; white-space: nowrap;">Trang chủ</a></li>
                    <li><a href="${pageContext.request.contextPath}/vehicles" style="color: var(--text-muted); text-decoration: none; font-size: 14.5px; white-space: nowrap;">Danh mục xe</a></li>
                    <c:if test="${not empty sessionScope.user}">
                        <li><a href="${pageContext.request.contextPath}/my-bookings" style="color: var(--text-muted); text-decoration: none; font-size: 14.5px; white-space: nowrap;">Chuyến đi của tôi</a></li>
                    </c:if>
                    <li><a href="${pageContext.request.contextPath}/policies" style="color: var(--text-muted); text-decoration: none; font-size: 14.5px; white-space: nowrap;">Chính sách & FAQ</a></li>
                    <li><a href="${pageContext.request.contextPath}/about.jsp" style="color: var(--text-muted); text-decoration: none; font-size: 14.5px; white-space: nowrap;">Về chúng tôi</a></li>
                </ul>

                <div class="nav-buttons" style="display: flex; gap: 10px; align-items: center; white-space: nowrap; flex-shrink: 0;">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <span style="font-size: 13.5px; font-weight: 500; color: var(--text-dark); margin-right: 4px; white-space: nowrap;">
                                <i class="fa-regular fa-circle-user" style="color: #64748b; margin-right: 4px;"></i> Xin chào, <strong>${sessionScope.user.fullName}</strong>
                            </span>
                            <a href="${pageContext.request.contextPath}/customer-profile" class="btn btn-outline" style="padding: 6px 14px; font-size: 13px; font-weight: 600; border-radius: 6px; white-space: nowrap; text-decoration: none;">
                                <i class="fa-regular fa-user" style="margin-right: 4px;"></i> Hồ sơ
                            </a>
                            <a href="${pageContext.request.contextPath}/logout" class="btn btn-primary" style="padding: 6px 14px; font-size: 13px; font-weight: 600; border-radius: 6px; white-space: nowrap; text-decoration: none; background: #000; color: #fff;">Đăng xuất</a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline" style="padding: 6px 14px; font-size: 13px; font-weight: 600; border-radius: 6px; white-space: nowrap;">Đăng nhập</a>
                            <a href="${pageContext.request.contextPath}/register" class="btn btn-primary" style="padding: 6px 14px; font-size: 13px; font-weight: 600; border-radius: 6px; white-space: nowrap; background: #000; color: #fff;">Đăng ký</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </nav>
        </div>
    </header>

    <!-- Hero Section -->
    <section class="hero" style="padding: 60px 0 40px 0;">
        <div class="container" style="display: flex; gap: 40px; align-items: center; flex-wrap: wrap;">
            <div class="hero-content" style="flex: 1; min-width: 380px; z-index: 2;">
                <h1 style="font-size: 46px; margin-bottom: 20px;">Trải nghiệm thuê xe <br><span style="color: var(--text-muted); font-weight: 300;">chuẩn mực mới.</span></h1>
                <p style="color: var(--text-muted); font-size: 16px; margin-bottom: 30px;">
                    Khám phá bộ sưu tập xe đời mới cao cấp. Quy trình đặt xe trực tuyến minh bạch, cam kết giữ chỗ trong 15 phút và <strong>thủ tục nhận/trả xe siêu tốc tại trạm trung tâm</strong>. Chuyến đi của bạn sẽ hoàn hảo và an toàn tuyệt đối.
                </p>
                <div style="display: flex; gap: 40px; margin-top: 30px;">
                    <div>
                        <h2 style="font-size: 28px; margin-bottom: 4px;">500+</h2>
                        <p style="color: var(--text-muted); font-size: 14px;">Xe sẵn sàng</p>
                    </div>
                    <div>
                        <h2 style="font-size: 28px; margin-bottom: 4px;">10k+</h2>
                        <p style="color: var(--text-muted); font-size: 14px;">Chuyến đi</p>
                    </div>
                    <div>
                        <h2 style="font-size: 28px; margin-bottom: 4px;">24/7</h2>
                        <p style="color: var(--text-muted); font-size: 14px;">Hỗ trợ tận tâm</p>
                    </div>
                </div>
            </div>
            <div class="hero-image" style="flex: 1; min-width: 380px; border-radius: 16px; overflow: hidden; box-shadow: var(--shadow-md);">
                <img src="https://images.unsplash.com/photo-1555215695-3004980ad54e?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&h=1100&q=80" alt="Car Rental" style="width: 100%; height: auto; display: block;">
            </div>
        </div>

        <!-- Pill Search Widget (UC02 - Search Bar) -->
        <div class="container" style="position: relative; z-index: 10; margin-top: 40px;">
            <form action="${pageContext.request.contextPath}/vehicles" method="GET" id="heroSearchForm" style="background: var(--white); padding: 18px 28px; border-radius: 50px; box-shadow: 0 10px 40px rgba(0,0,0,0.08); display: flex; align-items: center; justify-content: space-between; max-width: 1000px; margin: 0 auto; border: 1px solid var(--border-color); flex-wrap: wrap; gap: 15px;">
                <div class="search-item" style="flex: 1; min-width: 180px; padding: 0 16px; border-right: 1px solid var(--border-color);">
                    <label style="display: block; font-size: 11px; font-weight: 700; color: var(--text-dark); text-transform: uppercase; margin-bottom: 4px; letter-spacing: 0.5px;">Hãng xe / Tên xe</label>
                    <input type="text" name="keyword" placeholder="Nhập tên xe, VinFast, Mazda..." style="width: 100%; border: none; outline: none; font-size: 14px; color: var(--text-dark); background: transparent;">
                </div>
                
                <div class="search-item" style="flex: 1; min-width: 160px; padding: 0 16px; border-right: 1px solid var(--border-color);">
                    <label style="display: block; font-size: 11px; font-weight: 700; color: var(--text-dark); text-transform: uppercase; margin-bottom: 4px; letter-spacing: 0.5px;">Phân khúc</label>
                    <select name="typeId" style="width: 100%; border: none; outline: none; font-size: 14px; color: var(--text-dark); background: transparent; cursor: pointer;">
                        <option value="">Tất cả phân khúc</option>
                        <c:forEach var="t" items="${typeList}">
                            <option value="${t.typeId}">${t.typeName}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="search-item" style="flex: 1; min-width: 150px; padding: 0 16px; border-right: 1px solid var(--border-color);">
                    <label style="display: block; font-size: 11px; font-weight: 700; color: var(--text-dark); text-transform: uppercase; margin-bottom: 4px; letter-spacing: 0.5px;">Ngày nhận</label>
                    <input type="datetime-local" name="pickupDate" id="heroPickupDate" style="width: 100%; border: none; outline: none; font-size: 14px; color: var(--text-dark); background: transparent;">
                </div>

                <div class="search-item" style="flex: 1; min-width: 150px; padding: 0 16px;">
                    <label style="display: block; font-size: 11px; font-weight: 700; color: var(--text-dark); text-transform: uppercase; margin-bottom: 4px; letter-spacing: 0.5px;">Ngày trả</label>
                    <input type="datetime-local" name="returnDate" id="heroReturnDate" style="width: 100%; border: none; outline: none; font-size: 14px; color: var(--text-dark); background: transparent;">
                </div>

                <button type="submit" class="btn btn-primary" style="border-radius: 50px; padding: 14px 28px; font-size: 15px;">
                    <i class="fa-solid fa-magnifying-glass"></i> Tìm xe
                </button>
            </form>
        </div>
    </section>

    <!-- Featured Vehicles Section (UC01) -->
    <section id="vehicles" style="padding: 60px 0; background: #FAFAFA;">
        <div class="container">
            <div style="text-align: center; margin-bottom: 40px;">
                <h2 style="font-size: 32px; font-weight: 700; margin-bottom: 8px;">Khám phá mẫu xe nổi bật</h2>
                <p style="color: var(--text-muted);">Đội xe đời mới, sạch sẽ và được kiểm định kỹ thuật định kỳ</p>
            </div>
            
            <!-- Quick Filter Badges (UC03) -->
            <div style="display: flex; justify-content: center; gap: 12px; margin-bottom: 40px; flex-wrap: wrap;">
                <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-primary" style="border-radius: 50px; padding: 8px 22px; font-size: 14px;">Tất cả xe</a>
                <c:forEach var="brand" items="${brandList}">
                    <a href="${pageContext.request.contextPath}/vehicles?brandId=${brand.brandId}" class="btn btn-outline" style="border-radius: 50px; padding: 8px 20px; font-size: 14px; background: #fff;">
                        ${brand.brandName}
                    </a>
                </c:forEach>
            </div>

            <!-- Vehicle Cards Grid -->
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(360px, 1fr)); gap: 30px;">
                <c:forEach var="car" items="${featuredVehicles}">
                    <div style="background: var(--white); border-radius: 16px; border: 1px solid var(--border-color); overflow: hidden; transition: var(--transition); box-shadow: var(--shadow-sm); display: flex; flex-direction: column;">
                        <!-- Ảnh xe -->
                        <div style="position: relative; height: 240px; overflow: hidden; background: #f4f4f5;">
                            <c:set var="carImgUrl" value="${not empty car.primaryImageUrl ? (car.primaryImageUrl.startsWith('http') || car.primaryImageUrl.startsWith('/') ? car.primaryImageUrl : (pageContext.request.contextPath.concat('/').concat(car.primaryImageUrl))) : 'https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=600&q=80'}"/>
                            <img src="${carImgUrl}" 
                                 alt="${car.modelName}" 
                                 style="width: 100%; height: 100%; object-fit: cover; transition: transform 0.4s ease;">
                            <span style="position: absolute; top: 14px; left: 14px; background: rgba(17, 17, 17, 0.85); color: #fff; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; backdrop-filter: blur(4px);">
                                ${car.typeName} · ${car.seatCount} chỗ
                            </span>
                            <c:choose>
                                <c:when test="${car.vehicleStatus eq 'Available'}">
                                    <span style="position: absolute; top: 14px; right: 14px; background: #16a34a; color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700;">
                                        Sẵn sàng
                                    </span>
                                </c:when>
                                <c:when test="${car.vehicleStatus eq 'Reserved' or car.vehicleStatus eq 'Holding'}">
                                    <span style="position: absolute; top: 14px; right: 14px; background: #d97706; color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700; display: inline-flex; align-items: center; gap: 4px;">
                                        <i class="fa-solid fa-hourglass-half"></i> Đang giữ chỗ
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span style="position: absolute; top: 14px; right: 14px; background: #dc2626; color: #fff; padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 700;">
                                        Hết xe
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- Thông tin xe -->
                        <div style="padding: 24px; flex: 1; display: flex; flex-direction: column; justify-content: space-between;">
                            <div>
                                <div style="display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 8px;">
                                    <h3 style="font-size: 20px; font-weight: 700; color: var(--text-dark);">${car.modelName}</h3>
                                    <span style="font-size: 13px; color: var(--text-muted); font-weight: 600;">${car.brandName}</span>
                                </div>
                                <p style="font-size: 13px; color: var(--text-muted); margin-bottom: 16px;">
                                    Đời xe: <strong>${car.modelYear}</strong> · Màu: <strong>${car.color}</strong>
                                </p>

                                <!-- Thông số Specs -->
                                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; padding: 12px 0; border-top: 1px dashed var(--border-color); border-bottom: 1px dashed var(--border-color); margin-bottom: 20px; font-size: 13px; color: var(--text-dark);">
                                    <div><i class="fa-solid fa-gears" style="color: var(--text-muted); width: 18px;"></i> ${car.transmission}</div>
                                    <div><i class="fa-solid fa-gas-pump" style="color: var(--text-muted); width: 18px;"></i> ${car.fuelType}</div>
                                    <div><i class="fa-solid fa-gauge" style="color: var(--text-muted); width: 18px;"></i> ${car.currentOdo} km</div>
                                    <div><i class="fa-solid fa-shield-halved" style="color: var(--text-muted); width: 18px;"></i> Cọc: <fmt:formatNumber value="${car.depositAmount}" type="currency" currencySymbol="₫" maxFractionDigits="0"/></div>
                                </div>
                            </div>

                            <!-- Bảng giá & Nút bấm -->
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <div>
                                    <span style="font-size: 12px; color: var(--text-muted); display: block;">Giá thuê theo ngày</span>
                                    <span style="font-size: 20px; font-weight: 800; color: var(--primary-color);">
                                        <fmt:formatNumber value="${car.basePriceDaily}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                    </span>
                                    <span style="font-size: 12px; color: var(--text-muted);">/ngày</span>
                                </div>
                                <div style="display: flex; gap: 8px;">
                                    <a href="${pageContext.request.contextPath}/vehicle-detail?id=${car.vehicleId}" class="btn btn-outline" style="padding: 10px 16px; font-size: 14px;">Chi tiết</a>
                                    <c:choose>
                                        <c:when test="${car.vehicleStatus eq 'Available'}">
                                            <a href="${pageContext.request.contextPath}/checkout?vehicleId=${car.vehicleId}" class="btn btn-primary" style="padding: 10px 18px; font-size: 14px;">Thuê ngay</a>
                                        </c:when>
                                        <c:when test="${car.vehicleStatus eq 'Reserved' or car.vehicleStatus eq 'Holding'}">
                                            <button type="button" class="btn btn-outline" style="padding: 10px 14px; font-size: 13px; color: #b45309; border-color: #fde68a; background: #fffbeb;" onclick="alert('Xe này đang được khách khác tạm giữ chỗ trong 15 phút. Nếu khách không thanh toán, xe sẽ tự động mở lại trạng thái Sẵn sàng!');">
                                                <i class="fa-solid fa-hourglass-half"></i> Giữ chỗ
                                            </button>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="button" class="btn btn-outline" disabled style="padding: 10px 14px; font-size: 13px; opacity: 0.6; cursor: not-allowed;">Hết xe</button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <!-- Nút xem tất cả -->
            <div style="text-align: center; margin-top: 50px;">
                <a href="${pageContext.request.contextPath}/vehicles" class="btn btn-outline" style="padding: 14px 36px; border-radius: 50px; font-weight: 600; font-size: 15px; background: #fff;">
                    Xem toàn bộ danh sách xe <i class="fa-solid fa-arrow-right" style="margin-left: 8px;"></i>
                </a>
            </div>
        </div>
    </section>

    <!-- How It Works Section -->
    <section id="how-it-works" style="padding: 80px 0; background: #fff;">
        <div class="container">
            <div style="text-align: center; margin-bottom: 50px;">
                <h2 style="font-size: 32px; font-weight: 700; margin-bottom: 8px;">Quy trình thuê xe nhanh chóng</h2>
                <p style="color: var(--text-muted);">Chỉ 4 bước đơn giản để bắt đầu chuyến hành trình</p>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 30px;">
                <div style="padding: 30px 24px; border-radius: 16px; border: 1px solid var(--border-color); text-align: center;">
                    <div style="width: 50px; height: 50px; border-radius: 50%; background: var(--primary-color); color: #fff; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; font-size: 20px; font-weight: 700;">1</div>
                    <h4 style="font-size: 18px; margin-bottom: 10px;">Chọn xe mong muốn</h4>
                    <p style="font-size: 14px; color: var(--text-muted);">Tìm kiếm mẫu xe ưng ý theo phân khúc, số chỗ ngồi và mức giá.</p>
                </div>
                <div style="padding: 30px 24px; border-radius: 16px; border: 1px solid var(--border-color); text-align: center;">
                    <div style="width: 50px; height: 50px; border-radius: 50%; background: var(--primary-color); color: #fff; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; font-size: 20px; font-weight: 700;">2</div>
                    <h4 style="font-size: 18px; margin-bottom: 10px;">Đặt cọc trực tuyến</h4>
                    <p style="font-size: 14px; color: var(--text-muted);">Thanh toán tiền thuê và cọc nhanh chóng, an toàn qua cổng VNPay.</p>
                </div>
                <div style="padding: 30px 24px; border-radius: 16px; border: 1px solid var(--border-color); text-align: center;">
                    <div style="width: 50px; height: 50px; border-radius: 50%; background: var(--primary-color); color: #fff; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; font-size: 20px; font-weight: 700;">3</div>
                    <h4 style="font-size: 18px; margin-bottom: 10px;">Nhận xe tại trạm</h4>
                    <p style="font-size: 14px; color: var(--text-muted);">Xuất trình CCCD & GPLX, nhân viên bàn giao xe và chìa khóa sau 5 phút.</p>
                </div>
                <div style="padding: 30px 24px; border-radius: 16px; border: 1px solid var(--border-color); text-align: center;">
                    <div style="width: 50px; height: 50px; border-radius: 50%; background: var(--primary-color); color: #fff; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px; font-size: 20px; font-weight: 700;">4</div>
                    <h4 style="font-size: 18px; margin-bottom: 10px;">Trả xe & Hoàn cọc</h4>
                    <p style="font-size: 14px; color: var(--text-muted);">Trả xe tại trạm, hệ thống tự động hoàn cọc 100% Cashless về tài khoản ngay khi Quản lý đóng hợp đồng.</p>
                </div>
            </div>
        </div>
    </section>

        <!-- Tại sao chọn ThueNhanh (Why Choose Us) -->
    <section style="padding: 80px 0; background: #FAFAFA;">
        <div class="container">
            <div style="display: flex; gap: 60px; align-items: center; flex-wrap: wrap;">
                <div style="flex: 1; min-width: 380px;">
                    <img src="https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80" style="width: 100%; border-radius: 16px; box-shadow: var(--shadow-md);" alt="Why choose us">
                </div>
                <div style="flex: 1; min-width: 380px;">
                    <h2 style="font-size: 32px; font-weight: 700; margin-bottom: 24px;">Không chỉ là thuê xe, <br>đó là sự an tâm tuyệt đối</h2>
                    <p style="color: var(--text-muted); font-size: 16px; line-height: 1.6; margin-bottom: 30px;">
                        Chúng tôi thấu hiểu những lo lắng của bạn khi thuê xe tự lái. Vì vậy, ThueNhanh được xây dựng dựa trên sự minh bạch, chất lượng xe vượt trội và dịch vụ hỗ trợ không giới hạn.
                    </p>
                    
                    <div style="display: flex; gap: 16px; margin-bottom: 24px;">
                        <div style="width: 48px; height: 48px; border-radius: 12px; background: #f3f4f6; display: flex; align-items: center; justify-content: center; font-size: 20px; color: var(--primary-color); flex-shrink: 0;"><i class="fa-solid fa-shield-halved"></i></div>
                        <div>
                            <h4 style="font-size: 18px; font-weight: 700; margin-bottom: 8px;">100% Xe đời mới & Bảo hiểm toàn diện</h4>
                            <p style="color: var(--text-muted); font-size: 14px; line-height: 1.5;">Toàn bộ dàn xe đều là xe đời 2022 trở lên, được bảo dưỡng định kỳ chính hãng. Hợp đồng luôn đi kèm gói bảo hiểm vật chất 2 chiều cao cấp.</p>
                        </div>
                    </div>
                    
                    <div style="display: flex; gap: 16px; margin-bottom: 24px;">
                        <div style="width: 48px; height: 48px; border-radius: 12px; background: #f3f4f6; display: flex; align-items: center; justify-content: center; font-size: 20px; color: var(--primary-color); flex-shrink: 0;"><i class="fa-solid fa-money-bill-wave"></i></div>
                        <div>
                            <h4 style="font-size: 18px; font-weight: 700; margin-bottom: 8px;">Giá thuê minh bạch, không phí ẩn</h4>
                            <p style="color: var(--text-muted); font-size: 14px; line-height: 1.5;">Hệ thống tính toán chi phí chính xác đến từng giờ. Bạn chỉ trả đúng số tiền hiển thị trên website, không phát sinh phụ phí rửa xe hay phụ phí vô lý khác.</p>
                        </div>
                    </div>

                    <div style="display: flex; gap: 16px;">
                        <div style="width: 48px; height: 48px; border-radius: 12px; background: #f3f4f6; display: flex; align-items: center; justify-content: center; font-size: 20px; color: var(--primary-color); flex-shrink: 0;"><i class="fa-solid fa-headset"></i></div>
                        <div>
                            <h4 style="font-size: 18px; font-weight: 700; margin-bottom: 8px;">Tổng đài cứu hộ & Hỗ trợ 24/7</h4>
                            <p style="color: var(--text-muted); font-size: 14px; line-height: 1.5;">Đội ngũ CSKH và kỹ thuật viên luôn túc trực ngày đêm. Sẵn sàng đổi xe tận nơi nếu có sự cố kỹ thuật để không làm gián đoạn hành trình của bạn.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Câu hỏi thường gặp (FAQ) -->
    <section style="padding: 80px 0; background: #FAFAFA;">
        <div class="container" style="max-width: 800px; margin: 0 auto;">
            <div style="text-align: center; margin-bottom: 50px;">
                <h2 style="font-size: 32px; font-weight: 700; margin-bottom: 8px;">Câu hỏi thường gặp</h2>
            </div>
            
            <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 20px; margin-bottom: 20px;">
                <h4 style="font-size: 16px; font-weight: 700; margin-bottom: 10px;">1. Tôi cần chuẩn bị những giấy tờ gì để thuê xe?</h4>
                <p style="font-size: 14px; color: var(--text-muted); line-height: 1.5;">Bạn chỉ cần chuẩn bị Căn cước công dân (hoặc Hộ chiếu) và Giấy phép lái xe hợp lệ (Hạng B1 trở lên). Tất cả giấy tờ đều phải là bản gốc và còn hạn sử dụng.</p>
            </div>
            
            <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 20px; margin-bottom: 20px;">
                <h4 style="font-size: 16px; font-weight: 700; margin-bottom: 10px;">2. Thủ tục đặt cọc và hoàn cọc diễn ra như thế nào?</h4>
                <p style="font-size: 14px; color: var(--text-muted); line-height: 1.5;">Khi đặt xe, bạn thanh toán 100% tiền thuê và phí đặt cọc (tùy dòng xe) qua VNPay. Khi trả xe, nếu không có hư hỏng, hệ thống sẽ tự động hoàn lại tiền cọc vào tài khoản của bạn sau khi đối soát (thường từ 1-3 ngày làm việc).</p>
            </div>

            <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 20px; margin-bottom: 20px;">
                <h4 style="font-size: 16px; font-weight: 700; margin-bottom: 10px;">3. Có giới hạn số kilomet trong ngày không?</h4>
                <p style="font-size: 14px; color: var(--text-muted); line-height: 1.5;">Giá thuê đã bao gồm mức sử dụng thông thường. Tùy thuộc vào chính sách của từng dòng xe, số KM tối đa có thể từ 250km - 300km/ngày. Chi phí phụ thu vượt KM sẽ được hiển thị rõ ràng lúc bạn chọn xe.</p>
            </div>
        </div>
    </section>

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

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const today = new Date();
            const tomorrow = new Date(today);
            tomorrow.setDate(tomorrow.getDate() + 1);
            tomorrow.setHours(8, 0, 0, 0); // Mặc định 08:00
            
            const formatYMDHM = (d) => {
                const year = d.getFullYear();
                const month = String(d.getMonth() + 1).padStart(2, '0');
                const day = String(d.getDate()).padStart(2, '0');
                const hours = String(d.getHours()).padStart(2, '0');
                const minutes = String(d.getMinutes()).padStart(2, '0');
                return `${year}-${month}-${day}T${hours}:${minutes}`;
            };

            const minDateStr = formatYMDHM(today);
            const pInput = document.getElementById('heroPickupDate');
            const rInput = document.getElementById('heroReturnDate');
            const heroForm = document.getElementById('heroSearchForm');

            function syncHeroReturnMin() {
                if (!pInput || !rInput) return;
                if (pInput.value) {
                    const nextTime = new Date(pInput.value);
                    nextTime.setDate(nextTime.getDate() + 1); // Ngày trả xe phải sau ngày nhận ít nhất 1 ngày
                    const minStr = formatYMDHM(nextTime);
                    rInput.setAttribute('min', minStr);
                    if (rInput.value) {
                        const pDayStr = pInput.value.slice(0, 10);
                        const rDayStr = rInput.value.slice(0, 10);
                        if (rDayStr <= pDayStr || new Date(rInput.value) <= new Date(pInput.value)) {
                            rInput.value = minStr;
                        }
                    }
                }
            }

            if (pInput) {
                pInput.setAttribute('min', minDateStr);
                pInput.addEventListener('change', function() {
                    if (this.value && this.value < minDateStr) {
                        alert('Thời gian nhận xe không được ở thời điểm quá khứ.');
                        this.value = '';
                        return;
                    }
                    syncHeroReturnMin();
                });
                pInput.addEventListener('input', syncHeroReturnMin);
            }

            if (rInput) {
                if (pInput && pInput.value) {
                    syncHeroReturnMin();
                }
                rInput.addEventListener('change', function() {
                    if (pInput && pInput.value && this.value) {
                        const pDayStr = pInput.value.slice(0, 10);
                        const rDayStr = this.value.slice(0, 10);
                        if (rDayStr <= pDayStr || new Date(this.value) <= new Date(pInput.value)) {
                            alert('Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày.');
                            syncHeroReturnMin();
                        }
                    }
                });
            }

            if (heroForm) {
                heroForm.addEventListener('submit', function(e) {
                    const pVal = pInput ? pInput.value : '';
                    const rVal = rInput ? rInput.value : '';

                    if (pVal && rVal) {
                        const now = new Date();
                        const d1 = new Date(pVal);
                        const d2 = new Date(rVal);
                        if (d1 < new Date(now.getTime() - 5 * 60 * 1000)) {
                            e.preventDefault();
                            alert('Thời gian nhận xe không được ở thời điểm quá khứ.');
                            pInput.focus();
                            return false;
                        }
                        const pDayStr = pVal.slice(0, 10);
                        const rDayStr = rVal.slice(0, 10);
                        if (rDayStr <= pDayStr || d2 <= d1) {
                            e.preventDefault();
                            alert('Ngày trả xe phải sau ngày nhận xe ít nhất 1 ngày. Không được nhận và trả xe trong cùng 1 ngày.');
                            rInput.focus();
                            return false;
                        }
                    } else if (pVal && !rVal) {
                        e.preventDefault();
                        alert('Vui lòng chọn thêm ngày trả xe.');
                        rInput.focus();
                        return false;
                    } else if (!pVal && rVal) {
                        e.preventDefault();
                        alert('Vui lòng chọn ngày nhận xe trước khi chọn ngày trả xe.');
                        pInput.focus();
                        return false;
                    }
                });
            }
        });
    </script>
</body>
</html>
