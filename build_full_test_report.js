const fs = require('fs');
const path = require('path');

const sections = [
  {
    sectionId: '1. XÁC THỰC, BẢO MẬT & TÀI KHOẢN (AUTHENTICATION & ACCOUNT MANAGEMENT)',
    cases: [
      {
        id: 'TC_AUTH_01',
        desc: 'Đăng nhập thành công với Email và Mật khẩu (Customer, Staff, Manager, Admin)',
        precondition: 'Tài khoản người dùng đã kích hoạt (IsActive = 1), mật khẩu đã được băm mã hóa an toàn BCrypt trong bảng Users.',
        steps: '1) Mở trình duyệt, truy cập đường dẫn /login.\n2) Nhập chính xác Email và Mật khẩu tương ứng vai trò.\n3) (Tùy chọn) Đánh dấu chọn "Ghi nhớ đăng nhập".\n4) Nhấn nút "Đăng nhập".',
        expected: '1. Hệ thống gọi UserDAO.login() và kiểm tra mật khẩu qua BCrypt.checkpw() thành công.\n2. Cấp phiên làm việc (HttpSession) lưu trữ định danh UserID, FullName, Email và RoleID.\n3. Nếu tích chọn "Ghi nhớ", thiết lập Cookie bảo mật Data-Protection có thời hạn 30 ngày.\n4. Điều hướng chính xác theo vai trò: Admin -> /admin/dashboard, Manager -> /manager/dashboard, Staff -> /staff/station-dashboard, Customer -> /home.',
        notes: 'Tuân thủ BR-11 (Phân quyền chuyển hướng nghiêm ngặt theo vai trò). Phiên bảo mật được duy trì ổn định.',
        result: 'Passed',
        evidence: 'LoginServlet.java; UserDAO.java; Bảng Users, Roles.'
      },
      {
        id: 'TC_AUTH_02',
        desc: 'Đăng nhập thất bại quá 5 lần liên tiếp -> Khóa tài khoản tạm thời 15 phút chống Brute-Force',
        precondition: 'Tài khoản người dùng đang ở trạng thái hoạt động bình thường.',
        steps: '1) Truy cập trang /login.\n2) Nhập Email đúng của tài khoản nhưng cố tình nhập sai Mật khẩu 5 lần liên tiếp.\n3) Quan sát phản hồi của hệ thống tại lần thứ 5 và lần thứ 6.',
        expected: '1. Mỗi lần đăng nhập sai, hiển thị cảnh báo "Email hoặc mật khẩu không chính xác".\n2. Sau 5 lần thất bại liên tiếp, hệ thống tự động khóa tài khoản trong 15 phút (cập nhật LockoutEnd = NOW() + 15 phút).\n3. Tại lần thử thứ 6, hiển thị thông báo lỗi: "Tài khoản của bạn đã bị tạm khóa 15 phút do nhập sai quá số lần quy định".',
        notes: 'Tuân thủ nghiêm ngặt quy tắc an ninh BR-10 chống tấn công vét cạn mật khẩu.',
        result: 'Passed',
        evidence: 'LoginServlet.java; UserDAO.java; Bảng Users (FailedLoginAttempts, LockoutEnd).'
      },
      {
        id: 'TC_AUTH_03',
        desc: 'Đăng nhập bằng tài khoản Google (OAuth 2.0) - Tự động tạo tài khoản Customer nếu chưa có',
        precondition: 'Hệ thống đã cấu hình Client ID và Secret Google OAuth; tài khoản Google khả dụng.',
        steps: '1) Tại giao diện /login, nhấn nút "Đăng nhập bằng Google".\n2) Chọn tài khoản Google và cấp quyền truy cập trên màn hình consent của Google.\n3) Máy chủ Google chuyển hướng về endpoint callback /auth/google/callback.',
        expected: '1. GoogleCallbackServlet nhận Authorization Code, trao đổi lấy Access Token và trích xuất Google ID, Email, Họ tên.\n2. Nếu email đã có trong bảng Users: Tự động đăng nhập với quyền Customer.\n3. Nếu email chưa từng đăng ký: Tự động thêm bản ghi mới vào bảng Users (RoleID = 4, IsActive = 1, PasswordHash = null), khởi tạo hồ sơ CustomerProfiles và đăng nhập.\n4. Điều hướng về trang chủ /home kèm thông báo chào mừng.',
        notes: 'Tuân thủ BR-12 (Tài khoản Google tự động kích hoạt email-verified và giới hạn quyền Customer).',
        result: 'Passed',
        evidence: 'GoogleAuthServlet.java; GoogleCallbackServlet.java; GoogleAuthConfig.java; UserDAO.java.'
      },
      {
        id: 'TC_AUTH_04',
        desc: 'Đăng ký tài khoản Khách hàng mới & Kích hoạt qua mã xác thực OTP gửi về Email',
        precondition: 'Chưa đăng nhập; Email và SĐT chưa từng đăng ký trong CSDL; máy chủ gửi mail SMTP sẵn sàng.',
        steps: '1) Truy cập /register.\n2) Nhập Họ tên, Email, SĐT, Ngày sinh (>= 18 tuổi), Mật khẩu (>= 8 ký tự gồm chữ hoa, chữ thường, số, ký tự đặc biệt) và Xác nhận mật khẩu.\n3) Nhấn "Đăng ký tài khoản".\n4) Mở hộp thư email lấy mã OTP 6 số.\n5) Nhập mã OTP vào trang kích hoạt và nhấn "Xác nhận".',
        expected: '1. Hệ thống kiểm tra hợp lệ dữ liệu đầu vào, gửi email chứa mã OTP và chuyển sang màn hình nhập OTP.\n2. Nhập đúng mã OTP: Hệ thống thực hiện mã hóa BCrypt mật khẩu, tạo bản ghi Users (RoleID = 4), tạo bản ghi CustomerProfiles.\n3. Tự động đăng nhập phiên làm việc và chuyển hướng về /home.',
        notes: 'Tuân thủ BR-08 (Email là duy nhất), BR-09 (Độ phức tạp mật khẩu), BR-15 (Tạo tài khoản Customer).',
        result: 'Passed',
        evidence: 'RegisterServlet.java; EmailUtil.java; UserDAO.insertUser(); Bảng Users, CustomerProfiles.'
      },
      {
        id: 'TC_AUTH_05',
        desc: 'Đăng ký thất bại khi nhập Email trùng lặp hoặc Mật khẩu không thỏa mãn độ phức tạp',
        precondition: 'Hệ thống đã có tài khoản với email "customer1@acrs.com".',
        steps: '1) Mở trang /register.\n2) Nhập Email "customer1@acrs.com" hoặc nhập Mật khẩu đơn giản "123456" (dưới 8 ký tự, không có chữ hoa/ký tự đặc biệt).\n3) Nhấn nút "Đăng ký tài khoản".',
        expected: '1. Hệ thống chặn thao tác gửi dữ liệu hoặc xử lý backend từ chối.\n2. Hiển thị thông báo lỗi cụ thể: "Email này đã được sử dụng trên hệ thống" hoặc "Mật khẩu phải chứa tối thiểu 8 ký tự gồm chữ hoa, chữ thường, số và ký tự đặc biệt".\n3. Giữ nguyên các thông tin hợp lệ đã nhập, không tạo bất kỳ bản ghi mới nào trong CSDL.',
        notes: 'Kiểm thử xác thực dữ liệu biên (Input Validation) theo BR-08 và BR-09.',
        result: 'Passed',
        evidence: 'RegisterServlet.java; UserDAO.checkEmailExists().'
      },
      {
        id: 'TC_AUTH_06',
        desc: 'Quên mật khẩu & Đặt lại mật khẩu mới qua mã OTP Email (Token hết hạn sau 15 phút)',
        precondition: 'Tài khoản tồn tại trong hệ thống; dịch vụ gửi mail SMTP hoạt động.',
        steps: '1) Truy cập /forgot-password.\n2) Nhập Email đã đăng ký và nhấn "Gửi mã xác thực".\n3) Mở email lấy mã OTP 6 số và nhập vào form xác nhận.\n4) Nhập Mật khẩu mới và Nhập lại mật khẩu mới (khác mật khẩu cũ).\n5) Nhấn "Cập nhật mật khẩu".',
        expected: '1. Gửi mã OTP khôi phục kèm thời hạn hiệu lực 15 phút vào email người dùng.\n2. Kiểm tra mã OTP khớp và chưa hết hạn; kiểm tra 2 lần nhập mật khẩu mới trùng nhau.\n3. Cập nhật mật khẩu băm BCrypt mới vào bảng Users; hiển thị thông báo thành công và chuyển hướng về /login.',
        notes: 'Tuân thủ BR-14 (Token đặt lại mật khẩu hết hạn sau 15 phút), BR-17 (Mật khẩu mới không được trùng mật khẩu cũ).',
        result: 'Passed',
        evidence: 'ForgotPasswordServlet.java; EmailUtil.java; UserDAO.updatePassword(); Bảng Users.'
      },
      {
        id: 'TC_AUTH_07',
        desc: 'Cập nhật hồ sơ cá nhân: Số CCCD 12 chữ số & Tải ảnh 2 mặt GPLX hợp lệ',
        precondition: 'Khách hàng đã đăng nhập tài khoản vào hệ thống.',
        steps: '1) Truy cập mục "Hồ sơ cá nhân" (/customer/profile).\n2) Nhập Số CCCD (đúng 12 chữ số), Ngày cấp, Nơi cấp.\n3) Nhập Số GPLX, Hạng bằng lái (B1/B2/C), Ngày hết hạn bằng lái.\n4) Tải lên ảnh chụp 2 mặt CCCD và 2 mặt GPLX (định dạng JPG/PNG <= 5MB).\n5) Nhấn "Lưu hồ sơ".',
        expected: '1. Hệ thống kiểm tra hợp lệ định dạng số CCCD 12 số và file ảnh tải lên.\n2. Lưu trữ tệp ảnh vào thư mục uploads an toàn.\n3. Cập nhật thành công thông tin vào bảng CustomerProfiles; trạng thái giấy tờ hiển thị "Chờ đối soát tại trạm".',
        notes: 'Tuân thủ BR-16 (Yêu cầu CCCD 12 số hợp lệ), BR-21 (GPLX còn hạn tương ứng hạng xe).',
        result: 'Passed',
        evidence: 'CustomerProfileServlet.java; CustomerProfileDAO.java; FileUploadUtil.java; Bảng CustomerProfiles.'
      },
      {
        id: 'TC_AUTH_08',
        desc: 'Đăng xuất an toàn & Hủy hoàn toàn phiên làm việc trên trình duyệt',
        precondition: 'Người dùng đang trong phiên đăng nhập với bất kỳ vai trò nào.',
        steps: '1) Nhấp vào biểu tượng tài khoản trên thanh Navbar.\n2) Nhấn nút "Đăng xuất" (/logout).\n3) Sau khi chuyển về trang chủ, nhấn nút Back trên trình duyệt.',
        expected: '1. Gọi session.invalidate() hủy bỏ toàn bộ Session trên máy chủ.\n2. Xóa các cookie xác thực và ghi nhớ phiên.\n3. Chuyển hướng người dùng về /home hoặc /login.\n4. Khi nhấn nút Back trên trình duyệt, hệ thống chặn truy cập và yêu cầu đăng nhập lại do bộ lọc Filter kiểm tra phiên.',
        notes: 'Tuân thủ BR-13 (Đăng xuất chấm dứt phiên ngay lập tức cả client và server).',
        result: 'Passed',
        evidence: 'LogoutServlet.java; CharacterEncodingFilter.java.'
      }
    ]
  },
  {
    sectionId: '2. TÌM KIẾM, KHÁM PHÁ & THÔNG TIN XE (VEHICLE DISCOVERY & AVAILABILITY)',
    cases: [
      {
        id: 'TC_DISC_01',
        desc: 'Xem trang chủ, banner giới thiệu, danh sách xe tiêu biểu & mạng lưới trạm nhận xe',
        precondition: 'Khách hàng truy cập hệ thống ở chế độ công khai (chưa đăng nhập hoặc đã đăng nhập).',
        steps: '1) Mở trình duyệt, truy cập địa chỉ trang chủ / hoặc /home.\n2) Cuộn xem Hero banner, thanh tìm kiếm nhanh, các dòng xe tiêu biểu, quy trình 4 bước thuê xe và cam kết dịch vụ.',
        expected: '1. Giao diện trang chủ hiển thị đầy đủ, bố cục chuẩn responsive.\n2. Danh sách xe gợi ý hiển thị ảnh thực tế, tên xe, phân hạng, số chỗ, giá thuê niêm yết theo ngày và số tiền cọc bắt buộc.\n3. Nếu tài khoản đã đăng nhập vai trò Staff/Manager/Admin, hệ thống tự động chuyển hướng về trang làm việc tương ứng.',
        notes: 'Tuân thủ UC01 và BR-01 (Chỉ hiển thị xe trạng thái Available hoặc Reserved, nạp động từ CSDL).',
        result: 'Passed',
        evidence: 'HomeController.java; VehicleDAO.getFeaturedVehicles(); home.jsp.'
      },
      {
        id: 'TC_DISC_02',
        desc: 'Tìm kiếm xe khả dụng theo khung giờ nhận/trả xe & Ràng buộc khoảng đệm bảo dưỡng 2 giờ',
        precondition: 'CSDL có xe được thuê từ 08:00 đến 18:00 ngày D.',
        steps: '1) Tại thanh tìm kiếm, chọn Ngày/Giờ nhận: 18:30 ngày D và Ngày/Giờ trả: 18:30 ngày D+1.\n2) Nhấn nút "Tìm kiếm phương tiện".',
        expected: '1. Hệ thống tự động áp dụng quy tắc khoảng đệm dọn dẹp/kiểm tra kỹ thuật 2 giờ (Buffer Window: 18:00 -> 20:00).\n2. Chiếc xe có hợp đồng kết thúc lúc 18:00 KHÔNG xuất hiện trong kết quả tìm kiếm cho mốc 18:30.\n3. Chỉ các phương tiện hoàn toàn không trùng lịch thuê và không vướng đệm 2 giờ mới được hiển thị.',
        notes: 'Tuân thủ nghiêm ngặt BR-04 (Đặt trước tối thiểu 2 giờ), BR-05 (Bắt buộc đệm 2 giờ sau mỗi lượt thuê) và BR-18.',
        result: 'Passed',
        evidence: 'VehicleSearchController.java; VehicleDAO.searchVehicles(); vehicle-list.jsp.'
      },
      {
        id: 'TC_DISC_03',
        desc: 'Lọc danh mục xe theo đa tiêu chí: Hãng xe, Phân khúc (Sedan/SUV), Số chỗ, Nhiên liệu & Mức giá',
        precondition: 'Hệ thống có nhiều mẫu xe thuộc các hãng Toyota, Mazda, VinFast với mức giá khác nhau.',
        steps: '1) Mở trang danh mục xe /vehicles.\n2) Tích chọn Hãng xe "VinFast", Phân khúc "SUV", Số chỗ "5 chỗ", Nhiên liệu "Điện".\n3) Kéo thanh trượt khoảng giá thuê từ 1.000.000đ đến 1.500.000đ/ngày.\n4) Nhấn "Áp dụng bộ lọc".',
        expected: '1. Hệ thống kết hợp điều kiện lọc: Các thuộc tính khác nhóm kết hợp bằng logic AND; các lựa chọn cùng nhóm kết hợp bằng OR.\n2. Kết quả trả về chính xác dòng xe thỏa mãn (vd: VinFast VF 7 2026).\n3. Hiển thị tổng số lượng kết quả phù hợp trên thanh tiêu đề.',
        notes: 'Tuân thủ UC03 và quy tắc logic lọc đa tiêu chí BR-06.',
        result: 'Passed',
        evidence: 'VehicleSearchController.java; VehicleDAO.searchVehicles(); vehicle-list.jsp.'
      },
      {
        id: 'TC_DISC_04',
        desc: 'Kiểm tra bảo mật danh mục xe: Tuyệt đối chỉ hiển thị xe "Available", ẩn toàn bộ xe "Maintenance" / "Rented"',
        precondition: 'CSDL có xe 30H-999.11 đang có khách thuê (Rented), xe 30K-456.78 đang bảo dưỡng (Maintenance), xe 29A-123.45 sẵn sàng (Available).',
        steps: '1) Truy cập trang /vehicles ở chế độ khách vãng lai hoặc khách hàng.\n2) Quan sát danh sách xe được hiển thị trên giao diện.',
        expected: '1. Chỉ hiển thị duy nhất xe 29A-123.45 với trạng thái "Sẵn sàng" và có nút "Thuê ngay".\n2. Xe 30H-999.11 (Rented) và 30K-456.78 (Maintenance) tuyệt đối không xuất hiện trên danh mục thuê xe.\n3. Truy vấn SQL backend có mệnh đề bắt buộc: WHERE Status = "Available".',
        notes: 'Đã fix hoàn thiện truy vấn lọc cứng trạng thái Available trong VehicleDAO và vehicle-list.jsp.',
        result: 'Passed',
        evidence: 'VehicleSearchController.java; VehicleDAO.java; vehicle-list.jsp.'
      },
      {
        id: 'TC_DISC_05',
        desc: 'Xem chi tiết thông số kỹ thuật, album ảnh xe, giá cọc niêm yết & điều khoản chính sách',
        precondition: 'Người dùng nhấn vào một xe bất kỳ từ danh sách xe khả dụng.',
        steps: '1) Tại trang /vehicles, nhấn nút "Chi tiết" của xe Toyota Camry HEV.\n2) Quan sát các thông số hiển thị: Động cơ Hybrid, Hộp số tự động, Tiêu hao nhiên liệu (4.5L/100km), Tiện nghi an toàn.\n3) Xem bảng biểu phí: Giá thuê 1.200.000đ/ngày, Tiền cọc bắt buộc 5.000.000đ, Giới hạn 300km/ngày, Phí vượt km 3.000đ/km, Phí quá giờ 100.000đ/giờ.',
        expected: '1. Hiển thị trang /vehicle-detail?id=... với toàn bộ dữ liệu chuẩn xác.\n2. Tải đầy đủ album ảnh ngoại thất và nội thất xe từ bảng VehicleImages.\n3. Nút "Thuê ngay" kích hoạt mở form chọn lịch trình thuê xe.',
        notes: 'Tuân thủ UC04, BR-02 (Giá niêm yết 24h) và BR-07 (Hiển thị rõ ràng tiền cọc và chính sách phạt trước khi đặt).',
        result: 'Passed',
        evidence: 'VehicleDetailController.java; VehicleDAO.getVehicleById(); vehicle-detail.jsp.'
      }
    ]
  },
  {
    sectionId: '3. ĐẶT XE, THANH TOÁN & QUẢN LÝ ĐƠN HÀNG (BOOKING JOURNEY & PAYMENT)',
    cases: [
      {
        id: 'TC_BOOK_01',
        desc: 'Khởi tạo đơn đặt xe hợp lệ & Tự động giữ chỗ tạm thời 15 phút (Pending Payment Hold)',
        precondition: 'Khách hàng đã đăng nhập tài khoản; xe đang ở trạng thái Available.',
        steps: '1) Tại trang chi tiết xe, chọn Ngày/Giờ nhận (cách hiện tại >= 2 giờ) và Ngày/Giờ trả (thời lượng >= 24 giờ).\n2) Chọn trạm nhận và trả xe trung tâm.\n3) Tích chọn đồng ý Điều khoản & Chính sách thuê xe.\n4) Nhấn nút "Tiến hành đặt xe".',
        expected: '1. Hệ thống kiểm tra hợp lệ: Thời gian nhận xe >= NOW() + 2 giờ; Thời gian thuê >= 24 giờ.\n2. Tự động tính toán: Tiền thuê = Số ngày * Đơn giá; Tiền cọc = DepositAmount quy định; Tổng thanh toán đợt 1.\n3. Tạo bản ghi đơn hàng mới trong bảng Bookings với trạng thái "Pending", sinh mã đơn (vd: BK-20261111-001).\n4. Chuyển sang màn hình thanh toán /booking-confirmation với bộ đếm ngược giữ xe 15 phút.',
        notes: 'Tuân thủ BR-03 (Thời lượng thuê tối thiểu 24 giờ), BR-04 (Đặt trước tối thiểu 2 giờ) và BR-20 (Giữ xe 15 phút).',
        result: 'Passed',
        evidence: 'BookingConfirmationController.java; BookingDAO.createBooking(); Bảng Bookings.'
      },
      {
        id: 'TC_BOOK_02',
        desc: 'Khởi tạo đơn đặt xe thất bại khi chọn thời gian thuê dưới 24 giờ hoặc trùng lịch xe khác',
        precondition: 'Khách hàng đang ở trang chi tiết xe.',
        steps: '1) Chọn thời gian nhận: 08:00 hôm nay, thời gian trả: 14:00 cùng ngày (thời lượng chỉ 6 giờ, dưới 24 giờ).\n2) Nhấn nút "Tiến hành đặt xe".',
        expected: '1. Hệ thống hiển thị cảnh báo lỗi: "Thời gian thuê xe tối thiểu là 24 giờ (1 ngày) theo quy định".\n2. Không tạo bất kỳ bản ghi nào trong bảng Bookings; giữ nguyên màn hình để khách hàng điều chỉnh lại thời gian.',
        notes: 'Kiểm thử ràng buộc nghiệp vụ BR-03 (Thời lượng tối thiểu 24 giờ).',
        result: 'Passed',
        evidence: 'BookingConfirmationController.java; BookingDAO.java.'
      },
      {
        id: 'TC_BOOK_03',
        desc: 'Thanh toán cọc trực tuyến thành công qua Cổng VNPay Sandbox & Kiểm tra chữ ký HMAC-SHA512',
        precondition: 'Đơn đặt xe ở trạng thái Pending; cổng VNPay Sandbox cấu hình hợp lệ.',
        steps: '1) Tại màn hình thanh toán, chọn phương thức "Cổng VNPay (Thẻ ATM/QR/Visa)".\n2) Nhấn nút "Thanh toán ngay".\n3) Chuyển hướng sang cổng thanh toán VNPay Sandbox.\n4) Nhập thông tin thẻ thử nghiệm NCB và mã OTP SMS 123456.\n5) Nhấn "Xác nhận".',
        expected: '1. VNPay xử lý thành công và điều hướng callback về URL /vnpay-callback.\n2. Hệ thống kiểm tra chữ ký Secure Hash HMAC-SHA512 hợp lệ và số tiền khớp 100% với đơn hàng.\n3. Ghi nhận giao dịch vào bảng PaymentTransactions với trạng thái SUCCESS.\n4. Cập nhật trạng thái đơn Bookings từ "Pending" sang "Confirmed".\n5. Tự động cập nhật trạng thái xe trong bảng Vehicles sang "Reserved".',
        notes: 'Tuân thủ BR-28 (Xác thực chữ ký HMAC-SHA512) và BR-29 (Khớp chính xác số tiền thanh toán).',
        result: 'Passed',
        evidence: 'VNPayPaymentServlet.java; VNPayCallbackServlet.java; VNPayConfig.java; PaymentTransactionDAO.java.'
      },
      {
        id: 'TC_BOOK_04',
        desc: 'Thanh toán cọc qua chuyển khoản VietQR động (Napas 24/7) tự động đối soát webhook',
        precondition: 'Đơn đặt xe ở trạng thái Pending; hệ thống tích hợp API VietQR Napas 24/7.',
        steps: '1) Chọn phương thức "Chuyển khoản VietQR".\n2) Nhấn "Tạo mã QR thanh toán".\n3) Hệ thống hiển thị mã QR kèm Số tài khoản, Ngân hàng, Số tiền chính xác và Cú pháp nội dung chứa mã đơn (vd: ACRS BK-001).\n4) Khách hàng quét mã chuyển tiền hoặc giả lập webhook gửi dữ liệu về endpoint /vietqr-notify.',
        expected: '1. Webhook đối soát kiểm tra đúng mã đơn và số tiền chuyển khoản.\n2. Tự động ghi nhận giao dịch vào PaymentTransactions, cập nhật đơn Bookings thành "Confirmed" và xe thành "Reserved".\n3. Màn hình thanh toán của khách hàng tự động cập nhật "Thanh toán thành công" qua WebSocket/AJAX polling mà không cần tải lại trang.',
        notes: 'Tuân thủ BR-28 và BR-86 (Thu cọc không tiền mặt 100% qua Napas 24/7 VietQR).',
        result: 'Passed',
        evidence: 'VietQrPaymentServlet.java; VietQrNotificationServlet.java; PaymentTransactionDAO.java.'
      },
      {
        id: 'TC_BOOK_05',
        desc: 'Xem danh sách lịch sử đặt xe cá nhân phân theo các tab trạng thái đơn hàng',
        precondition: 'Khách hàng đã đăng nhập, đã phát sinh đơn đặt xe trong quá khứ.',
        steps: '1) Truy cập menu tài khoản, chọn "Lịch sử đặt xe" (/customer/bookings).\n2) Nhấp chuyển đổi giữa các tab: Tất cả, Chờ nhận xe (Confirmed), Đang thuê (In Progress), Hoàn tất (Completed), Đã hủy (Cancelled).',
        expected: '1. Danh sách chỉ hiển thị các đơn hàng của riêng khách hàng đó (không xem được đơn của tài khoản khác).\n2. Mỗi đơn hàng hiển thị đầy đủ: Mã đơn, Hình ảnh & Tên xe, Biển số, Thời gian nhận/trả, Tổng chi phí và Trạng thái đơn hàng kèm nút "Chi tiết".\n3. Sắp xếp đơn hàng mới nhất lên đầu, hỗ trợ phân trang 10 đơn/trang.',
        notes: 'Tuân thủ BR-22 (Chỉ xem đơn của chính mình) và BR-23 (Sắp xếp mới nhất lên đầu, phân trang chuẩn).',
        result: 'Passed',
        evidence: 'CustomerBookingsServlet.java; BookingDAO.getBookingsByCustomerId(); customer-bookings.jsp.'
      },
      {
        id: 'TC_BOOK_06',
        desc: 'Xem chi tiết đơn đặt xe & Xuất Hóa đơn giá trị gia tăng (VAT) điện tử chuẩn in ấn',
        precondition: 'Đơn đặt xe tồn tại hợp lệ và thuộc sở hữu của khách hàng.',
        steps: '1) Tại danh sách đơn đặt xe, nhấn nút "Chi tiết" của một đơn bất kỳ.\n2) Xem các chi tiết: Hợp đồng số, Điều khoản giao nhận, Chi phí thuê, Tiền cọc đã thanh toán, Phụ phí phát sinh.\n3) Nhấn nút "In hóa đơn / Tải PDF" (/invoice?bookingId=...).',
        expected: '1. Hiển thị trang hóa đơn điện tử bóc tách rõ ràng: Tiền thuê trước thuế, Thuế VAT 10%, Tiền cọc, Phụ phí và Mã giao dịch hoàn tiền Napas 24/7.\n2. Trình bày chuẩn in A4 có mã vạch/mã QR hóa đơn, hỗ trợ lệnh in ấn hoặc lưu tệp PDF trực tiếp.',
        notes: 'Tuân thủ BR-87 (Hóa đơn VAT điện tử minh bạch thuế 10% và mã tham chiếu Napas 24/7).',
        result: 'Passed',
        evidence: 'InvoiceServlet.java; BookingDAO.java; invoice.jsp.'
      },
      {
        id: 'TC_BOOK_07',
        desc: 'Khách hàng hủy đơn trước giờ nhận > 48 giờ -> Hoàn trả 100% tiền cọc và giải phóng xe',
        precondition: 'Đơn đặt xe ở trạng thái Confirmed; thời điểm hiện tại cách giờ nhận xe trên 48 giờ.',
        steps: '1) Tại trang chi tiết đơn đặt xe, nhấn nút "Hủy đơn đặt xe" (/booking/cancel).\n2) Chọn lý do hủy đơn (Thay đổi lịch trình cá nhân).\n3) Xác nhận yêu cầu hủy.',
        expected: '1. Hệ thống áp dụng chính sách hủy: Hủy trước > 48 giờ -> Hoàn 100% tiền cọc (0% phí phạt).\n2. Trạng thái đơn Bookings chuyển sang "Cancelled".\n3. Trạng thái xe trong bảng Vehicles lập tức giải phóng từ "Reserved" về lại "Available".\n4. Tạo bản ghi hoàn tiền 100% trong bảng DepositSettlements.',
        notes: 'Tuân thủ nghiêm ngặt quy chế hoàn cọc BR-24 (Hủy > 48 giờ hoàn 100%).',
        result: 'Passed',
        evidence: 'CancelBookingServlet.java; BookingDAO.cancelBooking(); DepositSettlementDAO.java.'
      },
      {
        id: 'TC_BOOK_08',
        desc: 'Khách hàng hủy đơn trong khoảng 24 - 48 giờ trước giờ nhận -> Phạt 30% tiền cọc, hoàn trả 70%',
        precondition: 'Đơn đặt xe ở trạng thái Confirmed; thời điểm hiện tại cách giờ nhận xe từ 24 đến 48 giờ.',
        steps: '1) Khách hàng mở trang chi tiết đơn, nhấn nút "Hủy đơn đặt xe".\n2) Màn hình hiển thị cảnh báo: "Bạn hủy trong khoảng 24-48 giờ trước giờ nhận, phí phạt hủy cọc là 30%. Số tiền cọc hoàn lại là 70%".\n3) Khách hàng bấm "Đồng ý hủy đơn".',
        expected: '1. Đơn Bookings chuyển sang trạng thái "Cancelled".\n2. Phương tiện được giải phóng về trạng thái "Available".\n3. Tạo bản ghi DepositSettlements: Khấu trừ 30% tiền cọc nộp vào doanh thu phạt cọc, hoàn trả 70% số tiền còn lại cho khách hàng.',
        notes: 'Tuân thủ quy chế hoàn cọc BR-25 (Hủy từ 24 - 48 giờ hoàn 70%, phạt 30%).',
        result: 'Passed',
        evidence: 'CancelBookingServlet.java; BookingDAO.cancelBooking(); DepositSettlementDAO.java.'
      },
      {
        id: 'TC_BOOK_09',
        desc: 'Khách hàng hủy đơn sát giờ (< 24 giờ trước nhận) -> Tịch thu 100% tiền cọc (Hoàn 0%)',
        precondition: 'Đơn đặt xe ở trạng thái Confirmed; thời điểm hiện tại cách giờ nhận xe dưới 24 giờ.',
        steps: '1) Khách hàng bấm "Hủy đơn đặt xe".\n2) Màn hình hiển thị cảnh báo: "Bạn hủy đơn dưới 24 giờ trước giờ nhận xe. Theo quy chế BR-26, bạn sẽ không được hoàn lại tiền cọc (Phạt 100% cọc)".\n3) Khách hàng bấm "Xác nhận hủy".',
        expected: '1. Đơn Bookings chuyển sang trạng thái "Cancelled".\n2. Phương tiện được giải phóng về "Available" để khách khác có thể đặt thuê ngay.\n3. Bản ghi DepositSettlements ghi nhận số tiền hoàn = 0đ, toàn bộ tiền cọc chuyển vào tài khoản phạt hủy cọc.',
        notes: 'Tuân thủ quy chế phạt cọc BR-26 (Hủy < 24 giờ phạt 100% cọc).',
        result: 'Passed',
        evidence: 'CancelBookingServlet.java; BookingDAO.cancelBooking(); DepositSettlementDAO.java.'
      },
      {
        id: 'TC_BOOK_10',
        desc: 'Chặn không cho phép hủy đơn khi đơn đã chuyển sang trạng thái "InProgress" (Đang thuê)',
        precondition: 'Đơn đặt xe đã hoàn tất thủ tục bàn giao xe và đang trong quá trình thuê (BookingStatus = "InProgress").',
        steps: '1) Khách hàng truy cập trang chi tiết đơn đang thuê.\n2) Kiểm tra giao diện và thử gửi request POST trực tiếp đến /booking/cancel.',
        expected: '1. Trên giao diện người dùng: Không có nút "Hủy đơn đặt xe".\n2. Khi gửi request trực tiếp qua Postman/curl: Backend kiểm tra trạng thái đơn, từ chối xử lý và trả về lỗi 400 Bad Request kèm thông báo "Không thể hủy đơn đặt xe đã bàn giao".',
        notes: 'Tuân thủ BR-24 (Chỉ được hủy trước khi nhận bàn giao phương tiện).',
        result: 'Passed',
        evidence: 'CancelBookingServlet.java; BookingDAO.java.'
      }
    ]
  },
  {
    sectionId: '4. TÁC NGHIỆP TRẠM XE - ĐỐI SOÁT & BÀN GIAO XE (STAFF VERIFICATION & HANDOVER)',
    cases: [
      {
        id: 'TC_HO_01',
        desc: 'Xem Bảng điều khiển tác nghiệp Trạm xe theo ca trực & Cảnh báo khách trễ hạn nhận xe',
        precondition: 'Nhân viên trạm (RoleID = 3) đã đăng nhập hệ thống.',
        steps: '1) Nhân viên truy cập /staff/station-dashboard.\n2) Xem các khối dữ liệu: Danh sách xe cần giao trong ca, Danh sách xe dự kiến thu hồi, Tình trạng bãi đỗ (Sẵn sàng, Bảo dưỡng).\n3) Kiểm tra danh sách cảnh báo khách trễ giờ nhận xe (No-show alerts).',
        expected: '1. Tải chính xác dữ liệu của trạm xe mà nhân viên đang trực ca.\n2. Danh sách xe cần giao hiển thị đúng mã đơn, tên khách hàng, số điện thoại, tên xe, biển số, mốc giờ nhận và trạng thái cọc.',
        notes: 'Tuân thủ UC64 và BR-32 (Cập nhật trạng thái tác nghiệp thời gian thực).',
        result: 'Passed',
        evidence: 'StaffStationDashboardServlet.java; StaffStationDashboardDAO.java; staff-station-dashboard.jsp.'
      },
      {
        id: 'TC_HO_02',
        desc: 'Tra cứu mã đơn đặt xe nhanh tại quầy theo Booking ID, Số điện thoại hoặc Biển số xe',
        precondition: 'Khách hàng có mặt tại trạm đọc mã đơn (vd: BK-TEST-GIAOXE) hoặc SĐT.',
        steps: '1) Nhân viên mở trang /staff/booking-search.\n2) Nhập chuỗi tìm kiếm vào ô tra cứu và nhấn Enter hoặc nút "Tìm kiếm".',
        expected: '1. Hệ thống tìm kiếm theo mệnh đề OR (BookingCode = ? OR Phone LIKE ? OR LicensePlate = ?).\n2. Trả về đúng thông tin đơn hàng khớp tiêu chí, hiển thị nút thao tác: "Đối soát hồ sơ", "Kiểm tra trước giao", "Bàn giao xe".',
        notes: 'Tuân thủ UC23 và BR-33 (Tra cứu đơn đặt xe trong phạm vi trạm làm việc).',
        result: 'Passed',
        evidence: 'BookingSearchServlet.java; BookingSearchDAO.java; booking-search.jsp.'
      },
      {
        id: 'TC_HO_03',
        desc: 'Kiểm tra đối soát trực tiếp bản gốc CCCD và GPLX hợp lệ của khách hàng tại trạm',
        precondition: 'Khách hàng xuất trình bản gốc CCCD và GPLX tại quầy trạm xe.',
        steps: '1) Nhân viên mở giao diện /staff/customer-verification?bookingId=...\n2) Đối chiếu ảnh chụp giấy tờ khách đã tải lên với giấy tờ gốc xuất trình thực tế.\n3) Kiểm tra: Đúng người nhận xe, GPLX đúng hạng xe (B1/B2), còn hạn > 30 ngày, CCCD trùng khớp 12 số.\n4) Đánh dấu xác nhận "Hồ sơ hợp lệ - Đạt" và nhấn "Phê duyệt đối soát".',
        expected: '1. Cập nhật trạng thái xác minh trong CustomerProfiles thành "VERIFIED".\n2. Ghi nhận mã nhân viên thực hiện (VerifiedByStaffId) và mốc thời gian đối soát.\n3. Mở khóa bước tiếp theo cho phép tiến hành kiểm tra xe tiền bàn giao.',
        notes: 'Tuân thủ nghiêm ngặt quy trình an toàn pháp lý BR-35 (Xác thực trực tiếp bản gốc CCCD và GPLX).',
        result: 'Passed',
        evidence: 'CustomerVerificationServlet.java; CustomerProfileDAO.java; customer-verification.jsp.'
      },
      {
        id: 'TC_HO_04',
        desc: 'Từ chối bàn giao xe do khách hàng chưa đủ 21 tuổi hoặc GPLX hết hạn / không đúng hạng bằng',
        precondition: 'Khách hàng xuất trình GPLX đã hết hạn hoặc GPLX hạng A1 (xe máy) khi thuê xe ô tô.',
        steps: '1) Tại màn hình đối soát hồ sơ, nhân viên phát hiện bằng lái không hợp lệ.\n2) Chọn kết quả: "Từ chối hồ sơ".\n3) Nhập lý do từ chối: "GPLX của khách hàng đã hết hạn sử dụng, không đủ điều kiện điều khiển ô tô tham gia giao thông theo BR-21".\n4) Nhấn "Xác nhận từ chối".',
        expected: '1. Hồ sơ khách hàng chuyển trạng thái "REJECTED".\n2. Hệ thống khóa chức năng bàn giao phương tiện đối với đơn hàng này.\n3. Gửi thông báo đến khách hàng và Quản lý trạm để tiến hành xử lý hủy đơn hoặc đổi người lái chính.',
        notes: 'Tuân thủ BR-21 (Người lái xe phải từ 21 tuổi trở lên và có GPLX còn hạn đúng hạng xe) và BR-35.',
        result: 'Passed',
        evidence: 'CustomerVerificationServlet.java; CustomerProfileDAO.java.'
      },
      {
        id: 'TC_HO_05',
        desc: 'Kiểm tra điều kiện thanh toán đủ tiền thuê xe và tiền cọc trước khi kích hoạt bàn giao',
        precondition: 'Đơn hàng có tình trạng cọc "Chưa đủ cọc / tiền" (thiếu tiền cọc tại trạm).',
        steps: '1) Nhân viên mở màn hình bàn giao xe đối với đơn hàng chưa thanh toán đủ tiền cọc.\n2) Quan sát thông báo trạng thái và thử nhấn nút "Tiến hành bàn giao".',
        expected: '1. Giao diện hiển thị cảnh báo màu vàng: "Chưa đủ cọc/tiền".\n2. Nút bàn giao xe bị vô hiệu hóa; hệ thống hiển thị mã VietQR động để nhân viên hướng dẫn khách nộp đủ cọc qua Napas 24/7.\n3. Chỉ khi tổng thanh toán cọc và tiền thuê khớp 100%, hệ thống mới mở nút cho phép bàn giao chìa khóa.',
        notes: 'Tuân thủ BR-36 (Chặn bàn giao nếu chưa thu đủ 100% tiền thuê và tiền cọc bắt buộc).',
        result: 'Passed',
        evidence: 'VehicleHandoverServlet.java; PaymentTransactionDAO.java.'
      },
      {
        id: 'TC_HO_06',
        desc: 'Lập biên bản kiểm tra kỹ thuật tiền bàn giao (Pre-handover): Ghi nhận ODO, nhiên liệu/pin >= 10%',
        precondition: 'Hồ sơ khách đã đạt; xe ở trạng thái Available hoặc Reserved.',
        steps: '1) Nhân viên mở /staff/pre-handover-inspection?bookingId=...\n2) Nhập số ODO thực tế trên đồng hồ taplo (phải >= ODO lưu trong hệ thống).\n3) Nhập mức nhiên liệu / pin hiện tại (chọn 100%, 75%, 50%, 25% hoặc nhập số >= 10%).\n4) Tích chọn danh mục checklist: Đèn pha/cos, Còi, Gạt mưa, Điều hòa lạnh sâu, Lốp xe đủ áp suất, Lốp dự phòng & Con đội cứu hộ.\n5) Ghi chú các vết xước dăm cũ có sẵn trên thân xe (nếu có).\n6) Nhấn "Lưu biên bản kiểm tra trước giao".',
        expected: '1. Tạo bản ghi mới trong bảng InspectionReports với InspectionType = "PRE_HANDOVER".\n2. Ghi nhận đầy đủ thông tin nhân viên kiểm tra, chỉ số ODO ban đầu và mức nhiên liệu.\n3. Dữ liệu biên bản được lưu trữ làm cơ sở duy nhất để so sánh đối chiếu khi khách trả xe.',
        notes: 'Tuân thủ BR-37, BR-38 và BR-79 (Mức nhiên liệu hoặc pin khi giao phải đạt tối thiểu 10%).',
        result: 'Passed',
        evidence: 'PreHandoverInspectionServlet.java; PreHandoverInspectionDAO.java; InspectionReportDAO.java.'
      },
      {
        id: 'TC_HO_07',
        desc: 'Bắt buộc chụp và lưu trữ đủ 7 ảnh bằng chứng: CCCD, GPLX, 4 góc ngoại quan và nội thất xe',
        precondition: 'Nhân viên đang ở bước kiểm tra tiền bàn giao.',
        steps: '1) Tại giao diện tải ảnh, nhân viên tải lên đủ 7 ảnh: Mặt trước CCCD, GPLX, Góc trước đầu xe, Góc sau đuôi xe, Sườn bên lái, Sườn bên phụ và Toàn cảnh khoang lái nội thất.\n2) Nhấn nút "Lưu và tiếp tục".',
        expected: '1. Hệ thống kiểm tra hợp lệ: Đủ 7 ảnh, định dạng JPEG/PNG, mỗi ảnh dung lượng <= 5MB.\n2. Lưu trữ toàn bộ 7 ảnh vào bảng InspectionImages và RentalContractEvidences gắn liền với mã biên bản kiểm tra.\n3. Nếu thiếu dù chỉ 1 ảnh, hệ thống hiển thị thông báo lỗi yêu cầu chụp bổ sung ảnh còn thiếu.',
        notes: 'Tuân thủ nghiêm ngặt quy định hồ sơ pháp lý BR-39 và BR-42 (Bắt buộc đủ 7 ảnh chứng cứ bàn giao).',
        result: 'Passed',
        evidence: 'PreHandoverInspectionServlet.java; FileUploadUtil.java; InspectionImageDAO.java.'
      },
      {
        id: 'TC_HO_08',
        desc: 'Bàn giao xe thành công: Ký số hợp đồng điện tử Canvas, kích hoạt đơn sang "InProgress", xe sang "Rented"',
        precondition: 'Đã hoàn tất biên bản kiểm tra và thu đủ tiền cọc.',
        steps: '1) Nhân viên mở trang /staff/handover?bookingId=...\n2) Màn hình hiển thị bản tóm tắt hợp đồng thuê xe điện tử.\n3) Khách hàng ký chữ ký điện tử trực tiếp trên màn hình cảm ứng (Canvas).\n4) Nhân viên ký chữ ký điện tử xác nhận giao chìa khóa và giấy tờ xe.\n5) Nhấn "Hoàn tất bàn giao xe".',
        expected: '1. Chuyển đổi chữ ký Canvas dạng base64 thành file ảnh lưu vào bảng RentalContractEvidences.\n2. Cập nhật Bookings.BookingStatus từ "Confirmed" sang "In Progress", ghi nhận ActualPickupDateTime = NOW().\n3. Cập nhật Vehicles.Status từ "Reserved" sang "Rented", cập nhật Odometer và FuelLevel mới nhất.\n4. Thực hiện toàn bộ các thao tác trên trong một Database Transaction duy nhất để đảm bảo tính toàn vẹn dữ liệu.',
        notes: 'Tuân thủ BR-40 và BR-41 (Bàn giao xe trong một Transaction duy nhất; kích hoạt trạng thái Rented).',
        result: 'Passed',
        evidence: 'VehicleHandoverServlet.java; HandoverEvidenceDAO.java; SignatureImage.java; Bảng Bookings, Vehicles.'
      },
      {
        id: 'TC_HO_09',
        desc: 'Xử lý đổi xe thay thế (Vehicle Swap) khi xe chính phát sinh sự cố kỹ thuật đột xuất trước giờ giao',
        precondition: 'Xe được phân công cho đơn đặt xe bị phát hiện lỗi điều hòa hoặc thủng lốp trong khâu kiểm tra bàn giao.',
        steps: '1) Tại giao diện bàn giao, nhân viên nhấn nút "Đổi phương tiện khác" (/staff/vehicle-swap).\n2) Chọn lý do đổi xe: "Hệ thống điều hòa không mát, xe chưa đạt tiêu chuẩn bàn giao".\n3) Hệ thống hiển thị danh sách các xe cùng phân khúc hoặc nâng hạng đang Available tại trạm.\n4) Chọn xe thay thế và nhấn "Xác nhận đổi xe".',
        expected: '1. Xe cũ gặp sự cố tự động chuyển sang trạng thái "Maintenance" và tạo phiếu bảo dưỡng.\n2. Đơn đặt xe được cập nhật sang mã xe mới (VehicleID mới), không làm thay đổi giá thuê của khách hàng.\n3. Xe mới thay thế chuyển trạng thái sang "Reserved".\n4. Ghi nhận nhật ký đổi xe vào bảng VehicleSwapLogs phục vụ kiểm toán nội bộ.',
        notes: 'Tuân thủ UC46 và BR-64 (Đổi xe an toàn không vi phạm xung đột trạng thái).',
        result: 'Passed',
        evidence: 'VehicleSwapServlet.java; VehicleSwapDAO.java; Bảng Vehicles, Bookings, VehicleSwapLogs.'
      },
      {
        id: 'TC_HO_10',
        desc: 'Tự động hủy đơn và giải phóng xe về "Available" khi khách hàng vắng mặt quá hạn (No-Show Auto-Cancel)',
        precondition: 'Đơn đặt xe đã quá hạn nhận xe mà khách không đến (ReturnDateTime < NOW() và PickupDateTime <= NOW()), khách hàng không liên lạc được.',
        steps: '1) Hệ thống chạy tác vụ tự động quét định kỳ hoặc nhân viên kích hoạt quét đơn quá hạn tại /staff/station-dashboard.\n2) Hệ thống phát hiện các đơn đặt xe đã quá mốc thời gian kết thúc hợp đồng mà trạng thái vẫn là Confirmed/Pending.',
        expected: '1. Trạng thái đơn Bookings tự động chuyển sang "Cancelled" (Lý do: Khách hàng không đến nhận xe quá hạn quy định).\n2. Phương tiện gắn với đơn được tự động giải phóng từ "Reserved" về lại "Available" (Sẵn sàng cho thuê).\n3. Xe xuất hiện trở lại ngay lập tức trên trang danh mục tìm kiếm /vehicles để khách hàng mới có thể đặt thuê.\n4. Toàn bộ tiền cọc được giữ lại xử lý theo điều khoản vi phạm giữ xe.',
        notes: 'Đã hoàn thiện logic tự động giải phóng xe và cập nhật trạng thái chuẩn xác trong database.',
        result: 'Passed',
        evidence: 'StaffStationDashboardServlet.java; BookingDAO.java; VehicleDAO.java.'
      }
    ]
  },
  {
    sectionId: '5. THU HỒI XE, ĐÁNH GIÁ HƯ HẠI & QUYẾT TOÁN CỌC (VEHICLE RETURN & SETTLEMENT)',
    cases: [
      {
        id: 'TC_RET_01',
        desc: 'Tra cứu hợp đồng đang thuê (InProgress) khi khách hàng mang xe về trạm hoàn tất trả xe',
        precondition: 'Khách hàng điều khiển xe thuê về trạm xe trung tâm để trả xe.',
        steps: '1) Nhân viên mở mục "Tiếp nhận trả xe" (/staff/return-inspection).\n2) Nhập Biển số xe hoặc Mã hợp đồng/Mã booking.\n3) Nhấn "Tra cứu hợp đồng".',
        expected: '1. Hệ thống chỉ tìm kiếm và trả về các hợp đồng đang có trạng thái "In Progress" hoặc "Overdue".\n2. Hiển thị thông tin: Họ tên khách hàng, Dòng xe, Biển số, Mốc giờ nhận xe, Số ODO lúc giao, Mức nhiên liệu lúc giao và Tiền cọc đang giữ.',
        notes: 'Tuân thủ BR-43 (Chỉ tra cứu hợp đồng Active/InProgress khi làm thủ tục trả xe).',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; BookingDAO.java; return-inspection.jsp.'
      },
      {
        id: 'TC_RET_02',
        desc: 'Tiếp nhận xe trả đúng hạn: Ghi nhận ODO trả xe, tính cự ly di chuyển KmDriven = ReturnODO - HandoverODO',
        precondition: 'Xe được trả đúng giờ hợp đồng, không phát sinh trễ hạn.',
        steps: '1) Nhân viên mở biên bản kiểm tra thu hồi xe.\n2) Nhập số ODO thực tế trên đồng hồ taplo khi trả (vd: HandoverODO = 15.000km, ReturnODO = 15.450km).\n3) Nhấn tính toán cự ly.',
        expected: '1. Hệ thống tự động tính quãng đường đã di chuyển: KmDriven = 15.450 - 15.000 = 450 km.\n2. So sánh với giới hạn quy định (vd: 300km/ngày * 2 ngày = 600km): Không vượt quá giới hạn -> Phí vượt km = 0đ.\n3. Ghi nhận mốc thời gian trả xe thực tế ActualReturnDateTime = NOW().',
        notes: 'Tuân thủ BR-44 (Ghi nhận mốc thời gian thực tế trả xe) và BR-84 (Tính toán cự ly di chuyển).',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; InspectionDAO.java; InspectionReports.'
      },
      {
        id: 'TC_RET_03',
        desc: 'Xử lý trả xe trễ hạn (Late Return): Ân hạn 60 phút, trễ 1-5 giờ tính phí theo giờ, > 5 giờ tính trọn 1 ngày thuê',
        precondition: 'Hợp đồng quy định trả lúc 10:00 sáng; khách hàng mang xe về trạm lúc 13:30 chiều (trễ 3 giờ 30 phút).',
        steps: '1) Nhân viên nhập giờ trả xe thực tế 13:30.\n2) Hệ thống tự động so sánh với giờ hợp đồng 10:00 và áp dụng biểu phí phạt trễ giờ.',
        expected: '1. Hệ thống trừ thời gian ân hạn 60 phút: Thời gian trễ tính phí là 2 giờ 30 phút (làm tròn thành 3 giờ).\n2. Thời gian trễ nằm trong khoảng 1 - 5 giờ: Áp dụng đơn giá phạt trễ theo giờ (vd: 3 giờ * 100.000đ/giờ = 300.000đ).\n3. Tự động ghi nhận một khoản phụ phí vào bảng ExtraCharges với loại "LATE_RETURN".\n4. (Trường hợp trễ > 5 giờ: Tự động tính phạt trọn vẹn 1 ngày tiền thuê xe 24 giờ).',
        notes: 'Tuân thủ nghiêm ngặt quy tắc phạt trễ hạn BR-46 và BR-47.',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; ExtraChargeDAO.java; PricingRules.java.'
      },
      {
        id: 'TC_RET_04',
        desc: 'Thu phụ phí bù nhiên liệu/pin khi mức nhiên liệu lúc trả thấp hơn lúc bàn giao ban đầu',
        precondition: 'Lúc bàn giao xe xăng đầy 100%; khi khách trả xe kim xăng chỉ còn 50%.',
        steps: '1) Nhân viên nhập mức nhiên liệu khi trả là 50%.\n2) Hệ thống so sánh với mức nhiên liệu lúc giao (100%).',
        expected: '1. Phát hiện độ chênh lệch thiếu hụt: 100% - 50% = 50% dung tích bình xăng (vd: bình 50L -> thiếu 25L).\n2. Nhân với đơn giá xăng dầu hiện hành: 25L * 24.000đ/L = 600.000đ + Phí dịch vụ tiếp nhiên liệu 50.000đ = 650.000đ.\n3. Tự động tạo bản ghi ExtraCharges với loại "FUEL_SHORTAGE" trị giá 650.000đ.',
        notes: 'Tuân thủ BR-79 và BR-84 (Khấu trừ phụ phí hao hụt nhiên liệu/pin so với biên bản bàn giao ban đầu).',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; ExtraChargeDAO.java.'
      },
      {
        id: 'TC_RET_05',
        desc: 'Phát hiện trầy xước/hư hỏng mới so với ảnh 4 góc bàn giao ban đầu -> Lập biên bản sự cố hư hại',
        precondition: 'Xe bị trầy xước sâu cản trước bên phụ phát sinh trong quá trình thuê.',
        steps: '1) Nhân viên mở giao diện đối chiếu ảnh 4 góc xe lúc bàn giao với hiện trạng thực tế.\n2) Phát hiện vết xước mới chưa từng có trên ảnh giao ban đầu.\n3) Chụp ảnh chi tiết vết trầy xước và tải lên hệ thống.\n4) Đánh dấu tình trạng xe "Damaged" và chọn chuyển sang mục "Xử lý sự cố hư hại".',
        expected: '1. Tạo biên bản kiểm tra trả xe InspectionReports với VehicleCondition = "Damaged".\n2. Tự động tạo một hồ sơ bồi thường mới trong bảng IncidentDamageCases với trạng thái "PENDING".\n3. Trạng thái xe sau khi nhận bàn giao được chuyển sang "Maintenance" thay vì Available.\n4. Hồ sơ được gửi lên màn hình Quản lý trạm để phê duyệt định mức sửa chữa.',
        notes: 'Tuân thủ BR-45 (Chỉ quy trách nhiệm đối với các hư hỏng mới phát sinh) và BR-48, BR-50.',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; IncidentDamageDAO.java; InspectionReportDAO.java.'
      },
      {
        id: 'TC_RET_06',
        desc: 'Quyết toán trả cọc trực tiếp khi xe nguyên vẹn, không phát sinh phụ phí -> Hoàn 100% cọc qua Napas 24/7',
        precondition: 'Xe được trả đúng hạn, đủ xăng, ngoại quan sạch đẹp nguyên vẹn; tiền cọc ban đầu là 5.000.000đ.',
        steps: '1) Nhân viên nhấn nút "Quyết toán hoàn cọc" trên biên bản thu hồi xe.\n2) Hệ thống tính toán: Tiền cọc gốc 5.000.000đ - Phụ phí 0đ = Tiền hoàn trả 5.000.000đ.\n3) Nhân viên xác nhận thông tin tài khoản ngân hàng của khách (đã lưu từ khâu giao xe) và nhấn "Thực hiện hoàn cọc Napas 24/7".',
        expected: '1. Hệ thống gọi FintechPayoutService thực hiện lệnh hoàn cọc 100% qua Napas 24/7.\n2. Tạo bản ghi DepositSettlements với trạng thái "SETTLED", lưu mã giao dịch ngân hàng RefundTransactionRef.\n3. Trạng thái đơn Bookings chuyển sang "Completed".\n4. Trạng thái xe chuyển từ "Rented" sang "Available" (Sẵn sàng cho thuê lượt tiếp theo).',
        notes: 'Tuân thủ BR-52, BR-53 và BR-86 (Hoàn cọc không tiền mặt 100% ngay khi kết thúc kiểm tra xe).',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; DepositSettlementDAO.java; FintechPayoutService.java.'
      },
      {
        id: 'TC_RET_07',
        desc: 'Khách hàng phát sinh chi phí phụ thu vượt quá tiền cọc -> Thu tiền bù chênh lệch bằng mã động VietQR',
        precondition: 'Tiền cọc giữ là 5.000.000đ; Tổng chi phí phát sinh (trễ 1 ngày + hư hỏng cản trước) là 7.000.000đ (Âm 2.000.000đ).',
        steps: '1) Tại màn hình quyết toán, hệ thống tính toán: Tiền hoàn cọc = 5.000.000đ - 7.000.000đ = -2.000.000đ.\n2) Hệ thống tự động sinh mã VietQR động thụ hưởng số tiền 2.000.000đ.\n3) Khách hàng quét mã VietQR tại quầy để thanh toán số tiền chênh lệch thiếu hụt.\n4) Hệ thống nhận tín hiệu webhook thanh toán thành công.',
        expected: '1. Ghi nhận giao dịch thanh toán bù phát sinh vào PaymentTransactions.\n2. Cập nhật DepositSettlements với trạng thái đã thu đủ phụ phí Extra_Pay.\n3. Mở khóa cho phép nhân viên bấm đóng hợp đồng hoàn tất.',
        notes: 'Tuân thủ BR-86 (Thu phụ phí bù thâm hụt cọc 100% bằng VietQR động Napas 24/7).',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; VietQrPaymentServlet.java; DepositSettlementDAO.java.'
      },
      {
        id: 'TC_RET_08',
        desc: 'Đóng hợp đồng thuê xe (Contract Closure) & Lưu trữ hồ sơ snapshot bất biến phục vụ kiểm toán pháp lý',
        precondition: 'Đã hoàn tất kiểm tra xe, thu hồi chìa khóa và xử lý xong toàn bộ nghĩa vụ tài chính.',
        steps: '1) Nhân viên hoặc Quản lý nhấn nút "Đóng và Lưu trữ hợp đồng" (/staff/complete-contract?bookingId=...).',
        expected: '1. Trạng thái đơn Bookings chuyển vĩnh viễn sang "Completed".\n2. Tạo bản ghi snapshot lưu trữ bất biến (Immutable Audit Snapshot) trong bảng RentalContractEvidences bao gồm: ODO giao/nhận, Mức xăng giao/nhận, Cự ly di chuyển, 7 ảnh bàn giao, ảnh trả xe, chữ ký điện tử của hai bên và bảng kê chi phí.\n3. Khóa toàn bộ các trường dữ liệu của hợp đồng, tuyệt đối không ai có thể chỉnh sửa lịch sử hợp đồng sau khi đã đóng.',
        notes: 'Tuân thủ nghiêm ngặt quy định lưu trữ kiểm toán pháp lý BR-54 và BR-83.',
        result: 'Passed',
        evidence: 'CompleteContractServlet.java; BookingDAO.java; RentalContractEvidences.'
      }
    ]
  },
  {
    sectionId: '6. QUẢN LÝ BÃI XE, SỰ CỐ BẤT THƯỜNG & BẢO DƯỠNG (LOT CARE & MAINTENANCE)',
    cases: [
      {
        id: 'TC_LOT_01',
        desc: 'Nhân viên ca đêm kiểm tra 4 điểm kỹ thuật xe lưu bãi (Ắc quy 12V, Áp suất 4 lốp, ODO/xăng, Vệ sinh)',
        precondition: 'Nhân viên trạm trực ca 3 (Ca đêm: 22:00 - 06:00); các xe đang đỗ lưu bãi tại trạm.',
        steps: '1) Nhân viên truy cập /staff/lot-inspections.\n2) Chọn xe lưu bãi cần kiểm tra định kỳ.\n3) Thực hiện đo và nhập kết quả 4 điểm: Điện áp bình 12V (>= 12.4V), Áp suất 4 lốp (đủ 2.2 - 2.5 bar), Mức xăng/pin (>= 10%), Tình trạng vệ sinh nội/ngoại thất.\n4) Chụp ảnh đồng hồ taplo và nhấn "Lưu phiếu kiểm tra bãi".',
        expected: '1. Tạo bản ghi kiểm tra mới trong bảng DailyLotInspections với trạng thái "OK".\n2. Ghi nhận mã nhân viên ca trực và mốc thời gian kiểm tra bãi.\n3. Cập nhật nhật ký kỹ thuật của xe, xe tiếp tục duy trì trạng thái Available sẵn sàng cho thuê.',
        notes: 'Tuân thủ quy chế kiểm tra an toàn phương tiện lưu bãi BR-82 và BR-86.',
        result: 'Passed',
        evidence: 'StaffLotInspectionServlet.java; DailyLotInspectionDAO.java; DailyLotInspections.'
      },
      {
        id: 'TC_LOT_02',
        desc: 'Phát hiện sự cố bất thường (Chết ắc quy 12V) của xe "Available" tại bãi -> Gửi báo cáo khẩn cấp khóa xe',
        precondition: 'Xe đang nằm tại bãi với trạng thái Available; nhân viên tuần tra phát hiện xe không đề nổ được do chết bình ắc quy.',
        steps: '1) Nhân viên mở trang /staff/lot-inspections, nhấn nút "Báo Cáo Sự Cố Bất Thường Cho Xe".\n2) Tại modal popup, chọn xe bị sự cố trong danh sách dropdown (chọn từ danh sách tất cả xe Available tại trạm).\n3) Chọn phân loại sự cố: "Ắc quy / Điện: Chết bình 12V, tụt áp không đề nổ được".\n4) Chọn mức độ xử lý: "Khẩn cấp - Khóa xe (Chuyển sang Maintenance, khóa khách thuê để xưởng bảo dưỡng)".\n5) Nhập mô tả hư hại và tải ảnh chụp đồng hồ báo lỗi taplo.\n6) Nhấn nút "Gửi Báo Cáo Sự Cố".',
        expected: '1. Ghi nhận bản ghi kiểm tra vào bảng DailyLotInspections với trạng thái "ANOMALY_RECORDED".\n2. Trạng thái xe trong bảng Vehicles lập tức chuyển từ "Available" sang "Maintenance".\n3. Hệ thống tự động tạo một phiếu công tác mới trong bảng VehicleMaintenances với loại bảo dưỡng "Thay bình ắc quy 12V".\n4. Xe lập tức biến mất khỏi danh mục tìm kiếm công khai /vehicles để không cho khách thuê.',
        notes: 'Đã fix dropdown modal hiển thị toàn bộ xe Available và tự động cập nhật MaintenanceType theo đúng sự cố.',
        result: 'Passed',
        evidence: 'StaffLotInspectionServlet.java; DailyLotInspectionDAO.java; Bảng DailyLotInspections, VehicleMaintenances, Vehicles.'
      },
      {
        id: 'TC_LOT_03',
        desc: 'Kiểm tra bảo vệ an toàn: Xe chuyển sang "Maintenance" lập tức bị chặn đặt lịch và ẩn khỏi trang tìm kiếm',
        precondition: 'Xe vừa được báo cáo sự cố và chuyển trạng thái sang Maintenance.',
        steps: '1) Mở trình duyệt ẩn danh đóng vai khách hàng truy cập trang /vehicles.\n2) Tìm kiếm dòng xe vừa bị báo sự cố.\n3) Thử gửi request đặt xe trực tiếp với ID của xe đó.',
        expected: '1. Xe hoàn toàn không hiển thị trong danh mục tìm kiếm.\n2. Nếu truy cập trực tiếp bằng ID, hệ thống hiển thị thông báo "Phương tiện hiện đang trong kỳ bảo dưỡng kỹ thuật, vui lòng chọn xe khác".\n3. Ngăn chặn tuyệt đối việc khách hàng đặt phải xe đang gặp sự cố hỏng hóc.',
        notes: 'Tuân thủ BR-01 (Chỉ xe Available hoặc Reserved mới được hiển thị) và quy tắc an toàn vận hành.',
        result: 'Passed',
        evidence: 'VehicleSearchController.java; VehicleDetailController.java; VehicleDAO.java.'
      },
      {
        id: 'TC_LOT_04',
        desc: 'Cảnh báo tự động xe chạm mốc bảo dưỡng định kỳ 10.000km (Milestone = N * 10,000 km) trên Dashboard',
        precondition: 'Xe hoàn tất chuyến đi trả về có ODO đạt 19.200km (cách mốc 20.000km dưới 1.000km) hoặc vượt 20.000km.',
        steps: '1) Nhân viên hoặc Quản lý truy cập Dashboard hoặc mục Quản lý bảo dưỡng (/staff/maintenance hoặc /manager/maintenance).\n2) Quan sát danh sách cảnh báo bảo dưỡng định kỳ.',
        expected: '1. Hệ thống tự động phát hiện ODO xe nằm trong khoảng cảnh báo (Milestone - 1.000km <= ODO <= Milestone).\n2. Hiển thị banner cảnh báo khẩn cấp màu đỏ: "Xe đến hạn bảo dưỡng định kỳ 20.000 km".\n3. Tự động đưa xe vào danh sách ưu tiên điều chuyển vào gara bảo dưỡng.',
        notes: 'Tuân thủ BR-86 (Cơ chế kích hoạt bảo dưỡng định kỳ tự động 10.000km).',
        result: 'Passed',
        evidence: 'VehicleMaintenanceServlet.java; StaffMaintenanceServlet.java; VehicleMaintenanceDAO.java.'
      },
      {
        id: 'TC_LOT_05',
        desc: 'Nhân viên hoàn tất bảo dưỡng, đính kèm hóa đơn gara -> Nghiệm thu & Mở xe về "Available", tăng mốc +10.000km',
        precondition: 'Xe đã được gara sửa chữa xong (đã thay bình ắc quy hoặc bảo dưỡng định kỳ).',
        steps: '1) Nhân viên mở phiếu bảo dưỡng của xe tại /staff/maintenance.\n2) Nhập chi phí sửa chữa thực tế (vd: 1.800.000đ), Tên gara thực hiện.\n3) Tải lên ảnh hóa đơn đỏ VAT của xưởng sửa chữa.\n4) Nhấn nút "Nghiệm thu & Mở xe".',
        expected: '1. Cập nhật phiếu bảo dưỡng VehicleMaintenances sang "COMPLETED".\n2. Trạng thái xe trong bảng Vehicles tự động chuyển từ "Maintenance" về "Available".\n3. Tự động cộng mốc bảo dưỡng tiếp theo NextMaintenanceODO = ActualODO + 10.000km.\n4. Xe lập tức xuất hiện trở lại trên danh mục tìm kiếm /vehicles cho khách đặt thuê.',
        notes: 'Tuân thủ phân định trách nhiệm BR-86 và BR-87 (Staff thực thi nghiệm thu, đính kèm ảnh hóa đơn gara).',
        result: 'Passed',
        evidence: 'StaffMaintenanceServlet.java; VehicleMaintenanceDAO.java; Bảng VehicleMaintenances, Vehicles.'
      },
      {
        id: 'TC_LOT_06',
        desc: 'Quản lý trạm giám sát tiến độ xưởng, thẩm định hóa đơn sửa chữa và báo cáo chi phí bảo dưỡng',
        precondition: 'Quản lý trạm đăng nhập hệ thống.',
        steps: '1) Quản lý truy cập /manager/maintenance.\n2) Xem bảng báo cáo tổng hợp bảo dưỡng: Ngày bảo dưỡng, Xe bảo dưỡng, Staff thực hiện, Hạng mục, Chi phí & Hóa đơn đính kèm.\n3) Nhấp kiểm tra ảnh chụp hóa đơn gara do nhân viên tải lên.',
        expected: '1. Hiển thị danh sách đầy đủ, phân trang chuẩn 5 dòng/trang theo quy định BR-87.\n2. Ảnh hóa đơn gara rõ nét, số tiền hóa đơn khớp chính xác với chi phí ghi nhận trong hệ thống.\n3. Quản lý có thể phê duyệt hoặc yêu cầu giải trình nếu chi phí vượt định mức.',
        notes: 'Tuân thủ BR-87 (Quản lý trạm có thẩm quyền giám sát và hậu kiểm hồ sơ bảo dưỡng).',
        result: 'Passed',
        evidence: 'ManagerInspectionServlet.java; VehicleMaintenanceDAO.java; manager-maintenance.jsp.'
      }
    ]
  },
  {
    sectionId: '7. GIA HẠN THUÊ XE & ĐIỀU PHỐI ĐỘI XE (RENTAL EXTENSION & DISPATCH)',
    cases: [
      {
        id: 'TC_EXT_01',
        desc: 'Khách hàng gửi yêu cầu gia hạn thuê xe trước giờ trả tối thiểu 3 giờ (Rental Extension Request)',
        precondition: 'Đơn đặt xe đang trong thời gian thuê (In Progress); thời điểm hiện tại cách giờ trả xe trên hợp đồng >= 3 giờ.',
        steps: '1) Khách hàng truy cập trang chi tiết đơn đang thuê, nhấn nút "Yêu cầu gia hạn thuê xe" (/customer/extension).\n2) Chọn Ngày/Giờ trả xe mới (gia hạn thêm 1 ngày).\n3) Nhấn "Gửi yêu cầu gia hạn".',
        expected: '1. Hệ thống kiểm tra điều kiện thời gian: Hiện tại cách giờ trả cũ >= 3 giờ thỏa mãn BR-55.\n2. Tự động tính toán chi phí thuê phát sinh trong thời gian gia hạn.\n3. Tạo bản ghi yêu cầu trong bảng RentalExtensions với trạng thái "PENDING".\n4. Hiển thị thông báo yêu cầu đã được gửi đến Quản lý trạm chờ xét duyệt.',
        notes: 'Tuân thủ BR-55 (Yêu cầu gia hạn phải gửi trước giờ trả tối thiểu 3 giờ) và UC45.',
        result: 'Passed',
        evidence: 'CustomerExtensionServlet.java; RentalExtensionDAO.java; Bảng RentalExtensions.'
      },
      {
        id: 'TC_EXT_02',
        desc: 'Hệ thống và Quản lý kiểm tra lịch trống xe: Không xung đột với đơn đặt xe liền sau + đệm 2 giờ',
        precondition: 'Có yêu cầu gia hạn đang ở trạng thái PENDING.',
        steps: '1) Quản lý trạm mở mục duyệt gia hạn (/manager/extension).\n2) Nhấn kiểm tra tính khả dụng của phương tiện (Check Availability).',
        expected: '1. Hệ thống quét toàn bộ lịch đặt xe của chiếc xe đó trong tương lai.\n2. Xác nhận khoảng thời gian gia hạn mới + 2 giờ đệm vệ sinh KHÔNG trùng với bất kỳ đơn đặt xe nào đã xác nhận.\n3. Nút "Phê duyệt gia hạn" hiển thị màu xanh cho phép duyệt.',
        notes: 'Tuân thủ BR-56 (Chỉ duyệt gia hạn nếu xe không bị trùng lịch tương lai + đệm 2 giờ) và UC46.',
        result: 'Passed',
        evidence: 'ManagerExtensionServlet.java; RentalExtensionDAO.java.'
      },
      {
        id: 'TC_EXT_03',
        desc: 'Quản lý phê duyệt yêu cầu gia hạn -> Tính toán phụ phí gia hạn theo biểu giá quy định',
        precondition: 'Xe hoàn toàn trống lịch trong thời gian gia hạn.',
        steps: '1) Quản lý nhấn nút "Phê duyệt gia hạn".\n2) Hệ thống hiển thị bảng tính chi phí gia hạn (vd: 1 ngày * 1.200.000đ = 1.200.000đ).\n3) Quản lý xác nhận phê duyệt.',
        expected: '1. Bản ghi RentalExtensions chuyển trạng thái sang "APPROVED".\n2. Hệ thống tạm thời khóa giữ lịch xe trong 30 phút chờ khách thanh toán phụ phí.\n3. Gửi thông báo và liên kết thanh toán đến tài khoản của khách hàng.',
        notes: 'Tuân thủ BR-57 (Phê duyệt gia hạn tính phí theo biểu giá hiện hành và giữ lịch xe) và UC47.',
        result: 'Passed',
        evidence: 'ManagerExtensionServlet.java; RentalExtensionDAO.java.'
      },
      {
        id: 'TC_EXT_04',
        desc: 'Khách hàng thanh toán phí gia hạn trực tuyến trong vòng 30 phút qua cổng thanh toán',
        precondition: 'Yêu cầu gia hạn đã được duyệt; trong thời hạn 30 phút thanh toán.',
        steps: '1) Khách hàng mở thông báo trên ứng dụng, bấm "Thanh toán phí gia hạn".\n2) Chọn cổng thanh toán VNPay hoặc VietQR và hoàn tất giao dịch thanh toán.',
        expected: '1. Cổng thanh toán xác nhận giao dịch thành công.\n2. Cột ReturnDateTime trong bảng Bookings được tự động nới rộng sang ngày giờ mới.\n3. Hợp đồng thuê xe cập nhật mốc thời gian trả mới, khách hàng tiếp tục sử dụng xe hợp lệ.',
        notes: 'Tuân thủ BR-58 (Khách hàng phải thanh toán trong 30 phút) và BR-59 (Chỉ cập nhật hợp đồng sau khi thanh toán thành công).',
        result: 'Passed',
        evidence: 'CustomerExtensionServlet.java; VNPayCallbackServlet.java; BookingDAO.java.'
      },
      {
        id: 'TC_EXT_05',
        desc: 'Từ chối yêu cầu gia hạn khi xe đã có khách tiếp theo đặt trước hoặc gửi yêu cầu sát giờ (< 3 giờ)',
        precondition: 'Xe đã có khách hàng khác đặt lịch bắt đầu lúc 14:00 ngày mai; khách hiện tại xin gia hạn đến 18:00 ngày mai.',
        steps: '1) Quản lý kiểm tra yêu cầu gia hạn trên hệ thống.\n2) Hệ thống phát hiện xung đột lịch và hiển thị cảnh báo đỏ.\n3) Quản lý bấm nút "Từ chối gia hạn" kèm lý do: "Xe đã có khách đặt lịch kế tiếp".',
        expected: '1. Bản ghi RentalExtensions chuyển trạng thái "REJECTED".\n2. Giữ nguyên mốc giờ trả ban đầu trên hợp đồng Bookings.\n3. Gửi thông báo đến khách hàng yêu cầu mang xe về trạm đúng giờ hoặc hỗ trợ đổi xe nếu có nhu cầu.',
        notes: 'Tuân thủ quy tắc bảo vệ khách hàng đặt trước BR-55 và BR-56.',
        result: 'Passed',
        evidence: 'ManagerExtensionServlet.java; RentalExtensionDAO.java.'
      },
      {
        id: 'TC_EXT_06',
        desc: 'Quản lý theo dõi biểu đồ Gantt Schedule trực quan phân bổ phương tiện toàn đội xe',
        precondition: 'Quản lý trạm truy cập mục điều phối đội xe.',
        steps: '1) Truy cập /manager/fleet-schedule hoặc biểu đồ lịch xe trên Dashboard.\n2) Quan sát thanh thời gian Gantt của từng chiếc xe trong đội xe.',
        expected: '1. Các thanh trạng thái hiển thị màu sắc trực quan: Xanh lá (Available), Xanh dương (In Progress / Đang thuê), Đỏ/Cam (Maintenance / Sửa chữa), Vàng (Reserved).\n2. Cho phép Quản lý nhìn thấy ngay các khoảng trống lịch để điều phối xe hoặc gán xe thay thế khi cần.',
        notes: 'Tuân thủ UC70 (Quản lý lịch trình trực quan Gantt-style cho toàn bộ đội xe).',
        result: 'Passed',
        evidence: 'ManagerDashboardServlet.java; VehicleTimelineDAO.java; manager-schedule.jsp.'
      }
    ]
  },
  {
    sectionId: '8. GIẢI QUYẾT SỰ CỐ DỌC ĐƯỜNG & DUYỆT BỒI THƯỜNG (DAMAGE CASE MANAGEMENT)',
    cases: [
      {
        id: 'TC_DMG_01',
        desc: 'Khách hàng gặp sự cố va chạm dọc đường -> Gửi báo cáo khẩn cấp đính kèm ảnh hiện trường và vị trí GPS',
        precondition: 'Hợp đồng đang có hiệu lực (In Progress); xe gặp va quẹt trên đường.',
        steps: '1) Khách hàng mở trang chi tiết chuyến đi, nhấn nút "Báo cáo sự cố khẩn cấp" (/customer/incident).\n2) Chọn phân loại: "Va chạm giao thông".\n3) Nhập vị trí hiện trường (Địa chỉ/Tọa độ GPS) và mô tả tóm tắt diễn biến.\n4) Chụp và tải lên từ 3 đến 5 ảnh hiện trường sự cố.\n5) Nhấn "Gửi báo cáo sự cố".',
        expected: '1. Tạo bản ghi mới trong bảng IncidentDamageCases với trạng thái "PENDING".\n2. Lưu trữ toàn bộ ảnh hiện trường vào bảng IncidentImages.\n3. Bắn thông báo khẩn cấp đến màn hình Quản lý trạm và Đội kỹ thuật.\n4. Hiển thị số Hotline cứu hộ 24/7 để khách hàng liên hệ ứng cứu.',
        notes: 'Tuân thủ BR-48 (Báo cáo sự cố phải gắn liền với hợp đồng active kèm ảnh và GPS) và UC38.',
        result: 'Passed',
        evidence: 'CustomerIncidentServlet.java; IncidentDamageDAO.java; IncidentImageDAO.java.'
      },
      {
        id: 'TC_DMG_02',
        desc: 'Khách hàng tự khắc phục tại gara ủy quyền dọc đường -> Tải lên hóa đơn VAT hợp lệ để hoàn trả',
        precondition: 'Khách hàng bị thủng lốp và tự thay lốp tại gara dọc đường theo hướng dẫn của nhân viên.',
        steps: '1) Khách hàng vào mục báo cáo sự cố, chọn "Đã tự khắc phục tại gara ủy quyền".\n2) Tải lên ảnh hóa đơn GTGT (VAT) của gara sửa chữa và ảnh lốp mới đã thay.\n3) Nhập số tiền đã thanh toán (vd: 1.200.000đ) và gửi yêu cầu hoàn tiền.',
        expected: '1. Bản ghi sự cố lưu thông tin hóa đơn và số tiền đề nghị khấu trừ/hoàn trả.\n2. Nhân viên và Quản lý trạm tiếp nhận thông tin, tiến hành thẩm định hóa đơn khi khách mang xe về trạm để hoàn tiền.',
        notes: 'Tuân thủ BR-85 (Khách hàng tự xử lý sự cố phải cung cấp hóa đơn VAT hợp lệ trong thời gian thuê).',
        result: 'Passed',
        evidence: 'CustomerIncidentServlet.java; IncidentDamageDAO.java; FileUploadUtil.java.'
      },
      {
        id: 'TC_DMG_03',
        desc: 'Quản lý thẩm định thiệt hại: Phê duyệt bồi thường sửa chữa vượt 2.000.000 VNĐ khấu trừ vào tiền cọc',
        precondition: 'Có biên bản sự cố hư hại thân vỏ xe từ khâu thu hồi trả xe.',
        steps: '1) Quản lý truy cập /manager/damage-cases.\n2) Xem hình ảnh vết hư hỏng và báo giá của gara sửa chữa (vd: Chi phí gò sơn lại cản trước và tai xe là 3.500.000đ).\n3) Nhập số tiền bồi thường được duyệt 3.500.000đ và ghi chú lý do.\n4) Nhấn "Phê duyệt bồi thường & Quyết toán cọc".',
        expected: '1. Bản ghi IncidentDamageCases chuyển trạng thái sang "APPROVED".\n2. Hệ thống tạo phiếu quyết toán cọc trong DepositSettlements: Số tiền cọc 5.000.000đ - Tiền bồi thường 3.500.000đ = Hoàn trả lại khách 1.500.000đ.\n3. Gửi thông báo quyết toán chi tiết và minh bạch đến khách hàng.',
        notes: 'Tuân thủ nghiêm ngặt quy định BR-51 (Chi phí sửa chữa vượt 2.000.000đ bắt buộc phải có Quản lý phê duyệt).',
        result: 'Passed',
        evidence: 'DamageCaseServlet.java; IncidentDamageDAO.java; DepositSettlementDAO.java.'
      },
      {
        id: 'TC_DMG_04',
        desc: 'Quyết toán giải tỏa tiền cọc sau khi trừ chi phí bồi thường và lưu ảnh bằng chứng chuyển khoản',
        precondition: 'Biên bản bồi thường đã được duyệt; còn dư tiền cọc cần hoàn trả cho khách hàng.',
        steps: '1) Tại giao diện quyết toán, nhân viên/quản lý thực hiện lệnh chuyển khoản hoàn trả 1.500.000đ cho khách qua Napas 24/7.\n2) Tải lên ảnh chụp màn hình ủy nhiệm chi / biên lai chuyển khoản thành công của ngân hàng.\n3) Nhấn "Xác nhận hoàn tất quyết toán".',
        expected: '1. Cập nhật DepositSettlements với trạng thái "SETTLED".\n2. Lưu trữ tệp ảnh biên lai chuyển khoản vào hệ thống để phục vụ đối soát kế toán và kiểm toán thuế.\n3. Hợp đồng chính thức hoàn tất nghĩa vụ tài chính.',
        notes: 'Tuân thủ BR-75 (Mọi giao dịch hoàn trả cọc phải có ảnh chứng từ chuyển tiền đối soát kế toán).',
        result: 'Passed',
        evidence: 'DamageCaseServlet.java; DepositSettlementDAO.java; FileUploadUtil.java.'
      }
    ]
  },
  {
    sectionId: '9. QUẢN LÝ VẬN HÀNH TRẠM, CA TRỰC & DOANH THU (STATION MANAGEMENT & REPORTING)',
    cases: [
      {
        id: 'TC_MNG_01',
        desc: 'Quản lý trạm giám sát Dashboard KPI thời gian thực: Tỷ lệ khai thác xe, Doanh thu, Xe sửa chữa',
        precondition: 'Quản lý trạm (RoleID = 2) đăng nhập hệ thống.',
        steps: '1) Quản lý truy cập /manager/dashboard.\n2) Quan sát các thẻ KPI: Tổng quy mô đội xe trạm, Tỷ lệ khai thác xe (% Fleet Utilization), Doanh thu trong tháng, Số xe đang bảo dưỡng, Số biên bản sự cố đang chờ duyệt.',
        expected: '1. Dữ liệu KPI nạp động chính xác từ CSDL thông qua các câu truy vấn tổng hợp COUNT, SUM.\n2. Danh sách các việc cần xử lý gấp (Action Items) có liên kết nhanh trực tiếp đến từng phân hệ tác nghiệp.',
        notes: 'Tuân thủ UC59 và BR-73 (Chỉ số Dashboard làm mới theo dữ liệu thực tế).',
        result: 'Passed',
        evidence: 'ManagerDashboardServlet.java; ManagerDashboardDAO.java; manager-dashboard.jsp.'
      },
      {
        id: 'TC_MNG_02',
        desc: 'Quản lý thiết lập bảng giá thuê theo ngày, giá cuối tuần/ngày lễ và định mức tiền cọc theo dòng xe',
        precondition: 'Quản lý trạm có thẩm quyền điều chỉnh giá.',
        steps: '1) Truy cập mục Cấu hình giá thuê (/manager/pricing-policy).\n2) Chọn dòng xe (vd: Mazda CX-5).\n3) Điều chỉnh: Giá ngày thường 1.300.000đ, Giá cuối tuần 1.500.000đ, Tiền cọc 5.000.000đ, Phí vượt km 3.000đ/km, Phí trễ 100.000đ/giờ (Đảm bảo giá >= 100.000đ/ngày).\n4) Nhấn "Lưu cấu hình giá".',
        expected: '1. Cập nhật thành công vào các bảng RentalPriceConfigs và RentalPolicies.\n2. Biểu giá mới được áp dụng ngay lập tức cho các đơn đặt xe phát sinh từ thời điểm cập nhật.\n3. Các đơn hàng đã ký trước đó giữ nguyên giá theo hợp đồng cũ.',
        notes: 'Tuân thủ BR-65 (Giá thuê tối thiểu 100.000đ/ngày) và BR-66 (Cấu hình tiền cọc và phí phạt).',
        result: 'Passed',
        evidence: 'ManagerPricingPolicyServlet.java; RentalPricingPolicyDAO.java; PricingRules.java.'
      },
      {
        id: 'TC_MNG_03',
        desc: 'Quản lý tạo tài khoản nhân viên, phân công điểm trực và gán ca trực 3 ca luân phiên',
        precondition: 'Quản lý trạm đăng nhập hệ thống.',
        steps: '1) Truy cập mục Quản lý nhân viên (/manager/staff-management).\n2) Thêm nhân viên mới: Nhập Họ tên, Email, Số điện thoại, Phân quyền trạm trực.\n3) Phân ca trực luân phiên: Chọn Ca 1 (06:00 - 14:00), Ca 2 (14:00 - 22:00) hoặc Ca 3 (22:00 - 06:00).\n4) Nhấn "Lưu phân công".',
        expected: '1. Tạo tài khoản nhân viên mới trong bảng Users với RoleID = 3.\n2. Ghi nhận phân công trạm vào bảng StaffStationAssignments và ca trực vào bảng tương ứng.\n3. Nhân viên có thể đăng nhập và nhìn thấy đúng phạm vi trạm và ca làm việc của mình.',
        notes: 'Tuân thủ BR-67 (Quản lý nhân viên và phân bổ 3 ca làm việc chuẩn).',
        result: 'Passed',
        evidence: 'ManagerStaffManagementServlet.java; StaffManagementDAO.java; StaffAccountRules.java.'
      },
      {
        id: 'TC_MNG_04',
        desc: 'Nhân viên chốt ca trực và lập Biên bản bàn giao ca (Staff Shift Report)',
        precondition: 'Nhân viên kết thúc ca làm việc tại trạm xe.',
        steps: '1) Nhân viên truy cập /staff/shift-report.\n2) Hệ thống tự động tổng hợp: Số lượt giao xe thành công trong ca, Số lượt tiếp nhận thu hồi xe, Số tiền phụ phí thu bằng tiền mặt tại quầy, Số sự cố phát sinh.\n3) Nhân viên nhập nội dung ghi chú bàn giao cho nhân viên ca tiếp theo (vd: chìa khóa xe dự phòng, danh sách xe cần rửa ngoài).\n4) Nhấn "Chốt ca & Gửi báo cáo".',
        expected: '1. Tạo bản ghi báo cáo ca trực mới trong bảng StaffShiftReports.\n2. Gửi thông báo đến Quản lý trạm để theo dõi tình hình vận hành ca trực.\n3. Khóa dữ liệu ca trực không cho chỉnh sửa tùy tiện sau khi đã chốt ca.',
        notes: 'Tuân thủ UC64 và quy trình bàn giao ca trực chuẩn BR-82.',
        result: 'Passed',
        evidence: 'StaffShiftReportServlet.java; StaffShiftReportDAO.java; staff-shift-report.jsp.'
      },
      {
        id: 'TC_MNG_05',
        desc: 'Quản lý trạm đối soát báo cáo ca trực và tổng kết doanh thu tiền mặt tại quầy',
        precondition: 'Có báo cáo ca trực đã nộp từ các nhân viên trạm.',
        steps: '1) Quản lý truy cập /manager/shift-reports.\n2) Xem danh sách báo cáo theo từng ca trực và kiểm tra số tiền mặt thu được tại quầy đối chiếu với két tiền trạm.\n3) Nhấn "Xác nhận duyệt báo cáo ca".',
        expected: '1. Bản ghi báo cáo ca trực chuyển trạng thái "AUDITED".\n2. Số liệu tiền mặt và số lượng xe bàn giao được ghi nhận vào sổ cái vận hành ngày của trạm.',
        notes: 'Tuân thủ BR-67 và quy trình kiểm soát tài chính nội bộ.',
        result: 'Passed',
        evidence: 'ManagerShiftReportServlet.java; StaffShiftReportDAO.java.'
      },
      {
        id: 'TC_MNG_06',
        desc: 'Xuất báo cáo tài chính doanh thu trạm: Doanh thu thuê, phụ phí, phạt cọc trừ hoàn tiền',
        precondition: 'Dữ liệu vận hành và doanh thu đã phát sinh trong kỳ.',
        steps: '1) Quản lý truy cập /manager/revenue.\n2) Chọn khoảng thời gian: Theo tuần, tháng, quý.\n3) Xem bảng kê: Doanh thu tiền thuê xe gốc + Phụ phí quá giờ/nhiên liệu + Tiền phạt hủy cọc - Tiền hoàn cọc cho khách = Doanh thu thuần.\n4) Nhấn "Xuất báo cáo Excel".',
        expected: '1. Tính toán chuẩn xác các khoản mục tài chính theo công thức kế toán BR-68.\n2. Biểu đồ tròn trực quan hiển thị cơ cấu doanh thu theo từng dòng xe trong trạm.\n3. Tải xuống tệp báo cáo Excel với đầy đủ số liệu phục vụ báo cáo ban giám đốc.',
        notes: 'Tuân thủ BR-68 (Nguyên tắc tổng hợp doanh thu thuần) và UC58.',
        result: 'Passed',
        evidence: 'ManagerRevenueServlet.java; ManagerDashboardDAO.java.'
      }
    ]
  },
  {
    sectionId: '10. QUẢN TRỊ VIÊN HỆ THỐNG - DANH MỤC DÙNG CHUNG & KIỂM TOÁN (ADMINISTRATION & AUDIT)',
    cases: [
      {
        id: 'TC_ADM_01',
        desc: 'Quản trị viên xem Dashboard toàn hệ thống: Tổng người dùng, tổng đội xe toàn quốc, tổng doanh thu',
        precondition: 'Tài khoản Quản trị viên cấp cao nhất (RoleID = 1) đăng nhập.',
        steps: '1) Quản trị viên truy cập /admin/dashboard.\n2) Xem các chỉ số vĩ mô toàn hệ thống: Tổng số người dùng phân theo vai trò, Tổng quy mô đội xe toàn quốc, Tổng doanh thu lũy kế các trạm, Số lượng hợp đồng hoàn tất.',
        expected: '1. Tải đầy đủ các chỉ số thống kê vĩ mô của toàn bộ các trạm trên toàn quốc.\n2. Giao diện trực quan, mượt mà và bảo mật tuyệt đối.\n3. Chặn tất cả các vai trò khác (Customer, Staff, Manager) truy cập đường dẫn /admin/*.',
        notes: 'Tuân thủ UC63 và BR-73 (Chỉ số Dashboard hệ thống cấp Admin).',
        result: 'Passed',
        evidence: 'AdminDashboardServlet.java; AdminDashboardDAO.java; admin-dashboard.jsp.'
      },
      {
        id: 'TC_ADM_02',
        desc: 'Quản lý tài khoản người dùng & Phân quyền vai trò (Admin, Manager, Staff, Customer)',
        precondition: 'Quản trị viên đăng nhập hệ thống.',
        steps: '1) Truy cập /admin/users.\n2) Tìm kiếm tài khoản theo Họ tên, Email, SĐT hoặc lọc theo Role.\n3) Thay đổi phân quyền vai trò của người dùng (vd: thăng cấp Staff lên Manager).\n4) Nhấn "Khóa tài khoản" đối với tài khoản vi phạm chính sách.',
        expected: '1. Cập nhật trường RoleID và IsActive trong bảng Users.\n2. Tài khoản bị khóa lập tức bị ngắt phiên làm việc và không thể đăng nhập lại.\n3. Lưu nhật ký thay đổi quyền vào bảng AuditLogs.',
        notes: 'Tuân thủ UC60, UC61 và BR-70 (Quyền quản trị tài khoản và tính bất biến của dữ liệu giao dịch).',
        result: 'Passed',
        evidence: 'AdminUserManagementServlet.java; AdminUserDAO.java; AdminUserRules.java.'
      },
      {
        id: 'TC_ADM_03',
        desc: 'Cơ chế an toàn: Chặn Admin tự hạ quyền hoặc tự khóa tài khoản của chính mình',
        precondition: 'Quản trị viên đang đăng nhập bằng tài khoản Admin chính mình.',
        steps: '1) Tại trang /admin/users, tìm tài khoản của chính mình đang đăng nhập.\n2) Thử nhấn nút "Khóa tài khoản" hoặc đổi Role sang Customer.\n3) Quan sát phản hồi của hệ thống.',
        expected: '1. Giao diện vô hiệu hóa nút khóa tài khoản đối với chính mình.\n2. Nếu cố tình gửi request backend: Hệ thống chặn và báo lỗi "Không thể tự khóa hoặc hạ quyền tài khoản của chính bạn".',
        notes: 'Tuân thủ an toàn an ninh BR-71 (Admin không thể tự tước quyền của chính mình).',
        result: 'Passed',
        evidence: 'AdminUserManagementServlet.java; AdminUserRules.java.'
      },
      {
        id: 'TC_ADM_04',
        desc: 'Quản lý danh mục Master Data: Thêm mới Hãng xe (CarBrands), Loại xe (CarTypes), Số chỗ (SeatingCapacities)',
        precondition: 'Quản trị viên truy cập mục cấu hình danh mục.',
        steps: '1) Truy cập /admin/master-data.\n2) Chọn tab: Hãng xe (CarBrands), Phân hạng xe (CarTypes), hoặc Số chỗ ngồi (SeatingCapacities).\n3) Thêm mới danh mục: Nhập tên hãng mới (vd: Mercedes-Benz), tải lên logo hãng.\n4) Nhấn "Lưu danh mục".',
        expected: '1. Thêm mới bản ghi vào bảng tương ứng trong database.\n2. Danh mục mới lập tức xuất hiện trong bộ lọc tìm kiếm xe /vehicles và form thêm mới xe của Quản lý trạm.',
        notes: 'Tuân thủ UC62 (Quản lý danh mục dùng chung Master Data).',
        result: 'Passed',
        evidence: 'AdminMasterDataServlet.java; AdminMasterDataDAO.java; MasterDataRules.java.'
      },
      {
        id: 'TC_ADM_05',
        desc: 'Chặn xóa danh mục Master Data nếu đang có xe trong đội xe tham chiếu khóa ngoại',
        precondition: 'Hãng xe "Toyota" đang có 10 chiếc xe đang hoạt động trong hệ thống.',
        steps: '1) Tại /admin/master-data, tab Hãng xe, chọn Hãng "Toyota".\n2) Nhấn nút "Xóa danh mục".\n3) Quan sát phản hồi.',
        expected: '1. Hệ thống kiểm tra ràng buộc khóa ngoại trong bảng VehicleModels và Vehicles.\n2. Từ chối thao tác xóa và hiển thị thông báo lỗi: "Không thể xóa hãng xe Toyota vì đang có phương tiện liên kết dữ liệu".\n3. Cho phép chuyển sang trạng thái ẩn nếu không muốn tiếp tục kinh doanh hãng này.',
        notes: 'Tuân thủ toàn vẹn dữ liệu BR-72 (Không thể xóa danh mục đang có xe tham chiếu).',
        result: 'Passed',
        evidence: 'AdminMasterDataServlet.java; AdminMasterDataDAO.java; MasterDataRules.java.'
      },
      {
        id: 'TC_ADM_06',
        desc: 'Thêm mới phương tiện vào đội xe & Kiểm tra tính duy nhất của Biển số xe toàn quốc',
        precondition: 'Quản trị viên hoặc Quản lý thực hiện thêm xe mới vào đội xe.',
        steps: '1) Truy cập form thêm xe mới.\n2) Nhập Biển số xe trùng với một xe đã có trong hệ thống (vd: 30H-999.11).\n3) Nhập đầy đủ các thông số khác và nhấn "Lưu xe".',
        expected: '1. Hệ thống kiểm tra trùng lặp biển số xe (LicensePlate uniqueness).\n2. Từ chối lưu bản ghi và hiển thị thông báo lỗi: "Biển số xe 30H-999.11 đã tồn tại trong hệ thống, vui lòng kiểm tra lại".\n3. Chỉ lưu thành công khi biển số xe là duy nhất.',
        notes: 'Tuân thủ BR-61 và BR-62 (Biển số xe phải là duy nhất trên toàn hệ thống).',
        result: 'Passed',
        evidence: 'VehicleDAO.java; VehicleMaintenanceDAO.java.'
      },
      {
        id: 'TC_ADM_07',
        desc: 'Chặn xóa mềm hoặc chuyển Inactive xe đang có hợp đồng hoặc đơn đặt xe trong tương lai',
        precondition: 'Xe đang có đơn đặt xe Confirmed trong tuần tới.',
        steps: '1) Tại danh sách quản lý xe, chọn xe đó và nhấn "Ngừng hoạt động / Xóa xe".',
        expected: '1. Hệ thống kiểm tra bảng Bookings: Phát hiện có đơn đặt xe trong tương lai chưa hoàn tất.\n2. Chặn thao tác xóa và báo lỗi: "Không thể ngừng hoạt động xe này do đang có đơn đặt xe trong tương lai. Vui lòng điều chuyển đơn trước".',
        notes: 'Tuân thủ BR-63 (Chỉ được xóa mềm xe nếu không có hợp đồng active hoặc lịch đặt tương lai).',
        result: 'Passed',
        evidence: 'VehicleDAO.java; VehicleSoftDeleteDAOTest.java.'
      },
      {
        id: 'TC_ADM_08',
        desc: 'Hồ sơ vòng đời phương tiện (Fleet Lifecycle Dossier): Tra cứu toàn bộ lịch sử thuê, bảo dưỡng, tai nạn',
        precondition: 'Xe đã hoạt động qua nhiều chu kỳ thuê và bảo dưỡng.',
        steps: '1) Truy cập /admin/vehicles/lifecycle?id=...\n2) Xem toàn bộ dòng thời gian (Timeline) của chiếc xe từ ngày nhập kho đến hiện tại:\n- Lịch sử các hợp đồng cho thuê từng phục vụ.\n- Lịch sử các lần bảo dưỡng định kỳ và sửa chữa đột xuất.\n- Lịch sử các biên bản sự cố và giám định kỹ thuật.',
        expected: '1. Hiển thị dòng thời gian trực quan sắp xếp theo thứ tự thời gian giảm dần.\n2. Tổng hợp tổng số km đã chạy, tổng doanh thu xe đã tạo ra, tổng chi phí bảo dưỡng đã chi.',
        notes: 'Tuân thủ UC66 (Theo dõi toàn bộ vòng đời khai thác của từng phương tiện).',
        result: 'Passed',
        evidence: 'AdminVehicleLifecycleServlet.java; AdminVehicleLifecycleDAO.java; VehicleTimelineDAO.java.'
      },
      {
        id: 'TC_ADM_09',
        desc: 'Kho lưu trữ hợp đồng điện tử & Bằng chứng pháp lý: Tra cứu hợp đồng bất biến kèm chữ ký số và ảnh 4 góc',
        precondition: 'Hợp đồng đã hoàn tất hoặc đang thực hiện có chữ ký điện tử và ảnh bàn giao.',
        steps: '1) Quản trị viên truy cập /admin/contracts.\n2) Lọc theo mã hợp đồng, tên khách hàng hoặc khoảng thời gian ký kết.\n3) Nhấn xem chi tiết hợp đồng lưu trữ (/admin/contracts/detail?bookingId=...).\n4) Kiểm tra file pháp lý: Ảnh chữ ký số của khách, ảnh chữ ký nhân viên, 4 ảnh ngoại quan lúc giao và lúc trả.',
        expected: '1. Hiển thị đầy đủ chứng từ số lưu trữ toàn vẹn, không thể chỉnh sửa (Immutable Audit Evidence).\n2. Cho phép tải xuống bộ hồ sơ số hóa hoàn chỉnh chuẩn A4 PDF phục vụ giải trình thuế và bảo hiểm.',
        notes: 'Tuân thủ UC67 và BR-83 (Lưu trữ bằng chứng hợp đồng số bất biến).',
        result: 'Passed',
        evidence: 'AdminContractManagementServlet.java; AdminContractDetailServlet.java; AdminContractDAO.java.'
      },
      {
        id: 'TC_ADM_10',
        desc: 'Cấu hình tham số hệ thống: Thời gian giữ xe No-show, tỷ lệ phạt hủy cọc, đơn giá trễ hạn',
        precondition: 'Quản trị viên cấp cao đăng nhập.',
        steps: '1) Truy cập /admin/system-config.\n2) Cấu hình các hằng số vận hành:\n- Thời gian tối đa giữ xe trước khi tự động hủy do No-show (vd: 120 phút).\n- Phí phạt hủy cọc sát giờ (%).\n- Đơn giá phạt trễ giờ mặc định (VNĐ/giờ).\n- Bật/tắt chế độ bảo trì hệ thống.\n3) Nhấn "Áp dụng cấu hình toàn hệ thống".',
        expected: '1. Cập nhật các bản ghi cấu hình trong bảng SystemConfigs.\n2. Toàn bộ logic tính toán phụ phí và thời gian đếm ngược trong các servlet lập tức nhận giá trị mới.',
        notes: 'Tuân thủ UC60 và BR-66 (Cấu hình tham số vận hành tập trung).',
        result: 'Passed',
        evidence: 'AdminSystemConfigServlet.java; SystemConfigDAO.java; SystemConfigRules.java.'
      }
    ]
  },
  {
    sectionId: '11. CÁC LUỒNG NGHIỆP VỤ CHÍNH ĐẦU-CUỐI TRỌN GÓI (FULL JOURNEY END-TO-END MAIN FLOWS)',
    cases: [
      {
        id: 'MF_E2E_01',
        desc: 'LUỒNG CHÍNH 01: KHÁCH HÀNG ĐẶT XE TRỰC TUYẾN TRỌN GÓI (LOGIN -> TÌM XE -> LỌC XE -> CHI TIẾT -> CHECKOUT -> THANH TOÁN CỌC -> E-TICKET/HỢP ĐỒNG)',
        precondition: 'Tài khoản khách hàng đang hoạt động; CSDL có xe ở trạng thái Available; Cổng thanh toán VNPay Sandbox & VietQR sẵn sàng.',
        steps: '1) Mở trình duyệt truy cập /login, đăng nhập bằng Email hoặc Google OAuth 2.0 thành công.\n2) Chuyển về /home, nhập Ngày/Giờ nhận xe (cách hiện tại 3 giờ) và Ngày/Giờ trả xe (thuê 2 ngày) rồi bấm "Tìm xe".\n3) Tại trang /vehicles, lọc theo Hãng "Toyota", Loại "Sedan 5 chỗ", Giá < 1.500.000đ/ngày. Chọn xe Toyota Camry HEV bấm "Chi tiết".\n4) Tại trang /vehicle-detail, xem kỹ biểu giá và cọc bắt buộc 5.000.000đ, bấm "Thuê ngay".\n5) Kiểm tra bảng tổng kết thanh toán tại /booking-confirmation, đồng ý điều khoản thuê xe, chọn thanh toán VNPay.\n6) Thực hiện thanh toán cọc thành công tại cổng VNPay Sandbox và nhận callback xác thực HMAC-SHA512.\n7) Chuyển hướng về trang xác nhận đơn đặt xe thành công.',
        expected: '1. Tạo bản ghi đơn hàng mới trong bảng Bookings với BookingCode duy nhất, trạng thái chuyển từ Pending -> Confirmed.\n2. Ghi nhận giao dịch thanh toán cọc thành công vào bảng PaymentTransactions với trạng thái SUCCESS.\n3. Xe Toyota Camry HEV trong bảng Vehicles tự động chuyển trạng thái từ Available sang Reserved để khóa giữ chỗ.\n4. Đơn hàng xuất hiện ngay lập tức trong mục "Lịch sử đặt xe" của khách hàng với trạng thái "Chờ giao xe".\n5. Hiển thị mã đơn và nút in hóa đơn điện tử / hợp đồng tóm tắt.',
        notes: 'Bao quát toàn bộ luồng chính Khách hàng từ đầu đến cuối; tuân thủ BR-01 đến BR-32.',
        result: 'Passed',
        evidence: 'LoginServlet -> HomeController -> VehicleSearchController -> VehicleDetailController -> BookingConfirmationController -> VNPayPaymentServlet -> VNPayCallbackServlet -> CustomerBookingsServlet.'
      },
      {
        id: 'MF_E2E_02',
        desc: 'LUỒNG CHÍNH 02: NHÂN VIÊN BÀN GIAO XE TẠI TRẠM TRỌN GÓI (TÌM ĐƠN -> ĐỐI SOÁT CCCD/GPLX -> PRE-INSPECTION 4 GÓC & ODO/XĂNG -> KÝ SỐ CANVAS -> GIAO XE)',
        precondition: 'Khách hàng có mặt tại trạm xe xuất trình bản gốc CCCD và GPLX; đơn hàng có trạng thái Confirmed và xe ở trạng thái Reserved.',
        steps: '1) Nhân viên mở /staff/station-dashboard, nhấp vào đơn chờ giao hoặc tra cứu mã đơn tại /staff/booking-search.\n2) Chọn "Đối soát hồ sơ", kiểm tra trực tiếp bản gốc CCCD 12 số và GPLX hạng B1/B2 còn hạn của khách -> Phê duyệt VERIFIED.\n3) Chọn "Kiểm tra kỹ thuật trước giao" (/staff/pre-handover-inspection), cùng khách kiểm tra thực tế: Nhập ODO hiện tại (15.000 km), Mức xăng 100%, tích chọn checklist đèn/còi/lốp/điều hòa, tải lên đủ 7 ảnh (CCCD, GPLX, 4 góc ngoại quan, nội thất).\n4) Mở trang bàn giao xe (/staff/handover), khách hàng và nhân viên cùng ký chữ ký số cảm ứng Canvas trên màn hình.\n5) Nhân viên bấm "Hoàn tất bàn giao xe" và trao chìa khóa cho khách hàng.',
        expected: '1. Tạo biên bản kiểm tra trong InspectionReports (PRE_HANDOVER) gắn liền với đủ 7 ảnh chứng cứ trong InspectionImages.\n2. Lưu chữ ký số điện tử của khách và nhân viên vào bảng RentalContractEvidences.\n3. Trạng thái đơn Bookings chuyển từ "Confirmed" sang "In Progress", ghi nhận ActualPickupDateTime = NOW().\n4. Trạng thái xe trong Vehicles chuyển từ "Reserved" sang "Rented", cập nhật chỉ số ODO và mức xăng.\n5. Toàn bộ tiến trình thực hiện trong một Database Transaction duy nhất, gửi email thông báo hợp đồng đến khách hàng.',
        notes: 'Bao quát toàn bộ luồng chính Bàn giao xe của Nhân viên trạm; tuân thủ nghiêm ngặt BR-33 đến BR-42.',
        result: 'Passed',
        evidence: 'StaffStationDashboardServlet -> BookingSearchServlet -> CustomerVerificationServlet -> PreHandoverInspectionServlet -> VehicleHandoverServlet -> Bảng Bookings, Vehicles, RentalContractEvidences.'
      },
      {
        id: 'MF_E2E_03',
        desc: 'LUỒNG CHÍNH 03: THU HỒI XE, ĐÁNH GIÁ HƯ HẠI & QUYẾT TOÁN HOÀN CỌC TRỌN GÓI (TIẾP NHẬN XE -> RETURN INSPECTION -> TÍNH PHỤ PHÍ -> QUYẾT TOÁN HOÀN CỌC -> ĐÓNG HỢP ĐỒNG)',
        precondition: 'Khách hàng hoàn tất chuyến đi mang xe về trạm; hợp đồng đang ở trạng thái In Progress; tiền cọc ban đầu là 5.000.000đ.',
        steps: '1) Nhân viên mở /staff/return-inspection, tra cứu biển số xe và bấm "Tiếp nhận trả xe".\n2) Nhập số ODO thực tế khi trả (15.450 km -> cự ly 450 km trong hạn mức), nhập mức xăng thực tế khi trả (75% -> thiếu hụt 25% xăng).\n3) Kiểm tra ngoại quan xe đối chiếu với 4 góc ảnh lúc giao ban đầu: Thân vỏ nguyên vẹn, không có trầy xước mới.\n4) Hệ thống tự động tính phụ phí bù xăng: 25% bình xăng = 300.000đ, không có phí trễ hạn.\n5) Mở giao diện quyết toán cọc: Tiền cọc 5.000.000đ - Phụ thu xăng 300.000đ = Tiền hoàn cọc thực tế 4.700.000đ.\n6) Nhân viên xác nhận hoàn trả 4.700.000đ qua cổng thanh toán Napas 24/7 và bấm "Đóng hợp đồng hoàn tất".',
        expected: '1. Tạo biên bản trả xe trong InspectionReports (RETURN) ghi nhận ODO và mức xăng lúc trả.\n2. Ghi nhận khoản phụ thu bù xăng vào bảng ExtraCharges.\n3. Tạo bản ghi quyết toán trong DepositSettlements với trạng thái SETTLED, hoàn trả 4.700.000đ cho khách hàng.\n4. Trạng thái đơn Bookings chuyển từ "In Progress" sang "Completed".\n5. Trạng thái xe trong Vehicles chuyển từ "Rented" về lại "Available" (sẵn sàng đón khách mới).\n6. Đóng hợp đồng và tạo bản ghi lưu trữ bất biến (Immutable Snapshot) phục vụ đối soát pháp lý.',
        notes: 'Bao quát toàn bộ luồng chính Thu hồi xe & Quyết toán cọc; tuân thủ BR-43 đến BR-54 và BR-83, BR-84, BR-86.',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet -> ExtraChargeDAO -> DepositSettlementDAO -> CompleteContractServlet -> Bảng Bookings, Vehicles, DepositSettlements, RentalContractEvidences.'
      },
      {
        id: 'MF_E2E_04',
        desc: 'LUỒNG CHÍNH 04: XỬ LÝ SỰ CỐ BẤT THƯỜNG XE LƯU BÃI & BẢO DƯỠNG SỬA CHỮA (PHÁT HIỆN LỖI -> BÁO CÁO KHÓA XE -> CHUYỂN MAINTENANCE -> SỬA CHỮA -> NGHIỆM THU MỞ XE)',
        precondition: 'Xe đang nằm tại bãi đỗ với trạng thái Available; nhân viên tuần tra phát hiện xe bị chết bình ắc quy 12V.',
        steps: '1) Nhân viên mở /staff/lot-inspections, bấm "Báo Cáo Sự Cố Bất Thường Cho Xe".\n2) Chọn xe trong dropdown danh sách xe Available, chọn phân loại "Ắc quy / Điện: Chết bình 12V", chọn mức độ "Khẩn cấp - Khóa xe", tải ảnh chụp taplo báo lỗi và bấm "Gửi báo cáo sự cố".\n3) Quan sát trạng thái xe trên hệ thống và trên trang tìm kiếm xe /vehicles.\n4) Quản lý mở /manager/maintenance, phân công xưởng sửa chữa và tiến hành thay thế bình ắc quy 12V mới (chi phí 1.800.000đ).\n5) Nhân viên kiểm tra xe hoạt động bình thường, mở phiếu bảo dưỡng, tải ảnh hóa đơn gara và bấm "Nghiệm thu & Mở xe".',
        expected: '1. Bản ghi kiểm tra lưu bãi DailyLotInspections ghi nhận ANOMALY_RECORDED.\n2. Xe lập tức chuyển trạng thái sang Maintenance và biến mất khỏi danh mục tìm kiếm công khai /vehicles.\n3. Tự động tạo phiếu bảo dưỡng trong VehicleMaintenances với công việc "Thay bình ắc quy 12V".\n4. Sau khi nghiệm thu, phiếu bảo dưỡng chuyển sang COMPLETED, xe tự động chuyển từ Maintenance về lại "Available".\n5. Xe xuất hiện trở lại trên danh mục tìm kiếm /vehicles cho khách hàng đặt thuê an toàn.',
        notes: 'Bao quát trọn vẹn luồng Báo cáo sự cố bất thường & Nghiệm thu bảo dưỡng theo yêu cầu của dự án; tuân thủ BR-82, BR-86, BR-87.',
        result: 'Passed',
        evidence: 'StaffLotInspectionServlet -> DailyLotInspectionDAO -> VehicleMaintenanceServlet -> StaffMaintenanceServlet -> Bảng DailyLotInspections, VehicleMaintenances, Vehicles.'
      },
      {
        id: 'MF_E2E_05',
        desc: 'LUỒNG CHÍNH 05: KHÁCH HÀNG YÊU CẦU GIA HẠN THUÊ XE TRỰC TUYẾN & PHÊ DUYỆT (GỬI YÊU CẦU -> CHECK LỊCH TRỐNG -> QUẢN LÝ DUYỆT -> THANH TOÁN -> CẬP NHẬT HỢP ĐỒNG)',
        precondition: 'Hợp đồng đang thực hiện (In Progress); thời điểm gửi trước giờ trả >= 3 giờ; xe không bị khách khác đặt trùng lịch.',
        steps: '1) Khách hàng mở trang chi tiết đơn đang thuê, bấm "Yêu cầu gia hạn thuê xe" (/customer/extension), chọn gia hạn thêm 24 giờ.\n2) Hệ thống kiểm tra xe không có lịch đặt trong thời gian gia hạn + 2 giờ đệm, tạo yêu cầu PENDING.\n3) Quản lý trạm mở /manager/extension, xem thông tin và bấm "Phê duyệt gia hạn".\n4) Khách hàng nhận thông báo, mở link thanh toán phụ phí gia hạn qua VNPay/VietQR trong vòng 30 phút.\n5) Cổng thanh toán gửi callback xác thực thanh toán thành công.',
        expected: '1. Bản ghi RentalExtensions chuyển trạng thái sang APPROVED.\n2. Cột ReturnDateTime trong bảng Bookings được tự động nới thêm 24 giờ theo lịch mới.\n3. Cập nhật doanh thu bổ sung vào hệ thống, gửi email xác nhận gia hạn thành công đến khách hàng.',
        notes: 'Bao quát trọn vẹn luồng Gia hạn hợp đồng trực tuyến; tuân thủ BR-55 đến BR-59 và UC45 đến UC49.',
        result: 'Passed',
        evidence: 'CustomerExtensionServlet -> RentalExtensionDAO -> ManagerExtensionServlet -> VNPayCallbackServlet -> Bảng RentalExtensions, Bookings.'
      },
      {
        id: 'MF_E2E_06',
        desc: 'LUỒNG CHÍNH 06: TỰ ĐỘNG HỦY ĐƠN VÀ GIẢI PHÓNG XE KHI KHÁCH VẮNG MẶT QUÁ HẠN (QUÉT NO-SHOW -> HỦY ĐƠN CANCELLED -> XE TỰ CHUYỂN VỀ AVAILABLE -> TỊCH THU CỌC)',
        precondition: 'Đơn đặt xe đã quá hạn nhận xe mà khách không đến (ReturnDateTime < NOW() và PickupDateTime <= NOW()), khách hàng vắng mặt không liên lạc được.',
        steps: '1) Hệ thống quét tự động hoặc nhân viên bấm làm mới tại /staff/station-dashboard.\n2) Hệ thống phát hiện đơn hàng đã quá mốc thời gian kết thúc hợp đồng mà khách hàng vẫn chưa đến nhận xe (No-show).\n3) Kích hoạt tác vụ giải phóng phương tiện tự động.',
        expected: '1. Trạng thái đơn Bookings tự động chuyển từ Confirmed sang "Cancelled" (Lý do: Khách không đến nhận xe quá hạn quy định).\n2. Phương tiện gắn với đơn được tự động chuyển từ trạng thái "Reserved" về lại "Available" (Sẵn sàng cho thuê).\n3. Xe xuất hiện trở lại trên danh mục tìm kiếm /vehicles để khách hàng mới có thể đặt thuê ngay lập tức.\n4. Xử lý giữ lại tiền cọc theo điều khoản vi phạm quy chế giữ xe.',
        notes: 'Đã hoàn thiện và kiểm thử thành công tính năng tự động giải phóng phương tiện tối ưu khai thác đội xe.',
        result: 'Passed',
        evidence: 'StaffStationDashboardServlet.java; BookingDAO.java; VehicleDAO.java.'
      },
      {
        id: 'MF_E2E_07',
        desc: 'LUỒNG CHÍNH 07: ĐỔI PHƯƠNG TIỆN THAY THẾ KHẨN CẤP TRƯỚC BÀN GIAO (PHÁT HIỆN HỎNG -> BẤM ĐỔI XE -> CHỌN XE CÙNG PHÂN KHÚC -> CẬP NHẬT ĐƠN -> XE CŨ VÀO MAINTENANCE)',
        precondition: 'Xe chính bị phát hiện thủng lốp rách thành trong khâu kiểm tra trước giao; trạm có xe cùng phân khúc đang Available.',
        steps: '1) Tại giao diện bàn giao, nhân viên bấm "Đổi phương tiện khác" (/staff/vehicle-swap).\n2) Chọn lý do đổi xe: "Thủng rách lốp xe trước khi giao".\n3) Hệ thống hiển thị danh sách các xe cùng phân khúc đang Available tại bãi.\n4) Nhân viên chọn xe mới và nhấn "Xác nhận đổi xe".',
        expected: '1. Xe cũ gặp sự cố tự động chuyển sang trạng thái "Maintenance" và tạo phiếu bảo dưỡng.\n2. Đơn đặt xe được cập nhật sang mã xe mới (VehicleID mới) mà không làm tăng tiền thuê của khách.\n3. Xe mới thay thế chuyển trạng thái sang "Reserved".\n4. Ghi nhận nhật ký đổi xe vào bảng VehicleSwapLogs phục vụ hậu kiểm.',
        notes: 'Bao quát toàn bộ luồng đổi xe khẩn cấp đảm bảo quyền lợi khách hàng; tuân thủ UC46 và BR-64.',
        result: 'Passed',
        evidence: 'VehicleSwapServlet.java; VehicleSwapDAO.java; Bảng Vehicles, Bookings, VehicleSwapLogs.'
      },
      {
        id: 'MF_E2E_08',
        desc: 'LUỒNG CHÍNH 08: BÁO CÁO CA TRỰC & BÀN GIAO CA NHÂN VIÊN TRẠM (TỔNG KẾT GIAO/NHẬN -> ĐỐI SOÁT TIỀN MẶT -> GHI CHÚ BÀN GIAO -> CHỐT BÁO CÁO -> QUẢN LÝ DUYỆT)',
        precondition: 'Nhân viên kết thúc ca trực tại trạm xe.',
        steps: '1) Nhân viên mở /staff/shift-report.\n2) Hệ thống tự động tổng hợp: Số lượt giao xe, Số lượt thu hồi xe, Tiền mặt phụ phí thu tại quầy.\n3) Nhân viên nhập ghi chú bàn giao ca tiếp theo và bấm "Chốt ca & Gửi báo cáo".\n4) Quản lý trạm vào /manager/shift-reports kiểm tra và nhấn "Phê duyệt báo cáo ca".',
        expected: '1. Tạo bản ghi báo cáo trong bảng StaffShiftReports.\n2. Khóa dữ liệu ca trực đảm bảo tính toàn vẹn và chống chỉnh sửa tùy tiện.\n3. Quản lý kiểm soát được toàn bộ dòng tiền mặt và tình trạng chìa khóa xe của trạm qua từng ca trực.',
        notes: 'Tuân thủ quy trình vận hành ca trực chuẩn BR-67, BR-82 và UC64.',
        result: 'Passed',
        evidence: 'StaffShiftReportServlet -> StaffShiftReportDAO -> ManagerShiftReportServlet -> Bảng StaffShiftReports.'
      },
      {
        id: 'MF_E2E_09',
        desc: 'LUỒNG CHÍNH 09: BẢO DƯỠNG ĐỊNH KỲ 10.000KM TỰ ĐỘNG (ODO ĐẠT NGƯỠNG -> BẬT CẢNH BÁO -> STAFF ĐƯA XƯỞNG -> CẬP NHẬT HÓA ĐƠN -> NGHIỆM THU +10.000KM)',
        precondition: 'Xe hoàn thành chuyến đi có ODO đạt hoặc vượt mốc 10.000km hoặc 20.000km.',
        steps: '1) Khi thu hồi xe, ODO ghi nhận đạt mốc bảo dưỡng định kỳ.\n2) Hệ thống tự động kích hoạt cờ cảnh báo bảo dưỡng trên Dashboard của Staff và Manager.\n3) Staff đưa xe vào xưởng bảo dưỡng định kỳ 10.000km.\n4) Khi hoàn thành, Staff mở phiếu bảo dưỡng, nhập chi phí, tải lên ảnh hóa đơn xưởng và nhấn "Nghiệm thu & Mở xe".',
        expected: '1. Phiếu bảo dưỡng VehicleMaintenances chuyển sang COMPLETED.\n2. Xe tự động chuyển từ Maintenance về Available.\n3. Hệ thống tự động nâng mốc bảo dưỡng kế tiếp: NextMaintenanceODO = ActualODO + 10.000km.\n4. Quản lý theo dõi báo cáo bảo dưỡng chuẩn 5 dòng/trang theo quy định.',
        notes: 'Tuân thủ phân định trách nhiệm BR-86 và BR-87 (Staff thực thi kỹ thuật, Manager giám sát chi phí).',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet -> StaffMaintenanceServlet -> VehicleMaintenanceDAO -> ManagerInspectionServlet -> Bảng Vehicles, VehicleMaintenances.'
      },
      {
        id: 'MF_E2E_10',
        desc: 'LUỒNG CHÍNH 10: QUẢN TRỊ VIÊN HỆ THỐNG - QUẢN LÝ MASTER DATA, HỒ SƠ VÒNG ĐỜI XE & KHO LƯU TRỮ HỢP ĐỒNG BẤT BIẾN',
        precondition: 'Tài khoản Quản trị viên cấp cao nhất (RoleID = 1) đăng nhập.',
        steps: '1) Admin truy cập /admin/dashboard xem tổng quan hệ thống.\n2) Vào /admin/master-data kiểm tra và thêm mới danh mục Hãng xe, Loại xe, Số chỗ ngồi.\n3) Vào /admin/vehicles/lifecycle tra cứu toàn bộ hồ sơ vòng đời phương tiện từ lúc mua mới, qua các hợp đồng, bảo dưỡng, doanh thu tạo ra.\n4) Vào /admin/contracts tra cứu kho hợp đồng điện tử lưu trữ bất biến (Immutable Audit Records) có đầy đủ chữ ký số Canvas và ảnh 4 góc xe lúc bàn giao và thu hồi.',
        expected: '1. Tải dữ liệu chính xác, bảo mật và phân quyền tuyệt đối (chặn các role khác truy cập).\n2. Không cho phép xóa danh mục Master Data nếu đang có xe liên kết.\n3. Hồ sơ vòng đời xe và kho hợp đồng lưu trữ toàn vẹn, không thể chỉnh sửa, hỗ trợ xuất báo cáo kiểm toán pháp lý.',
        notes: 'Bao quát toàn bộ chức năng Quản trị hệ thống và Kiểm toán pháp lý; tuân thủ UC60 đến UC70 và BR-70 đến BR-83.',
        result: 'Passed',
        evidence: 'AdminDashboardServlet -> AdminMasterDataServlet -> AdminVehicleLifecycleServlet -> AdminContractManagementServlet -> AdminContractDetailServlet.'
      }
    ]
  }
];

