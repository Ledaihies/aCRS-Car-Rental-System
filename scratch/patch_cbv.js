const fs = require('fs');
let content = fs.readFileSync('src/main/java/com/swp391/acrs/model/CustomerBookingView.java', 'utf8');
content = content.replace(/\r\n/g, '\n');

const target = `    public String getStatusDisplayText() {
        if ("PendingPayment".equalsIgnoreCase(bookingStatus)) return "Chờ thanh toán (15p)";
        if ("Confirmed".equalsIgnoreCase(bookingStatus)) return "Đã xác nhận";
        if ("InProgress".equalsIgnoreCase(bookingStatus)) {
            if (actualReturnDateTime != null) {
                return "Đã trả xe";
            }
            return "Đang thuê";
        }
        if ("Completed".equalsIgnoreCase(bookingStatus)) return "Đã hoàn thành";
        if ("Cancelled".equalsIgnoreCase(bookingStatus)) return "Đã hủy";
        return bookingStatus;
    }`;

const replacement = `    public String getStatusDisplayText() {
        if ("PendingPayment".equalsIgnoreCase(bookingStatus)) return "Chờ thanh toán (15p)";
        if ("Confirmed".equalsIgnoreCase(bookingStatus)) {
            Date now = new Date();
            if (returnDateTime != null && returnDateTime.before(now)) {
                return "Quá hạn nhận xe (Đã hủy)";
            }
            if (pickupDateTime != null && !pickupDateTime.after(now)) {
                return "Đặt trước (Chờ nhận)";
            }
            return "Đặt trước";
        }
        if ("InProgress".equalsIgnoreCase(bookingStatus)) {
            if (actualReturnDateTime != null) {
                return "Đã trả xe";
            }
            return "Đang thuê";
        }
        if ("Completed".equalsIgnoreCase(bookingStatus)) return "Đã hoàn thành";
        if ("Cancelled".equalsIgnoreCase(bookingStatus)) {
            Date now = new Date();
            if (returnDateTime != null && returnDateTime.before(now) && actualPickupDateTime == null) {
                return "Đã hủy (Quá hạn nhận)";
            }
            return "Đã hủy";
        }
        return bookingStatus;
    }`;

if (content.includes(target)) {
    content = content.replace(target, replacement);
    fs.writeFileSync('src/main/java/com/swp391/acrs/model/CustomerBookingView.java', content.replace(/\n/g, '\r\n'), 'utf8');
    console.log('CUSTOMER_BOOKING_VIEW_UPDATED');
} else {
    console.log('TARGET_NOT_FOUND');
}
