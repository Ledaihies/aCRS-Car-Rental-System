# aCRS - CAR RENTAL BOOKING (SWP391)

**Dự án:** Hệ thống Quản lý & Cho thuê xe trực tuyến (Car Rental Booking System)  
**Môn học:** SWP391 - Software Development Project  
**Repository:** aCRS  

## 🛠 Công nghệ sử dụng (Technologies)
- **Công nghệ chính:** Java Servlet, JSP (JavaServer Pages), và JSTL/EL (Expression Language).
- **Kiến trúc ứng dụng:** Áp dụng chuẩn mô hình MVC (Model - View - Controller).
- **Cơ sở dữ liệu:** Microsoft SQL Server.
- **Bảo mật:** Mã hóa mật khẩu an toàn với BCrypt.

## 👥 1. Danh sách thành viên nhóm (Team Members)
| STT | Mã sinh viên | Họ và tên | Vai trò trong nhóm |
| --- | --- | --- | --- |
| 1 | HE180153 | **LÊ ĐẠI HIẾU** | 🌟 Trưởng nhóm (Team Leader) |
| 2 | HE194930 | PHẠM THÀNH LONG | Thành viên (Member) |
| 3 | HE186800 | VŨ ĐỨC LỰC | Thành viên (Member) |
| 4 | HE181897 | HOÀNG PHÚC BÌNH | Thành viên (Member) |
| 5 | HE191342 | PHAN TRUNG SƠN | Thành viên (Member) |

## 🏢 2. Mô hình kinh doanh: B2C – Nền tảng cho thuê xe
**Doanh nghiệp sở hữu đội xe (Mô hình lựa chọn - B2C)**
- **Khái niệm:** Công ty trực tiếp quản lý đội xe của mình và cho khách hàng cá nhân thuê xe.
- **Cách vận hành:** Công ty tự bỏ vốn đầu tư mua/sở hữu đội xe: Trực tiếp quản lý lịch xe, lịch bảo trì bảo dưỡng, điều phối giao nhận tại bãi xe. Khách hàng đặt xe và thanh toán trực tiếp cho công ty.
- **Đặc điểm nghiệp vụ:**
  - Gồm 4 vai trò rõ ràng: Customer (Khách hàng), Staff (Nhân viên), Manager (Quản lý), Admin (Quản trị viên).
  - Quản lý xe: Đơn giản và tối ưu vì tất cả xe đều thuộc về 1 tổ chức (áp dụng chung quy trình bảo trì, bảng giá thuê, quy định cọc và bãi giao nhận).
- **Ưu điểm cho dự án:**
  - Cực kỳ phù hợp cho đồ án môn học / dự án MVP: Luồng nghiệp vụ tập trung, dễ thiết kế Cơ sở dữ liệu (Database Schema) và xây dựng giao diện người dùng.
  - Logic tính tiền cọc, phụ phí phát sinh, thủ tục giao/trả xe diễn ra trực tiếp giữa 2 bên.

## 🎭 3. Chi tiết 4 Vai trò người dùng (User Roles & Responsibilities)

### 1. Khách hàng (Customer - RoleId: 4)
- **Quản lý tài khoản:** Đăng ký, Đăng nhập, Quản lý hồ sơ cá nhân (cập nhật số CCCD, ngày sinh, số điện thoại), đổi mật khẩu an toàn.
- **Tìm kiếm xe:** Tìm xe theo ngày nhận/trả, lọc theo hãng xe, mức giá, số chỗ, loại xe. Xem thông tin chi tiết và tình trạng khả dụng.
- **Đặt xe (Booking):** Chọn xe, xem tổng tiền thuê & tiền cọc, xác nhận đơn, hoặc hủy đơn theo chính sách.
- **Thanh toán:** Thanh toán tiền thuê, tiền đặt cọc và phụ phí.
- **Đánh giá:** Gửi nhận xét về chất lượng xe và dịch vụ.

### 2. Nhân viên bãi xe (Staff - RoleId: 3)
- **Quản lý đơn thuê xe:** Xem danh sách đơn đặt xe được phân công, xác nhận khi khách đến bãi.
- **Quy trình giao xe:** Xác minh CCCD/GPLX, kiểm tra xe (ngoại quan, số km, nhiên liệu), cập nhật trạng thái "Đang thuê" (Rented).
- **Quy trình nhận xe:** Tiếp nhận xe trả, kiểm tra vết xước/hư hỏng, số km. Cập nhật lại trạng thái "Có sẵn" (Available).
- **Xử lý phí phát sinh:** Ghi nhận phí trả muộn, phí vệ sinh, hư hỏng, và khấu trừ từ tiền cọc.

### 3. Người quản lý (Manager - RoleId: 2)
- **Quản lý đội xe:** Thêm xe mới, cập nhật giá thuê, hình ảnh, chuyển đổi trạng thái xe (Available, Reserved, Rented, Maintenance).
- **Quản lý nhân viên (Staff):** Thêm tài khoản Staff mới, khóa/kích hoạt tài khoản, phân công nhiệm vụ.
- **Quản lý đơn thuê xe:** Theo dõi toàn bộ lịch trình, can thiệp giải quyết sự cố, theo dõi tổng quan bãi xe.
- **Báo cáo & Doanh thu:** Theo dõi biểu đồ doanh thu theo ngày/tháng, tiền thuê, tiền cọc, và tiền phạt.

