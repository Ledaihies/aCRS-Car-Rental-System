const fs = require('fs');
const path = require('path');

const sections = [
  {
    sectionId: 'A. XÁC THỰC & QUẢN LÝ TÀI KHOẢN (AUTHENTICATION & ACCOUNT)',
    cases: [
      {
        id: 'TC_001',
        desc: 'Đăng nhập hệ thống bằng email và mật khẩu (Customer, Staff, Manager, Admin)',
        precondition: 'Tài khoản đã tồn tại trong hệ thống, trạng thái hoạt động (IsActive = 1), mật khẩu đã mã hóa BCrypt trong CSDL.',
        steps: '1) Mở trình duyệt, truy cập /login.\n2) Nhập Email và Mật khẩu chính xác.\n3) (Tùy chọn) Tích chọn "Ghi nhớ đăng nhập".\n4) Nhấn nút "Đăng nhập".',
        expected: '1. Hệ thống xác thực mật khẩu qua BCrypt.checkpw() thành công.\n2. Cấp phiên làm việc (Session) và lưu trữ thông tin User, phân quyền Role.\n3. Điều hướng chính xác theo vai trò: Admin -> /admin/dashboard, Manager -> /manager/dashboard, Staff -> /staff/station-dashboard, Customer -> /home.',
        notes: 'Phiên đăng nhập được duy trì; Cookie ghi nhớ 30 ngày (nếu chọn); Tài khoản bị khóa (IsActive = 0) bị từ chối đăng nhập với thông báo lỗi rõ ràng.',
        result: 'Passed',
        evidence: 'LoginServlet.java; UserDAO.login(); Bảng Users, Roles.'
      },
      {
        id: 'TC_002',
        desc: 'Đăng nhập bằng tài khoản Google (OAuth 2.0)',
        precondition: 'Hệ thống đã cấu hình Client ID và Secret Google OAuth; tài khoản Google đã được kích hoạt.',
        steps: '1) Tại màn hình /login, nhấn nút "Đăng nhập bằng Google".\n2) Đồng ý cấp quyền trên màn hình xác thực tài khoản Google.\n3) Trình duyệt nhận phản hồi callback từ máy chủ Google.',
        expected: '1. Hệ thống đọc thông tin Email, Họ tên từ Google profile claims.\n2. Kiểm tra nếu email đã tồn tại -> Đăng nhập ngay lập tức với quyền Customer.\n3. Nếu chưa tồn tại -> Tự động tạo hồ sơ khách hàng mới và đăng nhập.\n4. Điều hướng người dùng về trang chủ /home.',
        notes: 'Đăng nhập an toàn một chạm không cần mật khẩu; dữ liệu đồng bộ chính xác vào CSDL.',
        result: 'Passed',
        evidence: 'GoogleAuthServlet.java; GoogleCallbackServlet.java; GoogleAuthConfig.java; UserDAO.java.'
      },
      {
        id: 'TC_003',
        desc: 'Đăng ký tài khoản Khách hàng mới & Xác thực mã OTP qua Email',
        precondition: 'Khách hàng chưa đăng nhập; Email và SĐT chưa từng được sử dụng trong hệ thống; SMTP Mail Service hoạt động bình thường.',
        steps: '1) Mở trang /register.\n2) Nhập Họ tên, Email, Số điện thoại, Ngày sinh (>= 18 tuổi), Mật khẩu và Xác nhận mật khẩu.\n3) Nhấn "Đăng ký".\n4) Kiểm tra hộp thư email nhận mã OTP 6 số.\n5) Nhập mã OTP và nhấn "Xác nhận kích hoạt".',
        expected: '1. Gửi mã OTP thành công đến email đăng ký; chuyển sang giao diện nhập OTP.\n2. Nhập đúng mã OTP -> Tạo mới bản ghi trong bảng Users (RoleID = 4 - Customer, mật khẩu băm BCrypt).\n3. Tự động khởi tạo bản ghi trong bảng CustomerProfiles, tự động đăng nhập và chuyển hướng về /home kèm thông báo chào mừng.',
        notes: 'Kiểm tra chặt chẽ định dạng email, mật khẩu >= 6 ký tự, SĐT Việt Nam hợp lệ. Mã OTP tự hết hạn sau 5 phút.',
        result: 'Passed',
        evidence: 'RegisterServlet.java; EmailUtil.java; UserDAO.insertUser(); Bảng Users, CustomerProfiles.'
      },
      {
        id: 'TC_004',
        desc: 'Quên mật khẩu & Đặt lại mật khẩu mới qua mã OTP Email',
        precondition: 'Tài khoản tồn tại trong hệ thống, trạng thái hoạt động; SMTP Mail Server sẵn sàng.',
        steps: '1) Truy cập /forgot-password.\n2) Nhập Email đã đăng ký và nhấn "Gửi mã xác thực".\n3) Mở email lấy mã OTP và nhập vào ô xác nhận.\n4) Nhập Mật khẩu mới và Nhập lại mật khẩu mới.\n5) Nhấn "Cập nhật mật khẩu".',
        expected: '1. Gửi mã OTP khôi phục vào hòm thư người dùng.\n2. Xác thực OTP hợp lệ và kiểm tra 2 lần nhập mật khẩu mới khớp nhau.\n3. Mã hóa BCrypt mật khẩu mới và cập nhật vào bảng Users; hiển thị thông báo thành công và chuyển hướng về /login.',
        notes: 'Người dùng có thể đăng nhập ngay với mật khẩu mới; chặn thao tác nếu tài khoản không tồn tại hoặc bị khóa.',
        result: 'Passed',
        evidence: 'ForgotPasswordServlet.java; EmailUtil.java; UserDAO.updatePassword(); Bảng Users.'
      },
      {
        id: 'TC_005',
        desc: 'Cập nhật thông tin hồ sơ cá nhân & Tải lên GPLX / CCCD',
        precondition: 'Khách hàng đã đăng nhập tài khoản vào hệ thống.',
        steps: '1) Truy cập mục "Hồ sơ cá nhân" (/customer/profile).\n2) Cập nhật Số CCCD, Ngày cấp, Nơi cấp.\n3) Nhập Số GPLX, Hạng bằng lái (B1/B2/C), Ngày hết hạn bằng lái.\n4) Tải lên ảnh 2 mặt CCCD và 2 mặt GPLX.\n5) Nhấn "Lưu hồ sơ".',
        expected: '1. Kiểm tra tệp ảnh hợp lệ (JPG, PNG, <= 5MB).\n2. Tải tệp lên thư mục lưu trữ hệ thống an toàn.\n3. Cập nhật thông tin vào bảng CustomerProfiles; trạng thái giấy tờ hiển thị "Chờ nhân viên trạm xác thực".',
        notes: 'Yêu cầu GPLX phải còn hiệu lực sử dụng tối thiểu qua ngày kết thúc hợp đồng thuê xe.',
        result: 'Passed',
        evidence: 'CustomerProfileServlet.java; CustomerProfileDAO.java; FileUploadUtil.java; Bảng CustomerProfiles.'
      },
      {
        id: 'TC_006',
        desc: 'Đăng xuất tài khoản khỏi hệ thống',
        precondition: 'Người dùng đang trong phiên đăng nhập với bất kỳ vai trò nào (Customer, Staff, Manager, Admin).',
        steps: '1) Nhấp vào biểu tượng tài khoản trên thanh điều hướng (Navbar).\n2) Nhấn nút "Đăng xuất" (/logout).',
        expected: '1. Phiên làm việc (HttpSession) bị hủy hoàn toàn (session.invalidate()).\n2. Xóa bỏ các cookie xác thực và ghi nhớ phiên.\n3. Chuyển hướng người dùng về trang chủ /home hoặc /login.\n4. Nhấn nút Back trên trình duyệt không thể xem lại các trang quản trị bảo mật.',
        notes: 'Ngăn chặn hoàn toàn việc rò rỉ phiên làm việc trên các thiết bị dùng chung.',
        result: 'Passed',
        evidence: 'LogoutServlet.java; WebFilter.'
      }
    ]
  },
  {
    sectionId: 'B. KHÁCH HÀNG & ĐẶT XE TRỰC TUYẾN (PUBLIC & CUSTOMER JOURNEY)',
    cases: [
      {
        id: 'TC_007',
        desc: 'Xem trang chủ, danh sách xe nổi bật & chính sách thuê xe',
        precondition: 'Khách hàng truy cập hệ thống ở chế độ công khai (chưa đăng nhập hoặc đã đăng nhập).',
        steps: '1) Mở trình duyệt, truy cập địa chỉ trang chủ /home.\n2) Cuộn xem Hero banner, các dòng xe nổi bật, quy trình thuê xe, địa chỉ mạng lưới trạm và cam kết chất lượng.',
        expected: '1. Giao diện trang chủ hiển thị đầy đủ, bố cục cân đối và hỗ trợ responsive trên màn hình máy tính / điện thoại.\n2. Danh sách xe gợi ý hiển thị ảnh thực tế, tên xe, phân hạng, số chỗ, giá thuê/ngày và số tiền cọc bắt buộc.',
        notes: 'Dữ liệu được nạp động từ CSDL bảng Vehicles, CarBrands, CarTypes.',
        result: 'Passed',
        evidence: 'HomeController.java; VehicleDAO.getFeaturedVehicles(); home.jsp.'
      },
      {
        id: 'TC_008',
        desc: 'Tìm kiếm, lọc danh mục phương tiện khả dụng cho thuê',
        precondition: 'CSDL có các xe với nhiều trạng thái khác nhau (Available, Rented, Maintenance, Reserved).',
        steps: '1) Truy cập trang danh mục xe /vehicles.\n2) Chọn các tiêu chí lọc: Hãng xe (Toyota, Mazda, VinFast...), Phân hạng (Sedan, SUV, Hatchback), Số chỗ (4, 5, 7 chỗ), Nhiên liệu (Xăng, Điện, Dầu).\n3) Kéo thanh trượt khoảng giá thuê theo ngày.\n4) Nhấn "Áp dụng bộ lọc".',
        expected: '1. Danh sách chỉ hiển thị các xe có trạng thái chính xác là "Available" (Sẵn sàng cho thuê).\n2. Tuyệt đối không hiển thị xe đang bảo dưỡng (Maintenance), xe đang có khách thuê (Rented) hoặc xe đang đặt trước (Reserved).\n3. Kết quả lọc chính xác theo các tiêu chí đã chọn, hiển thị đúng số lượng xe thỏa mãn.',
        notes: 'Đã hoàn thiện truy vấn lọc cứng WHERE Status = "Available" trong DAO và giao diện JSP.',
        result: 'Passed',
        evidence: 'VehicleSearchController.java; VehicleDAO.searchVehicles(); vehicle-list.jsp.'
      },
      {
        id: 'TC_009',
        desc: 'Xem chi tiết thông số kỹ thuật, hình ảnh & biểu phí phương tiện',
        precondition: 'Người dùng nhấn vào một xe khả dụng bất kỳ trên trang danh sách xe.',
        steps: '1) Tại trang /vehicles, nhấn nút "Chi tiết" hoặc nhấp vào ảnh xe.\n2) Xem các thông số: Hộp số tự động, dung tích bình nhiên liệu / dung lượng pin, tiêu hao nhiên liệu, tiện nghi an toàn.\n3) Xem biểu phí chi tiết: Giá thuê theo ngày, Tiền đặt cọc bắt buộc, Giới hạn km/ngày, Phí phụ thu vượt km và phí trả xe trễ giờ.',
        expected: '1. Hiển thị màn hình /vehicle-detail?id=... với toàn bộ thông tin chi tiết và album ảnh xe từ bảng VehicleImages.\n2. Nút "Thuê ngay" sẵn sàng nhận lệnh để mở form chọn lịch trình đặt xe.',
        notes: 'Nếu xe không ở trạng thái Available, nút thuê xe bị vô hiệu hóa hoặc chuyển sang cảnh báo trạng thái.',
        result: 'Passed',
        evidence: 'VehicleDetailController.java; VehicleDAO.getVehicleById(); vehicle-detail.jsp.'
      },
      {
        id: 'TC_010',
        desc: 'Khởi tạo đơn đặt xe & Kiểm tra xung đột lịch trình (Booking Creation)',
        precondition: 'Khách hàng đã đăng nhập tài khoản; xe được chọn đang có trạng thái Available.',
        steps: '1) Tại trang chi tiết xe, chọn Ngày/Giờ nhận xe (PickupDateTime) và Ngày/Giờ trả xe (ReturnDateTime).\n2) Chọn trạm nhận và trả xe.\n3) Tích chọn đồng ý với Điều khoản và Quy chế thuê xe tự lái.\n4) Nhấn nút "Tiến hành đặt xe".',
        expected: '1. Hệ thống kiểm tra hợp lệ: Giờ nhận xe phải sau thời điểm hiện tại tối thiểu 2 giờ; Thời gian thuê tối thiểu 4 giờ.\n2. Hệ thống tự động tính toán tổng số tiền: Tiền thuê theo ngày + Phí bảo hiểm + Tiền cọc xe (DepositAmount).\n3. Tạo bản ghi đơn hàng mới trong bảng Bookings với trạng thái Pending, mã đơn sinh tự động (vd: BK-...).\n4. Chuyển hướng người dùng sang trang thanh toán /booking-confirmation.',
        notes: 'Tự động kiểm tra không trùng lịch với các đơn đặt xe đã xác nhận khác của cùng phương tiện.',
        result: 'Passed',
        evidence: 'BookingConfirmationController.java; BookingDAO.createBooking(); Bảng Bookings.'
      },
      {
        id: 'TC_011',
        desc: 'Thanh toán tiền cọc thuê xe qua Cổng trực tuyến VNPay Sandbox',
        precondition: 'Đơn đặt xe ở trạng thái Pending; cổng thanh toán VNPay Sandbox cấu hình đúng mã TmnCode và HashSecret.',
        steps: '1) Tại trang xác nhận thanh toán, chọn phương thức "Cổng VNPay (Thẻ ATM nội địa / QR / Visa)".\n2) Nhấn nút "Thanh toán ngay".\n3) Chuyển hướng sang cổng thanh toán VNPay Sandbox.\n4) Nhập thông tin thẻ thử nghiệm NCB và mã OTP SMS 123456.\n5) Nhấn "Xác nhận".',
        expected: '1. VNPay xử lý thành công và điều hướng callback về URL /vnpay-callback.\n2. Hệ thống kiểm tra chữ ký Secure Hash hợp lệ.\n3. Ghi nhận giao dịch vào bảng PaymentTransactions với trạng thái SUCCESS.\n4. Cập nhật trạng thái đơn Bookings từ Pending sang Confirmed.\n5. Tự động chuyển trạng thái xe sang Reserved (Đã đặt trước giữ xe).',
        notes: 'Nếu khách hàng hủy giao dịch tại cổng VNPay, đơn hàng giữ nguyên Pending để cho phép khách thanh toán lại.',
        result: 'Passed',
        evidence: 'VNPayPaymentServlet.java; VNPayCallbackServlet.java; VNPayConfig.java; PaymentTransactionDAO.java.'
      },
      {
        id: 'TC_012',
        desc: 'Thanh toán tiền cọc qua mã VietQR động & Webhook tự động đối soát',
        precondition: 'Đơn đặt xe ở trạng thái Pending; hệ thống tích hợp API sinh mã chuẩn NAPAS 247 VietQR.',
        steps: '1) Tại màn hình thanh toán, chọn phương thức "Chuyển khoản VietQR".\n2) Nhấn "Tạo mã QR chuyển khoản".\n3) Hệ thống hiển thị mã QR kèm Số tài khoản ngân hàng, Tên người thụ hưởng, Số tiền cọc chính xác và Cú pháp nội dung chứa mã đơn (vd: ACRS BK-12345).\n4) Khách hàng quét mã chuyển khoản hoặc giả lập webhook gửi thông báo về /vietqr-notify.',
        expected: '1. Giao diện hiển thị đếm ngược 15 phút giữ mã QR thanh toán.\n2. Khi nhận tín hiệu thanh toán khớp đúng mã đơn và số tiền, giao diện tự động cập nhật "Thanh toán thành công" qua WebSocket / AJAX Polling.\n3. Ghi nhận bản ghi PaymentTransactions, cập nhật đơn Bookings thành Confirmed và chuyển xe sang Reserved.',
        notes: 'Chặn giao dịch nếu chuyển sai cú pháp hoặc thiếu tiền cọc bắt buộc.',
        result: 'Passed',
        evidence: 'VietQrPaymentServlet.java; VietQrNotificationServlet.java; PaymentTransactionDAO.java.'
      },
      {
        id: 'TC_013',
        desc: 'Xem lịch sử và danh sách đơn đặt xe cá nhân',
        precondition: 'Khách hàng đã đăng nhập tài khoản, đã phát sinh ít nhất một đơn đặt xe trong quá khứ.',
        steps: '1) Mở menu tài khoản, chọn "Lịch sử đặt xe" (/customer/bookings).\n2) Nhấp chuyển đổi giữa các tab trạng thái: Tất cả, Chờ nhận xe (Confirmed), Đang thuê (In Progress), Hoàn tất (Completed), Đã hủy (Cancelled).',
        expected: '1. Danh sách hiển thị chính xác các đơn hàng thuộc về riêng khách hàng đó (không xem được đơn của người khác).\n2. Mỗi đơn hàng hiển thị đầy đủ: Mã đơn, Hình ảnh & Tên xe, Biển số, Thời gian nhận/trả, Tổng chi phí và Trạng thái đơn hàng kèm nút "Xem chi tiết".',
        notes: 'Danh sách được phân trang rõ ràng, sắp xếp theo thời gian mới nhất lên đầu.',
        result: 'Passed',
        evidence: 'CustomerBookingsServlet.java; BookingDAO.getBookingsByCustomerId(); customer-bookings.jsp.'
      },
      {
        id: 'TC_014',
        desc: 'Xem chi tiết đơn đặt xe & Xuất hóa đơn điện tử PDF',
        precondition: 'Đơn đặt xe tồn tại hợp lệ và thuộc sở hữu của khách hàng đang đăng nhập.',
        steps: '1) Tại trang danh sách đơn đặt xe, nhấn nút "Chi tiết" của một đơn bất kỳ.\n2) Xem các chi tiết: Hợp đồng số, Điều khoản giao nhận, Chi phí thuê, Tiền cọc đã thanh toán, Phụ phí phát sinh (nếu có).\n3) Nhấn nút "In hóa đơn / Tải PDF" (/invoice?bookingId=...).',
        expected: '1. Hiển thị trang hóa đơn điện tử định dạng chuẩn thanh toán với đầy đủ thông tin pháp nhân trạm xe, mã hợp đồng và mã vạch/mã QR.\n2. Nhấn in mở hộp thoại Print của trình duyệt cho phép lưu PDF hoặc in ấn trực tiếp.',
        notes: 'Chặn truy cập trái phép: Nếu cố tình sửa bookingId trên URL sang đơn của khách khác, hệ thống chặn với mã lỗi 403 Forbidden.',
        result: 'Passed',
        evidence: 'InvoiceServlet.java; BookingDAO.java; invoice.jsp.'
      },
      {
        id: 'TC_015',
        desc: 'Khách hàng yêu cầu hủy đơn đặt xe & Hoàn tiền cọc theo chính sách',
        precondition: 'Đơn đặt xe ở trạng thái Confirmed; thời điểm hiện tại cách thời gian nhận xe tối thiểu 24 giờ.',
        steps: '1) Tại trang chi tiết đơn đặt xe, nhấn nút "Hủy đơn đặt xe" (/booking/cancel).\n2) Chọn lý do hủy đơn (Thay đổi kế hoạch cá nhân, Tìm được xe khác...).\n3) Xác nhận đồng ý với tỷ lệ hoàn cọc quy định và nhấn "Xác nhận hủy đơn".',
        expected: '1. Hệ thống kiểm tra điều kiện hủy: Hủy trước 24 giờ -> Hoàn 100% tiền cọc; Hủy sát giờ -> Áp dụng trừ phí giữ xe theo cấu hình.\n2. Trạng thái đơn Bookings chuyển sang "Cancelled".\n3. Trạng thái xe trong bảng Vehicles lập tức được giải phóng về "Available" để khách hàng khác có thể đặt thuê.\n4. Tạo bản ghi giao dịch hoàn trả trong DepositSettlements.',
        notes: 'Tuyệt đối không cho phép hủy đơn nếu đơn đã chuyển sang trạng thái "In Progress" (Đang bàn giao / Đang thuê).',
        result: 'Passed',
        evidence: 'CancelBookingServlet.java; BookingDAO.cancelBooking(); DepositSettlementDAO.java.'
      },
      {
        id: 'TC_016',
        desc: 'Khách hàng gửi yêu cầu gia hạn thời gian thuê xe (Rental Extension)',
        precondition: 'Đơn đặt xe đang trong thời gian thuê (In Progress); phương tiện không bị khách hàng khác đặt lịch nối tiếp.',
        steps: '1) Tại trang đơn đặt xe đang thuê, nhấn nút "Gia hạn thời gian thuê" (/customer/extension).\n2) Chọn Ngày/Giờ trả xe mới (gia hạn thêm x giờ hoặc x ngày).\n3) Xem hệ thống tính toán chi phí gia hạn ước tính (đơn giá ngày + phụ phí nếu có).\n4) Nhấn "Gửi yêu cầu gia hạn".',
        expected: '1. Hệ thống tự động kiểm tra lịch điều phối xe: Đảm bảo xe không bị trùng lịch với bất kỳ đơn đặt xe nào liền sau.\n2. Tạo bản ghi yêu cầu mới trong bảng RentalExtensions với trạng thái PENDING.\n3. Hiển thị thông báo yêu cầu đã được gửi đến Quản lý trạm để chờ xét duyệt.',
        notes: 'Nếu xe đã có khách tiếp theo đặt trước, hệ thống hiển thị thông báo từ chối gia hạn và đề nghị khách trả xe đúng hạn hoặc liên hệ đổi xe.',
        result: 'Passed',
        evidence: 'CustomerExtensionServlet.java; RentalExtensionDAO.java; Bảng RentalExtensions.'
      },
      {
        id: 'TC_017',
        desc: 'Khách hàng gửi báo cáo sự cố bất ngờ trên hành trình (On-road Incident Report)',
        precondition: 'Hợp đồng đang có hiệu lực (In Progress); khách gặp va chạm giao thông hoặc sự cố kỹ thuật dọc đường.',
        steps: '1) Tại trang chi tiết chuyến đi, nhấn nút "Báo cáo sự cố khẩn cấp" (/customer/incident).\n2) Chọn phân loại sự cố: Va chạm giao thông, Nổ lốp/thủng lốp, Đèn báo lỗi động cơ, Chết ắc quy/hết điện.\n3) Nhập vị trí hiện trường (Địa chỉ/Tọa độ GPS) và mô tả tóm tắt diễn biến.\n4) Chụp và tải lên từ 3 đến 5 ảnh hiện trường sự cố.\n5) Nhấn "Gửi báo cáo & Yêu cầu cứu hộ".',
        expected: '1. Tạo bản ghi mới trong bảng IncidentDamageCases với trạng thái PENDING.\n2. Lưu trữ toàn bộ ảnh hiện trường vào bảng IncidentImages.\n3. Gửi cảnh báo khẩn cấp đến màn hình điều phối của Quản lý trạm và Đội kỹ thuật trạm.\n4. Hiển thị số Hotline cứu hộ 24/7 để khách hàng liên hệ ứng cứu khẩn cấp.',
        notes: 'Ghi nhận chính xác mốc thời gian và vị trí xảy ra sự cố làm bằng chứng pháp lý đối soát bảo hiểm.',
        result: 'Passed',
        evidence: 'CustomerIncidentServlet.java; IncidentDamageDAO.java; IncidentImageDAO.java.'
      }
    ]
  },
  {
    sectionId: 'C. NHÂN VIÊN TRẠM XE & TÁC NGHIỆP TẠI BÃI (STAFF STATION & LOT OPERATIONS)',
    cases: [
      {
        id: 'TC_018',
        desc: 'Xem Bảng điều khiển tác nghiệp Trạm xe (Staff Station Dashboard)',
        precondition: 'Nhân viên trạm (RoleID = 3) đã đăng nhập hệ thống và được phân công trạm trực.',
        steps: '1) Nhân viên truy cập /staff/station-dashboard.\n2) Quan sát các thẻ thống kê: Số xe cần giao hôm nay, Số xe cần thu hồi hôm nay, Tình trạng bãi đỗ (Số xe sẵn sàng, số xe bảo dưỡng).\n3) Kiểm tra danh sách cảnh báo khách quá hạn không đến nhận xe (No-show alerts).',
        expected: '1. Hiển thị chính xác các số liệu thống kê thời gian thực của trạm được phân công phụ trách.\n2. Các danh sách xe cần giao và xe cần thu hồi sắp xếp theo thứ tự mốc giờ gần nhất lên trước.',
        notes: 'Dữ liệu được cập nhật tức thì khi có biến động giao nhận từ CSDL bảng Bookings và Vehicles.',
        result: 'Passed',
        evidence: 'StaffStationDashboardServlet.java; StaffStationDashboardDAO.java; staff-station-dashboard.jsp.'
      },
      {
        id: 'TC_019',
        desc: 'Tìm kiếm & Tra cứu mã đơn đặt xe nhanh tại quầy trạm (Booking Search)',
        precondition: 'Khách hàng có mặt tại trạm đọc mã đơn, SĐT hoặc xuất trình giấy tờ tùy thân.',
        steps: '1) Nhân viên truy cập mục "Tra cứu đơn đặt xe" (/staff/booking-search).\n2) Nhập Mã đơn (vd: BK-TEST-GIAOXE), Số điện thoại khách hoặc Biển số xe.\n3) Nhấn nút "Tìm kiếm".',
        expected: '1. Trả về đúng thông tin đơn hàng khớp với tiêu chí tìm kiếm.\n2. Hiển thị tình trạng cọc: Đã đủ cọc / Chưa đủ cọc, Thông tin xe, Thời gian thuê và các nút tác nghiệp: "Đối soát hồ sơ", "Kiểm tra trước giao", "Bàn giao xe".',
        notes: 'Hỗ trợ tìm kiếm không phân biệt chữ hoa/thường và tìm kiếm gần đúng theo chuỗi số điện thoại.',
        result: 'Passed',
        evidence: 'BookingSearchServlet.java; BookingSearchDAO.java; booking-search.jsp.'
      },
      {
        id: 'TC_020',
        desc: 'Kiểm tra đối soát hồ sơ pháp lý CCCD & GPLX khách hàng tại quầy (Customer Verification)',
        precondition: 'Khách hàng xuất trình bản gốc CCCD và GPLX tại quầy tiếp đón trạm xe.',
        steps: '1) Tại giao diện xử lý đơn, chọn "Đối soát hồ sơ khách hàng" (/staff/customer-verification).\n2) Đối chiếu ảnh chụp giấy tờ khách đã tải lên với giấy tờ gốc xuất trình thực tế.\n3) Kiểm tra tính hợp lệ: GPLX đúng hạng xe (B1/B2/C), còn hạn sử dụng, thông tin số CCCD trùng khớp.\n4) Chọn kết quả: "Hồ sơ hợp lệ - Phê duyệt" hoặc "Từ chối hồ sơ (nêu rõ lý do)".\n5) Nhấn "Xác nhận đối soát".',
        expected: '1. Cập nhật trạng thái xác minh trong CustomerProfiles thành VERIFIED.\n2. Ghi nhận mã nhân viên thực hiện (VerifiedByStaffId) và mốc thời gian đối soát.\n3. Hệ thống mở khóa cho phép thực hiện bước tiếp theo là kiểm định bàn giao xe.',
        notes: 'Nếu từ chối, bắt buộc nhập lý do từ chối (vd: GPLX hết hạn, không mang bản gốc) và gửi thông báo cho khách.',
        result: 'Passed',
        evidence: 'CustomerVerificationServlet.java; CustomerProfileDAO.java; customer-verification.jsp.'
      },
      {
        id: 'TC_021',
        desc: 'Kiểm định kỹ thuật tiền bàn giao & Chụp ảnh 4 góc xe (Pre-Handover Inspection)',
        precondition: 'Hồ sơ khách hàng đã được phê duyệt hợp lệ; phương tiện ở trạng thái Available hoặc Reserved.',
        steps: '1) Nhân viên mở màn hình /staff/pre-handover-inspection?bookingId=...\n2) Cùng khách hàng kiểm tra thực tế: Nhập số ODO hiện tại và Mức nhiên liệu/tỷ lệ pin hiện tại.\n3) Tích chọn danh mục checklist: Đèn chiếu sáng, Còi xe, Gạt mưa, Điều hòa không khí, Lốp xe & Lốp dự phòng, Bộ đồ nghề cứu hộ.\n4) Chụp và tải lên bắt buộc 4 ảnh góc xe: Góc trước đầu xe, Góc sau đuôi xe, Sườn bên lái, Sườn bên phụ.\n5) Ghi chú các vết xước dăm cũ có sẵn trên thân xe (nếu có).\n6) Nhấn "Lưu biên bản kiểm tra trước giao".',
        expected: '1. Hệ thống kiểm tra hợp lệ: Bắt buộc đủ 4 ảnh góc xe và chỉ số ODO >= 0.\n2. Tạo bản ghi mới trong bảng InspectionReports với InspectionType = "PRE_HANDOVER".\n3. Lưu trữ ảnh kiểm tra vào bảng InspectionImages gắn với biên bản bàn giao.',
        notes: 'Biên bản này là căn cứ pháp lý quan trọng nhất để đối chiếu khi khách trả xe.',
        result: 'Passed',
        evidence: 'PreHandoverInspectionServlet.java; PreHandoverInspectionDAO.java; InspectionReportDAO.java.'
      },
      {
        id: 'TC_022',
        desc: 'Thực hiện bàn giao chìa khóa & Ký hợp đồng điện tử tại trạm (Vehicle Handover)',
        precondition: 'Đã hoàn tất biên bản kiểm tra tiền bàn giao; tiền cọc đã được thanh toán đầy đủ.',
        steps: '1) Nhân viên mở trang /staff/handover?bookingId=...\n2) Màn hình hiển thị bản tóm tắt hợp đồng thuê xe điện tử.\n3) Khách hàng ký chữ ký điện tử trực tiếp trên màn hình cảm ứng (Canvas).\n4) Nhân viên trạm ký chữ ký điện tử xác nhận giao xe và chìa khóa.\n5) Nhấn "Hoàn tất bàn giao xe".',
        expected: '1. Lưu trữ ảnh chữ ký số của khách hàng và nhân viên vào bảng RentalContractEvidences.\n2. Trạng thái đơn Bookings chuyển sang "In Progress" (Đang thuê).\n3. Trạng thái xe trong bảng Vehicles chuyển sang "Rented".\n4. Tự động gửi email xác nhận kèm bản sao hợp đồng đã ký đến hòm thư của khách hàng.',
        notes: 'Ngăn chặn hoàn tất bàn giao nếu đơn hàng chưa thanh toán đủ số tiền cọc bắt buộc.',
        result: 'Passed',
        evidence: 'VehicleHandoverServlet.java; HandoverEvidenceDAO.java; SignatureImage.java; Bảng RentalContractEvidences.'
      },
      {
        id: 'TC_023',
        desc: 'Xử lý đổi xe thay thế khi phát hiện sự cố trước khi giao (Vehicle Swap)',
        precondition: 'Xe được gán cho đơn đặt xe phát hiện hư hỏng kỹ thuật đột xuất trong khâu kiểm tra bàn giao.',
        steps: '1) Tại giao diện bàn giao, nhân viên nhấn nút "Đổi phương tiện khác" (/staff/vehicle-swap).\n2) Chọn lý do đổi xe: Báo lỗi động cơ, Thủng lốp rách thành lốp, Điều hòa không mát, Xe chưa vệ sinh kịp.\n3) Hệ thống hiển thị danh sách các xe cùng phân khúc hoặc nâng hạng miễn phí đang Available tại bãi.\n4) Chọn xe mới thay thế và nhấn "Xác nhận đổi xe".',
        expected: '1. Xe cũ gặp sự cố tự động chuyển trạng thái sang Maintenance và tạo yêu cầu sửa chữa.\n2. Đơn đặt xe được cập nhật sang mã xe mới (VehicleID mới).\n3. Xe mới thay thế chuyển trạng thái sang Reserved.\n4. Ghi nhận nhật ký đổi xe vào bảng VehicleSwapLogs phục vụ hậu kiểm.',
        notes: 'Đổi xe cùng phân khúc hoặc nâng hạng miễn phí không làm phát sinh thêm chi phí đối với khách hàng.',
        result: 'Passed',
        evidence: 'VehicleSwapServlet.java; VehicleSwapDAO.java; Bảng Vehicles, Bookings.'
      },
      {
        id: 'TC_024',
        desc: 'Kiểm tra thu hồi xe & Quyết toán phụ phí phát sinh khi trả xe (Return Inspection)',
        precondition: 'Xe đang được khách thuê (Status = Rented); khách mang xe về trạm để hoàn tất thủ tục trả xe.',
        steps: '1) Nhân viên mở /staff/return-inspection?bookingId=...\n2) Nhập số ODO thực tế khi trả và Mức nhiên liệu/tỷ lệ pin thực tế.\n3) Đối chiếu ngoại quan thân vỏ với ảnh 4 góc ban đầu lúc bàn giao.\n4) Nhập các khoản phụ thu phát sinh (nếu có): Phí quá giờ (trễ hạn), Phí vượt km quy định, Phí rửa xe vệ sinh nội thất, Phí bù nhiên liệu/sạc pin.\n5) Khách hàng và nhân viên ký xác nhận biên bản thu hồi xe.\n6) Nhấn "Hoàn tất kiểm tra thu hồi".',
        expected: '1. Tạo bản ghi biên bản trả xe trong bảng InspectionReports với InspectionType = "RETURN".\n2. Ghi nhận các mục phụ phí vào bảng ExtraCharges.\n3. Tính toán tổng số tiền hoàn cọc thực tế: Tiền hoàn = Tiền cọc - Phụ phí - Tiền bồi thường hư hỏng.\n4. Trạng thái xe chuyển từ Rented về Available (hoặc chuyển Maintenance nếu có hư hỏng nặng).\n5. Đơn Bookings chuyển sang Completed (Hoàn tất).',
        notes: 'Nếu phát hiện hư hỏng mới, nhân viên lập biên bản sự cố chuyển Quản lý trạm duyệt bồi thường khấu trừ cọc.',
        result: 'Passed',
        evidence: 'ReturnInspectionServlet.java; InspectionDAO.java; ExtraChargeDAO.java; DepositSettlementDAO.java.'
      },
      {
        id: 'TC_025',
        desc: 'Nhân viên phát hiện và lập báo cáo sự cố bất thường cho xe lưu bãi (Fleet Care & Incident Report)',
        precondition: 'Xe đang lưu bãi ở trạng thái Available; nhân viên tuần tra phát hiện sự cố bất ngờ.',
        steps: '1) Nhân viên truy cập trang Quản lý bãi xe (/staff/lot-inspections).\n2) Nhấn nút "Báo Cáo Sự Cố Bất Thường Cho Xe".\n3) Tại modal popup, chọn xe bị sự cố trong danh sách dropdown (chọn từ danh sách xe Available trong bãi).\n4) Chọn phân loại sự cố: "Ắc quy / Điện: Chết bình 12V, tụt áp không đề nổ được" (hoặc Nổ lốp, Chảy dầu động cơ...).\n5) Chọn mức độ xử lý: "Khẩn cấp - Khóa xe (Chuyển sang Maintenance, khóa khách thuê để xưởng bảo dưỡng)".\n6) Nhập mô tả chi tiết hư hại và tải ảnh chụp hiện trường sự cố.\n7) Nhấn nút "Gửi Báo Cáo Sự Cố".',
        expected: '1. Tạo bản ghi kiểm tra vào bảng DailyLotInspections với trạng thái ANOMALY_RECORDED.\n2. Trạng thái xe lập tức chuyển từ "Available" sang "Maintenance".\n3. Hệ thống tự động tạo một phiếu bảo dưỡng mới trong bảng VehicleMaintenances với loại công việc khớp với sự cố phát hiện (vd: Thay bình ắc quy 12V).\n4. Xe lập tức biến mất khỏi danh mục tìm kiếm công khai /vehicles để không cho khách thuê.',
        notes: 'Đã sửa modal: Dropdown hiển thị đầy đủ danh sách xe Available tại trạm để nhân viên chọn báo cáo.',
        result: 'Passed',
        evidence: 'StaffLotInspectionServlet.java; DailyLotInspectionDAO.java; Bảng DailyLotInspections, VehicleMaintenances, Vehicles.'
      },
      {
        id: 'TC_026',
        desc: 'Tự động hủy đơn và giải phóng xe khi khách quá hạn không đến nhận (Auto-cancel No-show Overdue)',
        precondition: 'Đơn đặt xe đã quá hạn nhận xe mà khách không đến (ReturnDateTime < NOW() và PickupDateTime <= NOW()), khách hàng vắng mặt không liên lạc được (No-show).',
        steps: '1) Hệ thống hoặc nhân viên kích hoạt kiểm tra quét đơn quá hạn tại /staff/station-dashboard.\n2) Hệ thống phát hiện các đơn đặt xe đã quá mốc thời gian kết thúc hợp đồng mà trạng thái vẫn là Confirmed/Pending.\n3) Kích hoạt tác vụ hủy đơn và giải phóng phương tiện tự động.',
        expected: '1. Trạng thái đơn Bookings tự động chuyển sang "Cancelled" (Đã hủy do quá hạn không nhận xe).\n2. Phương tiện gắn với đơn được tự động chuyển trạng thái từ "Reserved" về lại "Available" (Sẵn sàng cho thuê).\n3. Xe xuất hiện trở lại trên danh mục tìm kiếm /vehicles để khách hàng mới có thể đặt thuê ngay lập tức.\n4. Ghi nhận xử lý cọc theo chính sách vi phạm quy chế giữ xe.',
        notes: 'Đã hoàn thiện logic tự động quét và giải phóng phương tiện đảm bảo tối ưu tỷ lệ khai thác xe của trạm.',
        result: 'Passed',
        evidence: 'StaffStationDashboardServlet.java; BookingDAO.java; VehicleDAO.java.'
      },
      {
        id: 'TC_027',
        desc: 'Lập và bàn giao báo cáo ca trực của nhân viên trạm (Staff Shift Report)',
        precondition: 'Nhân viên kết thúc ca làm việc tại trạm xe.',
        steps: '1) Nhân viên truy cập /staff/shift-report.\n2) Hệ thống tự động tổng hợp: Số lượt giao xe thành công trong ca, Số lượt tiếp nhận thu hồi xe, Số tiền phụ phí thu bằng tiền mặt tại quầy, Số sự cố phát sinh.\n3) Nhân viên nhập nội dung ghi chú bàn giao cho nhân viên ca tiếp theo (vd: chìa khóa xe dự phòng, danh sách xe cần rửa ngoài).\n4) Nhấn "Chốt ca & Gửi báo cáo".',
        expected: '1. Tạo bản ghi báo cáo ca trực mới trong bảng StaffShiftReports.\n2. Gửi thông báo đến Quản lý trạm để theo dõi tình hình vận hành ca trực.\n3. Khóa dữ liệu ca trực không cho chỉnh sửa tùy tiện sau khi đã chốt ca.',
        notes: 'Đảm bảo số liệu tiền mặt và số lượng chìa khóa xe khớp 100% giữa hai ca trực liên tiếp.',
        result: 'Passed',
        evidence: 'StaffShiftReportServlet.java; StaffShiftReportDAO.java; staff-shift-report.jsp.'
      }
    ]
  },
  {
    sectionId: 'D. QUẢN LÝ TRẠM & BẢO DƯỠNG (STATION MANAGER OPERATIONS)',
    cases: [
      {
        id: 'TC_028',
        desc: 'Xem Bảng điều khiển Quản lý trạm & Chỉ số KPI vận hành (Manager Dashboard)',
        precondition: 'Quản lý trạm (RoleID = 2) đăng nhập hệ thống.',
        steps: '1) Quản lý truy cập /manager/dashboard.\n2) Quan sát các biểu đồ và chỉ số hiệu suất: Tỷ lệ sử dụng đội xe (Fleet Utilization), Doanh thu trạm theo tuần/tháng, Số xe sẵn sàng vs Số xe bảo dưỡng, Danh sách ca hư hại đang chờ duyệt.',
        expected: '1. Các biểu đồ và số liệu KPI tải dữ liệu chính xác từ database thông qua các truy vấn COUNT, SUM tổng hợp.\n2. Danh sách các việc cần xử lý gấp (Action Items) có liên kết nhanh trực tiếp đến từng phân hệ tác nghiệp.',
        notes: 'Chỉ tài khoản Manager hoặc Admin mới có quyền truy cập, các vai trò khác bị chặn.',
        result: 'Passed',
        evidence: 'ManagerDashboardServlet.java; ManagerDashboardDAO.java; manager-dashboard.jsp.'
      },
      {
        id: 'TC_029',
        desc: 'Quản lý và điều phối bảo dưỡng sửa chữa phương tiện (Fleet Maintenance Management)',
        precondition: 'Có xe trong đội xe đang ở trạng thái Maintenance (do sự cố lưu bãi hoặc bảo dưỡng định kỳ ODO).',
        steps: '1) Quản lý truy cập /manager/maintenance.\n2) Xem danh sách các xe đang nằm xưởng: Hạng mục bảo dưỡng (Thay dầu, bảo dưỡng 10.000km, thay ắc quy 12V, sơn cản trước).\n3) Nhấn cập nhật tiến độ: Nhập chi phí sửa chữa thực tế (VNĐ), Ghi chú gara thực hiện.\n4) Khi xe sửa chữa xong, nhấn nút "Nghiệm thu & Đưa xe trở lại hoạt động".',
        expected: '1. Cập nhật bản ghi trong bảng VehicleMaintenances sang COMPLETED kèm ngày hoàn thành và chi phí thực tế.\n2. Trạng thái xe trong bảng Vehicles tự động chuyển từ "Maintenance" về "Available".\n3. Phương tiện lập tức xuất hiện trở lại trên trang tìm kiếm /vehicles cho phép khách hàng đặt thuê.',
        notes: 'Lịch sử bảo dưỡng được lưu vào hồ sơ kỹ thuật phục vụ tính toán khấu hao và an toàn xe.',
        result: 'Passed',
        evidence: 'VehicleMaintenanceServlet.java; VehicleMaintenanceDAO.java; Bảng VehicleMaintenances, Vehicles.'
      },
      {
        id: 'TC_030',
        desc: 'Phê duyệt yêu cầu gia hạn thời gian thuê xe của khách hàng (Manager Rental Extension)',
        precondition: 'Có yêu cầu gia hạn thuê xe đang ở trạng thái PENDING từ khách hàng.',
        steps: '1) Quản lý truy cập mục Quản lý gia hạn (/manager/extension).\n2) Xem chi tiết yêu cầu: Thời gian gia hạn mới, Chi phí phụ thu gia hạn ước tính.\n3) Kiểm tra sơ đồ điều phối xe: Xác nhận không có đơn đặt xe nào bị ảnh hưởng.\n4) Nhấn nút "Phê duyệt gia hạn" (hoặc "Từ chối" kèm lý do).',
        expected: '1. Bản ghi RentalExtensions được cập nhật trạng thái "APPROVED".\n2. Cột ReturnDateTime trong bảng Bookings được tự động cập nhật nới rộng theo mốc thời gian mới.\n3. Tạo khoản phải thu bổ sung hoặc khấu trừ vào tiền cọc sẵn có của đơn hàng.\n4. Tự động gửi email thông báo phê duyệt thành công đến khách hàng.',
        notes: 'Nếu từ chối, gửi thông báo yêu cầu khách mang xe về trạm đúng giờ hợp đồng ban đầu.',
        result: 'Passed',
        evidence: 'ManagerExtensionServlet.java; RentalExtensionDAO.java; Bảng RentalExtensions, Bookings.'
      },
      {
        id: 'TC_031',
        desc: 'Xử lý biên bản sự cố hư hại, định mức bồi thường & Quyết toán cọc (Damage Cases & Deposit Settlement)',
        precondition: 'Có biên bản ghi nhận hư hỏng xe từ khâu thu hồi trả xe hoặc khách báo sự cố đường dài.',
        steps: '1) Quản lý truy cập /manager/damage-cases.\n2) Xem hình ảnh chụp vết trầy xước/hư hỏng và biên bản kiểm định kỹ thuật.\n3) Nhập số tiền bồi thường thiệt hại thực tế (vd: Chi phí sơn sửa cản trước 1.500.000 VNĐ).\n4) Nhấn "Phê duyệt đền bù & Quyết toán cọc".',
        expected: '1. Cập nhật trạng thái bản ghi trong IncidentDamageCases sang "APPROVED".\n2. Hệ thống tạo phiếu quyết toán trong DepositSettlements: Số tiền hoàn = Tiền cọc gốc - Tiền đền bù hư hại - Phụ phí quá hạn.\n3. Gửi thông báo quyết toán chi tiết và minh bạch đến tài khoản khách hàng.\n4. Kích hoạt lệnh giải tỏa hoàn trả số tiền cọc còn lại qua cổng thanh toán/ngân hàng.',
        notes: 'Đảm bảo tính minh bạch, lưu lại bằng chứng hình ảnh so sánh trước và sau thuê.',
        result: 'Passed',
        evidence: 'DamageCaseServlet.java; IncidentDamageDAO.java; DepositSettlementDAO.java.'
      },
      {
        id: 'TC_032',
        desc: 'Cấu hình bảng giá thuê và chính sách phụ phí theo mùa (Rental Pricing & Policy)',
        precondition: 'Quản lý trạm có thẩm quyền điều chỉnh chính sách giá của trạm phụ trách.',
        steps: '1) Truy cập mục Cấu hình giá thuê (/manager/pricing-policy).\n2) Chọn dòng xe cần cấu hình (vd: Mazda CX-5 Deluxe).\n3) Điều chỉnh: Đơn giá thuê ngày thường, Đơn giá ngày cuối tuần/lễ tết, Tiền cọc quy định, Đơn giá phụ thu vượt 1km, Đơn giá trễ 1 giờ.\n4) Nhấn "Lưu cấu hình giá".',
        expected: '1. Cập nhật thành công vào các bảng RentalPriceConfigs và RentalPolicies.\n2. Biểu giá mới được áp dụng ngay lập tức cho các đơn đặt xe phát sinh từ thời điểm cập nhật.',
        notes: 'Các đơn đặt xe đã tạo trước thời điểm cập nhật giữ nguyên giá theo hợp đồng cũ.',
        result: 'Passed',
        evidence: 'ManagerPricingPolicyServlet.java; RentalPricingPolicyDAO.java; PricingRules.java.'
      },
      {
        id: 'TC_033',
        desc: 'Quản lý tài khoản nhân viên trạm & Phân công điểm làm việc (Manager Staff Management)',
        precondition: 'Quản lý trạm đăng nhập hệ thống.',
        steps: '1) Truy cập mục Quản lý nhân viên (/manager/staff-management).\n2) Thêm nhân viên mới: Nhập Họ tên, Email công vụ, Số điện thoại, Phân quyền trạm trực.\n3) Chọn khóa/mở khóa tài khoản nhân viên khi nhân viên nghỉ phép hoặc thôi việc.',
        expected: '1. Tạo tài khoản nhân viên với RoleID = 3 trong bảng Users.\n2. Ghi nhận phân công trạm vào bảng StaffStationAssignments.\n3. Nhân viên mới nhận thông tin tài khoản để đăng nhập vào hệ thống.',
        notes: 'Manager chỉ quản lý được nhân viên thuộc trạm phụ trách, không chỉnh sửa tài khoản Manager khác.',
        result: 'Passed',
        evidence: 'ManagerStaffManagementServlet.java; StaffManagementDAO.java; StaffAccountRules.java.'
      },
      {
        id: 'TC_034',
        desc: 'Xem báo cáo phân tích doanh thu và hiệu suất xe của trạm (Station Revenue & Fleet Performance)',
        precondition: 'Dữ liệu vận hành và doanh thu đã phát sinh trong kỳ.',
        steps: '1) Truy cập /manager/revenue.\n2) Chọn khoảng thời gian: Theo tuần, theo tháng hoặc theo quý.\n3) Lọc doanh thu theo: Nhóm xe (Sedan/SUV/Điện), Doanh thu tiền thuê, Doanh thu phụ phí phát sinh.\n4) Xuất báo cáo dạng bảng hoặc file Excel.',
        expected: '1. Hiển thị báo cáo chi tiết tổng doanh thu gộp, các khoản khấu trừ đền bù, doanh thu thuần.\n2. Biểu đồ trực quan so sánh tỷ trọng đóng góp doanh thu của từng dòng xe trong trạm.',
        notes: 'Phục vụ công tác hoạch định đầu tư thêm xe mới hoặc luân chuyển xe giữa các trạm.',
        result: 'Passed',
        evidence: 'ManagerRevenueServlet.java; ManagerDashboardDAO.java.'
      }
    ]
  },
  {
    sectionId: 'E. QUẢN TRỊ VIÊN HỆ THỐNG (SYSTEM ADMINISTRATOR)',
    cases: [
      {
        id: 'TC_035',
        desc: 'Xem Bảng điều khiển Quản trị viên toàn hệ thống (Admin Master Dashboard)',
        precondition: 'Tài khoản Quản trị viên cấp cao nhất (RoleID = 1) đăng nhập.',
        steps: '1) Quản trị viên truy cập /admin/dashboard.\n2) Xem các chỉ số vĩ mô toàn hệ thống: Tổng số người dùng phân theo vai trò, Tổng quy mô đội xe toàn quốc, Tổng doanh thu lũy kế các trạm, Số lượng hợp đồng hoàn tất.',
        expected: '1. Tải đầy đủ các chỉ số thống kê vĩ mô của toàn bộ các trạm.\n2. Giao diện trực quan, mượt mà và bảo mật tuyệt đối.',
        notes: 'Chặn tất cả các vai trò khác (Customer, Staff, Manager) truy cập đường dẫn /admin/*.',
        result: 'Passed',
        evidence: 'AdminDashboardServlet.java; AdminDashboardDAO.java; admin-dashboard.jsp.'
      },
      {
        id: 'TC_036',
        desc: 'Quản lý tài khoản người dùng & Phân quyền vai trò hệ thống (Admin User & Role Management)',
        precondition: 'Quản trị viên đăng nhập hệ thống.',
        steps: '1) Truy cập /admin/users.\n2) Tìm kiếm tài khoản theo Họ tên, Email, SĐT hoặc lọc theo Role (Admin, Manager, Staff, Customer).\n3) Thay đổi phân quyền vai trò của người dùng (vd: thăng cấp Staff lên Manager).\n4) Nhấn "Khóa tài khoản" đối với tài khoản có hành vi gian lận hoặc vi phạm chính sách.',
        expected: '1. Cập nhật trường RoleID và IsActive trong bảng Users.\n2. Tài khoản bị khóa lập tức bị ngắt phiên làm việc và không thể đăng nhập lại.\n3. Lưu nhật ký thay đổi quyền vào bảng AuditLogs.',
        notes: 'Hệ thống có cơ chế an toàn ngăn chặn Admin tự khóa tài khoản của chính mình.',
        result: 'Passed',
        evidence: 'AdminUserManagementServlet.java; AdminUserDAO.java; AdminUserRules.java.'
      },
      {
        id: 'TC_037',
        desc: 'Quản lý Danh mục dùng chung - Master Data (Hãng xe, Loại xe, Số chỗ ngồi)',
        precondition: 'Quản trị viên truy cập mục cấu hình danh mục.',
        steps: '1) Truy cập /admin/master-data.\n2) Chọn tab: Hãng xe (CarBrands), Phân hạng xe (CarTypes), hoặc Số chỗ ngồi (SeatingCapacities).\n3) Thêm mới danh mục: Nhập tên hãng mới (vd: Hyundai, Mercedes-Benz, Kia), tải lên logo hãng.\n4) Chỉnh sửa hoặc ẩn/xóa mềm danh mục cũ không còn kinh doanh.',
        expected: '1. Thêm mới bản ghi vào bảng tương ứng trong database.\n2. Danh mục mới lập tức xuất hiện trong bộ lọc tìm kiếm xe /vehicles và form thêm mới xe.',
        notes: 'Ngăn chặn xóa cứng các danh mục đã có xe đang hoạt động liên kết khóa ngoại.',
        result: 'Passed',
        evidence: 'AdminMasterDataServlet.java; AdminMasterDataDAO.java; MasterDataRules.java.'
      },
      {
        id: 'TC_038',
        desc: 'Hồ sơ vòng đời & Nhật ký lịch sử phương tiện (Fleet Lifecycle Dossier)',
        precondition: 'Xe đã hoạt động trong hệ thống qua nhiều chu kỳ thuê và bảo dưỡng.',
        steps: '1) Truy cập /admin/vehicles/lifecycle?id=...\n2) Xem toàn bộ dòng thời gian (Timeline) của chiếc xe từ ngày nhập kho đến hiện tại:\n- Ngày mua mới, đăng ký biển số.\n- Lịch sử các hợp đồng cho thuê từng phục vụ.\n- Lịch sử các lần bảo dưỡng định kỳ và sửa chữa đột xuất.\n- Lịch sử các biên bản sự cố và giám định kỹ thuật.',
        expected: '1. Hiển thị dòng thời gian trực quan sắp xếp theo thứ tự thời gian giảm dần.\n2. Tổng hợp tổng số km đã chạy, tổng doanh thu xe đã tạo ra, tổng chi phí bảo dưỡng đã chi.',
        notes: 'Cung cấp bức tranh toàn cảnh để lãnh đạo ra quyết định thanh lý hoặc tái đầu tư xe.',
        result: 'Passed',
        evidence: 'AdminVehicleLifecycleServlet.java; AdminVehicleLifecycleDAO.java; VehicleTimelineDAO.java.'
      },
      {
        id: 'TC_039',
        desc: 'Quản lý lưu trữ & Tra cứu bằng chứng hợp đồng điện tử (Archived Contracts & Legal Evidences)',
        precondition: 'Hợp đồng đã hoàn tất hoặc đang thực hiện có chữ ký điện tử và ảnh bàn giao.',
        steps: '1) Quản trị viên truy cập /admin/contracts.\n2) Lọc theo mã hợp đồng, tên khách hàng hoặc khoảng thời gian ký kết.\n3) Nhấn xem chi tiết hợp đồng lưu trữ (/admin/contracts/detail?bookingId=...).\n4) Kiểm tra file pháp lý: Ảnh chữ ký số của khách, ảnh chữ ký nhân viên, 4 ảnh ngoại quan lúc giao và lúc trả.',
        expected: '1. Hiển thị đầy đủ chứng từ số lưu trữ toàn vẹn, không thể chỉnh sửa (Immutable Audit Evidence).\n2. Cho phép tải xuống bộ hồ sơ số hóa hoàn chỉnh phục vụ giải trình thuế và bảo hiểm.',
        notes: 'Đảm bảo tính tuân thủ pháp lý theo Luật Giao dịch điện tử.',
        result: 'Passed',
        evidence: 'AdminContractManagementServlet.java; AdminContractDetailServlet.java; AdminContractDAO.java.'
      },
      {
        id: 'TC_040',
        desc: 'Cấu hình tham số hệ thống & Chính sách vận hành toàn quốc (System Configuration)',
        precondition: 'Quản trị viên cấp cao đăng nhập.',
        steps: '1) Truy cập /admin/system-config.\n2) Cấu hình các hằng số vận hành:\n- Thời gian tối đa giữ xe trước khi tự động hủy do No-show (vd: 120 phút).\n- Phí phạt hủy cọc sát giờ (%).\n- Đơn giá phạt trễ giờ mặc định (VNĐ/giờ).\n- Bật/tắt chế độ bảo trì hệ thống.\n3) Nhấn "Áp dụng cấu hình toàn hệ thống".',
        expected: '1. Cập nhật các bản ghi cấu hình trong bảng SystemConfigs.\n2. Toàn bộ logic tính toán phụ phí và thời gian đếm ngược trong các servlet lập tức nhận giá trị mới.',
        notes: 'Yêu cầu xác nhận mật khẩu Admin trước khi lưu thay đổi cấu hình nhạy cảm.',
        result: 'Passed',
        evidence: 'AdminSystemConfigServlet.java; SystemConfigDAO.java; SystemConfigRules.java.'
      }
    ]
  }
];