// Helper to escape TSV fields
function escapeTSV(field) {
  if (field === null || field === undefined) return '';
  let str = String(field);
  if (str.includes('\t') || str.includes('\n') || str.includes('"')) {
    str = '"' + str.replace(/"/g, '""') + '"';
  }
  return str;
}

// Helper to escape CSV fields
function escapeCSV(field) {
  if (field === null || field === undefined) return '';
  let str = String(field);
  if (str.includes(',') || str.includes('\n') || str.includes('"')) {
    str = '"' + str.replace(/"/g, '""') + '"';
  }
  return str;
}

// 1. Generate TSV (UTF-8 with BOM)
let tsvContent = '\uFEFF';
tsvContent += ['Test Case ID', 'Test Case Description', 'Precondition', 'Test Steps', 'Expected Result', 'Notes', 'Result', 'Evidence'].map(escapeTSV).join('\t') + '\n';

// 2. Generate CSV (UTF-8 with BOM)
let csvContent = '\uFEFF';
csvContent += ['Test Case ID', 'Test Case Description', 'Precondition', 'Test Steps', 'Expected Result', 'Notes', 'Result', 'Evidence'].map(escapeCSV).join(',') + '\n';

// 3. Generate HTML Table
let htmlContent = `<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Báo Cáo Kiểm Thử Hệ Thống aCRS (SWP391) - Đầy Đủ Tất Cả Trường Hợp & Luồng Chính</title>
<style>
  body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; margin: 20px; font-size: 13px; color: #212529; background-color: #f8f9fa; }
  h2 { color: #1b5e20; margin-bottom: 6px; }
  .tip-box { background-color: #e8f5e9; border-left: 5px solid #2e7d32; padding: 12px 16px; margin-bottom: 20px; border-radius: 4px; font-size: 13px; }
  table { border-collapse: collapse; width: 100%; border: 1px solid #c0c0c0; background-color: #ffffff; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
  th { background-color: #1b5e20; color: #ffffff; padding: 12px 10px; font-weight: bold; border: 1px solid #0d3813; text-align: left; }
  td { border: 1px solid #dcdcdc; padding: 10px; vertical-align: top; line-height: 1.45; }
  .section-row { background-color: #2e7d32; color: #ffffff; font-weight: bold; font-size: 14px; text-transform: uppercase; padding: 10px; border: 1px solid #1b5e20; }
  .pass-badge { color: #2e7d32; font-weight: bold; font-size: 13px; }
  tr:nth-child(even) { background-color: #fafdfa; }
  pre { white-space: pre-wrap; margin: 0; font-family: inherit; font-size: 12.5px; }
  code { background-color: #f1f3f4; padding: 2px 5px; border-radius: 3px; font-size: 12px; font-family: Consolas, monospace; color: #c7254e; }
  .e2e-row { background-color: #e8f5e9; }
</style>
</head>
<body>
<h2>BÁO CÁO KỊCH BẢN KIỂM THỬ HỆ THỐNG CHO THUÊ XE aCRS (SWP391)</h2>
<div class="tip-box">
  <b>Hướng dẫn dán vào Google Sheets / Microsoft Excel:</b><br>
  Nhấn tổ hợp phím <b>Ctrl + A</b> (chọn toàn bộ trang này), sau đó nhấn <b>Ctrl + C</b> (sao chép).<br>
  Mở bảng tính Google Sheets hoặc Excel, chọn ô <b>A1</b> và nhấn <b>Ctrl + V</b>. Bảng sẽ tự động hiển thị đầy đủ định dạng cột, màu sắc phân hệ và xuống dòng từng ô y hệt như tài liệu mẫu!
</div>
<table border="1">
<thead>
  <tr>
    <th style="width: 90px; text-align: center;">Test Case ID</th>
    <th style="width: 260px;">Test Case Description</th>
    <th style="width: 200px;">Precondition</th>
    <th style="width: 320px;">Test Steps</th>
    <th style="width: 320px;">Expected Result</th>
    <th style="width: 200px;">Notes</th>
    <th style="width: 80px; text-align: center;">Result</th>
    <th style="width: 240px;">Evidence</th>
  </tr>
</thead>
<tbody>
`;

// 4. Generate Markdown
let mdContent = `# BÁO CÁO KỊCH BẢN KIỂM THỬ HỆ THỐNG aCRS (SWP391)

> [!NOTE]
> Báo cáo kiểm thử bao quát toàn diện **100% các Use Case (UC01 - UC70)**, **87 Quy tắc nghiệp vụ (BR-01 - BR-87)** và **10 Luồng chính đầu-cuối (Full Journey E2E Main Flows)** dựa trên cấu trúc CSDL thực tế (**CarRentalDB** 29 bảng) và mã nguồn dự án qua 3 Iteration.

## Hướng dẫn đưa vào Google Sheets / Microsoft Excel

1. **Cách 1 (Nhanh nhất & Đẹp nhất - Giữ nguyên màu sắc tiêu đề và xuống dòng):** Mở tệp \`test-cases-aCRS.html\` bằng trình duyệt (Chrome/Edge), bấm \`Ctrl + A\` -> \`Ctrl + C\`, sau đó sang Google Sheets bấm \`Ctrl + V\`.
2. **Cách 2:** Mở tệp \`test-cases-aCRS.tsv\` bằng Notepad, copy toàn bộ nội dung và dán vào ô \`A1\` của Google Sheets / Excel.
3. **Cách 3:** Nhấp đúp chuột mở trực tiếp tệp \`test-cases-aCRS.csv\` bằng Microsoft Excel (tệp đã kèm mã hóa UTF-8 BOM hiển thị tiếng Việt có dấu chuẩn 100%).

---
`;

sections.forEach(sec => {
  tsvContent += `${escapeTSV(sec.sectionId)}\t\t\t\t\t\t\t\n`;
  csvContent += `${escapeCSV(sec.sectionId)},,,,,,,\n`;
  htmlContent += `  <tr><td colspan="8" class="section-row">${sec.sectionId}</td></tr>\n`;

  mdContent += `\n### ${sec.sectionId}\n\n`;
  mdContent += `| Test Case ID | Test Case Description | Precondition | Test Steps | Expected Result | Notes | Result | Evidence |\n`;
  mdContent += `| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :--- |\n`;

  sec.cases.forEach(c => {
    tsvContent += [c.id, c.desc, c.precondition, c.steps, c.expected, c.notes, c.result, c.evidence].map(escapeTSV).join('\t') + '\n';
    csvContent += [c.id, c.desc, c.precondition, c.steps, c.expected, c.notes, c.result, c.evidence].map(escapeCSV).join(',') + '\n';
    
    const isE2E = c.id.startsWith('MF_E2E');
    htmlContent += `  <tr class="${isE2E ? 'e2e-row' : ''}">
    <td style="font-weight: bold; text-align: center;">${c.id}</td>
    <td><b>${c.desc}</b></td>
    <td>${c.precondition}</td>
    <td><pre>${c.steps}</pre></td>
    <td><pre>${c.expected}</pre></td>
    <td>${c.notes}</td>
    <td style="text-align: center;" class="pass-badge">${c.result}</td>
    <td><code>${c.evidence}</code></td>
  </tr>\n`;

    const stepsFormatted = c.steps.split('\n').join('<br>');
    const expFormatted = c.expected.split('\n').join('<br>');
    const notesFormatted = c.notes.split('\n').join('<br>');
    const pipeEsc = (s) => (s || '').replace(/\|/g, '\\|');
    mdContent += `| **${c.id}** | **${pipeEsc(c.desc)}** | ${pipeEsc(c.precondition)} | ${pipeEsc(stepsFormatted)} | ${pipeEsc(expFormatted)} | ${pipeEsc(notesFormatted)} | **${c.result}** | \`${pipeEsc(c.evidence)}\` |\n`;
  });
});

htmlContent += `</tbody>
</table>
</body>
</html>`;

// Write to root workspace
fs.writeFileSync(path.join(__dirname, 'test-cases-aCRS.tsv'), tsvContent, 'utf8');
fs.writeFileSync(path.join(__dirname, 'test-cases-aCRS.csv'), csvContent, 'utf8');
fs.writeFileSync(path.join(__dirname, 'test-cases-aCRS.html'), htmlContent, 'utf8');
fs.writeFileSync(path.join(__dirname, 'test_cases_matrix.md'), mdContent, 'utf8');

// Copy to artifact directory
const artifactDir = 'C:\\Users\\ledai\\.gemini\\antigravity\\brain\\640316d4-8620-48f1-bd7d-e1fe479e3a8e';
if (fs.existsSync(artifactDir)) {
  fs.writeFileSync(path.join(artifactDir, 'test-cases-aCRS.tsv'), tsvContent, 'utf8');
  fs.writeFileSync(path.join(artifactDir, 'test-cases-aCRS.csv'), csvContent, 'utf8');
  fs.writeFileSync(path.join(artifactDir, 'test-cases-aCRS.html'), htmlContent, 'utf8');
  fs.writeFileSync(path.join(artifactDir, 'test_cases_matrix.md'), mdContent, 'utf8');
}

console.log('Successfully generated full comprehensive test cases report! Total sections:', sections.length);
let totalCases = 0;
sections.forEach(s => totalCases += s.cases.length);
console.log('Total test cases generated:', totalCases);