### 4. Quản trị viên hệ thống (Admin - RoleId: 1)
- **Quản lý toàn bộ User:** Khóa/kích hoạt tài khoản của Manager, Staff, Customer.
- **Quản lý danh mục (Master Data):** Quản lý cấu hình tiện ích, các hãng xe, loại xe trong toàn hệ thống.
- **Giám sát tổng quan:** Xem dashboard thống kê tổng quan (tổng số khách hàng, lượng xe, tổng doanh thu toàn hệ thống).

## 🌐 4. Dịch vụ & Tích hợp bên ngoài (External Services & Integrations)
1. **Cổng thanh toán trực tuyến (VNPay Sandbox):** Xử lý giao dịch thanh toán đặt cọc an toàn, tự động nhận phản hồi (IPN) và cập nhật trạng thái đơn (Paid).
2. **Dịch vụ xác thực (Google OAuth 2.0):** Tích hợp Đăng nhập/Đăng ký nhanh bằng 1 click qua Google Account.
3. **Gửi thông báo qua Email:** Tự động gửi Email xác thực, email thông báo đặt xe thành công, hủy xe, hoặc nhắc nhở nhận/trả xe đúng giờ.

## 🔄 5. Các luồng nghiệp vụ chính của hệ thống (Workflows)

**1. Luồng Xác thực & Phân quyền (Authentication Workflow)**
```text
 +---------------+       +---------------+       +---------------+
 |  Khách hàng / | ----> |   Đăng ký     | ----> |   Đăng nhập   |
 |  Nhân viên    |       |  (Register)   |       |    (Login)    |
 +---------------+       +---------------+       +---------------+
                                |                        |
                                v                        v
                         +---------------+       +---------------+
                         | Admin duyệt   |       | Khởi tạo      |
                         | (Nếu cần thiết|       | Phiên (Session|
                         +---------------+       +---------------+
```

**2. Luồng Quản lý xe của Công ty (Car Management Workflow)**
```text
 +---------------+       +---------------+       +---------------+
 |  Nhân viên /  | ----> |   Thêm xe     | ----> | Cập nhật TT,  |
 |  Quản lý      |       |  (Add Car)    |       | Giá, Hình ảnh |
 +---------------+       +---------------+       +---------------+
                                |                        |
                                v                        v
                         +---------------+       +---------------+
                         | Thiết lập     | ----> | Chỉnh sửa /   |
                         | Trạng thái    |       | Xóa / Ngừng   |
                         | (Sẵn sàng)    |       | hoạt động     |
                         +---------------+       +---------------+
```

**3. Luồng Đặt xe & Thanh toán (Booking & Payment Workflow)**
```text
 +---------------+       +---------------+       +---------------+
 | Khách hàng    | ----> |  Tìm kiếm &   | ----> |  Chọn xe &    |
 | (Customer)    |       |  Lọc xe       |       |  Tạo Booking  |
 +---------------+       +---------------+       +---------------+
                                                         |
                                                         v
 +---------------+       +---------------+       +---------------+
 | Thanh toán    | <---- | Chuyển hướng  | <---- | Xác nhận đơn  |
 | thành công    |       | Cổng thanh    |       | & Tính tổng   |
 | (Confirmed)   |       | toán (Gateway)|       | tiền (Bao gồm |
 +---------------+       +---------------+       | cọc)          |
                                                 +---------------+
```

**4. Luồng Giao nhận & Trả xe (Handover & Return Workflow)**
```text
 +---------------+       +---------------+       +---------------+
 | Khách hàng    | ----> |  Nhận xe từ   | ----> |  Sử dụng xe   |
 |               |       |  Nhân viên    |       |               |
 +---------------+       +---------------+       +---------------+
                                                         |
                                                         v
 +---------------+       +---------------+       +---------------+
 | Hoàn tiền cọc | <---- | Kiểm tra xe & | <---- | Khách hàng    |
 | (Sau khi trừ  |       | Tính phụ phí  |       | Trả xe        |
 | phụ phí)      |       | (Nhân viên)   |       |               |
 +---------------+       +---------------+       +---------------+
```

## 📋 6. Quy ước làm việc nhóm trên Git (Git Workflow)
- **Nhánh `main`:** Chỉ chứa mã nguồn ổn định, đã qua kiểm thử, dùng để báo cáo và demo. Tuyệt đối không commit trực tiếp lên nhánh này.
- **Nhánh `dev`:** Nhánh tích hợp tính năng chung của cả nhóm.
- **Quy tắc đặt tên nhánh:** Cú pháp: `feature/<tên-tính-năng>` hoặc `<mã-sv>/<tên-chức-năng>`. (Ví dụ: `feature/vnpay-integration`, `HE180153/customer-profile`).
- **Mô hình 2 Remote (GitHub & Gitea):**
  - **GitHub (`origin`):** Nơi toàn bộ 5 thành viên làm việc, tạo Pull Request và review code hàng ngày.
  - **Gitea (`origin/gitea`):** Nơi Trưởng nhóm đồng bộ phiên bản hoàn chỉnh để nộp bài và báo cáo cho Giảng viên.