// Helper to escape TSV fields
function escapeTSV(field) {
  if (field === null || field === undefined) return '';
  let str = String(field);
  // In TSV, tabs and newlines inside quoted strings are supported by Excel and Google Sheets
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

// Generate TSV
let tsvContent = '\uFEFF'; // UTF-8 BOM
tsvContent += ['Test Case ID', 'Test Case Description', 'Precondition', 'Test Steps', 'Expected Result', 'Notes', 'Result', 'Evidence'].map(escapeTSV).join('\t') + '\n';

// Generate CSV
let csvContent = '\uFEFF'; // UTF-8 BOM
csvContent += ['Test Case ID', 'Test Case Description', 'Precondition', 'Test Steps', 'Expected Result', 'Notes', 'Result', 'Evidence'].map(escapeCSV).join(',') + '\n';

// Generate HTML table for direct copy-paste into Sheets
let htmlContent = `<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Bảng Kịch Bản Kiểm Thử Hệ Thống aCRS</title>
<style>
  body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; margin: 20px; font-size: 13px; }
  table { border-collapse: collapse; width: 100%; border: 1px solid #c0c0c0; }
  th { background-color: #1b5e20; color: #ffffff; padding: 10px 8px; font-weight: bold; border: 1px solid #0d3813; text-align: left; }
  td { border: 1px solid #dcdcdc; padding: 8px; vertical-align: top; line-height: 1.4; }
  .section-row { background-color: #2e7d32; color: #ffffff; font-weight: bold; font-size: 14px; text-transform: uppercase; padding: 8px; }
  .pass-badge { color: #2e7d32; font-weight: bold; }
  tr:nth-child(even) { background-color: #f9fbf9; }
  pre { white-space: pre-wrap; margin: 0; font-family: inherit; }
</style>
</head>
<body>
<h2>KỊCH BẢN KIỂM THỬ HỆ THỐNG THUÊ XE TỰ LÁI aCRS (SWP391)</h2>
<p><i>Mẹo: Nhấn Ctrl + A rồi Ctrl + C, sau đó mở Google Sheets hoặc Microsoft Excel nhấn Ctrl + V để dán toàn bộ bảng này vào bảng tính với đầy đủ định dạng cột!</i></p>
<table border="1">
<thead>
  <tr>
    <th style="width: 80px;">Test Case ID</th>
    <th style="width: 220px;">Test Case Description</th>
    <th style="width: 180px;">Precondition</th>
    <th style="width: 280px;">Test Steps</th>
    <th style="width: 280px;">Expected Result</th>
    <th style="width: 180px;">Notes</th>
    <th style="width: 70px;">Result</th>
    <th style="width: 220px;">Evidence</th>
  </tr>
</thead>
<tbody>
`;

// Populate rows
sections.forEach(sec => {
  // Section banner row
  tsvContent += `${escapeTSV(sec.sectionId)}\t\t\t\t\t\t\t\n`;
  csvContent += `${escapeCSV(sec.sectionId)},,,,,,,\n`;
  htmlContent += `  <tr><td colspan="8" class="section-row">${sec.sectionId}</td></tr>\n`;

  sec.cases.forEach(c => {
    tsvContent += [c.id, c.desc, c.precondition, c.steps, c.expected, c.notes, c.result, c.evidence].map(escapeTSV).join('\t') + '\n';
    csvContent += [c.id, c.desc, c.precondition, c.steps, c.expected, c.notes, c.result, c.evidence].map(escapeCSV).join(',') + '\n';
    htmlContent += `  <tr>
    <td style="font-weight: bold; text-align: center;">${c.id}</td>
    <td><b>${c.desc}</b></td>
    <td>${c.precondition}</td>
    <td><pre>${c.steps}</pre></td>
    <td><pre>${c.expected}</pre></td>
    <td>${c.notes}</td>
    <td style="text-align: center;" class="pass-badge">${c.result}</td>
    <td><code>${c.evidence}</code></td>
  </tr>\n`;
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

// Also copy to artifact directory
const artifactDir = 'C:\\Users\\ledai\\.gemini\\antigravity\\brain\\640316d4-8620-48f1-bd7d-e1fe479e3a8e';
if (fs.existsSync(artifactDir)) {
  fs.writeFileSync(path.join(artifactDir, 'test-cases-aCRS.tsv'), tsvContent, 'utf8');
  fs.writeFileSync(path.join(artifactDir, 'test-cases-aCRS.csv'), csvContent, 'utf8');
  fs.writeFileSync(path.join(artifactDir, 'test-cases-aCRS.html'), htmlContent, 'utf8');
}

console.log('Successfully generated test-cases-aCRS.tsv, .csv, and .html!');
