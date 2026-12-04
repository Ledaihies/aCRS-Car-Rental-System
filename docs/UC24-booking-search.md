# UC24 — Tra cứu booking (SơnPT, dòng 12 checklist)

URL: `/aCRS/staff/bookings` (hoặc `/aCRS/staff`). Màn hình dùng Servlet/JSP/JSTL có sẵn, không thêm thư viện, không thay đổi database.

Chức năng: tìm mã booking/tên/số điện thoại/CCCD; lọc trạng thái và khoảng ngày nhận xe bao gồm cả ngày cuối; phân trang 20 booking; mở thông tin địa điểm và tiền thuê/cọc ngay trong kết quả. Trạng thái thanh toán lấy từ giao dịch Success, không suy ra từ trạng thái booking. Khoản hoàn cọc được trừ khỏi cọc đã thu. Từ khóa `%`, `_`, `[` được tìm như ký tự thường. Mọi dữ liệu từ database/tham số được escape khi hiển thị.

## Ghép với phần đăng nhập của nhóm

Nhánh hiện tại chưa có LoginServlet. Màn này không thêm đăng nhập giả hay tài khoản mặc định. Khi chưa đăng nhập, trang chỉ hiển thị bố cục và thông báo, không truy vấn booking hoặc công khai dữ liệu khách.

Phần đăng nhập cần đặt `session.user` là model `User` của dự án. Chỉ RoleId 3 được tìm; tài khoản được kiểm tra lại trạng thái Active và LockoutUntil trong database mỗi request.

BR-A44 trong SRS yêu cầu giới hạn địa điểm. Database hiện chưa có bảng phân công Staff nên phần đăng nhập/phân quyền phải cung cấp một trong hai thuộc tính session từ dữ liệu đáng tin cậy:

- `staffPickupLocations`: `Collection<String>` chứa tên địa điểm nhận xe chính xác (Bookings.PickupLocation).
- `staffAllLocations`: `Boolean.TRUE` chỉ khi nhân viên được cấp quyền xem mọi địa điểm.

Không nhận hai thuộc tính này từ query string/form của người dùng. Nếu chưa cấp scope, trang báo chưa phân quyền và không trả booking. Khi nhóm có dữ liệu chi nhánh chính thức, thay nguồn scope; không cần sửa giao diện. Đây là điểm tích hợp còn phụ thuộc nhóm, không tự cấp toàn quyền.

## Phạm vi

Không thay màn chủ, không thêm UC26/28/31, không thêm nút dẫn đến chức năng chưa tồn tại. Quét QR tùy chọn chưa triển khai; có thể nhập mã booking do máy quét xuất ra. Phần xem trong hàng chỉ là thông tin tóm tắt của UC24, chưa phải màn UC25 đầy đủ/audit view. Không ghi dữ liệu, commit hoặc push.

## Chạy

Reload Maven, chạy `package`, khởi động lại cấu hình aCRS trong IntelliJ để Tomcat nhận servlet mới, rồi mở URL trên. Khi phần đăng nhập/scope được ghép, bộ lọc sẽ sử dụng dữ liệu thật. Bộ kiểm thử `BookingSearchCriteriaTest` kiểm tra ngày, phân trang và ký tự tìm kiếm.
